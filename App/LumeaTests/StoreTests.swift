import XCTest
import StoreKit
import StoreKitTest
import LumeaCore
@testable import Lumea

/// Item 16: compra pela loja local (Lumea.storekit, PROVISÓRIO), sem conta da Apple.
@MainActor
final class StoreTests: XCTestCase {
    private var session: SKTestSession!

    override func setUp() async throws {
        let url = try XCTUnwrap(Bundle(for: StoreTests.self).url(forResource: "Lumea", withExtension: "storekit"))
        session = try SKTestSession(contentsOf: url)
        session.resetToDefaultState()
        session.disableDialogs = true
        session.clearTransactions()
    }

    override func tearDown() async throws {
        session?.clearTransactions()
        await StoreService().setTestSubscription(nil)
    }

    private func loadedStore() async throws -> StoreService {
        let store = StoreService()
        await store.loadProducts()
        XCTAssertFalse(store.loadFailed, "a loja local respondeu")
        _ = try XCTUnwrap(store.annual)
        _ = try XCTUnwrap(store.monthly)
        return store
    }

    func testPrecosETesteGratisVemDaLoja() async throws {
        let store = try await loadedStore()
        let annual = try XCTUnwrap(store.annual)
        let monthly = try XCTUnwrap(store.monthly)
        XCTAssertEqual(NSDecimalNumber(decimal: annual.price).doubleValue, 129.90, accuracy: 0.001)
        XCTAssertEqual(NSDecimalNumber(decimal: monthly.price).doubleValue, 24.90, accuracy: 0.001)
        XCTAssertTrue(annual.displayPrice.contains("129,90") || annual.displayPrice.contains("129.90"), annual.displayPrice)
        let offer = try XCTUnwrap(annual.subscription?.introductoryOffer, "o anual tem teste grátis")
        XCTAssertEqual(offer.paymentMode, .freeTrial)
        let days = offer.period.unit == .week ? offer.period.value * 7 : offer.period.unit == .day ? offer.period.value : 0
        XCTAssertEqual(days, 7, "7 dias")
        XCTAssertNil(monthly.subscription?.introductoryOffer, "o mensal não tem teste grátis")
        let perMonth = try XCTUnwrap(store.annualPerMonth)
        XCTAssertTrue(perMonth.contains("10,83") || perMonth.contains("10.83"), perMonth)
    }

    func testComprarOAnualComecaOTesteGratis() async throws {
        let store = try await loadedStore()
        XCTAssertTrue(store.isEligibleForTrial, "antes da 1ª compra, o teste grátis está disponível")
        let outcome = await store.purchase(try XCTUnwrap(store.annual))
        XCTAssertEqual(outcome, .purchased)
        XCTAssertEqual(store.status, .trial, "7 dias grátis contam como teste")
        XCTAssertEqual(Plan.resolve(current: store.status, lastKnown: nil), .paid, "o teste libera o completo")
        XCTAssertNotNil(store.expiration)
        XCTAssertFalse(store.isEligibleForTrial, "teste grátis só uma vez")
    }

    func testComprarOMensal() async throws {
        let store = try await loadedStore()
        let outcome = await store.purchase(try XCTUnwrap(store.monthly))
        XCTAssertEqual(outcome, .purchased)
        XCTAssertEqual(store.status, .paid)
        XCTAssertNotNil(store.expiration)
    }

    func testRestaurarCompras() async throws {
        let first = try await loadedStore()
        _ = await first.purchase(try XCTUnwrap(first.monthly))
        let reinstalled = StoreService()
        XCTAssertNil(reinstalled.status)
        await reinstalled.restore()
        XCTAssertEqual(reinstalled.status, .paid, "a compra volta pela conta")
    }

    func testSemCompraEGratis() async throws {
        let store = try await loadedStore()
        await store.refresh()
        XCTAssertEqual(store.status, .free)
        XCTAssertNil(store.expiration)
    }

