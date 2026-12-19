import SwiftUI
import UIKit
import ImageIO
import UniformTypeIdentifiers
import Vision
import LumeaCore

/// As imagens dos murais (rodada 5a): o pacote embutido (Resources/Imagens, decisões 43 e 44) e as fotos
/// da própria pessoa (item 35). Tudo fica no aparelho; nada sai do iPhone.
enum PhotoLibrary {
    /// O pacote: o manifest é a única lista. Sem a pasta (ou com o manifest ilegível), pacote vazio:
    /// os murais seguem com os gradientes, sem erro.
    /// Item cujo arquivo falta no app fica de fora: aí o subtema usa o gradiente (a reserva, rodada 5b).
    static let pack: ImagePack = {
        guard let url = Bundle.main.url(forResource: "manifest", withExtension: "json", subdirectory: "Imagens"),
              let data = try? Data(contentsOf: url) else { return .empty }
        let folder = url.deletingLastPathComponent()
        let items = ImagePack.decode(data).items.filter {
            FileManager.default.fileExists(atPath: folder.appendingPathComponent($0.arquivo).path)
        }
        return ImagePack(items: items)
    }()

    /// O arquivo da foto: a do pacote no app, a da pessoa na pasta dela.
    static func url(for photoID: String) -> URL? {
        switch PhotoSource(photoID: photoID) {
        case .pack:
            guard let item = pack.item(photoID: photoID) else { return nil }
            return Bundle.main.resourceURL?.appendingPathComponent("Imagens").appendingPathComponent(item.arquivo)
        case .user(let id):
            return UserPhotoFiles.url(id)
        case .placeholder:
            return nil
        }
    }

    // MARK: - Miniaturas

    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.totalCostLimit = 60 * 1024 * 1024 // ~60 MB de miniaturas decodificadas
        return cache
    }()

    /// A miniatura no tamanho pedido (em pixels), arredondado para cima em degraus de 128 px.
    /// Lê só o que precisa do JPEG (ImageIO), nunca decodifica a foto inteira. Guarda em memória.
    static func image(_ photoID: String, maxPixel: CGFloat) -> UIImage? {
        guard maxPixel > 0, let url = url(for: photoID) else { return nil }
        let step: CGFloat = 128
        let size = min(1600, (maxPixel / step).rounded(.up) * step)
        let key = "\(photoID)|\(Int(size))" as NSString
        if let cached = cache.object(forKey: key) { return cached }
        guard let cg = thumbnail(url: url, maxPixel: size) else { return nil }
        let image = UIImage(cgImage: cg)
        cache.setObject(image, forKey: key, cost: cg.bytesPerRow * cg.height)
        return image
    }

    static func thumbnail(url: URL, maxPixel: CGFloat) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary)
        else { return nil }
        return thumbnail(source: source, maxPixel: maxPixel)
    }

    static func thumbnail(source: CGImageSource, maxPixel: CGFloat) -> CGImage? {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true, // a foto fica de pé, como a pessoa vê
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    static func forget(_ photoID: String) {
        // As miniaturas são poucas por foto; limpar tudo é mais simples que achar as chaves.
        cache.removeAllObjects()
    }
}

/// As fotos da própria pessoa: uma cópia de até 1600 px, sem metadados (sem localização), na pasta do app.
/// A pasta vai junto com o resto dos dados do app (backup do iPhone); apagar aqui não mexe na galeria.
enum UserPhotoFiles {
    static let maxPixel: CGFloat = 1600

    static var folder: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("SuasFotos", isDirectory: true)
    }

    static func url(_ id: UUID) -> URL { folder.appendingPathComponent("\(id.uuidString).jpg") }

    /// Guarda a cópia. Regrava o JPEG só com os pixels: localização, data e aparelho ficam de fora.
    /// Devolve a miniatura para a sugestão de área, ou `nil` se a imagem não abriu.
    static func save(_ data: Data, id: UUID) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary),
              let image = PhotoLibrary.thumbnail(source: source, maxPixel: maxPixel) else { return nil }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true,
                                                 attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication])
        let target = url(id)
        guard let destination = CGImageDestinationCreateWithURL(target as CFURL, UTType.jpeg.identifier as CFString, 1, nil)
        else { return nil }
        // Só a qualidade: nenhum dicionário de metadados (EXIF, GPS, TIFF) é copiado da foto original.
        CGImageDestinationAddImage(destination, image, [kCGImageDestinationLossyCompressionQuality: 0.85] as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        // Mesma proteção do resto dos dados (Storage.swift): legível depois do 1º desbloqueio.
        try? FileManager.default.setAttributes([.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication],
                                               ofItemAtPath: target.path)
        return image
    }

    /// Marca do arquivo original (FNV-1a de 64 bits), para achar a mesma foto escolhida de novo.
    static func contentHash(_ data: Data) -> String {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in data { hash = (hash ^ UInt64(byte)) &* 0x100_0000_01b3 }
        return String(hash, radix: 16)
    }

    static func delete(_ id: UUID) {
        try? FileManager.default.removeItem(at: url(id))
        PhotoLibrary.forget(PhotoSource.userPhotoID(id))
    }
}

