import Foundation

/// Rodada 7a, item 54 (decisão 48): a separação das fotos dela por área, em camadas, tudo no iPhone e sem
/// custo. A primeira camada que tiver certeza decide:
/// 1. **texto** escrito na imagem (frases de Pinterest), por um dicionário de palavras por área e subtema;
/// 2. **o que ela já escolheu** à mão: foto nova muito parecida com uma que ela organizou segue a escolha dela
///    (os 5 vizinhos mais próximos);
/// 3. **SigLIP 2** (modelo que entende a imagem), comparando o vetor da foto com os vetores de frases de cada
///    área (`areas_siglip.json`, preparado pela sessão lumea-servidor-ia). Opcional: sem o modelo no app, a
///    camada só não vota;
/// 4. **as etiquetas da Vision** com a tabela (`PhotoAreaSuggester`), como reserva.
/// Sem certeza, a foto fica "Sem área ainda", com as 3 áreas mais prováveis guardadas para o "Organizar fotos".
///
/// O pedido listava o SigLIP antes do que ela escolheu. Aqui a escolha dela vem antes: se ela já disse que
/// uma xícara de café é Carreira, a próxima xícara quase igual segue isso, mesmo que o modelo pense em Saúde.
/// Só vale para foto muito parecida (semelhança alta), então não atropela o modelo nas outras.
///
/// O Core decide; o app só lê a imagem (Vision, Core ML) e entrega o texto, os vetores e as etiquetas.
public enum PhotoAreaEngine {
    /// Sobe quando o motor muda: as fotos já importadas passam de novo pelo motor (`AppSettings.photoEngineVersion`).
    /// 1 = só as etiquetas da Vision (rodada 6b); 2 = as camadas da rodada 7a; 3 = os assuntos da rodada 8b
    /// (academia, carro, bebê, cachorro...) e a área Estudos nas frases do SigLIP; 4 = as 12 áreas da rodada 10 e as
    /// frases acertadas pela tabela de cenas (estrada com paisagem é Viagens, notebook na mesa é Carreira...).
    public static let version = 4

    /// A ordem das camadas: a primeira com certeza decide.
    public static let order: [PhotoAreaLayer] = [.text, .learned, .siglip, .vision]

    /// O peso de cada camada nas "3 mais prováveis", quando nenhuma teve certeza.
    static func weight(_ layer: PhotoAreaLayer) -> Double {
        switch layer {
        case .text: 1.0
        case .learned: 1.2
        case .siglip: 1.0
        case .vision: 0.6
        case .manual: 0
        }
    }

    /// Junta as camadas. `verdicts` pode vir em qualquer ordem e sem as camadas que não rodaram.
    public static func combine(_ verdicts: [LayerVerdict]) -> PhotoClassification {
        let byLayer = Dictionary(verdicts.map { ($0.layer, $0) }, uniquingKeysWith: { a, _ in a })
        for layer in order {
            guard let verdict = byLayer[layer], let decision = verdict.decision else { continue }
            let sub = verdict.ranked.first?.subthemeID
                ?? verdicts.lazy.compactMap { v in v.ranked.first(where: { $0.area == decision.area })?.subthemeID }.first
            var likely = [decision.area]
            if let second = decision.secondary { likely.append(second) }
            for area in likelyAreas(verdicts) where !likely.contains(area) { likely.append(area) }
            return PhotoClassification(area: decision.area, secondaryArea: decision.secondary,
                                       subthemeID: sub.flatMap { ImageSubthemes.subtheme(id: $0)?.area == decision.area ? $0 : nil },
                                       layer: layer, likelyAreas: Array(likely.prefix(3)))
        }
        return PhotoClassification(area: nil, secondaryArea: nil, subthemeID: nil, layer: nil,
                                   likelyAreas: Array(likelyAreas(verdicts).prefix(3)))
    }

