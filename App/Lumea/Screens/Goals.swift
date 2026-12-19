import SwiftUI
import LumeaCore

/// Metas, a 1ª aba (decisão 38, esboço Tela9MetasPrimeiro): o dia a dia e o planejamento.
/// De cima para baixo: "Metas" com o "+", as ações de hoje com a data, "Esta semana" e suas metas,
/// com o foco do mês no título (rodada 4d).
struct GoalsView: View {
    @Environment(AppModel.self) private var model
    @State private var openGoal: Goal?
    @State private var sheetGoal: Goal?
    @State private var paywall: PaywallFor?
    /// Rodada 6b, item 49: a folha curta do limite vem antes da assinatura.
    @State private var goalLimit = false
    @State private var showNewGoal: Bool
    @State private var showReview = false
    private let newGoalStart: NewGoalStep
    /// Foto do fim da tela (modo de demonstração): rola até a última meta ao abrir.
    private let scrollToEnd: Bool

    /// O que abre depois da assinatura, se a pessoa começar o teste.
    enum PaywallFor: String, Identifiable {
        case newGoal, review
        var id: String { rawValue }
    }

    init(sheetGoal: Goal? = nil, newGoalAt step: NewGoalStep? = nil, scrollToEnd: Bool = false) {
        _sheetGoal = State(initialValue: sheetGoal)
        _showNewGoal = State(initialValue: step != nil)
        newGoalStart = step ?? .dream
        self.scrollToEnd = scrollToEnd
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Metas").font(Typo.serif(32)).foregroundStyle(Palette.ink)
                        Spacer()
                        Button(action: planNew) {
                            Image(systemName: "plus")
                                .font(.system(size: 20, weight: .regular))
                                .foregroundStyle(.white)
                                .frame(width: 44, height: 44)
                                .background(Palette.accent, in: Circle())
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel(Text("Nova meta"))
                    }
                    .padding(.horizontal, 4)
                    .padding(.bottom, 4)

                    TodayActionsSection().padding(.horizontal, 2)
                    WeekCards(onReview: review, onPlan: planNew).padding(.top, 14)

                    goalsTitle
                        .padding(.top, 18)
                        .padding(.horizontal, 2)
                    ForEach(Array(model.goals.enumerated()), id: \.element.id) { i, goal in
                        Button { openGoal = goal } label: { GoalRow(rank: i + 1, goal: goal) }
                            .buttonStyle(PressStyle())
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 10)
                .padding(.bottom, Metrics.tabBarClearance)
                Color.clear.frame(height: 1).id("fim")
            }
            // Fundo sólido da barra de status: o que rola passa por baixo dele, nunca por baixo do relógio.
            // A faixa tem altura zero; o fundo (ShapeStyle) se estende até a borda de cima.
            .safeAreaInset(edge: .top, spacing: 0) {
                Color.clear.frame(height: 0).background(Palette.background)
            }
            .task {
                guard scrollToEnd else { return }
                try? await Task.sleep(for: .milliseconds(200))
                proxy.scrollTo("fim", anchor: .bottom)
            }
        }
        .background(Palette.background)
        .fullScreenCover(item: $openGoal) { GoalDetailView(goalID: $0.id) }
        .sheet(item: $sheetGoal) { goal in
            // Tamanho e fundo da folha ficam na própria folha (ela cresce para mostrar os murais criados).
            NewGoalBoardsSheet(goal: goal, onSeeBoards: {
                sheetGoal = nil
                model.requestedTab = .boards
            })
        }
        .fullScreenCover(isPresented: $showNewGoal) {
            NewGoalFlow(start: newGoalStart, onSaved: { goal in
                showNewGoal = false
                // Depois de salvar: "Gerar murais com esta meta?" (NewGoalBoardsPlanner).
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { sheetGoal = goal }
            }, onClose: { showNewGoal = false })
            .environment(model)
        }
        .fullScreenCover(isPresented: $showReview) { WeeklyReviewFlow().environment(model) }
        .sheet(isPresented: $goalLimit) {
            FreeLimitSheet(kind: .goals, onPlans: {
                goalLimit = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { paywall = .newGoal }
            })
            .environment(model)
        }
        .fullScreenCover(item: $paywall) { reason in
            PaywallScreen(onClose: { paywall = nil }, onFree: { paywall = nil }, onStartTrial: {
                paywall = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    switch reason {
                    case .newGoal: showNewGoal = true
                    case .review: showReview = true
                    }
                }
            })
            .environment(model)
        }
    }

    /// "+" e "Planejar algo novo" abrem o mesmo formulário. No limite do grátis (Entitlements), a assinatura.
    private func planNew() {
        if model.canCreateGoal { showNewGoal = true } else { goalLimit = true }
    }

    /// Revisão guiada: do pago (decisão 29). No grátis, a assinatura.
    private func review() {
        if model.canReview { showReview = true } else { paywall = .review }
    }

    /// "SUAS METAS · FOCO DE DEZEMBRO: FINANÇAS", como no esboço Tela9 (rodada 4d, item 28).
    /// Sem foco escolhido, só "SUAS METAS".
    private var goalsTitle: some View {
        var title = String(localized: "Suas metas")
        if let area = model.focusArea {
            let month = Formats.monthName(model.today, model.language)
            title += " · " + String(localized: "Foco de \(month): \(model.areaName(area))")
        }
        return VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: title)
                .capsLabel(13.5)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
                .fixedSize(horizontal: false, vertical: true)
            Text("Arraste para mudar a ordem").font(Typo.sans(14, .light)).foregroundStyle(Palette.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Uma meta na lista de prioridades.
struct GoalRow: View {
    @Environment(AppModel.self) private var model
    let rank: Int
    let goal: Goal

    var body: some View {
        HStack(spacing: 12) {
            Text(verbatim: "\(rank)")
                .font(Typo.sans(13, .semibold)).foregroundStyle(Palette.muted)
                .frame(width: 14)
            DemoPicture(key: GoalArt.key(for: goal))
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 5) {
                Text(verbatim: model.areaName(goal.area)).capsLabel(10.5, color: Palette.accent)
                Text(goal.text).font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
                    .lineLimit(2).multilineTextAlignment(.leading)
                ProgressLine(value: model.progress(of: goal) ?? 0, height: 4)
                Text(verbatim: GoalArt.status(of: goal, model: model)).font(Typo.sans(11.5)).foregroundStyle(Palette.muted)
            }
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 17, weight: .light))
                .foregroundStyle(Palette.handle)
        }
        .padding(12)
        .card(16)
    }
}

