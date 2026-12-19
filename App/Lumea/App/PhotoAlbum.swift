import Foundation
import Photos
import SwiftUI
import LumeaCore

/// Álbum "Lumea" para o Embaralhar fotos da tela de bloqueio (item 19).
///
/// Acesso pedido: leitura e gravação (`.readWrite`). O só-adicionar (`.addOnly`) grava fotos, mas não cria
/// nem encontra álbum, e o Embaralhar fotos precisa de um álbum. O app só procura e mexe no álbum dele.
enum PhotoAlbum {
    static var title: String { AppIdentity.name }
    private static let albumKey = "lumea.album.id"
    private static let savedDayKey = "lumea.album.dia"

    static var status: PHAuthorizationStatus { PHPhotoLibrary.authorizationStatus(for: .readWrite) }

    static var canWrite: Bool { status == .authorized || status == .limited }

    /// Pede o acesso de verdade (depois da tela própria "Acesso às fotos"). Recusa não trava nada.
    static func requestAccess() async -> PHAuthorizationStatus {
        await PHPhotoLibrary.requestAuthorization(for: .readWrite)
    }

    /// Guarda o mural do dia no álbum, uma vez por dia. Devolve `true` se gravou.
    @MainActor
    static func saveBoardOfTheDay(_ board: Board, day: DayKey) async -> Bool {
        guard canWrite else { return false }
        let defaults = UserDefaults.standard
        guard defaults.integer(forKey: savedDayKey) != day.dayNumber else { return false }
        guard let image = render(board) else { return false }
        do {
            let album = try await albumCollection()
            try await PHPhotoLibrary.shared().performChanges {
                let asset = PHAssetChangeRequest.creationRequestForAsset(from: image)
                guard let placeholder = asset.placeholderForCreatedAsset,
                      let change = PHAssetCollectionChangeRequest(for: album) else { return }
                change.addAssets([placeholder] as NSArray)
            }
            defaults.set(day.dayNumber, forKey: savedDayKey)
            return true
        } catch {
            return false
        }
    }

    /// "Baixar" no mural aberto: guarda a imagem do mural no app Fotos (fora do álbum). Pede só o acesso de
    /// adicionar; quem já deu o acesso de leitura e gravação não vê aviso nenhum. Devolve `false` se não deu.
    @MainActor
    static func saveToLibrary(_ board: Board) async -> Bool {
        let access = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard access == .authorized || access == .limited, let image = render(board) else { return false }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                _ = PHAssetChangeRequest.creationRequestForAsset(from: image)
            }
            return true
        } catch {
            return false
        }
    }

    /// O álbum do app: o guardado, senão um com o nome do app, senão um novo.
    /// Rodada 6b, item 46: antes do guia da tela de bloqueio, o álbum existe e tem murais. Pede o acesso às
    /// fotos (o único "Permitir" do caminho) se ainda não pediu; com o álbum vazio, grava os murais da troca
    /// do dia (até 7). Devolve quantas fotos o álbum tem (`nil`: sem acesso).
    @MainActor
    static func prepareForLockScreen(boards: [Board]) async -> Int? {
        if status == .notDetermined { _ = await requestAccess() }
        guard canWrite, let album = try? await albumCollection() else { return nil }
        let count = PHAsset.fetchAssets(in: album, options: nil).count
        guard count == 0, !boards.isEmpty else { return count }
        let images = boards.prefix(7).compactMap { render($0) }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                guard let change = PHAssetCollectionChangeRequest(for: album) else { return }
                let placeholders = images.compactMap {
                    PHAssetChangeRequest.creationRequestForAsset(from: $0).placeholderForCreatedAsset
                }
                change.addAssets(placeholders as NSArray)
            }
        } catch { return 0 }
        return PHAsset.fetchAssets(in: album, options: nil).count
    }

    private static func albumCollection() async throws -> PHAssetCollection {
        let defaults = UserDefaults.standard
        if let id = defaults.string(forKey: albumKey),
           let found = PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [id], options: nil).firstObject {
            return found
        }
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "title = %@", title)
        if let found = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .albumRegular, options: options).firstObject {
            defaults.set(found.localIdentifier, forKey: albumKey)
            return found
        }
        let box = IdentifierBox()
        let name = title
        try await PHPhotoLibrary.shared().performChanges {
            box.value = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: name)
                .placeholderForCreatedAssetCollection.localIdentifier
        }
        guard let newID = box.value,
              let created = PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [newID], options: nil).firstObject
        else { throw CocoaError(.fileNoSuchFile) }
        defaults.set(newID, forKey: albumKey)
        return created
    }

    /// O mural em tamanho de tela de iPhone (retrato), com a afirmação. Também é a imagem da ação
    /// "Mural do dia" do app Atalhos (`TodayBoardIntent`).
    @MainActor
    static func render(_ board: Board) -> UIImage? {
        // O mural montado, com as fotos de verdade: a foto do pacote nunca sai sozinha do app (licença do Pexels).
        let view = Collage(board: board, gap: 4, cornerRadius: 0, padding: 0,
                           affirmation: board.affirmation, affirmationSize: 19)
            .frame(width: 393, height: 852)
            .environment(\.photoImage, { PhotoLibrary.image($0, maxPixel: $1) })
        let renderer = ImageRenderer(content: view)
        renderer.scale = 3
        return renderer.uiImage
    }
}

/// Guarda o identificador criado dentro do bloco de mudanças da biblioteca de fotos.
private final class IdentifierBox: @unchecked Sendable {
    var value: String?
}
