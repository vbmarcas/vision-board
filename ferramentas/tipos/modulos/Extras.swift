// Só para conferir os tipos no Windows (ferramentas/tipos/conferir.py). Não entra no app.
// O que o Foundation da Apple tem e o do Windows não tem.
@_exported import Foundation

public struct LocalizedStringResource: ExpressibleByStringInterpolation, Sendable {
    public init(stringLiteral value: String) {}
}
extension String {
    public struct LocalizationValue: ExpressibleByStringInterpolation, Sendable {
        public init(stringLiteral value: String) {}
        public struct StringInterpolation: StringInterpolationProtocol {
            public init(literalCapacity: Int, interpolationCount: Int) {}
            public mutating func appendLiteral(_ literal: String) {}
            public mutating func appendInterpolation(_ value: String) {}
            public mutating func appendInterpolation<T: BinaryInteger>(_ value: T) {}
            public mutating func appendInterpolation<T: BinaryFloatingPoint>(_ value: T) {}
        }
        public init(stringInterpolation: StringInterpolation) {}
    }
    public init(localized key: LocalizationValue, table: String? = nil, bundle: Bundle? = nil, locale: Locale = .current, comment: StaticString? = nil) { self = "" }
    public init(localized resource: LocalizedStringResource) { self = "" }
}
// O NSPredicate com texto não existe no Windows: conferir.py troca `format:` por `texto:`.
extension NSPredicate { public convenience init(texto: String, _ args: Any...) { self.init(value: true) } }
extension FileManager {
    public func containerURL(forSecurityApplicationGroupIdentifier id: String) -> URL? { nil }
}