enum GoalArt {
    /// Imagem da meta: a 1ª foto do mural mais novo que tem a meta, senão um gradiente da área.
    static func key(for goal: Goal) -> String {
        let byArea: [LifeArea: String] = [.finances: "sea", .healthAndBody: "sage", .spirituality: "mist", .career: "stone",
                                          .love: "rose", .family: "linen", .home: "olive", .travel: "lake",
                                          .personalGrowth: "dawn", .leisure: "sky"]
        return byArea[goal.area] ?? "sage"
    }

    /// Linha de status: total guardado, vezes no período ou dias seguidos.
    @MainActor
    static func status(of goal: Goal, model: AppModel) -> String {
        GoalTexts.status(of: goal, today: model.today, language: model.language)
    }
}

/// Uma meta e o plano dela.
struct GoalDetailView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let goalID: UUID
    @State private var playing = false
    @State private var generating = false

    var body: some View {
        if let goal = model.goal(goalID) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    ZStack(alignment: .bottomLeading) {
                        DemoPicture(key: GoalArt.key(for: goal))
                            .frame(height: 250)
                            .overlay(LinearGradient(stops: [.init(color: Palette.background.opacity(0), location: 0.4),
                                                            .init(color: Palette.background, location: 1)],
                                                    startPoint: .top, endPoint: .bottom))
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 0) {
                                Text(verbatim: model.areaName(goal.area))
                                if let target = goal.targetDate {
                                    Text(verbatim: " · ")
                                    Text("até \(Formats.monthYear(target, model.language))")
                                }
                            }
                            .capsLabel(11, color: Palette.accent, tracking: 0.14)
                            Text(goal.text).font(Typo.serif(27)).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.horizontal, 22)
                        .offset(y: 40)
                    }
                    .padding(.bottom, 60)

                    VStack(spacing: 12) {
                        ForEach(goal.plan.recurringActions.filter { $0.targetTotal != nil }) { habit in
                            savingsCard(habit, goal: goal)
                        }
                        let tasks = goal.plan.oneTimeActions
                        if !tasks.isEmpty {
                            VStack(spacing: 0) {
                                ForEach(Array(tasks.enumerated()), id: \.element.id) { i, task in
                                    CheckRow(title: task.title, subtitle: taskSubtitle(task), isDone: task.isDone,
                                             showsDivider: i < tasks.count - 1) {
                                        model.toggleOneTime(goalID: goal.id, actionID: task.id)
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 4)
                            .card()
                        }
                        HStack(spacing: 10) {
                            if Recursos.visualizacoes {
                                WideButton(title: "Ouvir 7 min", icon: "play.fill", style: .outline, height: 48, fontSize: 12.5) {
                                    playing = true
                                }
                            }
                            WideButton(title: "Gerar murais", icon: "sparkles", style: .outline, height: 48, fontSize: 12.5) {
                                generating = true
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 30)
                }
            }
            .ignoresSafeArea(edges: .top)
            .background(Palette.background)
            .overlay(alignment: .topLeading) {
                GlassCircleButton(systemImage: "chevron.left", label: "Voltar") { dismiss() }
                    .padding(.leading, 18)
                    .padding(.top, 8)
            }
            .fullScreenCover(isPresented: $playing) {
                PlayerView(topic: .area(goal.area), title: goal.text, length: .seven, photoKey: GoalArt.key(for: goal))
            }
            .sheet(isPresented: $generating) {
                NewGoalBoardsSheet(goal: goal, onSeeBoards: {
                    generating = false
                    model.requestedTab = .boards
                    // A meta aberta fecha depois da folha, para as duas não fecharem ao mesmo tempo.
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { dismiss() }
                })
            }
        }
    }

    private func taskSubtitle(_ task: OneTimeAction) -> String {
        if task.isDone, let date = task.date {
            return String(localized: "feito em \(Formats.dayMonth(date, model.language))")
        }
        if let date = task.date { return String(localized: "até \(Formats.monthOnly(date, model.language))") }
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
                Text(String(localized: "\(habit.title) por mês")).font(Typo.sans(13, .semibold))
                Spacer()
                Text("\(done) de \(months) meses").font(Typo.sans(12)).foregroundStyle(Palette.muted)
            }
            ProgressLine(value: habit.progress ?? 0, height: 8)
            HStack {
                Text(verbatim: Formats.money(habit.accumulated ?? 0, l))
                Spacer()
                Text("meta \(Formats.money(target, l))")
            }
            .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            let marked = habit.isDone(inPeriodOf: model.today)
            Button {
                toggleSaving(habit, goal: goal)
            } label: {
                Group {
                    if marked {
                        Text("\(Formats.monthName(model.today, l).capitalized) marcado")
                    } else {
                        Text("Marcar \(Formats.monthName(model.today, l)) · + \(Formats.money(per, l))")
                    }
                }
                    .font(Typo.sans(13.5, .semibold))
                    .foregroundStyle(Palette.accent)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(Palette.soft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .buttonStyle(PressStyle())
            .padding(.top, 4)
        }
        .padding(16)
        .card()
    }

    private func toggleSaving(_ habit: RecurringAction, goal: Goal) {
        let row = TodayAction(id: habit.id, goalID: goal.id, kind: .recurring, title: habit.title, subtitle: "",
                              isDone: habit.completions.contains(model.today))
        model.toggle(row)
    }
}

