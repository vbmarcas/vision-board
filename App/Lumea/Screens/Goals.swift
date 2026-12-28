import SwiftUI
import LumeaCore

/// Metas (rodada 10, decisão 56): a meta em foco num cartão maior, as outras embaixo e, no fim, as concluídas e as pausadas.
/// Um "+" só para criar. Tocar abre a meta; o "…" edita, pausa, conclui e apaga sem sair da lista.
struct GoalsView: View {
    @Environment(AppModel.self) private var model
    var scrollToEnd = false
    @State private var openGoal: Goal?
    @State private var editing: Goal?
    @State private var deleting: Goal?
    @State private var askNewGoal = false
    @State private var askReview = false
    @State private var showsConcluded = false
    @State private var showsPaused = false
    @State private var toast: Text?

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    header
                    goalList
                    archive.padding(.top, 8)
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, Metrics.tabBarClearance)
                Color.clear.frame(height: 1).id("fim")
            }
            // Fundo sólido da barra de status: o que rola passa por baixo dele, nunca por baixo do relógio.
            .safeAreaInset(edge: .top, spacing: 0) {
                Color.clear.frame(height: 0).background(Palette.background)
            }
            .task {
                guard scrollToEnd else { return }
                showsConcluded = true
                showsPaused = true
                try? await Task.sleep(for: .milliseconds(200))
                proxy.scrollTo("fim", anchor: .bottom)
            }
        }
        .background(Palette.background)
        .overlay(alignment: .bottom) {
            if let toast {
                toast.font(Typo.sans(13.5, .medium)).foregroundStyle(Color.white)
                    .padding(.vertical, 12).padding(.horizontal, 18)
                    .background(Palette.ink, in: Capsule())
                    .padding(.bottom, Metrics.tabBarClearance - 12)
                    .transition(.opacity)
            }
        }
        .fullScreenCover(item: $openGoal) { GoalDetailView(goalID: $0.id).environment(model) }
        .fullScreenCover(item: $editing) { EditGoalView(goal: $0).environment(model) }
        .deleteGoalDialog($deleting) { model.deleteGoal($0.id) }
        .newGoalFlow(isAsked: $askNewGoal) { openGoal = $0 }
        .weeklyReviewFlow(isAsked: $askReview)
    }

    private var header: some View {
        HStack {
            Text("Metas").font(Typo.serif(32)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            AddButton(label: "Nova meta") { askNewGoal = true }
                .accessibilityIdentifier("metas.nova")
        }
        .padding(.horizontal, 2)
        .padding(.bottom, 2)
    }

    // MARK: - Em andamento

    @ViewBuilder private var goalList: some View {
        let active = model.activeGoals
        if active.isEmpty {
            empty
        } else {
            let focus = model.focusGoal ?? active[0]
            card(focus, big: true, tagged: active.count > 1)
            ForEach(active.filter { $0.id != focus.id }) { goal in card(goal, big: false, tagged: false) }
        }
    }

    private func card(_ goal: Goal, big: Bool, tagged: Bool) -> some View {
        GoalCard(goal: goal, big: big, tagged: tagged, onOpen: { openGoal = goal }, onChooseSteps: { editing = goal }) {
            menu(goal)
        }
    }

    private func menu(_ goal: Goal) -> some View {
        GoalMenu(goal: goal, onEdit: { editing = goal }, onDelete: { deleting = goal }, onChange: { show($0) })
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 6) {
            Group {
                if model.goals.isEmpty { Text("Crie sua primeira meta") } else { Text("Nenhuma meta em andamento") }
            }
            .font(Typo.serif(23)).foregroundStyle(Palette.ink)
            Text("Escreva o sonho, e o app sugere os passos. Eles aparecem em Hoje.")
                .font(Typo.sans(14.5)).foregroundStyle(Palette.muted).lineSpacing(3)
            WideButton(title: "Criar uma meta") { askNewGoal = true }.padding(.top, 10)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    // MARK: - Revisão, concluídas e pausadas

    @ViewBuilder private var archive: some View {
        let concluded = model.goals.filter(GoalAgenda.isConcluded)
        let paused = model.goals.filter(GoalAgenda.isPaused)
        if model.hasHabitsToReview || !concluded.isEmpty || !paused.isEmpty {
            VStack(spacing: 0) {
                if model.hasHabitsToReview {
                    reviewRow
                    if !concluded.isEmpty || !paused.isEmpty { line }
                }
                if !concluded.isEmpty {
                    group(title: concluded.count == 1 ? Text("Concluída · 1") : Text("Concluídas · \(concluded.count)"),
                          goals: concluded, isOpen: $showsConcluded, id: "metas.concluidas")
                    if !paused.isEmpty { line }
                }
                if !paused.isEmpty {
                    group(title: paused.count == 1 ? Text("Pausada · 1") : Text("Pausadas · \(paused.count)"),
                          goals: paused, isOpen: $showsPaused, id: "metas.pausadas")
                }
            }
            .padding(.horizontal, 16)
            .card(16)
        }
    }

    private var line: some View { Rectangle().fill(Palette.line).frame(height: 1) }

    private var reviewRow: some View {
        Button { askReview = true } label: {
            HStack(spacing: 8) {
                Text("Revisar a semana").font(Typo.sans(14.5, .medium)).foregroundStyle(Palette.ink)
                Spacer(minLength: 8)
                Group {
                    if model.reviewDoneThisWeek {
                        Text("feita nesta semana")
                    } else {
                        Text(verbatim: Formats.weekdayName(model.reviewWeekday, model.language))
                    }
                }
                .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .light)).foregroundStyle(Palette.handle)
            }
            .frame(minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier("metas.revisar")
    }

    private func group(title: Text, goals: [Goal], isOpen: Binding<Bool>, id: String) -> some View {
        VStack(spacing: 0) {
            Button { withAnimation(.easeOut(duration: 0.2)) { isOpen.wrappedValue.toggle() } } label: {
                HStack {
                    title.font(Typo.sans(14.5, .medium)).foregroundStyle(Palette.ink)
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.down").font(.system(size: 12, weight: .light)).foregroundStyle(Palette.handle)
                        .rotationEffect(.degrees(isOpen.wrappedValue ? 180 : 0))
                }
                .frame(minHeight: 50)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(id)
            .accessibilityValue(isOpen.wrappedValue ? Text("Aberta") : Text("Fechada"))
            if isOpen.wrappedValue {
                ForEach(goals) { goal in
                    HStack(spacing: 4) {
                        Button { openGoal = goal } label: {
                            HStack(spacing: 10) {
                                Circle().fill(Palette.area(goal.area)).frame(width: 8, height: 8)
                                Text(verbatim: goal.text).font(Typo.sans(14)).foregroundStyle(Palette.muted)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                Spacer(minLength: 0)
                            }
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PressStyle())
                        menu(goal).padding(.trailing, -10)
                    }
                }
                .padding(.bottom, 4)
            }
        }
    }

    private func show(_ text: Text) {
        withAnimation(.easeOut(duration: 0.2)) { toast = text }
        Task {
            try? await Task.sleep(for: .seconds(2))
            withAnimation(.easeIn(duration: 0.2)) { toast = nil }
        }
    }
}

/// O "+" cheio (Metas e Murais).
struct AddButton: View {
    let label: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(Color.white)
                .frame(width: 44, height: 44)
                .background(Palette.accent, in: Circle())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(Text(label))
    }
}

/// Uma meta na lista: o que é, até quando e quanto do caminho já foi.
struct GoalCard<More: View>: View {
    @Environment(AppModel.self) private var model
    let goal: Goal
    /// A meta em foco: maior, com os passos da semana.
    let big: Bool
    /// O selo "Foco" (só quando há mais de uma meta).
    let tagged: Bool
    let onOpen: () -> Void
    let onChooseSteps: () -> Void
    @ViewBuilder let more: () -> More

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: big ? 10 : 8) {
                    VStack(alignment: .leading, spacing: 6) {
                        if tagged {
                            Text("Foco").capsLabel(10.5, color: Palette.accent, tracking: 0.12)
                                .padding(.vertical, 4).padding(.horizontal, 9)
                                .background(Palette.soft, in: Capsule())
                        }
                        Text(verbatim: goal.text).font(Typo.sans(big ? 18 : 15, .semibold)).foregroundStyle(Palette.ink)
                            .lineLimit(big ? 4 : 2)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    // O lugar do "…".
                    .padding(.trailing, 34)
                    GoalAreaLine(goal: goal)
                    if !goal.plan.isEmpty { GoalProgressBlock(goal: goal, big: big) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            if goal.plan.isEmpty {
                // Meta sem passos ("Escolher depois"): o caminho para "Seu plano", no lugar de um 0% falso.
                Button(action: onChooseSteps) {
                    Text("Escolher passos").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
            }
        }
        .padding(big ? 18 : 16)
        .card(big ? Metrics.cardRadius : 16)
        .overlay(alignment: .topTrailing) { more().padding(.top, big ? 6 : 4).padding(.trailing, 4) }
    }
}

/// "• Estudos · até junho de 2027".
struct GoalAreaLine: View {
    @Environment(AppModel.self) private var model
    let goal: Goal

    var body: some View {
        HStack(spacing: 7) {
            Circle().fill(Palette.area(goal.area)).frame(width: 8, height: 8)
            Group {
                if let target = goal.targetDate {
                    Text("\(model.areaShortName(goal.area)) · até \(Formats.fullMonthYear(target, model.language))")
                } else {
                    Text(verbatim: model.areaShortName(goal.area))
                }
            }
            .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            .lineLimit(1)
            .minimumScaleFactor(0.85)
        }
    }
}

/// A barra e a porcentagem do caminho; na meta em foco, também a semana ("3 de 4 passos nesta semana").
struct GoalProgressBlock: View {
    @Environment(AppModel.self) private var model
    let goal: Goal
    let big: Bool

    var body: some View {
        let percent = GoalTexts.percent(goal, today: model.today)
        if big {
            VStack(alignment: .leading, spacing: 7) {
                ProgressLine(value: Double(percent) / 100, height: 8)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    detail.lineLimit(1).minimumScaleFactor(0.85)
                    Spacer(minLength: 0)
                    number(percent)
                }
                .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            }
        } else {
            HStack(spacing: 10) {
                ProgressLine(value: Double(percent) / 100, height: 6)
                number(percent).font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            }
        }
    }

    private func number(_ percent: Int) -> Text { Text(verbatim: "\(percent)%").monospacedDigit() }

    /// O dinheiro guardado ou os passos da semana.
    @ViewBuilder private var detail: some View {
        let week = GoalProgress.week(goal, today: model.today)
        if let money = goal.plan.recurringActions.first(where: { $0.targetTotal != nil }) {
            Text(verbatim: GoalTexts.detail(for: money, today: model.today, language: model.language))
        } else if week.total == 1 {
            Text("\(week.done) de 1 passo nesta semana")
        } else if week.total > 0 {
            Text("\(week.done) de \(week.total) passos nesta semana")
        }
    }
}

/// O "…" de uma meta, igual na lista e na meta aberta.
struct GoalMenu: View {
    @Environment(AppModel.self) private var model
    let goal: Goal
    /// Na meta aberta, o botão de vidro por cima da foto.
    var onPhoto = false
    let onEdit: () -> Void
    let onDelete: () -> Void
    /// O aviso curto depois de pausar, concluir ou mudar o foco.
    let onChange: (Text) -> Void

    var body: some View {
        Menu {
            Button(action: onEdit) { Label("Editar", systemImage: "pencil") }
            if GoalAgenda.isActive(goal) {
                if model.activeGoals.count > 1, model.focusGoal?.id != goal.id {
                    Button {
                        act { model.setFocus(goal: goal.id) }
                        onChange(Text("Agora esta meta é o foco."))
                    } label: { Label("Deixar em foco", systemImage: "scope") }
                }
                Button {
                    act { model.pauseGoal(goal.id) }
                    onChange(Text("Meta pausada."))
                } label: { Label("Pausar", systemImage: "pause.circle") }
                Button {
                    act { model.concludeGoal(goal.id) }
                    onChange(Text("Meta concluída. Parabéns!"))
                } label: { Label("Concluir", systemImage: "checkmark.circle") }
            } else if GoalAgenda.isPaused(goal) {
                Button {
                    act { model.resumeGoal(goal.id) }
                    onChange(Text("De volta às metas em andamento."))
                } label: { Label("Retomar", systemImage: "play.circle") }
            } else if goal.concludedOn != nil {
                // A que foi sozinha para Concluídas (tudo feito) não tem "Reabrir": basta desmarcar ou incluir um passo.
                Button {
                    act { model.reopenGoal(goal.id) }
                    onChange(Text("De volta às metas em andamento."))
                } label: { Label("Reabrir", systemImage: "arrow.uturn.backward") }
            }
            Divider()
            Button(role: .destructive, action: onDelete) { Label("Apagar", systemImage: "trash") }
        } label: {
            if onPhoto {
                dots.frame(width: 42, height: 42).glass(Circle()).frame(width: 44, height: 44).contentShape(Rectangle())
            } else {
                dots.frame(width: 44, height: 44).contentShape(Rectangle())
            }
        }
        .accessibilityLabel(Text("Mais opções da meta"))
    }

    private var dots: some View {
        Image(systemName: "ellipsis").font(.system(size: 16, weight: .semibold))
            .foregroundStyle(onPhoto ? Palette.ink : Palette.muted)
    }

    private func act(_ change: () -> Void) { withAnimation(.easeOut(duration: 0.25)) { change() } }
}

extension View {
    /// "Apagar a meta", com a confirmação.
    func deleteGoalDialog(_ goal: Binding<Goal?>, onDelete: @escaping (Goal) -> Void) -> some View {
        confirmationDialog(Text("Apagar a meta"),
                           isPresented: Binding(get: { goal.wrappedValue != nil }, set: { if !$0 { goal.wrappedValue = nil } }),
                           titleVisibility: .visible, presenting: goal.wrappedValue) { target in
            Button("Apagar", role: .destructive) { onDelete(target) }
            Button("Cancelar", role: .cancel) {} // botoes.py: o cancelar do sistema só fecha a confirmação
        } message: { _ in
            Text("A meta sai das listas, dos lembretes e do widget. Os murais dela continuam em Murais.")
        }
    }
}
