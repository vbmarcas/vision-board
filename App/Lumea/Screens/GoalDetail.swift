import SwiftUI
import LumeaCore

/// A foto da meta: a da área dela no mural mais novo que tem a meta; sem mural, o gradiente da área.
enum GoalArt {
    static func key(for area: LifeArea) -> String {
        switch area {
        case .healthAndBody: "sage"
        case .finances: "sea"
        case .career: "stone"
        case .love: "rose"
        case .travel: "lake"
        case .selfCare: "sand"
        case .family: "linen"
        case .home: "olive"
        case .studies: "linen"
        case .spirituality: "mist"
        case .personalGrowth: "dawn"
        case .leisure: "sky"
        }
    }

    static func photoID(for goal: Goal, in boards: [Board]) -> String? {
        BoardLibrary.coverPhoto(of: goal, in: boards)
    }
}

/// Uma meta e o plano dela.
struct GoalDetailView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let goalID: UUID
    @State private var playing = false
    @State private var editing = false
    @State private var deleting: Goal?
    /// Apagada: continua desenhada enquanto a tela fecha (sem tela vazia no meio).
    @State private var leaving: Goal?
    @State private var generate: GenerateRequest?
    @State private var viewing: BoardsToView?
    @State private var boardLimit = false
    @State private var toast: Text?

    var body: some View {
        if let goal = leaving ?? model.goal(goalID) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    top(goal)
                    VStack(spacing: 12) {
                        plan(goal)
                        goalBoards(goal).padding(.top, 10)
                        if Recursos.visualizacoes {
                            WideButton(title: "Ouvir 7 min", icon: "play.fill", style: .outline, height: 48, fontSize: 12.5) {
                                playing = true
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 40)
                }
            }
            .ignoresSafeArea(edges: .top)
            .background(Palette.background)
            .overlay(alignment: .top) {
                HStack {
                    GlassCircleButton(systemImage: "chevron.left", label: "Voltar") { dismiss() }
                    Spacer()
                    GoalMenu(goal: goal, onPhoto: true, onEdit: { editing = true }, onDelete: { deleting = goal },
                             onChange: { show($0) })
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
            }
            .overlay(alignment: .bottom) {
                if let toast {
                    toast.font(Typo.sans(13.5, .medium)).foregroundStyle(Color.white)
                        .padding(.vertical, 12).padding(.horizontal, 18)
                        .background(Palette.ink, in: Capsule())
                        .padding(.bottom, 24)
                        .transition(.opacity)
                }
            }
            .fullScreenCover(isPresented: $editing) { EditGoalView(goal: goal).environment(model) }
            .fullScreenCover(item: $viewing) { BoardViewer($0).environment(model) }
            .fullScreenCover(isPresented: $playing) {
                PlayerView(topic: .area(goal.area), title: goal.text, length: .seven, photoKey: GoalArt.key(for: goal.area))
            }
            .deleteGoalDialog($deleting) { target in
                leaving = target
                model.deleteGoal(target.id)
                dismiss()
            }
            .generateBoardsFlow($generate) { viewing = model.viewer($0) }
            .planLimitFlow(isPresented: $boardLimit, kind: .boards)
        } else {
            // Apagada em outro aparelho com a tela aberta: a tela fecha.
            Palette.background.ignoresSafeArea().onAppear { dismiss() }
        }
    }

    // MARK: - No alto: a foto, o que é e quanto já foi

    private func top(_ goal: Goal) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            GeometryReader { geo in
                if let photo = GoalArt.photoID(for: goal, in: model.snapshot.boards) {
                    PhotoTile(photoID: photo, size: geo.size)
                } else {
                    DemoPicture(key: GoalArt.key(for: goal.area))
                }
            }
            .frame(height: 230)
            .clipped()
            .overlay(LinearGradient(stops: [.init(color: Palette.background.opacity(0), location: 0.35),
                                            .init(color: Palette.background, location: 1)],
                                    startPoint: .top, endPoint: .bottom))
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 10) {
                Text(verbatim: goal.text).font(Typo.serif(27)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                GoalAreaLine(goal: goal)
                if !goal.plan.isEmpty { GoalProgressBlock(goal: goal, big: true).padding(.top, 4) }
            }
            .padding(.horizontal, 22)
            .padding(.top, -34)
            .padding(.bottom, 22)
        }
    }

    // MARK: - Os passos

    @ViewBuilder private func plan(_ goal: Goal) -> some View {
        if goal.plan.isEmpty {
            // Meta sem passos ("Escolher depois"): o caminho para "Seu plano".
            WideButton(title: "Escolher passos", icon: "checklist", style: .outline, height: 48, fontSize: 12.5) {
                editing = true
            }
        }
        ForEach(goal.plan.recurringActions.filter { $0.targetTotal != nil }) { habit in savingsCard(habit, goal: goal) }
        // Hábitos primeiro, depois o que se faz uma vez só.
        let habits = goal.plan.recurringActions.filter { $0.targetTotal == nil }
        if !habits.isEmpty {
            steps("Hábitos") {
                ForEach(Array(habits.enumerated()), id: \.element.id) { i, habit in
                    CheckRow(title: habit.title, subtitle: habitSubtitle(habit),
                             isDone: habit.completions.contains(model.today) || habit.isDone(inPeriodOf: model.today),
                             showsDivider: i < habits.count - 1) {
                        model.toggleHabitToday(goalID: goal.id, actionID: habit.id)
                    }
                }
            }
        }
        let tasks = goal.plan.oneTimeActions
        if !tasks.isEmpty {
            steps("Uma vez") {
                ForEach(Array(tasks.enumerated()), id: \.element.id) { i, task in
                    CheckRow(title: task.title, subtitle: taskSubtitle(task), isDone: task.isDone,
                             showsDivider: i < tasks.count - 1) {
                        model.toggleOneTime(goalID: goal.id, actionID: task.id)
                    }
                }
            }
        }
    }

    private func steps<Rows: View>(_ title: LocalizedStringKey, @ViewBuilder rows: () -> Rows) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).capsLabel(11, color: Palette.muted, tracking: 0.12).padding(.top, 14)
            rows()
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
        .card()
    }

    /// "Depois do café · 2 de 3 nesta semana".
    private func habitSubtitle(_ habit: RecurringAction) -> String {
        let detail = GoalTexts.detail(for: habit, today: model.today, language: model.language)
        return [habit.when?.label(model.language), detail].compactMap { $0 }.joined(separator: " · ")
    }

    private func taskSubtitle(_ task: OneTimeAction) -> String {
        if task.isDone {
            guard let day = task.doneOn ?? task.date else { return String(localized: "Feito") }
            return String(localized: "feito em \(Formats.dayMonth(day, model.language))")
        }
        if let date = task.date { return String(localized: "até \(Formats.dayAndMonth(date, model.language))") }
        return String(localized: "sem data")
    }

    private func savingsCard(_ habit: RecurringAction, goal: Goal) -> some View {
        let l = model.language
        let target = habit.targetTotal ?? 0
        let per = habit.amountPerOccurrence ?? 0
        let months = per > 0 ? Int((target / per).rounded(.up)) : 0
        let done = habit.completions.count
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: habit.title).font(Typo.sans(14, .semibold)).foregroundStyle(Palette.ink)
                Spacer()
                Text("\(done) de \(months) meses").font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            }
            Button {
                model.toggleHabitToday(goalID: goal.id, actionID: habit.id)
            } label: {
                Group {
                    if habit.isDone(inPeriodOf: model.today) {
                        Text("\(Formats.monthName(model.today, l).capitalized) marcado")
                    } else {
                        Text("Marcar \(Formats.monthName(model.today, l)) · + \(Formats.money(per, l))")
                    }
                }
                .font(Typo.sans(14, .semibold))
                .foregroundStyle(Palette.accent)
                .frame(maxWidth: .infinity, minHeight: 46)
                .background(Palette.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(PressStyle())
        }
        .padding(16)
        .card()
    }

    // MARK: - Murais desta meta

    private func goalBoards(_ goal: Goal) -> some View {
        let boards = BoardLibrary.boards(for: goal, in: model.snapshot.boards)
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Murais desta meta").capsLabel(11, color: Palette.muted, tracking: 0.12)
                Spacer(minLength: 8)
                if !boards.isEmpty {
                    Button { generate = GenerateRequest(goal: goal) } label: {
                        Text("Gerar mais").font(Typo.sans(13.5, .semibold)).foregroundStyle(Palette.accent)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityIdentifier("meta.gerar")
                }
            }
            if boards.isEmpty {
                WideButton(title: "Gerar murais", icon: "sparkles", style: .outline, height: 48, fontSize: 12.5) {
                    generate = GenerateRequest(goal: goal)
                }
                .accessibilityIdentifier("meta.gerar")
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(boards) { board in thumbnail(board, among: boards) }
                    }
                    .padding(.vertical, 2)
                }
                .scrollClipDisabled()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityIdentifier("meta.murais")
    }

    private func thumbnail(_ board: Board, among boards: [Board]) -> some View {
        let locked = model.isLocked(board)
        return Button {
            if locked {
                boardLimit = true
            } else {
                viewing = BoardsToView(boards: boards.filter { !model.isLocked($0) }, start: board.id)
            }
        } label: {
            Collage(board: board, gap: 2, cornerRadius: 12, padding: 0)
                .frame(width: 104, height: 140)
                .overlay(alignment: .topTrailing) {
                    if locked || board.isFavorite {
                        Image(systemName: locked ? "lock.fill" : "heart.fill")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(locked ? Palette.ink : Palette.heart)
                            .frame(width: 24, height: 24).glass(Circle()).padding(5)
                    }
                }
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(Text("Abrir o mural"))
    }

    private func show(_ text: Text) {
        withAnimation(.easeOut(duration: 0.2)) { toast = text }
        Task {
            try? await Task.sleep(for: .seconds(2))
            withAnimation(.easeIn(duration: 0.2)) { toast = nil }
        }
    }
}

