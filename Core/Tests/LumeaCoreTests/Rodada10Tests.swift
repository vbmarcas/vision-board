import XCTest
@testable import LumeaCore

/// Rodada 10 (decisão 56): pausar metas, a ordem do dia, o caminho e a semana de uma meta, e murais de muitas áreas.
final class Rodada10Tests: XCTestCase {
    /// Quarta-feira.
    private let today = DayKey(year: 2026, month: 12, day: 23)!
    private var monday: DayKey { today.adding(days: -2) }

    private func goal(_ n: Int = 1, _ area: LifeArea = .studies, tasks: [OneTimeAction] = [], habits: [RecurringAction] = [],
                      until: DayKey? = nil, created: DayKey? = nil) -> Goal {
        Goal(id: fixedID(n), area: area, text: "Meta \(n)", priorityRank: n, targetDate: until,
             plan: ActionPlan(oneTimeActions: tasks, recurringActions: habits), createdOn: created)
    }

    // MARK: - Pausar

    func testAPausadaSaiDoDiaADiaEContinuaNoLimite() {
        let habit = RecurringAction(title: "Estudar", frequency: .daily)
        let task = OneTimeAction(title: "Matrícula", date: today.adding(days: 2))
        var paused = goal(1, .studies, tasks: [task], habits: [habit])
        paused.pausedOn = today
        let active = goal(2, .travel, habits: [RecurringAction(title: "Pesquisar", frequency: .weekly)])
        XCTAssertTrue(GoalAgenda.isPaused(paused))
        XCTAssertFalse(GoalAgenda.isActive(paused))
        XCTAssertEqual(GoalAgenda.today([paused, active], today: today).map(\.title), ["Pesquisar"])
        XCTAssertTrue(GoalAgenda.week([paused], today: today).isEmpty)
        XCTAssertEqual(WeeklyReview.goals([paused, active], today: today).map(\.id), [active.id])
        XCTAssertEqual(BoardGeneration.myYearAreas([paused, active]), [.travel])
        var snapshot = AppSnapshot()
        snapshot.goals = [paused, active]
        snapshot.focus.setFocus(.studies, for: today.monthKey)
        let widget = WidgetDay.make(snapshot: snapshot, today: today)
        XCTAssertEqual(widget.focusGoal?.id, active.id, "a do foco está pausada: vale a próxima em andamento")
        XCTAssertEqual(widget.actionsTotal, 1)
        XCTAssertEqual(Entitlements.ownGoals([paused, active]).count, 2, "pausar não abre vaga no grátis")
        // Concluir manda mais que pausar.
        paused.concludedOn = today
        XCTAssertFalse(GoalAgenda.isPaused(paused))
        XCTAssertTrue(GoalAgenda.isConcluded(paused))
    }

    func testDadoAntigoAbreSemPausaESemDatas() throws {
        let json = """
        {"id":"\(fixedID(1).uuidString)","area":"studies","text":"Inglês","priorityRank":1,
         "plan":{"oneTimeActions":[{"id":"\(fixedID(2).uuidString)","title":"Matrícula","isDone":true}]}}
        """
        let goal = try JSONDecoder().decode(Goal.self, from: Data(json.utf8))
        XCTAssertNil(goal.pausedOn)
        XCTAssertNil(goal.createdOn)
        XCTAssertNil(goal.plan.oneTimeActions[0].doneOn)
        XCTAssertTrue(goal.plan.oneTimeActions[0].isDone)
        XCTAssertEqual(try JSONDecoder().decode(Goal.self, from: JSONEncoder().encode(goal)), goal)
    }

    // MARK: - Hoje

    /// O passo marcado hoje continua na lista: "1 de 4" fica certo, e dá para desmarcar.
    func testOFeitoHojeContinuaNaLista() {
        var task = OneTimeAction(title: "Matrícula", date: today)
        let other = OneTimeAction(title: "Livro", date: today)
        task.setDone(true, on: today)
        let rows = GoalAgenda.today([goal(tasks: [task, other])], today: today)
        XCTAssertEqual(rows.map(\.title), ["Matrícula", "Livro"])
        XCTAssertEqual(rows.map(\.isDone), [true, false])
        XCTAssertEqual(GoalAgenda.today([goal(tasks: [task, other])], today: today.adding(days: 1)).map(\.title), ["Livro"],
                       "amanhã, o feito sai")
        task.setDone(false, on: today)
        XCTAssertNil(task.doneOn)
        // O último passo conclui a meta sozinha e não some da frente dela.
        var last = OneTimeAction(title: "Prova", date: today)
        last.setDone(true, on: today)
        let done = goal(tasks: [last])
        XCTAssertTrue(GoalAgenda.isConcluded(done))
        XCTAssertEqual(GoalAgenda.today([done], today: today).map(\.title), ["Prova"])
        var snapshot = AppSnapshot()
        snapshot.goals = [done]
        XCTAssertEqual(WidgetDay.make(snapshot: snapshot, today: today).actionsDone, 1)
    }