    /// As áreas mais prováveis somando as camadas (cada uma na escala da sua melhor nota).
    static func likelyAreas(_ verdicts: [LayerVerdict]) -> [LifeArea] {
        var total: [LifeArea: Double] = [:]
        for verdict in verdicts {
            guard let top = verdict.ranked.first?.score, top > 0 else { continue }
            for item in verdict.ranked where item.score > 0 {
                total[item.area, default: 0] += weight(verdict.layer) * item.score / top
            }
        }
        return LifeArea.allCases.filter { (total[$0] ?? 0) > 0 }
            .sorted { a, b in
                let ta = total[a] ?? 0, tb = total[b] ?? 0
                return ta != tb ? ta > tb : a.order < b.order
            }
    }
}

/// De onde veio a área de uma foto.
public enum PhotoAreaLayer: String, Codable, Sendable, CaseIterable {
    /// Texto na imagem.
    case text
    /// Parecida com uma foto que ela organizou.
    case learned
    /// Modelo SigLIP 2.
    case siglip
    /// Etiquetas da Vision (a reserva).
    case vision
    /// Ela escolheu.
    case manual
}

/// A nota de uma área numa camada.
public struct AreaScore: Sendable, Equatable {
    public var area: LifeArea
    public var score: Double
    public var subthemeID: String?

    public init(area: LifeArea, score: Double, subthemeID: String? = nil) {
        self.area = area
        self.score = score
        self.subthemeID = subthemeID
    }
}

/// O que uma camada acha de uma foto: as áreas da maior para a menor nota e a regra de aceitar dela.
public struct LayerVerdict: Sendable, Equatable {
    public var layer: PhotoAreaLayer
    /// Da maior para a menor nota; empate pela ordem das áreas.
    public var ranked: [AreaScore]
    /// Nota mínima da 1ª área.
    public var limit: Double
    /// Folga mínima da 1ª sobre a 2ª.
    public var margin: Double
    /// Duas áreas acima do limite e perto uma da outra: aceita as duas (principal e 2ª). Vale para os modelos
    /// de imagem (casal viajando); no texto e no que ela escolheu, empate é dúvida.
    public var acceptsCloseSecond: Bool

    public init(layer: PhotoAreaLayer, scores: [AreaScore], limit: Double, margin: Double, acceptsCloseSecond: Bool) {
        self.layer = layer
        self.ranked = scores.filter { $0.score > 0 }.sorted { a, b in
            a.score != b.score ? a.score > b.score : a.area.order < b.area.order
        }
        self.limit = limit
        self.margin = margin
        self.acceptsCloseSecond = acceptsCloseSecond
    }

    /// A decisão da camada, ou `nil` quando ela não tem certeza.
    /// - 1ª acima do limite e com folga sobre a 2ª: é a área; a 2ª fica como secundária se também passar do limite.
    /// - Sem folga: só com `acceptsCloseSecond` e as duas acima do limite (guarda as duas).
    public var decision: (area: LifeArea, secondary: LifeArea?)? {
        guard let first = ranked.first, first.score >= limit else { return nil }
        let second = ranked.dropFirst().first
        let gap = first.score - (second?.score ?? 0)
        let secondStrong = second.map { $0.score >= limit } ?? false
        if gap >= margin {
            return (first.area, acceptsCloseSecond && secondStrong ? second?.area : nil)
        }
        if acceptsCloseSecond && secondStrong { return (first.area, second?.area) }
        return nil
    }

    public static func == (lhs: LayerVerdict, rhs: LayerVerdict) -> Bool {
        lhs.layer == rhs.layer && lhs.ranked == rhs.ranked && lhs.limit == rhs.limit && lhs.margin == rhs.margin
            && lhs.acceptsCloseSecond == rhs.acceptsCloseSecond
    }
}

/// O resultado do motor para uma foto.
public struct PhotoClassification: Sendable, Equatable {
    /// `nil` = "Sem área ainda".
    public var area: LifeArea?
    public var secondaryArea: LifeArea?
    public var subthemeID: String?
    /// A camada que decidiu (`nil` quando nenhuma teve certeza).
    public var layer: PhotoAreaLayer?
    /// Até 3 áreas, da mais provável para a menos.
    public var likelyAreas: [LifeArea]

