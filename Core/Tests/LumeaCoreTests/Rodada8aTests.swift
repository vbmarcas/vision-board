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
        // 8a.1: com o conteúdo do 07a1157, o passaporte está também em Cidades e Aventura; o foco aceso já o traz.
        let choice = PlanChoice.start(dream: "Emitir o passaporte", area: .travel)
        XCTAssertFalse(choice.focuses.isEmpty, "o sonho acende um foco")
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

    func testTodaAreaTemSugestoesNos4GruposEmPTeEN() {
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

    // MARK: 8a.1

    /// Item 3: um passo marcado nunca fica escondido em "Ver mais".
    func testPassoMarcadoNuncaFicaEmVerMais() throws {
        var choice = PlanChoice(area: .studies)
        let groups = PlanEngine.suggestions(for: choice)
        let fifth = try XCTUnwrap(groups.more(.daily).first, "Estudos tem mais de 4 em Todo dia")
        choice.toggle(fifth, language: .ptBR)
        let picked = Set(choice.picks.compactMap(\.suggestionID))
        let shown = groups.shown(.daily, picked: picked, expanded: false)
        XCTAssertEqual(Array(shown.prefix(4)), groups.visible(.daily))
        XCTAssertTrue(shown.contains(fifth))
        XCTAssertEqual(groups.shown(.daily, picked: picked, expanded: true), groups.all(.daily))
        XCTAssertEqual(groups.hasMore(.daily, picked: picked), groups.more(.daily).count > 1)
    }

    /// Item 4: "juntar 10 mil" volta a ter o passo calculado, nos 3 prazos, sem vir marcado. "de reserva" acende a receita
    /// `finances.reserva` (a palavra dela é "juntar dinheiro"; "juntar" sozinho cai na genérica, sem parcela: relato).
    func testJuntar10MilTemOPassoCalculadoNosTresPrazos() throws {
        var amounts: [Double] = []
        for horizon in [AIHorizon.ninetyDays, .sixMonths, .year] {
            let choice = PlanChoice.start(dream: "Juntar R$ 10 mil", area: .finances, horizon: horizon, language: .ptBR, today: today)
            let step = try XCTUnwrap(choice.calculated, "\(horizon)")
            XCTAssertEqual(step.targetTotal, 10_000)
            XCTAssertTrue(choice.picks.isEmpty, "não vem marcado")
            let first = try XCTUnwrap(PlanEngine.suggestions(for: choice).all(PlanGroup(step.frequency)).first)
            XCTAssertEqual(first.id, CalculatedStep.id, "a 1ª sugestão do grupo")
            XCTAssertTrue(first.title.ptBR.contains("R$"), first.title.ptBR)
            let periods = Double(horizon.days / (step.frequency == .monthly ? 30 : step.frequency == .weekly ? 7 : 1))
            XCTAssertGreaterThanOrEqual(step.amountPerOccurrence * periods, 10_000, "a parcela cobre o valor")
            amounts.append(step.amountPerOccurrence)
        }
        XCTAssertEqual(amounts, amounts.sorted(by: >), "mais prazo, parcela menor")
        XCTAssertNil(PlanChoice.start(dream: "Ter mais calma", area: .finances, horizon: .year, today: today).calculated)
    }

    func testPassoCalculadoMarcadoViraOHabitoComValorERefazAConta() throws {
        var choice = PlanChoice.start(dream: "Juntar R$ 10 mil", area: .finances, horizon: .year, language: .ptBR, today: today)
        let year = try XCTUnwrap(choice.calculated)
        XCTAssertEqual(choice.toggle(year.suggestion, language: .ptBR), .added)
        var plan = PlanEngine.plan(choice, replacing: ActionPlan(), today: today)
        XCTAssertEqual(plan.recurringActions[0].amountPerOccurrence, year.amountPerOccurrence)
        XCTAssertEqual(plan.recurringActions[0].targetTotal, 10_000, "o cartão de progresso volta")
        // Mudar o prazo refaz a conta do passo marcado.
        let ninety = try XCTUnwrap(PlanEngine.calculated(dream: "Juntar R$ 10 mil", area: .finances, horizon: .ninetyDays,
                                                         language: .ptBR, today: today))
        choice.setCalculated(ninety)
        XCTAssertEqual(choice.picks[0].amountPerOccurrence, ninety.amountPerOccurrence)
        XCTAssertEqual(choice.picks[0].title, ninety.title)
        // Com o texto mudado por ela, a conta não troca mais.
        choice.rename(choice.picks[0].id, to: "Guardar um pouco todo mês")
        choice.setCalculated(year)
        XCTAssertEqual(choice.picks[0].title, "Guardar um pouco todo mês")
        XCTAssertEqual(choice.picks[0].amountPerOccurrence, ninety.amountPerOccurrence)
        // Ida e volta no JSON.
        let back = try JSONDecoder().decode(PlanChoice.self, from: JSONEncoder().encode(choice))
        XCTAssertEqual(back, choice)
        // No Editar: marcado, com o valor e o que já foi somado.
        var goal = Goal(area: .finances, text: "Juntar R$ 10 mil", priorityRank: 1)
        plan = PlanEngine.plan(back, replacing: ActionPlan(), today: today)
        goal.plan = plan
        _ = goal.plan.recurringActions[0].markDone(on: today)
        let edit = PlanChoice.editing(goal, language: .ptBR)
        XCTAssertEqual(edit.picks[0].suggestionID, CalculatedStep.id)
        XCTAssertEqual(edit.calculated?.amountPerOccurrence, ninety.amountPerOccurrence)
        let again = PlanEngine.plan(edit, replacing: goal.plan, today: today)
        XCTAssertEqual(again.recurringActions[0].accumulated, ninety.amountPerOccurrence, "o que já foi somado continua")
        XCTAssertEqual(again.recurringActions[0].targetTotal, 10_000)
    }

    /// Revisão do Gerente: desmarcar sem querer e marcar de novo não perde o passo nem as marcações da meta.
    func testDesmarcarEMarcarDeNovoTrazOMesmoPasso() throws {
        var choice = PlanChoice.start(dream: "aprender inglês", area: .studies)
        let daily = try XCTUnwrap(PlanEngine.suggestions(for: choice).all(.daily).first)
        choice.toggle(daily, language: .ptBR)
        choice.addOwn("Ver um filme em inglês", group: .weekly)
        var goal = Goal(area: .studies, text: "Aprender inglês", priorityRank: 1)
        goal.plan = PlanEngine.plan(choice, replacing: ActionPlan(), today: today)
        _ = goal.plan.recurringActions[0].markDone(on: today)
        _ = goal.plan.recurringActions[1].markDone(on: today)

        var edit = PlanChoice.editing(goal, language: .ptBR)
        XCTAssertEqual(edit.toggle(daily, language: .ptBR), .removed)
        let own = try XCTUnwrap(edit.picks.first { $0.suggestionID == nil })
        edit.untick(own.id)
        XCTAssertTrue(edit.picks.isEmpty)
        XCTAssertEqual(edit.unticked.count, 2, "continuam à vista, desmarcados")
        XCTAssertEqual(edit.toggle(daily, language: .ptBR), .added)
        XCTAssertEqual(edit.tickAgain(own.id), .added)
        XCTAssertTrue(edit.unticked.isEmpty)
        let plan = PlanEngine.plan(edit, replacing: goal.plan, today: today)
        XCTAssertEqual(plan.recurringActions.count, 2)
        XCTAssertTrue(plan.recurringActions.allSatisfy { $0.completions == [today] }, "as marcações continuam")

        // Com 6 marcados, o desmarcado não volta.
        edit.untick(own.id)
        for n in 1...5 { XCTAssertEqual(edit.addOwn("Passo \(n)", group: .once), .added) }
        XCTAssertEqual(edit.tickAgain(own.id), .full)
    }

    /// Revisão do Gerente: no Editar, corrigir a área da meta não apaga os passos nem o histórico dela.
    func testTrocarAAreaNoEditarMantemOsPassos() throws {
        var choice = PlanChoice.start(dream: "aprender inglês", area: .studies)
        let daily = try XCTUnwrap(PlanEngine.suggestions(for: choice).all(.daily).first)
        choice.toggle(daily, language: .ptBR)
        var goal = Goal(area: .studies, text: "Aprender inglês", priorityRank: 1)
        goal.plan = PlanEngine.plan(choice, replacing: ActionPlan(), today: today)
        _ = goal.plan.recurringActions[0].markDone(on: today)

        var edit = PlanChoice.editing(goal, language: .ptBR)
        edit.setArea(.career)
        XCTAssertEqual(edit.area, .career)
        XCTAssertEqual(edit.picks.map(\.title), [daily.title.ptBR])
        XCTAssertNil(edit.picks[0].suggestionID, "não é sugestão de Carreira: fica no fim do grupo")
        XCTAssertEqual(PlanEngine.plan(edit, replacing: goal.plan, today: today).recurringActions[0].completions, [today])
        edit.setArea(.studies)
        XCTAssertEqual(edit.picks[0].suggestionID, daily.id, "de volta à área, aparece marcado na sugestão")

        // Na meta nova, os da biblioteca da área anterior saem.
        choice.setArea(.career)
        XCTAssertTrue(choice.picks.isEmpty)
    }

    func testQuandoSoNoDiaENaSemana() {
        XCTAssertEqual(PlanGroup.allCases.filter(\.asksWhen), [.daily, .weekly])
    }

    /// O valor do sonho vira passo também fora de Finanças.
    func testOValorDoSonhoViraPassoEmOutrasAreas() throws {
        let dreams: [(String, LifeArea, Double)] = [
            ("Juntar R$ 30 mil para o casamento", .love, 30_000), ("Juntar R$ 15 mil para viajar para o Japão", .travel, 15_000),
            ("Juntar R$ 5 mil para um curso", .studies, 5_000), ("Save $5,000 for a course", .studies, 5_000),
        ]
        for (dream, area, total) in dreams {
            let step = try XCTUnwrap(PlanEngine.calculated(dream: dream, area: area, horizon: .year,
                                                           language: dream.hasPrefix("Save") ? .en : .ptBR, today: today), dream)
            XCTAssertEqual(step.targetTotal, total, dream)
            print("calculado: \(dream) -> \(step.title)")
        }
        XCTAssertNil(PlanEngine.calculated(dream: "Estudar 2 horas por dia", area: .studies, horizon: .year, language: .ptBR, today: today))
        XCTAssertNil(PlanEngine.calculated(dream: "Juntar a família toda", area: .family, horizon: .year, language: .ptBR, today: today))
    }

    /// Item 8: o prazo escrito no sonho manda.
    func testPrazoEscritoNoSonhoManda() throws {
        let deadline = try XCTUnwrap(PlanEngine.writtenDeadline(dream: "Juntar R$ 10 mil até outubro de 2027", today: today))
        XCTAssertEqual(PlanEngine.monthText(deadline, .ptBR), "outubro de 2027")
        XCTAssertEqual(PlanEngine.monthText(deadline, .en), "October 2027")
        XCTAssertNil(PlanEngine.writtenDeadline(dream: "Juntar R$ 10 mil", today: today))
        let made = Personalization.plan(dream: "Juntar R$ 10 mil até outubro de 2027", area: .finances, horizon: .year,
                                        language: .ptBR, today: today)
        XCTAssertEqual(made.response.goal.days, deadline.days, "a meta usa o prazo escrito")
    }

    /// Item 9: Editar uma meta sem passos abre no foco do texto da meta.
    func testEditarMetaSemPassosUsaOFocoDoTexto() {
        let goal = Goal(area: .studies, text: "Aprender inglês", priorityRank: 1)
        let edit = PlanChoice.editing(goal, language: .ptBR)
        XCTAssertEqual(edit.focuses, ["studies.languages"])
        XCTAssertTrue(edit.picks.isEmpty)
    }

    /// Item 13: a revisão da semana deixa de fora as concluídas e as sem hábito.
    func testRevisaoDeixaDeForaConcluidasESemHabito() {
        let habit = RecurringAction(title: "Ler", frequency: .daily)
        let active = Goal(area: .studies, text: "Ler", priorityRank: 1, plan: ActionPlan(recurringActions: [habit]))
        var concluded = Goal(area: .travel, text: "Japão", priorityRank: 2,
                             plan: ActionPlan(recurringActions: [RecurringAction(title: "Pesquisar", frequency: .weekly)]))
        concluded.concludedOn = today
        let onlyTasks = Goal(area: .home, text: "Casa", priorityRank: 3,
                             plan: ActionPlan(oneTimeActions: [OneTimeAction(title: "Medir a sala")]))
        let empty = Goal(area: .love, text: "Amor", priorityRank: 4)
        XCTAssertEqual(WeeklyReview.goals([active, concluded, onlyTasks, empty], today: today).map(\.id), [active.id])
    }

    /// Item 14: achar a área roda a cada tecla; numa frase de 60 letras, bem abaixo de um quadro de tela.
    func testAcharAAreaEmUmaFraseDe60Letras() {
        let phrase = "Quero aprender a falar inglês fluente para viajar mais vezes"
        XCTAssertGreaterThanOrEqual(phrase.count, 60)
        _ = PlanEngine.detectArea(dream: phrase) // monta o índice
        let start = Date()
        for _ in 0..<20 { _ = PlanEngine.detectArea(dream: phrase) }
        let each = Date().timeIntervalSince(start) / 20
        print("detectArea, 60 letras: \(Int(each * 1_000_000)) µs por tecla")
        XCTAssertLessThan(each, 0.016, "no Windows, sem otimização; no iPhone, a versão final é bem mais rápida")
        XCTAssertEqual(PlanEngine.detectArea(dream: phrase), PlanEngine.detectArea(dream: phrase, library: .bundled))
    }
}