    /// Na ordem do dia, com a hora e a conta do período; sem "Quando?", depois, na ordem das metas.
    func testHojeNaOrdemDoDia() {
        let night = RecurringAction(title: "Ler", frequency: .daily, when: StepWhen(.beforeBed))
        let loose = RecurringAction(title: "Beber água", frequency: .daily)
        let coffee = RecurringAction(title: "Estudar", frequency: .daily, when: StepWhen(.afterCoffee))
        var gym = RecurringAction(title: "Treinar", frequency: .weekly, timesPerPeriod: 3, when: StepWhen(.whenHome))
        gym.markDone(on: monday)
        gym.markDone(on: monday.adding(days: 1))
        let own = RecurringAction(title: "Orar", frequency: .daily, when: StepWhen(text: "Na varanda"))
        let rows = GoalAgenda.today([goal(1, habits: [night, loose]), goal(2, habits: [coffee, gym, own])], today: today)
        XCTAssertEqual(rows.map(\.title), ["Estudar", "Treinar", "Ler", "Beber água", "Orar"])
        XCTAssertEqual(rows[1].count, 2)
        XCTAssertEqual(rows[1].times, 3)
        XCTAssertEqual(rows[1].frequency, .weekly)
        XCTAssertEqual(rows[4].when?.label(.ptBR), "Na varanda")
    }

    // MARK: - O caminho

    func testOCaminhoSomaENuncaVolta() throws {
        XCTAssertNil(GoalProgress.overall(goal(), today: today), "sem passos, nada a mostrar")
        XCTAssertEqual(GoalProgress.percent(goal(), today: today), 0)
        // Meta de valor: o que já foi juntado.
        let saving = RecurringAction(title: "Guardar", frequency: .monthly, amountPerOccurrence: 500, targetTotal: 9000,
                                     completions: (0..<7).map { DayKey(year: 2026, month: 5 + $0, day: 5)! })
        let japan = goal(tasks: [OneTimeAction(title: "Passaporte", isDone: true)], habits: [saving])
        XCTAssertEqual(try XCTUnwrap(GoalProgress.overall(japan, today: today)), 3500.0 / 9000, accuracy: 0.0001)
        // Hábito diário por 10 dias: cada marcação vale 10%, e faltar um dia não tira nada.
        var habit = RecurringAction(title: "Estudar", frequency: .daily)
        let start = today.adding(days: -4)
        for day in [0, 1, 3] { habit.markDone(on: start.adding(days: day)) }
        let study = goal(habits: [habit], until: start.adding(days: 9), created: start)
        XCTAssertEqual(try XCTUnwrap(GoalProgress.overall(study, today: today)), 0.3, accuracy: 0.0001)
        XCTAssertEqual(GoalProgress.overall(study, today: today.adding(days: 3)), GoalProgress.overall(study, today: today),
                       "o tempo passa e o caminho feito fica")
        // Tarefa e hábito: a média dos dois.
        let both = goal(tasks: [OneTimeAction(title: "Matrícula", isDone: true)], habits: [habit], until: start.adding(days: 9),
                        created: start)
        XCTAssertEqual(GoalProgress.percent(both, today: today), 65)
    }

    /// A primeira marcação já aparece, e só chega a 100 com tudo feito.
    func testAPorcentagemNaoArredondaParaOsExtremos() {
        var habit = RecurringAction(title: "Estudar", frequency: .daily)
        habit.markDone(on: today)
        XCTAssertEqual(GoalProgress.percent(goal(habits: [habit], until: today.adding(days: 364), created: today), today: today), 1)
        let days = (0..<364).map { today.adding(days: $0) }
        let almost = RecurringAction(title: "Estudar", frequency: .daily, completions: days)
        XCTAssertEqual(GoalProgress.percent(goal(habits: [almost], until: today.adding(days: 364), created: today), today: today), 99)
    }

