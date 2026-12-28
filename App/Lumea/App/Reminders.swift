import Foundation
import UserNotifications
import LumeaCore

/// Lembrete diário do ritual (item 17) e o aviso do fim do teste grátis (rodada 4e). O que dizer e quando vem
/// do LumeaCore (`NotificationPlanner` e `TrialReminder`); aqui só se pede a permissão e se agenda.
/// O aviso do teste só existe com os lembretes permitidos e a renovação ligada (a tela de assinatura promete
/// o aviso pela mesma regra, `TrialReminder.willRemind`).
enum Reminders {
    static let prefix = "lumea."
    /// Aba que o toque abre (decisão 56): o mural do dia, o foco do mês e a revisão da semana abrem Hoje, onde estão os três; o fim
    /// do teste abre Você (onde está a assinatura).
    static let linkKey = "aba"

    static func link(for content: NotificationContent) -> String {
        switch content {
        case .dailySteps, .dailyBoard, .generalInvite, .monthlyFocusQuestion, .weeklyReview: AppLink.todayHost
        case .trialEnding: AppLink.youHost
        }
    }

    static func status() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    /// Pede a permissão de verdade (depois da tela própria "Lembrete"). Recusa não trava nada.
    /// Só aviso e som: o app não usa o número no ícone (auditor-1, achado 10).
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])) ?? false
    }

    /// Troca os lembretes dos próximos 7 dias pelos novos. Sem permissão, só apaga os antigos.
    /// - `keepsTrialNotice`: não se sabe ainda se ela está no teste grátis. O aviso prometido na compra não sai.
    static func reschedule(_ planned: [PlannedNotification], language: AILanguage, keepsTrialNotice: Bool) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { id in
            id.hasPrefix(prefix) && !(keepsTrialNotice && id.hasPrefix(TrialReminder.idPrefix))
        }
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
