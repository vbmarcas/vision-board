import XCTest
@testable import LumeaCore

/// Rodada 6b, item 50: a aba Metas em Hoje, Esta semana e Depois.
final class MetasOrganizadasTests: XCTestCase {
    private let today = DayKey(year: 2026, month: 12, day: 19)!

    private func goal(_ tasks: [OneTimeAction], habits: [RecurringAction] = [], marks: [Milestone] = []) -> Goal {
        Goal(area: .travel, text: "Japão", priorityRank: 1,
             plan: ActionPlan(oneTimeActions: tasks, recurringActions: habits, milestones: marks))
    }

    func testHojeTemOsHabitosEOsPassosAteHoje() {
        let late = OneTimeAction(title: "Atrasado", date: today.adding(days: -3))
        let now = OneTimeAction(title: "Hoje", date: today)
        let tomorrow = OneTimeAction(title: "Amanhã", date: today.adding(days: 1))
        let undated = OneTimeAction(title: "Sem data")
        let done = OneTimeAction(title: "Feito", date: today, isDone: true)
        let daily = RecurringAction(title: "Meditar", frequency: .daily)
        var weekly = RecurringAction(title: "Treinar", frequency: .weekly, timesPerPeriod: 1)
        weekly.markDone(on: today.adding(days: -1)) // sexta, a mesma semana do sábado 19/12
        let g = goal([late, now, tomorrow, undated, done], habits: [daily, weekly])
        let rows = GoalAgenda.today([g], today: today)
        XCTAssertEqual(rows.map(\.title), ["Meditar", "Atrasado", "Hoje", "Sem data"], "o hábito da semana já feito sai de Hoje")
        var doneToday = daily
        doneToday.markDone(on: today)
        XCTAssertEqual(GoalAgenda.today([goal([], habits: [doneToday])], today: today).map(\.isDone), [true],
                       "feito hoje fica, para desmarcar")
        XCTAssertTrue(rows.allSatisfy { $0.area == .travel })
    }

    func testEstaSemanaPorDiaSemHabitos() {
        let tasks = [OneTimeAction(title: "D1", date: today.adding(days: 1)),
                     OneTimeAction(title: "D3a", date: today.adding(days: 3)),
                     OneTimeAction(title: "D3b", date: today.adding(days: 3)),
                     OneTimeAction(title: "D7", date: today.adding(days: 7)),
                     OneTimeAction(title: "D8", date: today.adding(days: 8)),
                     OneTimeAction(title: "Hoje", date: today),
                     OneTimeAction(title: "Feito", date: today.adding(days: 2), isDone: true)]
        let g = goal(tasks, habits: [RecurringAction(title: "Meditar", frequency: .daily)])
        let week = GoalAgenda.week([g], today: today)
        XCTAssertEqual(week.map(\.day), [today.adding(days: 1), today.adding(days: 3), today.adding(days: 7)])
        XCTAssertEqual(week.map { $0.steps.map(\.title) }, [["D1"], ["D3a", "D3b"], ["D7"]])
        XCTAssertFalse(week.flatMap(\.steps).contains { $0.kind == .recurring }, "hábito fica em Hoje")
        XCTAssertFalse(week.flatMap(\.steps).contains { $0.title == "D8" }, "além de 7 dias fica só na meta")
    }

    /// Decisão 56 (troca a 47): o passo sem data aparece em Hoje um por dia, na ordem da meta; nunca em Esta semana.
    func testSemDataApareceUmPorDiaEmHoje() {
        let g = goal([OneTimeAction(title: "Sem data"), OneTimeAction(title: "Outro sem data"),
                      OneTimeAction(title: "Longe", date: today.adding(days: 40))],
                     habits: [RecurringAction(title: "Meditar", frequency: .daily)])
        XCTAssertEqual(GoalAgenda.today([g], today: today).map(\.title), ["Meditar", "Sem data"], "um só, e o 1º")
        XCTAssertTrue(GoalAgenda.week([g], today: today).isEmpty)
        XCTAssertTrue(GoalAgenda.stepCount(g) == (0, 3), "na meta, todos contam")
    }

    func testContagemEConcluida() {
        let open = goal([OneTimeAction(title: "A", isDone: true), OneTimeAction(title: "B")],
                        marks: [Milestone(title: "M", isReached: true)])
        XCTAssertTrue(GoalAgenda.stepCount(open) == (1, 2), "rodada 8a: os marcos não contam (o app não os mostra)")
        XCTAssertFalse(GoalAgenda.isConcluded(open))
        let finished = goal([OneTimeAction(title: "A", isDone: true)])
        XCTAssertTrue(GoalAgenda.isConcluded(finished))
        XCTAssertFalse(GoalAgenda.isConcluded(goal([])), "sem passos não é concluída")
        // Hábito com alvo que ainda não chegou: não concluída.
        let saving = RecurringAction(title: "Guardar", frequency: .monthly, amountPerOccurrence: 100, targetTotal: 1000)
        XCTAssertFalse(GoalAgenda.isConcluded(goal([OneTimeAction(title: "A", isDone: true)], habits: [saving])))
    }

    func testRotuloDoDia() {
        XCTAssertEqual(GoalAgenda.label(for: today.adding(days: 1), today: today), .tomorrow)
        XCTAssertEqual(GoalAgenda.label(for: today.adding(days: 4), today: today), .weekday(today.adding(days: 4)))
        XCTAssertEqual(GoalAgenda.label(for: today.adding(days: 7), today: today), .date(today.adding(days: 7)))
    }
}
