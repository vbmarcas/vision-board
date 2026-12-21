import Foundation
import Photos
import SwiftUI
import LumeaCore

/// Álbum "Lumea" para as "Fotos Aleatórias" da tela de bloqueio (item 19; item 70, decisão 51).
///
/// Acesso pedido: leitura e gravação (`.readWrite`), e só quando ela toca em "Criar o álbum Lumea no Fotos".
/// O só-adicionar (`.addOnly`) grava fotos, mas não cria nem encontra álbum. O app só procura e mexe no álbum dele.
/// Item 70: o álbum espelha os murais da troca do dia (`LockAlbumMirror`): mural novo entra, editado é trocado,
/// excluído sai. Sair é tirar do álbum (`removeAssets`), nunca apagar do Fotos (não abre o aviso de apagar do iOS).
/// O espelho roda no máximo uma vez a cada ida do app para o segundo plano (`AppModel.mirrorLockAlbum`).
enum PhotoAlbum {
    static var title: String { AppIdentity.name }
    private static let albumKey = "lumea.album.id"
    /// Os murais que estão no álbum (`LockAlbumEntry`), para saber o que entra e o que sai.
    private static let entriesKey = "lumea.album.espelho"

    static var status: PHAuthorizationStatus { PHPhotoLibrary.authorizationStatus(for: .readWrite) }

    /// Criar e mexer no álbum precisa do acesso a todas as fotos.
    static var hasFullAccess: Bool { status == .authorized }

    /// Pede o acesso de verdade (depois da linha que diz para que serve). Recusa não trava nada.
    static func requestAccess() async -> PHAuthorizationStatus {
        await PHPhotoLibrary.requestAuthorization(for: .readWrite)
    }

    /// Quantos murais o álbum tem (`nil`: o álbum ainda não foi criado pelo botão, ou saiu do Fotos).
    static var mirroredCount: Int? {
        guard UserDefaults.standard.string(forKey: albumKey) != nil, hasFullAccess,
              existingAlbum() != nil else { return nil }
        return entries.count
    }

    private static var entries: [LockAlbumEntry] {
        get {
            guard let data = UserDefaults.standard.data(forKey: entriesKey) else { return [] }
            return (try? JSONDecoder().decode([LockAlbumEntry].self, from: data)) ?? []
        }
        set { UserDefaults.standard.set(try? JSONEncoder().encode(newValue), forKey: entriesKey) }
    }

    enum CreateOutcome: Equatable {
        /// O álbum existe, com N murais.
        case created(Int)
        /// "Limitado" ou "Negado": o app não cria álbum. A tela oferece "Salvar os murais no Fotos".
        case noFullAccess
        /// O iPhone não deixou criar (raro).
        case failed
    }

    /// "Criar o álbum Lumea no Fotos": pede o acesso (se ainda não pediu), cria o álbum e põe os murais nele.
    @MainActor
    static func createAlbum(boards: [Board]) async -> CreateOutcome {
        if status == .notDetermined { _ = await requestAccess() }
        guard hasFullAccess else { return .noFullAccess }
        guard (try? await albumCollection()) != nil, let count = await mirror(boards: boards) else { return .failed }
        return .created(count)
    }

    /// Deixa o álbum igual aos murais. Só com o álbum já criado pelo botão e com acesso total.
    /// Devolve quantos murais o álbum tem (`nil`: sem álbum ou sem acesso).
    @MainActor
    @discardableResult
    static func mirror(boards: [Board]) async -> Int? {
        // Só o álbum que já existe: se ela apagou o álbum no Fotos, o app não cria outro sozinho.
        guard hasFullAccess, let album = existingAlbum() else { return nil }
        let fetched = PHAsset.fetchAssets(in: album, options: nil)
        var inAlbum: [String] = []
        fetched.enumerateObjects { asset, _, _ in inAlbum.append(asset.localIdentifier) }
        let plan = LockAlbumMirror.plan(boards: boards, current: entries, inAlbum: inAlbum)
        guard !plan.isEmpty else { return plan.kept.count }
        let images: [(Board, UIImage)] = plan.toAdd.compactMap { board in render(board).map { (board, $0) } }
        let box = IdentifierListBox()
        let removing = PHAsset.fetchAssets(withLocalIdentifiers: plan.toRemove, options: nil)
        do {
            try await PHPhotoLibrary.shared().performChanges {
                guard let change = PHAssetCollectionChangeRequest(for: album) else { return }
                if removing.count > 0 { change.removeAssets(removing) } // tira do álbum; a foto fica no Fotos
                let placeholders = images.compactMap {
                    PHAssetChangeRequest.creationRequestForAsset(from: $0.1).placeholderForCreatedAsset
                }
                box.values = placeholders.map(\.localIdentifier)
                change.addAssets(placeholders as NSArray)
            }
        } catch {
            return entries.count
        }
        let added = zip(images, box.values).map { pair in
            LockAlbumEntry(boardID: pair.0.0.id, fingerprint: LockAlbumMirror.fingerprint(pair.0.0), assetID: pair.1)
        }
        // Na ordem da troca do dia.
        let all = plan.kept + added
        entries = boards.compactMap { board in all.first { $0.boardID == board.id } }
        return entries.count
    }

    /// Sem acesso total: "Salvar os murais no Fotos", todos de uma vez (fora de álbum; ela escolhe essas fotos
    /// à mão nas "Fotos Aleatórias"). Pede só o acesso de adicionar. Devolve quantos gravou (`nil`: sem acesso).
    @MainActor
    static func saveAllToLibrary(_ boards: [Board]) async -> Int? {
        let access = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard access == .authorized || access == .limited else { return nil }
        let images = boards.compactMap { render($0) }
        guard !images.isEmpty else { return 0 }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                for image in images { _ = PHAssetChangeRequest.creationRequestForAsset(from: image) }
            }
            return images.count
        } catch {
            return nil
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

    /// O álbum guardado, se ainda existe no Fotos.
    private static func existingAlbum() -> PHAssetCollection? {
        guard let id = UserDefaults.standard.string(forKey: albumKey) else { return nil }
        return PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [id], options: nil).firstObject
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
        entries = [] // álbum novo: começa vazio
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

/// Os identificadores das imagens criadas no bloco de mudanças (na ordem).
private final class IdentifierListBox: @unchecked Sendable {
    var values: [String] = []
}
