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

    /// "Quando?" ("Depois do café") só faz sentido no que ela faz no dia ou na semana.
    public var asksWhen: Bool { self == .daily || self == .weekly }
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

    /// A sugestão com este texto, em PT ou EN.
    func suggestionNamed(_ title: String) -> PlanSuggestion? {
        let key = TextMatch.fold(title)
        for focus in focuses {
            for step in focus.steps where TextMatch.fold(step.title.ptBR) == key || TextMatch.fold(step.title.en) == key {
                return step
            }
        }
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
    /// 8a.1, item 4: o passo calculado pelo sonho ("Guardar R$ 833 por mês" até R$ 10.000).
    public var amountPerOccurrence: Double?
    public var targetTotal: Double?
    /// Ela mudou o texto no lápis: a conta do prazo não troca mais o passo.
    public var renamed: Bool?

    public init(id: UUID = UUID(), suggestionID: String? = nil, title: String, group: PlanGroup, timesPerPeriod: Int = 1,
                days: Int? = nil, when: StepWhen? = nil, amountPerOccurrence: Double? = nil, targetTotal: Double? = nil,
                renamed: Bool? = nil) {
        self.id = id
        self.suggestionID = suggestionID
        self.title = title
        self.group = group
        self.timesPerPeriod = max(1, timesPerPeriod)
        self.days = days
        self.when = when
        self.amountPerOccurrence = amountPerOccurrence
        self.targetTotal = targetTotal
        self.renamed = renamed
    }
}

/// 8a.1, item 4: o hábito com valor que o motor calcula pelo sonho (`Personalization.plan`, regra 8). Entra como a
/// 1ª sugestão do grupo dele, sem vir marcado, com a linha "Calculado pelo seu sonho".
public struct CalculatedStep: Codable, Sendable, Equatable {
    public var title: String
    public var frequency: RecurrenceFrequency
    public var timesPerPeriod: Int
    public var amountPerOccurrence: Double
    public var targetTotal: Double?

    public init(title: String, frequency: RecurrenceFrequency, timesPerPeriod: Int, amountPerOccurrence: Double, targetTotal: Double?) {
        self.title = title
        self.frequency = frequency
        self.timesPerPeriod = max(1, timesPerPeriod)
        self.amountPerOccurrence = amountPerOccurrence
        self.targetTotal = targetTotal
    }

    public static let id = "calculado"

    public var suggestion: PlanSuggestion {
        PlanSuggestion(id: Self.id, subtheme: "", title: LocalizedText(ptBR: title, en: title),
                       kind: .habit(frequency, times: timesPerPeriod, byLevel: []))
    }

    public static let line = LocalizedText(ptBR: "Calculado pelo seu sonho", en: "Worked out from your dream")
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
    /// 8a.1, item 4: o passo com valor calculado pelo sonho, quando o sonho tem um número.
    public var calculated: CalculatedStep?
    /// Os passos desmarcados nesta tela (não vão para o arquivo). Marcar de novo traz o mesmo passo: o texto, o
    /// "Quando?" e, no Editar, as marcações (mesmo id). Os que ela escreveu continuam à vista, desmarcados.
    public private(set) var unticked: [PlanPick] = []
    /// Editar uma meta: os passos já são dela, com histórico. Trocar a área não os tira.
    public private(set) var isEditing = false

    public init(area: LifeArea, focuses: [String] = [], level: Int? = nil, picks: [PlanPick] = [], recognized: Bool = false,
                calculated: CalculatedStep? = nil) {
        self.area = area
        self.focuses = focuses
        self.level = level
        self.picks = picks
        self.recognized = recognized
        self.calculated = calculated
    }

