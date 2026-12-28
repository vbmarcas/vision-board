import XCTest
@testable import LumeaCore

final class LifeAreaTests: XCTestCase {
    /// Rodada 10 (decisão 56): 12 áreas, das metas mais comuns às menos comuns.
    func testDozeAreasNaOrdemDaDecisao56() {
        XCTAssertEqual(LifeArea.allCases.map(\.name.ptBR), [
            "Saúde e corpo", "Finanças e conquistas", "Carreira", "Amor", "Viagens", "Autocuidado e beleza",
            "Família e amigos", "Casa", "Estudos", "Espiritualidade", "Desenvolvimento pessoal", "Lazer e hobbies",
        ])
    }

    func testTodaAreaTemNomeEmPortuguesEIngles() {
        for area in LifeArea.allCases {
            XCTAssertFalse(area.name.ptBR.isEmpty, "\(area) sem nome em PT-BR")
            XCTAssertFalse(area.name.en.isEmpty, "\(area) sem nome em EN")
        }
        XCTAssertEqual(LifeArea.travel.name.en, "Travel")
    }

    /// Os ids ficam salvos nos dados da pessoa: este teste trava a identidade.
    func testIdsSalvosNaoMudam() {
        XCTAssertEqual(LifeArea.allCases.map(\.rawValue), [
            "health_body", "finances", "career", "love", "travel", "self_care",
            "family", "home", "studies", "spirituality", "personal_growth", "leisure",
        ])
    }
}

final class DayKeyTests: XCTestCase {
    func testContaDeDiasIdaEVolta() {
        XCTAssertEqual(day(1970, 1, 1).dayNumber, 0)
        XCTAssertEqual(day(2026, 12, 10).dayNumber, 20_797)
        for n in stride(from: -800_000, through: 800_000, by: 997) {
            XCTAssertEqual(DayKey(dayNumber: n).dayNumber, n)
        }
    }

    func testDataInexistenteEAnoBissexto() {
        XCTAssertNil(DayKey(year: 2027, month: 2, day: 29))
        XCTAssertNotNil(DayKey(year: 2028, month: 2, day: 29))
        XCTAssertNil(DayKey(year: 2026, month: 13, day: 1))
        XCTAssertEqual(day(2028, 2, 28).adding(days: 1), day(2028, 2, 29))
        XCTAssertEqual(day(2026, 12, 31).adding(days: 1), day(2027, 1, 1))
    }

    func testSemanaComecaNaSegunda() {
        // 07/12/2026 é segunda; 13/12/2026 é domingo.
        XCTAssertEqual(day(2026, 12, 7).weekIndex, day(2026, 12, 13).weekIndex)
        XCTAssertEqual(day(2026, 12, 13).weekIndex + 1, day(2026, 12, 14).weekIndex)
    }

    func testDiaAPartirDeDataUsaOCalendarioDado() {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "America/Sao_Paulo")!
        // 10/12/2026 23:30 em São Paulo = 11/12/2026 02:30 UTC.
        let date = Date(timeIntervalSince1970: TimeInterval(20_798 * 86_400 + 2 * 3600 + 1800))
        XCTAssertEqual(DayKey(date: date, calendar: cal), day(2026, 12, 10))
        cal.timeZone = TimeZone(identifier: "UTC")!
        XCTAssertEqual(DayKey(date: date, calendar: cal), day(2026, 12, 11))
    }
}

final class GoalTests: XCTestCase {
    func testSonhoMetaPlanoECodable() throws {
        let dream = Dream(id: fixedID(1), area: .travel, text: "Conhecer o Japão")
        let goal = Goal(
            id: fixedID(2), dreamID: dream.id, area: .travel, text: "Viajar ao Japão em 2027",
            priorityRank: 1, targetDate: day(2027, 10, 1),
            plan: ActionPlan(
                oneTimeActions: [OneTimeAction(id: fixedID(3), title: "Tirar o passaporte", date: day(2027, 1, 15))],
                recurringActions: [RecurringAction(id: fixedID(4), title: "Guardar R$ 500", frequency: .monthly,
                                                   amountPerOccurrence: 500, targetTotal: 3000)]
            )
        )
        XCTAssertEqual(try roundTrip(dream), dream)
        XCTAssertEqual(try roundTrip(goal), goal)
        XCTAssertEqual(goal.dreamID, dream.id)
    }

    func testMetaSemAcaoNaoTemProgressoFalso() {
        let goal = Goal(area: .career, text: "Ser promovida", priorityRank: 1)
        XCTAssertTrue(goal.plan.isEmpty)
        XCTAssertNil(goal.progress)
    }

    func testMetaSemDataAlvo() throws {
        let goal = Goal(area: .spirituality, text: "Meditar mais", priorityRank: 2)
        XCTAssertNil(goal.targetDate)
        XCTAssertEqual(try roundTrip(goal), goal)
    }

