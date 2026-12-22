import XCTest
@testable import LumeaCore

/// Rodada 8a (decisão 53): "Seu plano", as sugestões de passos para marcar (item 74).
final class Rodada8aTests: XCTestCase {
    private let today = DayKey(year: 2026, month: 12, day: 22)!

    private func titles(_ groups: PlanSuggestionGroups, _ group: PlanGroup) -> [String] {
        groups.all(group).map(\.title.ptBR)
    }

    // MARK: O sonho acende o foco

    func testAprenderInglesAcendeIdiomasEmPTeEN() {
        for dream in ["Quero aprender a falar inglês", "I want to learn to speak English"] {
            XCTAssertEqual(PlanEngine.detectArea(dream: dream), .studies, dream)
            let choice = PlanChoice.start(dream: dream, area: .studies)
            XCTAssertEqual(choice.focuses, ["studies.languages"], dream)
            XCTAssertTrue(choice.recognized)
            XCTAssertTrue(choice.picks.isEmpty, "nada vem marcado")
            let groups = PlanEngine.suggestions(for: choice)
            let all = PlanGroup.allCases.flatMap { groups.all($0) }
            XCTAssertFalse(all.isEmpty)
            XCTAssertTrue(all.allSatisfy { $0.subtheme == "studies.languages" }, dream)
            XCTAssertTrue(titles(groups, .daily).contains("Revisar 10 cartões de vocabulário"))
        }
    }

    func testPassaporteEUmaVezENuncaHabito() throws {
        // O passo do passaporte está no foco Praia; o sonho "passaporte" acende Cidades (relato). Por isso, a área toda.
        let choice = PlanChoice(area: .travel)
        let groups = PlanEngine.suggestions(for: choice)
        let habits = [PlanGroup.daily, .weekly, .monthly].flatMap { titles(groups, $0) }
        XCTAssertFalse(habits.contains { $0.localizedCaseInsensitiveContains("passaporte") }, "passaporte nunca é hábito")
        let passport = try XCTUnwrap(groups.all(.once).first { $0.title.ptBR.localizedCaseInsensitiveContains("passaporte") },
                                     "o passaporte está em Uma vez")
        var picked = choice
        XCTAssertEqual(picked.toggle(passport, language: .ptBR), .added)
        // E o que ela escreve em "Uma vez" também é tarefa.
        XCTAssertEqual(picked.addOwn("Emitir o passaporte", group: .once), .added)
        let plan = PlanEngine.plan(picked, replacing: ActionPlan(), today: today)
        XCTAssertTrue(plan.recurringActions.isEmpty)
        XCTAssertEqual(plan.oneTimeActions.count, 2)
        XCTAssertEqual(plan.oneTimeActions[0].date, today.adding(days: passport.days ?? -1), "hoje + prazoDias")
        XCTAssertEqual(plan.oneTimeActions[1].title, "Emitir o passaporte")
        XCTAssertNil(plan.oneTimeActions[1].date, "o passo dela fica no plano até ela concluir")
        XCTAssertEqual(PlanEngine.detectArea(dream: "Emitir o passaporte"), .travel)
    }

    func testSonhoSemPalavraConhecidaTrazAAreaToda() {
        let choice = PlanChoice.start(dream: "zzz qwerty", area: .healthAndBody)
        XCTAssertEqual(choice.focuses, [])
        XCTAssertFalse(choice.recognized)
        XCTAssertNil(PlanEngine.detectArea(dream: "zzz qwerty"))
        let groups = PlanEngine.suggestions(for: choice)
        let subthemes = Set(PlanGroup.allCases.flatMap { groups.all($0) }.map(\.subtheme))
        XCTAssertGreaterThan(subthemes.count, 1, "misturando os focos")
        // Até 4 por grupo à vista; o resto em "Ver mais".
        for group in PlanGroup.allCases {
            XCTAssertLessThanOrEqual(groups.visible(group).count, 4)
            XCTAssertEqual(groups.visible(group) + groups.more(group), groups.all(group))
        }
    }

