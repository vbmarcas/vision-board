import Foundation

/// Tipos de bloco de áudio, na ordem fixa da visualização (decisão 17).
public enum BlockKind: String, Codable, Sendable, CaseIterable {
    case opening
    case breathing
    case relaxation
    case scene
    case futureSelf = "future_self"
    case affirmations
    case mentalContrast = "mental_contrast"
    case gratitude
    case closing

    /// Relaxamento e eu do futuro entram conforme o tempo; os outros sempre entram.
    public var isOptional: Bool { self == .relaxation || self == .futureSelf }
}

/// Momento do dia da visualização.
public enum DayMoment: String, Codable, Sendable, CaseIterable {
    case morning
    case night
}

/// Assunto de um bloco: qualquer um ou um específico.
/// Salvo como texto: "any", "area:travel" ou "theme:sleep".
public enum BlockTopic: Sendable, Hashable, Codable {
    case any
    case specific(VisualizationTopic)

    public init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        if text == "any" { self = .any; return }
        guard let topic = VisualizationTopic(text: text) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Assunto de bloco desconhecido: \(text)"))
        }
        self = .specific(topic)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .any: try c.encode("any")
        case .specific(let t): try c.encode(t.description)
        }
    }
}

/// Um bloco gravado. Sem campo de fé: a linguagem é uma só, neutra e espiritualista (decisão 26).
public struct AudioBlock: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    public var kind: BlockKind
    public var topic: BlockTopic
    /// `nil` = serve para manhã e noite.
    public var moment: DayMoment?
    /// Código do idioma, ex.: "pt-BR", "en".
    public var language: String
    public var durationSeconds: Int
    /// Identificador do arquivo de áudio.
    public var fileID: String

    public init(id: String, kind: BlockKind, topic: BlockTopic, moment: DayMoment?, language: String,
                durationSeconds: Int, fileID: String) {
        self.id = id
        self.kind = kind
        self.topic = topic
        self.moment = moment
        self.language = language
        self.durationSeconds = durationSeconds
        self.fileID = fileID
    }
}

/// Catálogo de blocos, lido de JSON: `{"schemaVersion": 1, "blocks": [...]}`.
public struct BlockCatalog: Codable, Sendable, Equatable {
    public static let currentSchemaVersion = 1
    public var schemaVersion: Int
    public var blocks: [AudioBlock]

    public init(blocks: [AudioBlock]) {
        self.schemaVersion = BlockCatalog.currentSchemaVersion
        self.blocks = blocks
    }

    public enum LoadError: Error, Equatable {
        case unsupportedSchema(Int)
    }

    /// Lê o catálogo. Versão de esquema desconhecida é recusada; blocos com duração zero ou
    /// negativa são descartados (dado ruim nunca entra calado na visualização).
    public static func load(from data: Data) throws -> BlockCatalog {
        var catalog = try JSONDecoder().decode(BlockCatalog.self, from: data)
        guard catalog.schemaVersion == currentSchemaVersion else {
            throw LoadError.unsupportedSchema(catalog.schemaVersion)
        }
        catalog.blocks.removeAll { $0.durationSeconds <= 0 }
        return catalog
    }
}

/// Durações oferecidas (decisão 29).
public enum VisualizationLength: Int, Codable, Sendable, CaseIterable {
    case three = 3
    case seven = 7
    case twelve = 12

    public var seconds: Int { rawValue * 60 }
}

/// Gravação das afirmações na voz da pessoa. O identificador vem de fora (arquivo no aparelho).
public struct PersonalRecording: Codable, Sendable, Equatable {
    public var fileID: String
    public var durationSeconds: Int

    public init(fileID: String, durationSeconds: Int) {
        self.fileID = fileID
        self.durationSeconds = durationSeconds
    }
}

public struct VisualizationRequest: Sendable, Equatable {
    public var topic: VisualizationTopic
    public var length: VisualizationLength
    public var moment: DayMoment
    public var language: String
    public var day: DayKey
    public var personalAffirmations: PersonalRecording?

    public init(topic: VisualizationTopic, length: VisualizationLength, moment: DayMoment, language: String,
                day: DayKey, personalAffirmations: PersonalRecording? = nil) {
        self.topic = topic
        self.length = length
        self.moment = moment
        self.language = language
        self.day = day
        self.personalAffirmations = personalAffirmations
    }
}

/// Um item da sequência montada.
public struct PlannedBlock: Sendable, Equatable {
    public var kind: BlockKind
    /// `nil` quando é a gravação da pessoa.
    public var blockID: String?
    public var fileID: String
    public var durationSeconds: Int
    public var isPersonalRecording: Bool
}

/// Avisos da montagem (a tela decide se mostra).
public enum VisualizationWarning: Sendable, Equatable {
    /// Não há blocos no idioma pedido: usou o inglês.
    case languageFallback(requested: String, used: String)
    /// Não há cena da área ou do tema: usou a cena "qualquer".
    case sceneFallbackToAny
    /// Não existe nenhum bloco deste tipo: a visualização saiu sem ele.
    case missingKind(BlockKind)
    /// A duração pedida não cabe a até 10%: saiu a mais próxima possível.
    case durationAdjusted(requestedSeconds: Int, actualSeconds: Int)
    /// O catálogo não tem nenhum bloco utilizável.
    case emptyCatalog
}

