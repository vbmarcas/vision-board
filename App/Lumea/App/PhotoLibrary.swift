import SwiftUI
import UIKit
import ImageIO
import UniformTypeIdentifiers
import Vision
import CoreML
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

    /// Uma foto que ainda não está no app (o modo ensaio do início), pequena e sem gravar nada.
    static func preview(_ data: Data, maxPixel: CGFloat) -> UIImage? {
        CGImageSourceCreateWithData(data as CFData, [kCGImageSourceShouldCache: false] as CFDictionary)
            .flatMap { thumbnail(source: $0, maxPixel: maxPixel) }
            .map { UIImage(cgImage: $0) }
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
        forgetAll()
    }

    static func forgetAll() { cache.removeAllObjects() }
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

    /// As fotos com arquivo neste iPhone (a conta sobe as que faltam lá e traz as que faltam aqui).
    static var saved: Set<UUID> {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: folder.path)) ?? []
        return Set(names.compactMap { name in
            name.hasSuffix(".jpg") ? UUID(uuidString: String(name.dropLast(4))) : nil
        })
    }

    /// A cópia que veio da conta (rodada 9): o arquivo que o iCloud entrega é provisório e vai na hora para a pasta do app,
    /// com a mesma proteção das outras.
    static func keepCopy(of source: URL, id: UUID) -> Bool {
        let protection: [FileAttributeKey: Any] = [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication]
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true, attributes: protection)
        let target = url(id)
        if FileManager.default.fileExists(atPath: target.path) { return true }
        guard (try? FileManager.default.copyItem(at: source, to: target)) != nil else { return false }
        try? FileManager.default.setAttributes(protection, ofItemAtPath: target.path)
        return true
    }

    /// A mesma foto com outro código (a conta já a tinha): o arquivo só muda de nome, o que dá certo até com o iPhone cheio.
    /// `false`: não deu, e o arquivo continua com o nome antigo.
    static func rename(_ old: UUID, to new: UUID) -> Bool {
        let files = FileManager.default
        if files.fileExists(atPath: url(new).path) || !files.fileExists(atPath: url(old).path) { return true }
        return (try? files.moveItem(at: url(old), to: url(new))) != nil
    }

    /// Todas as cópias de uma vez ("Começar do zero"). A pasta nasce de novo no próximo `save`.
    static func deleteAll() {
        try? FileManager.default.removeItem(at: folder)
        PhotoLibrary.forgetAll()
    }
}

/// A separação das fotos por área (item 35; rodada 7a, item 54): o iPhone lê a foto, no aparelho, sem internet
/// e sem custo (decisões 36 e 48), e o LumeaCore decide (`PhotoAreaEngine`). O que se lê de cada foto:
/// - o texto escrito nela (`VNRecognizeTextRequest`, pt-BR e en-US): as frases de Pinterest;
/// - o vetor do SigLIP 2, se o modelo estiver no app (`SigLIPModel`); sem ele, o motor segue sem essa camada;
/// - a "impressão" da Vision (`VNGenerateImageFeaturePrintRequest`), para aprender com ela quando não há SigLIP;
/// - as etiquetas da Vision (`VNClassifyImageRequest`), a reserva.
/// Rodada 6b, item 47: a Vision que falha (erro, sem resultado) não vira "Sem área" calada; o app sabe que não
/// organizou e tenta de novo ao abrir.
enum PhotoClassifier {
    enum Outcome: Equatable {
        case area(LifeArea)
        /// A Vision respondeu, mas nenhum rótulo casou com a tabela: "Sem área ainda".
        case noMatch
        /// A Vision não rodou (erro, imagem ilegível): tentar de novo depois.
        case failed
    }

    /// O que o iPhone leu de uma foto (quem decide é o Core).
    struct Reading: Sendable {
        var labels: [VisionLabel] = []
        var text = ""
        var siglip: PhotoVector?
        var featurePrint: PhotoVector?
        /// Nenhuma leitura funcionou (imagem ilegível, Vision com erro).
        var failed = false

        /// O vetor que se guarda para aprender com ela: o do SigLIP, ou o da Vision.
        var vector: PhotoVector? { siglip ?? featurePrint }
    }

