import UIKit
import UserNotifications

/// Toque numa notificação: abre a aba que ela leva (`Reminders.linkKey`).
/// O delegado entra no início do app (AppDelegate), antes de a notificação que abriu o app chegar.
final class NotificationRouter: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    static let shared = NotificationRouter()

    /// Quem recebe a aba (o app liga ao abrir). Antes disso, ela espera em `pending`.
    @MainActor var onTab: ((AppTab) -> Void)? {
        didSet {
            if let tab = pending, let onTab { pending = nil; onTab(tab) }
        }
    }
    @MainActor private var pending: AppTab?

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        let name = response.notification.request.content.userInfo[Reminders.linkKey] as? String
        await MainActor.run {
            guard let name, let tab = AppTab(linkName: name) else { return }
            if let onTab { onTab(tab) } else { pending = tab }
        }
    }

    /// Com o app aberto, a notificação não aparece (como antes, sem delegado).
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        []
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        UNUserNotificationCenter.current().delegate = NotificationRouter.shared
        return true
    }
}