public struct VisualizationPlan: Sendable, Equatable {
    public var blocks: [PlannedBlock]
    public var targetSeconds: Int
    public var warnings: [VisualizationWarning]

    public var totalSeconds: Int { blocks.reduce(0) { $0 + $1.durationSeconds } }
}

/// Monta a visualização juntando blocos (decisão 17, VISUALIZACOES_AUDIO_PLANO.md §3).
///
/// Regras:
/// - Ordem fixa: abertura → respiração → (relaxamento) → cena → (eu do futuro) → afirmações →
///   contraste mental → gratidão → retorno. Entre parênteses: entram conforme o tempo.
/// - Um bloco por tipo. Para cada tipo valem os blocos do assunto pedido; se não houver, os de
///   assunto "qualquer". Momento: os do momento pedido e os sem momento.
/// - Duração: sai a soma mais próxima da pedida (Gerente, rodada 2b). Se nem ela fica a até 10%,
///   sai com aviso.
/// - Variação: entre as combinações que dão essa soma, o sorteio usa a semente do dia (como o mural).
/// - Gravação da pessoa: entra no lugar das afirmações prontas.
/// - Idioma sem blocos: usa o inglês.
public enum VisualizationAssembler {
    public static let fallbackLanguage = "en"
    public static let tolerance = 0.10
    private static let order: [BlockKind] = [
        .opening, .breathing, .relaxation, .scene, .futureSelf, .affirmations, .mentalContrast, .gratitude, .closing,
    ]

    private struct Option {
        var planned: PlannedBlock?   // nil = pular (tipo opcional)
        var seconds: Int { planned?.durationSeconds ?? 0 }
    }

    public static func assemble(_ request: VisualizationRequest, catalog: BlockCatalog) -> VisualizationPlan {
        let target = request.length.seconds
        var warnings: [VisualizationWarning] = []

        // 1. Idioma.
        var language = request.language
        var blocks = catalog.blocks.filter { $0.language == language }
        if blocks.isEmpty, language != fallbackLanguage {
            language = fallbackLanguage
            blocks = catalog.blocks.filter { $0.language == language }
            warnings.append(.languageFallback(requested: request.language, used: language))
        }
        guard !blocks.isEmpty else {
            return VisualizationPlan(blocks: [], targetSeconds: target, warnings: warnings + [.emptyCatalog])
        }

        // 2. Opções de cada tipo, na ordem fixa.
        let momentOK = blocks.filter { $0.moment == nil || $0.moment == request.moment }
        var optionsByKind: [[Option]] = []
        for kind in order {
            var options: [Option] = []
            if kind == .affirmations, let rec = request.personalAffirmations {
                options = [Option(planned: PlannedBlock(kind: kind, blockID: nil, fileID: rec.fileID,
                                                        durationSeconds: rec.durationSeconds, isPersonalRecording: true))]
            } else {
                let ofKind = momentOK.filter { $0.kind == kind }.sorted { $0.id < $1.id }
                let specific = ofKind.filter { $0.topic == .specific(request.topic) }
                let chosen = specific.isEmpty ? ofKind.filter { $0.topic == .any } : specific
                if kind == .scene, specific.isEmpty, !chosen.isEmpty { warnings.append(.sceneFallbackToAny) }
                if chosen.isEmpty && !kind.isOptional { warnings.append(.missingKind(kind)) }
                options = chosen.map {
                    Option(planned: PlannedBlock(kind: kind, blockID: $0.id, fileID: $0.fileID,
                                                 durationSeconds: $0.durationSeconds, isPersonalRecording: false))
                }
            }
            if kind.isOptional || options.isEmpty { options.append(Option(planned: nil)) }
            optionsByKind.append(options)
        }

        // 3. Somas possíveis depois de cada tipo (programação dinâmica).
        var reachable: [Set<Int>] = [[0]]
        for options in optionsByKind {
            var next = Set<Int>()
            for s in reachable.last! { for o in options { next.insert(s + o.seconds) } }
            reachable.append(next)
        }
        let finals = reachable.last!
        let low = Int((Double(target) * (1 - tolerance)).rounded(.up))
        let high = Int((Double(target) * (1 + tolerance)).rounded(.down))
        var rng = SeededRandom(seed: StableHash.fnv1a(
            "lumea.visualizacao.\(request.day.dayNumber).\(request.topic).\(request.length.rawValue).\(request.moment.rawValue).\(request.language)"))

        // A soma mais próxima da duração pedida (empate: a menor). A variação entre os dias vem só
        // das combinações de blocos que dão essa mesma soma.
        let total = finals.min { a, b in
            let da = abs(a - target), db = abs(b - target)
            return da != db ? da < db : a < b
        }!
        if total < low || total > high {
            warnings.append(.durationAdjusted(requestedSeconds: target, actualSeconds: total))
        }

        // 4. Volta do último tipo ao primeiro, sorteando entre as opções que levam à soma escolhida.
        var remaining = total
        var picked: [PlannedBlock] = []
        for i in stride(from: optionsByKind.count - 1, through: 0, by: -1) {
            let valid = optionsByKind[i].filter { remaining - $0.seconds >= 0 && reachable[i].contains(remaining - $0.seconds) }
            let option = valid[Int(rng.next() % UInt64(valid.count))]
            if let planned = option.planned { picked.append(planned) }
            remaining -= option.seconds
        }
        return VisualizationPlan(blocks: picked.reversed(), targetSeconds: target, warnings: warnings)
    }
}
