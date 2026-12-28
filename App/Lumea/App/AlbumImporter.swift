import Photos
import UIKit
import LumeaCore

/// Importar um álbum inteiro do iPhone (rodada 6, item 41; decisão 46). O acesso às fotos é pedido só aqui,
/// quando a pessoa toca em "Importar um álbum", nunca na abertura do app. Cada foto vira uma cópia do app
/// (UserPhotoFiles: até 1600 px, sem metadados); nada sai do iPhone. A regra (o que é novo, o teto, sem
/// repetir, a área em lote) fica no LumeaCore (AlbumImport), com testes.

/// Um álbum do iPhone na lista.
struct DeviceAlbum: Identifiable, Equatable {
    let id: String
    let title: String
    let count: Int
    /// Na demonstração, a capa é uma foto do pacote.
    var coverPhotoID: String? = nil
}

enum AlbumAccess: Equatable { case full, limited, denied, notDetermined }

enum AlbumLibrary {
    static var access: AlbumAccess { map(PHPhotoLibrary.authorizationStatus(for: .readWrite)) }

    static func requestAccess() async -> AlbumAccess {
        map(await PHPhotoLibrary.requestAuthorization(for: .readWrite))
    }

    private static func map(_ status: PHAuthorizationStatus) -> AlbumAccess {
        switch status {
        case .authorized: return .full
        case .limited: return .limited
        case .notDetermined: return .notDetermined
        default: return .denied
        }
    }

    private static var imagesOnly: PHFetchOptions {
        let options = PHFetchOptions()
        options.predicate = NSPredicate(format: "mediaType == %d", PHAssetMediaType.image.rawValue)
        return options
    }

    /// Os álbuns que a pessoa criou, com foto, em ordem alfabética. O álbum "Lumea" (os murais) fica de fora.
    static func albums() -> [DeviceAlbum] {
        var result: [DeviceAlbum] = []
        let collections = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .albumRegular, options: nil)
        collections.enumerateObjects { collection, _, _ in
            let title = collection.localizedTitle ?? ""
            guard title != PhotoAlbum.title else { return }
            let count = PHAsset.fetchAssets(in: collection, options: imagesOnly).count
            guard count > 0 else { return }
            result.append(DeviceAlbum(id: collection.localIdentifier, title: title, count: count))
        }
        return result.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    private static func collection(_ id: String) -> PHAssetCollection? {
        PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [id], options: nil).firstObject
    }

    /// As fotos do álbum (id e data), e o nome dele hoje. `nil` se o álbum não existe mais.
    static func assets(inAlbum id: String) -> (assets: [AlbumAsset], title: String)? {
        guard let collection = collection(id) else { return nil }
        var list: [AlbumAsset] = []
        PHAsset.fetchAssets(in: collection, options: imagesOnly).enumerateObjects { asset, _, _ in
            list.append(AlbumAsset(id: asset.localIdentifier, created: asset.creationDate))
        }
        return (list, collection.localizedTitle ?? "")
    }

    /// A capa do álbum (a foto mais nova), pequena.
    static func cover(albumID: String, side: CGFloat) async -> UIImage? {
        guard let collection = collection(albumID),
              let asset = PHAsset.fetchAssets(in: collection, options: imagesOnly).lastObject else { return nil }
        return await thumbnail(asset, side: side)
    }

    /// As fotos mais novas do álbum, pequenas, sem copiar nada para o app (o modo ensaio do início).
    static func previews(albumID: String, limit: Int, side: CGFloat) async -> [UIImage] {
        guard let collection = collection(albumID) else { return [] }
        let all = PHAsset.fetchAssets(in: collection, options: imagesOnly)
        var result: [UIImage] = []
        for index in stride(from: all.count - 1, through: max(0, all.count - limit), by: -1) {
            if let image = await thumbnail(all.object(at: index), side: side) { result.append(image) }
        }
        return result
    }

    private static func thumbnail(_ asset: PHAsset, side: CGFloat) async -> UIImage? {
        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat // a resposta vem uma vez só
        options.resizeMode = .fast
        options.isNetworkAccessAllowed = true
        return await withCheckedContinuation { continuation in
            PHImageManager.default().requestImage(for: asset, targetSize: CGSize(width: side, height: side),
                                                  contentMode: .aspectFill, options: options) { image, info in
                // A versão provisória (degradada) não encerra a espera: só a final, uma vez.
                if (info?[PHImageResultIsDegradedKey] as? Bool) == true { return }
                continuation.resume(returning: image)
            }
        }
    }

    /// O arquivo da foto, para a cópia do app (que tira os metadados e reduz para 1600 px).
    static func data(assetID: String) async -> Data? {
        guard let asset = PHAsset.fetchAssets(withLocalIdentifiers: [assetID], options: nil).firstObject else { return nil }
        let options = PHImageRequestOptions()
        options.deliveryMode = .highQualityFormat
        options.version = .current
        options.isNetworkAccessAllowed = true // fotos guardadas só no iCloud Fotos da pessoa
        return await withCheckedContinuation { continuation in
            PHImageManager.default().requestImageDataAndOrientation(for: asset, options: options) { data, _, _, _ in
                continuation.resume(returning: data)
            }
        }
    }

    /// O botão do próprio iOS para liberar mais fotos (acesso limitado).
    @MainActor
    static func presentLimitedPicker() {
        guard let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first,
              let root = scene.keyWindow?.rootViewController else { return }
        var top = root
        while let presented = top.presentedViewController { top = presented }
        PHPhotoLibrary.shared().presentLimitedLibraryPicker(from: top)
    }
}

