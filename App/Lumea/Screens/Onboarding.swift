import SwiftUI
import LumeaCore

/// Os passos do onboarding (esboços 1 e 2).
enum OnboardingStep: Int, CaseIterable {
    case welcome, areas, dream, plan, firstBoard, affirmation, photosAccess, reminder, paywall

    /// Traços acesos na barra de passos (igual aos esboços).
    var stepsDone: Int? {
        switch self {
        case .welcome, .paywall: nil
        case .areas: 1
        case .dream: 2
        case .plan: 4
        case .firstBoard: 6
        case .affirmation: 7
        case .photosAccess, .reminder: 8
        }
    }
}

/// Estado do onboarding enquanto a pessoa responde.
@MainActor
@Observable
final class OnboardingState {
    var step: OnboardingStep
    var areas: [LifeArea] = []
    var dreams: [LifeArea: String] = [:]
    var dreamIndex = 0
    var goals: [Goal] = []
    var isBuildingPlan = false
    var boards: [Board] = []
    var chosenBoard: UUID?
    var refusal: String?

    init(step: OnboardingStep) { self.step = step }

    var currentDreamArea: LifeArea? { dreamIndex < areas.count ? areas[dreamIndex] : nil }
}

struct OnboardingFlow: View {
    @Environment(AppModel.self) private var model
    @State private var state: OnboardingState

    init(start: OnboardingStep = .welcome) {
        _state = State(initialValue: OnboardingState(step: start))
    }

    var body: some View {
        ZStack(alignment: .top) {
            Palette.background.ignoresSafeArea()
            content
                .transition(.opacity)
            if let done = state.step.stepsDone, state.step != .affirmation {
                StepsBar(done: done).padding(.horizontal, 26).padding(.top, 14)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: state.step)
        .task { prepareDemoIfNeeded() }
    }

    @ViewBuilder
    private var content: some View {
        switch state.step {
        case .welcome: WelcomeScreen { go(.areas) }
        case .areas: AreasScreen(state: state) { go(.dream) }
        case .dream: DreamScreen(state: state) { finishDream() }
        case .plan: PlanScreen(state: state) { Task { await makeBoards() }; go(.firstBoard) }
        case .firstBoard: FirstBoardScreen(state: state) { go(.affirmation) }
        case .affirmation: FirstAffirmationScreen(state: state) { go(.photosAccess) }
        case .photosAccess:
            PrePermissionScreen(kind: .photos, onContinue: { go(.reminder) }, onLater: { go(.reminder) })
        case .reminder:
            PrePermissionScreen(kind: .notifications, onContinue: { go(.paywall) }, onLater: { go(.paywall) })
        case .paywall: PaywallScreen(onClose: finish, onFree: finish, onStartTrial: finish)
        }
    }

    private func go(_ step: OnboardingStep) { state.step = step }

    private func finishDream() {
        if state.dreamIndex + 1 < state.areas.count {
            state.dreamIndex += 1
        } else {
            Task { await buildPlans() }
            go(.plan)
        }
    }

    /// Plano de cada sonho: IA com consentimento, senão o plano B (nunca trava).
    func buildPlans() async {
        state.isBuildingPlan = true
        var goals: [Goal] = []
        for (i, area) in state.areas.enumerated() {
            guard let dream = state.dreams[area], !dream.trimmingCharacters(in: .whitespaces).isEmpty else { continue }
            let outcome = await model.ai.makePlan(dream: dream, area: area, horizon: .year)
            switch outcome {
            case .refused(let text):
                state.refusal = text
            default:
                if let plan = outcome.value {
                    goals.append(PlanMapper.goal(from: plan, area: area, dreamID: nil, today: model.today, priorityRank: i + 1))
                }
            }
        }
        state.goals = goals
        state.isBuildingPlan = false
    }

    private func makeBoards() async {
        let outcome = await model.ai.makeBoards(goals: state.goals, focus: state.areas.first, quantity: 3,
                                                catalog: model.catalog, today: model.today, seed: 11)
        state.boards = outcome.value ?? []
        state.chosenBoard = state.boards.first?.id
    }

    private func finish() {
        if !model.isDemo {
            model.snapshot.goals = state.goals
            model.snapshot.boards = state.boards
            model.snapshot.settings.onboardingDone = true
            model.save()
        } else {
            model.snapshot.settings.onboardingDone = true
        }
    }

    /// Nas fotos, cada passo abre com os dados dos esboços (sonho do Japão, 3 áreas, plano e murais).
    private func prepareDemoIfNeeded() {
        guard model.isDemo, state.areas.isEmpty else { return }
        state.areas = [.healthAndBody, .finances, .spirituality]
        state.dreamIndex = 1
        state.dreams[.finances] = String(localized: "Viajar para o Japão em outubro de 2027, com a viagem já paga.")
        var japan = model.snapshot.goals.first { $0.area == .finances }!
        japan.plan.oneTimeActions = [
            OneTimeAction(title: japan.plan.oneTimeActions[0].title, date: DayKey(year: 2027, month: 3, day: 31)),
            OneTimeAction(title: japan.plan.oneTimeActions[1].title, date: DayKey(year: 2027, month: 5, day: 31)),
        ]
        let saving = japan.plan.recurringActions[0]
        japan.plan.recurringActions = [RecurringAction(title: saving.title, frequency: .monthly,
                                                       amountPerOccurrence: 500, targetTotal: 9000)]
        state.goals = [japan]
        state.boards = Array(model.snapshot.boards.prefix(3))
        state.chosenBoard = state.boards.first?.id
    }
}

// MARK: - 1 · Boas-vindas

struct WelcomeScreen: View {
    let onStart: () -> Void

