import XCTest
@testable import LumeaCore

final class DailyBoardEngineTests: XCTestCase {
    let health = Goal(id: fixedID(1), area: .healthAndBody, text: "Emagrecer 10 kg", priorityRank: 1)
    let travel = Goal(id: fixedID(2), area: .travel, text: "Japão", priorityRank: 2)
    let career = Goal(id: fixedID(3), area: .career, text: "Promoção", priorityRank: 3)
    let start = day(2027, 1, 1)

    /// Reserva de `count` murais montados pelo `BoardAssembler`.
    func makePool(_ count: Int, goals: [Goal], focus: LifeArea?, createdOn: DayKey,
                  catalog: PhotoCatalog = makeCatalog(count: 30), seedBase: UInt64 = 0,
                  avoid: Set<String> = []) -> [Board] {
        var avoid = avoid
        var boards: [Board] = []
        let layouts: [BoardLayout] = [.four, .six, .nine]
        for i in 0..<count {
            let req = BoardAssemblyRequest(goals: goals, focusArea: focus, layout: layouts[i % 3], catalog: catalog,
                                           createdOn: createdOn, avoidPhotoIDs: avoid, seed: seedBase + UInt64(i))
            let board = try! BoardAssembler.assemble(req).get().board
            avoid.formUnion(board.photos.map(\.id))
            boards.append(board)
        }
        return boards
    }

    /// Resolve dia após dia, gravando o registro como o app faria.
    func run(days: Int, from first: DayKey, pool: [Board], goals: [Goal], log: inout DailyBoardLog) -> [Board?] {
        (0..<days).map { offset in
            let r = DailyBoardEngine.resolve(on: first.adding(days: offset), pool: pool, goals: goals, log: log)
            log = r.log
            return r.result.board
        }
    }

    func assertNoRepeatIn7Days(_ log: DailyBoardLog, file: StaticString = #filePath, line: UInt = #line) {
        let picks = log.picks
        for (i, pick) in picks.enumerated() {
            for other in picks[(i + 1)...] where pick.day.days(until: other.day) < 7 {
                XCTAssertNotEqual(pick.compositionKey, other.compositionKey,
                                  "Repetiu em menos de 7 dias: \(pick.day) e \(other.day)", file: file, line: line)
            }
        }
    }

    // MARK: - Simulação de 60 dias (pedido: sem repetição em 7 dias e ~50% de foco)

    func testSimulacaoDeSessentaDias() {
        let goals = [health, travel, career]
        let catalog = makeCatalog(count: 80)
        var pool = makePool(10, goals: goals, focus: .healthAndBody, createdOn: start, catalog: catalog)
        var lastGeneration = start
        var log = DailyBoardLog()
        var generations = 0
        var focusPhotos = 0, totalPhotos = 0

        for offset in 0..<60 {
            let today = start.adding(days: offset)
            let status = DailyBoardEngine.renewalStatus(on: today, pool: pool, log: log, lastGeneration: lastGeneration)
            if status.needsRenewal {
                generations += 1
                pool += makePool(10, goals: goals, focus: .healthAndBody, createdOn: today, catalog: catalog,
                                 seedBase: UInt64(1000 * generations), avoid: Set(pool.flatMap { $0.photos.map(\.id) }))
                lastGeneration = today
            }
            let r = DailyBoardEngine.resolve(on: today, pool: pool, goals: goals, log: log)
            log = r.log
            let board = try! XCTUnwrap(r.result.board)
            focusPhotos += board.photoCountByArea[.healthAndBody] ?? 0
            totalPhotos += board.photos.count
        }

        XCTAssertEqual(log.picks.count, 60)
        assertNoRepeatIn7Days(log)
        let share = Double(focusPhotos) / Double(totalPhotos)
        XCTAssertEqual(share, 0.5, accuracy: 0.1, "Proporção do foco: \(share)")
        XCTAssertGreaterThanOrEqual(generations, 3, "A renovação disparou ao longo dos 60 dias")
    }

    // MARK: - Determinismo e mural fixo no dia

    func testMesmaReservaMesmaDataMesmoMural() throws {
        let goals = [health, travel]
        let pool = makePool(8, goals: goals, focus: .travel, createdOn: start)
        let today = start.adding(days: 3)
        let app = DailyBoardEngine.resolve(on: today, pool: pool, goals: goals, log: DailyBoardLog())
        let widget = DailyBoardEngine.resolve(on: today, pool: pool.reversed(), goals: goals.reversed(), log: DailyBoardLog())
        XCTAssertEqual(app.result, widget.result, "Ordem das listas não importa")
        XCTAssertEqual(app.log, widget.log)
        // Os dados passam pelo disco (JSON) e dão o mesmo resultado.
        let reloaded = DailyBoardEngine.resolve(on: today, pool: try roundTrip(pool), goals: goals, log: try roundTrip(app.log))
        XCTAssertEqual(reloaded.result, app.result)
        XCTAssertFalse(reloaded.logChanged, "Escolha já guardada: nada a gravar")
    }

