import XCTest
@testable import LumeaCore

final class EntitlementsTests: XCTestCase {
    func board(_ n: Int, created: DayKey, pinned: Bool = false, hidden: Bool = false) -> Board {
        Board(id: fixedID(n), layout: .four, photos: (0..<4).map { PhotoRef(id: "b\(n)-\($0)", area: .home) },
              goalIDs: [], createdOn: created, isPinned: pinned, isHidden: hidden)
    }
    func goals(_ count: Int) -> [Goal] {
        (0..<count).map { Goal(id: fixedID(100 + $0), area: .travel, text: "\($0)", priorityRank: $0 + 1) }
    }

    // MARK: - Plano

    func testPeriodoGratisContaComoPago() {
        XCTAssertEqual(Plan.resolve(current: .trial, lastKnown: nil), .paid)
        XCTAssertEqual(Plan.resolve(current: .paid, lastKnown: .free), .paid)
        XCTAssertEqual(Plan.resolve(current: .free, lastKnown: .paid), .free, "O que a loja diz agora manda")
    }

    func testSemInformacaoUsaOUltimoConhecidoOuGratis() {
        XCTAssertEqual(Plan.resolve(current: nil, lastKnown: .paid), .paid)
        XCTAssertEqual(Plan.resolve(current: nil, lastKnown: .trial), .paid)
        XCTAssertEqual(Plan.resolve(current: nil, lastKnown: .free), .free)
        XCTAssertEqual(Plan.resolve(current: nil, lastKnown: nil), .free)
    }

    // MARK: - Recursos

    func testRecursosDoGratisEDoPago() {
        XCTAssertTrue(Entitlements.canUse(.widgets, plan: .free))
        XCTAssertTrue(Entitlements.canUse(.photoShuffle, plan: .free))
        XCTAssertFalse(Entitlements.canUse(.readyMadeBoards, plan: .free))
        XCTAssertFalse(Entitlements.canUse(.guidedReviews, plan: .free))
        for feature in Feature.allCases { XCTAssertTrue(Entitlements.canUse(feature, plan: .paid)) }
    }

    // MARK: - Murais e metas

    func testGratisUmMuralEPagoIlimitado() {
        let start = day(2027, 1, 1)
        XCTAssertTrue(Entitlements.canCreateBoard(plan: .free, boards: []))
        XCTAssertFalse(Entitlements.canCreateBoard(plan: .free, boards: [board(1, created: start)]))
        XCTAssertFalse(Entitlements.canCreateBoard(plan: .free, boards: [board(1, created: start, hidden: true)]),
                       "Mural guardado ou escondido conta no limite")
        XCTAssertTrue(Entitlements.canCreateBoard(plan: .paid, boards: (1...50).map { board($0, created: start) }))
    }

    func testGratisTresMetasEPagoIlimitado() {
        XCTAssertTrue(Entitlements.canCreateGoal(plan: .free, goals: goals(2)))
        XCTAssertFalse(Entitlements.canCreateGoal(plan: .free, goals: goals(3)))
        XCTAssertTrue(Entitlements.canCreateGoal(plan: .paid, goals: goals(40)))
    }

    func testAssinaturaQueAcabaNaoApagaMetasEBloqueiaSoACriacao() {
        // Tinha 6 metas no pago; agora é grátis.
        let mine = goals(6)
        XCTAssertFalse(Entitlements.canCreateGoal(plan: .free, goals: mine))
        XCTAssertTrue(Entitlements.canEditGoal(plan: .free))
        // Apagou até ficar com 2: volta a poder criar.
        XCTAssertTrue(Entitlements.canCreateGoal(plan: .free, goals: Array(mine.prefix(2))))
    }

