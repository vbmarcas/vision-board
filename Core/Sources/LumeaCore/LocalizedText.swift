import Foundation

/// Texto nas duas línguas do lançamento (decisão 29: português e inglês).
public struct LocalizedText: Codable, Sendable, Equatable, Hashable {
    public var ptBR: String
    public var en: String

    public init(ptBR: String, en: String) {
        self.ptBR = ptBR
        self.en = en
    }
}
