import XCTest
@testable import LumeaCore

/// Revisão da semana (rodada 4b, item 24): dia, semana revista, resumo por meta e ajustes.
final class WeeklyReviewTests: XCTestCase {
    private func day(_ y: Int, _ m: Int, _ d: Int) -> DayKey { DayKey(year: y, month: m, day: d)! }

    func testDiaDaSemana() {
        XCTAssertEqual(day(1970, 1, 1).weekday, 5, "quinta")
        XCTAssertEqual(day(2026, 12, 11).weekday, 6, "sexta")
        XCTAssertEqual(day(2026, 12, 13).weekday, 1, "domingo")
        XCTAssertEqual(day(2026, 12, 7).daysIntoWeek, 1, "segunda")
        XCTAssertEqual(day(2026, 12, 13).daysIntoWeek, 7, "domingo fecha a semana")
        XCTAssertEqual(day(1969, 12, 28).weekday, 1, "antes de 1970 também")
    }

    func testDiaPadraoEDiaEscolhido() {
        var settings = AppSettings()
        XCTAssertEqual(WeeklyReview.weekday(settings), 1, "sem escolha: domingo")
        settings.reviewWeekday = 6
        XCTAssertEqual(WeeklyReview.weekday(settings), 6)
        XCTAssertNil(AppSettings(reviewWeekday: 9).reviewWeekday, "dia fora de 1…7 é ignorado")
    }

    func testDadoAntigoSemOsCamposNovosAbre() throws {
        let old = #"{"aiConsent":false,"installationID":"00000000-0000-4000-8000-0000000000C1","onboardingDone":true,"iCloudSync":false}"#
        let settings = try JSONDecoder().decode(AppSettings.self, from: Data(old.utf8))
        XCTAssertNil(settings.reviewWeekday)
        XCTAssertNil(settings.lastReviewWeek)
        var changed = settings
        changed.reviewWeekday = 3
        let back = try JSONDecoder().decode(AppSettings.self, from: JSONEncoder().encode(changed))
        XCTAssertEqual(back.reviewWeekday, 3)
    }

    func testSemanaRevista() {
        XCTAssertEqual(WeeklyReview.reviewedDay(today: day(2026, 12, 11)), day(2026, 12, 11), "sexta: a semana atual")
        XCTAssertEqual(WeeklyReview.reviewedDay(today: day(2026, 12, 13)), day(2026, 12, 13), "domingo: a semana atual")
        XCTAssertEqual(WeeklyReview.reviewedDay(today: day(2026, 12, 14)), day(2026, 12, 13), "segunda: a que acabou")
        XCTAssertEqual(WeeklyReview.reviewedDay(today: day(2026, 12, 17)), day(2026, 12, 13), "quinta: a que acabou")
    }

    func testFeitaValeParaASemanaRevista() {
        var settings = AppSettings()
        XCTAssertFalse(WeeklyReview.isDone(settings, today: day(2026, 12, 13)))
        WeeklyReview.markDone(&settings, today: day(2026, 12, 13))
        XCTAssertTrue(WeeklyReview.isDone(settings, today: day(2026, 12, 13)))
        XCTAssertTrue(WeeklyReview.isDone(settings, today: day(2026, 12, 15)), "terça ainda olha a semana revista")
        XCTAssertFalse(WeeklyReview.isDone(settings, today: day(2026, 12, 18)), "sexta seguinte: semana nova")
    }

    func testResumoDaDemonstracao() throws {
        let snapshot = DemoContent.snapshot(language: .ptBR)
        let today = DemoContent.today
        let train = try XCTUnwrap(snapshot.goals.first { $0.id == DemoContent.trainGoalID })
        let week = WeeklyReview.week(of: train, today: today)
        XCTAssertEqual(week.habits.map(\.done), [2])
        XCTAssertEqual(week.habits.map(\.expected), [3])
        XCTAssertEqual(week.band, .medium)

        let meditate = try XCTUnwrap(snapshot.goals.first { $0.id == DemoContent.meditateGoalID })
        let calm = WeeklyReview.week(of: meditate, today: today)
        XCTAssertEqual(calm.habits.first?.done, 4, "segunda a quinta; sexta ainda não marcada")
        XCTAssertEqual(calm.habits.first?.expected, 5)

        let japan = try XCTUnwrap(snapshot.goals.first { $0.id == DemoContent.japanGoalID })
        let money = WeeklyReview.week(of: japan, today: today)
        XCTAssertNil(money.band, "só hábito mensal: sem faixa")
        XCTAssertTrue(money.adjustable.isEmpty, "o valor guardado por mês não entra nos ajustes")
    }