    public init(area: LifeArea?, secondaryArea: LifeArea?, subthemeID: String?, layer: PhotoAreaLayer?,
                likelyAreas: [LifeArea]) {
        self.area = area
        self.secondaryArea = secondaryArea
        self.subthemeID = subthemeID
        self.layer = layer
        self.likelyAreas = likelyAreas
    }
}

// MARK: - 1. Texto na imagem

/// O dicionário de palavras por área e subtema (PT-BR e EN, sem acento), para o texto que a Vision lê na imagem
/// (`VNRecognizeTextRequest`). Palavra terminada em `*` vale como começo de palavra ("invest*" pega investir,
/// investimento, investing). Expressão com espaço vale inteira ("financial freedom").
/// O dicionário fica em `PalavrasDasAreas.swift` (JSON), para o Redator revisar.
public struct PhotoTextAreas: Sendable {
    public struct Entry: Sendable, Equatable {
        public var area: LifeArea
        /// `nil`: palavra da área, sem subtema.
        public var subthemeID: String?
        public var keyword: String
        public var isPrefix: Bool
    }

    public var entries: [Entry]
    public var version: Int

    /// Mínimo de palavras na imagem para o texto valer (menos que isso costuma ser marca ou placa).
    public static let minimumWords = 4
    /// Mínimo de palavras do dicionário da área vencedora.
    public static let minimumHits = 1.0
    /// Folga mínima sobre a 2ª área (em palavras).
    public static let minimumGap = 1.0

    public static let bundled: PhotoTextAreas = PhotoTextAreas(json: PalavrasDasAreas.json) ?? PhotoTextAreas(entries: [], version: 0)

    public init(entries: [Entry], version: Int) {
        self.entries = entries
        self.version = version
    }

    /// Lê o JSON do dicionário. `nil` se o formato estiver errado.
    public init?(json: String) {
        struct File: Decodable {
            struct Area: Decodable {
                struct Sub: Decodable { var id: String; var pt: [String]?; var en: [String]? }
                var area: String
                var pt: [String]?
                var en: [String]?
                var subtemas: [Sub]?
            }
            var versao: Int
            var areas: [Area]
        }
        guard let file = try? JSONDecoder().decode(File.self, from: Data(json.utf8)) else { return nil }
        var entries: [Entry] = []
        func add(_ words: [String]?, _ area: LifeArea, _ sub: String?) {
            for raw in words ?? [] {
                let prefix = raw.hasSuffix("*")
                let word = PhotoTextAreas.normalize(prefix ? String(raw.dropLast()) : raw)
                guard !word.isEmpty else { continue }
                entries.append(Entry(area: area, subthemeID: sub, keyword: word, isPrefix: prefix))
            }
        }
        for item in file.areas {
            guard let area = LifeArea(rawValue: item.area) else { return nil }
            add(item.pt, area, nil)
            add(item.en, area, nil)
            for sub in item.subtemas ?? [] {
                guard ImageSubthemes.subtheme(id: sub.id)?.area == area else { return nil }
                add(sub.pt, area, sub.id)
                add(sub.en, area, sub.id)
            }
        }
        self.init(entries: entries, version: file.versao)
    }

