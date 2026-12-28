import Foundation

/// Nível 1: o sonho (longo prazo, sem número). Ex.: "Ter um corpo saudável e cheio de energia".
public struct Dream: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    public var area: LifeArea
    public var text: String

    public init(id: UUID = UUID(), area: LifeArea, text: String) {
        self.id = id
        self.area = area
        self.text = text
    }
}

/// Nível 2: a meta. Tem área, texto, ranking de prioridade e data-alvo opcional.
///
/// `priorityRank`: 1 é a mais importante. Empates são permitidos (duas metas com 2).
public struct Goal: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    public var dreamID: UUID?
    public var area: LifeArea
    public var text: String
    public var priorityRank: Int
    public var targetDate: DayKey?
    public var plan: ActionPlan
    /// Apelido da meta (decisão 34): 1 ou 2 palavras, até 16 caracteres ("Japão", "Corpo").
    /// `nil` em dados antigos ou quando a IA mandou algo fora da regra: aí vale o nome curto da área.
    public var nickname: String?
    /// Rodada 8a: o dia em que ela tocou em "Concluir". `nil` em dado antigo e nas metas em andamento.
    public var concludedOn: DayKey?
    /// Rodada 10: o dia em que ela tocou em "Pausar". `nil` em andamento e em dado antigo. Pausada, a meta sai de Hoje, da semana,
    /// do widget, da revisão e de "Meu ano"; as marcações e os murais dela continuam.
    public var pausedOn: DayKey?
    /// Rodada 10: o dia em que a meta nasceu, para a conta do caminho (`GoalProgress`). `nil` em dado antigo: vale a 1ª marcação.
    public var createdOn: DayKey?

    public init(
        id: UUID = UUID(),
        dreamID: UUID? = nil,
        area: LifeArea,
        text: String,
        priorityRank: Int,
        targetDate: DayKey? = nil,
        plan: ActionPlan = ActionPlan(),
        nickname: String? = nil,
        concludedOn: DayKey? = nil,
        pausedOn: DayKey? = nil,
        createdOn: DayKey? = nil
    ) {
        self.id = id
        self.dreamID = dreamID
        self.area = area
        self.text = text
        self.priorityRank = priorityRank
        self.targetDate = targetDate
        self.plan = plan
        self.nickname = GoalNickname.clean(nickname)
        self.concludedOn = concludedOn
        self.pausedOn = pausedOn
        self.createdOn = createdOn
    }

    /// O nome curto que a pessoa lê: o apelido ou, sem ele, o nome curto da área.
    public func shortName(_ language: AILanguage) -> String {
        nickname ?? language.pick(area.shortName)
    }

    /// Progresso da meta pelas ações, de 0 a 1.
    ///
    /// - Ação pontual conta 0 ou 1.
    /// - Ação recorrente conta só se tiver total-alvo (aí vale o progresso dela).
    /// - `nil` quando nada conta (meta sem ação): a tela mostra "sem ações", nunca 0% falso.
    public var progress: Double? {
        var parts: [Double] = plan.oneTimeActions.map { $0.isDone ? 1 : 0 }
        parts += plan.recurringActions.compactMap(\.progress)
        guard !parts.isEmpty else { return nil }
        return parts.reduce(0, +) / Double(parts.count)
    }
}

/// Nível 3: o plano de ação da meta.
public struct ActionPlan: Codable, Sendable, Equatable {
    public var oneTimeActions: [OneTimeAction]
    public var recurringActions: [RecurringAction]
    /// Marcos opcionais da meta ("Primeiros 2 kg"). Não contam no progresso.
    public var milestones: [Milestone]

    public init(oneTimeActions: [OneTimeAction] = [], recurringActions: [RecurringAction] = [], milestones: [Milestone] = []) {
        self.oneTimeActions = oneTimeActions
        self.recurringActions = recurringActions
        self.milestones = milestones
    }

    private enum CodingKeys: String, CodingKey { case oneTimeActions, recurringActions, milestones }

    /// Dado salvo antes dos marcos lê sem eles.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            oneTimeActions: try c.decodeIfPresent([OneTimeAction].self, forKey: .oneTimeActions) ?? [],
            recurringActions: try c.decodeIfPresent([RecurringAction].self, forKey: .recurringActions) ?? [],
            milestones: try c.decodeIfPresent([Milestone].self, forKey: .milestones) ?? []
        )
    }

    public var isEmpty: Bool { oneTimeActions.isEmpty && recurringActions.isEmpty }
}

/// Marco da meta: um ponto de checagem com data ("Primeiros 2 kg" até 10/01).
public struct Milestone: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    public var title: String
    public var date: DayKey?
    public var isReached: Bool

    public init(id: UUID = UUID(), title: String, date: DayKey? = nil, isReached: Bool = false) {
        self.id = id
        self.title = title
        self.date = date
        self.isReached = isReached
    }
}

