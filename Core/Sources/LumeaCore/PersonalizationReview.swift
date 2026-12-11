import Foundation

// Revisão guiada e títulos dos murais pelo motor (decisão 36, docs/PERSONALIZACAO.md),
// a partir de `revisao.json` e `murais.json`. Saída no formato do contrato (`AIReviewResponse`, título do mural).

/// `revisao.json`.
public struct ReviewLibrary: Sendable, Equatable {
    public enum Band: String, CaseIterable, Sendable { case weak = "fraco", medium = "medio", strong = "forte", strongUp = "forteSobe" }

    public struct Motive: Sendable, Equatable {
        public var id: String
        public var words: [AILanguage: [String]]
        public var suggestions: [LocalizedText]
    }

    public var phrases: [Band: [LocalizedText]]
    /// Na ordem de `ordemMotivos` (empate fica com o primeiro). `outro` não tem palavras.
    public var motives: [Motive]

    public static let motiveIDs: Set<String> = ["tempo", "cansaco", "esqueci", "dinheiro", "motivacao", "saude", "outro"]
}

/// `murais.json`: modelos de título.
public struct BoardTitleLibrary: Sendable, Equatable {
    public enum Kind: String, CaseIterable, Sendable {
        case oneGoal = "umaMeta", twoGoals = "duasMetas", threeOrMore = "tresOuMais", focus = "foco", month = "mes", general = "geral"
    }
    public var titles: [Kind: [LocalizedText]]
    public var areaNames: [LifeArea: LocalizedText]
}

struct RawReview: Decodable {
    struct Motive: Decodable { let palavras: LibWords; let sugestoes: [LibText] }
    let habito: [String: [LibText]]
    let motivos: [String: Motive]
    let ordemMotivos: [String]

    func library() throws -> ReviewLibrary {
        var phrases: [ReviewLibrary.Band: [LocalizedText]] = [:]
        for (key, list) in habito {
            guard let band = ReviewLibrary.Band(rawValue: key) else { throw LibraryError.file("revisao", "faixa desconhecida: \(key)") }
            phrases[band] = list.map(\.text)
        }
        let motives = try ordemMotivos.map { id -> ReviewLibrary.Motive in
            guard let raw = motivos[id] else { throw LibraryError.file("revisao", "motivo sem conteúdo: \(id)") }
            return .init(id: id, words: raw.palavras.byLanguage, suggestions: raw.sugestoes.map(\.text))
        }
        if Set(ordemMotivos) != Set(motivos.keys) { throw LibraryError.file("revisao", "ordemMotivos diferente dos motivos") }
        return ReviewLibrary(phrases: phrases, motives: motives)
    }
}

struct RawBoardTitles: Decodable {
    let titulos: [String: [LibText]]
    let areas: [String: LibText]

    func library() throws -> BoardTitleLibrary {
        var titles: [BoardTitleLibrary.Kind: [LocalizedText]] = [:]
        for (key, list) in titulos {
            guard let kind = BoardTitleLibrary.Kind(rawValue: key) else { throw LibraryError.file("murais", "tipo de título desconhecido: \(key)") }
            titles[kind] = list.map(\.text)
        }
        var names: [LifeArea: LocalizedText] = [:]
        for (key, text) in areas {
            guard let area = LifeArea(rawValue: key) else { throw LibraryError.file("murais", "área desconhecida: \(key)") }
            names[area] = text.text
        }
        return BoardTitleLibrary(titles: titles, areaNames: names)
    }
}

// MARK: - Revisão guiada

extension Personalization {
    /// Taxa da semana de um hábito semanal: cumpridas ÷ vezes por período.
    static func weeklyRate(_ habit: RecurringAction, on day: DayKey) -> Double {
        Double(habit.count(inPeriodOf: day)) / Double(max(1, habit.timesPerPeriod))
    }

    static func band(rate: Double) -> ReviewLibrary.Band {
        rate < 0.4 ? .weak : rate < 0.9 ? .medium : .strong
    }

    /// Revisão da semana de uma meta: frase da faixa do hábito que mais pede atenção, mais a sugestão do
    /// motivo lido em "o que travou", e os ajustes (uma vez a menos no fraco; uma a mais depois de 3 semanas fortes).
    /// Só os hábitos semanais entram na conta, como no contrato (`cumpridasNaSemana`).
    public static func review(goal: Goal, answers: AIReviewRequest.Answers, today: DayKey, language: AILanguage,
                              library: PersonalizationLibrary = .bundled) -> AIReviewResponse? {
        guard let review = library.review else { return nil }
        return Self.review(goal: goal, motive: motive(of: answers.gotStuck, in: review), review: review, today: today,
                           language: language)
    }

    /// A mesma revisão com o motivo escolhido na tela (um dos `ReviewLibrary.motiveIDs`).
    /// `nil` ("nada atrapalhou"): só a frase do hábito, sem a sugestão do motivo.
    public static func review(goal: Goal, motiveID: String?, today: DayKey, language: AILanguage,
                              library: PersonalizationLibrary = .bundled) -> AIReviewResponse? {
        guard let review = library.review else { return nil }
        let motive = motiveID.flatMap { id in review.motives.first { $0.id == id } }
        return Self.review(goal: goal, motive: motive, review: review, today: today, language: language)
    }

