import SwiftUI
import WidgetKit
import LumeaCore

/// Tela de bloqueio, retângulo: apelido e progresso, e a afirmação.
struct LockRectangularView: View {
    let day: WidgetDay
    let language: AILanguage

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if let goal = day.focusGoal {
                Text(verbatim: "\(goal.shortName(language)) · \(GoalTexts.percent(goal, today: day.day))%")
                    .font(.headline)
                    .widgetAccentable()
            }
            if let text = day.affirmation {
                Text(verbatim: text).font(.caption).lineLimit(2)
            } else {
                Text("Mural do dia").font(.caption)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Tela de bloqueio, círculo: o progresso da meta do foco.
struct LockCircularView: View {
    let day: WidgetDay

    var body: some View {
        let value = day.focusGoal.flatMap { GoalTexts.progress($0, today: day.day) } ?? 0
        Gauge(value: value) {
            Image(systemName: "sun.max")
        } currentValueLabel: {
            Text(verbatim: "\(Int((value * 100).rounded()))")
        }
        .gaugeStyle(.accessoryCircularCapacity)
    }
}

/// Tela de bloqueio, linha acima do relógio.
struct LockInlineView: View {
    let day: WidgetDay
    let language: AILanguage

    var body: some View {
        if let goal = day.focusGoal {
            Text(verbatim: "\(goal.shortName(language)) · \(GoalTexts.percent(goal, today: day.day))%")
        } else {
            Text(verbatim: AppIdentity.name)
        }
    }
}