    var body: some View {
        ZStack {
            DemoPicture(key: "dawn").ignoresSafeArea()
            LinearGradient(stops: [
                .init(color: Palette.background.opacity(0), location: 0.35),
                .init(color: Palette.background.opacity(0.92), location: 0.62),
                .init(color: Palette.background, location: 0.74),
            ], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            GeometryReader { geo in
                VStack(spacing: 14) {
                    Text(verbatim: AppIdentity.name.uppercased())
                        .font(Typo.sans(12, .semibold))
                        .tracking(3.6)
                        .foregroundStyle(Palette.accent)
                    ScreenHeading(title: "Atinja seus objetivos e seus sonhos",
                                  subtitle: "Seu plano cria um vision board novo todo dia.", size: 34, alignment: .center)
                }
                .padding(.horizontal, 28)
                .padding(.top, geo.size.height < 700 ? geo.size.height * 0.5 : geo.size.height * 470 / 844)
                .frame(maxWidth: .infinity)
            }
            .ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                VStack(spacing: 6) {
                    WideButton(title: "Começar", action: onStart)
                    TextLink(title: "Já uso o \(AppIdentity.name): restaurar") {}
                }
                .padding(.horizontal, Metrics.screenPadding)
                .padding(.bottom, Metrics.bottomExtra)
            }
        }
    }
}

// MARK: - 2 · Áreas

struct AreasScreen: View {
    @Environment(AppModel.self) private var model
    @Bindable var state: OnboardingState
    let onContinue: () -> Void

