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
    /// "Passo de hoje" (rodada 6, 1.0 sem visualizações): o próximo passo da meta do foco.
    public var nextStep: String?

    public static func make(snapshot: AppSnapshot, today: DayKey) -> WidgetDay {
        let plan = Plan.resolve(current: nil, lastKnown: snapshot.settings.lastKnownSubscription)
        let pool = Entitlements.boardsInDailyRotation(plan: plan, boards: snapshot.boards,
                                                      choice: snapshot.settings.boardPhotos)
        let board = DailyBoardEngine.resolve(on: today, pool: pool, goals: snapshot.goals, log: snapshot.log).result.board
        // Rodada 8a: a meta que ela concluiu sai do widget (como sai do Hoje).
        let ordered = GoalRanking.ordered(snapshot.goals.filter { $0.concludedOn == nil })
        let focus = snapshot.focus.focus(on: today)
        let goal = ordered.first { $0.area == focus } ?? ordered.first
        var done = 0, total = 0
        for g in ordered {
            for action in g.plan.recurringActions {
                let doneToday = action.completions.contains(today)
                guard doneToday || !action.isDone(inPeriodOf: today) else { continue }
                total += 1
                if doneToday { done += 1 }
            }
            for action in g.plan.oneTimeActions where !action.isDone {
                if let date = action.date, date <= today { total += 1 }
            }
        }
        return WidgetDay(day: today, board: board, affirmation: board?.affirmation, focusArea: focus, focusGoal: goal,
                         focusProgress: goal?.progress, actionsDone: done, actionsTotal: total,
                         nextStep: nextStep(of: goal, today: today))
    }

    /// O próximo passo da meta: a 1ª ação repetida que ainda falta no período de hoje; sem ela, a ação única
    /// por fazer de data mais próxima (as sem data depois). `nil` quando não falta nada.
    public static func nextStep(of goal: Goal?, today: DayKey) -> String? {
        guard let goal else { return nil }
        if let action = goal.plan.recurringActions.first(where: {
            !$0.completions.contains(today) && !$0.isDone(inPeriodOf: today)
        }) {
            return action.title
        }
        let pending = goal.plan.oneTimeActions.filter { !$0.isDone }
        let dated = pending.compactMap { action in action.date.map { (date: $0, title: action.title) } }
        return dated.min { $0.date < $1.date }?.title ?? pending.first?.title
    }
}