    func testAs11AreasTemSugestoesNos4GruposEmPTeEN() {
        for area in LifeArea.allCases {
            let content = PlanEngine.content(area)
            XCTAssertNotNil(PersonalizationLibrary.bundled.area(area).plan, "\(area.rawValue): plano da biblioteca")
            XCTAssertEqual(content.levels.count, 3, "\(area.rawValue): 3 opções de onde")
            let groups = PlanEngine.suggestions(area: area, focuses: [])
            for group in PlanGroup.allCases {
                let list = groups.all(group)
                XCTAssertFalse(list.isEmpty, "\(area.rawValue): \(group.rawValue)")
                XCTAssertTrue(list.allSatisfy { !$0.title.ptBR.isEmpty && !$0.title.en.isEmpty }, "\(area.rawValue): PT e EN")
                let keys = list.map { TextMatch.fold($0.title.ptBR) }
                XCTAssertEqual(keys.count, Set(keys).count, "\(area.rawValue): sem título repetido")
            }
            for focus in content.focuses {
                XCTAssertFalse(focus.chip.ptBR.isEmpty || focus.chip.en.isEmpty, focus.subtheme)
            }
        }
    }

    func testAreaSemPlanoCaiNasReceitas() {
        var library = PersonalizationLibrary.bundled
        library.areas[.home]?.plan = nil
        let groups = PlanEngine.suggestions(area: .home, focuses: [], library: library)
        XCTAssertFalse(PlanGroup.allCases.flatMap { groups.all($0) }.isEmpty, "as receitas de hoje")
        XCTAssertTrue(PlanEngine.content(.home, library: library).levels.isEmpty)
    }

    // MARK: Marcar

    func testO7oPassoNaoEntra() {
        var choice = PlanChoice(area: .studies)
        let all = PlanGroup.allCases.flatMap { PlanEngine.suggestions(for: choice).all($0) }
        for step in all.prefix(6) { XCTAssertEqual(choice.toggle(step, language: .ptBR), .added) }
        let before = choice.picks
        XCTAssertEqual(choice.toggle(all[6], language: .ptBR), .full)
        XCTAssertEqual(choice.addOwn("Meu passo", group: .daily), .full)
        XCTAssertEqual(choice.picks, before, "os já marcados continuam")
        XCTAssertEqual(choice.toggle(all[0], language: .ptBR), .removed)
        XCTAssertEqual(choice.addOwn("Meu passo", group: .weekly), .added)
        XCTAssertEqual(choice.picks.last?.group, .weekly)
        XCTAssertNil(choice.picks.last?.suggestionID)
    }

    func testONivelMudaAsVezesPorSemana() throws {
        let content = PlanEngine.content(.studies)
        let talk = try XCTUnwrap(content.focus("studies.languages")?.steps.first {
            if case .habit(.weekly, _, let byLevel) = $0.kind { return byLevel == [1, 2, 3] }
            return false
        })
        XCTAssertEqual(talk.times(level: nil), 2, "sem escolha, vezesPorPeriodo")
        XCTAssertEqual(talk.times(level: 0), 1)
        XCTAssertEqual(talk.times(level: 2), 3)
        var choice = PlanChoice(area: .studies)
        choice.toggle(talk, language: .ptBR)
        XCTAssertEqual(choice.picks[0].timesPerPeriod, 2)
        choice.setLevel(0)
        XCTAssertEqual(choice.picks[0].timesPerPeriod, 1)
        choice.setLevel(2)
        XCTAssertEqual(choice.picks[0].timesPerPeriod, 3)
        XCTAssertEqual(PlanEngine.plan(choice, replacing: ActionPlan(), today: today).recurringActions[0].timesPerPeriod, 3)
    }

    // MARK: Dados

    func testQuandoVaiEVoltaNoJSON() throws {
        for when in [StepWhen(.afterCoffee), StepWhen(text: "Depois da aula")] {
            let action = RecurringAction(title: "Ler", frequency: .daily, when: when)
            let back = try JSONDecoder().decode(RecurringAction.self, from: JSONEncoder().encode(action))
            XCTAssertEqual(back, action)
            XCTAssertEqual(back.when, when)
        }
        XCTAssertEqual(StepWhen(.afterCoffee).label(.ptBR), "Depois do café")
        XCTAssertEqual(StepWhen(.beforeBed).label(.en), "Before bed")
        XCTAssertNil(StepWhen(text: "  ").label(.ptBR))
        let old = #"{"id":"3F2504E0-4F89-41D3-9A0C-0305E82C3301","title":"Ler","frequency":"daily"}"#
        XCTAssertNil(try JSONDecoder().decode(RecurringAction.self, from: Data(old.utf8)).when)
    }

