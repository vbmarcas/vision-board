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
    /// O plano que ela tem agora (`StoreConfig.annualID` ou `monthlyID`).
    private(set) var activeProductID: String?
    /// A Apple tentou cobrar e não conseguiu: a tela da assinatura mostra o caminho para arrumar o pagamento.
    private(set) var paymentProblem = false
    /// A compra atual, para "Pedir reembolso".
    private(set) var transactionID: StoreKit.Transaction.ID?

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
        #if DEBUG || PERSONAL
        if let test = testSubscription {
            apply(test)
            return
        }
        #endif
        var best: (status: LumeaCore.SubscriptionStatus, transaction: Transaction)?
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  StoreConfig.productIDs.contains(transaction.productID),
                  transaction.revocationDate == nil else { continue }
            // Vencida e ainda na lista da Apple: só na tolerância, quando o cartão falhou e a Apple está tentando de novo.
            if let end = transaction.expirationDate, end < Date(),
               await transaction.subscriptionStatus?.state != Product.SubscriptionInfo.RenewalState.inGracePeriod { continue }
            let found: LumeaCore.SubscriptionStatus = Self.isTrial(transaction) ? .trial : .paid
            if best == nil || (best?.status == .trial && found == .paid) {
                best = (found, transaction)
            }
        }
        let newStatus = best?.status ?? .free
        status = newStatus
        expiration = best?.transaction.expirationDate
        trialStart = newStatus == .trial ? best?.transaction.purchaseDate : nil
        activeProductID = best?.transaction.productID
        transactionID = best?.transaction.id
        willAutoRenew = nil
        if let transaction = best?.transaction, let subscription = await transaction.subscriptionStatus,
           case .verified(let renewal) = subscription.renewalInfo {
            willAutoRenew = renewal.willAutoRenew
        }
        // Tolerância (o acesso continua) ou nova tentativa (o acesso parou): nos dois, a cobrança falhou.
        let states = ((try? await annual?.subscription?.status) ?? []).map(\.state)
        paymentProblem = states.contains(.inGracePeriod) || states.contains(.inBillingRetryPeriod)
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
        #if DEBUG || PERSONAL
        if usesTestStore { return await refresh() } // sem produtos na loja, a Apple só pediria a senha à toa
        #endif
        try? await AppStore.sync()
        await refresh()
    }

    #if DEBUG || PERSONAL
    // MARK: - Loja de teste (só nas versões de teste; no envio à Apple este código nem existe)

    /// Aberto pelo ícone, sem o Xcode, o iPhone não acha os produtos (eles ainda não existem na App Store). Para dar para testar
    /// tudo mesmo assim, a versão de teste mostra os preços previstos e faz uma compra de mentira.
    var usesTestStore: Bool { testSubscription != nil || (loadFailed && products.isEmpty) }

    private static let testKey = "lumea.teste.assinatura"
    private static let testDateKey = "lumea.teste.assinatura.dia"

    /// O estado escolhido em Você → Ferramentas de teste. `nil`: vale a loja.
    var testSubscription: TestSubscription? {
        UserDefaults.standard.string(forKey: Self.testKey).flatMap(TestSubscription.init(rawValue:))
    }

    /// O botão de assinar, na loja de teste: o anual começa pelo teste grátis, como na loja de verdade.
    func buyForTesting(annual: Bool) async {
        await setTestSubscription(!annual ? .month : isEligibleForTrial ? .trial : .year)
    }

    func setTestSubscription(_ test: TestSubscription?) async {
        let defaults = UserDefaults.standard
        defaults.set(test?.rawValue, forKey: Self.testKey)
        defaults.set(Date(), forKey: Self.testDateKey)
        if test == nil { await loadProducts() }
        await refresh()
    }

    private func apply(_ test: TestSubscription) {
        let chosen = UserDefaults.standard.object(forKey: Self.testDateKey) as? Date ?? Date()
        func days(_ n: Int, from date: Date) -> Date { Calendar.current.date(byAdding: .day, value: n, to: date) ?? date }
        let start = days(-test.daysAgo, from: chosen)
        status = test.status
        activeProductID = test.status == .free ? nil : test == .month ? StoreConfig.monthlyID : StoreConfig.annualID
        trialStart = test.status == .trial ? start : nil
        expiration = switch test {
        case .free: nil
        case .trial, .trialDay5: days(TrialReminder.trialDays, from: start)
        case .month: days(30, from: start)
        default: days(365, from: start)
        }
        willAutoRenew = test.status == .free ? nil : test != .ending
        paymentProblem = test == .paymentProblem
        transactionID = nil
        isEligibleForTrial = test.status == .free
        onChange?(test.status)
    }
    #endif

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

#if DEBUG || PERSONAL
/// As situações de assinatura que dá para experimentar sem pagar (Você → Ferramentas de teste).
enum TestSubscription: String, CaseIterable, Identifiable {
    case free, trial, trialDay5, year, month, ending, paymentProblem

    var id: String { rawValue }

    var status: LumeaCore.SubscriptionStatus {
        switch self {
        case .free: .free
        case .trial, .trialDay5: .trial
        default: .paid
        }
    }

    /// Há quantos dias a assinatura de mentira começou.
    var daysAgo: Int {
        switch self {
        case .trialDay5: 4
        case .year, .month, .ending, .paymentProblem: 10
        default: 0
        }
    }
}
#endif