    var body: some View {
        OnboardingPage {
            ScreenHeading(title: "O que você quer transformar este ano?",
                          subtitle: "Escolha até 3 áreas. Dá para mudar depois.")
            FlowLayout(spacing: 10) {
                ForEach(LifeArea.allCases, id: \.self) { area in
                    let on = state.areas.contains(area)
                    Button {
                        toggle(area)
                    } label: {
                        Chip(title: model.areaName(area), isOn: on)
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(.top, 26)
        } bottom: {
            WideButton(title: "Continuar", action: onContinue)
                .disabled(state.areas.isEmpty)
                .opacity(state.areas.isEmpty ? 0.5 : 1)
        }
    }

    private func toggle(_ area: LifeArea) {
        if let i = state.areas.firstIndex(of: area) {
            state.areas.remove(at: i)
        } else if state.areas.count < 3 {
            state.areas.append(area)
        }
    }
}

// MARK: - 3 · Sonho

struct DreamScreen: View {
    @Environment(AppModel.self) private var model
    @Bindable var state: OnboardingState
    let onContinue: () -> Void
    @FocusState private var focused: Bool

    var body: some View {
        let area = state.currentDreamArea ?? .finances
        OnboardingPage {
            ScreenHeading(title: "Como é o seu sonho em \(model.areaName(area))?",
                          subtitle: "Escreva do seu jeito. Uma frase basta.")
            VStack(alignment: .leading, spacing: 16) {
                TextField("", text: binding(for: area), axis: .vertical)
                    .font(Typo.sans(16))
                    .foregroundStyle(Palette.ink)
                    .lineSpacing(5)
                    .lineLimit(3...6)
                    .focused($focused)
                    .padding(16)
                    .frame(minHeight: 120, alignment: .topLeading)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Palette.accent, lineWidth: 1.5))
                    .accessibilityLabel(Text("Seu sonho"))
                Text("Ideias para tocar").capsLabel(12.5, color: Palette.muted)
                FlowLayout(spacing: 8) {
                    ForEach(DreamIdeas.ideas(for: area), id: \.self) { idea in
                        Button {
                            binding(for: area).wrappedValue = L(idea)
                        } label: {
                            Chip(title: L(idea))
                        }
                        .buttonStyle(PressStyle())
                    }
                }
            }
            .padding(.top, 22)
        } bottom: {
            WideButton(title: "Continuar", action: onContinue)
            TextLink(title: "Pular esta área", action: onContinue)
        }
    }

    private func binding(for area: LifeArea) -> Binding<String> {
        Binding(get: { state.dreams[area] ?? "" }, set: { state.dreams[area] = $0 })
    }
}

/// Ideias para tocar no passo do sonho. PROVISÓRIAS (o Redator revisa).
enum DreamIdeas {
    /// Chaves do catálogo de textos (traduzidas por `L`).
    static func ideas(for area: LifeArea) -> [String] {
        switch area {
        case .finances: ["Juntar minha reserva", "Quitar dívidas", "Viagem dos sonhos", "Primeiro imóvel"]
        case .healthAndBody: ["Ter mais energia", "Treinar com constância", "Dormir melhor", "Comer bem"]
        case .career: ["Uma nova função", "Mudar de área", "Terminar um curso", "Abrir meu negócio"]
        case .love: ["Um amor tranquilo", "Mais tempo a dois", "Amor-próprio"]
        case .family: ["Mais tempo juntos", "Viajar em família", "Cuidar de quem amo"]
        case .spirituality: ["Meditar todo dia", "Mais paz", "Gratidão diária"]
        case .home: ["Minha casa própria", "Casa organizada", "Um cantinho meu"]
        case .travel: ["Conhecer outro país", "Uma viagem por ano", "Uma viagem só minha"]
        case .personalGrowth: ["Ler mais", "Aprender um idioma", "Ter mais disciplina"]
        case .leisure: ["Um hobby novo", "Mais tempo com amigos", "Mais natureza"]
        }
    }
}

// MARK: - 4 · Plano montado

struct PlanScreen: View {
    @Environment(AppModel.self) private var model
    @Bindable var state: OnboardingState
    let onContinue: () -> Void

    var body: some View {
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: "Seu plano está pronto",
                          subtitle: "Montamos a partir do que você escreveu. Mude o que quiser.")
            VStack(alignment: .leading, spacing: 12) {
                if state.isBuildingPlan {
                    ProgressView().tint(Palette.accent).frame(maxWidth: .infinity, minHeight: 120)
                }
                if let refusal = state.refusal {
                    Text(refusal).font(Typo.sans(14)).foregroundStyle(Palette.muted)
                        .padding(16).frame(maxWidth: .infinity, alignment: .leading).card()
                }
                ForEach(state.goals) { goal in
                    GoalPlanCard(goal: goal)
                }
                Button {} label: {
                    Label { Text("Adicionar ação").font(Typo.sans(14, .semibold)) } icon: {
                        Image(systemName: "plus").font(.system(size: 15, weight: .regular))
                    }
                    .foregroundStyle(Palette.accent)
                    .padding(.horizontal, 4)
                    .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 24)
        } bottom: {
            AIConsentLine()
            WideButton(title: "Está ótimo", action: onContinue)
        }
        .onChange(of: model.snapshot.settings.aiConsent) { _, on in
            guard on, !model.isDemo else { return }
            Task { await rebuild() }
        }
    }

