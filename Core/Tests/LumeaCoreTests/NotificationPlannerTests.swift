import XCTest
@testable import LumeaCore

final class NotificationPlannerTests: XCTestCase {
    func t(_ h: Int, _ m: Int = 0) -> TimeOfDay { TimeOfDay(hour: h, minute: m)! }

    let health = Goal(id: fixedID(1), area: .healthAndBody, text: "Saúde", priorityRank: 1)
    let travel = Goal(id: fixedID(2), area: .travel, text: "Japão", priorityRank: 2)

    func pool(createdOn: DayKey) -> [Board] {
        (0..<8).map { i in
            try! BoardAssembler.assemble(BoardAssemblyRequest(
                goals: [health, travel], focusArea: .healthAndBody, layout: [.four, .six, .nine][i % 3],
                catalog: makeCatalog(count: 30), createdOn: createdOn, seed: UInt64(i))).get().board
        }
    }

    // MARK: - Horários

    func testPadraoUmaDeManha() {
        XCTAssertEqual(NotificationSettings.default.effectiveTimes, [t(8)])
    }

    func testZeroATresPorDiaSemRepetidosEEmOrdem() {
        XCTAssertEqual(NotificationSettings(times: []).effectiveTimes, [])
        XCTAssertEqual(NotificationSettings(times: [t(20), t(9), t(9), t(13)]).effectiveTimes, [t(9), t(13), t(20)])
        XCTAssertEqual(NotificationSettings(times: [t(8), t(10), t(12), t(18)]).effectiveTimes.count, 3)
    }

    func testHorarioDeSilencioSalvoEscolhaDela() {
        let s = NotificationSettings(times: [t(6, 59), t(7), t(21, 59), t(22), t(23, 30)])
        XCTAssertEqual(s.effectiveTimes, [t(7), t(21, 59)])
        XCTAssertEqual(NotificationSettings(times: [t(6), t(23)], allowQuietHours: true).effectiveTimes, [t(6), t(23)])
        XCTAssertNil(TimeOfDay(hour: 24, minute: 0))
    }

    // MARK: - Próximos 7 dias

    func testSeteDiasComOMuralDoDiaIgualAoDoApp() {
        let today = day(2027, 3, 10)
        let boards = pool(createdOn: day(2027, 3, 1))
        let goals = [health, travel]
        // O app já resolveu hoje e guardou.
        let resolved = DailyBoardEngine.resolve(on: today, pool: boards, goals: goals, log: DailyBoardLog())
        let plan = NotificationPlanner.plan(today: today, now: t(6), settings: NotificationSettings(times: [t(8), t(19)]),
                                            pool: boards, goals: goals, log: resolved.log)
        XCTAssertEqual(plan.count, 14)
        XCTAssertEqual(Set(plan.map(\.day)), Set((0..<7).map { today.adding(days: $0) }))
        XCTAssertEqual(Set(plan.map(\.id)).count, 14, "Ids únicos")

        guard case .dailyBoard(let boardID, let area) = plan[0].content else { return XCTFail("\(plan[0].content)") }
        XCTAssertEqual(boardID, resolved.result.board?.id, "Mesmo mural do app")
        XCTAssertEqual(plan[0].visualizationTopic, .area(area))
        XCTAssertEqual(area, .healthAndBody, "Área com mais fotos (o foco)")
        XCTAssertEqual(plan[0].content, plan[1].content, "As duas do dia falam do mesmo mural")

        // Os dias seguintes batem com o mural que o app vai mostrar quando o dia chegar.
        var log = resolved.log
        for offset in 1..<7 {
            let r = DailyBoardEngine.resolve(on: today.adding(days: offset), pool: boards, goals: goals, log: log)
            log = r.log
            let n = plan.first { $0.day == today.adding(days: offset) }!
            guard case .dailyBoard(let id, _) = n.content else { return XCTFail() }
            XCTAssertEqual(id, r.result.board?.id)
        }
    }

    func testHorarioQueJaPassouHojeFicaDeFora() {
        let today = day(2027, 3, 10)
        let plan = NotificationPlanner.plan(today: today, now: t(12), settings: NotificationSettings(times: [t(8), t(12), t(19)]),
                                            pool: pool(createdOn: today), goals: [health, travel], log: DailyBoardLog())
        XCTAssertEqual(plan.filter { $0.day == today }.map(\.time), [t(19)])
        XCTAssertEqual(plan.count, 1 + 6 * 3)
        XCTAssertLessThanOrEqual(plan.count, 64)
    }

