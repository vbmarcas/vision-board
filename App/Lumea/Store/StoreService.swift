import Foundation
import Observation
import StoreKit
import LumeaCore

/// Compra, restauração e direito de uso pelo StoreKit 2 (item 16).
///
/// O direito vem só da Apple: `Transaction.currentEntitlements` ao abrir e `Transaction.updates` enquanto o
/// app está aberto. O resultado vira o `SubscriptionStatus` do LumeaCore (grátis, teste ou pago).
@MainActor
@Observable
final class StoreService {
    enum PurchaseOutcome: Equatable { case purchased, pending, cancelled, failed }

    private(set) var products: [String: Product] = [:]
    /// O que a loja diz agora. `nil` = ainda não perguntou (vale o último status guardado).
    private(set) var status: LumeaCore.SubscriptionStatus?
    /// Fim do teste ou da renovação atual.
    private(set) var expiration: Date?
    /// Começo do teste grátis (o aviso do dia 5 conta daqui). `nil` fora do teste.
    private(set) var trialStart: Date?
    /// Renovação ligada? `nil` = a loja não disse (sem assinatura, ou sem resposta).
    /// Desligada: o cartão diz "Vale até" e o aviso do fim do teste não é agendado.
    private(set) var willAutoRenew: Bool?
    private(set) var isEligibleForTrial = true
    private(set) var loadFailed = false

    /// Avisado sempre que o status muda (o AppModel guarda o último conhecido).
    var onChange: ((LumeaCore.SubscriptionStatus) -> Void)?
    private var updates: Task<Void, Never>?

    var annual: Product? { products[StoreConfig.annualID] }
    var monthly: Product? { products[StoreConfig.monthlyID] }

    /// Começa a ouvir a loja e pergunta o estado atual. Chamar uma vez, ao abrir o app.
    func start() async {
        if updates == nil {
            updates = Task.detached(priority: .background) { [weak self] in
                for await update in Transaction.updates {
                    if case .verified(let transaction) = update { await transaction.finish() }
                    await self?.refresh()
                }
            }
        }
        await loadProducts()
        await refresh()
    }

    func loadProducts() async {
        do {
            let list = try await Product.products(for: StoreConfig.productIDs)
            products = Dictionary(uniqueKeysWithValues: list.map { ($0.id, $0) })
            loadFailed = list.isEmpty
        } catch {
            loadFailed = true
        }
        if let annual {
            isEligibleForTrial = await annual.subscription?.isEligibleForIntroOffer ?? false
        }
    }

    /// Lê o direito atual. Só transações verificadas pela Apple, dos produtos do Lumea, sem reembolso.
    func refresh() async {
        var best: (status: LumeaCore.SubscriptionStatus, transaction: Transaction)?
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  StoreConfig.productIDs.contains(transaction.productID),
                  transaction.revocationDate == nil else { continue }
            if let end = transaction.expirationDate, end < Date() { continue }
            let found: LumeaCore.SubscriptionStatus = Self.isTrial(transaction) ? .trial : .paid
            if best == nil || (best?.status == .trial && found == .paid) {
                best = (found, transaction)
            }
        }
        let newStatus = best?.status ?? .free
        status = newStatus
        expiration = best?.transaction.expirationDate
        trialStart = newStatus == .trial ? best?.transaction.purchaseDate : nil
        willAutoRenew = nil
        if let transaction = best?.transaction, let subscription = await transaction.subscriptionStatus,
           case .verified(let renewal) = subscription.renewalInfo {
            willAutoRenew = renewal.willAutoRenew
        }
        if let annual {
            isEligibleForTrial = await annual.subscription?.isEligibleForIntroOffer ?? false
        }
        onChange?(newStatus)
    }

    private static func isTrial(_ transaction: Transaction) -> Bool {
        if #available(iOS 17.2, *) {
            return transaction.offer?.type == .introductory && transaction.offer?.paymentMode == .freeTrial
        }
        return transaction.offerType == .introductory
    }

    func purchase(_ product: Product) async -> PurchaseOutcome {
        do {
            switch try await product.purchase() {
            case .success(let result):
                guard case .verified(let transaction) = result else { return .failed }
                await transaction.finish()
                await refresh()
                return .purchased
            case .pending:
                return .pending
            case .userCancelled:
                return .cancelled
            @unknown default:
                return .failed
            }
        } catch {
            return .failed
        }
    }

    /// "Restaurar compras": pede à Apple as compras desta conta e lê o direito de novo.
    func restore() async {
        try? await AppStore.sync()
        await refresh()
    }

    // MARK: - Textos de preço (sempre da loja)

    func price(_ product: Product?) -> String? { product?.displayPrice }

    /// Preço do anual dividido por 12, no formato da loja.
    var annualPerMonth: String? {
        guard let annual else { return nil }
        var value = annual.price / 12
        var rounded = Decimal()
        NSDecimalRound(&rounded, &value, 2, .plain)
        return rounded.formatted(annual.priceFormatStyle)
    }

    /// Quanto o anual economiza contra 12 mensais, em %, com os preços da loja (selo "Economize N%").
    var savingsPercent: Int? {
        guard let annual, let monthly else { return nil }
        return SubscriptionSavings.percent(annual: annual.price, monthly: monthly.price)
    }
}
