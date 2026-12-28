import SwiftUI
import LumeaCore

/// Revisão da semana (rodada 4b, item 24): como foi cada meta, o que atrapalhou e os ajustes.
/// Frases do motor de personalização (`revisao.json`), sem IA. Textos da tela PROVISÓRIOS, para o Redator revisar.
enum ReviewStep: Int, CaseIterable {
    case week, motive, adjust, done
}

struct WeeklyReviewFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var step: ReviewStep
    /// Motivo escolhido (`ReviewLibrary.motiveIDs`, ou "nada").
    @State private var motive: String?
    /// Escolha de cada hábito (pelo id). Sem escolha: manter.
    @State private var choices: [UUID: WeeklyReview.Choice] = [:]
    /// Hábito com o campo "Trocar a ação" aberto.
    @State private var renaming: Set<UUID> = []

    static let nothing = "nada"
    /// Ordem dos motivos na tela; "nada" primeiro.
    static let motives = [nothing, "tempo", "cansaco", "esqueci", "motivacao", "saude", "dinheiro", "outro"]

    init(start: ReviewStep = .week, motive: String? = nil) {
        _step = State(initialValue: start)
        _motive = State(initialValue: motive)
    }

    var body: some View {
        ZStack(alignment: .top) {
            Palette.background.ignoresSafeArea()
            content.transition(.opacity)
            HStack(spacing: 14) {
                if step != .week && step != .done {
                    GlassCircleButton(systemImage: "chevron.left", label: "Voltar", plain: true) { back() }
                }
                StepsBar(done: step.rawValue + 1, total: ReviewStep.allCases.count)
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
        }
        .animation(.easeInOut(duration: 0.25), value: step)
        .keyboardOKBar()
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .week: weekStep
        case .motive: motiveStep
        case .adjust: adjustStep
        case .done: doneStep
        }
    }

    private func back() {
        guard let previous = ReviewStep(rawValue: step.rawValue - 1) else { return }
        step = previous
    }

    // MARK: - 1 · Como foi

    private var weekStep: some View {
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: "Como foi a sua semana", subtitle: "Pelo que você marcou em cada meta.")
            VStack(spacing: 12) {
                // 8a.1, item 13: sem as concluídas e as sem hábito.
                ForEach(WeeklyReview.goals(model.goals, today: model.today)) { goal in
                    goalWeekCard(goal, week: WeeklyReview.week(of: goal, today: model.today))
                }
            }
            .padding(.top, 22)
        } bottom: {
            WideButton(title: "Continuar") { step = .motive }
                .accessibilityIdentifier("revisao.continuar")
        }
    }

    private func goalWeekCard(_ goal: Goal, week: WeeklyReview.GoalWeek) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: goal.shortName(model.language))
                    .font(Typo.sans(15.5, .semibold)).foregroundStyle(Palette.ink)
                    .lineLimit(1)
                Spacer(minLength: 8)
                if let band = week.band {
                    bandLabel(band)
                } else if let monthDone = monthDone(week) {
                    // Só hábito mensal (ex.: guardar por mês): o Core não dá faixa da semana; vale a parcela do mês.
                    seal(monthDone ? "Mês em dia" : "Para este mês", strong: monthDone)
                }
            }
            ForEach(week.habits) { habit in
                VStack(alignment: .leading, spacing: 5) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(verbatim: habit.title).font(Typo.sans(13.5)).foregroundStyle(Palette.ink).lineLimit(1)
                        Spacer(minLength: 8)
                        Text(verbatim: habitCount(habit, in: goal))
                            .font(Typo.sans(12.5)).foregroundStyle(Palette.muted).lineLimit(1).fixedSize()
                    }
                    ProgressLine(value: habit.rate, height: 5)
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(16)
    }

    private func bandLabel(_ band: ReviewLibrary.Band) -> some View {
        let text: LocalizedStringKey = switch band {
        case .weak: "Pesou um pouco"
        case .medium: "No caminho"
        case .strong, .strongUp: "Semana forte"
        }
        return seal(text, strong: band != .weak)
    }

    /// Parcela do mês marcada? `nil` quando a meta não tem hábito mensal.
    private func monthDone(_ week: WeeklyReview.GoalWeek) -> Bool? {
        let monthly = week.habits.filter { $0.frequency == .monthly }
        return monthly.isEmpty ? nil : monthly.allSatisfy { $0.done >= $0.expected }
    }

    private func seal(_ text: LocalizedStringKey, strong: Bool) -> some View {
        Text(text)
            .font(Typo.sans(11.5, .semibold))
            .foregroundStyle(strong ? Palette.accent : Palette.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Palette.soft, in: Capsule())
    }

    /// "2 de 3 nesta semana", "4 de 5 dias", "R$ 3.500 de R$ 9.000".
    private func habitCount(_ habit: WeeklyReview.HabitWeek, in goal: Goal) -> String {
        switch habit.frequency {
        case .daily:
            return String(localized: "\(habit.done) de \(habit.expected) dias")
        case .weekly:
            return String(localized: "\(habit.done) de \(habit.expected) nesta semana")
        case .monthly:
            guard let action = goal.plan.recurringActions.first(where: { $0.id == habit.id }) else { return "" }
            return GoalTexts.detail(for: action, today: model.today, language: model.language)
        }
    }

    // MARK: - 2 · O que atrapalhou

    private var motiveStep: some View {
        OnboardingPage {
            ScreenHeading(title: "O que mais pesou nesta semana",
                          subtitle: "Escolha uma opção. Ela ajuda a sugerir o próximo passo.")
            FlowLayout(spacing: 10) {
                ForEach(Self.motives, id: \.self) { id in
                    Button { motive = id } label: { Chip(title: motiveName(id), isOn: motive == id) }
                        .buttonStyle(PressStyle())
                }
            }
            .padding(.top, 24)
        } bottom: {
            WideButton(title: "Continuar") { step = .adjust }
                .disabled(motive == nil)
                .opacity(motive == nil ? 0.5 : 1)
        }
    }

    private func motiveName(_ id: String) -> String {
        switch id {
        case Self.nothing: String(localized: "Nada em especial")
        case "tempo": String(localized: "Pouco tempo")
        case "cansaco": String(localized: "Cansaço")
        case "esqueci": String(localized: "Esqueci")
        case "motivacao": String(localized: "Pouca motivação")
        case "saude": String(localized: "Saúde")
        case "dinheiro": String(localized: "Dinheiro")
        default: String(localized: "Outra coisa")
        }
    }

    // MARK: - 3 · Ajustes

    /// Metas com hábito diário ou semanal (o mensal de valor fica como está).
    private var reviewable: [(goal: Goal, week: WeeklyReview.GoalWeek)] {
        WeeklyReview.goals(model.goals, today: model.today)
            .map { (goal: $0, week: WeeklyReview.week(of: $0, today: model.today)) }
            .filter { !$0.week.adjustable.isEmpty }
    }

    private var adjustStep: some View {
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: "Ajustes para a próxima semana", subtitle: "Aceite só o que fizer sentido para você.")
            VStack(spacing: 12) {
                let items = reviewable
                if items.isEmpty {
                    Text("Nada para ajustar por agora.")
                        .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                }
                ForEach(items, id: \.goal.id) { item in
                    adjustCard(item.goal, week: item.week)
                }
            }
            .padding(.top, 22)
        } bottom: {
            WideButton(title: "Concluir") { finish() }
                .accessibilityIdentifier("revisao.concluir")
        }
    }

    private func adjustCard(_ goal: Goal, week: WeeklyReview.GoalWeek) -> some View {
        let motiveID = motive == Self.nothing ? nil : motive
        let response = model.reviewSuggestion(for: goal, motiveID: motiveID)
        return VStack(alignment: .leading, spacing: 12) {
            Text(verbatim: goal.shortName(model.language)).capsLabel(11.5, color: Palette.accent)
            if let text = response?.suggestion {
                Text(verbatim: text)
                    .font(Typo.serifItalic(17)).foregroundStyle(Palette.ink)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(week.adjustable) { habit in
                habitAdjustment(habit, suggested: WeeklyReview.suggestedTimes(for: habit, in: response))
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(16)
    }

    private func habitAdjustment(_ habit: WeeklyReview.HabitWeek, suggested: Int?) -> some View {
        let choice = choices[habit.id] ?? .keep
        return VStack(alignment: .leading, spacing: 8) {
            Rectangle().fill(Palette.line).frame(height: 1)
            HStack(alignment: .firstTextBaseline) {
                Text(verbatim: habit.title).font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
                Spacer(minLength: 8)
                Text(verbatim: frequencyText(habit.frequency, times: habit.timesPerPeriod))
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted).fixedSize()
            }
            if let suggested {
                Text("Sugestão: \(frequencyText(habit.frequency, times: suggested))")
                    .font(Typo.sans(13)).foregroundStyle(Palette.ink)
                HStack(spacing: 8) {
                    choiceButton("Aceitar", isOn: choice == .times(suggested)) {
                        choices[habit.id] = .times(suggested)
                        renaming.remove(habit.id)
                    }
                    choiceButton("Manter", isOn: choice == .keep) {
                        choices[habit.id] = .keep
                        renaming.remove(habit.id)
                    }
                }
            }
            if renaming.contains(habit.id) {
                TextField(String(localized: "Nova ação"), text: renameBinding(habit))
                    .font(Typo.sans(14.5))
                    .padding(12)
                    .background(Palette.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.accent, lineWidth: 1.2))
                    .accessibilityLabel(Text("Nova ação"))
                Button {
                    renaming.remove(habit.id)
                    choices[habit.id] = .keep
                } label: {
                    Text("Manter a ação").font(Typo.sans(13, .medium)).foregroundStyle(Palette.muted)
                        .frame(minHeight: 36)
                }
                .buttonStyle(PressStyle())
            } else {
                Button {
                    renaming.insert(habit.id)
                    choices[habit.id] = .rename(habit.title)
                } label: {
                    Text("Trocar a ação").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 36)
                }
                .buttonStyle(PressStyle())
            }
        }
    }

    private func renameBinding(_ habit: WeeklyReview.HabitWeek) -> Binding<String> {
        Binding {
            if case .rename(let title) = choices[habit.id] { return title }
            return habit.title
        } set: { choices[habit.id] = .rename($0) }
    }

    private func choiceButton(_ title: LocalizedStringKey, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isOn { Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)) }
                Text(title).font(Typo.sans(13.5, .medium))
            }
            .foregroundStyle(isOn ? Color.white : Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(isOn ? Palette.accent : Palette.background, in: Capsule())
            .overlay(Capsule().stroke(isOn ? Palette.accent : Palette.line, lineWidth: 1.5))
            .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// "3x por semana", "todo dia".
    private func frequencyText(_ frequency: RecurrenceFrequency, times: Int) -> String {
        switch frequency {
        case .daily: times > 1 ? String(localized: "\(times)x por dia") : String(localized: "todo dia")
        case .weekly: String(localized: "\(times)x por semana")
        case .monthly: times > 1 ? String(localized: "\(times)x por mês") : String(localized: "todo mês")
        }
    }

    private func finish() {
        model.finishReview(choices)
        step = .done
    }

    // MARK: - 4 · Pronto

    private var doneStep: some View {
        OnboardingPage {
            Spacer(minLength: 60)
            IconBadge(systemImage: "checkmark", size: 64, iconSize: 26)
                .frame(maxWidth: .infinity)
            ScreenHeading(title: "Semana revista", subtitle: "Seu plano da próxima semana está pronto.",
                          alignment: .center)
                .padding(.top, 20)
        } bottom: {
            // Ela abre de Hoje ou de Metas: o fim só fecha e deixa a pessoa onde estava (rodada 10).
            WideButton(title: "Pronto") { dismiss() }
                .accessibilityIdentifier("revisao.pronto")
        }
    }
}
