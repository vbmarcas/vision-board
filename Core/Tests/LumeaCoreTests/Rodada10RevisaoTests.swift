import XCTest
@testable import LumeaCore

/// Rodada 10: o que a revisão independente achou nas telas novas, cada achado com o seu teste.
final class Rodada10RevisaoTests: XCTestCase {
    /// Quarta-feira.
    private let today = DayKey(year: 2026, month: 12, day: 23)!
    private var monday: DayKey { today.adding(days: -2) }

    private func goal(_ n: Int = 1, _ area: LifeArea = .studies, tasks: [OneTimeAction] = [], habits: [RecurringAction] = [],
                      created: DayKey? = nil) -> Goal {
        Goal(id: fixedID(n), area: area, text: "Meta \(n)", priorityRank: n,
             plan: ActionPlan(oneTimeActions: tasks, recurringActions: habits), createdOn: created)
    }

    private func photos(_ area: LifeArea, _ range: Range<Int>) -> [UserPhoto] {
        range.map { UserPhoto(id: fixedID(1000 + $0), area: area, addedOn: today) }
    }

    private var packCatalog: SubthemeCatalog {
        SubthemeCatalog(Dictionary(uniqueKeysWithValues: ImageSubthemes.all.map { sub in
            (sub.id, (1...4).map { "pack:\(sub.id)-0\($0)" })
        }))
    }

    private func generate(_ areas: [LifeArea], _ mine: [UserPhoto], _ choice: BoardPhotoChoice = .onlyMine,
                          _ count: BoardGeneration.Count = .allMyPhotos, layout: BoardGeneration.LayoutChoice = .automatic,
                          boards: [Board] = [], seed: UInt64 = 3) -> BoardGeneration.Outcome {
        BoardGeneration.generate(BoardGeneration.Request(areas: areas, count: count, layout: layout, goals: [],
                                                         source: packCatalog.withUserPhotos(mine, choice: choice),
                                                         existingBoards: boards, today: today, seed: seed))
    }

    // MARK: - Marcações

    /// Treinou 4 vezes, depois mudou para 2 vezes por semana: as 4 continuam depois de fechar e abrir o app.
    func testDiminuirAsVezesNaoApagaOQueElaJaFez() throws {
        var habit = RecurringAction(title: "Treinar", frequency: .weekly, timesPerPeriod: 4)
        for offset in -7 ... -4 { habit.markDone(on: today.adding(days: offset)) }
        XCTAssertEqual(habit.completions.count, 4)
        habit.timesPerPeriod = 2
        let reopened = try roundTrip(habit)
        XCTAssertEqual(reopened, habit)
        XCTAssertEqual(reopened.completions.count, 4)
        // Marcar continua com o limite novo.
        var marking = reopened
        XCTAssertTrue(marking.markDone(on: today))
        XCTAssertTrue(marking.markDone(on: today))
        XCTAssertFalse(marking.markDone(on: today))
    }

    /// Na conta: a semana antiga, com mais marcas que o limite novo, fica inteira; e a mesma vez marcada nos dois aparelhos conta uma.
    func testJuntarDoisAparelhosGuardaAsMarcasAntigas() {
        var known = AppSnapshot()
        var habit = RecurringAction(title: "Treinar", frequency: .weekly, timesPerPeriod: 4)
        for offset in -7 ... -4 { habit.markDone(on: today.adding(days: offset)) }
        known.goals = [goal(habits: [habit])]
        var here = known, there = known
        here.goals[0].plan.recurringActions[0].timesPerPeriod = 1
        here.goals[0].plan.recurringActions[0].markDone(on: today)
        there.goals[0].plan.recurringActions[0].markDone(on: today.adding(days: -1))
        let merged = SnapshotMerge.merge(base: known, local: here, remote: there).goals[0].plan.recurringActions[0]
        XCTAssertEqual(merged.timesPerPeriod, 1)
        XCTAssertEqual(merged.count(inPeriodOf: today.adding(days: -7)), 4, "a semana passada não perde nada")
        XCTAssertEqual(merged.count(inPeriodOf: today), 1, "uma vez por semana, marcada nos dois: uma")
    }

    // MARK: - Revisão da semana