    func testReembolsoTiraODireito() async throws {
        let store = try await loadedStore()
        _ = await store.purchase(try XCTUnwrap(store.monthly))
        XCTAssertEqual(store.status, .paid)
        let transaction = try XCTUnwrap(session.allTransactions().last { $0.productIdentifier == StoreConfig.monthlyID })
        try session.refundTransaction(identifier: UInt(transaction.identifier))
        // O reembolso chega à loja local um pouco depois: confere por até 5 segundos.
        for _ in 0..<25 where store.status != .free {
            try await Task.sleep(nanoseconds: 200_000_000)
            await store.refresh()
        }
        XCTAssertEqual(store.status, .free, "reembolso tira o direito")
    }

    /// Rodada 9: a tela "Sua assinatura" mostra o plano certo e dá para pedir reembolso de uma compra de verdade.
    func testPlanoAtivoECompraParaReembolso() async throws {
        let store = try await loadedStore()
        XCTAssertNil(store.activeProductID)
        _ = await store.purchase(try XCTUnwrap(store.monthly))
        XCTAssertEqual(store.activeProductID, StoreConfig.monthlyID)
        XCTAssertNotNil(store.transactionID)
        XCTAssertFalse(store.paymentProblem)
    }

    /// Rodada 9: cartão recusado com a tolerância da cobrança ligada. Ela continua com tudo, e a tela avisa.
    func testCartaoRecusadoNaToleranciaContinuaLiberado() async throws {
        let store = try await loadedStore()
        _ = await store.purchase(try XCTUnwrap(store.monthly))
        session.billingGracePeriodIsEnabled = true
        session.shouldEnterBillingRetryOnRenewal = true
        try session.forceRenewalOfSubscription(productIdentifier: StoreConfig.monthlyID)
        var inGrace = false
        for _ in 0..<25 where !inGrace {
            try await Task.sleep(nanoseconds: 200_000_000)
            let states = try await store.monthly?.subscription?.status.map(\.state) ?? []
            inGrace = states.contains(.inGracePeriod)
        }
        try XCTSkipUnless(inGrace, "a loja local deste Xcode não simulou a tolerância")
        await store.refresh()
        XCTAssertEqual(store.status, .paid, "o acesso continua enquanto a Apple tenta cobrar de novo")
        XCTAssertTrue(store.paymentProblem)
    }

    /// Rodada 9: as situações de "Ferramentas de teste", sem loja e sem cobrança.
    func testAssinaturaDeMentira() async throws {
        let store = StoreService()
        for test in TestSubscription.allCases {
            await store.setTestSubscription(test)
            XCTAssertEqual(store.status, test.status, test.rawValue)
            XCTAssertEqual(store.paymentProblem, test == .paymentProblem)
            XCTAssertEqual(store.willAutoRenew, test == .free ? nil : test != .ending)
        }
        await store.setTestSubscription(nil)
        XCTAssertEqual(store.status, .free, "volta a valer a loja")
        await store.buyForTesting(annual: true)
        XCTAssertEqual(store.status, .trial, "o anual começa pelo teste grátis")
    }

    /// O direito chega ao app: plano pago e metas sem limite.
    func testDireitoChegaAoApp() async throws {
        var snapshot = AppSnapshot()
        snapshot.goals = (1...3).map { Goal(area: .finances, text: "Meta \($0)", priorityRank: $0) }
        let model = AppModel(snapshot: snapshot, today: DayKey(year: 2026, month: 12, day: 11)!, language: .ptBR,
                             isDemo: false, store: nil)
        // A chave "Tudo liberado (teste)" começa ligada nas versões de teste: aqui vale a loja.
        model.fullPlanForTesting = false
        defer { UserDefaults.standard.removeObject(forKey: AppModel.testPlanKey) }
        XCTAssertEqual(model.plan, .free)
        XCTAssertFalse(model.canCreateGoal, "no grátis cabem 3 metas")
        await model.subscriptions.loadProducts()
        _ = await model.subscriptions.purchase(try XCTUnwrap(model.subscriptions.annual))
        XCTAssertEqual(model.plan, .paid)
        XCTAssertTrue(model.canCreateGoal)
    }
}
