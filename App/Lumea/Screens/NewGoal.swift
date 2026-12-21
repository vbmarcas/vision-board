import SwiftUI
import LumeaCore

/// Meta nova pelo "+" de Metas (item 15, decisão 34): sonho, área, prazo, plano e revisão.
/// Usa as mesmas peças do onboarding (cartão do plano, consentimento da IA, plano B).
enum NewGoalStep: Int, CaseIterable {
    case dream, area, deadline, plan, review
}

@MainActor
@Observable
final class NewGoalState {
    var step: NewGoalStep
    var dream = ""
    var area: LifeArea?
    var horizon: AIHorizon = .year
    var goal: Goal?
    var isBuilding = false
    var refusal: String?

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
                    GlassCircleButton(systemImage: "chevron.left", label: "Voltar", plain: true) { back() }
                }
                StepsBar(done: state.step.rawValue + 1, total: NewGoalStep.allCases.count)
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true, action: onClose)
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
        }
        .animation(.easeInOut(duration: 0.25), value: state.step)
        .keyboardOKBar()
        .task { await prepareDemoIfNeeded() }
    }

    @ViewBuilder
    private var content: some View {
        switch state.step {
        case .dream: NewGoalDreamScreen(state: state) { go(.area) }
        case .area: NewGoalAreaScreen(state: state) { go(.deadline) }
        case .deadline: NewGoalDeadlineScreen(state: state) { buildPlan(); go(.plan) }
        case .plan: NewGoalPlanScreen(state: state) { go(.review) }
        case .review: NewGoalReviewScreen(state: state) { save() }
        }
    }

    private func go(_ step: NewGoalStep) { state.step = step }

    private func back() {
        guard let previous = NewGoalStep(rawValue: state.step.rawValue - 1) else { return }
        state.step = previous
    }

    /// Plano pelo motor de personalização (sem IA, decisão 36): na hora, no iPhone, nunca trava.
    func buildPlan() {
        guard let area = state.area else { return }
        state.refusal = nil
        state.goal = model.makeGoal(dream: state.dream, area: area, horizon: state.horizon)
    }

    private func save() {
        guard var goal = state.goal else { return }
        goal.text = goal.text.trimmingCharacters(in: .whitespacesAndNewlines)
        goal.nickname = GoalNickname.clean(goal.nickname)
        goal.plan.recurringActions.removeAll { $0.title.trimmingCharacters(in: .whitespaces).isEmpty }
        goal.plan.oneTimeActions.removeAll { $0.title.trimmingCharacters(in: .whitespaces).isEmpty }
        guard !goal.text.isEmpty else { return }
        if model.isDemo || model.addGoal(goal) {
            onSaved(model.goal(goal.id) ?? goal)
        }
    }

    /// Foto da tela (modo de demonstração): o formulário no passo do plano montado.
    private func prepareDemoIfNeeded() async {
        guard model.isDemo, state.step == .plan, state.goal == nil else { return }
        state.dream = model.language == .ptBR ? "Me sentir leve e com energia" : "Feel light and full of energy"
        state.area = .healthAndBody
        state.horizon = .ninetyDays
        buildPlan()
    }
}

// MARK: - 1 · Sonho

struct NewGoalDreamScreen: View {
    @Bindable var state: NewGoalState
    let onContinue: () -> Void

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
        } bottom: {
            WideButton(title: "Continuar", action: onContinue)
                .disabled(empty)
                .opacity(empty ? 0.5 : 1)
        }
    }
}

// MARK: - 2 · Área

struct NewGoalAreaScreen: View {
    @Environment(AppModel.self) private var model
    @Bindable var state: NewGoalState
    let onContinue: () -> Void

    var body: some View {
        OnboardingPage {
            ScreenHeading(title: "Em que área da vida ele mora?", subtitle: "Escolha uma. Dá para mudar depois.")
            FlowLayout(spacing: 10) {
                ForEach(LifeArea.allCases, id: \.self) { area in
                    Button { state.area = area } label: {
                        Chip(title: model.areaName(area), isOn: state.area == area)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(state.area == area ? .isSelected : [])
                }
            }
            .padding(.top, 26)
        } bottom: {
            WideButton(title: "Continuar", action: onContinue)
                .disabled(state.area == nil)
                .opacity(state.area == nil ? 0.5 : 1)
        }
    }
}

// MARK: - 3 · Prazo

struct NewGoalDeadlineScreen: View {
    @Bindable var state: NewGoalState
    let onContinue: () -> Void

    var body: some View {
        OnboardingPage {
            ScreenHeading(title: "Em quanto tempo?", subtitle: "O plano se ajusta ao prazo que você escolher.")
            VStack(spacing: 12) {
                option(.ninetyDays, title: "90 dias", detail: "Um passo grande e próximo")
                option(.year, title: "1 ano", detail: "Um sonho maior, com calma")
            }
            .padding(.top, 26)
        } bottom: {
            WideButton(title: "Montar o plano", action: onContinue)
        }
    }

