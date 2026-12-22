import SwiftUI
import LumeaCore

/// Rodada 8a (decisão 53, item 75): "Seu plano", uma peça só para os 2 lugares (tela 10 do onboarding e o "+" de
/// Metas) e para o Editar da meta. A regra fica no Core (`PlanChoice`, `PlanEngine`); aqui só a tela.
///
/// De cima para baixo: "Seu plano" e o sonho dela (numa linha própria), a área e os focos com "trocar", o prazo
/// (só no "+"), "Onde você está hoje?" e os 4 grupos. O rodapé (Continuar ou Salvar, e "Escolher depois") é de quem
/// usa a peça, dentro do `OnboardingPage`, que já o deixa fixo.
struct PlanPickerContent: View {
    @Environment(AppModel.self) private var model
    @Binding var choice: PlanChoice
    let dream: String
    /// Só no "+" de Metas: "Em quanto tempo?". No onboarding, 1 ano.
    var horizon: Binding<AIHorizon>? = nil
    /// O cabeçalho "Seu plano" (o Editar já tem o dele).
    var showsHeading = true
    /// 8a.1, item 6: no onboarding, "trocar" muda só o foco (a área vem da tela 2 e os murais já estão prontos).
    var allowsAreaChange = true

    @State private var switching = false
    @State private var expanded: Set<PlanGroup> = []
    @State private var warning: PlanGroup?
    @State private var writing: PlanGroup?
    /// O passo que nasceu da 1ª letra em "+ Escrever o meu" (8a.1, item 1: tudo grava na hora).
    @State private var writingID: UUID?
    @State private var draft = ""
    @State private var editing: UUID?
    @State private var editDraft = ""
    @State private var whenFor: UUID?
    @State private var whenDraft = ""
    @FocusState private var focusedField: Field?

    /// 8a.1, item 2: cada campo com a sua identidade; fechar só vale para o campo que perdeu o foco.
    private enum Field: Hashable {
        case own(PlanGroup)
        case edit(UUID)
        case when(UUID)
    }

    init(choice: Binding<PlanChoice>, dream: String, horizon: Binding<AIHorizon>? = nil, showsHeading: Bool = true,
         allowsAreaChange: Bool = true) {
        _choice = choice
        self.dream = dream
        self.horizon = horizon
        self.showsHeading = showsHeading
        self.allowsAreaChange = allowsAreaChange
    }

    /// 8a.1, item 8: o prazo escrito no sonho manda (no lugar das 3 opções).
    private var writtenDeadline: Deadline? {
        dream.isEmpty ? nil : PlanEngine.writtenDeadline(dream: dream, today: model.today)
    }

    var body: some View {
        let groups = PlanEngine.suggestions(for: choice)
        let content = PlanEngine.content(choice.area)
        VStack(alignment: .leading, spacing: 0) {
            if showsHeading {
                ScreenHeading(title: "Seu plano")
                if !dream.isEmpty {
                    Text("Seu sonho").capsLabel(11.5, color: Palette.muted).padding(.top, 14)
                    Text(verbatim: dream)
                        .font(Typo.serif(20)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)
                }
                Text("Escolha por onde começar.").font(Typo.sans(14.5)).foregroundStyle(Palette.muted)
                    .padding(.top, 10)
            }
            areaLine(content).padding(.top, 18)
            if !choice.recognized && !content.focuses.isEmpty {
                focusChips(content).padding(.top, 10)
            }
            if let deadline = writtenDeadline, horizon != nil {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Em quanto tempo?").capsLabel(12, color: Palette.muted)
                    Text("Até \(PlanEngine.monthText(deadline, model.language))")
                        .font(Typo.sans(15, .semibold)).foregroundStyle(Palette.ink)
                }
                .padding(.top, 24)
            } else if let horizon {
                horizonPicker(horizon).padding(.top, 24)
            }
            if !content.levels.isEmpty {
                levelPicker(content).padding(.top, 24)
            }
            Text("Escolha seus passos").capsLabel(12.5, color: Palette.muted).padding(.top, 26)
            Text("Marque os que cabem na sua rotina. Dá para mudar o texto.")
                .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            if choice.focuses.isEmpty {
                Text("Não achou o seu? Escreva do seu jeito.")
                    .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            ForEach(PlanGroup.allCases, id: \.self) { group in
                groupCard(group, groups: groups).padding(.top, 14)
            }
        }
        .sheet(isPresented: $switching) {
            PlanAreaSheet(choice: $choice, allowsAreaChange: allowsAreaChange).environment(model)
        }
        .onChange(of: focusedField) { old, new in
            if let old, old != new { close(old) }
        }
        // 8a.1, item 4: o passo calculado pelo sonho segue o prazo e a área.
        .onAppear { refreshCalculated() }
        .onChange(of: horizon?.wrappedValue) { _, _ in refreshCalculated() }
        .onChange(of: choice.area) { _, _ in refreshCalculated() }
    }

