// FORA DO APP (decisão 36; auditor-1, achado 11): a 1.0 não chama IA nem a internet. O cliente de rede fica
// guardado aqui, fora das pastas que o project.yml compila, para quando a IA voltar. Não entra em nenhum alvo.
// Quando voltar: a chave LumeaIABase volta ao Info.plist (project.yml) e LUMEA_IA_BASE ao Base.xcconfig, e a
// frase de privacidade da aba Você e a política mudam junto.

import Foundation
import LumeaCore

/// POST de verdade pelo URLSession, com o tempo máximo do contrato (30 s).
struct URLSessionTransport: AITransport {
    func post(url: URL, body: Data, headers: [String: String], timeout: TimeInterval) async throws -> AIHTTPResponse {
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: timeout)
        request.httpMethod = "POST"
        request.httpBody = body
        for (name, value) in headers { request.setValue(value, forHTTPHeaderField: name) }
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            let status = (response as? HTTPURLResponse)?.statusCode ?? 0
            return AIHTTPResponse(status: status, body: data)
        } catch let error as URLError where error.code == .timedOut {
            throw AITransportError.timeout
        } catch {
            throw AITransportError.network
        }
    }
}

enum AIConfig {
    /// Endereço do servidor, lido do .xcconfig (LUMEA_IA_BASE → Info.plist). Vazio = plano B.
    static var baseString: String? {
        Bundle.main.object(forInfoDictionaryKey: "LumeaIABase") as? String
    }

    /// Versão real do cliente, ou `nil` sem endereço (o AIService usa o plano B).
    static func realClient() -> AIClient? {
        let client = HTTPAIClient(baseString: baseString, transport: URLSessionTransport())
        return client.isConfigured ? client : nil
    }
}