    private enum CodingKeys: String, CodingKey { case area, focuses, level, picks, recognized, calculated }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(area: try c.decode(LifeArea.self, forKey: .area),
                  focuses: (try? c.decodeIfPresent([String].self, forKey: .focuses)) ?? [],
                  level: try? c.decodeIfPresent(Int.self, forKey: .level),
                  picks: (try? c.decodeIfPresent([PlanPick].self, forKey: .picks)) ?? [],
                  recognized: (try? c.decodeIfPresent(Bool.self, forKey: .recognized)) ?? false,
                  calculated: try? c.decodeIfPresent(CalculatedStep.self, forKey: .calculated))
    }

    /// O passo calculado do sonho e do prazo de agora. Se ele já está marcado e ela não mudou o texto, a conta nova
    /// troca o texto e os valores dele (o "Em quanto tempo?" refaz a conta).
    public mutating func setCalculated(_ step: CalculatedStep?) {
        calculated = step
        guard let step, let i = picks.firstIndex(where: { $0.suggestionID == CalculatedStep.id }), picks[i].renamed != true else { return }
        picks[i].title = step.title
        picks[i].group = PlanGroup(step.frequency)
        picks[i].timesPerPeriod = step.timesPerPeriod
        picks[i].amountPerOccurrence = step.amountPerOccurrence
        picks[i].targetTotal = step.targetTotal
    }

    /// Começo da tela: o foco que o sonho acende (se houver) e nada marcado.
    /// Com `horizon`, também o passo calculado pelo valor do sonho (item 4 da 8a.1).
    public static func start(dream: String, area: LifeArea, horizon: AIHorizon? = nil, language: AILanguage = .ptBR,
                             today: DayKey? = nil, library: PersonalizationLibrary = .bundled) -> PlanChoice {
        let focus = PlanEngine.recognizedFocus(dream: dream, area: area, library: library)
        var choice = PlanChoice(area: area, focuses: focus.map { [$0] } ?? [], recognized: focus != nil)
        if let horizon, let today {
            choice.calculated = PlanEngine.calculated(dream: dream, area: area, horizon: horizon, language: language,
                                                      today: today, library: library)
        }
        return choice
    }

    /// Editar uma meta: os passos dela vêm marcados, com os mesmos ids (as marcações continuam).
    public static func editing(_ goal: Goal, language: AILanguage, library: PersonalizationLibrary = .bundled) -> PlanChoice {
        let content = PlanEngine.content(goal.area, library: library)
        func match(_ title: String) -> PlanSuggestion? { content.suggestionNamed(title) }
        var calculated: CalculatedStep?
        var picks: [PlanPick] = goal.plan.recurringActions.map { action in
            // O passo com valor (o calculado pelo sonho) aparece marcado e guarda o valor e o que já foi somado.
            if calculated == nil, let amount = action.amountPerOccurrence {
                calculated = CalculatedStep(title: action.title, frequency: action.frequency, timesPerPeriod: action.timesPerPeriod,
                                            amountPerOccurrence: amount, targetTotal: action.targetTotal)
                return PlanPick(id: action.id, suggestionID: CalculatedStep.id, title: action.title,
                                group: PlanGroup(action.frequency), timesPerPeriod: action.timesPerPeriod, when: action.when,
                                amountPerOccurrence: amount, targetTotal: action.targetTotal, renamed: true)
            }
            let found = match(action.title)
            return PlanPick(id: action.id, suggestionID: found?.group == PlanGroup(action.frequency) ? found?.id : nil,
                            title: action.title, group: PlanGroup(action.frequency), timesPerPeriod: action.timesPerPeriod,
                            when: action.when, amountPerOccurrence: action.amountPerOccurrence, targetTotal: action.targetTotal)
        }
        picks += goal.plan.oneTimeActions.map { action in
            let found = match(action.title)
            return PlanPick(id: action.id, suggestionID: found?.group == .once ? found?.id : nil, title: action.title,
                            group: .once, days: found?.days)
        }
        // Os focos dos passos dela, na ordem da biblioteca.
        var used = Set<String>()
        for pick in picks {
            guard let id = pick.suggestionID, let step = content.suggestion(id) else { continue }
            used.insert(step.subtheme)
        }
        var focuses = content.focuses.map(\.subtheme).filter { used.contains($0) }
        // 8a.1, item 9: sem passo da biblioteca (meta sem passos), o foco vem do texto da meta.
        if focuses.isEmpty, let focus = PlanEngine.recognizedFocus(dream: goal.text, area: goal.area, library: library) {
            focuses = [focus]
        }
        var choice = PlanChoice(area: goal.area, focuses: focuses, picks: picks, recognized: !focuses.isEmpty, calculated: calculated)
        choice.isEditing = true
        return choice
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
            unticked.append(picks.remove(at: i))
            return .removed
        }
        guard !isFull else { return .full }
        if let i = unticked.lastIndex(where: { $0.suggestionID == suggestion.id }) {
            // O mesmo passo de volta, com as vezes do nível e a conta do prazo de agora.
            var back = unticked.remove(at: i)
            if level != nil, suggestion.group != .once { back.timesPerPeriod = suggestion.times(level: level) }
            picks.append(back)
            if suggestion.id == CalculatedStep.id { setCalculated(calculated) }
            return .added
        }
        let calc = suggestion.id == CalculatedStep.id ? calculated : nil
        picks.append(PlanPick(suggestionID: suggestion.id, title: language.pick(suggestion.title), group: suggestion.group,
                              timesPerPeriod: suggestion.times(level: level), days: suggestion.days,
                              amountPerOccurrence: calc?.amountPerOccurrence, targetTotal: calc?.targetTotal))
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

    /// Tira de vez (ela apagou o texto que estava escrevendo).
    public mutating func remove(_ id: UUID) { picks.removeAll { $0.id == id } }

    /// Desmarca um passo dela: ele continua na lista, desmarcado.
    public mutating func untick(_ id: UUID) {
        guard let i = picks.firstIndex(where: { $0.id == id }) else { return }
        unticked.append(picks.remove(at: i))
    }

    /// Marca de novo um passo dela que foi desmarcado nesta tela.
    @discardableResult
    public mutating func tickAgain(_ id: UUID) -> Toggle {
        guard let i = unticked.firstIndex(where: { $0.id == id }) else { return .removed }
        guard !isFull else { return .full }
        picks.append(unticked.remove(at: i))
        return .added
    }

    /// O lápis: o texto novo (vazio não troca).
    public mutating func rename(_ id: UUID, to title: String) {
        let text = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, let i = picks.firstIndex(where: { $0.id == id }), picks[i].title != text else { return }
        picks[i].title = text
        picks[i].renamed = true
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
    /// biblioteca da área anterior saem (eram de outra área). No Editar, todos ficam: já são da meta, com histórico.
    public mutating func setArea(_ newArea: LifeArea, library: PersonalizationLibrary = .bundled) {
        guard newArea != area else { return }
        area = newArea
        focuses = []
        level = nil
        recognized = false
        calculated = nil
        guard isEditing else {
            picks.removeAll { $0.suggestionID != nil }
            unticked.removeAll { $0.suggestionID != nil }
            return
        }
        // O passo com o mesmo texto de uma sugestão da área nova aparece marcado nela; os outros, no fim do grupo.
        let content = PlanEngine.content(newArea, library: library)
        func link(_ pick: PlanPick) -> String? {
            guard let found = content.suggestionNamed(pick.title), found.group == pick.group else { return nil }
            return found.id
        }
        for i in picks.indices { picks[i].suggestionID = link(picks[i]) }
        for i in unticked.indices { unticked[i].suggestionID = link(unticked[i]) }
    }
}

