import SwiftUI
import LumeaCore

/// Hoje (rodada 10, decisão 56), a aba em que o app abre: o mural do dia, a frase e os passos de hoje.
/// O sonho e o que fazer por ele ficam juntos: só imaginar pode até tirar a vontade de agir (docs/pesquisa/CIENCIA_METAS_MURAIS.md).
/// Embaixo, no máximo um convite por vez e só na hora dele: o foco do mês, a revisão da semana ou a tela de bloqueio.
struct TodayView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.scenePhase) private var scenePhase
    /// Ela fechou o convite da tela de bloqueio.
    @AppStorage("lumea.hoje.bloqueio") private var lockInviteClosed = false
    var scrollToEnd = false
    @State private var hour = Calendar.current.component(.hour, from: Date())
    @State private var viewing: BoardsToView?
    @State private var openGoal: Goal?
    @State private var choosingSteps: Goal?
    @State private var askNewGoal = false
    @State private var askReview = false
    @State private var generate: GenerateRequest?
    @State private var showGuide = false
    @State private var showsWeek = false
    @State private var done: DoneToast?

    private struct DoneToast: Equatable {
        let id = UUID()
        let step: GoalAgenda.Step
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    boardPart
                    stepsPart.padding(.top, 24)
                    invitePart
                    weekPart
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, Metrics.tabBarClearance)
                .frame(maxWidth: .infinity, alignment: .leading)
                Color.clear.frame(height: 1).id("fim")
            }
            // Fundo sólido da barra de status: o que rola passa por baixo dele, nunca por baixo do relógio.
            .safeAreaInset(edge: .top, spacing: 0) {
                Color.clear.frame(height: 0).background(Palette.background)
            }
            .task {
                guard scrollToEnd else { return }
                showsWeek = true
                try? await Task.sleep(for: .milliseconds(200))
                proxy.scrollTo("fim", anchor: .bottom)
            }
        }
        .background(Palette.background)
        .overlay(alignment: .bottom) { toast }
        .onAppear { model.recordTodayBoard() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { hour = Calendar.current.component(.hour, from: Date()) }
        }
        .fullScreenCover(item: $viewing) { BoardViewer($0).environment(model) }
        .fullScreenCover(item: $openGoal) { GoalDetailView(goalID: $0.id).environment(model) }
        .fullScreenCover(item: $choosingSteps) { EditGoalView(goal: $0).environment(model) }
        .fullScreenCover(isPresented: $showGuide) { LockGuideView().environment(model) }
        .newGoalFlow(isAsked: $askNewGoal) { openGoal = $0 }
        .weeklyReviewFlow(isAsked: $askReview)
        .generateBoardsFlow($generate) { viewing = model.viewer($0) }
    }

    // MARK: - O dia

    private var header: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(verbatim: Formats.todayTitle(model.today, model.language))
                .capsLabel(11.5, color: Palette.muted, tracking: 0.12)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            greeting.font(Typo.serif(31)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
        }
        .padding(.horizontal, 2)
    }

    /// Pela hora do iPhone. Nas fotos das telas, sempre "Bom dia".
    private var greeting: Text {
        switch model.isDemo ? 9 : hour {
        case 5..<12: Text("Bom dia")
        case 12..<18: Text("Boa tarde")
        default: Text("Boa noite")
        }
    }

    // MARK: - O mural do dia

    @ViewBuilder private var boardPart: some View {
        if let board = model.todayBoard {
            Button { open(board) } label: {
                Collage(board: board, gap: 3, cornerRadius: 0, padding: 0)
                    .frame(maxWidth: .infinity)
                    .frame(height: 210)
                    .clipShape(RoundedRectangle(cornerRadius: Metrics.cardRadius, style: .continuous))
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(Text("Abrir o mural do dia"))
            .accessibilityIdentifier("hoje.mural")
            .padding(.top, 14)
            if let phrase = board.affirmation {
                Text(verbatim: phrase).font(Typo.serifItalic(15.5)).foregroundStyle(Palette.accent)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
                    .padding(.horizontal, 2)
            }
        } else if !model.activeGoals.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("Seu mural do dia aparece aqui").font(Typo.sans(16, .semibold)).foregroundStyle(Palette.ink)
                Text("Gere murais com as suas fotos, e cada dia mostra um.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                WideButton(title: "Gerar murais", icon: "sparkles", style: .outline, height: 48, fontSize: 13) {
                    generate = GenerateRequest(areas: model.myYearAreas)
                }
                .padding(.top, 8)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .card()
            .padding(.top, 14)
        }
    }

    /// Em tela cheia, com os outros murais ao lado.
    private func open(_ board: Board) {
        let all = model.boards(.all).filter { !model.isLocked($0) }
        viewing = BoardsToView(boards: all.contains { $0.id == board.id } ? all : [board], start: board.id)
    }

    // MARK: - Os passos de hoje

    @ViewBuilder private var stepsPart: some View {
        let steps = model.todaySteps
        if !steps.isEmpty {
            let doneCount = steps.filter(\.isDone).count
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Seus passos de hoje").font(Typo.sans(16, .semibold)).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 8)
                    Text("\(doneCount) de \(steps.count)").font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                        .monospacedDigit()
                        .accessibilityIdentifier("hoje.contagem")
                }
                .padding(.horizontal, 2)
                VStack(spacing: 8) {
                    ForEach(steps) { step in
                        StepCard(step: step, line: line(step), onOpen: { openGoal = model.goal(step.goalID) }) { mark(step) }
                    }
                }
                if doneCount == steps.count {
                    Text("Dia completo. Até amanhã.").font(Typo.serifItalic(16)).foregroundStyle(Palette.accent)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 6)
                        .transition(.opacity)
                }
            }
        } else if model.activeGoals.isEmpty {
            firstGoal
        } else if let bare = goalWithoutSteps {
            card(title: Text("Escolha os passos da sua meta"), detail: Text(verbatim: bare.text),
                 button: "Escolher passos") { choosingSteps = bare }
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text("Nada para hoje. Aproveite o dia.").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                if let next = model.nextDays.first, let step = next.steps.first {
                    Text("Próximo passo: \(step.title) · \(dayLabel(next.day))")
                        .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .card()
        }
    }

    /// Nenhuma meta em andamento: a primeira ou, com pausadas e concluídas, a próxima.
    private var firstGoal: some View {
        let title = model.goals.isEmpty ? Text("Crie sua primeira meta") : Text("Nenhuma meta em andamento")
        return card(title: title, detail: Text("Escreva o sonho, e o app sugere os passos. Eles aparecem aqui todo dia."),
                    button: "Criar uma meta") { askNewGoal = true }
    }

    /// Todas as metas em andamento estão sem passos ("Escolher depois").
    private var goalWithoutSteps: Goal? {
        let active = model.activeGoals
        return active.allSatisfy(\.plan.isEmpty) ? active.first : nil
    }

    private func card(title: Text, detail: Text, button: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            title.font(Typo.serif(23)).foregroundStyle(Palette.ink)
            detail.font(Typo.sans(14.5)).foregroundStyle(Palette.muted).lineSpacing(3)
            WideButton(title: button, action: action).padding(.top, 10)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func line(_ step: GoalAgenda.Step) -> String {
        GoalTexts.line(for: step, goal: model.goal(step.goalID), today: model.today, language: model.language)
    }

    /// Marca, e o aviso escuro deixa desfazer por 3 segundos.
    private func mark(_ step: GoalAgenda.Step) {
        withAnimation(.easeOut(duration: 0.2)) {
            model.toggle(step: step)
            done = step.isDone ? nil : DoneToast(step: step)
        }
        guard let shown = done else { return }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        Task {
            try? await Task.sleep(for: .seconds(3))
            if done?.id == shown.id { withAnimation(.easeIn(duration: 0.2)) { done = nil } }
        }
    }

    @ViewBuilder private var toast: some View {
        if let done {
            HStack(spacing: 14) {
                Text("Feito: \(done.step.title)").font(Typo.sans(13.5, .medium)).foregroundStyle(Color.white).lineLimit(1)
                Button {
                    withAnimation(.easeOut(duration: 0.2)) {
                        model.toggle(step: done.step)
                        self.done = nil
                    }
                } label: {
                    Text("Desfazer").font(Typo.sans(13.5, .semibold)).foregroundStyle(Color.white).underline()
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityIdentifier("hoje.desfazer")
            }
            .padding(.horizontal, 18)
            .background(Palette.ink, in: Capsule())
            .padding(.horizontal, 24)
            .padding(.bottom, Metrics.tabBarClearance - 12)
            .transition(.opacity)
        }
    }

    // MARK: - Um convite por vez

    private enum Invite { case focus, review, lock }

    private var invite: Invite? {
        if model.asksMonthFocus { return .focus }
        if model.isReviewDue { return .review }
        if !lockInviteClosed, model.lockAlbumCount == nil, model.todayBoard != nil { return .lock }
        return nil
    }

    @ViewBuilder private var invitePart: some View {
        if let invite {
            Group {
                switch invite {
                case .focus: focusInvite
                case .review:
                    inviteRow(title: Text("Revisar a semana"), detail: Text("\(WeeklyReview.minutes) min · o que deu certo e o que ajustar"),
                              icon: "arrow.clockwise", id: "hoje.revisar") { askReview = true }
                case .lock:
                    inviteRow(title: Text("Seus murais na tela de bloqueio"), detail: Text("Leva 1 minuto · Ver como"),
                              icon: "lock.iphone", id: "hoje.bloqueio", onClose: { lockInviteClosed = true }) { showGuide = true }
                }
            }
            .padding(.top, 20)
        }
    }

    private func inviteRow(title: Text, detail: Text, icon: String, id: String, onClose: (() -> Void)? = nil,
                           action: @escaping () -> Void) -> some View {
        HStack(spacing: 0) {
            Button(action: action) {
                HStack(spacing: 12) {
                    Image(systemName: icon).font(.system(size: 18, weight: .light)).foregroundStyle(Palette.accent)
                        .frame(width: 26)
                    VStack(alignment: .leading, spacing: 2) {
                        title.font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
                        detail.font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 14)
                .padding(.leading, 14)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityIdentifier(id)
            if let onClose {
                Button { withAnimation(.easeOut(duration: 0.2)) { onClose() } } label: {
                    Image(systemName: "xmark").font(.system(size: 12, weight: .medium)).foregroundStyle(Palette.muted)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(Text("Fechar"))
            } else {
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .light)).foregroundStyle(Palette.muted)
                    .padding(.horizontal, 16)
            }
        }
        .background(Palette.invite, in: RoundedRectangle(cornerRadius: Metrics.cardRadius, style: .continuous))
    }

    /// No começo do mês, com mais de uma meta: qual vem primeiro.
    private var focusInvite: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Qual meta vem primeiro em \(Formats.monthName(model.today, model.language))?")
                .font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
            Text("Ela aparece mais no seu mural do dia.").font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            FlowLayout(spacing: 8) {
                ForEach(model.activeGoals) { goal in
                    Button { withAnimation(.easeOut(duration: 0.2)) { model.setFocus(goal: goal.id) } } label: {
                        Chip(title: goal.shortName(model.language))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(Text(verbatim: goal.text))
                }
            }
            .padding(.top, 8)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.invite, in: RoundedRectangle(cornerRadius: Metrics.cardRadius, style: .continuous))
        .accessibilityIdentifier("hoje.foco")
    }

    // MARK: - Próximos 7 dias

    /// Uma linha discreta no fim; tocar mostra os passos com data.
    @ViewBuilder private var weekPart: some View {
        let days = model.nextDays
        if !days.isEmpty {
            let count = days.reduce(0) { $0 + $1.steps.count }
            VStack(alignment: .leading, spacing: 8) {
                Button { withAnimation(.easeOut(duration: 0.2)) { showsWeek.toggle() } } label: {
                    HStack(spacing: 6) {
                        Group {
                            if count == 1 { Text("Próximos 7 dias · 1 passo") } else { Text("Próximos 7 dias · \(count) passos") }
                        }
                        .font(Typo.sans(13.5, .medium)).foregroundStyle(Palette.muted)
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.down").font(.system(size: 12, weight: .regular)).foregroundStyle(Palette.muted)
                            .rotationEffect(.degrees(showsWeek ? 180 : 0))
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("hoje.semana")
                .accessibilityValue(showsWeek ? Text("Aberta") : Text("Fechada"))
                if showsWeek {
                    ForEach(days, id: \.day) { day in
                        Text(verbatim: dayLabel(day.day)).font(Typo.sans(12.5, .semibold)).foregroundStyle(Palette.muted)
                            .padding(.top, 4)
                        ForEach(day.steps) { step in
                            StepCard(step: step, line: model.goal(step.goalID)?.shortName(model.language) ?? "",
                                     onOpen: { openGoal = model.goal(step.goalID) }) { mark(step) }
                        }
                    }
                }
            }
            .padding(.horizontal, 2)
            .padding(.top, 14)
        }
    }

    private func dayLabel(_ day: DayKey) -> String {
        switch GoalAgenda.label(for: day, today: model.today) {
        case .tomorrow: String(localized: "Amanhã")
        case .weekday(let d): Formats.weekdayAndDay(d, model.language)
        case .date(let d): Formats.dayAndMonth(d, model.language)
        }
    }
}

/// Um passo: a cor da área, quando fazer, o que fazer e o círculo para marcar. Tocar no texto abre a meta.
struct StepCard: View {
    let step: GoalAgenda.Step
    let line: String
    let onOpen: () -> Void
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onOpen) {
                HStack(spacing: 12) {
                    Circle().fill(Palette.area(step.area)).frame(width: 10, height: 10)
                    VStack(alignment: .leading, spacing: 2) {
                        if !line.isEmpty {
                            Text(verbatim: line).font(Typo.sans(12)).foregroundStyle(Palette.muted)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)
                        }
                        Text(verbatim: step.title).font(Typo.sans(14.5, .medium))
                            .strikethrough(step.isDone, color: Palette.muted)
                            .foregroundStyle(step.isDone ? Palette.muted : Palette.ink)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.leading, 14)
                .padding(.vertical, 11)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityHint(Text("Abre a meta"))
            StepCheck(title: step.title, isDone: step.isDone, onToggle: onToggle)
                .padding(.trailing, 8)
        }
        .frame(minHeight: 58)
        .card(14)
    }
}

/// O círculo de marcar (28, com 44 de toque).
struct StepCheck: View {
    let title: String
    let isDone: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            ZStack {
                if isDone {
                    Circle().fill(Palette.accent)
                    Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(Color.white)
                } else {
                    Circle().strokeBorder(Palette.circleOff, lineWidth: 1.5)
                }
            }
            .frame(width: 28, height: 28)
            .frame(width: 48, height: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: title))
        .accessibilityValue(isDone ? Text("Feito") : Text("A fazer"))
        .accessibilityIdentifier("passo.marcar")
    }
}
