import Foundation

/// Resultado de uma ferramenta da IA, já com o plano B aplicado quando precisa.
public enum AIOutcome<Value: Sendable>: Sendable {
    /// A IA respondeu.
    case fromAI(Value)
    /// Montado sem IA; `reason` diz por quê (sem consentimento, sem servidor, falha...).
    case planB(Value, reason: AIFailure)
    /// 429: "Tente amanhã" e o plano B.
    case tryTomorrow(Value)
    /// 422: o texto gentil; a pessoa edita a meta.
    case refused(String)
    /// 402: mostra a assinatura.
    case needsSubscription

    /// O valor a mostrar, venha de onde vier.
    public var value: Value? {
        switch self {
        case .fromAI(let v), .planB(let v, _), .tryTomorrow(let v): v
        case .refused, .needsSubscription: nil
        }
    }

    public var usedAI: Bool {
        if case .fromAI = self { return true }
        return false
    }
}

/// Junta o cliente da IA, o consentimento e o plano B. As telas só chamam isto.
public struct AIService: Sendable {
    public var client: AIClient?
    /// A linha do onboarding (tela 4) liga; o interruptor em Você desliga.
    public var hasConsent: Bool
    public var context: AIRequestContext

    public init(client: AIClient?, hasConsent: Bool, context: AIRequestContext) {
        self.client = client
        self.hasConsent = hasConsent
        self.context = context
    }

    private var unavailable: AIFailure? {
        if !hasConsent { return .noConsent }
        if client == nil { return .notConfigured }
        return nil
    }

    /// Ferramenta 1: transformar o sonho em plano.
    /// Sem IA (decisão 36), o plano vem do motor de personalização (`Personalization`).
    public func makePlan(dream: String, area: LifeArea, horizon: AIHorizon,
                         today: DayKey = DayKey(date: Date(), calendar: Calendar.current)) async -> AIOutcome<AIPlanResponse> {
        let language = context.language
        let fallback = { Personalization.plan(dream: dream, area: area, horizon: horizon, language: language, today: today).response }
        if let reason = unavailable { return .planB(fallback(), reason: reason) }
        let request = AIPlanRequest(dream: dream, area: area, horizon: horizon, language: context.language)
        switch await client!.plan(request, context: context) {
        case .success(let plan): return .fromAI(plan)
        case .failure(let failure): return Self.outcome(for: failure, language: context.language, fallback: fallback)
        }
    }

    /// Ferramenta 2: murais prontos. As fotos saem do catálogo por subtema, pelo montador do LumeaCore.
    public func makeBoards(goals: [Goal], focus: LifeArea?, quantity: Int, catalog: SubthemeCatalog,
                           today: DayKey, seed: UInt64) async -> AIOutcome<[Board]> {
        let language = context.language
        let fallback = {
            BoardsMapper.planB(goals: goals, focus: focus, quantity: quantity, catalog: catalog,
                               today: today, seed: seed, language: language)
        }
        if let reason = unavailable { return .planB(fallback(), reason: reason) }
        // O contrato usa ids curtos; o app guarda a ligação com os UUIDs.
        var ids: [String: UUID] = [:]
        var items: [AIBoardsRequest.GoalItem] = []
        for (i, goal) in GoalRanking.ordered(goals).prefix(20).enumerated() {
            let id = "M\(i + 1)"
            ids[id] = goal.id
            items.append(.init(id: id, area: goal.area, text: goal.text))
        }
        guard !items.isEmpty else { return .planB(fallback(), reason: .badRequest) }
        let request = AIBoardsRequest(goals: items, focus: focus, quantity: min(3, max(1, quantity)), language: language)
        switch await client!.boards(request, context: context) {
        case .success(let response):
            let boards = BoardsMapper.boards(from: response, goals: goals, goalIDs: ids, focus: focus,
                                             catalog: catalog, today: today, seed: seed)
            return boards.isEmpty ? .planB(fallback(), reason: .invalidResponse) : .fromAI(boards)
        case .failure(let failure):
            return Self.outcome(for: failure, language: language, fallback: fallback)
        }
    }

    /// Ferramenta 3: revisão guiada (pago). Sem IA, não há sugestão (`nil`) e nada muda.
    public func review(goal: Goal, answers: AIReviewRequest.Answers, today: DayKey) async -> AIOutcome<AIReviewResponse?> {
        if let reason = unavailable { return .planB(nil, reason: reason) }
        let habits = goal.plan.recurringActions.map {
            AIReviewRequest.Habit(title: $0.title, frequency: AIFrequency($0.frequency), timesPerPeriod: $0.timesPerPeriod,
                                  doneThisWeek: $0.frequency == .weekly ? $0.count(inPeriodOf: today) : 0)
        }
        let request = AIReviewRequest(goal: .init(text: goal.text, area: goal.area), habits: habits, answers: answers,
                                      language: context.language)
        switch await client!.review(request, context: context) {
        case .success(let response): return .fromAI(response)
        case .failure(let failure): return Self.outcome(for: failure, language: context.language, fallback: { nil })
        }
    }

    static func outcome<V: Sendable>(for failure: AIFailure, language: AILanguage, fallback: () -> V) -> AIOutcome<V> {
        switch failure.action {
        case .planB: return .planB(fallback(), reason: failure)
        case .tryTomorrowAndPlanB: return .tryTomorrow(fallback())
        case .showSubscription: return .needsSubscription
        case .showRefusal(let text): return .refused(text.isEmpty ? language.pick(PlanTemplates.defaultRefusal) : text)
        }
    }
}
