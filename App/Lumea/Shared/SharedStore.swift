import Foundation
import UIKit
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

    // MARK: - Imagem pequena do mural para o widget (rodada 5a)
    // O widget tem pouca memória e não lê o pacote de fotos do app: o app deixa aqui o mural já montado,
    // pequeno (uns 340 px), um arquivo por mural. O nome sai das fotos do mural: mudou a foto, muda o arquivo.

    static let boardImagePrefix = "mural-"

    static func boardImageName(_ board: Board, small: Bool) -> String {
        // Na ordem dos quadros: trocar duas fotos de lugar também refaz a imagem.
        let photos = board.photos.map(\.id).joined(separator: ",")
        let hash = String(StableHash.fnv1a("\(board.layout.rawValue)|\(photos)"), radix: 16)
        let size = small ? "p" : "m"
        return "\(boardImagePrefix)\(hash)-\(size).jpg"
    }

    static func boardImageURL(_ board: Board, small: Bool) -> URL? {
        containerURL?.appendingPathComponent(boardImageName(board, small: small))
    }

    static func readBoardImage(_ board: Board, small: Bool) -> UIImage? {
        guard let url = boardImageURL(board, small: small) else { return nil }
        return UIImage(contentsOfFile: url.path)
    }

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
