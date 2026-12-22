import SwiftUI
import LumeaCore

/// Meta nova pelo "+" de Metas. Rodada 8a (item 76): 2 telas no lugar das 5.
/// 1. O sonho: o campo, as ideias que ligam e desligam e a área achada enquanto ela escreve ("Área: Estudos · trocar").
/// 2. "Seu plano" (a mesma peça da tela 10 do onboarding), com "Em quanto tempo?" e "Salvar".
/// O apelido o app sugere, como antes (dá para mudar no Editar da meta). Depois de salvar, tudo segue como estava.
enum NewGoalStep: Int, CaseIterable {
    case dream, plan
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

    init(step: NewGoalStep = .dream) { self.step = step }
}

struct NewGoalFlow: View {
    @Environment(AppModel.self) private var model
    @State private var state: NewGoalState
    /// Chamado ao salvar, com a meta já guardada (Metas abre "Gerar murais com esta meta?").
    let onSaved: (Goal) -> Void
    let onClose: () -> Void

    init(start: NewGoalStep = .dream, onSaved: @escaping (Goal) -> Void, onClose: @escaping () -> Void) {
        _state = State(initialValue: NewGoalState(step: start))
        self.onSaved = onSaved
        self.onClose = onClose
    }

    var body: some View {
        ZStack(alignment: .top) {
            Palette.background.ignoresSafeArea()
            content.transition(.opacity)
            HStack(spacing: 14) {
                if state.step != .dream {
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
            onSaved(model.goal(goal.id) ?? goal)
        }
    }

    /// Foto da tela (modo de demonstração): "Seu plano" já montado, com 2 passos marcados.
    private func prepareDemoIfNeeded() {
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

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}
