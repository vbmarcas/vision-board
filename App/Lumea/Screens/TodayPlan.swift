import SwiftUI
import LumeaCore

/// As ações de hoje para marcar, com a data no rótulo (decisão 38: ficam no topo de Metas).
struct TodayActionsSection: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // "HOJE · SEXTA, 11 DE DEZEMBRO" / "TODAY · FRIDAY, DECEMBER 11"
            Text(verbatim: String(localized: "Hoje") + " · " + Formats.weekdayDayMonth(model.today, model.language))
                .capsLabel(13.5)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, alignment: .leading)
            let rows = model.todayActions
            if rows.isEmpty {
                Text("Nada para hoje. Aproveite o dia.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 14)
            }
            ForEach(Array(rows.enumerated()), id: \.element.id) { i, row in
                CheckRow(title: row.title, subtitle: row.subtitle, isDone: row.isDone,
                         showsDivider: i < rows.count - 1) {
                    withAnimation(.easeOut(duration: 0.2)) { model.toggle(row) }
                }
            }
        }
    }
}

/// "Esta semana": Revisar a semana e Planejar algo novo, lado a lado.
struct WeekCards: View {
    @Environment(AppModel.self) private var model
    let onReview: () -> Void
    let onPlan: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            SectionTitle(title: "Esta semana")
            HStack(alignment: .top, spacing: 10) {
                card(icon: "arrow.clockwise", title: "Revisar a semana", detail: reviewDetail, action: onReview)
                    .accessibilityIdentifier("metas.revisar")
                card(icon: "plus", title: "Planejar algo novo", detail: String(localized: "meta ou ação"), action: onPlan)
                    .accessibilityIdentifier("metas.planejar")
            }
        }
    }

    /// "domingo · 3 min", ou "feita nesta semana".
    private var reviewDetail: String {
        if model.reviewDoneThisWeek { return String(localized: "feita nesta semana") }
        let day = Formats.weekdayName(model.reviewWeekday, model.language)
        return String(localized: "\(day) · \(WeeklyReview.minutes) min")
    }

    private func card(icon: String, title: LocalizedStringKey, detail: String,
                      action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Image(systemName: icon).font(.system(size: 15, weight: .medium)).foregroundStyle(Palette.accent)
                    .padding(.bottom, 2)
                Text(title).font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .fixedSize(horizontal: false, vertical: true)
                Text(verbatim: detail).font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 78, alignment: .topLeading)
            .card(16)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }
}