/// Folha "Gerar murais com esta meta?" (decisão 22, NewGoalBoardsPlanner).
/// Rodada 6b (item 45): enquanto gera, "Criando seus murais…"; ao terminar, a mesma folha mostra os murais
/// criados, com "Editar" em cada um, "Ver em Murais" e "Gerar outros". Textos do Redator em
/// docs/copy/AJUSTES_FOTOS_E_MURAIS.md.
struct NewGoalBoardsSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let goal: Goal
    /// "Ver em Murais": quem abriu a folha fecha o que precisar (a meta aberta) e vai para a aba Murais.
    var onSeeBoards: (() -> Void)? = nil
    @State private var creating = false
    @State private var created: [UUID] = []
    @State private var editing: Board?
    /// "Só as minhas fotos" sem foto dela da área (rodada 6b, item 47): nenhum mural, o aviso no lugar.
    @State private var noPhotos = false
    @State private var importing = false

    var body: some View {
        Group {
            if creating {
                creatingView
            } else if !created.isEmpty {
                resultView
            } else if noPhotos {
                noPhotosView
            } else {
                askView
            }
        }
        .presentationDetents(created.isEmpty ? [.height(480)] : [.large])
        .albumImportFlow(isPresented: $importing)
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(30)
        .presentationBackground(Palette.background)
        .fullScreenCover(item: $editing) { board in BoardEditView(boardID: board.id).environment(model) }
    }

    private var askView: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 6) {
                ForEach(["sage", "forest", "olive", "sky"], id: \.self) { key in
                    DemoPicture(key: key).clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
            .frame(height: 92)
            .padding(.top, 22)
            VStack(alignment: .leading, spacing: 6) {
                Text("Meta nova · \(model.areaName(goal.area))").capsLabel(11, color: Palette.accent, tracking: 0.14)
                Text("Gerar murais com esta meta?").font(Typo.serif(25)).foregroundStyle(Palette.ink)
                Text("“\(goal.text)” entra nas fotos e afirmações dos seus murais.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted).lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            WideButton(title: "Gerar 3 murais", icon: "sparkles") { apply(.generateThree) }
            WideButton(title: "Incluir nos murais atuais", style: .outline) { apply(.includeInCurrent) }
            TextLink(title: "Agora não") { apply(.notNow) }
        }
        .padding(.horizontal, 22)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Palette.background)
        .overlay(alignment: .topLeading) {
            // Marca da foto 14 (a folha fica por cima da marca da raiz).
            if DemoLaunch.screen == .newGoalSheet {
                Text(verbatim: "14").font(.system(size: 1)).foregroundStyle(.clear)
                    .accessibilityIdentifier("tela.\(DemoScreen.newGoalSheet.rawValue)")
            }
        }
    }

    private var creatingView: some View {
        VStack(spacing: 16) {
            ProgressView().controlSize(.large).tint(Palette.accent)
            Text("Criando seus murais…").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.background)
        .accessibilityElement(children: .combine)
    }

    private var resultView: some View {
        let boards = created.compactMap { id in model.snapshot.boards.first { $0.id == id } }
        let area = model.areaName(goal.area)
        let free = model.plan != .paid
        let inRotation = Set(model.rotationPool.map(\.id))
        return ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                Group {
                    if boards.count == 1 {
                        Text("1 mural pronto para \(area)")
                    } else {
                        Text("\(boards.count) murais prontos para \(area)")
                    }
                }
                .font(Typo.serif(25)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 28)
                Text("Toque em um mural para ajustar fotos e frases.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if let notice = model.photoNotice(area: goal.area) {
                    BoardPhotoNoticeText(notice: notice)
                }
                HStack(alignment: .top, spacing: 10) {
                    ForEach(boards) { board in
                        VStack(spacing: 4) {
                            Button { editing = board } label: {
                                Collage(board: board, gap: 2, cornerRadius: 12, padding: 0)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 170)
                                    .overlay(alignment: .topTrailing) {
                                        // No grátis, só 1 mural fica na troca do dia: os outros com o cadeado.
                                        if free && !inRotation.contains(board.id) {
                                            Image(systemName: "lock.fill")
                                                .font(.system(size: 10, weight: .semibold)).foregroundStyle(Palette.ink)
                                                .frame(width: 24, height: 24).glass(Circle()).padding(6)
                                        }
                                    }
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel(Text("Editar"))
                            Button { editing = board } label: {
                                Text("Editar").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent)
                                    .frame(maxWidth: .infinity, minHeight: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("murais-criados.editar")
                        }
                    }
                }
                if free {
                    Text("Seu plano grátis tem 1 mural. Os outros ficam no plano completo.")
                        .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(spacing: 8) {
                    WideButton(title: "Ver em Murais") { seeBoards() }
                        .accessibilityIdentifier("murais-criados.ver")
                    WideButton(title: "Gerar outros", style: .outline) { generate() }
                        .accessibilityIdentifier("murais-criados.gerar-outros")
                }
                .padding(.top, 6)
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 22)
        }
        .background(Palette.background)
    }

    /// Nenhuma foto dela da área, no modo "Só as minhas fotos": o mural não é criado.
    private var noPhotosView: some View {
        VStack(alignment: .leading, spacing: 14) {
            BoardPhotoNoticeText(notice: .noPhotos(goal.area), size: 16)
                .padding(.top, 34)
            WideButton(title: "Importar um álbum", icon: "rectangle.stack.badge.plus") { importing = true }
            TextLink(title: "Agora não") { dismiss() }
        }
        .padding(.horizontal, 22)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Palette.background)
    }

    private func apply(_ choice: NewGoalBoardsChoice) {
        guard !model.isDemo, choice != .notNow else { return dismiss() }
        guard choice == .generateThree else {
            model.applyNewGoal(goal.id, choice: choice)
            return dismiss()
        }
        generate()
    }

    /// Gera e mostra os murais criados. A espera curta deixa a pessoa ver que algo aconteceu (a conta é rápida).
    private func generate() {
        creating = true
        Task {
            try? await Task.sleep(for: .milliseconds(700))
            let ids = model.applyNewGoal(goal.id, choice: .generateThree)?.addedBoardIDs ?? []
            creating = false
            if ids.isEmpty {
                // Só acontece com "Só as minhas fotos" sem foto dela da área: o aviso com "Importar um álbum".
                if model.photoNotice(area: goal.area) == .noPhotos(goal.area) { noPhotos = true } else { dismiss() }
            } else {
                created = ids
            }
        }
    }

    private func seeBoards() {
        if let onSeeBoards {
            onSeeBoards()
        } else {
            model.requestedTab = .boards
            dismiss()
        }
    }
}
