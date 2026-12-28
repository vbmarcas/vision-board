import Foundation
import LumeaCore

/// Textos e números de uma meta, iguais no app e no widget.
enum GoalTexts {
    /// O caminho da meta ("35%"), a mesma conta em Metas, no widget e na tela de bloqueio (rodada 10, `GoalProgress`).
    static func progress(_ goal: Goal, today: DayKey) -> Double? { GoalProgress.overall(goal, today: today) }

    static func percent(_ goal: Goal, today: DayKey) -> Int { GoalProgress.percent(goal, today: today) }

    /// A linha de cima de um passo em Hoje (rodada 10): o "Quando?" ou, sem ele, o nome curto da meta; depois, o que já foi feito
    /// no período. "Depois do café", "Ao chegar em casa · 2 de 3 nesta semana", "Japão · R$ 3.500 de R$ 9.000".
    static func line(for step: GoalAgenda.Step, goal: Goal?, today: DayKey, language: AILanguage) -> String {
        let name = goal?.shortName(language) ?? ""
        switch step.kind {
        case .oneTime:
            // O atrasado diz desde quando, sem cobrar.
            guard let date = step.date, date < today, !step.isDone else { return name }
            return [name, String(localized: "desde \(Formats.dayMonth(date, language))")].filter { !$0.isEmpty }.joined(separator: " · ")
        case .recurring:
            var parts = [step.when?.label(language) ?? name]
            if let action = goal?.plan.recurringActions.first(where: { $0.id == step.id }),
               action.timesPerPeriod > 1 || action.targetTotal != nil {
                parts.append(detail(for: action, today: today, language: language))
            }
            return parts.filter { !$0.isEmpty }.joined(separator: " · ")
        }
    }

    /// Andamento de um hábito, sem o apelido.
    static func detail(for action: RecurringAction, today: DayKey, language: AILanguage) -> String {
        if let total = action.accumulated, let target = action.targetTotal {
            return String(localized: "\(Formats.money(total, language)) de \(Formats.money(target, language))")
        }
        if action.timesPerPeriod > 1 {
            let count = action.count(inPeriodOf: today)
            switch action.frequency {
            case .weekly: return String(localized: "\(count) de \(action.timesPerPeriod) nesta semana")
            case .monthly: return String(localized: "\(count) de \(action.timesPerPeriod) neste mês")
            case .daily: return String(localized: "\(count) de \(action.timesPerPeriod) hoje")
            }
        }
        switch action.frequency {
        case .daily: return String(localized: "todo dia")
        case .weekly: return String(localized: "toda semana")
        case .monthly: return String(localized: "todo mês")
        }
    }

    /// Andamento da meta em poucas palavras (lista de metas e widget médio).
    static func status(of goal: Goal, today: DayKey, language: AILanguage) -> String {
        // Rodada 8a: meta sem passos ("Escolher depois") nunca diz "0 de 0 ações".
        if goal.plan.isEmpty { return String(localized: "Escolher passos") }
        guard let habit = goal.plan.recurringActions.first else {
            let done = goal.plan.oneTimeActions.filter(\.isDone).count
            return String(localized: "\(done) de \(goal.plan.oneTimeActions.count) ações")
        }
        if let total = habit.accumulated, let target = habit.targetTotal {
            return String(localized: "\(Formats.money(total, language)) de \(Formats.money(target, language))")
        }
        if habit.frequency == .daily {
            var streak = 0
            var day = habit.completions.contains(today) ? today : today.adding(days: -1)
            while habit.completions.contains(day) { streak += 1; day = day.adding(days: -1) }
            return String(localized: "\(streak) dias seguidos")
        }
        return detail(for: habit, today: today, language: language)
    }
}
