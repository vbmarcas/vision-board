import XCTest
@testable import LumeaCore

/// Aviso do fim do teste grátis (rodada 4e; auditor-1, achado 3).
final class TrialReminderTests: XCTestCase {
    private let start = DayKey(year: 2026, month: 12, day: 12)!
    private let nine = TimeOfDay(hour: 9, minute: 0)!

    private func plan(allowed: Bool = true, renew: Bool = true, today: DayKey? = nil, now: TimeOfDay? = nil,
                      settings: NotificationSettings = .default) -> PlannedNotification? {
        TrialReminder.plan(trialStart: start, willAutoRenew: renew, remindersAllowed: allowed,
                           today: today ?? start, now: now ?? nine, settings: settings)
    }

    /// A tela de assinatura nunca promete aviso sem agendamento (e nunca agenda sem prometer).
    func testATelaSoPrometeOAvisoQuandoEleEAgendado() {
        for allowed in [true, false] {
            for settings in [NotificationSettings.default, NotificationSettings(times: []),
                             NotificationSettings(times: [TimeOfDay(hour: 23, minute: 0)!])] {
                let promised = TrialReminder.willRemind(remindersAllowed: allowed)
                let scheduled = plan(allowed: allowed, settings: settings) != nil
                XCTAssertEqual(promised, scheduled, "lembretes \(allowed), horários \(settings.times)")
            }
        }
    }

    func testDia5NoHorarioDoLembrete() {
        let reminder = plan(settings: NotificationSettings(times: [TimeOfDay(hour: 7, minute: 30)!]))
        XCTAssertEqual(reminder?.day, DayKey(year: 2026, month: 12, day: 16)!)
        XCTAssertEqual(reminder?.time, TimeOfDay(hour: 7, minute: 30))
        XCTAssertEqual(reminder?.content, .trialEnding)
        XCTAssertEqual(reminder?.id, "lumea.teste.2026-12-16")
        XCTAssertTrue(reminder?.id.hasPrefix("lumea.") ?? false, "o app troca todos os lembretes lumea.* de uma vez")
        XCTAssertEqual(TrialReminder.daysLeft, 2)
    }

    func testSemHorarioOuSoNoSilencioUsaOPadrao() {
        XCTAssertEqual(plan(settings: NotificationSettings(times: []))?.time, NotificationSettings.defaultTime)
        XCTAssertEqual(plan(settings: NotificationSettings(times: [TimeOfDay(hour: 23, minute: 0)!]))?.time,
                       NotificationSettings.defaultTime)
    }

    func testSemPermissaoOuSemRenovacaoNaoAgenda() {
        XCTAssertNil(plan(allowed: false))
        XCTAssertNil(plan(renew: false), "renovação desligada: não há cobrança para avisar")
    }

    func testNuncaNoPassado() {
        let day5 = start.adding(days: 4)
        XCTAssertNotNil(plan(today: day5, now: TimeOfDay(hour: 7, minute: 59)))
        XCTAssertNil(plan(today: day5, now: TimeOfDay(hour: 8, minute: 0)))
        XCTAssertNil(plan(today: start.adding(days: 5)))
    }

    func testTextosEmPortuguesEInglesSemPressao() {
        let texts = [NotificationTexts.trialEndingTitle(daysLeft: 2), NotificationTexts.trialEndingBody]
        for text in texts {
            XCTAssertFalse(text.ptBR.isEmpty)
            XCTAssertFalse(text.en.isEmpty)
            XCTAssertNotEqual(text.ptBR, text.en)
            XCTAssertFalse(text.ptBR.contains("?") || text.en.contains("?"), "sem pergunta na tela")
            XCTAssertFalse(text.ptBR.contains("!") || text.en.contains("!"), "sem pressão")
        }
        XCTAssertTrue(NotificationTexts.trialEndingTitle(daysLeft: 2).ptBR.contains("2 dias"))
    }
}
