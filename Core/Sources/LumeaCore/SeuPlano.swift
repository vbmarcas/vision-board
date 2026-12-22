import Foundation

// Rodada 8a (decisão 53): "Seu plano", as sugestões de passos para marcar.
//
// O conteúdo é do Redator (`plano` em `conteudo/biblioteca/<área>.json`): 3 opções de "Onde você está hoje?" e os
// focos da área, cada um com chip e passos. Passo é hábito (frequência e vezes) ou tarefa ("Uma vez", com prazo).
// Nada vem marcado: ela marca até 6. A tela é a mesma no onboarding (tela 10), no "+" de Metas e no Editar da meta.

/// Os 4 grupos da tela, nesta ordem: Todo dia · Toda semana · Todo mês · Uma vez.
public enum PlanGroup: String, Codable, Sendable, CaseIterable {
    case daily, weekly, monthly, once

    public init(_ frequency: RecurrenceFrequency) {
        switch frequency {
        case .daily: self = .daily
        case .weekly: self = .weekly
        case .monthly: self = .monthly
        }
    }

    /// A frequência do hábito; `nil` em "Uma vez" (é tarefa, nunca hábito).
    public var frequency: RecurrenceFrequency? {
        switch self {
        case .daily: .daily
        case .weekly: .weekly
        case .monthly: .monthly
        case .once: nil
        }
    }
}

/// Uma opção de "Onde você está hoje?" (`onde`).
public struct PlanLevel: Sendable, Equatable, Identifiable {
    public var id: String
    public var text: LocalizedText
}

/// Um passo sugerido pela biblioteca.
public struct PlanSuggestion: Sendable, Equatable, Identifiable {
    public enum Kind: Sendable, Equatable {
        /// Hábito: frequência, vezes por período (sem nível) e as vezes de cada nível de "onde".
        case habit(RecurrenceFrequency, times: Int, byLevel: [Int])
        /// Tarefa: a data é hoje + `days`.
        case task(days: Int)
    }

    /// `"studies.languages#3"`: o subtema e a posição no arquivo.
    public var id: String
    public var subtheme: String
    public var title: LocalizedText
    public var kind: Kind

    public var group: PlanGroup {
        switch kind {
        case .habit(let frequency, _, _): PlanGroup(frequency)
        case .task: .once
        }
    }

    /// As vezes por período no nível escolhido (0 é "começando"). Sem nível, `vezesPorPeriodo`.
    public func times(level: Int?) -> Int {
        guard case .habit(_, let times, let byLevel) = kind else { return 1 }
        guard let level, !byLevel.isEmpty else { return times }
        return max(1, byLevel[min(max(0, level), byLevel.count - 1)])
    }

    public var days: Int? {
        if case .task(let days) = kind { return days }
        return nil
    }
}

/// Um foco da área: o chip e os passos dele.
public struct PlanFocus: Sendable, Equatable, Identifiable {
    public var subtheme: String
    public var chip: LocalizedText
    public var steps: [PlanSuggestion]
    public var id: String { subtheme }
}

/// O "Seu plano" de uma área.
public struct AreaPlanContent: Sendable, Equatable {
    public var area: LifeArea
    public var levels: [PlanLevel]
    public var focuses: [PlanFocus]

    public func focus(_ subtheme: String) -> PlanFocus? { focuses.first { $0.subtheme == subtheme } }

    public func suggestion(_ id: String) -> PlanSuggestion? {
        for focus in focuses { if let step = focus.steps.first(where: { $0.id == id }) { return step } }
        return nil
    }

