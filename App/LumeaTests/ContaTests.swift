import XCTest
import LumeaCore
@testable import Lumea

/// Rodada 9 (decisão 55): a conta ligada ao app de verdade, com um iCloud de mentira. As regras de juntar dois aparelhos têm os
/// testes no Core (ContaTests do LumeaCoreTests); aqui, o que só existe no app: entrar, guardar, sair e apagar.
@MainActor
final class ContaTests: XCTestCase {
    private var file: URL!

    override func setUp() async throws {
        #if !targetEnvironment(simulator)
        // "Apagar também o que está neste iPhone" apaga as fotos guardadas no app: nunca no iPhone de alguém.
        throw XCTSkip("só no simulador")
        #endif
        file = FileManager.default.temporaryDirectory.appendingPathComponent("conta-teste-\(UUID().uuidString).json")
    }

    override func tearDown() async throws {
        if let file { try? FileManager.default.removeItem(at: file) }
    }

    private func used(_ text: String) -> AppSnapshot {
        var snapshot = AppSnapshot(goals: [Goal(area: .travel, text: text, priorityRank: 1)])
        snapshot.settings.onboardingDone = true
        return snapshot
    }

    private func app(_ snapshot: AppSnapshot, cloud: MemoryCloud, file: URL? = nil) throws -> AppModel {
        AppModel(snapshot: snapshot, today: DemoContent.today, language: .ptBR, isDemo: false,
                 store: try SnapshotStore(inMemory: true), account: AccountService(cloud: cloud, file: file))
    }

    func testEntrarGuardaTudoEOOutroIPhoneRecebeSemPassarPeloInicio() async throws {
        let cloud = MemoryCloud()
        let first = try app(used("Conhecer o Japão"), cloud: cloud, file: file)
        XCTAssertTrue(first.account.isAvailable)
        XCTAssertFalse(first.account.isSignedIn)
        let outcome = await first.account.open(userID: "pessoa")
        XCTAssertEqual(outcome, .signedIn(restored: false), "conta nova: nada para trazer")
        XCTAssertTrue(first.account.isSignedIn)
        XCTAssertNil(first.account.problem)
        XCTAssertNotNil(first.account.lastSync)

        let second = try app(AppSnapshot(), cloud: cloud)
        let restored = await second.account.open(userID: "pessoa")
        XCTAssertEqual(restored, .signedIn(restored: true))
        XCTAssertEqual(second.goals.map(\.text), ["Conhecer o Japão"])
        XCTAssertTrue(second.snapshot.settings.onboardingDone, "abre direto nas metas")
    }

    func testAContaContinuaLigadaAoAbrirDeNovo() async throws {
        let cloud = MemoryCloud()
        let model = try app(used("Meta"), cloud: cloud, file: file)
        _ = await model.account.open(userID: "pessoa")
        XCTAssertTrue(AccountService(cloud: cloud, file: file).isSignedIn)
        await model.account.signOut()
        XCTAssertFalse(AccountService(cloud: cloud, file: file).isSignedIn)
        XCTAssertEqual(model.goals.count, 1, "sair não apaga nada deste iPhone")
        let kept = await cloud.hasPackage
        XCTAssertTrue(kept, "nem da conta")
    }

    func testSemGravarAsMetasNoIPhoneAContaNaoAndaParaAFrente() async throws {
        let model = AppModel(snapshot: used("Meta"), today: DemoContent.today, language: .ptBR, isDemo: false, store: nil,
                             account: AccountService(cloud: MemoryCloud(), file: file))
        _ = await model.account.open(userID: "pessoa")
        XCTAssertFalse(FileManager.default.fileExists(atPath: file.path),
                       "um ponto de partida mais novo que as metas gravadas faria o que falta parecer apagado")
    }

    func testApagarContaTiraDoICloudEDepoisDesteIPhone() async throws {
        let cloud = MemoryCloud()
        let model = try app(used("Meta"), cloud: cloud, file: file)
        _ = await model.account.open(userID: "pessoa")
        let problem = await model.account.deleteAccount()
        XCTAssertNil(problem)
        XCTAssertFalse(model.account.isSignedIn)
        let gone = await cloud.hasPackage
        XCTAssertFalse(gone)
        XCTAssertEqual(model.goals.count, 1, "este iPhone só muda se ela pediu")
        await model.eraseEverythingHere()
        XCTAssertTrue(model.goals.isEmpty)
        XCTAssertFalse(model.snapshot.settings.onboardingDone)
    }

    func testSemICloudNadaEApagadoEATelaDizOMotivo() async throws {
        let cloud = MemoryCloud()
        let model = try app(used("Meta"), cloud: cloud, file: file)
        _ = await model.account.open(userID: "pessoa")
        await cloud.fail(with: .noICloud)
        let problem = await model.account.deleteAccount()
        XCTAssertEqual(problem, .noICloud)
        XCTAssertTrue(model.account.isSignedIn, "a conta continua até o iCloud responder")
        XCTAssertEqual(model.goals.count, 1)
    }

    func testComecarDoZeroNaoApagaOQueEstaNaConta() async throws {
        let cloud = MemoryCloud()
        let model = try app(used("Meta"), cloud: cloud, file: file)
        _ = await model.account.open(userID: "pessoa")
        await model.eraseEverythingHere()
        XCTAssertFalse(model.account.isSignedIn)
        let kept = await cloud.hasPackage
        XCTAssertTrue(kept)
        _ = await model.account.open(userID: "pessoa")
        XCTAssertEqual(model.goals.map(\.text), ["Meta"], "entrar de novo traz tudo")
    }

    func testAPoliticaAbreInteiraNosDoisIdiomas() {
        for language in [AILanguage.ptBR, .en] {
            let blocks = LegalText.policy(language)
            XCTAssertGreaterThan(blocks.count, 30, "o texto está no app")
            XCTAssertEqual(blocks.first?.kind, .title)
            XCTAssertFalse(blocks.contains { $0.text.contains("{{") }, "nada sem preencher")
        }
    }
}

/// Um iCloud que só existe na memória.
private actor MemoryCloud: AccountCloud {
    private var package: AccountPackage?
    private var exists = false
    private var version = 0
    private var failure: AccountProblem?

    var hasPackage: Bool { package != nil }
    func fail(with problem: AccountProblem?) { failure = problem }

    private func check() throws { if let failure { throw failure } }

    func load() async throws -> AccountPackage? {
        try check()
        guard exists else { throw AccountSignal.missing }
        return package
    }

    func create() async throws {
        try check()
        exists = true
    }

    func store(_ data: Data, accountID: UUID, photos: Set<UUID>, replacing tag: String?) async throws -> String {
        try check()
        guard package?.tag == tag else { throw AccountSignal.changed }
        version += 1
        package = AccountPackage(accountID: accountID, data: data, photos: photos, tag: "v\(version)")
        return "v\(version)"
    }

    func sendPhotos(_ ids: [UUID]) async throws -> Set<UUID> { Set(ids) }
    func fetchPhotos(_ ids: [UUID]) async throws -> AccountPhotoFetch { AccountPhotoFetch(missing: Set(ids)) }
    func removePhotos(_ ids: [UUID]) async throws {}

    func eraseAll() async throws {
        try check()
        exists = false
        package = nil
    }
}