    func testDadoAntigoContaDaPrimeiraMarcacao() {
        let first = today.adding(days: -9)
        let habit = RecurringAction(title: "Estudar", frequency: .daily, completions: [first, first.adding(days: 1)])
        XCTAssertEqual(GoalProgress.percent(goal(habits: [habit], until: first.adding(days: 19)), today: today), 10)
    }

    // MARK: - A semana

    func testASemanaDaMeta() {
        var daily = RecurringAction(title: "Estudar", frequency: .daily)
        daily.markDone(on: monday)
        daily.markDone(on: today)
        daily.markDone(on: monday.adding(days: -1)) // domingo passado: outra semana
        var weekly = RecurringAction(title: "Conversar", frequency: .weekly, timesPerPeriod: 3)
        weekly.markDone(on: today)
        let late = OneTimeAction(title: "Atrasada", date: monday.adding(days: -5))
        let sunday = OneTimeAction(title: "Até domingo", date: monday.adding(days: 6))
        let next = OneTimeAction(title: "Semana que vem", date: monday.adding(days: 7))
        let loose = OneTimeAction(title: "Sem data")
        let done = OneTimeAction(title: "Feita", isDone: true, doneOn: today)
        let week = GoalProgress.week(goal(tasks: [late, sunday, next, loose, done], habits: [daily, weekly]), today: today)
        XCTAssertEqual(week.total, 7 + 3 + 3, "7 do diário, 3 do semanal e as tarefas: atrasada, até domingo e a feita")
        XCTAssertEqual(week.done, 2 + 1 + 1)
    }

    /// Na semana em que nasceu, a meta só pede do dia dela até domingo.
    func testNaPrimeiraSemanaContaDoDiaEmQueNasceu() {
        let daily = RecurringAction(title: "Estudar", frequency: .daily)
        XCTAssertEqual(GoalProgress.week(goal(habits: [daily], created: today), today: today).total, 5, "de quarta a domingo")
        XCTAssertEqual(GoalProgress.week(goal(habits: [daily], created: monday.adding(days: 6)), today: monday.adding(days: 6)).total, 1)
        XCTAssertEqual(GoalProgress.week(goal(habits: [daily], created: today.adding(days: -30)), today: today).total, 7)
    }

    /// O hábito do mês só entra na semana enquanto falta, e na semana em que ela marcou.
    func testOHabitoDoMesNaSemana() {
        var saving = RecurringAction(title: "Guardar", frequency: .monthly)
        XCTAssertEqual(GoalProgress.week(goal(habits: [saving]), today: today).total, 1)
        saving.markDone(on: today)
        XCTAssertTrue(GoalProgress.week(goal(habits: [saving]), today: today) == (1, 1))
        XCTAssertTrue(GoalProgress.week(goal(habits: [saving]), today: today.adding(days: 7)) == (0, 0), "o mês já foi")
    }

    // MARK: - Conta

    func testAContaJuntaPausaEODiaDaTarefa() throws {
        let base = goal(1, tasks: [OneTimeAction(id: fixedID(50), title: "Matrícula")], created: today)
        var here = base, there = base
        here.pausedOn = today
        there.plan.oneTimeActions[0].setDone(true, on: today)
        func snapshot(_ goal: Goal) -> AppSnapshot {
            var s = AppSnapshot(goals: [goal])
            s.settings.onboardingDone = true
            return s
        }
        let merged = SnapshotMerge.merge(base: snapshot(base), local: snapshot(here), remote: snapshot(there))
        let result = try XCTUnwrap(merged.goals.first)
        XCTAssertEqual(result.pausedOn, today, "pausada aqui")
        XCTAssertTrue(result.plan.oneTimeActions[0].isDone, "marcada lá")
        XCTAssertEqual(result.plan.oneTimeActions[0].doneOn, today)
        XCTAssertEqual(result.createdOn, today)
        // Desmarcada de um lado, o dia sai junto.
        var undone = result
        undone.plan.oneTimeActions[0].setDone(false, on: today)
        undone.text = "Outro texto"
        var renamed = result
        renamed.nickname = "Inglês"
        let again = SnapshotMerge.merge(base: snapshot(result), local: snapshot(renamed), remote: snapshot(undone))
        XCTAssertFalse(again.goals[0].plan.oneTimeActions[0].isDone)
        XCTAssertNil(again.goals[0].plan.oneTimeActions[0].doneOn)
        XCTAssertEqual(again.goals[0].nickname, "Inglês")
    }

