import Foundation

/// Aviso de que o teste grátis acaba (rodada 4e; auditor-1, achado 3).
///
/// A tela de assinatura mostra "Dia 5 · Lembramos que o teste acaba". A promessa só aparece quando o aviso
/// vai ser agendado de verdade, e as duas coisas saem daqui:
/// - `willRemind(remindersAllowed:)`: a tela promete o aviso?
/// - `plan(...)`: o aviso que o app agenda (ou `nil`).
///
/// Regras:
/// - só com os lembretes permitidos pela pessoa (sem permissão, a tela troca a linha);
/// - só com a renovação ligada (desligada, não há cobrança para avisar);
/// - no dia 5 do teste (dia 1 = o dia em que ele começou), no 1º horário de lembrete dela;
/// - nunca no passado.
public enum TrialReminder {
    public static let trialDays = 7
    public static let reminderDay = 5
    /// Começo do identificador do aviso, para o app não tirar o que está agendado enquanto a loja não responde.
    public static let idPrefix = "lumea.teste."
    public static var daysLeft: Int { trialDays - reminderDay }

    /// A tela de assinatura promete o aviso só quando, começando o teste agora, ele seria agendado.
    public static func willRemind(remindersAllowed: Bool) -> Bool {
        remindersAllowed
    }

    public static func plan(
        trialStart: DayKey, willAutoRenew: Bool, remindersAllowed: Bool,
        today: DayKey, now: TimeOfDay, settings: NotificationSettings
    ) -> PlannedNotification? {
        guard willRemind(remindersAllowed: remindersAllowed), willAutoRenew else { return nil }
        let day = trialStart.adding(days: reminderDay - 1)
        let time = settings.effectiveTimes.first ?? NotificationSettings.defaultTime
        guard day > today || (day == today && time > now) else { return nil }
        return PlannedNotification(
            id: "\(idPrefix)\(day)", day: day, time: time, content: .trialEnding, visualizationTopic: nil,
            title: NotificationTexts.trialEndingTitle(daysLeft: daysLeft), body: NotificationTexts.trialEndingBody)
    }
}
