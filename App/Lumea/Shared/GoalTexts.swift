import Foundation
import LumeaCore

/// Textos e números de uma meta, iguais no app e no widget.
enum GoalTexts {
    /// Progresso mostrado: o do total guardado quando existe, senão o do período, senão o das ações.
    static func progress(_ goal: Goal, today: DayKey) -> Double? {
        if let money = goal.plan.recurringActions.first(where: { $0.progress != nil }) { return money.progress }
        if let habit = goal.plan.recurringActions.first {
            return min(1, Double(habit.count(inPeriodOf: today)) / Double(habit.timesPerPeriod))
        }
        return goal.progress
    }

    static func percent(_ goal: Goal, today: DayKey) -> Int {
        Int(((progress(goal, today: today) ?? 0) * 100).rounded())
    }

    /// Linha de baixo de uma ação na aba Hoje: apelido da meta e o andamento (decisão 34).
    /// "Japão · R$ 3.500 de R$ 9.000", "Corpo · 2 de 3 nesta semana".
    /// Rodada 8a: com o "Quando?" na frente ("Depois do café · Inglês · todo dia").
    static func subtitle(for action: RecurringAction, in goal: Goal, today: DayKey, language: AILanguage) -> String {
        let when = action.when?.label(language).map { "\($0) · " } ?? ""
        return when + "\(goal.shortName(language)) · " + detail(for: action, today: today, language: language)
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