    /// Minúsculo, sem acento, só letras e números separados por um espaço.
    public static func normalize(_ text: String) -> String {
        let folded = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil).lowercased()
        var out = ""
        var lastSpace = true
        for ch in folded.unicodeScalars {
            if CharacterSet.alphanumerics.contains(ch) {
                out.unicodeScalars.append(ch)
                lastSpace = false
            } else if !lastSpace {
                out.append(" ")
                lastSpace = true
            }
        }
        return out.trimmingCharacters(in: .whitespaces)
    }

    /// As palavras do dicionário que aparecem no texto.
    public func hits(in text: String) -> [Entry] {
        let clean = PhotoTextAreas.normalize(text)
        let words = clean.split(separator: " ").map(String.init)
        let padded = " " + clean + " "
        return entries.filter { entry in
            if entry.keyword.contains(" ") {
                return padded.contains(" " + entry.keyword + (entry.isPrefix ? "" : " "))
            }
            return entry.isPrefix ? words.contains { $0.hasPrefix(entry.keyword) } : words.contains(entry.keyword)
        }
    }

    /// A camada do texto. `nil` quando o texto tem menos de 4 palavras (não vota).
    public func verdict(for text: String) -> LayerVerdict? {
        let words = PhotoTextAreas.normalize(text).split(separator: " ")
        guard words.count >= PhotoTextAreas.minimumWords else { return nil }
        var areaHits: [LifeArea: Set<String>] = [:]
        var subHits: [String: Set<String>] = [:]
        for entry in hits(in: text) {
            areaHits[entry.area, default: []].insert(entry.keyword)
            if let sub = entry.subthemeID { subHits[sub, default: []].insert(entry.keyword) }
        }
        let scores = LifeArea.allCases.compactMap { area -> AreaScore? in
            guard let hits = areaHits[area], !hits.isEmpty else { return nil }
            let sub = ImageSubthemes.all.filter { $0.area == area && (subHits[$0.id]?.count ?? 0) > 0 }
                .max { (subHits[$0.id]?.count ?? 0) < (subHits[$1.id]?.count ?? 0) }?.id
            return AreaScore(area: area, score: Double(hits.count), subthemeID: sub)
        }
        return LayerVerdict(layer: .text, scores: scores, limit: PhotoTextAreas.minimumHits,
                            margin: PhotoTextAreas.minimumGap, acceptsCloseSecond: false)
    }
}

// MARK: - Vetores (SigLIP e o que ela escolheu)

/// De que modelo veio um vetor: só se comparam vetores do mesmo modelo.
public enum PhotoVectorKind: String, Codable, Sendable {
    /// SigLIP 2 (`SigLIPImagem.mlpackage`).
    case siglip
    /// A "impressão" da Vision (`VNGenerateImageFeaturePrintRequest`), quando o app não tem o SigLIP.
    case featurePrint
}

/// O vetor de uma foto.
public struct PhotoVector: Codable, Sendable, Equatable {
    public var kind: PhotoVectorKind
    public var values: [Float]

    public init(kind: PhotoVectorKind, values: [Float]) {
        self.kind = kind
        self.values = values
    }

    /// O mesmo vetor com tamanho 1 (para a semelhança ser o produto escalar).
    public var normalized: PhotoVector {
        let norm = values.reduce(Float(0)) { $0 + $1 * $1 }.squareRoot()
        guard norm > 0 else { return self }
        return PhotoVector(kind: kind, values: values.map { $0 / norm })
    }

    /// Semelhança do cosseno (−1 a 1). Vetores de modelos ou tamanhos diferentes: −1.
    public func similarity(to other: PhotoVector) -> Double {
        guard kind == other.kind, values.count == other.values.count, !values.isEmpty else { return -1 }
        var dot: Float = 0, na: Float = 0, nb: Float = 0
        for i in values.indices {
            dot += values[i] * other.values[i]
            na += values[i] * values[i]
            nb += other.values[i] * other.values[i]
        }
        guard na > 0, nb > 0 else { return -1 }
        return Double(dot / (na.squareRoot() * nb.squareRoot()))
    }
}

/// Uma frase de área (e às vezes de subtema) com o vetor dela no SigLIP 2.
public struct AreaPhrase: Sendable, Equatable {
    public var area: LifeArea
    public var subthemeID: String?
    public var vector: PhotoVector

    public init(area: LifeArea, subthemeID: String? = nil, vector: PhotoVector) {
        self.area = area
        self.subthemeID = subthemeID
        self.vector = vector
    }
}

