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

    public static func make(snapshot: AppSnapshot, today: DayKey) -> WidgetDay {
        let plan = Plan.resolve(current: nil, lastKnown: snapshot.settings.lastKnownSubscription)
        let pool = Entitlements.boardsInDailyRotation(plan: plan, boards: snapshot.boards)
        let board = DailyBoardEngine.resolve(on: today, pool: pool, goals: snapshot.goals, log: snapshot.log).result.board
        let ordered = GoalRanking.ordered(snapshot.goals)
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
                         focusProgress: goal?.progress, actionsDone: done, actionsTotal: total)
    }
}
