import Foundation

// Tipos do contrato da IA (docs/IA_CONTRATO.md). Os nomes no JSON são os do contrato, em português.
// Toda resposta passa por `validated()`: resposta fora do formato vira falha e o app usa o plano B.

/// Idioma pedido à IA.
public enum AILanguage: String, Codable, Sendable, CaseIterable {
    case ptBR = "pt-BR"
    case en = "en"

    /// Português para qualquer código que comece com "pt"; inglês para o resto.
    public init(languageCode: String) {
        self = languageCode.lowercased().hasPrefix("pt") ? .ptBR : .en
    }

    public func pick(_ text: LocalizedText) -> String { self == .ptBR ? text.ptBR : text.en }
}

/// Prazo da meta: 90 dias ou o ano.
public enum AIHorizon: String, Codable, Sendable, CaseIterable {
    case ninetyDays = "90d"
    /// Rodada 8a: "6 meses" no "+" de Metas. Só o motor do app usa (o servidor da IA não está em uso na 1.0).
    case sixMonths = "180d"
    case year = "ano"

    public var days: Int {
        switch self {
        case .ninetyDays: 90
        case .sixMonths: 180
        case .year: 365
        }
    }
}

/// Frequência de hábito no contrato.
public enum AIFrequency: String, Codable, Sendable {
    case daily = "diaria"
    case weekly = "semanal"
    case monthly = "mensal"

    public var recurrence: RecurrenceFrequency {
        switch self {
        case .daily: .daily
        case .weekly: .weekly
        case .monthly: .monthly
        }
    }

    public init(_ recurrence: RecurrenceFrequency) {
        switch recurrence {
        case .daily: self = .daily
        case .weekly: self = .weekly
        case .monthly: self = .monthly
        }
    }
}

// MARK: - 1. /v1/plano

public struct AIPlanRequest: Codable, Sendable, Equatable {
    public var dream: String
    public var area: LifeArea
    public var horizon: AIHorizon
    public var language: AILanguage

    enum CodingKeys: String, CodingKey {
        case dream = "sonho", area, horizon = "prazo", language = "idioma"
    }

    public init(dream: String, area: LifeArea, horizon: AIHorizon, language: AILanguage) {
        self.dream = dream
        self.area = area
        self.horizon = horizon
        self.language = language
    }

    /// `sonho` de 1 a 500 caracteres (depois de tirar espaços das pontas).
    public var isValid: Bool {
        let n = dream.trimmingCharacters(in: .whitespacesAndNewlines).count
        return (1...500).contains(n)
    }
}

public struct AIPlanResponse: Codable, Sendable, Equatable {
    public struct GoalPart: Codable, Sendable, Equatable {
        public var text: String
        public var number: Double?
        public var unit: String?
        public var days: Int
        /// Apelido sugerido pela IA (decisão 34). Fora da regra não invalida a resposta: o app limpa ou usa o da área.
        public var nickname: String?
        enum CodingKeys: String, CodingKey {
            case text = "texto", number = "numero", unit = "unidade", days = "prazoDias", nickname = "apelido"
        }
        public init(text: String, number: Double? = nil, unit: String? = nil, days: Int, nickname: String? = nil) {
            self.text = text; self.number = number; self.unit = unit; self.days = days; self.nickname = nickname
        }
    }

    public struct Habit: Codable, Sendable, Equatable {
        public var title: String
        public var frequency: AIFrequency
        public var timesPerPeriod: Int
        public var value: Double?
        public var unit: String?
        enum CodingKeys: String, CodingKey {
            case title = "titulo", frequency = "frequencia", timesPerPeriod = "vezesPorPeriodo", value = "valor", unit = "unidade"
        }
        public init(title: String, frequency: AIFrequency, timesPerPeriod: Int, value: Double? = nil, unit: String? = nil) {
            self.title = title; self.frequency = frequency; self.timesPerPeriod = timesPerPeriod; self.value = value; self.unit = unit
        }
    }

    public struct Task: Codable, Sendable, Equatable {
        public var title: String
        public var days: Int
        enum CodingKeys: String, CodingKey { case title = "titulo", days = "prazoDias" }
        public init(title: String, days: Int) { self.title = title; self.days = days }
    }

