@_exported import Extras
public struct UTType: Sendable, Hashable { public var identifier: String { "" }; public static let jpeg = UTType(), png = UTType(), image = UTType(), text = UTType(), plainText = UTType(), utf8PlainText = UTType(), data = UTType() }