/// A sugestão de área (item 35): o reconhecimento de imagem do próprio iPhone (Vision), no aparelho,
/// sem internet e sem custo (decisão 36). A tabela dos rótulos fica no LumeaCore (PhotoAreaSuggester).
/// Rodada 6b, item 47: a Vision que falha (erro, sem resultado) não vira mais "Sem área" calada; o app
/// sabe que não organizou e tenta de novo ao abrir.
enum PhotoClassifier {
    enum Outcome: Equatable {
        case area(LifeArea)
        /// A Vision respondeu, mas nenhum rótulo casou com a tabela: "Sem área ainda".
        case noMatch
        /// A Vision não rodou (erro, imagem ilegível): tentar de novo depois.
        case failed
    }

    static func suggestArea(_ image: CGImage) -> LifeArea? {
        if case .area(let area) = classify(image) { return area }
        return nil
    }

    static func classify(_ image: CGImage) -> Outcome {
        let request = VNClassifyImageRequest()
        #if targetEnvironment(simulator)
        // No simulador a Vision falha sem a CPU (sem o motor neural): nenhuma foto ganhava área nos testes.
        request.usesCPUOnly = true
        #endif
        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        do { try handler.perform([request]) } catch { return .failed }
        guard let results = request.results, !results.isEmpty else { return .failed }
        let labels = results.filter { $0.confidence >= PhotoAreaSuggester.minimumLabelConfidence }
            .map { (identifier: $0.identifier, confidence: $0.confidence) }
        return PhotoAreaSuggester.suggest(labels).map { .area($0.area) } ?? .noMatch
    }

    /// A foto já salva no app (Suas fotos), lida do arquivo em tamanho de classificação.
    static func classify(savedPhoto id: UUID) -> Outcome {
        guard let image = PhotoLibrary.thumbnail(url: UserPhotoFiles.url(id), maxPixel: 600) else { return .failed }
        return classify(image)
    }
}

/// Uma foto escolhida, ainda na tela de conferência.
struct PhotoDraft: Identifiable, Equatable {
    let id: UUID
    /// `user:<id>` para a foto da pessoa; no modo de demonstração, uma foto do pacote.
    let photoID: String
    var area: LifeArea?
    var sourceHash: String? = nil
    /// O id da foto no álbum do iPhone, quando veio de "Importar um álbum" (rodada 6).
    var assetID: String? = nil
}

/// Uma área só por foto; a conferência muda em lote (LumeaCore, rodada 6).
extension PhotoDraft: AreaAssignable {}

/// As fotos que a pessoa acabou de escolher (a tela de conferência abre com elas).
struct PhotoDraftBatch: Identifiable {
    let id = UUID()
    var drafts: [PhotoDraft]
    var repeated = 0
}

/// As imagens pequenas dos murais para o widget (rodada 5a): o mural montado, nunca uma foto solta.
@MainActor
enum WidgetBoardImages {
    /// Grava as que faltam (uma pequena e uma média por mural) e apaga as de murais que não existem mais.
    static func write(_ boards: [Board]) {
        guard let folder = SharedStore.containerURL else { return }
        var keep = Set<String>()
        for board in boards {
            for small in [true, false] {
                let name = SharedStore.boardImageName(board, small: small)
                keep.insert(name)
                let url = folder.appendingPathComponent(name)
                guard !FileManager.default.fileExists(atPath: url.path), let data = render(board, small: small) else { continue }
                try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
            }
        }
        let existing = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        for name in existing where name.hasPrefix(SharedStore.boardImagePrefix) && !keep.contains(name) {
            try? FileManager.default.removeItem(at: folder.appendingPathComponent(name))
        }
    }

    /// Pequeno: os 4 primeiros quadros, 170 × 170 pt. Médio: o mural inteiro, 150 × 158 pt. Em 2x, JPEG.
    private static func render(_ board: Board, small: Bool) -> Data? {
        let content = Group {
            if small {
                Collage(layout: .four, photoIDs: board.photos.prefix(4).map(\.id), gap: 2, cornerRadius: 0, padding: 0)
                    .frame(width: 170, height: 170)
            } else {
                Collage(board: board, gap: 2, cornerRadius: 0, padding: 0)
                    .frame(width: 150, height: 158)
            }
        }
        .environment(\.photoImage, { PhotoLibrary.image($0, maxPixel: $1) })
        let renderer = ImageRenderer(content: content)
        renderer.scale = 2
        return renderer.uiImage?.jpegData(compressionQuality: 0.8)
    }
}