    /// O passo com valor ("Guardar R$ 834 por mês") para o sonho, a área e o prazo de agora. No Editar (sem sonho),
    /// fica o da meta.
    private func refreshCalculated() {
        guard !dream.isEmpty else { return }
        let effective: AIHorizon = writtenDeadline != nil ? .year : (horizon?.wrappedValue ?? .year)
        choice.setCalculated(PlanEngine.calculated(dream: dream, area: choice.area, horizon: effective,
                                                   language: model.language, today: model.today))
    }

    // MARK: Área e focos

    private func areaLine(_ content: AreaPlanContent) -> some View {
        let focusNames = choice.focuses.compactMap { content.focus($0) }.map { model.language.pick($0.chip) }
        let line = ([model.areaName(choice.area)] + focusNames).joined(separator: " · ")
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(verbatim: line).font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Button { switching = true } label: {
                Text("trocar").font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.accent)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(Text("Trocar a área e o foco"))
            Spacer(minLength: 0)
        }
    }

    private func focusChips(_ content: AreaPlanContent) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Seu foco principal").capsLabel(12, color: Palette.muted)
            Text("Toque em quantos quiser.").font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            FlowLayout(spacing: 8) {
                ForEach(content.focuses) { focus in
                    let on = choice.focuses.contains(focus.subtheme)
                    Button { choice.toggleFocus(focus.subtheme) } label: {
                        Chip(title: model.language.pick(focus.chip), isOn: on).frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
    }

    // MARK: Prazo e nível

    private func horizonPicker(_ horizon: Binding<AIHorizon>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Em quanto tempo?").capsLabel(12, color: Palette.muted)
            HStack(spacing: 8) {
                horizonChip(.ninetyDays, title: String(localized: "90 dias"), horizon: horizon)
                horizonChip(.sixMonths, title: String(localized: "6 meses"), horizon: horizon)
                horizonChip(.year, title: String(localized: "1 ano"), horizon: horizon)
            }
        }
    }

    private func horizonChip(_ value: AIHorizon, title: String, horizon: Binding<AIHorizon>) -> some View {
        let on = horizon.wrappedValue == value
        return Button { horizon.wrappedValue = value } label: {
            Chip(title: title, isOn: on).frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func levelPicker(_ content: AreaPlanContent) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Onde você está hoje?").capsLabel(12, color: Palette.muted)
            FlowLayout(spacing: 8) {
                ForEach(Array(content.levels.enumerated()), id: \.element.id) { index, level in
                    let on = choice.level == index
                    Button { choice.setLevel(on ? nil : index) } label: {
                        Chip(title: model.language.pick(level.text), isOn: on).frame(minHeight: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
    }

    // MARK: Grupos

    private func groupCard(_ group: PlanGroup, groups: PlanSuggestionGroups) -> some View {
        let picked = Set(choice.picks.compactMap(\.suggestionID))
        // 8a.1, item 3: os 4 primeiros e todos os marcados; "Ver mais" mostra o resto.
        let shown = groups.shown(group, picked: picked, expanded: expanded.contains(group))
        let listed = Set(groups.all(group).map(\.id))
        // Os passos dela (e os do Editar que não estão nas sugestões de agora) vêm no fim do grupo, marcados.
        let own = ownSteps(choice.picks, group: group, listed: listed)
        // Os dela desmarcados continuam à vista: tocar de novo traz o mesmo passo.
        let ownOff = ownSteps(choice.unticked, group: group, listed: listed)
        return VStack(alignment: .leading, spacing: 0) {
            Text(groupTitle(group)).capsLabel(12, color: Palette.accent).padding(.top, 14)
            if group == .once {
                Text("Fica no plano até você concluir.").font(Typo.sans(12)).foregroundStyle(Palette.muted)
                    .padding(.top, 2)
            }
            if warning == group {
                Text("Comece com até 6. Dá para somar depois.")
                    .font(Typo.sans(13, .medium)).foregroundStyle(Palette.accent)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
            ForEach(shown) { suggestion in
                let pick = choice.pick(for: suggestion)
                row(title: pick?.title ?? model.language.pick(suggestion.title), detail: detail(suggestion), pick: pick) {
                    toggle(suggestion, group: group)
                }
            }
            ForEach(own) { pick in
                row(title: pick.title, detail: nil, pick: pick) {
                    choice.untick(pick.id)
                    warning = nil
                }
            }
            ForEach(ownOff) { pick in
                row(title: pick.title, detail: nil, pick: nil) {
                    warning = choice.tickAgain(pick.id) == .full ? group : nil
                }
            }
            if groups.hasMore(group, picked: picked) && !expanded.contains(group) {
                Button { expanded.insert(group) } label: {
                    Text("Ver mais").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
            }
            writeMyOwn(group)
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    /// Os passos do grupo que não são sugestão da lista. O que ela está escrevendo agora fica só no campo.
    private func ownSteps(_ steps: [PlanPick], group: PlanGroup, listed: Set<String>) -> [PlanPick] {
        steps.filter { step in
            guard step.group == group else { return false }
            if let id = step.suggestionID, listed.contains(id) { return false }
            if writing == group, step.id == writingID { return false }
            return true
        }
    }

    private func groupTitle(_ group: PlanGroup) -> LocalizedStringKey {
        switch group {
        case .daily: "Todo dia"
        case .weekly: "Toda semana"
        case .monthly: "Todo mês"
        case .once: "Uma vez"
        }
    }

    /// "3 vezes por semana" ou "Até 29/12": só quando diz algo a mais que o grupo.
    private func detail(_ suggestion: PlanSuggestion) -> String? {
        if suggestion.id == CalculatedStep.id { return model.language.pick(CalculatedStep.line) }
        if let days = suggestion.days {
            let date = Formats.dayMonth(model.today.adding(days: days), model.language)
            return String(localized: "Até \(date)")
        }
        let times = choice.pick(for: suggestion)?.timesPerPeriod ?? suggestion.times(level: choice.level)
        guard times > 1 else { return nil }
        switch suggestion.group {
        case .weekly: return String(localized: "\(times) vezes por semana")
        case .monthly: return String(localized: "\(times) vezes por mês")
        default: return nil
        }
    }

    private func toggle(_ suggestion: PlanSuggestion, group: PlanGroup) {
        switch choice.toggle(suggestion, language: model.language) {
        case .full: warning = group
        case .added, .removed: warning = nil
        }
    }

    /// Uma linha: caixa de marcar, o texto, o lápis (marcado) e, no hábito marcado, o "Quando?".
    private func row(title: String, detail: String?, pick: PlanPick?, onToggle: @escaping () -> Void) -> some View {
        let on = pick != nil
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 8) {
                Button(action: onToggle) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(on ? Palette.accent : Color.clear)
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .strokeBorder(on ? Palette.accent : Palette.circleOff, lineWidth: 1.5)
                        if on {
                            Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                        }
                    }
                    .frame(width: 24, height: 24)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.leading, -10)
                .accessibilityLabel(Text(verbatim: title))
                .accessibilityValue(on ? Text("Marcado") : Text("Não marcado"))
                .accessibilityAddTraits(on ? .isSelected : [])
                if let pick, editing == pick.id {
                    // O campo fica fora do botão da linha: tocar nele não marca nem desmarca. Grava a cada letra.
                    TextField("", text: $editDraft, axis: .vertical)
                        .font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                        .lineLimit(1...3)
                        .focused($focusedField, equals: .edit(pick.id))
                        .returnClosesKeyboard($editDraft)
                        .frame(minHeight: 44)
                        .accessibilityLabel(Text("Texto do passo"))
                        .onAppear { focusedField = .edit(pick.id) }
                        .onChange(of: editDraft) { _, text in choice.rename(pick.id, to: text) }
                } else {
                    Button(action: onToggle) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(verbatim: title).font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            if let detail {
                                Text(verbatim: detail).font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHidden(true) // a caixa de marcar já diz o texto e se está marcado
                }
                if let pick {
                    Button { startEditing(pick) } label: {
                        Image(systemName: "pencil").font(.system(size: 15)).foregroundStyle(Palette.muted)
                            .frame(width: 44, height: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text("Mudar o texto"))
                }
            }
            if let pick, pick.group.asksWhen {
                whenRow(pick).padding(.leading, 34).padding(.bottom, 6)
            }
            Rectangle().fill(Palette.line).frame(height: 1)
        }
    }

    // MARK: Quando?

    private func whenRow(_ pick: PlanPick) -> some View {
        HStack(spacing: 6) {
            if whenFor == pick.id {
                TextField(String(localized: "Quando?"), text: $whenDraft)
                    .font(Typo.sans(13.5)).foregroundStyle(Palette.ink)
                    .focused($focusedField, equals: .when(pick.id))
                    .submitLabel(.done)
                    .onSubmit { Keyboard.hide() }
                    .frame(minHeight: 44)
                    .accessibilityLabel(Text("Quando?"))
                    .onAppear { focusedField = .when(pick.id) }
                    .onChange(of: whenDraft) { _, text in
                        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
                        choice.setWhen(pick.id, clean.isEmpty ? nil : StepWhen(text: clean))
                    }
            } else {
                Menu {
                    ForEach(StepWhen.Option.allCases, id: \.self) { option in
                        Button(model.language.pick(option.text)) { choice.setWhen(pick.id, StepWhen(option)) }
                    }
                    Button(model.language.pick(StepWhen.writeMyOwn)) {
                        whenDraft = pick.when?.text ?? ""
                        whenFor = pick.id
                    }
                    if pick.when != nil {
                        Button(String(localized: "Sem horário"), role: .destructive) { choice.setWhen(pick.id, nil) }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "clock").font(.system(size: 12))
                        if let label = pick.when?.label(model.language) {
                            Text(verbatim: label)
                        } else {
                            Text("Quando?")
                        }
                        Image(systemName: "chevron.down").font(.system(size: 10))
                    }
                    .font(Typo.sans(13, .medium))
                    .foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityLabel(Text("Quando?"))
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: Escrever o meu

    @ViewBuilder
    private func writeMyOwn(_ group: PlanGroup) -> some View {
        if writing == group {
            HStack(spacing: 8) {
                TextField(String(localized: "O que você quer fazer?"), text: $draft, axis: .vertical)
                    .font(Typo.sans(15)).foregroundStyle(Palette.ink)
                    .lineLimit(1...3)
                    .focused($focusedField, equals: .own(group))
                    .returnClosesKeyboard($draft)
                    .padding(12)
                    .background(Palette.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .accessibilityLabel(Text("O que você quer fazer?"))
                    .onAppear { focusedField = .own(group) }
                    .onChange(of: draft) { _, text in ownChanged(text, group: group) }
            }
            .padding(.vertical, 10)
        } else {
            Button {
                // Com 6 passos, o campo não abre: o aviso aparece.
                if choice.isFull { warning = group; return }
                draft = ""
                writingID = nil
                writing = group
            } label: {
                Text("+ Escrever o meu").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                    .frame(minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
        }
    }

    /// 8a.1, item 1: a 1ª letra já cria o passo (e acende o botão); cada letra troca o texto; apagar tudo o tira.
    /// Assim "Salvar" e "Continuar" com o teclado aberto não perdem nada.
    private func ownChanged(_ text: String, group: PlanGroup) {
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let id = writingID, choice.picks.contains(where: { $0.id == id }) {
            if clean.isEmpty {
                choice.remove(id)
                writingID = nil
            } else {
                choice.rename(id, to: clean)
            }
        } else if !clean.isEmpty {
            if choice.addOwn(clean, group: group) == .added {
                writingID = choice.picks.last?.id
            } else {
                warning = group
            }
        }
    }

    private func startEditing(_ pick: PlanPick) {
        editDraft = pick.title
        editing = pick.id
    }

    /// O campo perdeu o foco (Enter, OK, toque fora ou outro campo): só fecha. O texto já está gravado.
    private func close(_ field: Field) {
        switch field {
        case .own(let group):
            if writing == group {
                writing = nil
                writingID = nil
                draft = ""
            }
        case .edit(let id):
            if editing == id { editing = nil }
        case .when(let id):
            if whenFor == id { whenFor = nil }
        }
    }
}

/// "trocar": as áreas (uma) e os focos da área (quantos quiser).
struct PlanAreaSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Binding var choice: PlanChoice
    /// 8a.1, item 6: no onboarding, só os focos.
    var allowsAreaChange = true

    var body: some View {
        let content = PlanEngine.content(choice.area)
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 12) {
                if allowsAreaChange {
                    Text("Área").capsLabel(12, color: Palette.muted).padding(.top, 26)
                    FlowLayout(spacing: 8) {
                        ForEach(LifeArea.allCases, id: \.self) { area in
                            let on = choice.area == area
                            Button { choice.setArea(area) } label: {
                                Chip(title: model.areaName(area), isOn: on).frame(minHeight: 44).contentShape(Rectangle())
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityAddTraits(on ? .isSelected : [])
                        }
                    }
                }
                if !content.focuses.isEmpty {
                    Text("Seu foco principal").capsLabel(12, color: Palette.muted).padding(.top, allowsAreaChange ? 14 : 26)
                    Text("Toque em quantos quiser.").font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    FlowLayout(spacing: 8) {
                        ForEach(content.focuses) { focus in
                            let on = choice.focuses.contains(focus.subtheme)
                            Button { choice.toggleFocus(focus.subtheme) } label: {
                                Chip(title: model.language.pick(focus.chip), isOn: on).frame(minHeight: 44).contentShape(Rectangle())
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityAddTraits(on ? .isSelected : [])
                        }
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom) {
            WideButton(title: "Pronto") { dismiss() }
                .padding(.horizontal, Metrics.screenPadding)
                .padding(.bottom, 10)
        }
        .background(Palette.background)
        .presentationDetents([.large])
    }
}
