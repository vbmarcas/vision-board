import SwiftUI
import LumeaCore

/// Meta nova, pelo "+". Três telas (rodadas 8a e 10):
/// 1. O sonho: o campo, as ideias que ligam e desligam e a área achada enquanto ela escreve ("Área: Estudos · trocar").
/// 2. "Seu plano" (a mesma peça da tela 10 do onboarding), com "Em quanto tempo?" e "Salvar".
/// 3. "Pronto": a meta já está guardada, e o mural dela sai montado sozinho, sem pergunta.
/// O apelido o app sugere, como antes (dá para mudar no Editar da meta).
enum NewGoalStep: Int, CaseIterable {
    case dream, plan, ready
}

@MainActor
@Observable
final class NewGoalState {
    var step: NewGoalStep
    var dream = ""
    /// A área achada pelas palavras do sonho, ou a que ela tocou.
    var area: LifeArea?
    /// Ela tocou numa área: a detecção para de trocar sozinha.
    var areaByHand = false
    var horizon: AIHorizon = .year
    var choice: PlanChoice?
    /// A meta já guardada (a tela "Pronto").
    var goal: Goal?

    init(step: NewGoalStep = .dream) { self.step = step }
}

struct NewGoalFlow: View {
    @Environment(AppModel.self) private var model
    @State private var state: NewGoalState
    /// "Ver minha meta", na última tela.
    let onOpenGoal: (Goal) -> Void
    let onClose: () -> Void

    init(start: NewGoalStep = .dream, onOpenGoal: @escaping (Goal) -> Void, onClose: @escaping () -> Void) {
        _state = State(initialValue: NewGoalState(step: start))
        self.onOpenGoal = onOpenGoal
        self.onClose = onClose
    }

    var body: some View {
        ZStack(alignment: .top) {
            Palette.background.ignoresSafeArea()
            content.transition(.opacity)
            HStack(spacing: 14) {
                if state.step == .plan {
                    GlassCircleButton(systemImage: "chevron.left", label: "Voltar", plain: true) { state.step = .dream }
                }
                StepsBar(done: state.step.rawValue + 1, total: NewGoalStep.allCases.count)
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true, action: onClose)
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
        }
        .animation(.easeInOut(duration: 0.25), value: state.step)
        .keyboardOKBar()
        .task { prepareDemoIfNeeded() }
    }

    @ViewBuilder
    private var content: some View {
        switch state.step {
        case .dream: NewGoalDreamScreen(state: state) { openPlan() }
        case .plan: NewGoalPlanScreen(state: state, onSave: { save(withSteps: true) }, onLater: { save(withSteps: false) })
        case .ready:
            if let goal = state.goal { NewGoalReadyScreen(goal: goal) { onOpenGoal(goal) } }
        }
    }

    /// Para "Seu plano": a escolha nova quando a área mudou (ou ainda não existe). Na mesma área, o que ela já marcou
    /// fica; sem nada marcado, o foco segue o sonho (ela pode ter mudado o texto).
    private func openPlan() {
        guard let area = state.area else { return }
        if state.choice?.area != area || state.choice?.picks.isEmpty == true {
            state.choice = PlanChoice.start(dream: state.dream, area: area)
        }
        state.step = .plan
    }

    /// Salvar (com os passos marcados) ou "Escolher depois" (a meta fica sem passos).
    private func save(withSteps: Bool) {
        guard var choice = state.choice else { return }
        if !withSteps { choice.picks = [] }
        let dream = state.dream.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !dream.isEmpty else { return }
        // 8a.1, item 8: o prazo escrito no sonho manda; ele cabe no prazo de 1 ano.
        let horizon: AIHorizon = PlanEngine.writtenDeadline(dream: dream, today: model.today) != nil ? .year : state.horizon
        let goal = model.makeGoal(dream: dream, horizon: horizon, choice: choice)
        if model.isDemo || model.addGoal(goal) {
            state.goal = model.goal(goal.id) ?? goal
            state.step = .ready
        }
    }

    /// Fotos das telas (modo de demonstração): "Seu plano" já montado, com 2 passos marcados, e "Pronto".
    private func prepareDemoIfNeeded() {
        if model.isDemo, state.step == .ready { state.goal = model.goal(DemoContent.trainGoalID) }
        guard model.isDemo, state.step == .plan, state.choice == nil else { return }
        state.dream = model.language == .ptBR ? "Me sentir leve e com energia" : "Feel light and full of energy"
        state.area = .healthAndBody
        state.horizon = .sixMonths
        var choice = PlanChoice.start(dream: state.dream, area: .healthAndBody)
        let groups = PlanEngine.suggestions(for: choice)
        for step in [groups.all(.daily).first, groups.all(.once).first].compactMap({ $0 }) {
            choice.toggle(step, language: model.language)
        }
        state.choice = choice
    }
}