/// As sugestões nos 4 grupos.
public struct PlanSuggestionGroups: Sendable, Equatable {
    public var byGroup: [PlanGroup: [PlanSuggestion]]

    public func all(_ group: PlanGroup) -> [PlanSuggestion] { byGroup[group] ?? [] }
    /// Até 4 por grupo; o resto fica em "Ver mais".
    public func visible(_ group: PlanGroup) -> [PlanSuggestion] { Array(all(group).prefix(PlanEngine.visiblePerGroup)) }
    public func more(_ group: PlanGroup) -> [PlanSuggestion] { Array(all(group).dropFirst(PlanEngine.visiblePerGroup)) }

    /// 8a.1, item 3: o que a tela mostra sem "Ver mais": os 4 primeiros e todos os marcados (um passo marcado nunca
    /// fica escondido). Com "Ver mais" aberto, todos.
    public func shown(_ group: PlanGroup, picked: Set<String>, expanded: Bool) -> [PlanSuggestion] {
        if expanded { return all(group) }
        return visible(group) + more(group).filter { picked.contains($0.id) }
    }

    /// Ainda há o que mostrar em "Ver mais".
    public func hasMore(_ group: PlanGroup, picked: Set<String>) -> Bool {
        more(group).contains { !picked.contains($0.id) }
    }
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
    ///
    /// Roda a cada tecla (8a.1, item 14): as palavras da biblioteca do app ficam já normalizadas (`KeywordIndex.bundled`).
    public static func detectArea(dream: String) -> LifeArea? {
        KeywordIndex.bundled.detectArea(dream: dream)
    }

