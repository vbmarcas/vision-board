import SwiftUI
import LumeaCore

/// A aba Metas organizada (rodada 6b, item 50, desenho do Gerente): seções que abrem e fecham.
/// Hoje (aberta), Esta semana (aberta), Suas metas (fechada) e Concluídas (fechada, só se existir).
/// O app lembra o que ela deixou aberto. As regras de cada seção estão no Core (`GoalAgenda`).
/// Textos: seção 7 do AJUSTES_FOTOS_E_MURAIS.md.
struct GoalSections: View {
    @Environment(AppModel.self) private var model
    let onOpen: (Goal) -> Void
    let onNewGoal: () -> Void

    @AppStorage("metas.secao.hoje") private var todayOpen = true
    @AppStorage("metas.secao.semana") private var weekOpen = true
    @AppStorage("metas.secao.metas") private var goalsOpen = false
    @AppStorage("metas.secao.concluidas") private var doneOpen = false
    @State private var weekAll = false

    var body: some View {
        let goals = model.goals
        let concluded = goals.filter(GoalAgenda.isConcluded)
        let active = goals.filter { !GoalAgenda.isConcluded($0) }
        let today = GoalAgenda.today(active, today: model.today)
        let week = GoalAgenda.week(active, today: model.today)
        VStack(alignment: .leading, spacing: 14) {
            section(open: $todayOpen, id: "hoje", title: todayTitle(today.filter { !$0.isDone }.count)) {
                todayList(today)
            }
            section(open: $weekOpen, id: "semana", title: weekTitle(week.reduce(0) { $0 + $1.steps.count })) {
                weekList(week)
            }
            section(open: $goalsOpen, id: "metas", title: goalsTitle(active.count)) {
                goalList(active)
            }
            if !concluded.isEmpty {
                section(open: $doneOpen, id: "concluidas", title: doneTitle(concluded.count)) {
                    goalList(concluded)
                }
            }
        }
    }

    // MARK: Seção

