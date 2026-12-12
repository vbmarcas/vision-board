import Foundation
import LumeaCore

/// Retrato do app no App Group (item 18): o app grava, o widget lê.
/// O arquivo é o mesmo `AppSnapshot` do aparelho, em JSON, sem nada além do que já fica no iPhone.
enum SharedStore {
    static let fileName = "retrato.json"

    /// Identificador do App Group, lido do Info.plist (vem do .xcconfig: LUMEA_APP_GROUP).
    static var groupID: String? {
        Bundle.main.object(forInfoDictionaryKey: "LumeaAppGroup") as? String
    }

    /// Pasta do App Group. `nil` quando o sistema não dá a pasta (sem o direito de App Group).
    static var containerURL: URL? {
        guard let groupID, !groupID.isEmpty else { return nil }
        return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID)
    }

    static var fileURL: URL? { containerURL?.appendingPathComponent(fileName) }

    /// Grava o retrato. Devolve `false` se não deu (sem App Group ou erro de disco).
    @discardableResult
    static func write(_ snapshot: AppSnapshot) -> Bool {
        guard let url = fileURL else { return false }
        do {
            // Proteção explícita (auditor-1, achado 7): protegido até o 1º desbloqueio depois de ligar o iPhone.
            // Não a `.complete`: o widget da tela de bloqueio lê este arquivo com o iPhone bloqueado e ficaria vazio.
            try snapshot.encoded().write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            return true
        } catch {
            return false
        }
    }

    /// Lê o retrato. `nil` se não existe ou não deu para ler (o widget mostra o convite para abrir o app).
    static func read() -> AppSnapshot? {
        guard let url = fileURL, let data = try? Data(contentsOf: url) else { return nil }
        if case .loaded(let snapshot) = AppSnapshot.decode(data) { return snapshot }
        return nil
    }
}