/// Os vetores das frases de cada área e subtema e os limites calibrados, da sessão lumea-servidor-ia
/// (`App/Lumea/Resources/Classificador/areas_siglip.json`, feito por `ferramentas/siglip/calibrar.py`).
///
/// Formato (commit 703823b):
/// ```
/// { "versao": 1, "modelo": "google/siglip2-base-patch16-256", "dimensao": 768,
///   "entrada": { "largura": 256, "altura": 256, … },
///   "regra": { "tipo": "top3", … },
///   "limites": { "nota": 0.0625, "folga": 0.0025 },
///   "frases": [ { "area": "health_body", "subtema": "health_body.food" | null, "texto": "…", "vetor": [768 números] } ] }
/// ```
/// A regra (campo "regra" do arquivo):
/// - a nota de uma área é a média dos 3 maiores cossenos entre a foto e as frases dessa área;
/// - aceita a 1ª área se a nota for ≥ `limites.nota` **e** a folga sobre a 2ª for ≥ `limites.folga`; senão, sem área;
/// - o subtema é o da frase de maior cosseno, entre as frases da área escolhida que têm subtema.
/// Os números vêm do arquivo, nunca do código.
public struct AreaVectors: Sendable, Equatable {
    public var model: String
    public var dimension: Int
    /// `limites.nota`: a nota mínima da 1ª área.
    public var limit: Double
    /// `limites.folga`: a folga mínima da 1ª sobre a 2ª.
    public var margin: Double
    public var phrases: [AreaPhrase]
    /// Quantos maiores cossenos entram na média de cada área ("top3").
    public var topCount: Int

    public init(model: String, dimension: Int, limit: Double, margin: Double, phrases: [AreaPhrase], topCount: Int = 3) {
        self.model = model
        self.dimension = dimension
        self.limit = limit
        self.margin = margin
        self.phrases = phrases.map { AreaPhrase(area: $0.area, subthemeID: $0.subthemeID, vector: $0.vector.normalized) }
        self.topCount = max(1, topCount)
    }

    /// Um vetor por área (e por subtema), para os testes com vetores falsos.
    public init(model: String, dimension: Int, limit: Double, margin: Double,
                areas: [LifeArea: PhotoVector], subthemes: [String: PhotoVector] = [:]) {
        var list = LifeArea.allCases.compactMap { area in areas[area].map { AreaPhrase(area: area, vector: $0) } }
        for (id, vector) in subthemes.sorted(by: { $0.key < $1.key }) {
            guard let sub = ImageSubthemes.subtheme(id: id) else { continue }
            list.append(AreaPhrase(area: sub.area, subthemeID: id, vector: vector))
        }
        self.init(model: model, dimension: dimension, limit: limit, margin: margin, phrases: list)
    }

    /// Lê o arquivo. `nil` (o motor segue sem o SigLIP) se faltar área, se a dimensão não bater, se a regra
    /// for outra ou se o formato estiver errado.
    public init?(data: Data) {
        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        let limits = object["limites"] as? [String: Any] ?? object["limits"] as? [String: Any] ?? [:]
        func number(_ map: [String: Any], _ keys: String...) -> Double? {
            for key in keys { if let n = map[key] as? NSNumber { return n.doubleValue } }
            return nil
        }
        guard let limit = number(limits, "nota", "score") ?? number(object, "limite", "threshold"),
              let margin = number(limits, "folga", "margin") ?? number(object, "folga", "margin") else { return nil }
        // Só a regra "top3" (a única que o app sabe fazer); sem o campo, vale ela.
        let rule = (object["regra"] as? [String: Any])?["tipo"] as? String ?? "top3"
        guard rule.hasPrefix("top"), let k = Int(rule.dropFirst(3)), k > 0 else { return nil }
        guard let rows = (object["frases"] ?? object["phrases"]) as? [[String: Any]] else { return nil }
        let declared = number(object, "dimensao", "dimension").map(Int.init)
        var phrases: [AreaPhrase] = []
        for row in rows {
            guard let name = row["area"] as? String, let area = LifeArea(rawValue: name),
                  let values = (row["vetor"] ?? row["vector"]) as? [NSNumber], !values.isEmpty else { continue }
            let sub = (row["subtema"] ?? row["subtheme"]) as? String
            let subID = sub.flatMap { ImageSubthemes.subtheme(id: $0)?.area == area ? $0 : nil }
            phrases.append(AreaPhrase(area: area, subthemeID: subID, vector: PhotoVector(kind: .siglip, values: values.map(\.floatValue))))
        }
        let dimension = declared ?? phrases.first?.vector.values.count ?? 0
        guard dimension > 0, phrases.allSatisfy({ $0.vector.values.count == dimension }),
              Set(phrases.map(\.area)).isSuperset(of: Set(LifeArea.allCases).subtracting(LifeArea.withoutVectorYet))
        else { return nil }
        self.init(model: (object["modelo"] as? String) ?? (object["model"] as? String) ?? "",
                  dimension: dimension, limit: limit, margin: margin, phrases: phrases, topCount: k)
    }

