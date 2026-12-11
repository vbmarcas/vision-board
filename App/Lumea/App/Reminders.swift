import Foundation
import UserNotifications
import LumeaCore

/// Lembrete diário do ritual (item 17). O que dizer e quando vem do LumeaCore (`NotificationPlanner`);
/// aqui só se pede a permissão e se agenda. Nada sobre cobrança é agendado (a Apple avisa do teste grátis).
enum Reminders {
    static let prefix = "lumea."
    /// Aba que o toque abre (decisão 38): o mural do dia e o ritual abrem Murais; o foco do mês abre Metas.
    static let linkKey = "aba"

    static func link(for content: NotificationContent) -> String {
        switch content {
        case .dailyBoard, .generalInvite: AppLink.boardsHost
        case .monthlyFocusQuestion: AppLink.goalsHost
        }
    }

    static func status() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    /// Pede a permissão de verdade (depois da tela própria "Lembrete"). Recusa não trava nada.
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    /// Troca os lembretes dos próximos 7 dias pelos novos. Sem permissão, só apaga os antigos.
    static func reschedule(_ planned: [PlannedNotification], language: AILanguage) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        let status = await status()
        guard status == .authorized || status == .provisional || status == .ephemeral else { return }
        for item in planned {
            let content = UNMutableNotificationContent()
            content.title = language.pick(item.title)
            content.body = language.pick(item.body)
            content.sound = .default
            var info: [String: String] = [linkKey: link(for: item.content)]
            if case .area(let area) = item.visualizationTopic { info["area"] = area.rawValue }
            content.userInfo = info
            var when = DateComponents()
            when.year = item.day.year
            when.month = item.day.month
            when.day = item.day.day
            when.hour = item.time.hour
            when.minute = item.time.minute
            let trigger = UNCalendarNotificationTrigger(dateMatching: when, repeats: false)
            try? await center.add(UNNotificationRequest(identifier: item.id, content: content, trigger: trigger))
        }
    }
}
