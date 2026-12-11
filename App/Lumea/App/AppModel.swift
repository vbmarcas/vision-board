import Foundation
import Observation
import LumeaCore

/// Uma linha da lista "Hoje": ação pontual ou hábito de uma meta.
struct TodayAction: Identifiable, Equatable {
    enum Kind: Equatable { case recurring, oneTime }
    let id: UUID
    let goalID: UUID
    let kind: Kind
    let title: String
    let subtitle: String
    let isDone: Bool
}

/// Estado do app e as regras do LumeaCore ligadas às telas.
@MainActor
@Observable
final class AppModel {
    var snapshot: AppSnapshot
    /// Dia de hoje (fixo em 11/12/2026 no modo de demonstração, igual aos esboços).
    let today: DayKey
    let language: AILanguage
    let catalog: SubthemeCatalog
    let blockCatalog: BlockCatalog
    let isDemo: Bool
    private let store: SnapshotStore?
    private let aiClient: AIClient?

    init(snapshot: AppSnapshot, today: DayKey, language: AILanguage, isDemo: Bool, store: SnapshotStore?, aiClient: AIClient?) {
        self.snapshot = snapshot
        self.today = today
        self.language = language
        self.isDemo = isDemo
        self.store = store
        self.aiClient = aiClient
        self.catalog = DemoContent.subthemeCatalog
        self.blockCatalog = DemoContent.blockCatalog
    }

    /// Monta o app: demonstração (argumento `-demo`) ou o pacote salvo no aparelho.
    static func make() -> AppModel {
        let language = AILanguage(languageCode: Locale.preferredLanguages.first ?? "pt-BR")
        if DemoLaunch.isDemo {
            let onboardingScreens: [DemoScreen] = [.welcome, .areas, .dream, .plan, .firstBoard, .affirmation,
                                                   .photosAccess, .reminder, .paywall]
            let inOnboarding = DemoLaunch.screen.map(onboardingScreens.contains) ?? false
            var snapshot = DemoContent.snapshot(language: language, onboardingDone: !inOnboarding)
            return AppModel(snapshot: snapshot, today: DemoContent.today, language: language, isDemo: true,
                            store: nil, aiClient: FakeAIClient())
        }
        let store = try? SnapshotStore(inMemory: false)
        var snapshot = AppSnapshot()
        if let store, case .loaded(let saved) = store.load() { snapshot = saved }
        let today = DayKey(date: Date(), calendar: Calendar.current)
        return AppModel(snapshot: snapshot, today: today, language: language, isDemo: false,
                        store: store, aiClient: AIConfig.realClient())
    }

    func save() {
        store?.save(snapshot)
    }

    // MARK: - IA

    var ai: AIService {
        AIService(client: aiClient, hasConsent: snapshot.settings.aiConsent,
                  context: AIRequestContext(installationID: snapshot.settings.installationID, language: language))
    }

    func setAIConsent(_ on: Bool) {
        snapshot.settings.aiConsent = on
        save()
    }

    // MARK: - Plano (assinatura)

    var plan: Plan { Plan.resolve(current: nil, lastKnown: snapshot.settings.lastKnownSubscription) }

    // MARK: - Metas e foco

    var goals: [Goal] { GoalRanking.ordered(snapshot.goals) }

    var focusArea: LifeArea? { snapshot.focus.focus(on: today) }

    func goal(_ id: UUID) -> Goal? { snapshot.goals.first { $0.id == id } }

    /// Progresso da meta de foco (a de maior prioridade na área do foco).
    var focusProgress: Double? {
        guard let area = focusArea else { return nil }
        return goals.first { $0.area == area }.flatMap { progress(of: $0) }
    }

    /// Progresso mostrado na tela: o do total guardado quando existe, senão o do período, senão o das ações.
    func progress(of goal: Goal) -> Double? {
        if let money = goal.plan.recurringActions.first(where: { $0.progress != nil }) { return money.progress }
        if let habit = goal.plan.recurringActions.first {
            return min(1, Double(habit.count(inPeriodOf: today)) / Double(habit.timesPerPeriod))
        }
        return goal.progress
    }

    func areaName(_ area: LifeArea) -> String { language.pick(area.name) }

    // MARK: - Mural do dia (DailyBoardEngine)

    var rotationPool: [Board] { Entitlements.boardsInDailyRotation(plan: plan, boards: snapshot.boards) }

    var todayBoard: Board? {
        DailyBoardEngine.resolve(on: today, pool: rotationPool, goals: snapshot.goals, log: snapshot.log).result.board
    }

    /// Fixa o mural do dia no registro (o mural fica o mesmo o dia todo).
    func recordTodayBoard() {
        let resolution = DailyBoardEngine.resolve(on: today, pool: rotationPool, goals: snapshot.goals, log: snapshot.log)
        if resolution.logChanged {
            snapshot.log = resolution.log
            save()
        }
    }

    // MARK: - Ações de hoje