    public static func detectArea(dream: String, library: PersonalizationLibrary) -> LifeArea? {
        KeywordIndex(library: library).detectArea(dream: dream)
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
        var groups = suggestions(area: choice.area, focuses: choice.focuses, library: library)
        if let step = choice.calculated?.suggestion {
            let key = TextMatch.fold(step.title.ptBR)
            groups.byGroup[step.group] = [step] + groups.all(step.group).filter { TextMatch.fold($0.title.ptBR) != key }
        }
        return groups
    }

    /// 8a.1, item 4: o hábito com valor que o motor calcula pelo sonho e pelo prazo ("Guardar R$ 833 por mês" para
    /// "Juntar R$ 10 mil" em 1 ano). `nil` quando o sonho não tem número ou a receita não tem parcela.
    public static func calculated(dream: String, area: LifeArea, horizon: AIHorizon, language: AILanguage, today: DayKey,
                                  library: PersonalizationLibrary = .bundled) -> CalculatedStep? {
        let made = Personalization.plan(dream: dream, area: area, horizon: horizon, language: language, today: today, library: library)
        let goal = PlanMapper.goal(from: made.response, area: area, dreamID: nil, today: today, priorityRank: 1)
        guard let habit = goal.plan.recurringActions.first(where: { $0.amountPerOccurrence != nil }),
              let amount = habit.amountPerOccurrence else { return nil }
        return CalculatedStep(title: habit.title, frequency: habit.frequency, timesPerPeriod: habit.timesPerPeriod,
                              amountPerOccurrence: amount, targetTotal: habit.targetTotal)
    }

    /// 8a.1, item 8: o prazo escrito no sonho ("em outubro de 2027"), se couber em 1 ano. Ele manda: a tela troca as
    /// 3 opções por "Até outubro de 2027" e a meta usa o prazo de 1 ano, em que ele cabe.
    public static func writtenDeadline(dream: String, today: DayKey) -> Deadline? {
        DeadlineFinder.written(tokens: TextMatch.tokens(dream), today: today, maxDays: AIHorizon.year.days)
    }

    /// O texto "outubro de 2027" / "October 2027".
    public static func monthText(_ deadline: Deadline, _ language: AILanguage) -> String {
        Formatting.month(deadline.month, language)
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
                                                                   timesPerPeriod: pick.timesPerPeriod,
                                                                   amountPerOccurrence: pick.amountPerOccurrence,
                                                                   targetTotal: pick.targetTotal, when: pick.when))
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

/// As palavras de todas as receitas, já em pedaços normalizados, para achar a área a cada tecla sem refazer o
/// trabalho (8a.1, item 14).
struct KeywordIndex: Sendable {
    /// Por área, na ordem das áreas: por receita, as expressões (cada uma em palavras).
    let areas: [(area: LifeArea, recipes: [[[String]]])]

    static let bundled = KeywordIndex(library: .bundled)

    init(library: PersonalizationLibrary) {
        areas = LifeArea.allCases.map { area in
            let areaLibrary = library.area(area)
            let recipes = ([areaLibrary.generic] + areaLibrary.recipes).map { recipe in
                recipe.allWords.map(TextMatch.tokens).filter { !$0.isEmpty }
            }
            return (area, recipes)
        }
    }

    /// A receita com mais palavras; no empate, a de expressões mais longas; depois, a ordem das áreas.
    func detectArea(dream: String) -> LifeArea? {
        let tokens = TextMatch.tokens(dream)
        guard !tokens.isEmpty else { return nil }
        // Os começos de cada palavra do sonho ("econom" pega "economia") e as palavras inteiras: a maioria das palavras
        // da biblioteca se resolve numa consulta, sem percorrer o sonho.
        var prefixes = Set<String>()
        for token in tokens {
            var prefix = ""
            for character in token { prefix.append(character); prefixes.insert(prefix) }
        }
        let whole = Set(tokens)
        func matches(_ parts: [String]) -> Bool {
            if parts.count == 1 { return prefixes.contains(parts[0]) }
            guard parts.dropLast().allSatisfy(whole.contains), prefixes.contains(parts[parts.count - 1]) else { return false }
            return TextMatch.contains(parts: parts, in: tokens)
        }
        var best: (area: LifeArea?, count: Int, length: Int) = (nil, 0, 0)
        for (area, recipes) in areas {
            for words in recipes {
                var count = 0
                var length = 0
                for parts in words where matches(parts) {
                    count += 1
                    length += parts.count
                }
                if count > best.count || (count == best.count && count > 0 && length > best.length) {
                    best = (area, count, length)
                }
            }
        }
        return best.area
    }
}