/// O resultado de uma importação: as fotos novas (para a conferência) e o que avisar.
struct AlbumImportResult {
    var drafts: [PhotoDraft]
    var album: DeviceAlbum
    /// Fotos que passaram do teto de 300 (as mais antigas).
    var overCap: Int
    /// Fotos do álbum que não deu para copiar (arquivo ilegível) ou que já estavam no app por outro caminho.
    var skipped: Int
}

enum AlbumImporter {
    /// Copia as fotos novas do álbum, uma por vez, fora da tela principal (a tela segue respondendo).
    /// `progress` recebe (feitas, total) a cada foto.
    @MainActor
    static func importNew(albumID: String, existing: [UserPhoto], examples: [LearnedExample] = [],
                          progress: @escaping (Int, Int) -> Void = { _, _ in }) async -> AlbumImportResult? {
        guard let found = AlbumLibrary.assets(inAlbum: albumID) else { return nil }
        let plan = AlbumImport.plan(album: found.assets, imported: existing)
        let album = DeviceAlbum(id: albumID, title: found.title, count: found.assets.count)
        var dedup = PhotoDeduplicator(existing: existing)
        var drafts: [PhotoDraft] = []
        var skipped = 0
        let total = plan.toImport.count
        progress(0, total)
        for (index, assetID) in plan.toImport.enumerated() {
            defer { progress(index + 1, total) }
            guard let data = await AlbumLibrary.data(assetID: assetID) else { skipped += 1; continue }
            let hash = await Task.detached(priority: .userInitiated) { UserPhotoFiles.contentHash(data) }.value
            guard dedup.accept(assetID: assetID, hash: hash) else { skipped += 1; continue }
            let id = UUID()
            // Rodada 7a, item 54: o motor em camadas (texto, o que ela já escolheu, SigLIP, Vision).
            let read = await Task.detached(priority: .userInitiated) { () -> (PhotoClassification, PhotoVector?)? in
                guard let image = UserPhotoFiles.save(data, id: id) else { return nil }
                let reading = PhotoClassifier.read(image)
                return (PhotoClassifier.classify(reading, examples: examples), reading.vector)
            }.value
            guard let read else { skipped += 1; continue } // a imagem não abriu
            drafts.append(PhotoDraft(id: id, photoID: PhotoSource.userPhotoID(id), area: read.0.area, sourceHash: hash,
                                     assetID: assetID, classification: read.0, vector: read.1))
        }
        return AlbumImportResult(drafts: drafts, album: album, overCap: plan.overCap, skipped: skipped)
    }
}