    public struct Milestone: Codable, Sendable, Equatable {
        public var title: String
        public var afterDays: Int
        enum CodingKeys: String, CodingKey { case title = "titulo", afterDays = "aposDias" }
        public init(title: String, afterDays: Int) { self.title = title; self.afterDays = afterDays }
    }

    public var goal: GoalPart
    public var habits: [Habit]
    public var tasks: [Task]
    public var milestones: [Milestone]
    public var affirmations: [String]

    enum CodingKeys: String, CodingKey {
        case goal = "meta", habits = "habitos", tasks = "tarefas", milestones = "marcos", affirmations = "afirmacoes"
    }

    public init(goal: GoalPart, habits: [Habit], tasks: [Task], milestones: [Milestone], affirmations: [String]) {
        self.goal = goal; self.habits = habits; self.tasks = tasks; self.milestones = milestones; self.affirmations = affirmations
    }

    /// Formato do contrato: 2–3 hábitos, 1–2 tarefas, 2–4 marcos, 3–5 afirmações, textos não vazios.
    public var isValid: Bool {
        func filled(_ s: String) -> Bool { !s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        return filled(goal.text) && goal.days > 0
            && (2...3).contains(habits.count) && habits.allSatisfy { filled($0.title) && $0.timesPerPeriod >= 1 }
            && (1...2).contains(tasks.count) && tasks.allSatisfy { filled($0.title) && $0.days >= 0 }
            && (2...4).contains(milestones.count) && milestones.allSatisfy { filled($0.title) && $0.afterDays >= 0 }
            && (3...5).contains(affirmations.count) && affirmations.allSatisfy(filled)
    }
}

// MARK: - 2. /v1/mural

public struct AIBoardsRequest: Codable, Sendable, Equatable {
    public struct GoalItem: Codable, Sendable, Equatable {
        public var id: String
        public var area: LifeArea
        public var text: String
        enum CodingKeys: String, CodingKey { case id, area, text = "texto" }
        public init(id: String, area: LifeArea, text: String) { self.id = id; self.area = area; self.text = text }
    }

    public var goals: [GoalItem]
    public var focus: LifeArea?
    public var quantity: Int
    public var language: AILanguage

    enum CodingKeys: String, CodingKey { case goals = "metas", focus = "focoDoMes", quantity = "quantidade", language = "idioma" }

    public init(goals: [GoalItem], focus: LifeArea?, quantity: Int, language: AILanguage) {
        self.goals = goals; self.focus = focus; self.quantity = quantity; self.language = language
    }

    /// `focoDoMes` sai como `null` quando não há foco (o contrato pede o campo).
    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(goals, forKey: .goals)
        try c.encode(focus, forKey: .focus)
        try c.encode(quantity, forKey: .quantity)
        try c.encode(language, forKey: .language)
    }

    /// 1 a 20 metas, quantidade de 1 a 3.
    public var isValid: Bool { (1...20).contains(goals.count) && (1...3).contains(quantity) }
}

public struct AIBoardsResponse: Codable, Sendable, Equatable {
    public struct Subtheme: Codable, Sendable, Equatable {
        public var id: String
        public var weight: Int
        public var words: [String]
        enum CodingKeys: String, CodingKey { case id, weight = "peso", words = "palavras" }
        public init(id: String, weight: Int, words: [String] = []) { self.id = id; self.weight = weight; self.words = words }