    /// Área sem `plano` no arquivo: um foco por subtema principal das receitas, com os hábitos e as tarefas delas
    /// (sem os que pedem número ou lugar, que só a receita preenche). Sem opções de "onde".
    public static func fromRecipes(_ library: LibraryArea) -> AreaPlanContent {
        var focuses: [PlanFocus] = []
        for recipe in [library.generic] + library.recipes {
            guard let subtheme = recipe.subthemes.max(by: { $0.weight < $1.weight })?.id else { continue }
            var steps: [PlanSuggestion] = []
            for habit in recipe.habits where !habit.needsNumber && !habit.needsPlace && !hasGaps(habit.title) {
                steps.append(PlanSuggestion(id: "", subtheme: subtheme, title: habit.title,
                                            kind: .habit(habit.frequency.recurrence, times: habit.timesPerPeriod, byLevel: [])))
            }
            for task in recipe.tasks where !hasGaps(task.title) {
                steps.append(PlanSuggestion(id: "", subtheme: subtheme, title: task.title, kind: .task(days: task.days)))
            }
            if let i = focuses.firstIndex(where: { $0.subtheme == subtheme }) {
                focuses[i].steps += steps
            } else {
                let chip = ImageSubthemes.subtheme(id: subtheme)?.name ?? library.area.shortName
                focuses.append(PlanFocus(subtheme: subtheme, chip: chip, steps: steps))
            }
        }
        for f in focuses.indices {
            var seen = Set<String>()
            focuses[f].steps = focuses[f].steps.filter { seen.insert(TextMatch.fold($0.title.ptBR)).inserted }
            for s in focuses[f].steps.indices { focuses[f].steps[s].id = "\(focuses[f].subtheme)#r\(s)" }
        }
        return AreaPlanContent(area: library.area, levels: [], focuses: focuses.filter { !$0.steps.isEmpty })
    }

    private static func hasGaps(_ text: LocalizedText) -> Bool {
        !Fill.gaps(in: text.ptBR).isEmpty || !Fill.gaps(in: text.en).isEmpty
    }
}

/// "Quando?" de um hábito (rodada 8a): uma das opções ou o texto dela. Os lembretes não mudam nesta rodada.
public struct StepWhen: Codable, Sendable, Equatable {
    public enum Option: String, Codable, Sendable, CaseIterable {
        case afterCoffee, onMyWay, atLunch, whenHome, beforeBed

        public var text: LocalizedText {
            switch self {
            case .afterCoffee: LocalizedText(ptBR: "Depois do café", en: "After coffee")
            case .onMyWay: LocalizedText(ptBR: "No caminho", en: "On my way")
            case .atLunch: LocalizedText(ptBR: "No almoço", en: "At lunch")
            case .whenHome: LocalizedText(ptBR: "Ao chegar em casa", en: "When I get home")
            case .beforeBed: LocalizedText(ptBR: "Antes de dormir", en: "Before bed")
            }
        }
    }

    /// A opção (traduz sozinha) ou, sem ela, o texto que ela escreveu.
    public var option: Option?
    public var text: String?

    public init(_ option: Option) { self.option = option; self.text = nil }
    public init(text: String) { self.option = nil; self.text = text }

    /// "Escrever o meu / Write my own": a 6ª opção da tela, que abre o campo.
    public static let writeMyOwn = LocalizedText(ptBR: "Escrever o meu", en: "Write my own")

    /// O texto da linha de baixo; `nil` quando não há nada (texto vazio).
    public func label(_ language: AILanguage) -> String? {
        if let option { return language.pick(option.text) }
        let mine = (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return mine.isEmpty ? nil : mine
    }
}

/// Um passo marcado: da biblioteca ou escrito por ela.
public struct PlanPick: Codable, Sendable, Equatable, Identifiable {
    /// Vira o id da ação na meta (e, no Editar, é o id da ação que já existe: as marcações continuam).
    public var id: UUID
    /// A sugestão de onde veio; `nil` quando ela escreveu.
    public var suggestionID: String?
    /// O texto, no idioma do app (ela pode mudar no lápis).
    public var title: String
    public var group: PlanGroup
    public var timesPerPeriod: Int
    /// Prazo da tarefa da biblioteca; `nil` no passo dela (fica sem data, no plano até ela concluir).
    public var days: Int?
    public var when: StepWhen?