    func testSnapshotDa7cDecodifica() throws {
        let goal = #"{"id":"3F2504E0-4F89-41D3-9A0C-0305E82C3302","area":"studies","text":"Aprender inglês","priorityRank":1,"#
            + #""plan":{"oneTimeActions":[],"recurringActions":[]}}"#
        let decoded = try JSONDecoder().decode(Goal.self, from: Data(goal.utf8))
        XCTAssertNil(decoded.concludedOn)
        let answers = #"{"areas":["studies"],"dream":"aprender inglês","goalID":"3F2504E0-4F89-41D3-9A0C-0305E82C3302"}"#
        let onboarding = try JSONDecoder().decode(OnboardingAnswers.self, from: Data(answers.utf8))
        XCTAssertNil(onboarding.plan)
        XCTAssertEqual(onboarding.areas, [.studies])
        var snapshot = AppSnapshot()
        snapshot.goals = [decoded]
        let again = try JSONDecoder().decode(AppSnapshot.self, from: JSONEncoder().encode(snapshot))
        XCTAssertEqual(again.goals, [decoded])
        // A escolha da tela 10 fica nas respostas salvas.
        var withPlan = onboarding
        withPlan.plan = PlanChoice.start(dream: "aprender inglês", area: .studies)
        withPlan.plan?.addOwn("Ver um filme em inglês", group: .weekly)
        let saved = try JSONDecoder().decode(OnboardingAnswers.self, from: JSONEncoder().encode(withPlan))
        XCTAssertEqual(saved.plan, withPlan.plan)
    }

    // MARK: Editar e meta sem passos

    func testEditarMantemAsMarcacoes() throws {
        var choice = PlanChoice.start(dream: "aprender inglês", area: .studies)
        let groups = PlanEngine.suggestions(for: choice)
        let daily = try XCTUnwrap(groups.all(.daily).first)
        let once = try XCTUnwrap(groups.all(.once).first)
        choice.toggle(daily, language: .ptBR)
        choice.toggle(once, language: .ptBR)
        choice.setWhen(choice.picks[0].id, StepWhen(.afterCoffee))
        var goal = Goal(area: .studies, text: "Aprender inglês", priorityRank: 1)
        goal.plan = PlanEngine.plan(choice, replacing: ActionPlan(), today: today)
        _ = goal.plan.recurringActions[0].markDone(on: today)
        goal.plan.oneTimeActions[0].isDone = true

        var edit = PlanChoice.editing(goal, language: .ptBR)
        XCTAssertEqual(edit.picks.count, 2)
        XCTAssertEqual(edit.picks.map(\.id), [goal.plan.recurringActions[0].id, goal.plan.oneTimeActions[0].id])
        XCTAssertEqual(edit.picks[0].suggestionID, daily.id, "a sugestão aparece marcada")
        XCTAssertEqual(edit.picks[0].when, StepWhen(.afterCoffee))
        edit.rename(edit.picks[0].id, to: "Revisar 15 cartões")
        edit.addOwn("Assistir a uma série", group: .weekly)
        let plan = PlanEngine.plan(edit, replacing: goal.plan, today: today.adding(days: 3))
        XCTAssertEqual(plan.recurringActions[0].title, "Revisar 15 cartões")
        XCTAssertEqual(plan.recurringActions[0].completions, [today], "a marcação continua")
        XCTAssertTrue(plan.oneTimeActions[0].isDone)
        XCTAssertEqual(plan.oneTimeActions[0].date, goal.plan.oneTimeActions[0].date, "a data não muda ao editar")
        XCTAssertEqual(plan.recurringActions.count, 2)
        // Tirar um passo tira só ele.
        edit.remove(edit.picks[1].id)
        XCTAssertTrue(PlanEngine.plan(edit, replacing: goal.plan, today: today).oneTimeActions.isEmpty)
    }