    func testProgressoDaMetaJuntaPontuaisERecorrentesComAlvo() {
        var saving = RecurringAction(title: "Guardar", frequency: .monthly, amountPerOccurrence: 500, targetTotal: 2000)
        saving.markDone(on: day(2027, 1, 5)) // 25%
        let habit = RecurringAction(title: "Meditar", frequency: .daily) // sem alvo: não conta
        let goal = Goal(area: .travel, text: "Japão", priorityRank: 1, plan: ActionPlan(
            oneTimeActions: [OneTimeAction(title: "Passaporte", isDone: true), OneTimeAction(title: "Roteiro")],
            recurringActions: [saving, habit]
        ))
        // (1 + 0 + 0,25) / 3
        XCTAssertEqual(goal.progress!, 1.25 / 3, accuracy: 1e-9)
    }

    func testAcaoPontualFeitaENaoFeita() throws {
        var action = OneTimeAction(title: "Marcar nutricionista")
        XCTAssertFalse(action.isDone)
        XCTAssertNil(action.date)
        action.isDone = true
        XCTAssertEqual(try roundTrip(action), action)
    }
}

final class RecurringActionTests: XCTestCase {
    func testGuardarQuinhentosPorMesAteTresMil() {
        var a = RecurringAction(title: "Guardar R$ 500", frequency: .monthly, amountPerOccurrence: 500, targetTotal: 3000)
        XCTAssertEqual(a.progress, 0)
        a.markDone(on: day(2027, 1, 10))
        a.markDone(on: day(2027, 2, 10))
        XCTAssertEqual(a.accumulated, 1000)
        XCTAssertEqual(a.progress!, 1000.0 / 3000.0, accuracy: 1e-9)
    }

    func testMarcarDuasVezesNoMesmoPeriodoNaoSoma() {
        var a = RecurringAction(title: "Guardar", frequency: .monthly, amountPerOccurrence: 500, targetTotal: 3000)
        XCTAssertTrue(a.markDone(on: day(2027, 1, 1)))
        XCTAssertFalse(a.markDone(on: day(2027, 1, 31)))
        XCTAssertEqual(a.accumulated, 500)

        var weekly = RecurringAction(title: "Revisão", frequency: .weekly)
        weekly.markDone(on: day(2026, 12, 7))      // segunda
        XCTAssertFalse(weekly.markDone(on: day(2026, 12, 13))) // domingo, mesma semana
        XCTAssertTrue(weekly.markDone(on: day(2026, 12, 14)))  // segunda seguinte

        var daily = RecurringAction(title: "Meditar", frequency: .daily)
        daily.markDone(on: day(2026, 12, 10))
        XCTAssertTrue(daily.isDone(inPeriodOf: day(2026, 12, 10)))
        XCTAssertFalse(daily.isDone(inPeriodOf: day(2026, 12, 11)))
        daily.unmarkDone(inPeriodOf: day(2026, 12, 10))
        XCTAssertTrue(daily.completions.isEmpty)
    }

    func testVezesPorPeriodoTreinarTresPorSemana() throws {
        var a = RecurringAction(title: "Treinar", frequency: .weekly, timesPerPeriod: 3)
        XCTAssertTrue(a.markDone(on: day(2026, 12, 7)))
        XCTAssertTrue(a.markDone(on: day(2026, 12, 9)))
        XCTAssertFalse(a.isDone(inPeriodOf: day(2026, 12, 9)))
        XCTAssertTrue(a.markDone(on: day(2026, 12, 9)), "Duas vezes no mesmo dia contam")
        XCTAssertTrue(a.isDone(inPeriodOf: day(2026, 12, 13)))
        XCTAssertFalse(a.markDone(on: day(2026, 12, 11)), "Além do alvo não soma")
        XCTAssertEqual(a.count(inPeriodOf: day(2026, 12, 7)), 3)
        XCTAssertTrue(a.markDone(on: day(2026, 12, 14)), "Semana nova recomeça")
        a.unmarkDone(inPeriodOf: day(2026, 12, 8))
        XCTAssertEqual(a.count(inPeriodOf: day(2026, 12, 8)), 2)
        XCTAssertEqual(try roundTrip(a), a)
    }

    func testVezesPorPeriodoComValorSomaCadaVez() {
        var a = RecurringAction(title: "Guardar", frequency: .monthly, timesPerPeriod: 2,
                                amountPerOccurrence: 250, targetTotal: 1000)
        for d in [1, 15, 20] { a.markDone(on: day(2027, 1, d)) }
        XCTAssertEqual(a.accumulated, 500)
        XCTAssertEqual(a.progress, 0.5)
    }

