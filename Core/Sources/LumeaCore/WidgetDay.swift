import Foundation

/// O que os widgets mostram num dia (item 18). O app grava o `AppSnapshot` no App Group; o widget lê e
/// monta este resumo sozinho, então o mural troca à meia-noite mesmo sem abrir o app.
public struct WidgetDay: Sendable, Equatable {
    public var day: DayKey
    /// Mural do dia, pelo `DailyBoardEngine` (o mesmo do Hoje).
    public var board: Board?
    public var affirmation: String?
    public var focusArea: LifeArea?
    /// A meta do foco do mês (a mais importante dele) ou, sem foco, a mais importante de todas.
    public var focusGoal: Goal?
    public var focusProgress: Double?
    /// Ações de hoje, com a mesma regra da aba Hoje.
    public var actionsDone: Int
    public var actionsTotal: Int
    /// "Passo de hoje" (rodada 6, 1.0 sem visualizações): o da meta em foco.
    public var nextStep: String?

    public static func make(snapshot: AppSnapshot, today: DayKey) -> WidgetDay {
        let plan = Plan.resolve(current: nil, lastKnown: snapshot.settings.lastKnownSubscription)
        let pool = Entitlements.boardsInDailyRotation(plan: plan, boards: snapshot.boards,
                                                      choice: snapshot.settings.boardPhotos,
                                                      onlyFavorites: snapshot.settings.rotateOnlyFavorites)
        let board = DailyBoardEngine.resolve(on: today, pool: pool, goals: snapshot.goals, log: snapshot.log).result.board
        // As concluídas e as pausadas saem do widget, como saem de Hoje.
        let goal = focusGoal(snapshot.goals, focus: snapshot.focus, today: today)
        let steps = GoalAgenda.today(snapshot.goals, today: today)
        return WidgetDay(day: today, board: board, affirmation: board?.affirmation,
                         focusArea: goal?.area ?? snapshot.focus.focus(on: today), focusGoal: goal,
                         focusProgress: goal.flatMap { GoalProgress.overall($0, today: today) },
                         actionsDone: steps.filter(\.isDone).count, actionsTotal: steps.count,
                         nextStep: nextStep(of: goal, today: today))
    }

    /// A meta em foco, a mesma na aba Metas e no widget: a mais importante da área do foco do mês; sem foco (ou sem meta em
    /// andamento nela), a mais importante de todas.
    public static func focusGoal(_ goals: [Goal], focus: FocusSchedule, today: DayKey) -> Goal? {
        let active = GoalRanking.ordered(goals.filter(GoalAgenda.isActive))
        let area = focus.focus(on: today)
        return active.first { $0.area == area } ?? active.first
    }

    /// O passo de hoje da meta: o primeiro por fazer da lista de Hoje. `nil` quando nada é para hoje: passo de outro mês não é
    /// "Passo de hoje".
    public static func nextStep(of goal: Goal?, today: DayKey) -> String? {
        guard let goal else { return nil }
        return GoalAgenda.today([goal], today: today).first { !$0.isDone }?.title
    }
}