/// Ação pontual: tarefa feita uma vez. Ex.: "Tirar o passaporte".
public struct OneTimeAction: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    public var title: String
    public var date: DayKey?
    public var isDone: Bool
    /// Rodada 10: o dia em que ela marcou. O passo feito hoje continua em Hoje, já marcado. `nil` em dado antigo.
    public var doneOn: DayKey?

    public init(id: UUID = UUID(), title: String, date: DayKey? = nil, isDone: Bool = false, doneOn: DayKey? = nil) {
        self.id = id
        self.title = title
        self.date = date
        self.isDone = isDone
        self.doneOn = isDone ? doneOn : nil
    }

    /// Marca ou desmarca, guardando o dia.
    public mutating func setDone(_ done: Bool, on day: DayKey) {
        isDone = done
        doneOn = done ? day : nil
    }
}

/// Frequência de uma ação recorrente.
public enum RecurrenceFrequency: String, Codable, Sendable, CaseIterable {
    case daily
    case weekly
    case monthly

    /// Chave do período que contém o dia (dia, semana segunda-domingo, ou mês).
    public func periodIndex(of day: DayKey) -> Int {
        switch self {
        case .daily: day.dayNumber
        case .weekly: day.weekIndex
        case .monthly: day.monthKey.index
        }
    }
}

/// Ação recorrente: hábito com frequência. Ex.: "Guardar R$ 500 por mês" até "R$ 3.000",
/// ou "Treinar 3x por semana".
public struct RecurringAction: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    public var title: String
    public var frequency: RecurrenceFrequency
    /// Vezes por período (ex.: 3 por semana). Mínimo e padrão: 1.
    public var timesPerPeriod: Int {
        didSet { timesPerPeriod = max(1, timesPerPeriod) }
    }
    /// Valor por ocorrência (ex.: 500). Opcional: "meditar todo dia" não tem valor.
    public var amountPerOccurrence: Double?
    /// Total-alvo (ex.: 3.000). Opcional.
    public var targetTotal: Double?
    /// Uma entrada por marcação (o mesmo dia pode aparecer mais de uma vez). Ao marcar, no máximo `timesPerPeriod` por período;
    /// um período antigo pode ter mais, se as vezes diminuíram depois.
    public private(set) var completions: [DayKey]
    /// Rodada 8a, "Quando?": opcional ("Depois do café"). Os lembretes ainda não usam.
    public var when: StepWhen?

    public init(
        id: UUID = UUID(),
        title: String,
        frequency: RecurrenceFrequency,
        timesPerPeriod: Int = 1,
        amountPerOccurrence: Double? = nil,
        targetTotal: Double? = nil,
        completions: [DayKey] = [],
        when: StepWhen? = nil
    ) {
        self.id = id
        self.title = title
        self.frequency = frequency
        self.timesPerPeriod = max(1, timesPerPeriod)
        self.amountPerOccurrence = amountPerOccurrence
        self.targetTotal = targetTotal
        self.completions = []
        self.when = when
        for day in completions { markDone(on: day) }
    }

    private enum CodingKeys: String, CodingKey {
        case id, title, frequency, timesPerPeriod, amountPerOccurrence, targetTotal, completions, when
    }

    /// Lê dados salvos. Campo ausente (dado antigo) usa o padrão. As marcações voltam como foram gravadas: diminuir as vezes por
    /// semana não apaga o que ela já fez.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try c.decode(UUID.self, forKey: .id),
            title: try c.decode(String.self, forKey: .title),
            frequency: try c.decode(RecurrenceFrequency.self, forKey: .frequency),
            timesPerPeriod: try c.decodeIfPresent(Int.self, forKey: .timesPerPeriod) ?? 1,
            amountPerOccurrence: try c.decodeIfPresent(Double.self, forKey: .amountPerOccurrence),
            targetTotal: try c.decodeIfPresent(Double.self, forKey: .targetTotal),
            when: try? c.decodeIfPresent(StepWhen.self, forKey: .when)
        )
        restore(completions: try c.decodeIfPresent([DayKey].self, forKey: .completions) ?? [])
    }

    /// Põe as marcações de volta como estavam, sem o limite do período.
    mutating func restore(completions days: [DayKey]) { completions = days.sorted() }

    /// Marca uma vez no período do dia. Quando o período já tem as vezes do alvo,
    /// não soma e devolve `false`.
    @discardableResult
    public mutating func markDone(on day: DayKey) -> Bool {
        guard count(inPeriodOf: day) < timesPerPeriod else { return false }
        completions.append(day)
        completions.sort()
        return true
    }

    /// Desfaz uma marcação do período do dia (a mais recente).
    public mutating func unmarkDone(inPeriodOf day: DayKey) {
        let period = frequency.periodIndex(of: day)
        if let i = completions.lastIndex(where: { frequency.periodIndex(of: $0) == period }) {
            completions.remove(at: i)
        }
    }

    /// Quantas vezes foi marcada no período do dia.
    public func count(inPeriodOf day: DayKey) -> Int {
        let period = frequency.periodIndex(of: day)
        return completions.filter { frequency.periodIndex(of: $0) == period }.count
    }

    /// `true` quando o período do dia já tem todas as vezes do alvo.
    public func isDone(inPeriodOf day: DayKey) -> Bool {
        count(inPeriodOf: day) >= timesPerPeriod
    }

    /// Valor acumulado (marcações × valor). `nil` se a ação não tem valor.
    public var accumulated: Double? {
        guard let amount = amountPerOccurrence else { return nil }
        return Double(completions.count) * amount
    }

    /// Progresso até o total-alvo, de 0 a 1 (para em 100%, mesmo passando do alvo).
    /// `nil` se falta valor por ocorrência ou total-alvo, ou se o total-alvo não é positivo.
    public var progress: Double? {
        guard let accumulated, let target = targetTotal, target > 0 else { return nil }
        return min(1, max(0, accumulated / target))
    }
}