        public init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            id = try c.decode(String.self, forKey: .id)
            weight = try c.decode(Int.self, forKey: .weight)
            words = try c.decodeIfPresent([String].self, forKey: .words) ?? []
        }
    }

    public struct BoardItem: Codable, Sendable, Equatable {
        public var title: String
        public var layout: Int
        public var goalIDs: [String]
        public var subthemes: [Subtheme]
        public var affirmations: [String]
        enum CodingKeys: String, CodingKey {
            case title = "titulo", layout, goalIDs = "metas", subthemes = "subtemas", affirmations = "afirmacoes"
        }
        public init(title: String, layout: Int, goalIDs: [String], subthemes: [Subtheme], affirmations: [String]) {
            self.title = title; self.layout = layout; self.goalIDs = goalIDs; self.subthemes = subthemes; self.affirmations = affirmations
        }

        public var boardLayout: BoardLayout? { BoardLayout(rawValue: layout) }
    }

    public var boards: [BoardItem]

    enum CodingKeys: String, CodingKey { case boards = "murais" }

    public init(boards: [BoardItem]) { self.boards = boards }

    /// Formato do contrato: layout 4/6/9, 2–6 subtemas da lista com peso 1–3, 3–5 afirmações.
    /// `faith` só vale se algum texto das metas fala de fé.
    public func isValid(for request: AIBoardsRequest) -> Bool {
        let ids = Set(request.goals.map(\.id))
        let faithAllowed = request.goals.contains { ImageSubthemes.mentionsFaith($0.text) }
        // Exatamente a quantidade pedida (contrato, 11/12); menos ou mais é fora do formato.
        guard boards.count == request.quantity else { return false }
        return boards.allSatisfy { b in
            b.boardLayout != nil
                && !b.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && b.goalIDs.allSatisfy(ids.contains)
                && (2...6).contains(b.subthemes.count)
                && b.subthemes.allSatisfy { s in
                    guard let sub = ImageSubthemes.subtheme(id: s.id) else { return false }
                    return (1...3).contains(s.weight) && (faithAllowed || !sub.needsFaithMention)
                }
                && (3...5).contains(b.affirmations.count)
        }
    }
}

// MARK: - 3. /v1/revisao

public struct AIReviewRequest: Codable, Sendable, Equatable {
    public struct GoalPart: Codable, Sendable, Equatable {
        public var text: String
        public var area: LifeArea
        enum CodingKeys: String, CodingKey { case text = "texto", area }
        public init(text: String, area: LifeArea) { self.text = text; self.area = area }
    }

    public struct Habit: Codable, Sendable, Equatable {
        public var title: String
        public var frequency: AIFrequency
        public var timesPerPeriod: Int
        public var doneThisWeek: Int
        enum CodingKeys: String, CodingKey {
            case title = "titulo", frequency = "frequencia", timesPerPeriod = "vezesPorPeriodo", doneThisWeek = "cumpridasNaSemana"
        }
        public init(title: String, frequency: AIFrequency, timesPerPeriod: Int, doneThisWeek: Int) {
            self.title = title; self.frequency = frequency; self.timesPerPeriod = timesPerPeriod; self.doneThisWeek = doneThisWeek
        }
    }

    public struct Answers: Codable, Sendable, Equatable {
        public var wentWell: String
        public var gotStuck: String
        public var change: String
        enum CodingKeys: String, CodingKey { case wentWell = "deuCerto", gotStuck = "travou", change = "muda" }
        public init(wentWell: String, gotStuck: String, change: String) {
            self.wentWell = wentWell; self.gotStuck = gotStuck; self.change = change
        }
    }

    public var goal: GoalPart
    public var habits: [Habit]
    public var answers: Answers
    public var language: AILanguage

    enum CodingKeys: String, CodingKey { case goal = "meta", habits = "habitos", answers = "respostas", language = "idioma" }

    public init(goal: GoalPart, habits: [Habit], answers: Answers, language: AILanguage) {
        self.goal = goal; self.habits = habits; self.answers = answers; self.language = language
    }
}

public struct AIReviewResponse: Codable, Sendable, Equatable {
    public struct Adjustment: Codable, Sendable, Equatable {
        public var habit: String
        public var timesPerPeriod: Int
        enum CodingKeys: String, CodingKey { case habit = "habito", timesPerPeriod = "vezesPorPeriodo" }
        public init(habit: String, timesPerPeriod: Int) { self.habit = habit; self.timesPerPeriod = timesPerPeriod }
    }

    public var suggestion: String
    public var adjustments: [Adjustment]

    enum CodingKeys: String, CodingKey { case suggestion = "sugestao", adjustments = "ajustes" }

    public init(suggestion: String, adjustments: [Adjustment] = []) {
        self.suggestion = suggestion; self.adjustments = adjustments
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        suggestion = try c.decode(String.self, forKey: .suggestion)
        adjustments = try c.decodeIfPresent([Adjustment].self, forKey: .adjustments) ?? []
    }

    public var isValid: Bool {
        !suggestion.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && adjustments.allSatisfy { $0.timesPerPeriod >= 1 }
    }
}

/// Resposta 422.
public struct AIRefusal: Codable, Sendable, Equatable {
    public var text: String
    enum CodingKeys: String, CodingKey { case text = "recusa" }
    public init(text: String) { self.text = text }
}