    func testMuralDeHojeFicaFixoAoReordenarOuAcrescentar() {
        var goals = [health, travel, career]
        var pool = makePool(8, goals: goals, focus: .healthAndBody, createdOn: start)
        let today = start.adding(days: 5)
        var log = DailyBoardLog()
        let first = DailyBoardEngine.resolve(on: today, pool: pool, goals: goals, log: log)
        log = first.log

        goals[2].priorityRank = 0   // reordena: Carreira vira a primeira
        pool += makePool(5, goals: goals, focus: .career, createdOn: today, seedBase: 500)
        let again = DailyBoardEngine.resolve(on: today, pool: pool, goals: goals, log: log)
        XCTAssertEqual(again.result, first.result)
        XCTAssertFalse(again.logChanged)
    }

    func testMuralDeHojeEscondidoOuApagadoTrocaNaHora() {
        let goals = [health, travel]
        var pool = makePool(8, goals: goals, focus: .travel, createdOn: start)
        let today = start.adding(days: 2)
        var log = DailyBoardLog()
        let first = DailyBoardEngine.resolve(on: today, pool: pool, goals: goals, log: log)
        log = first.log
        let shown = first.result.board!

        // Escondido.
        var hiddenPool = pool
        hiddenPool[hiddenPool.firstIndex { $0.id == shown.id }!].isHidden = true
        let afterHide = DailyBoardEngine.resolve(on: today, pool: hiddenPool, goals: goals, log: log)
        XCTAssertNotEqual(afterHide.result.board?.id, shown.id)
        XCTAssertNotNil(afterHide.result.board)
        XCTAssertTrue(afterHide.logChanged)
        XCTAssertEqual(afterHide.log.pick(on: today)?.boardID, afterHide.result.board?.id)

        // Apagado.
        pool.removeAll { $0.id == shown.id }
        let afterDelete = DailyBoardEngine.resolve(on: today, pool: pool, goals: goals, log: log)
        XCTAssertNotEqual(afterDelete.result.board?.id, shown.id)
        XCTAssertNotNil(afterDelete.result.board)
    }

    func testDiasSemAberturaSaoPreenchidosParaNaoRepetir() {
        let goals = [health, travel]
        let pool = makePool(8, goals: goals, focus: .travel, createdOn: start)
        var log = DailyBoardLog()
        _ = run(days: 3, from: start, pool: pool, goals: goals, log: &log)
        // App fechado por 4 dias; abre no dia 8.
        let r = DailyBoardEngine.resolve(on: start.adding(days: 7), pool: pool, goals: goals, log: log)
        XCTAssertEqual(r.log.picks.count, 8)
        assertNoRepeatIn7Days(r.log)
    }

    func testPreviaNaoGravaEBateComODiaDeVerdade() {
        let goals = [health, travel]
        let pool = makePool(9, goals: goals, focus: .healthAndBody, createdOn: start)
        var log = DailyBoardLog()
        _ = run(days: 4, from: start, pool: pool, goals: goals, log: &log)
        let saved = log
        let preview = DailyBoardEngine.preview(from: start.adding(days: 4), through: start.adding(days: 6),
                                               pool: pool, goals: goals, log: log)
        XCTAssertEqual(log, saved)
        let real = run(days: 3, from: start.adding(days: 4), pool: pool, goals: goals, log: &log)
        XCTAssertEqual(preview.map(\.result.board), real)
    }

    // MARK: - Peso pelo ranking

    func testMuralDaMetaMaisImportanteSaiMais() {
        // Dois grupos de murais: só de Saúde (peso 2) e só de Viagens (peso 1). Sem foco.
        let goals = [health, travel]
        let healthOnly = makePool(10, goals: [health], focus: nil, createdOn: start)
        let travelOnly = makePool(10, goals: [travel], focus: nil, createdOn: start, seedBase: 100)
        let pool = healthOnly + travelOnly
        var log = DailyBoardLog()
        let shown = run(days: 300, from: start, pool: pool, goals: goals, log: &log).compactMap { $0 }
        let healthDays = shown.filter { $0.goalIDs.contains(health.id) }.count
        XCTAssertGreaterThan(healthDays, shown.count / 2, "Saúde: \(healthDays) de \(shown.count)")
        XCTAssertLessThan(healthDays, shown.count, "Viagens ainda aparece")
        assertNoRepeatIn7Days(log)
    }

    // MARK: - Bordas

    func testReservaVaziaDevolveSemMuralComMotivo() {
        let r = DailyBoardEngine.resolve(on: start, pool: [], goals: [health], log: DailyBoardLog())
        XCTAssertEqual(r.result, .none(.emptyPool))
        XCTAssertFalse(r.logChanged)
        var hidden = makePool(2, goals: [health], focus: nil, createdOn: start)
        for i in hidden.indices { hidden[i].isHidden = true }
        XCTAssertEqual(DailyBoardEngine.resolve(on: start, pool: hidden, goals: [health], log: DailyBoardLog()).result,
                       .none(.allHidden))
        let future = makePool(2, goals: [health], focus: nil, createdOn: start.adding(days: 10))
        XCTAssertEqual(DailyBoardEngine.resolve(on: start, pool: future, goals: [health], log: DailyBoardLog()).result,
                       .none(.noBoardOnThisDate))
        XCTAssertEqual(DailyBoardEngine.resolve(on: start, pool: future, goals: [], log: DailyBoardLog()).result,
                       .none(.noBoardOnThisDate))
    }