    public init(id: UUID = UUID(), suggestionID: String? = nil, title: String, group: PlanGroup, timesPerPeriod: Int = 1,
                days: Int? = nil, when: StepWhen? = nil) {
        self.id = id
        self.suggestionID = suggestionID
        self.title = title
        self.group = group
        self.timesPerPeriod = max(1, timesPerPeriod)
        self.days = days
        self.when = when
    }
}

/// O que ela escolheu na tela "Seu plano". Fica nas respostas do onboarding: voltar e avançar não perde nada.
public struct PlanChoice: Codable, Sendable, Equatable {
    public var area: LifeArea
    /// Os focos acesos (subtemas). Vazio: as sugestões da área toda, misturadas.
    public var focuses: [String]
    /// "Onde você está hoje?": 0, 1 ou 2. `nil`: sem escolha (vale `vezesPorPeriodo`).
    public var level: Int?
    public var picks: [PlanPick]
    /// O sonho acendeu um foco. Sem isso, a tela mostra os chips de foco logo de cara.
    public var recognized: Bool

    public init(area: LifeArea, focuses: [String] = [], level: Int? = nil, picks: [PlanPick] = [], recognized: Bool = false) {
        self.area = area
        self.focuses = focuses
        self.level = level
        self.picks = picks
        self.recognized = recognized
    }

    private enum CodingKeys: String, CodingKey { case area, focuses, level, picks, recognized }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(area: try c.decode(LifeArea.self, forKey: .area),
                  focuses: (try? c.decodeIfPresent([String].self, forKey: .focuses)) ?? [],
                  level: try? c.decodeIfPresent(Int.self, forKey: .level),
                  picks: (try? c.decodeIfPresent([PlanPick].self, forKey: .picks)) ?? [],
                  recognized: (try? c.decodeIfPresent(Bool.self, forKey: .recognized)) ?? false)
    }

    /// Começo da tela: o foco que o sonho acende (se houver) e nada marcado.
    public static func start(dream: String, area: LifeArea, library: PersonalizationLibrary = .bundled) -> PlanChoice {
        let focus = PlanEngine.recognizedFocus(dream: dream, area: area, library: library)
        return PlanChoice(area: area, focuses: focus.map { [$0] } ?? [], recognized: focus != nil)
    }

    /// Editar uma meta: os passos dela vêm marcados, com os mesmos ids (as marcações continuam).
    public static func editing(_ goal: Goal, language: AILanguage, library: PersonalizationLibrary = .bundled) -> PlanChoice {
        let content = PlanEngine.content(goal.area, library: library)
        let all = content.focuses.flatMap(\.steps)
        func match(_ title: String) -> PlanSuggestion? {
            let key = TextMatch.fold(title)
            return all.first { TextMatch.fold($0.title.ptBR) == key || TextMatch.fold($0.title.en) == key }
        }
        var picks: [PlanPick] = goal.plan.recurringActions.map { action in
            let found = match(action.title)
            return PlanPick(id: action.id, suggestionID: found?.group == PlanGroup(action.frequency) ? found?.id : nil,
                            title: action.title, group: PlanGroup(action.frequency), timesPerPeriod: action.timesPerPeriod,
                            when: action.when)
        }
        picks += goal.plan.oneTimeActions.map { action in
            let found = match(action.title)
            return PlanPick(id: action.id, suggestionID: found?.group == .once ? found?.id : nil, title: action.title,
                            group: .once, days: found?.days)
        }
        let focuses = Array(Set(picks.compactMap { $0.suggestionID.flatMap(content.suggestion)?.subtheme }))
            .sorted { a, b in (content.focuses.firstIndex { $0.subtheme == a } ?? 0) < (content.focuses.firstIndex { $0.subtheme == b } ?? 0) }
        return PlanChoice(area: goal.area, focuses: focuses, picks: picks, recognized: !focuses.isEmpty)
    }

    public var canContinue: Bool { !picks.isEmpty }
    public var isFull: Bool { picks.count >= PlanEngine.maxSteps }

    public func pick(for suggestion: PlanSuggestion) -> PlanPick? { picks.first { $0.suggestionID == suggestion.id } }

    public enum Toggle: Sendable, Equatable {
        case added, removed
        /// Já são 6: não entra, e os marcados continuam como estão (o aviso do Redator aparece).
        case full
    }

