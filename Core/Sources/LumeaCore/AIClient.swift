import Foundation

/// As três ferramentas do contrato. O valor é o fim do caminho: `<base>/v1/<ferramenta>`.
public enum AITool: String, Sendable, CaseIterable {
    case plan = "plano"
    case boards = "mural"
    case review = "revisao"

    /// Ferramentas do plano pago levam a assinatura no cabeçalho.
    /// `mural` é pago, menos o 1º do onboarding (o servidor conta isso pela instalação).
    public var isPaid: Bool { self != .plan }
}

/// Por que a IA não respondeu.
public enum AIFailure: Error, Sendable, Equatable {
    /// 400
    case badRequest
    /// 401
    case invalidAttestation
    /// 402
    case needsSubscription
    /// 422: o texto gentil da IA.
    case refused(String)
    /// 429
    case dailyLimit
    /// 5xx
    case server(Int)
    /// Outro código não previsto no contrato.
    case unexpectedStatus(Int)
    /// Sem internet ou conexão caiu.
    case network
    /// Passou de 30 s.
    case timeout
    /// Resposta fora do formato do contrato.
    case invalidResponse
    /// Sem endereço do servidor no .xcconfig.
    case notConfigured
    /// A pessoa não deu (ou tirou) o consentimento.
    case noConsent
}

/// O que o app faz com cada falha (tabela "Respostas de erro" do contrato).
public enum AIFailureAction: Sendable, Equatable {
    /// Monta com a biblioteca fixa e o montador do LumeaCore. A pessoa nunca fica travada.
    case planB
    /// "Tente amanhã" e o plano B.
    case tryTomorrowAndPlanB
    /// Mostra a assinatura.
    case showSubscription
    /// Mostra o texto gentil e deixa editar a meta.
    case showRefusal(String)
}

extension AIFailure {
    public var action: AIFailureAction {
        switch self {
        case .needsSubscription: .showSubscription
        case .refused(let text): .showRefusal(text)
        case .dailyLimit: .tryTomorrowAndPlanB
        case .badRequest, .invalidAttestation, .server, .unexpectedStatus, .network, .timeout,
             .invalidResponse, .notConfigured, .noConsent:
            .planB
        }
    }

    /// Código HTTP → falha. `nil` para 2xx.
    public static func from(status: Int, body: Data) -> AIFailure? {
        switch status {
        case 200..<300: return nil
        case 400: return .badRequest
        case 401: return .invalidAttestation
        case 402: return .needsSubscription
        case 422:
            let text = (try? JSONDecoder().decode(AIRefusal.self, from: body))?.text
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return .refused(text?.isEmpty == false ? text! : "")
        case 429: return .dailyLimit
        case 500..<600: return .server(status)
        default: return .unexpectedStatus(status)
        }
    }
}

/// Cabeçalhos de cada chamada.
public struct AIRequestContext: Sendable, Equatable {
    /// UUID aleatório criado na instalação. Não é dado pessoal e não vem do aparelho.
    public var installationID: UUID
    public var language: AILanguage
    /// Prova do App Attest já pronta (testes). No app, quem monta é o `AIRequestSigner` do `HTTPAIClient`.
    public var attestation: String?
    /// Transação assinada do StoreKit (JWS), só nas ferramentas do pago.
    public var signedTransaction: String?

    public init(installationID: UUID, language: AILanguage, attestation: String? = nil, signedTransaction: String? = nil) {
        self.installationID = installationID
        self.language = language
        self.attestation = attestation
        self.signedTransaction = signedTransaction
    }

    public func headers(for tool: AITool) -> [String: String] {
        var h = [
            "Content-Type": "application/json",
            "X-Lumea-Instalacao": installationID.uuidString,
            "X-Lumea-Idioma": language.rawValue,
        ]
        if let attestation, !attestation.isEmpty { h["X-Lumea-Atestado"] = attestation }
        if tool.isPaid, let signedTransaction, !signedTransaction.isEmpty { h["X-Lumea-Assinatura"] = signedTransaction }
        return h
    }
}

/// Resposta crua do servidor.
public struct AIHTTPResponse: Sendable, Equatable {
    public var status: Int
    public var body: Data
    public init(status: Int, body: Data) { self.status = status; self.body = body }
}

/// Erros do transporte (o app traduz os do URLSession para estes).
public enum AITransportError: Error, Sendable, Equatable {
    case network
    case timeout
}

/// Quem faz o POST. No app é o URLSession; nos testes, um falso.
public protocol AITransport: Sendable {
    func post(url: URL, body: Data, headers: [String: String], timeout: TimeInterval) async throws -> AIHTTPResponse
}