    /// A meta nasceu na quarta: na revisão de domingo, 5 dias, e não 7. Nascida no sábado, espera a semana que vem.
    func testARevisaoNaoCobraDiasAntesDaMeta() {
        let sunday = today.adding(days: 4)
        let habits = [RecurringAction(title: "Ler", frequency: .daily), RecurringAction(title: "Treinar", frequency: .weekly, timesPerPeriod: 6)]
        let born = goal(habits: habits, created: today)
        XCTAssertEqual(WeeklyReview.goals([born], today: sunday).count, 1)
        XCTAssertEqual(WeeklyReview.week(of: born, today: sunday).habits.map(\.expected), [5, 5])
        let old = goal(habits: habits, created: today.adding(days: -30))
        XCTAssertEqual(WeeklyReview.week(of: old, today: sunday).habits.map(\.expected), [7, 6])
        XCTAssertEqual(WeeklyReview.week(of: goal(habits: habits), today: sunday).habits.map(\.expected), [7, 6], "dado antigo, sem o dia em que nasceu")
        let fresh = goal(habits: habits, created: sunday.adding(days: -1))
        XCTAssertTrue(WeeklyReview.goals([fresh], today: sunday).isEmpty)
        XCTAssertEqual(WeeklyReview.goals([fresh], today: sunday.adding(days: 7)).count, 1)
    }

    /// Sem nada para rever neste domingo, o aviso espera o outro.
    func testOLembreteDaRevisaoEsperaAMetaTerUmaSemana() {
        let sunday = today.adding(days: 4)
        let fresh = goal(habits: [RecurringAction(title: "Ler", frequency: .daily)], created: sunday.adding(days: -1))
        let plan = ReviewReminder.plan(today: sunday, now: TimeOfDay(hour: 9, minute: 0)!, settings: AppSettings(), goals: [fresh],
                                       canReview: true)
        XCTAssertEqual(plan?.day, sunday.adding(days: 7))
    }

    // MARK: - "Só as minhas"

    func testSoAsMinhasPedeFotosParaUmMural() {
        XCTAssertFalse(MyPhotosOnly.canTurnOn(photos(.travel, 0..<3)))
        XCTAssertTrue(MyPhotosOnly.canTurnOn(photos(.travel, 0..<4)))
        XCTAssertEqual(MyPhotosOnly.blocker([]), .noPhotos)
        XCTAssertEqual(MyPhotosOnly.blocker([UserPhoto(id: fixedID(1), area: nil, addedOn: today)]), .withoutArea)
        XCTAssertEqual(MyPhotosOnly.blocker(photos(.travel, 0..<3)), .few(missing: 1))
        XCTAssertNil(MyPhotosOnly.blocker(photos(.travel, 0..<4)))
    }