    // MARK: - Foco do mês e revisão da semana

    func testDeixarEmFocoPoeAMetaEmPrimeiroSemMexerNaOrdem() {
        let goals = [goal(1), goal(2, .travel), goal(3, .career)]
        let changed = GoalRanking.puttingFirst(goals[2].id, in: goals)
        XCTAssertEqual(GoalRanking.ordered(changed).map(\.id), [goals[2].id, goals[0].id, goals[1].id])
        XCTAssertEqual(changed.map(\.id), goals.map(\.id), "a lista guardada fica no lugar")
        XCTAssertEqual(GoalRanking.areaWeights(changed)[.career], 3, "os murais dela pesam mais no mural do dia")
        XCTAssertEqual(GoalRanking.puttingFirst(UUID(), in: goals), goals)
    }

    func testOFocoDoMesEPerguntadoNosPrimeirosDias() {
        var focus = FocusSchedule()
        let first = DayKey(year: 2027, month: 1, day: 1)!
        XCTAssertTrue(focus.asks(on: first))
        XCTAssertTrue(focus.asks(on: first.adding(days: 2)))
        XCTAssertFalse(focus.asks(on: first.adding(days: 3)))
        focus.setFocus(.travel, for: first.monthKey)
        XCTAssertFalse(focus.asks(on: first))
    }

    /// Com uma meta só, ou com o foco já escolhido, o lembrete do dia 1 é o de sempre.
    func testOLembreteDoFocoSoComOQueEscolher() {
        let first = DayKey(year: 2027, month: 1, day: 1)!
        var paused = goal(3, .career)
        paused.pausedOn = today
        func monthly(_ goals: [Goal], _ focus: FocusSchedule = FocusSchedule(), now: Int = 6) -> [TimeOfDay] {
            NotificationPlanner.plan(today: first, now: TimeOfDay(hour: now, minute: 0)!,
                                     settings: NotificationSettings(times: [8, 20].map { TimeOfDay(hour: $0, minute: 0)! }),
                                     pool: [], goals: goals, log: DailyBoardLog(), focus: focus)
                .filter { $0.content == .monthlyFocusQuestion }.map(\.time)
        }
        XCTAssertEqual(monthly([goal(1), goal(2, .travel)]), [TimeOfDay(hour: 8, minute: 0)!])
        XCTAssertEqual(monthly([goal(1), goal(2, .travel)], now: 9), [], "a pergunta da manhã não volta à noite")
        XCTAssertEqual(monthly([goal(1), paused]), [], "só uma em andamento")
        XCTAssertEqual(monthly([]), [])
        var focus = FocusSchedule()
        focus.setFocus(.travel, for: first.monthKey)
        XCTAssertEqual(monthly([goal(1), goal(2, .travel)], focus), [])
    }

    func testARevisaoApareceNoDiaENosDoisSeguintes() {
        var settings = AppSettings()
        let sunday = today.adding(days: 4)
        XCTAssertEqual(sunday.weekday, 1)
        XCTAssertEqual((-1...3).map { WeeklyReview.isDue(settings, today: sunday.adding(days: $0)) }, [false, true, true, true, false])
        WeeklyReview.markDone(&settings, today: sunday)
        XCTAssertFalse(WeeklyReview.isDue(settings, today: sunday))
        XCTAssertFalse(WeeklyReview.isDue(settings, today: sunday.adding(days: 1)), "feita no domingo, não volta na segunda")
        // Com a revisão na quinta: na sexta a semana que se revê já é a outra, e o cartão não pergunta por ela.
        var thursday = AppSettings()
        thursday.reviewWeekday = 5
        let day = today.adding(days: 1)
        XCTAssertEqual(day.weekday, 5)
        XCTAssertTrue(WeeklyReview.isDue(thursday, today: day))
        XCTAssertFalse(WeeklyReview.isDue(thursday, today: day.adding(days: 1)))
    }

