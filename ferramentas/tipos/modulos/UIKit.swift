@_exported import Extras
public typealias CFData = NSData
public typealias CFDictionary = NSDictionary
public typealias CFURL = NSURL
public typealias CFString = NSString
public final class CGImage: @unchecked Sendable { public var width: Int { 0 }; public var height: Int { 0 }; public var bytesPerRow: Int { 0 } }
public struct Selector { public init(_ s: String) {} }
public struct UIEdgeInsets { public var top = 0.0, left = 0.0, bottom = 0.0, right = 0.0 }
@preconcurrency @MainActor open class UIResponder: NSObject { public override nonisolated init() {} ; open func resignFirstResponder() -> Bool { true } }
public class UIColor: @unchecked Sendable { public init() {} }
public class UIImage: @unchecked Sendable {
    public enum RenderingMode: Int, Sendable { case automatic, alwaysOriginal, alwaysTemplate }
    public init() {}
    public init(cgImage: CGImage) {}
    public init?(systemName name: String) {}
    public func withTintColor(_ color: UIColor, renderingMode: RenderingMode) -> UIImage { self }
    public init?(data: Data) {}
    public init?(contentsOfFile path: String) {}
    public var size: CGSize { .zero }
    public var cgImage: CGImage? { nil }
    public func jpegData(compressionQuality: CGFloat) -> Data? { nil }
    public func pngData() -> Data? { nil }
}
public struct UIBackgroundTaskIdentifier: Equatable, Sendable { public static let invalid = UIBackgroundTaskIdentifier() }
@preconcurrency @MainActor public class UIScreen: NSObject { public nonisolated override init() {}; public var bounds: CGRect { .zero }; public var scale: CGFloat { 1 } }
@preconcurrency @MainActor public class UIViewController: UIResponder { public var presentedViewController: UIViewController? { nil } }
@preconcurrency @MainActor public class UIWindow: UIResponder { public var safeAreaInsets: UIEdgeInsets { .init() }; public var rootViewController: UIViewController? { nil } }
@preconcurrency @MainActor public class UIScene: UIResponder {}
@preconcurrency @MainActor public class UIWindowScene: UIScene { public var windows: [UIWindow] { [] }; public var keyWindow: UIWindow? { nil }; public var screen: UIScreen { UIScreen() } }
@preconcurrency @MainActor public final class UIApplication: UIResponder {
    public struct LaunchOptionsKey: Hashable, Sendable {}
    public class var shared: UIApplication { UIApplication() }
    public nonisolated static let openSettingsURLString = ""
    public nonisolated static let openNotificationSettingsURLString = ""
    public var connectedScenes: Set<UIScene> { [] }
    public func beginBackgroundTask(withName: String?, expirationHandler: (@MainActor @Sendable () -> Void)? = nil) -> UIBackgroundTaskIdentifier { .invalid }
    public func endBackgroundTask(_ id: UIBackgroundTaskIdentifier) {}
    @discardableResult public func sendAction(_ action: Selector, to: Any?, from: Any?, for event: Any?) -> Bool { true }
}
@preconcurrency @MainActor public protocol UIApplicationDelegate: NSObjectProtocol {}
@preconcurrency @MainActor public class UINotificationFeedbackGenerator { public init() {}; public enum FeedbackType { case success, warning, error }; public func notificationOccurred(_ t: FeedbackType) {} }
@preconcurrency @MainActor public class UIImpactFeedbackGenerator { public enum FeedbackStyle { case light, medium, heavy, soft, rigid }; public init(style: FeedbackStyle) {}; public func impactOccurred() {}; public func impactOccurred(intensity: CGFloat) {}; public func prepare() {} }
@preconcurrency @MainActor public class UISelectionFeedbackGenerator { public init() {}; public func selectionChanged() {} }
@preconcurrency @MainActor public enum UIAccessibility { public static var isVoiceOverRunning: Bool { false } }