    func testVezesPorPeriodoPadraoUmEMinimoUm() throws {
        XCTAssertEqual(RecurringAction(title: "x", frequency: .daily).timesPerPeriod, 1)
        XCTAssertEqual(RecurringAction(title: "x", frequency: .daily, timesPerPeriod: 0).timesPerPeriod, 1)
        var a = RecurringAction(title: "x", frequency: .daily, timesPerPeriod: 2)
        a.timesPerPeriod = -5
        XCTAssertEqual(a.timesPerPeriod, 1)
        // Dado salvo sem o campo (formato antigo) lê com o padrão 1.
        let json = #"{"id":"00000000-0000-0000-0000-000000000001","title":"Meditar","frequency":"daily","completions":[]}"#
        let decoded = try JSONDecoder().decode(RecurringAction.self, from: Data(json.utf8))
        XCTAssertEqual(decoded.timesPerPeriod, 1)
    }

    func testRecorrenteSemValor() throws {
        var a = RecurringAction(title: "Meditar 10 minutos", frequency: .daily, targetTotal: 3000)
        a.markDone(on: day(2026, 12, 10))
        XCTAssertNil(a.amountPerOccurrence)
        XCTAssertNil(a.accumulated)
        XCTAssertNil(a.progress)
        XCTAssertEqual(a.completions.count, 1)
        XCTAssertEqual(try roundTrip(a), a)
    }

    func testValorSemTotalAlvoAcumulaMasNaoTemProgresso() {
        var a = RecurringAction(title: "Guardar", frequency: .weekly, amountPerOccurrence: 100)
        a.markDone(on: day(2026, 12, 10))
        XCTAssertEqual(a.accumulated, 100)
        XCTAssertNil(a.progress)
    }

    func testTotalAlvoJaAtingidoParaEmCemPorCento() {
        var a = RecurringAction(title: "Guardar", frequency: .monthly, amountPerOccurrence: 500, targetTotal: 1000)
        for m in 1...5 { a.markDone(on: day(2027, m, 1)) }
        XCTAssertEqual(a.accumulated, 2500)
        XCTAssertEqual(a.progress, 1)
    }

    func testTotalAlvoZeroNaoDivide() {
        var a = RecurringAction(title: "x", frequency: .daily, amountPerOccurrence: 1, targetTotal: 0)
        a.markDone(on: day(2026, 1, 1))
        XCTAssertNil(a.progress)
    }

    func testInicializadorTambemTiraDuplicatasDoPeriodo() {
        let a = RecurringAction(title: "x", frequency: .monthly, amountPerOccurrence: 1,
                                completions: [day(2027, 1, 1), day(2027, 1, 20), day(2027, 2, 1)])
        XCTAssertEqual(a.completions, [day(2027, 1, 1), day(2027, 2, 1)])
    }
}

final class GoalRankingTests: XCTestCase {
    func testPesoMaiorParaPrioridadeMaior() {
        let a = Goal(id: fixedID(1), area: .travel, text: "a", priorityRank: 1)
        let b = Goal(id: fixedID(2), area: .career, text: "b", priorityRank: 2)
        let c = Goal(id: fixedID(3), area: .love, text: "c", priorityRank: 3)
        let w = GoalRanking.weights([c, a, b])
        XCTAssertEqual(w[a.id], 3)
        XCTAssertEqual(w[b.id], 2)
        XCTAssertEqual(w[c.id], 1)
        XCTAssertEqual(GoalRanking.ordered([c, a, b]).map(\.id), [a.id, b.id, c.id])
    }

    func testRankingComEmpates() {
        let a = Goal(id: fixedID(1), area: .travel, text: "a", priorityRank: 1)
        let b = Goal(id: fixedID(2), area: .finances, text: "b", priorityRank: 2)
        let c = Goal(id: fixedID(3), area: .career, text: "c", priorityRank: 2)
        let d = Goal(id: fixedID(4), area: .love, text: "d", priorityRank: 5)
        let w = GoalRanking.weights([a, b, c, d])
        XCTAssertEqual(w[a.id], 3)
        XCTAssertEqual(w[b.id], 2)
        XCTAssertEqual(w[c.id], 2, "Empatadas pesam igual")
        XCTAssertEqual(w[d.id], 1, "Buraco no ranking (sem 3 e 4) não zera o peso")
        // Ordem estável nos empates, seja qual for a ordem de entrada.
        let order1 = GoalRanking.ordered([d, c, b, a]).map(\.id)
        let order2 = GoalRanking.ordered([b, a, d, c]).map(\.id)
        XCTAssertEqual(order1, order2)
        XCTAssertEqual(order1, [a.id, b.id, c.id, d.id]) // Finanças vem antes de Carreira na lista de áreas
    }

