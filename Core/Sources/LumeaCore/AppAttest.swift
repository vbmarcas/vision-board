import Foundation

/// App Attest no formato do contrato (`docs/IA_CONTRATO.md`, cabeçalho `X-Lumea-Atestado`).
///
/// O app usa o `DCAppAttestService` da Apple (só existe no iPhone); aqui fica a parte testável no Windows:
/// os bytes que entram no SHA-256 de cada prova, o texto do cabeçalho e quando refazer a chave.
public enum AppAttestFormat {
    public static let version = "v1"
    public static let headerName = "X-Lumea-Atestado"

    /// Dados do atestado (o app faz o SHA-256 deles): `lumea-atestado:<X-Lumea-Instalacao>`.
    public static func attestationClientData(installationID: String) -> Data {
        Data("lumea-atestado:\(installationID)".utf8)
    }

    /// Dados da asserção (o app faz o SHA-256 deles): `<X-Lumea-Instalacao>\n<caminho>\n` e o corpo, byte a byte.
    /// `path` é o caminho da URL do pedido, como o servidor lê (ex.: `/v1/plano`).
    public static func assertionClientData(installationID: String, path: String, body: Data) -> Data {
        var data = Data("\(installationID)\n\(path)\n".utf8)
        data.append(body)
        return data
    }

    /// `v1.<keyId>.<asserção>` ou, com o atestado, `v1.<keyId>.<asserção>.<atestado>`. Tudo em base64.
    /// `keyID` já vem em base64 do `DCAppAttestService`.
    public static func header(keyID: String, assertion: Data, attestation: Data?) -> String {
        var parts = [version, keyID, assertion.base64EncodedString()]
        if let attestation { parts.append(attestation.base64EncodedString()) }
        return parts.joined(separator: ".")
    }
}

/// O que o app guarda do App Attest entre uma chamada e outra (fora do repositório, no aparelho).
public struct AppAttestState: Codable, Sendable, Equatable {
    /// Identificador da chave no Secure Enclave (base64). `nil` = criar chave.
    public var keyID: String?
    /// Atestado já feito e ainda não aceito pelo servidor. A Apple só atesta uma vez por chave,
    /// então ele é reenviado até o servidor aceitar.
    public var attestation: Data?
    /// O servidor já aceitou o atestado desta chave: daqui em diante, só asserção.
    public var accepted: Bool

    public init(keyID: String? = nil, attestation: Data? = nil, accepted: Bool = false) {
        self.keyID = keyID
        self.attestation = attestation
        self.accepted = accepted
    }

    public enum Step: Equatable, Sendable {
        /// Sem chave: criar uma e atestar.
        case createKeyAndAttest
        /// Chave criada, atestado guardado e ainda não aceito: mandar atestado + asserção.
        case sendAttestation
        /// Chave criada, mas o atestado se perdeu antes de ser aceito: refazer chave (a Apple não atesta de novo).
        case replaceKey
        /// Chave aceita: só asserção.
        case assertOnly
    }

    public var nextStep: Step {
        guard keyID != nil else { return .createKeyAndAttest }
        if accepted { return .assertOnly }
        return attestation == nil ? .replaceKey : .sendAttestation
    }

    /// Atualiza o estado com a resposta do servidor.
    ///
    /// - 401: atestado inválido. Joga a chave fora; a próxima chamada cria outra.
    /// - Qualquer outra resposta (200, 402, 422, 429, 5xx): o atestado passou na porta, a chave fica aceita.
    public func recording(status: Int) -> AppAttestState {
        if status == 401 { return AppAttestState() }
        guard keyID != nil else { return self }
        return AppAttestState(keyID: keyID, attestation: nil, accepted: true)
    }
}

/// Quem assina os pedidos à IA. No iPhone, o App Attest; no simulador e nos testes, ninguém (cabeçalho vazio).
public protocol AIRequestSigner: Sendable {
    /// Valor do `X-Lumea-Atestado` para este pedido, ou `nil` quando não dá (simulador, aparelho sem suporte, erro).
    func header(installationID: String, path: String, body: Data) async -> String?
    /// Avisa o código de resposta do servidor (para guardar se o atestado foi aceito).
    func record(status: Int) async
}