    func testAssinaturaQueAcabaDeixaUmMuralNaTrocaDoDia() {
        let boards = [
            board(1, created: day(2027, 1, 1)),
            board(2, created: day(2027, 1, 5), pinned: true),
            board(3, created: day(2027, 1, 9)),
            board(4, created: day(2027, 1, 12), hidden: true),
        ]
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .free, boards: boards).map(\.id), [fixedID(2)],
                       "O fixado fica")
        var unpinned = boards
        unpinned[1].isPinned = false
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .free, boards: unpinned).map(\.id), [fixedID(3)],
                       "Sem fixado, o mais recente que não está escondido")
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .paid, boards: boards), boards,
                       "Ao assinar de novo, todos voltam")
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .free, boards: []), [])
    }

    func testDoisFixadosNoGratisFicaOMaisRecente() {
        let boards = [board(1, created: day(2027, 1, 1), pinned: true), board(2, created: day(2027, 1, 3), pinned: true)]
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .free, boards: boards).map(\.id), [fixedID(2)])
    }

    func testMuralDoDiaNoGratisUsaSoOMuralDaTroca() {
        let boards = (1...5).map { board($0, created: day(2027, 1, $0)) }
        let rotation = Entitlements.boardsInDailyRotation(plan: .free, boards: boards)
        var log = DailyBoardLog()
        for offset in 0..<10 {
            let r = DailyBoardEngine.resolve(on: day(2027, 2, 1).adding(days: offset), pool: rotation, goals: [], log: log)
            log = r.log
            XCTAssertEqual(r.result.board?.id, fixedID(5))
        }
    }

    // MARK: - Visualizações

    func testGratisDuasVisualizacoesPorArea() {
        let catalog = [
            VisualizationOffer(id: "saude-1", topic: .area(.healthAndBody)),
            VisualizationOffer(id: "viagem-1", topic: .area(.travel)),
            VisualizationOffer(id: "saude-2", topic: .area(.healthAndBody)),
            VisualizationOffer(id: "saude-3", topic: .area(.healthAndBody)),
            VisualizationOffer(id: "sono-1", topic: .theme(.sleep)),
            VisualizationOffer(id: "sono-2", topic: .theme(.sleep)),
            VisualizationOffer(id: "sono-3", topic: .theme(.sleep)),
        ]
        let free = catalog.filter { Entitlements.isUnlocked($0.id, plan: .free, catalog: catalog) }.map(\.id)
        XCTAssertEqual(free, ["saude-1", "viagem-1", "saude-2", "sono-1", "sono-2"])
        XCTAssertTrue(catalog.allSatisfy { Entitlements.isUnlocked($0.id, plan: .paid, catalog: catalog) })
        XCTAssertFalse(Entitlements.isUnlocked("nao-existe", plan: .free, catalog: catalog))
    }

    func testAssuntoSalvoComoTexto() throws {
        for topic in LifeArea.allCases.map(VisualizationTopic.area) + GeneralTheme.allCases.map(VisualizationTopic.theme) {
            XCTAssertEqual(try roundTrip(topic), topic)
            XCTAssertEqual(VisualizationTopic(text: topic.description), topic)
        }
        XCTAssertEqual(String(decoding: try JSONEncoder().encode(VisualizationTopic.theme(.sleep)), as: UTF8.self),
                       #""theme:sleep""#)
        XCTAssertNil(VisualizationTopic(text: "area:marte"))
        XCTAssertNil(VisualizationTopic(text: "sono"))
        XCTAssertThrowsError(try JSONDecoder().decode(VisualizationTopic.self, from: Data(#""planeta:x""#.utf8)))
        for theme in GeneralTheme.allCases { XCTAssertFalse(theme.name.ptBR.isEmpty || theme.name.en.isEmpty) }
    }

    /// Rodada 6b, item 49: as metas de exemplo nunca contam para o limite de 3 do grátis.
    func testMetasDeExemploNaoContamNoLimite() {
        let examples = DemoContent.snapshot(language: .ptBR).goals
        XCTAssertGreaterThanOrEqual(examples.count, 3)
        XCTAssertTrue(Entitlements.canCreateGoal(plan: .free, goals: examples))
        let mine = (0..<2).map { Goal(area: .travel, text: "Meta \($0)", priorityRank: $0 + 1) }
        XCTAssertTrue(Entitlements.canCreateGoal(plan: .free, goals: examples + mine))
        XCTAssertFalse(Entitlements.canCreateGoal(plan: .free, goals: examples + mine + [mine[0]]))
        XCTAssertFalse(DemoContent.isExampleID(UUID()))
    }

    /// Decisão 47: as metas concluídas não contam no limite de 3 do grátis; só as ativas.
    func testMetasConcluidasNaoContamNoLimite() {
        let active = (0..<2).map { Goal(area: .travel, text: "Ativa \($0)", priorityRank: $0 + 1,
                                        plan: ActionPlan(oneTimeActions: [OneTimeAction(title: "Passo")])) }
        let done = (0..<3).map { Goal(area: .home, text: "Feita \($0)", priorityRank: 5 + $0,
                                      plan: ActionPlan(oneTimeActions: [OneTimeAction(title: "Passo", isDone: true)])) }
        XCTAssertTrue(done.allSatisfy(GoalAgenda.isConcluded))
        XCTAssertTrue(Entitlements.canCreateGoal(plan: .free, goals: active + done), "2 ativas: ainda pode")
        XCTAssertFalse(Entitlements.canCreateGoal(plan: .free, goals: active + [active[0]] + done), "3 ativas: limite")
        // Meta sem passos não é concluída: conta.
        let empty = (0..<3).map { Goal(area: .love, text: "Vazia \($0)", priorityRank: $0 + 1) }
        XCTAssertFalse(Entitlements.canCreateGoal(plan: .free, goals: empty))
    }
}