    /// Marca ou desmarca uma sugestão.
    @discardableResult
    public mutating func toggle(_ suggestion: PlanSuggestion, language: AILanguage) -> Toggle {
        if let i = picks.firstIndex(where: { $0.suggestionID == suggestion.id }) {
            picks.remove(at: i)
            return .removed
        }
        guard !isFull else { return .full }
        picks.append(PlanPick(suggestionID: suggestion.id, title: language.pick(suggestion.title), group: suggestion.group,
                              timesPerPeriod: suggestion.times(level: level), days: suggestion.days))
        return .added
    }

    /// "+ Escrever o meu", já na frequência do grupo. Texto vazio não entra.
    @discardableResult
    public mutating func addOwn(_ title: String, group: PlanGroup) -> Toggle {
        let text = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return .removed }
        guard !isFull else { return .full }
        picks.append(PlanPick(title: text, group: group))
        return .added
    }

    public mutating func remove(_ id: UUID) { picks.removeAll { $0.id == id } }

    /// O lápis: o texto novo (vazio não troca).
    public mutating func rename(_ id: UUID, to title: String) {
        let text = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, let i = picks.firstIndex(where: { $0.id == id }) else { return }
        picks[i].title = text
    }

    public mutating func setWhen(_ id: UUID, _ when: StepWhen?) {
        guard let i = picks.firstIndex(where: { $0.id == id }), picks[i].group != .once else { return }
        picks[i].when = when
    }

    /// "Onde você está hoje?": os hábitos da biblioteca já marcados passam às vezes do nível.
    public mutating func setLevel(_ level: Int?, library: PersonalizationLibrary = .bundled) {
        self.level = level
        let content = PlanEngine.content(area, library: library)
        for i in picks.indices {
            guard let id = picks[i].suggestionID, let suggestion = content.suggestion(id), suggestion.group != .once else { continue }
            picks[i].timesPerPeriod = suggestion.times(level: level)
        }
    }

    /// Liga ou desliga um foco na folha "trocar".
    public mutating func toggleFocus(_ subtheme: String) {
        if let i = focuses.firstIndex(of: subtheme) { focuses.remove(at: i) } else { focuses.append(subtheme) }
    }

    /// Outra área na folha "trocar": os focos e o nível voltam do zero. Os passos que ela escreveu ficam; os da
    /// biblioteca da área anterior saem (eram de outra área).
    public mutating func setArea(_ newArea: LifeArea) {
        guard newArea != area else { return }
        area = newArea
        focuses = []
        level = nil
        recognized = false
        picks.removeAll { $0.suggestionID != nil }
    }
}

/// As sugestões nos 4 grupos.
public struct PlanSuggestionGroups: Sendable, Equatable {
    public var byGroup: [PlanGroup: [PlanSuggestion]]

    public func all(_ group: PlanGroup) -> [PlanSuggestion] { byGroup[group] ?? [] }
    /// Até 4 por grupo; o resto fica em "Ver mais".
    public func visible(_ group: PlanGroup) -> [PlanSuggestion] { Array(all(group).prefix(PlanEngine.visiblePerGroup)) }
    public func more(_ group: PlanGroup) -> [PlanSuggestion] { Array(all(group).dropFirst(PlanEngine.visiblePerGroup)) }
}

/// A regra do "Seu plano".
public enum PlanEngine {
    /// Comece com até 6.
    public static let maxSteps = 6
    public static let visiblePerGroup = 4

    /// O plano da área: o do arquivo; sem ele, o das receitas.
    public static func content(_ area: LifeArea, library: PersonalizationLibrary = .bundled) -> AreaPlanContent {
        let areaLibrary = library.area(area)
        return areaLibrary.plan ?? AreaPlanContent.fromRecipes(areaLibrary)
    }

    /// O foco que o sonho acende: o subtema mais forte da receita reconhecida (`Personalization.chooseRecipe`).
    /// Sem palavra conhecida, `nil` (nenhum foco aceso).
    public static func recognizedFocus(dream: String, area: LifeArea, library: PersonalizationLibrary = .bundled) -> String? {
        let tokens = TextMatch.tokens(dream)
        let (recipe, score) = Personalization.chooseRecipe(tokens: tokens, in: library.area(area))
        guard score > 0 else { return nil }
        let ids = Set(content(area, library: library).focuses.map(\.subtheme))
        return recipe.subthemes.sorted { $0.weight > $1.weight }.first { ids.contains($0.id) }?.id
    }

