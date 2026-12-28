@_exported import Extras
@_exported import UniformTypeIdentifiers
public struct IntentDescription { public init(_ s: LocalizedStringResource) {} }
public protocol IntentResult {}
public protocol ReturnsValue<Value>: IntentResult { associatedtype Value }
public struct _R<Value>: ReturnsValue {}
extension IntentResult { public static func result<V>(value: V) -> _R<V> where Self == _R<V> { .init() } }
public struct IntentFile { public init(data: Data, filename: String, type: UTType? = nil) {} }
public protocol AppIntent { associatedtype P: IntentResult; static var title: LocalizedStringResource { get }; init(); func perform() async throws -> P }
public protocol CustomLocalizedStringResourceConvertible { var localizedStringResource: LocalizedStringResource { get } }
public struct AppShortcutPhrase<I>: ExpressibleByStringInterpolation { public enum Token { case applicationName }
    public init(stringLiteral: String) {}; public init(stringInterpolation: StringInterpolation) {}
    public struct StringInterpolation: StringInterpolationProtocol { public init(literalCapacity: Int, interpolationCount: Int) {}; public mutating func appendLiteral(_ s: String) {}; public mutating func appendInterpolation(_ t: Token) {} } }
public struct AppShortcut { public init<I: AppIntent>(intent: I, phrases: [AppShortcutPhrase<I>], shortTitle: LocalizedStringResource, systemImageName: String) {} }
@resultBuilder public enum AppShortcutsBuilder { public static func buildBlock(_ s: AppShortcut...) -> [AppShortcut] { s } }
public protocol AppShortcutsProvider { @AppShortcutsBuilder static var appShortcuts: [AppShortcut] { get } }