/// Editar a meta (rodada 8a, item 76): o texto, o apelido, a data (rodada 10) e "Seu plano" com os passos atuais marcados.
/// As marcações de um passo que continua não se perdem (`PlanEngine.plan` guarda o mesmo id).
struct EditGoalView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let goal: Goal
    @State private var text = ""
    @State private var nickname = ""
    /// "até junho de 2027". Meta antiga sem data: só ganha uma se ela escolher.
    @State private var target: DayKey?
    @State private var choice = PlanChoice(area: .finances)
    @State private var ready = false

    var body: some View {
        ZStack(alignment: .top) {
            Palette.background.ignoresSafeArea()
            OnboardingPage(scrolls: true) {
                if ready {
                    ScreenHeading(title: "Editar a meta")
                    field("Meta", hint: nil) {
                        TextField("", text: $text, axis: .vertical).lineLimit(2...4)
                            .returnClosesKeyboard($text)
                    }
                    .padding(.top, 20)
                    field("Apelido", hint: "Até 2 palavras, aparece no Hoje e nos widgets") {
                        TextField(model.areaName(choice.area), text: $nickname)
                            .accessibilityIdentifier("meta.apelido")
                    }
                    .padding(.top, 16)
                    deadline.padding(.top, 16)
                    Text("Seu plano").font(Typo.serif(24)).foregroundStyle(Palette.ink).padding(.top, 26)
                    PlanPickerContent(choice: $choice, dream: "", showsHeading: false)
                }
            } bottom: {
                let empty = text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                WideButton(title: "Salvar") {
                    model.updateGoal(goal.id, text: text, nickname: nickname, targetDate: target, choice: choice)
                    dismiss()
                }
                .disabled(empty)
                .opacity(empty ? 0.5 : 1)
            }
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
        }
        .keyboardOKBar()
        .onAppear {
            guard !ready else { return }
            text = goal.text
            nickname = goal.nickname ?? ""
            target = goal.targetDate
            choice = PlanChoice.editing(goal, language: model.language)
            ready = true
        }
    }

    /// A data da meta, no calendário do iPhone. A que já passou continua escolhida até ela trocar.
    private var deadline: some View {
        let day = target ?? model.today.adding(days: 365)
        return DatePicker(selection: Binding(get: { Formats.date(day) },
                                             set: { target = DayKey(date: $0, calendar: Calendar(identifier: .gregorian)) }),
                          in: Formats.date(min(day, model.today))...,
                          displayedComponents: .date) {
            Text("Até quando").font(Typo.sans(15.5, .medium)).foregroundStyle(Palette.ink)
        }
        .tint(Palette.accent)
        .padding(.horizontal, 14)
        .frame(minHeight: 54)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.line, lineWidth: 1.5))
        .accessibilityIdentifier("meta.prazo")
    }

    private func field<F: View>(_ title: LocalizedStringKey, hint: LocalizedStringKey?, @ViewBuilder input: () -> F) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).capsLabel(12, color: Palette.muted)
            input()
                .font(Typo.sans(16))
                .foregroundStyle(Palette.ink)
                .padding(14)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.line, lineWidth: 1.5))
            if let hint {
                Text(hint).font(Typo.sans(12)).foregroundStyle(Palette.muted)
            }
        }
    }
}