// MARK: - 1 · Sonho

struct NewGoalDreamScreen: View {
    @Environment(AppModel.self) private var model
    @Bindable var state: NewGoalState
    let onContinue: () -> Void
    @State private var showAreas = false

    var body: some View {
        let empty = state.dream.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        // Rola: com o teclado aberto, o campo e o Continuar cabem mesmo no iPhone pequeno (item 62).
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: "Qual é o seu novo sonho?", subtitle: "Escreva do seu jeito. Uma frase basta.")
            TextField("", text: $state.dream, axis: .vertical)
                .font(Typo.sans(16))
                .foregroundStyle(Palette.ink)
                .lineSpacing(5)
                .lineLimit(3...6)
                .returnClosesKeyboard($state.dream)
                .padding(16)
                .frame(minHeight: 120, alignment: .topLeading)
                .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Palette.accent, lineWidth: 1.5))
                .accessibilityLabel(Text("Seu sonho"))
                .padding(.top, 22)
            Text("Ideias para tocar").capsLabel(12.5, color: Palette.muted).padding(.top, 18)
            FlowLayout(spacing: 8) {
                ForEach(ideas, id: \.self) { idea in
                    // Item 63: cada ideia liga e desliga; as ligadas entram no texto, sem apagar o dela.
                    let on = DreamIdeaText.contains(L(idea), in: state.dream)
                    Button {
                        state.dream = DreamIdeaText.toggle(L(idea), in: state.dream)
                    } label: {
                        Chip(title: L(idea), isOn: on)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.top, 8)
            if let area = state.area, !showAreas {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("Área: \(model.areaName(area))").font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
                    Button { showAreas = true } label: {
                        Text("trocar").font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.accent)
                            .frame(minWidth: 44, minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(Text("Trocar a área"))
                    Spacer(minLength: 0)
                }
                .padding(.top, 18)
            } else if !empty || showAreas {
                // Sem área achada: os chips de área aqui mesmo, e o Continuar espera a escolha.
                Text("Área").capsLabel(12.5, color: Palette.muted).padding(.top, 18)
                FlowLayout(spacing: 8) {
                    ForEach(LifeArea.allCases, id: \.self) { area in
                        let on = state.area == area
                        Button {
                            state.area = area
                            state.areaByHand = true
                            showAreas = false
                        } label: {
                            Chip(title: model.areaName(area), isOn: on).frame(minHeight: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                .padding(.top, 8)
            }
        } bottom: {
            let ready = !empty && state.area != nil
            WideButton(title: "Continuar", action: onContinue)
                .disabled(!ready)
                .opacity(ready ? 1 : 0.5)
        }
        // A área é achada enquanto ela escreve (até ela tocar numa).
        .onChange(of: state.dream) { _, dream in
            guard !state.areaByHand else { return }
            state.area = PlanEngine.detectArea(dream: dream)
        }
    }

    /// As ideias da área achada; sem área ainda, uma de cada área.
    private var ideas: [String] {
        if let area = state.area { return DreamIdeas.ideas(for: area) }
        return LifeArea.allCases.compactMap { DreamIdeas.ideas(for: $0).first }
    }
}

// MARK: - 2 · Seu plano

struct NewGoalPlanScreen: View {
    @Bindable var state: NewGoalState
    let onSave: () -> Void
    let onLater: () -> Void

    var body: some View {
        OnboardingPage(scrolls: true) {
            if state.choice != nil {
                PlanPickerContent(choice: choice, dream: state.dream, horizon: $state.horizon)
            }
        } bottom: {
            let ready = state.choice?.canContinue ?? false
            WideButton(title: "Salvar", action: onSave)
                .disabled(!ready)
                .opacity(ready ? 1 : 0.5)
            TextLink(title: "Escolher depois", action: onLater)
        }
    }

    private var choice: Binding<PlanChoice> {
        Binding(get: { state.choice ?? PlanChoice(area: state.area ?? .finances) }, set: { new in
            // 8a.1, item 7: a área trocada aqui vale na tela 1 (voltar e avançar não apaga o que ela marcou).
            if new.area != state.area {
                state.area = new.area
                state.areaByHand = true
            }
            state.choice = new
        })
    }
}

// MARK: - 3 · Pronto

/// A meta está guardada, e o mural dela já sai montado com as fotos do assunto (rodada 10). Ela troca as fotos ou segue.
/// No plano grátis não há mural pronto por meta: um convite discreto, sem travar o caminho.
struct NewGoalReadyScreen: View {
    @Environment(AppModel.self) private var model
    let goal: Goal
    let onOpenGoal: () -> Void
    @State private var phase: Phase = .making
    @State private var importing = false
    @State private var showPaywall = false
    @State private var viewing: BoardsToView?
    /// "Trocar as fotos" não achou outras do assunto.
    @State private var noOtherPhotos = false

    enum Phase: Equatable {
        case making
        case board(UUID)
        /// Não saiu mural: faltam fotos dela na área, ou ele seria igual a outro.
        case needsPhotos(AppModel.GenerationResult)
        case freePlan
    }

    var body: some View {
        OnboardingPage(scrolls: true) {
            if goal.plan.isEmpty {
                ScreenHeading(title: "Sua meta está pronta", subtitle: "Os passos, você escolhe quando quiser.")
            } else {
                ScreenHeading(title: "Sua meta está pronta", subtitle: "Os passos aparecem em Hoje, na hora de cada um.")
            }
            content.padding(.top, 22)
        } bottom: {
            WideButton(title: "Ver minha meta", action: onOpenGoal)
                .accessibilityIdentifier("pronto.ver-meta")
        }
        .task {
            guard phase == .making else { return }
            // A espera curta deixa ver que o mural está sendo montado (a conta é rápida).
            try? await Task.sleep(for: .milliseconds(500))
            make()
        }
        .onChange(of: model.snapshot.userPhotos.count) { _, _ in
            if case .needsPhotos = phase { make() }
        }
        .albumImportFlow(isPresented: $importing)
        .fullScreenCover(item: $viewing) { BoardViewer($0).environment(model) }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallScreen(onClose: { showPaywall = false }, onFree: { showPaywall = false }, onStartTrial: {
                showPaywall = false
                make()
            })
            .environment(model)
        }
    }

    @ViewBuilder private var content: some View {
        switch phase {
        case .making:
            VStack(spacing: 14) {
                ProgressView().controlSize(.large).tint(Palette.accent)
                Text("Montando o mural desta meta…").font(Typo.sans(14.5)).foregroundStyle(Palette.muted)
            }
            .frame(maxWidth: .infinity, minHeight: 300)
            .accessibilityElement(children: .combine)
        case .board(let id):
            if let board = model.snapshot.boards.first(where: { $0.id == id }) { ready(board) }
        case .needsPhotos(let result):
            VStack(alignment: .leading, spacing: 14) {
                if result.repeated > 0 {
                    Text("Com as fotos que você tem, sairia um mural igual a outro que já está em Murais.")
                        .font(Typo.sans(16)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    MissingPhotosText(areas: result.missingPhotos == 0 ? [goal.area] : [], missing: result.missingPhotos)
                }
                WideButton(title: "Adicionar fotos", icon: "photo.badge.plus", style: .outline) { importing = true }
                if model.boardPhotos == .onlyMine {
                    TextLink(title: "Incluir as do \(AppIdentity.name)", color: Palette.accent) {
                        model.setBoardPhotos(.mixed)
                        make()
                    }
                }
            }
        case .freePlan:
            VStack(alignment: .leading, spacing: 4) {
                Text("Um mural pronto para cada meta é do plano completo.")
                    .font(Typo.sans(14.5)).foregroundStyle(Palette.muted)
                Button { showPaywall = true } label: {
                    Text("Ver planos").font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .card()
        }
    }

    private func ready(_ board: Board) -> some View {
        VStack(spacing: 0) {
            Button { viewing = BoardsToView(boards: [board], start: board.id) } label: {
                Collage(board: board, gap: 3, cornerRadius: 0, padding: 0)
                    .frame(maxWidth: .infinity)
                    .frame(height: 330)
                    .clipShape(RoundedRectangle(cornerRadius: Metrics.cardRadius, style: .continuous))
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(Text("Abrir o mural"))
            .accessibilityIdentifier("pronto.mural")
            if let phrase = board.affirmation {
                Text(verbatim: phrase).font(Typo.serifItalic(16)).foregroundStyle(Palette.accent)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
            }
            Group {
                if noOtherPhotos {
                    Text("Não há outras fotos para este mural.").font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                        .frame(minHeight: 44)
                } else {
                    TextLink(title: "Trocar as fotos", color: Palette.accent) {
                        guard !model.isDemo else { return }
                        withAnimation(.easeOut(duration: 0.25)) { noOtherPhotos = !model.remountBoard(board.id) }
                    }
                }
            }
            .padding(.top, 4)
        }
        .transition(.opacity)
    }

    private func make() {
        let next: Phase
        if model.isDemo {
            next = model.todayBoard.map { .board($0.id) } ?? .freePlan
        } else if let result = model.makeBoard(forGoal: goal.id) {
            next = result.ids.first.map { .board($0) } ?? .needsPhotos(result)
        } else {
            next = .freePlan
        }
        withAnimation(.easeOut(duration: 0.25)) { phase = next }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}
