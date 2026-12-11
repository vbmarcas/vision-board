// FORA DO APP (decisão 36): a 1.0 não chama IA, então o item 20 saiu. Este arquivo fica guardado aqui,
// fora das pastas que o project.yml compila, para quando a IA voltar. Não entra em nenhum alvo.

import Foundation
import CryptoKit
import DeviceCheck
import LumeaCore

/// App Attest no iPhone (item 20). O formato (dados assinados e cabeçalho) e quando refazer a chave vêm do
/// LumeaCore (`AppAttestFormat`, `AppAttestState`), testados no Windows. Aqui só o que a Apple faz:
/// criar a chave no Secure Enclave, atestar uma vez e assinar cada pedido.
///
/// No simulador o App Attest não existe: sem cabeçalho, o servidor responde 401 e o app usa o plano B.
actor AppAttestSigner: AIRequestSigner {
    private static let defaultsKey = "lumea.appattest"
    private var state: AppAttestState

    init() {
        let data = UserDefaults.standard.data(forKey: Self.defaultsKey)
        state = data.flatMap { try? JSONDecoder().decode(AppAttestState.self, from: $0) } ?? AppAttestState()
    }

    func header(installationID: String, path: String, body: Data) async -> String? {
        let service = DCAppAttestService.shared
        guard service.isSupported else { return nil }
        do {
            switch state.nextStep {
            case .createKeyAndAttest, .replaceKey:
                let keyID = try await service.generateKey()
                let hash = Data(SHA256.hash(data: AppAttestFormat.attestationClientData(installationID: installationID)))
                let attestation = try await service.attestKey(keyID, clientDataHash: hash)
                state = AppAttestState(keyID: keyID, attestation: attestation)
                save()
            case .sendAttestation, .assertOnly:
                break
            }
            guard let keyID = state.keyID else { return nil }
            let data = AppAttestFormat.assertionClientData(installationID: installationID, path: path, body: body)
            let assertion = try await service.generateAssertion(keyID, clientDataHash: Data(SHA256.hash(data: data)))
            return AppAttestFormat.header(keyID: keyID, assertion: assertion,
                                          attestation: state.accepted ? nil : state.attestation)
        } catch let error as DCError where error.code == .invalidKey || error.code == .invalidInput {
            // Chave que a Apple não aceita mais: a próxima chamada cria outra.
            state = AppAttestState()
            save()
            return nil
        } catch {
            return nil
        }
    }

    func record(status: Int) async {
        let next = state.recording(status: status)
        guard next != state else { return }
        state = next
        save()
    }

    private func save() {
        UserDefaults.standard.set(try? JSONEncoder().encode(state), forKey: Self.defaultsKey)
    }
}
