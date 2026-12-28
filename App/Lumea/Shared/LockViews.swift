import SwiftUI
import WidgetKit
import LumeaCore

/// As telas do widget da tela de bloqueio. Ficam em Shared (rodada 4f) para o app desenhar a mesma prévia
/// das fotos 21-widgets-bloqueio, como o WidgetViews.swift faz na tela inicial.
///
/// Widget discreto (decisão 41; auditor-1, achado 9): com o iPhone bloqueado, o iOS esconde o que tem
/// `.privacySensitive()`: o apelido, o texto da meta e a afirmação. Fica só o que não identifica a pessoa.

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
                    .privacySensitive()
            }
            if let text = day.affirmation {
                Text(verbatim: text).font(.caption).lineLimit(2)
                    .privacySensitive()
            } else {
                Text("Mural do dia").font(.caption)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Tela de bloqueio, círculo: o progresso da meta do foco (só o número, sem o nome: fica à mostra).
struct LockCircularView: View {
    let day: WidgetDay

    var body: some View {
        let percent = day.focusGoal.map { GoalTexts.percent($0, today: day.day) } ?? 0
        Gauge(value: Double(percent) / 100) {
            Image(systemName: "sun.max")
        } currentValueLabel: {
            Text(verbatim: "\(percent)")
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
                .privacySensitive()
        } else {
            Text(verbatim: AppIdentity.name)
        }
    }
}