    func testZeroPorDiaNaoAgendaNada() {
        XCTAssertEqual(NotificationPlanner.plan(today: day(2027, 3, 10), now: t(6), settings: NotificationSettings(times: []),
                                                pool: pool(createdOn: day(2027, 3, 1)), goals: [], log: DailyBoardLog()), [])
    }

    func testDiaUmDoMesPerguntaOFoco() {
        let today = day(2027, 3, 29)
        let plan = NotificationPlanner.plan(today: today, now: t(6), settings: NotificationSettings(times: [t(8), t(19)]),
                                            pool: pool(createdOn: day(2027, 3, 1)), goals: [health, travel], log: DailyBoardLog())
        let first = plan.filter { $0.day == day(2027, 4, 1) }
        XCTAssertEqual(first.map(\.content.isMonthly), [true, false], "Só a da manhã vira a pergunta")
        XCTAssertEqual(first[0].title, NotificationTexts.monthlyFocusTitle)
        XCTAssertNil(first[0].visualizationTopic)
        XCTAssertEqual(plan.filter(\.content.isMonthly).count, 1)
    }

    func testSemMuralConviteGeral() {
        let plan = NotificationPlanner.plan(today: day(2027, 3, 10), now: t(6), settings: .default,
                                            pool: [], goals: [], log: DailyBoardLog())
        XCTAssertEqual(plan.count, 7)
        XCTAssertTrue(plan.allSatisfy { $0.content == .generalInvite && $0.title == NotificationTexts.generalInviteTitle })
    }

    // MARK: - Área principal do mural

    func testAreaPrincipalEmpateVaiParaAMetaMaisImportante() {
        let photos = [PhotoRef(id: "t1", area: .travel), PhotoRef(id: "t2", area: .travel),
                      PhotoRef(id: "h1", area: .healthAndBody), PhotoRef(id: "h2", area: .healthAndBody)]
        let board = Board(layout: .four, photos: photos, goalIDs: [health.id, travel.id], createdOn: day(2027, 1, 1))
        XCTAssertEqual(board.mainArea(goals: [health, travel]), .healthAndBody)
        var travelFirst = travel
        travelFirst.priorityRank = 0
        XCTAssertEqual(board.mainArea(goals: [health, travelFirst]), .travel)
        XCTAssertEqual(board.mainArea(goals: []), .healthAndBody, "Sem metas: ordem das áreas")
        XCTAssertNil(Board(layout: .four, photos: [], goalIDs: [], createdOn: day(2027, 1, 1)).mainArea(goals: []))
    }

    // MARK: - Textos

    func testTextosEmPortuguesEInglesMarcadosProvisorios() {
        XCTAssertTrue(NotificationTexts.isProvisional)
        var texts = [NotificationTexts.dailyBoardTitle(), NotificationTexts.generalInviteTitle, NotificationTexts.generalInviteBody,
                     NotificationTexts.monthlyFocusTitle, NotificationTexts.monthlyFocusBody]
        texts += LifeArea.allCases.map(NotificationTexts.dailyBoardBody)
        for text in texts {
            XCTAssertFalse(text.ptBR.isEmpty)
            XCTAssertFalse(text.en.isEmpty)
            XCTAssertNotEqual(text.ptBR, text.en)
        }
        XCTAssertTrue(NotificationTexts.dailyBoardBody(area: .travel).ptBR.contains("Viagens"))
        XCTAssertTrue(NotificationTexts.dailyBoardBody(area: .travel).en.contains("Travel"))
    }

    /// Decisão 26: sem linguagem religiosa. O teste também prova que a busca acha a palavra quando ela existe.
    func testTextosSemLinguagemReligiosa() {
        let forbidden = ["deus", "god", "jesus", "oração", "prayer", "igreja", "church", "bíblia", "bible", "amém", "amen"]
        func hasForbidden(_ s: String) -> Bool {
            let words = s.lowercased().split { !$0.isLetter }.map(String.init)
            return words.contains { forbidden.contains($0) }
        }
        XCTAssertTrue(hasForbidden("Que Deus te abençoe"), "A busca precisa achar a palavra")
        var texts = [NotificationTexts.dailyBoardTitle(), NotificationTexts.generalInviteTitle, NotificationTexts.generalInviteBody,
                     NotificationTexts.monthlyFocusTitle, NotificationTexts.monthlyFocusBody]
        texts += LifeArea.allCases.map(NotificationTexts.dailyBoardBody)
        for text in texts {
            XCTAssertFalse(hasForbidden(text.ptBR), text.ptBR)
            XCTAssertFalse(hasForbidden(text.en), text.en)
        }
    }
}

private extension NotificationContent {
    var isMonthly: Bool { self == .monthlyFocusQuestion }
}