    struct VisionLabel: Sendable {
        var identifier: String
        var confidence: Float
    }

    /// As frases das áreas com os vetores e os limites (`areas_siglip.json`), se o arquivo e o modelo estiverem no app.
    static let areaVectors: AreaVectors? = {
        guard SigLIPModel.isAvailable else { return nil }
        let url = Bundle.main.url(forResource: "areas_siglip", withExtension: "json", subdirectory: "Classificador")
            ?? Bundle.main.url(forResource: "areas_siglip", withExtension: "json")
        guard let url, let data = try? Data(contentsOf: url) else { return nil }
        return AreaVectors(data: data)
    }()

    /// Lê a foto (fora da tela principal: chame dentro de `Task.detached`).
    static func read(_ image: CGImage) -> Reading {
        var reading = Reading()
        var worked = false
        let handler = VNImageRequestHandler(cgImage: image, options: [:])

        let labels = VNClassifyImageRequest()
        cpuOnlyInSimulator(labels)
        if (try? handler.perform([labels])) != nil, let results = labels.results, !results.isEmpty {
            worked = true
            reading.labels = results.filter { $0.confidence >= PhotoAreaSuggester.minimumLabelConfidence }
                .map { VisionLabel(identifier: $0.identifier, confidence: $0.confidence) }
        }

        let text = VNRecognizeTextRequest()
        text.recognitionLevel = .accurate
        text.recognitionLanguages = ["pt-BR", "en-US"]
        text.usesLanguageCorrection = true
        cpuOnlyInSimulator(text)
        if (try? handler.perform([text])) != nil {
            worked = true
            reading.text = (text.results ?? []).compactMap { $0.topCandidates(1).first?.string }.joined(separator: " ")
        }

        let print = VNGenerateImageFeaturePrintRequest()
        cpuOnlyInSimulator(print)
        if (try? handler.perform([print])) != nil, let observation = print.results?.first {
            worked = true
            reading.featurePrint = floats(observation).map { PhotoVector(kind: .featurePrint, values: $0) }
        }

        if let vector = SigLIPModel.vector(image) {
            worked = true
            reading.siglip = vector
        }
        reading.failed = !worked
        return reading
    }

    /// A foto já salva no app (Suas fotos), lida do arquivo em tamanho de classificação.
    static func read(savedPhoto id: UUID) -> Reading {
        guard let image = PhotoLibrary.thumbnail(url: UserPhotoFiles.url(id), maxPixel: 600) else {
            return Reading(failed: true)
        }
        return read(image)
    }

    /// O motor do Core com as camadas que o iPhone leu.
    static func classify(_ reading: Reading, examples: [LearnedExample], photoID: UUID? = nil) -> PhotoClassification {
        var verdicts: [LayerVerdict] = []
        if let text = PhotoTextAreas.bundled.verdict(for: reading.text) { verdicts.append(text) }
        if let vector = reading.vector,
           let learned = PhotoAreaMemory.verdict(for: vector, examples: examples, excluding: photoID) {
            verdicts.append(learned)
        }
        if let vector = reading.siglip, let siglip = areaVectors?.verdict(for: vector) { verdicts.append(siglip) }
        if !reading.labels.isEmpty {
            verdicts.append(PhotoAreaSuggester.verdict(reading.labels.map { (identifier: $0.identifier, confidence: $0.confidence) }))
        }
        return PhotoAreaEngine.combine(verdicts)
    }

    /// A sugestão de antes (só a área), para quem ainda usa.
    static func suggestArea(_ image: CGImage) -> LifeArea? {
        classify(read(image), examples: []).area
    }

    private static func cpuOnlyInSimulator(_ request: VNRequest) {
        #if targetEnvironment(simulator)
        // No simulador a Vision falha sem a CPU (sem o motor neural): nenhuma foto ganhava área nos testes.
        request.usesCPUOnly = true
        #endif
    }

    /// Os números da "impressão" da Vision.
    private static func floats(_ observation: VNFeaturePrintObservation) -> [Float]? {
        let count = observation.elementCount
        guard count > 0 else { return nil }
        switch observation.elementType {
        case .float:
            return observation.data.withUnsafeBytes { Array($0.bindMemory(to: Float.self).prefix(count)) }
        case .double:
            return observation.data.withUnsafeBytes { Array($0.bindMemory(to: Double.self).prefix(count)).map(Float.init) }
        default:
            return nil
        }
    }
}