/// Ranking de prioridade das metas.
public enum GoalRanking {
    /// Metas em ordem de prioridade (1 primeiro). Empates ficam juntos, em ordem estável
    /// (área e depois texto e id), para a lista não pular de lugar.
    public static func ordered(_ goals: [Goal]) -> [Goal] {
        goals.sorted { a, b in
            if a.priorityRank != b.priorityRank { return a.priorityRank < b.priorityRank }
            if a.area != b.area { return a.area < b.area }
            if a.text != b.text { return a.text < b.text }
            return a.id.uuidString < b.id.uuidString
        }
    }

    /// "Deixar em foco" (rodada 10): a meta vira a primeira; as outras continuam na mesma ordem. Os murais dela passam a pesar
    /// mais na escolha do mural do dia (`weights`).
    public static func puttingFirst(_ id: UUID, in goals: [Goal]) -> [Goal] {
        guard goals.contains(where: { $0.id == id }) else { return goals }
        let sorted = ordered(goals)
        let order = sorted.filter { $0.id == id } + sorted.filter { $0.id != id }
        let rank = Dictionary(order.enumerated().map { ($1.id, $0 + 1) }, uniquingKeysWith: { a, _ in a })
        return goals.map { goal in
            var goal = goal
            goal.priorityRank = rank[goal.id] ?? goal.priorityRank
            return goal
        }
    }

    /// Peso de cada meta para os sorteios: a de maior prioridade pesa mais.
    ///
    /// Usa o ranking "denso": com k posições distintas, a 1ª pesa k e a última pesa 1.
    /// Metas empatadas pesam igual. Ex.: ranks [1, 2, 2, 5] → pesos [3, 2, 2, 1].
    public static func weights(_ goals: [Goal]) -> [UUID: Double] {
        let distinctRanks = Array(Set(goals.map(\.priorityRank))).sorted()
        let k = distinctRanks.count
        var position: [Int: Int] = [:]
        for (i, rank) in distinctRanks.enumerated() { position[rank] = i }
        var result: [UUID: Double] = [:]
        for goal in goals {
            result[goal.id] = Double(k - position[goal.priorityRank]!)
        }
        return result
    }

    /// Peso de cada área: o maior peso entre as metas daquela área.
    public static func areaWeights(_ goals: [Goal]) -> [LifeArea: Double] {
        let w = weights(goals)
        var result: [LifeArea: Double] = [:]
        for goal in goals {
            result[goal.area] = max(result[goal.area] ?? 0, w[goal.id]!)
        }
        return result
    }
}

/// Regra do apelido da meta (decisão 34): de 1 a 2 palavras e até 16 caracteres.
public enum GoalNickname {
    public static let maxLength = 16
    public static let maxWords = 2

    /// Limpa o apelido que veio da IA ou da pessoa.
    ///
    /// - Tira espaços extras e pontuação das pontas (aspas, ponto final).
    /// - Mais de 2 palavras: fica com as 2 primeiras.
    /// - Passou de 16 caracteres: tenta só a 1ª palavra; se nem ela cabe, `nil` (vale o nome curto da área).
    /// - Nunca corta uma palavra no meio.
    public static func clean(_ raw: String?) -> String? {
        guard let raw else { return nil }
        let edges = CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters).union(.symbols)
        let words = raw.components(separatedBy: .whitespacesAndNewlines)
            .map { $0.trimmingCharacters(in: edges) }
            .filter { !$0.isEmpty }
        guard !words.isEmpty else { return nil }
        let two = words.prefix(maxWords).joined(separator: " ")
        if two.count <= maxLength { return two }
        if words[0].count <= maxLength { return words[0] }
        return nil
    }

    /// Confere se o texto já está dentro da regra (sem precisar limpar).
    public static func isValid(_ text: String) -> Bool { clean(text) == text }
}