    /// Com a escolha ligada e nenhum mural só dela, Hoje, o widget e a tela de bloqueio continuam com os que existem.
    func testATrocaDoDiaNuncaFicaVazia() {
        let mixed = (1...3).map { n in
            Board(id: fixedID(n), layout: .four, photos: (0..<4).map { PhotoRef(id: "pack:x-\(n)\($0)", area: .travel) }, goalIDs: [],
                  createdOn: monday, area: .travel)
        }
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .paid, boards: mixed, choice: .onlyMine).count, 3)
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .free, boards: mixed, choice: .onlyMine).count, 1)
        let own = Board(id: fixedID(9), layout: .four, photos: photos(.travel, 0..<4).map { PhotoRef(id: $0.photoID, area: .travel) },
                        goalIDs: [], createdOn: monday, area: .travel)
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .paid, boards: mixed + [own], choice: .onlyMine).map(\.id), [own.id])
        var hidden = own
        hidden.isHidden = true
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .free, boards: mixed + [hidden], choice: .onlyMine).count, 1,
                       "o único só dela está escondido")
    }

    // MARK: - Gerar murais

    /// "Usar todas as minhas fotos", só com as dela: de 4 a 40 fotos, em 1 ou 7 áreas, nenhuma fica de fora.
    func testUsarTodasNaoDeixaFotoDeFora() {
        for total in 4...40 {
            let mine = photos(.travel, 0..<total)
            let outcome = generate([.travel], mine)
            let used = outcome.boards.flatMap(\.photos).map(\.id)
            XCTAssertEqual(Set(used), Set(mine.map(\.photoID)), "\(total) fotos")
            XCTAssertLessThanOrEqual(used.count - total, 3, "\(total) fotos: quase nenhuma repetida entre murais")
            XCTAssertTrue(outcome.boards.allSatisfy { Set($0.photos.map(\.id)).count == $0.photos.count }, "sem repetir no mesmo mural")
        }
        // Áreas de tamanhos bem diferentes.
        let areas: [LifeArea] = [.travel, .career, .love, .home, .studies, .selfCare, .family]
        let sizes = [23, 1, 2, 9, 1, 5, 3]
        var mine: [UserPhoto] = []
        for (area, size) in zip(areas, sizes) { mine += photos(area, mine.count..<(mine.count + size)) }
        for choice in [BoardPhotoChoice.onlyMine, .mixed] {
            for seed in UInt64(1)...5 {
                let outcome = generate(areas, mine, choice, seed: seed)
                XCTAssertTrue(Set(mine.map(\.photoID)).isSubset(of: Set(outcome.boards.flatMap(\.photos).map(\.id))),
                              "\(choice), semente \(seed)")
            }
        }
    }

    func testOsFormatosSomamAsFotosDela() {
        XCTAssertEqual(BoardGeneration.exactLayouts(4), [.four])
        XCTAssertEqual(BoardGeneration.exactLayouts(5), [.four, .four], "um de 6 não enche com 5")
        XCTAssertEqual(BoardGeneration.exactLayouts(7), [.four, .four], "passa 1; com um de 6 passariam 3")
        XCTAssertEqual(BoardGeneration.exactLayouts(8), [.four, .four])
        XCTAssertEqual(BoardGeneration.exactLayouts(9), [.nine])
        XCTAssertEqual(BoardGeneration.exactLayouts(10), [.six, .four])
        XCTAssertEqual(BoardGeneration.exactLayouts(23), [.nine, .six, .four, .four])
        XCTAssertEqual(BoardGeneration.exactLayouts(500).count, BoardGeneration.maxBoards)
    }

    /// Com 4 fotos só cabe um mural: pedir 3 dá 1, e pedir de novo não dá outro igual.
    func testNuncaDoisMuraisComAsMesmasFotos() {
        let mine = photos(.travel, 0..<4)
        let first = generate([.travel], mine, .onlyMine, .three)
        XCTAssertEqual(first.boards.count, 1)
        XCTAssertEqual(first.repeated, 2)
        let again = generate([.travel], mine, .onlyMine, .three, boards: first.boards, seed: 8)
        XCTAssertTrue(again.boards.isEmpty)
        XCTAssertEqual(again.repeated, 3)
        XCTAssertEqual(again.missingPhotos, 0)
        // Com o pacote completando, saem os 3.
        XCTAssertEqual(generate([.travel], mine, .mixed, .three).boards.count, 3)
        for total in 5...12 {
            let boards = generate([.travel], photos(.travel, 0..<total), .onlyMine, .boards(5)).boards
            XCTAssertEqual(Set(boards.map { Set($0.photos.map(\.id)) }).count, boards.count, "\(total) fotos")
        }
    }

    func testDividirPelasQueFaltam() {
        XCTAssertEqual(BoardGeneration.share(9, left: [20, 1, 1]), [7, 1, 1])
        XCTAssertEqual(BoardGeneration.share(6, left: [2, 2]), [3, 3], "o que passa se divide por igual")
        XCTAssertEqual(BoardGeneration.share(4, left: [0, 3]), [1, 3])
        XCTAssertEqual(BoardGeneration.share(4, left: []), [])
    }

    // MARK: - Hoje

    /// O que ela escreve em "Uma vez" não tem data: aparece em Hoje desde o começo, um por meta, até ser feito.
    func testOPassoSemDataApareceEmHojeUmPorVez() {
        var first = OneTimeAction(title: "Fazer a inscrição"), second = OneTimeAction(title: "Comprar o livro")
        let later = OneTimeAction(title: "Prova", date: today.adding(days: 20))
        XCTAssertEqual(GoalAgenda.today([goal(tasks: [first, second, later])], today: today).map(\.title), ["Fazer a inscrição"])
        XCTAssertEqual(GoalProgress.week(goal(tasks: [first, second, later]), today: today).total, 1)
        first.setDone(true, on: today)
        let marked = goal(tasks: [first, second, later])
        XCTAssertEqual(GoalAgenda.today([marked], today: today).map(\.title), ["Fazer a inscrição"], "o próximo espera até amanhã")
        XCTAssertEqual(GoalAgenda.today([marked], today: today.adding(days: 1)).map(\.title), ["Comprar o livro"])
        second.setDone(true, on: today.adding(days: 1))
        XCTAssertTrue(GoalAgenda.today([goal(tasks: [first, second, later])], today: today.adding(days: 2)).isEmpty)
        // Cada meta tem o seu.
        XCTAssertEqual(GoalAgenda.today([goal(1, tasks: [OneTimeAction(title: "A")]), goal(2, .travel, tasks: [OneTimeAction(title: "B")])],
                                        today: today).map(\.title), ["A", "B"])
    }

    /// O lembrete traz o passo do dia; com dois horários, cada um traz um; sem passo, o mural do dia.
    func testOLembreteTrazOPassoDoDia() {
        let weekly = RecurringAction(title: "Conversar", frequency: .weekly, completions: [monday])
        let daily = RecurringAction(title: "Ouvir 10 minutos", frequency: .daily)
        let settings = NotificationSettings(times: [8, 19].map { TimeOfDay(hour: $0, minute: 0)! })
        func plan(_ goals: [Goal], now: Int = 6) -> [PlannedNotification] {
            NotificationPlanner.plan(today: today, now: TimeOfDay(hour: now, minute: 0)!, settings: settings, pool: [], goals: goals,
                                     log: DailyBoardLog())
        }
        let both = plan([goal(habits: [daily, weekly])])
        XCTAssertEqual(both.count, 14)
        XCTAssertEqual(both[0].content, .dailySteps(title: "Ouvir 10 minutos", others: 0), "o da semana já foi feito")
        XCTAssertEqual(both[0].body.ptBR, "Ouvir 10 minutos")
        let next = both.filter { $0.day == monday.adding(days: 7) }
        XCTAssertEqual(next.map(\.content), [.dailySteps(title: "Ouvir 10 minutos", others: 1), .dailySteps(title: "Conversar", others: 1)],
                       "na segunda o da semana volta")
        XCTAssertEqual(next[0].body.ptBR, "Ouvir 10 minutos e mais 1")
        XCTAssertEqual(next[0].body.en, "Ouvir 10 minutos and 1 more")
        // Já passou das 8h: o das 19h continua com o passo da vez dele.
        XCTAssertEqual(plan([goal(habits: [daily])], now: 9).first?.content, .dailySteps(title: "Ouvir 10 minutos", others: 0))
        // Tudo feito hoje: hoje não cobra passo.
        var done = daily
        done.markDone(on: today)
        XCTAssertEqual(plan([goal(habits: [done])]).filter { $0.day == today }.map(\.content), [.generalInvite, .generalInvite])
        XCTAssertEqual(plan([goal(habits: [done])]).first { $0.day > today }?.content, .dailySteps(title: "Ouvir 10 minutos", others: 0))
    }

    // MARK: - Widget e meta aberta

    /// O widget fala de uma meta só: a área é a dela, e "Passo de hoje" só existe quando há passo hoje.
    func testOWidgetFalaDaMesmaMeta() {
        var snapshot = AppSnapshot()
        let future = OneTimeAction(title: "Prova", date: today.adding(days: 40))
        snapshot.goals = [goal(1, .studies, tasks: [future])]
        snapshot.focus.setFocus(.travel, for: today.monthKey)
        let day = WidgetDay.make(snapshot: snapshot, today: today)
        XCTAssertEqual(day.focusGoal?.area, .studies, "não há meta de Viagens")
        XCTAssertEqual(day.focusArea, .studies)
        XCTAssertNil(day.nextStep, "a prova é só daqui a 40 dias")
        XCTAssertEqual(WidgetDay.make(snapshot: snapshot, today: today.adding(days: 40)).nextStep, "Prova")
    }

    /// Num mural de várias áreas, a foto do alto da meta é da área dela.
    func testAFotoDaMetaEDaAreaDela() {
        let study = goal(1, .studies), trip = goal(2, .travel), other = goal(3, .home)
        let mixed = Board(id: fixedID(20), layout: .four, photos: [PhotoRef(id: "t1", area: .travel), PhotoRef(id: "s1", area: .studies)],
                          goalIDs: [study.id, trip.id, other.id], createdOn: today, areas: [.travel, .studies])
        let old = Board(id: fixedID(21), layout: .four, photos: [PhotoRef(id: "s0", area: .studies)], goalIDs: [study.id],
                        createdOn: monday, area: .studies)
        XCTAssertEqual(BoardLibrary.coverPhoto(of: study, in: [old, mixed]), "s1")
        XCTAssertEqual(BoardLibrary.coverPhoto(of: trip, in: [old, mixed]), "t1")
        XCTAssertEqual(BoardLibrary.coverPhoto(of: other, in: [old, mixed]), "t1", "sem nenhuma da área, a 1ª do mural")
        XCTAssertNil(BoardLibrary.coverPhoto(of: goal(4, .love), in: [old, mixed]))
    }
}