    /// Com o consentimento ligado agora, refaz o plano pela IA.
    private func rebuild() async {
        state.isBuildingPlan = true
        var goals: [Goal] = []
        for (i, area) in state.areas.enumerated() {
            guard let dream = state.dreams[area] else { continue }
            if let plan = await model.ai.makePlan(dream: dream, area: area, horizon: .year).value {
                goals.append(PlanMapper.goal(from: plan, area: area, dreamID: nil, today: model.today, priorityRank: i + 1))
            }
        }
        if !goals.isEmpty { state.goals = goals }
        state.isBuildingPlan = false
    }
}

/// A linha de consentimento da IA (tela 4). Tocar liga ou desliga; sem ela, só o plano B.
struct AIConsentLine: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let on = model.snapshot.settings.aiConsent
        Button {
            model.setAIConsent(!on)
        } label: {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: on ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 14))
                    .foregroundStyle(on ? Palette.accent : Palette.circleOff)
                Text("O texto das suas metas vai para a nossa IA para montar o plano. Fotos e dados ficam no seu iPhone e no seu iCloud.")
                    .font(Typo.sans(11.5))
                    .foregroundStyle(Palette.muted)
                    .lineSpacing(3)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 6)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("consentimento.ia")
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Cartão do plano de uma meta (área, prazo, ações pontuais e hábitos).
struct GoalPlanCard: View {
    @Environment(AppModel.self) private var model
    let goal: Goal

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(model.areaName(goal.area)) · Meta").capsLabel(12, color: Palette.accent)
                Spacer()
                if let target = goal.targetDate {
                    Text("até \(Formats.monthYear(target, model.language))")
                        .font(Typo.sans(12)).foregroundStyle(Palette.muted)
                }
            }
            Text(goal.text)
                .font(Typo.serif(21))
                .foregroundStyle(Palette.ink)
                .lineSpacing(2)
                .padding(.top, 6)
                .padding(.bottom, 4)
                .fixedSize(horizontal: false, vertical: true)
            if !goal.plan.oneTimeActions.isEmpty {
                Text("De vez em quando").capsLabel(12, color: Palette.muted).padding(.top, 10)
                ForEach(goal.plan.oneTimeActions) { action in
                    CheckRow(title: action.title,
                             subtitle: action.date.map { String(localized: "até \(Formats.monthOnly($0, model.language))") }
                                ?? String(localized: "sem data"),
                             isDone: action.isDone)
                }
            }
            ForEach(RecurrenceFrequency.allCases, id: \.self) { frequency in
                let habits = goal.plan.recurringActions.filter { $0.frequency == frequency }
                if !habits.isEmpty {
                    Text(FrequencyText.header(frequency)).capsLabel(12, color: Palette.muted).padding(.top, 12)
                    ForEach(Array(habits.enumerated()), id: \.element.id) { i, habit in
                        CheckRow(title: habit.title, subtitle: model.subtitle(for: habit, in: goal)
                                    .components(separatedBy: " · ").dropFirst().joined(separator: " · "),
                                 isDone: false, showsDivider: i < habits.count - 1)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 6)
        .card()
    }
}

enum FrequencyText {
    static func header(_ f: RecurrenceFrequency) -> LocalizedStringKey {
        switch f {
        case .daily: "Todo dia"
        case .weekly: "Toda semana"
        case .monthly: "Todo mês"
        }
    }
}

// MARK: - 5 · Primeiro mural

struct FirstBoardScreen: View {
    @Bindable var state: OnboardingState
    let onContinue: () -> Void