    /// A camada do SigLIP para o vetor da foto. `nil` se o vetor for de outro modelo ou tamanho.
    public func verdict(for photo: PhotoVector) -> LayerVerdict? {
        guard photo.kind == .siglip, photo.values.count == dimension else { return nil }
        let v = photo.normalized.values
        var cosines: [LifeArea: [Double]] = [:]
        var bestSub: [LifeArea: (id: String, cos: Double)] = [:]
        for phrase in phrases {
            // Os dois vetores têm norma 1: o cosseno é o produto escalar.
            var dot: Float = 0
            for i in v.indices { dot += v[i] * phrase.vector.values[i] }
            let cos = Double(dot)
            cosines[phrase.area, default: []].append(cos)
            if let id = phrase.subthemeID, cos > (bestSub[phrase.area]?.cos ?? -2) { bestSub[phrase.area] = (id, cos) }
        }
        let scores = LifeArea.allCases.compactMap { area -> AreaScore? in
            guard let list = cosines[area], !list.isEmpty else { return nil }
            let top = list.sorted(by: >).prefix(topCount)
            return AreaScore(area: area, score: top.reduce(0, +) / Double(top.count), subthemeID: bestSub[area]?.id)
        }
        // A regra do arquivo: sem a folga, sem área (não guarda duas áreas, como faz a Vision).
        return LayerVerdict(layer: .siglip, scores: scores, limit: limit, margin: margin, acceptsCloseSecond: false)
    }
}

// MARK: - 2. O que ela escolheu

/// Uma foto que ela organizou à mão, com o vetor dela.
public struct LearnedExample: Sendable, Equatable {
    public var photoID: UUID
    public var area: LifeArea
    public var subthemeID: String?
    public var vector: PhotoVector

    public init(photoID: UUID, area: LifeArea, subthemeID: String? = nil, vector: PhotoVector) {
        self.photoID = photoID
        self.area = area
        self.subthemeID = subthemeID
        self.vector = vector
    }
}

/// Aprender com ela (item 54.3): foto nova muito parecida com as que ela organizou segue a escolha dela.
/// Tudo no aparelho: os vetores ficam num arquivo do app.
public enum PhotoAreaMemory {
    /// Os vizinhos mais próximos que votam.
    public static let neighbors = 5
    /// Fatia mínima dos votos para a área vencer (de 0 a 1).
    public static let minimumShare = 0.6
    /// Semelhança mínima de um vizinho para votar, por modelo. A da Vision é mais baixa porque os vetores
    /// dela ficam mais espalhados. Calibrar no Mac (ClassificadorTests).
    public static func minimumSimilarity(_ kind: PhotoVectorKind) -> Double {
        switch kind {
        case .siglip: 0.88
        case .featurePrint: 0.80
        }
    }

    /// Os exemplos: as fotos com área escolhida à mão e com vetor guardado.
    public static func examples(photos: [UserPhoto], vectors: [UUID: PhotoVector]) -> [LearnedExample] {
        photos.compactMap { photo in
            guard photo.isChosenByHand, let area = photo.area, let vector = vectors[photo.id] else { return nil }
            return LearnedExample(photoID: photo.id, area: area, subthemeID: photo.subthemeID, vector: vector)
        }
    }