    func testTodasEmpatadasEUmaSo() {
        let goals = (1...3).map { Goal(id: fixedID($0), area: .home, text: "\($0)", priorityRank: 1) }
        XCTAssertEqual(Set(GoalRanking.weights(goals).values), [1])
        XCTAssertEqual(GoalRanking.weights([goals[0]])[goals[0].id], 1)
        XCTAssertTrue(GoalRanking.weights([]).isEmpty)
    }

    func testPesoDaAreaEOMaiorDasSuasMetas() {
        let a = Goal(area: .travel, text: "a", priorityRank: 1)
        let b = Goal(area: .career, text: "b", priorityRank: 2)
        let c = Goal(area: .travel, text: "c", priorityRank: 3)
        let w = GoalRanking.areaWeights([a, b, c])
        XCTAssertEqual(w[.travel], 3)
        XCTAssertEqual(w[.career], 2)
    }
}

final class FocusAndBoardModelTests: XCTestCase {
    func testUmaAreaPorMes() throws {
        var schedule = FocusSchedule()
        schedule.setFocus(.healthAndBody, for: month(2027, 1))
        schedule.setFocus(.finances, for: month(2027, 1))
        schedule.setFocus(.travel, for: month(2027, 2))
        XCTAssertEqual(schedule.entries.count, 2)
        XCTAssertEqual(schedule.focus(for: month(2027, 1)), .finances)
        XCTAssertEqual(schedule.focus(on: day(2027, 2, 28)), .travel)
        XCTAssertNil(schedule.focus(for: month(2027, 3)))
        XCTAssertEqual(try roundTrip(schedule), schedule)
        // Dados salvos com dois focos no mesmo mês (arquivo antigo ou corrompido) viram um só.
        let messy = FocusSchedule(entries: [MonthlyFocus(month: month(2027, 1), area: .love),
                                            MonthlyFocus(month: month(2027, 1), area: .home)])
        XCTAssertEqual(messy.entries, [MonthlyFocus(month: month(2027, 1), area: .home)])
    }

    func testMuralCodableComTodasAsMarcas() throws {
        let board = Board(
            id: fixedID(9), layout: .six,
            photos: (0..<6).map { PhotoRef(id: "p\($0)", area: .travel) },
            goalIDs: [fixedID(1), fixedID(2)], affirmation: "Eu vivo a viagem dos meus sonhos.",
            createdOn: day(2026, 12, 10), isPinned: true, isHidden: false
        )
        XCTAssertEqual(try roundTrip(board), board)
        XCTAssertEqual(BoardLayout.allCases.map(\.photoCount), [4, 6, 9])
    }

    func testComposicaoIgnoraOrdemDasFotos() {
        let p = (0..<4).map { PhotoRef(id: "p\($0)", area: .home) }
        let a = Board(layout: .four, photos: p, goalIDs: [], createdOn: day(2026, 1, 1))
        let b = Board(layout: .four, photos: p.reversed(), goalIDs: [], createdOn: day(2026, 1, 2))
        XCTAssertEqual(a.compositionKey, b.compositionKey)
        var c = b
        c.affirmation = "outra"
        XCTAssertNotEqual(a.compositionKey, c.compositionKey)
    }

    func testCatalogoTiraFotosRepetidas() {
        let catalog = PhotoCatalog([.home: ["a", "b", "a"]])
        XCTAssertEqual(catalog.photos(in: .home).map(\.id), ["a", "b"])
        XCTAssertEqual(catalog.photos(in: .love), [])
        XCTAssertEqual(catalog.totalCount, 2)
    }
}

final class SeededRandomTests: XCTestCase {
    func testMesmaSementeMesmaSequencia() {
        var a = SeededRandom(seed: 42)
        var b = SeededRandom(seed: 42)
        XCTAssertEqual((0..<10).map { _ in a.next() }, (0..<10).map { _ in b.next() })
        // Valor travado: se o algoritmo mudar, o mural do dia de todo mundo muda.
        var c = SeededRandom(seed: 0)
        XCTAssertEqual(c.next(), 0xE220_A839_7B1D_CDAF)
        XCTAssertEqual(StableHash.fnv1a("a"), 0xAF63_DC4C_8601_EC8C)
    }

    func testSorteioComPesoRespeitaPesos() {
        var rng = SeededRandom(seed: 7)
        var counts = [0, 0, 0]
        for _ in 0..<30_000 { counts[rng.weightedIndex([3, 1, 0])!] += 1 }
        XCTAssertEqual(counts[2], 0, "Peso zero nunca sai")
        XCTAssertEqual(Double(counts[0]) / Double(counts[1]), 3, accuracy: 0.25)
        XCTAssertNil(rng.weightedIndex([0, 0]))
        XCTAssertNil(rng.weightedIndex([]))
    }
}