/// Interface única do cliente da IA. Duas versões: `HTTPAIClient` (real) e `FakeAIClient` (exemplos do contrato).
public protocol AIClient: Sendable {
    func plan(_ request: AIPlanRequest, context: AIRequestContext) async -> Result<AIPlanResponse, AIFailure>
    func boards(_ request: AIBoardsRequest, context: AIRequestContext) async -> Result<AIBoardsResponse, AIFailure>
    func review(_ request: AIReviewRequest, context: AIRequestContext) async -> Result<AIReviewResponse, AIFailure>
}

/// Cliente real: `POST <base>/v1/<ferramenta>`, 30 s no máximo, e resposta validada contra o contrato.
public struct HTTPAIClient: AIClient {
    public static let timeout: TimeInterval = 30

    public let base: URL?
    public let transport: AITransport
    /// App Attest. `nil` = sem cabeçalho de atestado (o servidor responde 401 e o app usa o plano B).
    public let signer: AIRequestSigner?

    /// `baseString` vem do .xcconfig. Vazio, inválido ou sem `https` = sem servidor (plano B).
    /// Só `https` (auditor-1, achado 11): o texto do sonho nunca sairia sem criptografia.
    public init(baseString: String?, transport: AITransport, signer: AIRequestSigner? = nil) {
        let trimmed = (baseString ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        if let url = URL(string: trimmed), let scheme = url.scheme?.lowercased(), scheme == "https",
           url.host != nil {
            self.base = url
        } else {
            self.base = nil
        }
        self.transport = transport
        self.signer = signer
    }

    public var isConfigured: Bool { base != nil }

    public func url(for tool: AITool) -> URL? {
        base?.appendingPathComponent("v1").appendingPathComponent(tool.rawValue)
    }

    public func plan(_ request: AIPlanRequest, context: AIRequestContext) async -> Result<AIPlanResponse, AIFailure> {
        guard request.isValid else { return .failure(.badRequest) }
        return await call(.plan, request, context, AIPlanResponse.self).flatMap { $0.isValid ? .success($0) : .failure(.invalidResponse) }
    }

    public func boards(_ request: AIBoardsRequest, context: AIRequestContext) async -> Result<AIBoardsResponse, AIFailure> {
        guard request.isValid else { return .failure(.badRequest) }
        return await call(.boards, request, context, AIBoardsResponse.self)
            .flatMap { $0.isValid(for: request) ? .success($0) : .failure(.invalidResponse) }
    }

    public func review(_ request: AIReviewRequest, context: AIRequestContext) async -> Result<AIReviewResponse, AIFailure> {
        await call(.review, request, context, AIReviewResponse.self).flatMap { $0.isValid ? .success($0) : .failure(.invalidResponse) }
    }

    private func call<Req: Encodable, Res: Decodable>(_ tool: AITool, _ request: Req, _ context: AIRequestContext,
                                                       _ type: Res.Type) async -> Result<Res, AIFailure> {
        guard let url = url(for: tool) else { return .failure(.notConfigured) }
        guard let body = try? JSONEncoder().encode(request) else { return .failure(.badRequest) }
        var headers = context.headers(for: tool)
        if let signer, let value = await signer.header(installationID: context.installationID.uuidString, path: url.path,
                                                         body: body), !value.isEmpty {
            headers[AppAttestFormat.headerName] = value
        }
        let response: AIHTTPResponse
        do {
            response = try await transport.post(url: url, body: body, headers: headers, timeout: Self.timeout)
        } catch AITransportError.timeout {
            return .failure(.timeout)
        } catch {
            return .failure(.network)
        }
        await signer?.record(status: response.status)
        if let failure = AIFailure.from(status: response.status, body: response.body) { return .failure(failure) }
        guard let decoded = try? JSONDecoder().decode(Res.self, from: response.body) else { return .failure(.invalidResponse) }
        return .success(decoded)
    }
}

/// Cliente falso: devolve os exemplos do contrato. Usado nos testes e nas fotos das telas.
/// `failure` faz toda chamada falhar com aquele motivo (para ver as telas de erro).
public struct FakeAIClient: AIClient {
    public var failure: AIFailure?

    public init(failure: AIFailure? = nil) { self.failure = failure }

    public func plan(_ request: AIPlanRequest, context: AIRequestContext) async -> Result<AIPlanResponse, AIFailure> {
        if let failure { return .failure(failure) }
        return .success(AISamples.plan(request.language))
    }