    func testFaixaPegaOHabitoMaisFraco() {
        let monday = day(2026, 12, 7)
        var walk = RecurringAction(title: "Caminhar", frequency: .weekly, timesPerPeriod: 3)
        for i in 0..<3 { _ = walk.markDone(on: monday.adding(days: i)) }
        let read = RecurringAction(title: "Ler", frequency: .daily)
        let goal = Goal(area: .personalGrowth, text: "Ler mais", priorityRank: 1,
                        plan: ActionPlan(recurringActions: [walk, read]))
        XCTAssertEqual(WeeklyReview.week(of: goal, today: day(2026, 12, 13)).band, .weak)
    }

    func testMotivoEscolhidoNaTela() throws {
        let library = try LibraryFolder.library
        let walk = RecurringAction(title: "Caminhar 30 minutos", frequency: .weekly, timesPerPeriod: 3)
        let goal = Goal(area: .healthAndBody, text: "Correr", priorityRank: 1, plan: ActionPlan(recurringActions: [walk]))
        let today = day(2026, 12, 13)
        let none = try XCTUnwrap(Personalization.review(goal: goal, motiveID: nil, today: today, language: .ptBR,
                                                        library: library))
        let time = try XCTUnwrap(Personalization.review(goal: goal, motiveID: "tempo", today: today, language: .ptBR,
                                                        library: library))
        XCTAssertEqual(none.adjustments, [.init(habit: "Caminhar 30 minutos", timesPerPeriod: 2)])
        XCTAssertEqual(time.adjustments, none.adjustments)
        XCTAssertTrue(time.suggestion.count > none.suggestion.count, "com motivo, a frase do motivo entra")
        for id in ReviewLibrary.motiveIDs {
            let r = try XCTUnwrap(Personalization.review(goal: goal, motiveID: id, today: today, language: .en,
                                                         library: library), id)
            XCTAssertFalse(r.suggestion.contains("{"), "\(id): \(r.suggestion)")
        }
        let week = WeeklyReview.week(of: goal, today: today)
        XCTAssertEqual(WeeklyReview.suggestedTimes(for: week.habits[0], in: none), 2)
    }

    func testAplicarAjustes() {
        var walk = RecurringAction(title: "Caminhar", frequency: .weekly, timesPerPeriod: 3)
        _ = walk.markDone(on: day(2026, 12, 8))
        var goal = Goal(area: .healthAndBody, text: "Correr", priorityRank: 1, plan: ActionPlan(recurringActions: [walk]))

        XCTAssertFalse(WeeklyReview.apply(.keep, habitID: walk.id, to: &goal))
        XCTAssertTrue(WeeklyReview.apply(.times(2), habitID: walk.id, to: &goal))
        XCTAssertEqual(goal.plan.recurringActions[0].timesPerPeriod, 2)
        XCTAssertFalse(WeeklyReview.apply(.times(0), habitID: walk.id, to: &goal), "nunca menos de 1")

        XCTAssertFalse(WeeklyReview.apply(.rename("   "), habitID: walk.id, to: &goal), "nome vazio não troca")
        XCTAssertTrue(WeeklyReview.apply(.rename("  Pedalar 20 min "), habitID: walk.id, to: &goal))
        XCTAssertEqual(goal.plan.recurringActions[0].title, "Pedalar 20 min")
        XCTAssertEqual(goal.plan.recurringActions[0].completions, [day(2026, 12, 8)], "as marcações continuam")
        XCTAssertFalse(WeeklyReview.apply(.times(4), habitID: UUID(), to: &goal), "hábito que não existe")
    }
}