    func testOLembreteDaRevisao() throws {
        let habit = RecurringAction(title: "Estudar", frequency: .daily)
        let goals = [goal(habits: [habit])]
        var settings = AppSettings()
        let morning = TimeOfDay(hour: 9, minute: 0)!, night = TimeOfDay(hour: 21, minute: 0)!
        func plan(_ day: DayKey, _ now: TimeOfDay, _ goals: [Goal], canReview: Bool = true) -> PlannedNotification? {
            ReviewReminder.plan(today: day, now: now, settings: settings, goals: goals, canReview: canReview)
        }
        let sunday = today.adding(days: 4)
        let next = try XCTUnwrap(plan(today, morning, goals))
        XCTAssertEqual(next.day, sunday)
        XCTAssertEqual(next.time, ReviewReminder.time)
        XCTAssertEqual(next.content, .weeklyReview)
        XCTAssertEqual(plan(sunday, morning, goals)?.day, sunday)
        XCTAssertEqual(plan(sunday, night, goals)?.day, sunday.adding(days: 7), "a hora já passou")
        XCTAssertNil(plan(today, morning, goals, canReview: false), "a revisão é do plano completo")
        XCTAssertNil(plan(today, morning, [goal()]), "sem hábito não há o que rever")
        WeeklyReview.markDone(&settings, today: sunday.adding(days: -1))
        XCTAssertEqual(plan(sunday, morning, goals)?.day, sunday.adding(days: 7), "ela já reviu esta semana")
        settings = AppSettings()
        settings.reviewReminder = false
        XCTAssertNil(plan(today, morning, goals))
        settings = AppSettings()
        settings.notifications = NotificationSettings(times: [])
        XCTAssertNil(plan(today, morning, goals), "com os lembretes desligados, nenhum")
        for text in [NotificationTexts.weeklyReviewTitle, NotificationTexts.weeklyReviewBody] {
            XCTAssertFalse(text.ptBR.isEmpty)
            XCTAssertFalse(text.en.isEmpty)
        }
    }