    private func section<Content: View>(open: Binding<Bool>, id: String, title: Text,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { open.wrappedValue.toggle() }
            } label: {
                HStack {
                    title.capsLabel(13.5).lineLimit(1).minimumScaleFactor(0.8)
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .regular)).foregroundStyle(Palette.muted)
                        .rotationEffect(.degrees(open.wrappedValue ? 0 : -90))
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("metas.secao." + id)
            .accessibilityValue(open.wrappedValue ? Text("Aberta") : Text("Fechada"))
            if open.wrappedValue { content() }
        }
    }

    // MARK: Hoje

    @ViewBuilder
    private func todayList(_ rows: [GoalAgenda.Step]) -> some View {
        if rows.isEmpty {
            emptyLine(Text("Nada para hoje. Aproveite o dia."))
        } else {
            VStack(spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.element.id) { i, row in
                    stepRow(row, showsDivider: i < rows.count - 1) {
                        withAnimation(.easeOut(duration: 0.2)) { model.toggle(step: row) }
                    }
                }
            }
            if rows.allSatisfy(\.isDone) { emptyLine(Text("Tudo feito por hoje.")) }
        }
    }

    // MARK: Esta semana

    @ViewBuilder
    private func weekList(_ days: [GoalAgenda.Day]) -> some View {
        if days.isEmpty {
            emptyLine(Text("Nenhum passo marcado para os próximos dias."))
        } else {
            let total = days.reduce(0) { $0 + $1.steps.count }
            let shown = weekAll ? days : limit(days, to: 5)
            VStack(alignment: .leading, spacing: 4) {
                ForEach(shown, id: \.day) { day in
                    Text(verbatim: dayLabel(day.day)).font(Typo.sans(12, .semibold)).foregroundStyle(Palette.muted)
                        .padding(.top, 6)
                    ForEach(Array(day.steps.enumerated()), id: \.element.id) { i, row in
                        stepRow(row, showsDivider: i < day.steps.count - 1) {
                            withAnimation(.easeOut(duration: 0.2)) { model.toggle(step: row) }
                        }
                    }
                }
            }
            if total > 5 {
                Button { withAnimation(.easeOut(duration: 0.2)) { weekAll.toggle() } } label: {
                    Group { if weekAll { Text("Ver menos") } else { Text("Ver todos") } }
                        .font(Typo.sans(13.5, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// No máximo `count` passos, cortando o último dia se precisar.
    private func limit(_ days: [GoalAgenda.Day], to count: Int) -> [GoalAgenda.Day] {
        var left = count
        var result: [GoalAgenda.Day] = []
        for day in days where left > 0 {
            var day = day
            day.steps = Array(day.steps.prefix(left))
            left -= day.steps.count
            result.append(day)
        }
        return result
    }

    private func dayLabel(_ day: DayKey) -> String {
        switch GoalAgenda.label(for: day, today: model.today) {
        case .tomorrow: String(localized: "Amanhã")
        case .weekday(let d): Formats.weekdayAndDay(d, model.language)
        case .date(let d): Formats.dayAndMonth(d, model.language)
        }
    }

    // MARK: Suas metas e Concluídas

    @ViewBuilder
    private func goalList(_ goals: [Goal]) -> some View {
        if goals.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("Nenhuma meta ainda").font(Typo.sans(15, .semibold)).foregroundStyle(Palette.ink)
                Text("Crie sua primeira meta e o app monta o plano.")
                    .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                WideButton(title: "Criar uma meta", action: onNewGoal).padding(.top, 6)
            }
        } else {
            VStack(spacing: 8) {
                ForEach(goals) { goal in
                    Button { onOpen(goal) } label: { CompactGoalRow(goal: goal) }
                        .buttonStyle(PressStyle())
                }
            }
        }
    }

    // MARK: Linhas

    private func stepRow(_ row: GoalAgenda.Step, showsDivider: Bool, toggle: @escaping () -> Void) -> some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 2).fill(Palette.area(row.area)).frame(width: 4, height: 34)
            CheckRow(title: row.title, subtitle: model.goal(row.goalID)?.shortName(model.language) ?? "",
                     isDone: row.isDone, showsDivider: showsDivider, onToggle: toggle)
        }
    }

    private func emptyLine(_ text: Text) -> some View {
        text.font(Typo.sans(14)).foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 6)
    }

    // MARK: Títulos com contagem (plural certo em PT e EN)

    private func todayTitle(_ n: Int) -> Text {
        if n == 0 { return Text("Hoje") }
        return n == 1 ? Text("Hoje · 1 passo") : Text("Hoje · \(n) passos")
    }

    private func weekTitle(_ n: Int) -> Text {
        if n == 0 { return Text("Esta semana") }
        return n == 1 ? Text("Esta semana · 1 passo") : Text("Esta semana · \(n) passos")
    }

    private func goalsTitle(_ n: Int) -> Text {
        if n == 0 { return Text("Suas metas") }
        return n == 1 ? Text("Suas metas · 1") : Text("Suas metas · \(n)")
    }

    private func doneTitle(_ n: Int) -> Text {
        n == 1 ? Text("Concluída · 1") : Text("Concluídas · \(n)")
    }
}

/// Uma linha compacta por meta: cor da área, título, barra e "3 de 8 passos".
struct CompactGoalRow: View {
    @Environment(AppModel.self) private var model
    let goal: Goal

    var body: some View {
        let count = GoalAgenda.stepCount(goal)
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 2).fill(Palette.area(goal.area)).frame(width: 4)
            VStack(alignment: .leading, spacing: 5) {
                Text(goal.text).font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
                    .lineLimit(2).multilineTextAlignment(.leading)
                ProgressLine(value: count.total == 0 ? 0 : Double(count.done) / Double(count.total), height: 4)
                Group {
                    if count.total == 0 {
                        Text("Sem passos ainda")
                    } else {
                        Text("\(count.done) de \(count.total) passos")
                    }
                }
                .font(Typo.sans(11.5)).foregroundStyle(Palette.muted)
            }
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .light)).foregroundStyle(Palette.handle)
        }
        .padding(12)
        .card(16)
    }
}
