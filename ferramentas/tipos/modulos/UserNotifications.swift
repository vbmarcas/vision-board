@_exported import Extras
public enum UNAuthorizationStatus: Int, Sendable { case notDetermined, denied, authorized, provisional, ephemeral }
public struct UNAuthorizationOptions: OptionSet, Sendable { public let rawValue: UInt; public init(rawValue: UInt) { self.rawValue = rawValue }; public static let alert = Self(rawValue: 1), sound = Self(rawValue: 2), badge = Self(rawValue: 4) }
public struct UNNotificationPresentationOptions: OptionSet, Sendable { public let rawValue: UInt; public init(rawValue: UInt) { self.rawValue = rawValue }; public static let banner = Self(rawValue: 1), sound = Self(rawValue: 2), list = Self(rawValue: 4) }
public class UNNotificationSettings: @unchecked Sendable { public var authorizationStatus: UNAuthorizationStatus { .denied } }
public class UNNotificationSound: @unchecked Sendable { public static let `default` = UNNotificationSound() }
public class UNNotificationContent: NSObject, @unchecked Sendable { public internal(set) var userInfo: [AnyHashable: Any] = [:] }
public class UNMutableNotificationContent: NSObject, @unchecked Sendable { public var title = "", body = "", sound: UNNotificationSound? = nil, userInfo: [AnyHashable: Any] = [:] }
public class UNNotificationTrigger: @unchecked Sendable {}
public class UNCalendarNotificationTrigger: UNNotificationTrigger, @unchecked Sendable { public init(dateMatching: DateComponents, repeats: Bool) {} }
public class UNNotificationRequest: @unchecked Sendable { public init(identifier: String, content: UNMutableNotificationContent, trigger: UNNotificationTrigger?) {}; public var identifier: String { "" }; public var content: UNNotificationContent { UNNotificationContent() } }
public class UNNotification: @unchecked Sendable { public var request: UNNotificationRequest { fatalError() } }
public class UNNotificationResponse: @unchecked Sendable { public var notification: UNNotification { fatalError() } }
public protocol UNUserNotificationCenterDelegate: AnyObject {}
public class UNUserNotificationCenter: @unchecked Sendable {
    public class func current() -> UNUserNotificationCenter { fatalError() }
    public weak var delegate: UNUserNotificationCenterDelegate?
    public func notificationSettings() async -> UNNotificationSettings { fatalError() }
    public func requestAuthorization(options: UNAuthorizationOptions = []) async throws -> Bool { true }
    public func pendingNotificationRequests() async -> [UNNotificationRequest] { [] }
    public func removePendingNotificationRequests(withIdentifiers: [String]) {}
    public func add(_ r: UNNotificationRequest) async throws {}
}