    public func boards(_ request: AIBoardsRequest, context: AIRequestContext) async -> Result<AIBoardsResponse, AIFailure> {
        if let failure { return .failure(failure) }
        let ids = request.goals.map(\.id)
        let sample = AISamples.boards(request.language, goalIDs: ids)
        return .success(AIBoardsResponse(boards: Array(sample.boards.prefix(request.quantity))))
    }

    public func review(_ request: AIReviewRequest, context: AIRequestContext) async -> Result<AIReviewResponse, AIFailure> {
        if let failure { return .failure(failure) }
        return .success(AISamples.review(request.language))
    }
}

/// Os exemplos de resposta do contrato (em PT-BR, como lá) e a versão em inglês.
public enum AISamples {
    public static func plan(_ language: AILanguage) -> AIPlanResponse {
        let pt = language == .ptBR
        return AIPlanResponse(
            goal: .init(text: pt ? "Perder 6 kg com saúde até março" : "Lose 6 kg in a healthy way by March",
                        number: 6, unit: "kg", days: 90, nickname: pt ? "Corpo" : "Body"),
            habits: [
                .init(title: pt ? "Caminhar 30 minutos" : "Walk for 30 minutes", frequency: .weekly, timesPerPeriod: 3),
                .init(title: pt ? "Beber 2 litros de água" : "Drink 2 liters of water", frequency: .daily, timesPerPeriod: 1),
            ],
            tasks: [.init(title: pt ? "Marcar consulta com nutricionista" : "Book a visit with a nutritionist", days: 14)],
            milestones: [
                .init(title: pt ? "Primeiros 2 kg" : "First 2 kg", afterDays: 30),
                .init(title: pt ? "Metade do caminho" : "Halfway there", afterDays: 60),
            ],
            affirmations: pt
                ? ["Meu corpo fica mais forte e leve a cada dia.", "Eu cuido de mim com carinho.", "Eu tenho energia para quem eu amo."]
                : ["My body grows stronger and lighter every day.", "I take care of myself with kindness.", "I have energy for the people I love."]
        )
    }

    public static func boards(_ language: AILanguage, goalIDs: [String]) -> AIBoardsResponse {
        let pt = language == .ptBR
        let first = Array(goalIDs.prefix(1))
        return AIBoardsResponse(boards: [
            .init(title: pt ? "Energia para brincar" : "Energy to play", layout: 6, goalIDs: first,
                  subthemes: [.init(id: "health_body.movement", weight: 2, words: ["caminhada", "parque"]),
                              .init(id: "family.play", weight: 1, words: [])],
                  affirmations: pt
                    ? ["Eu tenho energia para os momentos que importam.", "Cada passo me deixa mais forte.", "Eu celebro meu corpo em movimento."]
                    : ["I have energy for the moments that matter.", "Every step makes me stronger.", "I celebrate my body in motion."]),
            .init(title: pt ? "Calma e rotina" : "Calm and routine", layout: 4, goalIDs: first,
                  subthemes: [.init(id: "health_body.rest", weight: 2, words: []),
                              .init(id: "spirituality.nature", weight: 1, words: [])],
                  affirmations: pt
                    ? ["Eu descanso e acordo com energia.", "Eu respeito o meu ritmo.", "A calma mora em mim."]
                    : ["I rest and wake up whole.", "I honor my own pace.", "Calm lives in me."]),
            .init(title: pt ? "Meu ano" : "My year", layout: 9, goalIDs: goalIDs,
                  subthemes: [.init(id: "health_body.food", weight: 1, words: []),
                              .init(id: "health_body.energy", weight: 2, words: []),
                              .init(id: "travel.beach", weight: 1, words: [])],
                  affirmations: pt
                    ? ["Eu realizo meus planos com calma e alegria.", "Eu escolho o que me faz bem.", "Meu ano tem a minha cara."]
                    : ["I fulfill my plans with calm and joy.", "I choose what is good for me.", "My year looks like me."]),
        ])
    }

    public static func review(_ language: AILanguage) -> AIReviewResponse {
        language == .ptBR
            ? AIReviewResponse(suggestion: "Três caminhadas pesaram nesta semana. Que tal duas, com uma mais longa no sábado?",
                               adjustments: [.init(habit: "Caminhar 30 minutos", timesPerPeriod: 2)])
            : AIReviewResponse(suggestion: "Three walks felt heavy this week. How about two, with a longer one on Saturday?",
                               adjustments: [.init(habit: "Walk for 30 minutes", timesPerPeriod: 2)])
    }
}