/// O SigLIP 2 (Google, Apache 2.0) no iPhone, se o `SigLIPImagem.mlpackage` estiver no app (ele nasce no Mac,
/// pelo script `ferramentas/siglip/converter_coreml.py`). Carregado pelo caminho, sem a classe que o Xcode gera:
/// assim o app compila e funciona com e sem o modelo.
enum SigLIPModel {
    /// O modelo compilado no app (o Xcode gera o `.mlmodelc` a partir do `.mlpackage`, em Compile Sources).
    private static var url: URL? { Bundle.main.url(forResource: "SigLIPImagem", withExtension: "mlmodelc") }

    /// Carregado só na primeira foto lida, e ela é sempre lida fora da tela principal (`Task.detached`).
    private final class Box: @unchecked Sendable {
        let model: VNCoreMLModel?
        init() {
            guard let url = SigLIPModel.url else {
                model = nil
                return
            }
            let configuration = MLModelConfiguration()
            #if targetEnvironment(simulator)
            configuration.computeUnits = .cpuOnly
            #endif
            model = (try? MLModel(contentsOf: url, configuration: configuration)).flatMap { try? VNCoreMLModel(for: $0) }
        }
    }

    private static let box = Box()

    /// Só confere se o modelo está no app, sem carregá-lo (as Licenças perguntam isso na tela principal).
    static var isAvailable: Bool { url != nil }

    /// O vetor da foto (já normalizado pelo modelo; o Core normaliza de novo). `nil` sem o modelo ou com erro.
    static func vector(_ image: CGImage) -> PhotoVector? {
        guard let model = box.model else { return nil }
        let request = VNCoreMLRequest(model: model)
        // "entrada" do areas_siglip.json: esticada para 256×256, sem cortar; a normalização vem dentro do modelo.
        request.imageCropAndScaleOption = .scaleFill
        let handler = VNImageRequestHandler(cgImage: image, options: [:])
        guard (try? handler.perform([request])) != nil,
              let observation = request.results?.first as? VNCoreMLFeatureValueObservation,
              let array = observation.featureValue.multiArrayValue, array.count > 0 else { return nil }
        let values = (0..<array.count).map { array[$0].floatValue }
        return PhotoVector(kind: .siglip, values: values)
    }
}

/// Os vetores das fotos dela (para aprender com as escolhas, item 54.3), num arquivo do app, fora do pacote
/// de dados (o widget não precisa deles). Tudo no aparelho.
enum PhotoVectorStore {
    private static var url: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("VetoresDasFotos.json")
    }

    static func load() -> [UUID: PhotoVector] {
        guard let data = try? Data(contentsOf: url),
              let decoded = try? JSONDecoder().decode([String: PhotoVector].self, from: data) else { return [:] }
        var result: [UUID: PhotoVector] = [:]
        for (key, value) in decoded { if let id = UUID(uuidString: key) { result[id] = value } }
        return result
    }

    static func save(_ vectors: [UUID: PhotoVector]) {
        let plain = Dictionary(uniqueKeysWithValues: vectors.map { ($0.key.uuidString, $0.value) })
        guard let data = try? JSONEncoder().encode(plain) else { return }
        try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: url, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }

    static func deleteAll() { try? FileManager.default.removeItem(at: url) }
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
    /// O que o motor achou (rodada 7a, item 54): 2ª área, subtema, as 3 mais prováveis e a camada.
    var classification: PhotoClassification? = nil
    /// O vetor da foto, para aprender com ela se ela mudar a área.
    var vector: PhotoVector? = nil
    /// Ela mudou a área na conferência.
    var changedByHand = false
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
    /// As fotos destes murais chegaram agora (pela conta): a próxima gravação refaz as imagens deles.
    static func forget(_ boards: [Board]) {
        guard let folder = SharedStore.containerURL else { return }
        for board in boards {
            for small in [true, false] {
                try? FileManager.default.removeItem(at: folder.appendingPathComponent(SharedStore.boardImageName(board, small: small)))
            }
        }
    }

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
