import Foundation

/// Temas gerais da aba Ouvir, que não dependem de meta.
/// O `rawValue` é identidade (fica salvo e no catálogo de blocos): nunca renomear.
public enum GeneralTheme: String, Codable, Sendable, CaseIterable {
    case anxiety
    case personalPower = "personal_power"
    case gratitude
    case sleep
    case confidence
    case prosperity

    public var name: LocalizedText {
        switch self {
        case .anxiety: LocalizedText(ptBR: "Ansiedade", en: "Anxiety")
        case .personalPower: LocalizedText(ptBR: "Poder pessoal", en: "Personal power")
        case .gratitude: LocalizedText(ptBR: "Gratidão", en: "Gratitude")
        case .sleep: LocalizedText(ptBR: "Sono", en: "Sleep")
        case .confidence: LocalizedText(ptBR: "Confiança", en: "Confidence")
        case .prosperity: LocalizedText(ptBR: "Prosperidade", en: "Prosperity")
        }
    }
}

/// Assunto de uma visualização: uma área da vida (das metas) ou um tema geral.
///
/// Salvo como texto: "area:travel" ou "theme:sleep".
public enum VisualizationTopic: Sendable, Hashable, Codable, CustomStringConvertible {
    case area(LifeArea)
    case theme(GeneralTheme)

    public var description: String {
        switch self {
        case .area(let a): "area:\(a.rawValue)"
        case .theme(let t): "theme:\(t.rawValue)"
        }
    }

    public init?(text: String) {
        let parts = text.split(separator: ":", maxSplits: 1).map(String.init)
        guard parts.count == 2 else { return nil }
        switch parts[0] {
        case "area": guard let a = LifeArea(rawValue: parts[1]) else { return nil }; self = .area(a)
        case "theme": guard let t = GeneralTheme(rawValue: parts[1]) else { return nil }; self = .theme(t)
        default: return nil
        }
    }

    public init(from decoder: Decoder) throws {
        let text = try decoder.singleValueContainer().decode(String.self)
        guard let topic = VisualizationTopic(text: text) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath,
                                                    debugDescription: "Assunto desconhecido: \(text)"))
        }
        self = topic
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        try c.encode(description)
    }
}