    func testUmaMetaSoOMuralDoDiaAindaMuda() {
        let pool = makePool(7, goals: [travel], focus: nil, createdOn: start)
        var log = DailyBoardLog()
        let shown = run(days: 30, from: start, pool: pool, goals: [travel], log: &log).map { $0!.id }
        for i in 1..<shown.count { XCTAssertNotEqual(shown[i], shown[i - 1], "Dia \(i) repetiu o de ontem") }
        assertNoRepeatIn7Days(log)
    }

    func testPoucasComposicoesNuncaRepeteOntem() {
        let pool = makePool(2, goals: [travel], focus: nil, createdOn: start)
        var log = DailyBoardLog()
        let shown = run(days: 20, from: start, pool: pool, goals: [travel], log: &log).map { $0!.id }
        for i in 1..<shown.count { XCTAssertNotEqual(shown[i], shown[i - 1]) }
        // Com 1 mural só, não há como mudar: sai sempre ele, sem travar.
        let single = makePool(1, goals: [travel], focus: nil, createdOn: start)
        var log2 = DailyBoardLog()
        XCTAssertEqual(Set(run(days: 5, from: start, pool: single, goals: [travel], log: &log2).map { $0!.id }).count, 1)
    }

    func testMetaApagadaNaoQuebraOPeso() {
        let pool = makePool(4, goals: [health, travel], focus: nil, createdOn: start)
        var log = DailyBoardLog()
        XCTAssertEqual(run(days: 4, from: start, pool: pool, goals: [], log: &log).compactMap { $0 }.count, 4)
    }

    // MARK: - Renovação

    func testRenovaCom14DiasDesdeAUltimaGeracao() {
        let pool = makePool(20, goals: [health], focus: nil, createdOn: start)
        let log = DailyBoardLog()
        XCTAssertFalse(DailyBoardEngine.renewalStatus(on: start.adding(days: 13), pool: pool, log: log,
                                                      lastGeneration: start).needsRenewal)
        let status = DailyBoardEngine.renewalStatus(on: start.adding(days: 14), pool: pool, log: log, lastGeneration: start)
        XCTAssertEqual(status.reasons, [.daysSinceLastGeneration(14)])
        // Sem data guardada, vale a criação do mural mais novo.
        XCTAssertEqual(DailyBoardEngine.renewalStatus(on: start.adding(days: 14), pool: pool, log: log,
                                                      lastGeneration: nil).reasons, [.daysSinceLastGeneration(14)])
    }

    func testRenovaComMenosDeTresNaoVistosDesdeAGeracao() {
        let goals = [health]
        let pool = makePool(7, goals: goals, focus: nil, createdOn: start)
        var log = DailyBoardLog()
        _ = run(days: 4, from: start, pool: pool, goals: goals, log: &log)   // 4 vistos, 3 não vistos
        XCTAssertFalse(DailyBoardEngine.renewalStatus(on: start.adding(days: 3), pool: pool, log: log,
                                                      lastGeneration: start).needsRenewal)
        _ = run(days: 1, from: start.adding(days: 4), pool: pool, goals: goals, log: &log) // 5 vistos, 2 não vistos
        XCTAssertEqual(DailyBoardEngine.renewalStatus(on: start.adding(days: 4), pool: pool, log: log,
                                                      lastGeneration: start).reasons, [.fewUnseenBoards(2)])
    }

    func testVistosAntesDaGeracaoContamComoNaoVistos() {
        let goals = [health]
        let pool = makePool(5, goals: goals, focus: nil, createdOn: start)
        var log = DailyBoardLog()
        _ = run(days: 5, from: start, pool: pool, goals: goals, log: &log)
        // Gerou de novo no dia 5: o que apareceu antes não conta.
        XCTAssertFalse(DailyBoardEngine.renewalStatus(on: start.adding(days: 5), pool: pool, log: log,
                                                      lastGeneration: start.adding(days: 5)).needsRenewal)
    }

    func testRenovaComReservaVazia() {
        XCTAssertEqual(DailyBoardEngine.renewalStatus(on: start, pool: [], log: DailyBoardLog(), lastGeneration: nil).reasons,
                       [.emptyPool])
    }

    // MARK: - Registro

    func testRegistroUmaEscolhaPorDiaECodable() throws {
        var log = DailyBoardLog()
        log.record(DailyPick(day: start, boardID: fixedID(1), compositionKey: "a"))
        log.record(DailyPick(day: start, boardID: fixedID(2), compositionKey: "b"))
        log.record(DailyPick(day: start.adding(days: -3), boardID: fixedID(3), compositionKey: "c"))
        XCTAssertEqual(log.picks.map(\.boardID), [fixedID(3), fixedID(2)])
        XCTAssertEqual(try roundTrip(log), log)
        log.prune(before: start)
        XCTAssertEqual(log.picks.count, 1)
    }
}