    /// "+" de Metas: a área do sonho enquanto ela escreve (a receita com mais palavras entre todas as áreas).
    /// No empate, ganha a receita com a expressão mais longa ("falar inglês" vale mais que "aprender" solto); depois,
    /// a ordem das áreas. Nenhuma palavra, `nil`.
    public static func detectArea(dream: String, library: PersonalizationLibrary = .bundled) -> LifeArea? {
        let tokens = TextMatch.tokens(dream)
        guard !tokens.isEmpty else { return nil }
        var best: (area: LifeArea?, count: Int, length: Int) = (nil, 0, 0)
        for area in LifeArea.allCases {
            let areaLibrary = library.area(area)
            for recipe in [areaLibrary.generic] + areaLibrary.recipes {
                let found = recipe.allWords.filter { TextMatch.contains($0, in: tokens) }
                let length = found.reduce(0) { $0 + TextMatch.tokens($1).count }
                if found.count > best.count || (found.count == best.count && found.count > 0 && length > best.length) {
                    best = (area, found.count, length)
                }
            }
        }
        return best.area
    }

    /// As sugestões dos focos acesos (todos, quando nenhum está aceso), misturadas foco a foco, sem título repetido.
    public static func suggestions(area: LifeArea, focuses: [String], library: PersonalizationLibrary = .bundled) -> PlanSuggestionGroups {
        let content = content(area, library: library)
        let chosen = focuses.isEmpty ? content.focuses : focuses.compactMap(content.focus)
        var byGroup: [PlanGroup: [PlanSuggestion]] = [:]
        for group in PlanGroup.allCases {
            let lists = chosen.map { $0.steps.filter { $0.group == group } }
            var seen = Set<String>()
            var result: [PlanSuggestion] = []
            var index = 0
            while lists.contains(where: { index < $0.count }) {
                for list in lists where index < list.count {
                    if seen.insert(TextMatch.fold(list[index].title.ptBR)).inserted { result.append(list[index]) }
                }
                index += 1
            }
            byGroup[group] = result
        }
        return PlanSuggestionGroups(byGroup: byGroup)
    }

    public static func suggestions(for choice: PlanChoice, library: PersonalizationLibrary = .bundled) -> PlanSuggestionGroups {
        suggestions(area: choice.area, focuses: choice.focuses, library: library)
    }

    /// O plano da meta com os passos escolhidos.
    /// - Os passos que já existiam (mesmo id) continuam com as marcações; muda só o texto, as vezes e o "Quando?".
    /// - "Uma vez" é tarefa, com data de hoje + prazo (passo dela: sem data). Nunca vira hábito.
    /// - Os marcos: os de `old` ficam (metas antigas); a meta nova passa `ActionPlan()` e nasce sem marcos.
    public static func plan(_ choice: PlanChoice, replacing old: ActionPlan, today: DayKey) -> ActionPlan {
        var result = ActionPlan(milestones: old.milestones)
        for pick in choice.picks {
            if let frequency = pick.group.frequency {
                if var action = old.recurringActions.first(where: { $0.id == pick.id }), action.frequency == frequency {
                    action.title = pick.title
                    action.timesPerPeriod = pick.timesPerPeriod
                    action.when = pick.when
                    result.recurringActions.append(action)
                } else {
                    result.recurringActions.append(RecurringAction(id: pick.id, title: pick.title, frequency: frequency,
                                                                   timesPerPeriod: pick.timesPerPeriod, when: pick.when))
                }
            } else if var action = old.oneTimeActions.first(where: { $0.id == pick.id }) {
                action.title = pick.title
                result.oneTimeActions.append(action)
            } else {
                result.oneTimeActions.append(OneTimeAction(id: pick.id, title: pick.title,
                                                           date: pick.days.map { today.adding(days: $0) }))
            }
        }
        return result
    }
}