    private func option(_ horizon: AIHorizon, title: LocalizedStringKey, detail: LocalizedStringKey) -> some View {
        let on = state.horizon == horizon
        return Button { state.horizon = horizon } label: {
            HStack(spacing: 14) {
                ZStack {
                    if on {
                        Circle().fill(Color(hex: 0xDDE6DC))
                        Circle().fill(Palette.accent).padding(6)
                    } else {
                        Circle().strokeBorder(Palette.circleOff, lineWidth: 1.5)
                    }
                }
                .frame(width: 22, height: 22)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.sans(15.5, .semibold))
                    Text(detail).font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(Palette.ink)
            .padding(16)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(on ? Palette.accent : Palette.line, lineWidth: on ? 2 : 1.5))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

// MARK: - 4 · Plano montado

struct NewGoalPlanScreen: View {
    @Environment(AppModel.self) private var model
    @Bindable var state: NewGoalState
    let onContinue: () -> Void

    var body: some View {
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: "Seu plano está pronto",
                          subtitle: "Montamos a partir do que você escreveu. Revise no próximo passo.")
            VStack(alignment: .leading, spacing: 12) {
                if state.isBuilding {
                    ProgressView().tint(Palette.accent).frame(maxWidth: .infinity, minHeight: 120)
                }
                if let refusal = state.refusal {
                    Text(verbatim: refusal).font(Typo.sans(14)).foregroundStyle(Palette.muted)
                        .padding(16).frame(maxWidth: .infinity, alignment: .leading).card()
                }
                if let goal = state.goal {
                    GoalPlanCard(goal: goal)
                }
            }
            .padding(.top, 24)
        } bottom: {
            if state.refusal != nil {
                WideButton(title: "Mudar o sonho") { state.step = .dream }
            } else {
                WideButton(title: "Revisar", action: onContinue)
                    .disabled(state.goal == nil)
                    .opacity(state.goal == nil ? 0.5 : 1)
            }
        }
    }
}

// MARK: - 5 · Revisar e salvar

struct NewGoalReviewScreen: View {
    @Environment(AppModel.self) private var model
    @Bindable var state: NewGoalState
    let onSave: () -> Void

    var body: some View {
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: "Revise antes de salvar", subtitle: "Mude o que quiser. Tudo continua editável depois.")
            if state.goal != nil {
                VStack(alignment: .leading, spacing: 18) {
                    field("Apelido", hint: "Até 2 palavras, aparece no Hoje e nos widgets") {
                        TextField(model.areaName(state.area ?? .finances), text: nickname)
                            .accessibilityIdentifier("meta.apelido")
                    }
                    field("Meta", hint: nil) {
                        TextField("", text: goalBinding(\.text), axis: .vertical).lineLimit(2...4)
                            .returnClosesKeyboard(goalBinding(\.text))
                    }
                    if !(state.goal?.plan.recurringActions.isEmpty ?? true) {
                        Text("Hábitos").capsLabel(12, color: Palette.muted)
                        ForEach(Array((state.goal?.plan.recurringActions ?? []).enumerated()), id: \.element.id) { i, _ in
                            editableRow(text: habitTitle(i)) { _ = state.goal?.plan.recurringActions.remove(at: i) }
                        }
                    }
                    Text("Tarefas").capsLabel(12, color: Palette.muted)
                    ForEach(Array((state.goal?.plan.oneTimeActions ?? []).enumerated()), id: \.element.id) { i, _ in
                        editableRow(text: taskTitle(i)) { _ = state.goal?.plan.oneTimeActions.remove(at: i) }
                    }
                    Button {
                        state.goal?.plan.oneTimeActions.append(OneTimeAction(title: ""))
                    } label: {
                        Label { Text("Adicionar tarefa").font(Typo.sans(14, .semibold)) } icon: {
                            Image(systemName: "plus").font(.system(size: 15))
                        }
                        .foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 22)
            }
        } bottom: {
            let empty = (state.goal?.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            WideButton(title: "Salvar meta", action: onSave)
                .disabled(empty)
                .opacity(empty ? 0.5 : 1)
        }
    }

    private var nickname: Binding<String> {
        Binding(get: { state.goal?.nickname ?? "" },
                set: { state.goal?.nickname = String($0.prefix(GoalNickname.maxLength)) })
    }

    private func goalBinding(_ path: WritableKeyPath<Goal, String>) -> Binding<String> {
        Binding(get: { state.goal?[keyPath: path] ?? "" }, set: { state.goal?[keyPath: path] = $0 })
    }

    private func habitTitle(_ i: Int) -> Binding<String> {
        Binding(get: { state.goal?.plan.recurringActions[safe: i]?.title ?? "" },
                set: { if state.goal?.plan.recurringActions.indices.contains(i) == true { state.goal?.plan.recurringActions[i].title = $0 } })
    }

    private func taskTitle(_ i: Int) -> Binding<String> {
        Binding(get: { state.goal?.plan.oneTimeActions[safe: i]?.title ?? "" },
                set: { if state.goal?.plan.oneTimeActions.indices.contains(i) == true { state.goal?.plan.oneTimeActions[i].title = $0 } })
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

    private func editableRow(text: Binding<String>, onRemove: @escaping () -> Void) -> some View {
        HStack(spacing: 10) {
            TextField("", text: text, axis: .vertical)
                .font(Typo.sans(15))
                .foregroundStyle(Palette.ink)
                .returnClosesKeyboard(text)
            Button(action: onRemove) {
                Image(systemName: "minus.circle").font(.system(size: 18)).foregroundStyle(Palette.muted)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text("Remover"))
        }
        .padding(.leading, 14)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.line, lineWidth: 1.5))
    }
}

extension Array {
    subscript(safe index: Int) -> Element? { indices.contains(index) ? self[index] : nil }
}