    var todayActions: [TodayAction] {
        var rows: [TodayAction] = []
        for goal in goals {
            for action in goal.plan.recurringActions {
                let done = action.completions.contains(today)
                let full = action.isDone(inPeriodOf: today)
                guard done || !full else { continue }
                rows.append(TodayAction(id: action.id, goalID: goal.id, kind: .recurring, title: action.title,
                                        subtitle: subtitle(for: action, in: goal), isDone: done))
            }
            for action in goal.plan.oneTimeActions where !action.isDone {
                guard let date = action.date, date <= today else { continue }
                rows.append(TodayAction(id: action.id, goalID: goal.id, kind: .oneTime, title: action.title,
                                        subtitle: areaName(goal.area), isDone: false))
            }
        }
        return rows
    }

    func subtitle(for action: RecurringAction, in goal: Goal) -> String {
        let area = areaName(goal.area)
        if let total = action.accumulated, let target = action.targetTotal {
            let amount = String(localized: "\(Formats.money(total, language)) de \(Formats.money(target, language))")
            return "\(area) · \(amount)"
        }
        if action.timesPerPeriod > 1 {
            let count = action.count(inPeriodOf: today)
            switch action.frequency {
            case .weekly: return "\(area) · " + String(localized: "\(count) de \(action.timesPerPeriod) nesta semana")
            case .monthly: return "\(area) · " + String(localized: "\(count) de \(action.timesPerPeriod) neste mês")
            case .daily: return "\(area) · " + String(localized: "\(count) de \(action.timesPerPeriod) hoje")
            }
        }
        switch action.frequency {
        case .daily: return "\(area) · " + String(localized: "todo dia")
        case .weekly: return "\(area) · " + String(localized: "toda semana")
        case .monthly: return "\(area) · " + String(localized: "todo mês")
        }
    }

    func toggle(_ row: TodayAction) {
        guard let gi = snapshot.goals.firstIndex(where: { $0.id == row.goalID }) else { return }
        switch row.kind {
        case .recurring:
            guard let ai = snapshot.goals[gi].plan.recurringActions.firstIndex(where: { $0.id == row.id }) else { return }
            if row.isDone {
                snapshot.goals[gi].plan.recurringActions[ai].unmarkDone(inPeriodOf: today)
            } else {
                _ = snapshot.goals[gi].plan.recurringActions[ai].markDone(on: today)
            }
        case .oneTime:
            guard let oi = snapshot.goals[gi].plan.oneTimeActions.firstIndex(where: { $0.id == row.id }) else { return }
            snapshot.goals[gi].plan.oneTimeActions[oi].isDone.toggle()
        }
        save()
    }

    func toggleOneTime(goalID: UUID, actionID: UUID) {
        guard let gi = snapshot.goals.firstIndex(where: { $0.id == goalID }),
              let oi = snapshot.goals[gi].plan.oneTimeActions.firstIndex(where: { $0.id == actionID }) else { return }
        snapshot.goals[gi].plan.oneTimeActions[oi].isDone.toggle()
        save()
    }

    // MARK: - Murais

    /// Fixados primeiro; o resto na ordem em que entrou.
    var boardsNewestFirst: [Board] {
        snapshot.boards.filter(\.isPinned) + snapshot.boards.filter { !$0.isPinned }
    }

    func togglePin(_ id: UUID) {
        guard let i = snapshot.boards.firstIndex(where: { $0.id == id }) else { return }
        snapshot.boards[i].isPinned.toggle()
        save()
    }

    var canGenerateBoards: Bool { Entitlements.canUse(.readyMadeBoards, plan: plan) }

    /// GERAR NOVOS: IA (com consentimento) ou plano B. Murais novos entram na reserva do dia.
    func generateBoards() async -> AIOutcome<[Board]> {
        let outcome = await ai.makeBoards(goals: snapshot.goals, focus: focusArea, quantity: 3, catalog: catalog,
                                          today: today, seed: StableHash.fnv1a("lumea.gerar.\(today.dayNumber).\(snapshot.boards.count)"))
        if let boards = outcome.value, !boards.isEmpty {
            snapshot.boards.append(contentsOf: boards)
            snapshot.lastGeneration = today
            save()
        }
        return outcome
    }

    /// Folha "Gerar murais com esta meta?" (NewGoalBoardsPlanner).
    func applyNewGoal(_ goalID: UUID, choice: NewGoalBoardsChoice) {
        guard let goal = goal(goalID) else { return }
        let others = snapshot.goals.filter { $0.id != goalID }
        let outcome = NewGoalBoardsPlanner.apply(choice, newGoal: goal, existingGoals: others, boards: snapshot.boards,
                                                 focusArea: focusArea, catalog: catalog.fullCatalog, today: today,
                                                 affirmations: AffirmationLibrary.affirmations(for: goal.area, language: language))
        snapshot.boards = outcome.boards
        save()
    }

    // MARK: - Visualizações (montador de blocos)

    func visualization(for topic: VisualizationTopic, length: VisualizationLength) -> VisualizationPlan {
        VisualizationAssembler.assemble(
            VisualizationRequest(topic: topic, length: length, moment: .morning, language: language.rawValue, day: today),
            catalog: blockCatalog)
    }
}