    func testOLembreteDaRevisaoVaiParaAConta() throws {
        let known = AppSnapshot()
        var here = known, there = known
        here.goals = [goal()]
        there.settings.reviewReminder = false
        XCTAssertFalse(SnapshotMerge.merge(base: known, local: here, remote: there).settings.reviewReminder)
        // Dado antigo, sem o campo: ligado.
        let old = try JSONDecoder().decode(AppSettings.self, from: Data("{}".utf8))
        XCTAssertTrue(old.reviewReminder)
        XCTAssertEqual(try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(there.settings)).reviewReminder, false)
    }

    /// "Trocar só entre os favoritos" vale também para o widget.
    func testOWidgetTrocaSoEntreOsFavoritos() {
        var snapshot = AppSnapshot()
        snapshot.settings.lastKnownSubscription = .paid
        snapshot.settings.rotateOnlyFavorites = true
        snapshot.boards = (1...4).map { n in
            Board(id: fixedID(n), layout: .four, photos: (0..<4).map { PhotoRef(id: "pack:x-\(n)\($0)", area: .travel) }, goalIDs: [],
                  createdOn: monday, isPinned: n == 3, area: .travel)
        }
        for offset in 0..<5 {
            XCTAssertEqual(WidgetDay.make(snapshot: snapshot, today: today.adding(days: offset)).board?.id, fixedID(3))
        }
    }

    // MARK: - Murais

    private var packCatalog: SubthemeCatalog {
        SubthemeCatalog(Dictionary(uniqueKeysWithValues: ImageSubthemes.all.map { sub in
            (sub.id, (1...4).map { "pack:\(sub.id)-0\($0)" })
        }))
    }

    private func generate(_ areas: [LifeArea], _ count: BoardGeneration.Count,
                          _ layout: BoardGeneration.LayoutChoice = .automatic) -> [Board] {
        BoardGeneration.generate(BoardGeneration.Request(areas: areas, count: count, layout: layout, goals: [], source: packCatalog,
                                                         existingBoards: [], today: today, seed: 3)).boards
    }

    func testUmTresOuCincoMurais() {
        for count in BoardGeneration.Count.options {
            let boards = generate([.travel, .career], .boards(count))
            XCTAssertEqual(boards.count, count)
            XCTAssertEqual(Set(boards.map(\.id)).count, count)
        }
        XCTAssertEqual(generate([.travel], .boards(5)).map(\.layout), [.six, .four, .nine, .six, .four])
        XCTAssertEqual(generate([.travel], .boards(1)).map(\.layout), [.six])
    }

    /// Um mural só junta todas as áreas escolhidas; se o formato não comporta, a folha avisa.
    func testUmMuralComTodasAsAreas() {
        let areas: [LifeArea] = [.travel, .career, .love, .home, .studies, .selfCare]
        let board = generate(areas, .boards(1))[0]
        XCTAssertEqual(board.layout, .nine)
        XCTAssertEqual(Set(board.areas), Set(areas))
        XCTAssertEqual(Set(board.photos.map(\.area)), Set(areas), "toda área tem foto")
        XCTAssertEqual(Set(board.photos.map(\.id)).count, 9, "sem repetir")
        XCTAssertTrue(BoardGeneration.fitsAllAreas(6, boards: 1, layout: .automatic))
        XCTAssertFalse(BoardGeneration.fitsAllAreas(6, boards: 1, layout: .fixed(.four)))
        XCTAssertFalse(BoardGeneration.fitsAllAreas(6, boards: 3, layout: .automatic))
        XCTAssertTrue(BoardGeneration.fitsAllAreas(4, boards: 5, layout: .fixed(.four)))
        XCTAssertEqual(Set(generate(LifeArea.allCases, .boards(3)).flatMap(\.areas)), Set(LifeArea.allCases), "12 áreas em 3 murais")
    }

    // MARK: Do sonho aos passos

    /// As ideias para tocar no início (lidas da tela, com a tradução): cada uma cai na própria área e acende um foco dela, em
    /// PT e EN. Sem foco, ela veria os passos de tudo misturado; com outra área, a tela trocaria de área sozinha.
    func testCadaIdeiaDoInicioAcendeUmFoco() throws {
        let lumea = PacoteRealTests.pasta.deletingLastPathComponent().deletingLastPathComponent()
        let screen = try String(contentsOf: lumea.appendingPathComponent("Screens/Onboarding.swift"), encoding: .utf8)
        let texts = try String(contentsOf: lumea.deletingLastPathComponent().appendingPathComponent("scripts/traducoes.py"), encoding: .utf8)
        let list = try XCTUnwrap(screen.components(separatedBy: "enum DreamIdeas {").last?.components(separatedBy: "\n}").first)
        var areas = Set<LifeArea>()
        var dark: [String] = []
        var elsewhere: [String] = []
        for line in list.components(separatedBy: "\n") {
            guard let area = LifeArea.allCases.first(where: { line.contains("case .\($0):") }) else { continue }
            areas.insert(area)
            for idea in line.components(separatedBy: "\"").enumerated().filter({ $0.offset % 2 == 1 }).map(\.element) {
                let english = texts.components(separatedBy: "    '\(idea)': '").dropFirst().first?.components(separatedBy: "'").first
                for dream in [idea, try XCTUnwrap(english, "sem tradução: \(idea)")] {
                    if PlanEngine.recognizedFocus(dream: dream, area: area) == nil { dark.append("\(dream) (\(area.rawValue))") }
                    let found = PlanEngine.detectArea(dream: dream)
                    if found != area { elsewhere.append("\(dream): \(found?.rawValue ?? "nenhuma"), e não \(area.rawValue)") }
                }
            }
        }
        XCTAssertEqual(areas, Set(LifeArea.allCases), "toda área tem ideias")
        XCTAssertEqual(dark, [])
        XCTAssertEqual(elsewhere, [])
    }

    /// O chip aceso é o do que ela escreveu, e não o vizinho.
    func testOFocoAcesoEODoAssunto() {
        let cases: [(String, LifeArea, String)] = [
            ("Comprar um carro", .finances, "finances.car"), ("Buy a car", .finances, "finances.car"),
            ("Comprar uma bolsa", .finances, "finances.purchases"), ("Abrir meu negócio", .finances, "finances.business"),
            ("Superar o término", .love, "love.superar"), ("Get over a breakup", .love, "love.superar"),
            ("Treinar com constância", .healthAndBody, "health_body.movement"), ("Adotar um gato", .family, "family.dogs"),
            ("Mais tempo com amigos", .family, "family.friends"), ("Fazer as unhas toda semana", .selfCare, "self_care.hair"),
            ("Um hobby novo", .leisure, "leisure.creativity"), ("Aprender inglês", .studies, "studies.languages"),
        ]
        for (dream, area, focus) in cases {
            XCTAssertEqual(PlanEngine.recognizedFocus(dream: dream, area: area), focus, dream)
        }
    }
}