    var body: some View {
        OnboardingPage {
            ScreenHeading(title: "Escolha seu primeiro mural",
                          subtitle: "Os outros ficam guardados e entram na troca do dia.")
            VStack(spacing: 12) {
                if let big = state.boards.first {
                    boardButton(big, height: 286, affirmation: big.affirmation)
                        .frame(minHeight: 170, maxHeight: 286)
                }
                HStack(spacing: 10) {
                    ForEach(state.boards.dropFirst()) { board in
                        boardButton(board, height: 136, affirmation: nil)
                    }
                }
                .frame(minHeight: 90, maxHeight: 136)
            }
            .padding(.top, 26)
        } bottom: {
            WideButton(title: "Usar este mural", action: onContinue)
        }
    }

    private func boardButton(_ board: Board, height: CGFloat, affirmation: String?) -> some View {
        let chosen = state.chosenBoard == board.id
        return Button {
            state.chosenBoard = board.id
        } label: {
            Collage(board: board, gap: height > 200 ? 4 : 3, cornerRadius: height > 200 ? 14 : 12,
                    affirmation: affirmation)
                .frame(maxHeight: height)
                .opacity(chosen || height > 200 ? 1 : 0.9)
                .overlay(alignment: .topTrailing) {
                    if chosen {
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 30, height: 30)
                            .background(Palette.accent, in: Circle())
                            .overlay(Circle().stroke(Color.white, lineWidth: 3))
                            .padding(12)
                    }
                }
        }
        .buttonStyle(PressStyle())
    }
}

// MARK: - 6 · Primeira afirmação

struct FirstAffirmationScreen: View {
    @Environment(AppModel.self) private var model
    @Bindable var state: OnboardingState
    let onContinue: () -> Void
    @State private var showPlayer = false

    var body: some View {
        let board = state.boards.first { $0.id == state.chosenBoard } ?? state.boards.first
        let text = model.isDemo ? model.todayBoard?.affirmation : board?.affirmation
        ZStack {
            DemoPicture(key: "lake").ignoresSafeArea()
            LinearGradient(colors: [Color(hex: 0x141E18, opacity: 0.10), Color(hex: 0x141E18, opacity: 0.55)],
                           startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            VStack(spacing: 0) {
                StepsBar(done: 7).padding(.horizontal, 26).padding(.top, 14)
                Spacer().frame(height: 120)
                VStack(spacing: 18) {
                    Text("Sua primeira afirmação").capsLabel(12, color: .white.opacity(0.9), tracking: 0.2)
                    Text(text ?? "")
                        .font(Typo.serifItalic(33))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(5)
                }
                .padding(.horizontal, 30)
                Spacer(minLength: 0)
                VStack(spacing: 6) {
                    WideButton(title: "Ouvir visualização · 3 min", icon: "play.fill") { showPlayer = true }
                    TextLink(title: "Ouvir depois", color: .white, action: onContinue)
                }
                .padding(.horizontal, Metrics.screenPadding)
                .padding(.bottom, Metrics.bottomExtra)
            }
        }
        .fullScreenCover(isPresented: $showPlayer, onDismiss: onContinue) {
            PlayerView(topic: .area(board?.photos.first?.area ?? .finances),
                       title: board?.title ?? "", length: .three, photoKey: "lake")
        }
    }
}

// MARK: - Página comum do onboarding

/// Título no alto, conteúdo, botões no pé (como nos esboços).
struct OnboardingPage<Content: View, Bottom: View>: View {
    var scrolls: Bool = false
    @ViewBuilder let content: () -> Content
    @ViewBuilder let bottom: () -> Bottom

    init(scrolls: Bool = false, @ViewBuilder content: @escaping () -> Content, @ViewBuilder bottom: @escaping () -> Bottom) {
        self.scrolls = scrolls
        self.content = content
        self.bottom = bottom
    }

    var body: some View {
        VStack(spacing: 0) {
            if scrolls {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) { content() }
                        .padding(.horizontal, 20)
                        .padding(.top, 58)
                        .padding(.bottom, 16)
                }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    content()
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 22)
                .padding(.top, 58)
            }
            VStack(spacing: 6) { bottom() }
                .padding(.horizontal, Metrics.screenPadding)
                .padding(.bottom, Metrics.bottomExtra)
        }
    }
}