    static func review(goal: Goal, motive: ReviewLibrary.Motive?, review: ReviewLibrary, today: DayKey,
                       language: AILanguage) -> AIReviewResponse? {
        var random = SeededRandom(seed: StableHash.fnv1a("revisao|\(goal.id.uuidString)|\(today.weekIndex)"))
        var adjustments: [AIReviewResponse.Adjustment] = []
        var focus: (habit: RecurringAction, band: ReviewLibrary.Band, times: Int, rate: Double)?

        for habit in goal.plan.recurringActions where habit.frequency == .weekly {
            let rate = weeklyRate(habit, on: today)
            var band = band(rate: rate)
            var times = habit.timesPerPeriod
            switch band {
            case .weak where habit.timesPerPeriod > 1:
                times = habit.timesPerPeriod - 1
                adjustments.append(.init(habit: habit.title, timesPerPeriod: times))
            case .strong:
                let steady = (1...3).allSatisfy { weeklyRate(habit, on: today.adding(days: -7 * $0)) >= 0.9 }
                if steady && habit.timesPerPeriod < 7 {
                    band = .strongUp
                    times = habit.timesPerPeriod + 1
                    adjustments.append(.init(habit: habit.title, timesPerPeriod: times))
                }
            default: break
            }
            if focus == nil || rate < focus!.rate { focus = (habit, band, times, rate) }
        }

        let habitTitle = focus?.habit.title ?? goal.plan.recurringActions.first?.title ?? goal.shortName(language)
        var sentences: [String] = []
        if let focus {
            let values = ["habito": habitTitle, "vezes": "\(focus.times)"]
            let options = (review.phrases[focus.band] ?? []).compactMap { fillReview($0, values, language) }
            // Fraco com 1 vez só: sem "uma vez a menos"; vale a frase que não pede {vezes}, ou a de manter.
            let fallback = (review.phrases[.medium] ?? []).compactMap { fillReview($0, values, language) }
            if let phrase = random.shuffled(options.isEmpty ? fallback : options).first { sentences.append(phrase) }
        }
        if let motive, let phrase = random.shuffled(motive.suggestions.compactMap({ fillReview($0, ["habito": habitTitle], language) })).first {
            sentences.append(phrase)
        }
        guard !sentences.isEmpty else { return nil }
        return AIReviewResponse(suggestion: sentences.joined(separator: " "), adjustments: adjustments)
    }

    /// "O que travou", lido por palavras. Nenhuma palavra: `outro`.
    static func motive(of text: String, in review: ReviewLibrary) -> ReviewLibrary.Motive? {
        let tokens = TextMatch.tokens(text)
        var best: (ReviewLibrary.Motive, Int)?
        for motive in review.motives {
            let words = motive.words[.ptBR, default: []] + motive.words[.en, default: []]
            let score = words.filter { TextMatch.contains($0, in: tokens) }.count
            if score > (best?.1 ?? 0) { best = (motive, score) }
        }
        return best?.0 ?? review.motives.first { $0.id == "outro" }
    }

    /// Preenche `{habito}` e `{vezes}`. O hábito no meio da frase começa com minúscula.
    static func fillReview(_ text: LocalizedText, _ values: [String: String], _ language: AILanguage) -> String? {
        var result = language.pick(text)
        for name in Fill.gaps(in: result) {
            guard var value = values[name] else { return nil }
            if name == "habito", let range = result.range(of: "{habito}"), range.lowerBound != result.startIndex,
               let first = value.first, !(value.dropFirst().first?.isUppercase ?? false) {
                value = first.lowercased() + value.dropFirst()
            }
            result = result.replacingOccurrences(of: "{\(name)}", with: value)
        }
        return result
    }
}

// MARK: - Títulos dos murais

extension Personalization {
    /// Título do mural `index` (0, 1, 2) de um lote. 1º: o mês; 2º: o foco, se houver; depois, os apelidos das metas.
    public static func boardTitle(index: Int, goals: [Goal], focus: LifeArea?, today: DayKey, language: AILanguage,
                                  seed: UInt64, library: PersonalizationLibrary = .bundled) -> String? {
        guard let titles = library.boardTitles else { return nil }
        let names = GoalRanking.ordered(goals).map { $0.shortName(language) }
        var unique: [String] = []
        for name in names where !unique.contains(name) { unique.append(name) }
        let monthName = String(language.pick(Formatting.monthNames).split(separator: " ")[today.month - 1])
        var values: [String: String] = ["mes": monthName]
        if let first = unique.first { values["apelido1"] = first }
        if unique.count > 1 { values["apelido2"] = unique[1] }
        if let focus { values["area"] = language.pick(titles.areaNames[focus] ?? focus.name) }

        let byGoals: BoardTitleLibrary.Kind = unique.count >= 3 ? .threeOrMore : unique.count == 2 ? .twoGoals : .oneGoal
        let order: [BoardTitleLibrary.Kind] = switch index {
        case 0: [.month, .general]
        case 1: focus == nil ? [byGoals, .general] : [.focus, byGoals, .general]
        default: [byGoals, .general]
        }
        var random = SeededRandom(seed: seed &+ UInt64(index))
        for kind in order {
            let options = (titles.titles[kind] ?? []).compactMap { text -> String? in
                var result = language.pick(text)
                for name in Fill.gaps(in: result) {
                    guard let value = values[name] else { return nil }
                    result = result.replacingOccurrences(of: "{\(name)}", with: value)
                }
                return result
            }
            if let title = random.shuffled(options).first { return title }
        }
        return nil
    }
}