    func testMetaSemPassosNaoQuebra() {
        let goal = Goal(area: .studies, text: "Aprender inglês", priorityRank: 1)
        XCTAssertNil(goal.progress)
        XCTAssertTrue(GoalAgenda.today([goal], today: today).isEmpty)
        XCTAssertTrue(GoalAgenda.week([goal], today: today).isEmpty)
        XCTAssertEqual(GoalAgenda.stepCount(goal).total, 0)
        XCTAssertFalse(GoalAgenda.isConcluded(goal))
        var snapshot = AppSnapshot()
        snapshot.goals = [goal]
        let widget = WidgetDay.make(snapshot: snapshot, today: today)
        XCTAssertEqual(widget.actionsTotal, 0)
        XCTAssertNil(widget.nextStep)
        XCTAssertNil(widget.focusProgress)
        let reminders = NotificationPlanner.plan(today: today, now: TimeOfDay(hour: 8, minute: 0)!,
                                                 settings: NotificationSettings(times: [TimeOfDay(hour: 9, minute: 0)!]), pool: [], goals: [goal], log: DailyBoardLog())
        XCTAssertFalse(reminders.isEmpty, "os lembretes saem com o convite geral")
    }

    func testUmaTarefaFeitaEDoisHabitosSemAlvoContinuaAtiva() {
        var goal = Goal(area: .studies, text: "Aprender inglês", priorityRank: 1, plan: ActionPlan(
            oneTimeActions: [OneTimeAction(title: "Escolher o material", isDone: true)],
            recurringActions: [RecurringAction(title: "Ouvir 10 minutos", frequency: .daily),
                               RecurringAction(title: "Conversar", frequency: .weekly, timesPerPeriod: 2)]))
        XCTAssertFalse(GoalAgenda.isConcluded(goal), "os hábitos continuam")
        let other = Goal(area: .travel, text: "Japão", priorityRank: 2)
        let third = Goal(area: .home, text: "Casa", priorityRank: 3)
        XCTAssertFalse(Entitlements.canCreateGoal(plan: .free, goals: [goal, other, third]))
        goal.concludedOn = today
        XCTAssertTrue(GoalAgenda.isConcluded(goal), "Concluir leva para Concluídas")
        XCTAssertEqual(Entitlements.ownGoals([goal, other, third]).count, 2, "deixa de contar no limite do grátis")
        XCTAssertTrue(Entitlements.canCreateGoal(plan: .free, goals: [goal, other, third]))
        var snapshot = AppSnapshot()
        snapshot.goals = [goal]
        XCTAssertNil(WidgetDay.make(snapshot: snapshot, today: today).focusGoal, "a concluída sai do widget")
        // Sozinha: tarefas todas feitas e hábitos com alvo no alvo.
        let saved = Goal(area: .finances, text: "Reserva", priorityRank: 1, plan: ActionPlan(
            oneTimeActions: [OneTimeAction(title: "Abrir a conta", isDone: true)],
            recurringActions: [RecurringAction(title: "Guardar", frequency: .monthly, amountPerOccurrence: 500,
                                               targetTotal: 500, completions: [today])]))
        XCTAssertTrue(GoalAgenda.isConcluded(saved))
    }

    func testAMetaNovaContaSoOsPassosQueElaMarcou() throws {
        let made = Personalization.plan(dream: "aprender inglês", area: .studies, horizon: .sixMonths, language: .ptBR, today: today)
        var goal = PlanMapper.goal(from: made.response, area: .studies, dreamID: nil, today: today, priorityRank: 1)
        XCTAssertEqual(made.response.goal.days, 180, "6 meses")
        var choice = PlanChoice.start(dream: "aprender inglês", area: .studies)
        let once = try XCTUnwrap(PlanEngine.suggestions(for: choice).all(.once).first)
        let daily = try XCTUnwrap(PlanEngine.suggestions(for: choice).all(.daily).first)
        choice.toggle(once, language: .ptBR)
        choice.toggle(daily, language: .ptBR)
        goal.plan = PlanEngine.plan(choice, replacing: ActionPlan(), today: today)
        XCTAssertEqual(goal.plan.milestones, [], "sem marcos prontos")
        XCTAssertEqual(GoalAgenda.stepCount(goal).total, 1)
        XCTAssertEqual(goal.plan.recurringActions.map(\.title), [daily.title.ptBR])
        XCTAssertEqual(goal.plan.oneTimeActions.map(\.title), [once.title.ptBR])
    }

    func testMarcosAntigosNaoContamNosPassos() {
        let goal = Goal(area: .finances, text: "Reserva", priorityRank: 1, plan: ActionPlan(
            oneTimeActions: [OneTimeAction(title: "Abrir a conta")], milestones: [Milestone(title: "Metade")]))
        XCTAssertEqual(GoalAgenda.stepCount(goal).total, 1, "o app não mostra os marcos")
    }
}
