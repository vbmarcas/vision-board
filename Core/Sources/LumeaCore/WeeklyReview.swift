import Foundation

// Revisão da semana (rodada 4b, item 24): o dia escolhido, a semana que se revê, o resumo de cada meta
// pelo que foi marcado e os ajustes que a pessoa aceita. As frases vêm de `Personalization.review` (sem IA).

extension DayKey {
    /// 1 = domingo … 7 = sábado (como o `Calendar` gregoriano).
    public var weekday: Int {
        // 01/01/1970 (dia 0) foi quinta-feira, o dia 5.
        let r = (dayNumber + 4) % 7
        return (r < 0 ? r + 7 : r) + 1
    }

    /// Posição na semana segunda-domingo: 1 = segunda … 7 = domingo.
    public var daysIntoWeek: Int { weekday == 1 ? 7 : weekday - 1 }
}

public enum WeeklyReview {
    /// Sem dia escolhido em Você: domingo.
    public static let defaultWeekday = 1
    /// Duração mostrada no cartão "Revisar a semana".
    public static let minutes = 3

    public static func weekday(_ settings: AppSettings) -> Int { settings.reviewWeekday ?? defaultWeekday }

    /// O dia que representa a semana revista. De sexta a domingo, a semana atual; de segunda a quinta,
    /// a que acabou no domingo (senão a pessoa reveria uma semana quase sem marcações).
    public static func reviewedDay(today: DayKey) -> DayKey {
        let into = today.daysIntoWeek
        return into >= 5 ? today : today.adding(days: -into)
    }

    /// A revisão da semana já foi feita?
    public static func isDone(_ settings: AppSettings, today: DayKey) -> Bool {
        settings.lastReviewWeek == reviewedDay(today: today).weekIndex
    }

    /// Guarda que a semana foi revista.
    public static func markDone(_ settings: inout AppSettings, today: DayKey) {
        settings.lastReviewWeek = reviewedDay(today: today).weekIndex
    }

    // MARK: - Resumo da semana

    /// Um hábito na semana: feitas × esperadas (no diário, os dias da semana até o dia revisto).
    public struct HabitWeek: Equatable, Sendable, Identifiable {
        public var id: UUID
        public var title: String
        public var frequency: RecurrenceFrequency
        public var timesPerPeriod: Int
        public var done: Int
        public var expected: Int

        public var rate: Double { expected <= 0 ? 1 : min(1, Double(done) / Double(expected)) }
    }

    /// Uma meta na semana. `band` vem dos hábitos diários e semanais (o que pede mais atenção);
    /// metas só com hábito mensal não têm faixa.
    public struct GoalWeek: Equatable, Sendable, Identifiable {
        public var goalID: UUID
        public var band: ReviewLibrary.Band?
        public var habits: [HabitWeek]
        public var id: UUID { goalID }

        /// Hábitos que a revisão pode ajustar ou trocar (o mensal, de valor, fica como está).
        public var adjustable: [HabitWeek] { habits.filter { $0.frequency != .monthly } }
    }

    /// 8a.1, item 13: as metas da revisão. As concluídas e as sem hábito ficam de fora (não há semana para rever).
    public static func goals(_ goals: [Goal]) -> [Goal] {
        goals.filter { !GoalAgenda.isConcluded($0) && !$0.plan.recurringActions.isEmpty }
    }

    public static func week(of goal: Goal, today: DayKey) -> GoalWeek {
        let day = reviewedDay(today: today)
        let into = day.daysIntoWeek
        let monday = day.adding(days: 1 - into)
        let habits = goal.plan.recurringActions.map { habit -> HabitWeek in
            let done: Int
            let expected: Int
            switch habit.frequency {
            case .daily:
                done = Set(habit.completions.filter { $0 >= monday && $0 <= day }).count
                expected = into
            case .weekly, .monthly:
                done = habit.count(inPeriodOf: day)
                expected = habit.timesPerPeriod
            }
            return HabitWeek(id: habit.id, title: habit.title, frequency: habit.frequency,
                             timesPerPeriod: habit.timesPerPeriod, done: min(done, expected), expected: expected)
        }
        let rates = habits.filter { $0.frequency != .monthly }.map(\.rate)
        return GoalWeek(goalID: goal.id, band: rates.min().map(Personalization.band(rate:)), habits: habits)
    }

    // MARK: - Ajustes

    /// O que a pessoa escolheu para um hábito.
    public enum Choice: Equatable, Sendable {
        case keep
        /// Novo número de vezes por período (o ajuste sugerido aceito).
        case times(Int)
        /// Trocar a ação: o hábito ganha outro nome; as marcações continuam.
        case rename(String)
    }

    /// Aplica a escolha ao hábito da meta. Devolve `true` se a meta mudou.
    @discardableResult
    public static func apply(_ choice: Choice, habitID: UUID, to goal: inout Goal) -> Bool {
        guard let i = goal.plan.recurringActions.firstIndex(where: { $0.id == habitID }) else { return false }
        switch choice {
        case .keep:
            return false
        case .times(let n):
            guard n >= 1, n != goal.plan.recurringActions[i].timesPerPeriod else { return false }
            goal.plan.recurringActions[i].timesPerPeriod = n
            return true
        case .rename(let title):
            let clean = title.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !clean.isEmpty, clean != goal.plan.recurringActions[i].title else { return false }
            goal.plan.recurringActions[i].title = clean
            return true
        }
    }

    /// O ajuste sugerido pelo motor para um hábito (o motor identifica o hábito pelo título).
    public static func suggestedTimes(for habit: HabitWeek, in response: AIReviewResponse?) -> Int? {
        response?.adjustments.first { $0.habit == habit.title }?.timesPerPeriod
    }
}
