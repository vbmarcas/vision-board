import Foundation

/// O dia a dia das metas (rodada 6b, item 50; rodada 10): o que é de hoje, desta semana e de depois.
///
/// As regras:
/// - Hoje: os hábitos que ainda pedem vez no período e os passos pontuais com data até hoje, inclusive os atrasados. O que ela
///   marcou hoje continua na lista, já marcado: a conta "1 de 4" fica certa e dá para desmarcar.
/// - Em ordem de dia: "Depois do café" antes de "Antes de dormir"; os passos sem hora conhecida vêm depois, na ordem das metas.
/// - Meta pausada sai de tudo. Meta concluída também; dela, só fica em Hoje o que foi marcado hoje.
/// - Esta semana: os passos pontuais com data de amanhã até 7 dias à frente, por dia. Os hábitos não
///   entram: eles se repetem e já estão em Hoje todo dia (senão, um hábito diário ocuparia os 7 dias).
/// - Passos sem data (ou com data além de 7 dias) ficam só dentro da própria meta: não há seção para eles
///   (decisão 47). Hoje e Esta semana mostram só passos com data e hábitos.
/// - Os feitos não entram em Esta semana.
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
        /// "Quando?" do hábito ("Depois do café").
        public var when: StepWhen? = nil
        /// Do hábito: quantas vezes já foi feito no período de hoje, de quantas, e o período. "2 de 3 na semana".
        public var count: Int = 0
        public var times: Int = 1
        public var frequency: RecurrenceFrequency? = nil
    }

    public struct Day: Sendable, Equatable {
        public var day: DayKey
        public var steps: [Step]
    }

    /// Quantos dias à frente "Esta semana" mostra.
    public static let weekDays = 7

    /// Em andamento: nem concluída, nem pausada. Só estas entram no dia a dia.
    public static func isActive(_ goal: Goal) -> Bool { !isConcluded(goal) && goal.pausedOn == nil }

    /// Pausada por ela (e não concluída).
    public static func isPaused(_ goal: Goal) -> Bool { goal.pausedOn != nil && !isConcluded(goal) }

    /// Os passos de hoje. `goals`: todas as metas, na ordem dela.
    /// Passo sem data (o que ela escreve em "Uma vez") também aparece, um por meta, até ser feito.
    public static func today(_ goals: [Goal], today: DayKey) -> [Step] {
        var rows: [Step] = []
        for goal in goals where !isPaused(goal) {
            // Da concluída, só o que foi marcado hoje: marcar o último passo não o faz sumir da frente dela.
            let active = isActive(goal)
            for action in goal.plan.recurringActions {
                let done = action.completions.contains(today)
                guard done || (active && !action.isDone(inPeriodOf: today)) else { continue }
                rows.append(Step(id: action.id, goalID: goal.id, area: goal.area, kind: .recurring,
                                 title: action.title, date: today, isDone: done, when: action.when,
                                 count: action.count(inPeriodOf: today), times: action.timesPerPeriod,
                                 frequency: action.frequency))
            }
            let undated = undatedStep(of: goal, today: today)
            for action in goal.plan.oneTimeActions {
                if action.isDone {
                    guard action.doneOn == today else { continue }
                } else {
                    guard active, action.date.map({ $0 <= today }) ?? (action.id == undated) else { continue }
                }
                rows.append(Step(id: action.id, goalID: goal.id, area: goal.area, kind: .oneTime,
                                 title: action.title, date: action.date, isDone: action.isDone))
            }
        }
        return inDayOrder(rows)
    }

    /// O passo sem data da vez: o primeiro por fazer. No dia em que ela marca um, o próximo espera até amanhã (senão a lista do dia
    /// nunca acabaria).
    static func undatedStep(of goal: Goal, today: DayKey) -> UUID? {
        let undated = goal.plan.oneTimeActions.filter { $0.date == nil }
        if undated.contains(where: { $0.isDone && $0.doneOn == today }) { return nil }
        return undated.first { !$0.isDone }?.id
    }

    /// Na ordem do dia, sem mudar a ordem de quem empata.
    static func inDayOrder(_ rows: [Step]) -> [Step] {
        func moment(_ step: Step) -> Int {
            step.when?.option.flatMap { StepWhen.Option.allCases.firstIndex(of: $0) } ?? StepWhen.Option.allCases.count
        }
        return rows.enumerated().sorted { a, b in
            let x = moment(a.element), y = moment(b.element)
            return x != y ? x < y : a.offset < b.offset
        }.map(\.element)
    }

    /// Os próximos 7 dias (sem hoje), só os dias com passo, em ordem.
    public static func week(_ goals: [Goal], today: DayKey) -> [Day] {
        let last = today.adding(days: weekDays)
        var byDay: [DayKey: [Step]] = [:]
        for goal in goals where isActive(goal) {
            for action in goal.plan.oneTimeActions where !action.isDone {
                guard let date = action.date, date > today, date <= last else { continue }
                byDay[date, default: []].append(Step(id: action.id, goalID: goal.id, area: goal.area, kind: .oneTime,
                                                     title: action.title, date: date, isDone: false))
            }
        }
        return byDay.keys.sorted().map { Day(day: $0, steps: byDay[$0]!) }
    }

    /// "3 de 8 passos": os passos pontuais da meta. Os hábitos se repetem e não contam aqui; os marcos também não
    /// (rodada 8a: o app não os mostra em lugar nenhum, então não entram na conta).
    public static func stepCount(_ goal: Goal) -> (done: Int, total: Int) {
        let tasks = goal.plan.oneTimeActions
        return (tasks.filter(\.isDone).count, tasks.count)
    }

    /// Concluída (rodada 8a):
    /// - ela tocou em "Concluir" (`concludedOn`); ou
    /// - sozinha: tem tarefas, todas feitas, e nenhum hábito sem alvo; os hábitos com alvo chegaram nele.
    ///   Com 1 tarefa feita e 2 hábitos sem alvo, a meta continua ativa.
    public static func isConcluded(_ goal: Goal) -> Bool {
        if goal.concludedOn != nil { return true }
        let tasks = goal.plan.oneTimeActions
        guard !tasks.isEmpty, tasks.allSatisfy(\.isDone) else { return false }
        return goal.plan.recurringActions.allSatisfy { ($0.progress ?? 0) >= 1 }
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

/// O andamento de uma meta (rodada 10): o caminho todo e a semana.
public enum GoalProgress {
    /// O caminho da meta, de 0 a 1 ("35%"). `nil` sem passos: a tela nunca mostra um 0% falso.
    ///
    /// - Meta de valor ("Guardar R$ 500 por mês" até R$ 9.000): o que já foi juntado.
    /// - As outras: a média dos passos. Tarefa conta 0 ou 1; hábito conta as marcações feitas sobre as que cabem do começo da meta
    ///   até a data dela. Toda marcação soma e nenhuma se perde: falhar um dia não apaga o caminho.
    public static func overall(_ goal: Goal, today: DayKey) -> Double? {
        if let money = goal.plan.recurringActions.compactMap(\.progress).first { return money }
        let start = self.start(goal, today: today)
        let end = goal.targetDate ?? start.adding(days: 365)
        var parts: [Double] = goal.plan.oneTimeActions.map { $0.isDone ? 1 : 0 }
        parts += goal.plan.recurringActions.map { habit in
            let periods = max(1, habit.frequency.periodIndex(of: end) - habit.frequency.periodIndex(of: start) + 1)
            return min(1, Double(habit.completions.count) / Double(periods * habit.timesPerPeriod))
        }
        guard !parts.isEmpty else { return nil }
        return parts.reduce(0, +) / Double(parts.count)
    }

    /// "35%". Só chega a 100 com tudo feito, e a primeira marcação já aparece: nem 99,6% vira 100, nem 0,3% vira 0.
    public static func percent(_ goal: Goal, today: DayKey) -> Int {
        let value = overall(goal, today: today) ?? 0
        if value <= 0 { return 0 }
        if value >= 1 { return 100 }
        return min(99, max(1, Int((value * 100).rounded())))
    }

    /// O começo da meta: o dia em que ela nasceu ou, em dado antigo, a primeira marcação.
    static func start(_ goal: Goal, today: DayKey) -> DayKey {
        let marks = goal.plan.recurringActions.flatMap(\.completions) + goal.plan.oneTimeActions.compactMap(\.doneOn)
        return ([goal.createdOn].compactMap { $0 } + marks).min() ?? today
    }

    /// "3 de 11 passos nesta semana": o que a semana (segunda a domingo) pede desta meta e o que já foi feito.
    ///
    /// - Hábito diário: os 7 dias; na semana em que a meta nasceu, do dia dela até domingo.
    /// - Semanal: as vezes por semana. Mensal: só enquanto o mês pede, e na semana em que ela marcou.
    /// - Tarefa: as com data até domingo (inclusive as atrasadas), a sem data da vez e as feitas nesta semana.
    public static func week(_ goal: Goal, today: DayKey) -> (done: Int, total: Int) {
        let monday = today.adding(days: 1 - today.daysIntoWeek)
        let sunday = monday.adding(days: 6)
        var done = 0, total = 0
        for habit in goal.plan.recurringActions {
            let marks = habit.completions.filter { $0 >= monday && $0 <= sunday }.count
            let asked: Int
            switch habit.frequency {
            case .daily:
                let missed = goal.createdOn.map { min(6, max(0, monday.days(until: $0))) } ?? 0
                asked = (7 - missed) * habit.timesPerPeriod
            case .weekly:
                asked = habit.timesPerPeriod
            case .monthly:
                let month = RecurrenceFrequency.monthly.periodIndex(of: today)
                let before = habit.completions.filter { $0 < monday && RecurrenceFrequency.monthly.periodIndex(of: $0) == month }.count
                asked = max(marks, habit.timesPerPeriod - before)
            }
            total += asked
            done += min(marks, asked)
        }
        for task in goal.plan.oneTimeActions {
            if task.isDone {
                guard let day = task.doneOn, day >= monday, day <= sunday else { continue }
                total += 1
                done += 1
            } else if task.date.map({ $0 <= sunday }) ?? (task.id == GoalAgenda.undatedStep(of: goal, today: today)) {
                total += 1
            }
        }
        return (done, total)
    }
}
