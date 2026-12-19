import Foundation

/// A aba Metas organizada (rodada 6b, item 50): o que é de hoje, desta semana e de depois.
///
/// As regras:
/// - Hoje: os hábitos que ainda pedem vez no período (e os já marcados hoje, para desmarcar) e os passos
///   pontuais com data até hoje, inclusive os atrasados.
/// - Esta semana: os passos pontuais com data de amanhã até 7 dias à frente, por dia. Os hábitos não
///   entram: eles se repetem e já estão em Hoje todo dia (senão, um hábito diário ocuparia os 7 dias).
/// - Depois: os passos pontuais sem data ou com data mais à frente.
/// - Os feitos não entram em Esta semana nem em Depois.
public enum GoalAgenda {
    public enum StepKind: Sendable, Equatable { case recurring, oneTime }

    public struct Step: Sendable, Equatable, Identifiable {
        public var id: UUID
        public var goalID: UUID
        public var area: LifeArea
        public var kind: StepKind
        public var title: String
        public var date: DayKey?
        public var isDone: Bool
    }

    public struct Day: Sendable, Equatable {
        public var day: DayKey
        public var steps: [Step]
    }

    /// Quantos dias à frente "Esta semana" mostra.
    public static let weekDays = 7

    public static func today(_ goals: [Goal], today: DayKey) -> [Step] {
        var rows: [Step] = []
        for goal in goals {
            for action in goal.plan.recurringActions {
                let done = action.completions.contains(today)
                guard done || !action.isDone(inPeriodOf: today) else { continue }
                rows.append(Step(id: action.id, goalID: goal.id, area: goal.area, kind: .recurring,
                                 title: action.title, date: today, isDone: done))
            }
            for action in goal.plan.oneTimeActions where !action.isDone {
                guard let date = action.date, date <= today else { continue }
                rows.append(Step(id: action.id, goalID: goal.id, area: goal.area, kind: .oneTime,
                                 title: action.title, date: date, isDone: false))
            }
        }
        return rows
    }

    /// Os próximos 7 dias (sem hoje), só os dias com passo, em ordem.
    public static func week(_ goals: [Goal], today: DayKey) -> [Day] {
        let last = today.adding(days: weekDays)
        var byDay: [DayKey: [Step]] = [:]
        for goal in goals {
            for action in goal.plan.oneTimeActions where !action.isDone {
                guard let date = action.date, date > today, date <= last else { continue }
                byDay[date, default: []].append(Step(id: action.id, goalID: goal.id, area: goal.area, kind: .oneTime,
                                                     title: action.title, date: date, isDone: false))
            }
        }
        return byDay.keys.sorted().map { Day(day: $0, steps: byDay[$0]!) }
    }

    public static func later(_ goals: [Goal], today: DayKey) -> [Step] {
        let last = today.adding(days: weekDays)
        var rows: [Step] = []
        for goal in goals {
            for action in goal.plan.oneTimeActions where !action.isDone {
                if let date = action.date, date <= last { continue }
                rows.append(Step(id: action.id, goalID: goal.id, area: goal.area, kind: .oneTime,
                                 title: action.title, date: action.date, isDone: false))
            }
        }
        return rows
    }

    /// "3 de 8 passos": os passos pontuais e os marcos da meta (os hábitos se repetem e não contam aqui).
    public static func stepCount(_ goal: Goal) -> (done: Int, total: Int) {
        let tasks = goal.plan.oneTimeActions
        let marks = goal.plan.milestones
        return (tasks.filter(\.isDone).count + marks.filter(\.isReached).count, tasks.count + marks.count)
    }

    /// Concluída: tem passos, todos feitos, e os hábitos com alvo chegaram ao alvo.
    public static func isConcluded(_ goal: Goal) -> Bool {
        let count = stepCount(goal)
        guard count.total > 0, count.done == count.total else { return false }
        return goal.plan.recurringActions.allSatisfy { ($0.progress ?? 1) >= 1 }
    }

    /// O rótulo do dia em "Esta semana": amanhã, o nome do dia (2 a 6 dias) ou a data (7 dias).
    public enum DayLabel: Sendable, Equatable {
        case tomorrow
        case weekday(DayKey)
        case date(DayKey)
    }

    public static func label(for day: DayKey, today: DayKey) -> DayLabel {
        let ahead = day.dayNumber - today.dayNumber
        if ahead == 1 { return .tomorrow }
        return ahead < weekDays ? .weekday(day) : .date(day)
    }
}