    /// A camada do que ela escolheu. `nil` quando nenhum vizinho é parecido o bastante.
    public static func verdict(for vector: PhotoVector, examples: [LearnedExample], excluding photoID: UUID? = nil) -> LayerVerdict? {
        let close = examples
            .filter { $0.photoID != photoID && $0.vector.kind == vector.kind }
            .map { ($0, vector.similarity(to: $0.vector)) }
            .sorted { $0.1 > $1.1 }
            .prefix(neighbors)
            .filter { $0.1 >= minimumSimilarity(vector.kind) }
        guard !close.isEmpty else { return nil }
        let total = close.reduce(0) { $0 + $1.1 }
        var share: [LifeArea: Double] = [:]
        var subVotes: [LifeArea: [String: Double]] = [:]
        for (example, sim) in close {
            share[example.area, default: 0] += sim / total
            if let sub = example.subthemeID { subVotes[example.area, default: [:]][sub, default: 0] += sim }
        }
        let scores = share.map { area, value in
            AreaScore(area: area, score: value, subthemeID: subVotes[area]?.max { $0.value < $1.value }?.key)
        }
        return LayerVerdict(layer: .learned, scores: scores, limit: minimumShare, margin: 0.2, acceptsCloseSecond: false)
    }
}

// MARK: - 4. Etiquetas da Vision (reserva)

extension PhotoAreaSuggester {
    /// Folga mínima da área vencedora sobre a 2ª, na soma das confianças.
    public static let minimumAreaGap = 0.05

    /// A camada da Vision, com a tabela de rótulos (os limites de antes: rótulo 0,05 e área 0,15).
    public static func verdict(_ labels: [(identifier: String, confidence: Float)]) -> LayerVerdict {
        var areaScore: [LifeArea: Double] = [:]
        var subScore: [String: Double] = [:]
        for label in labels where label.confidence >= minimumLabelConfidence {
            guard let subID = table[normalize(label.identifier)], let sub = ImageSubthemes.subtheme(id: subID) else { continue }
            areaScore[sub.area, default: 0] += Double(label.confidence)
            subScore[subID, default: 0] += Double(label.confidence)
        }
        let scores = areaScore.map { area, score in
            AreaScore(area: area, score: score,
                      subthemeID: ImageSubthemes.all.filter { $0.area == area }.max { (subScore[$0.id] ?? 0) < (subScore[$1.id] ?? 0) }?.id)
        }
        return LayerVerdict(layer: .vision, scores: scores, limit: Double(minimumAreaScore), margin: minimumAreaGap,
                            acceptsCloseSecond: true)
    }
}

// MARK: - Reclassificar ao atualizar o app

extension PhotoAreaEngine {
    /// As fotos que passam pelo motor novo ao atualizar: todas, menos as que ela escolheu à mão.
    /// (As de antes da rodada 7a não guardavam quem deu a área: só mudam se o motor novo tiver certeza; ver `merge`.)
    public static func needsReclassifying(_ photo: UserPhoto) -> Bool { !photo.isChosenByHand }

    /// O resultado do motor novo numa foto que já existia.
    /// - Escolha dela: nunca muda.
    /// - Foto de antes da rodada 7a com área: só muda se o motor tiver certeza; sem certeza, fica a área de antes
    ///   (pode ter sido escolha dela) e as 3 mais prováveis ficam guardadas.
    /// - O resto: o que o motor disse.
    public static func merge(_ result: PhotoClassification, into photo: UserPhoto) -> UserPhoto {
        guard !photo.isChosenByHand else { return photo }
        var photo = photo
        if result.area == nil, photo.areaSource == nil, photo.area != nil {
            photo.likelyAreas = result.likelyAreas.isEmpty ? nil : result.likelyAreas
            return photo
        }
        photo.apply(result)
        return photo
    }
}
