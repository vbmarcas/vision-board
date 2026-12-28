import SwiftUI
import LumeaCore

/// Folha "Gerar murais" (rodada 10, decisão 56). Duas perguntas: com quais áreas e com quais fotos. Quantos murais e em que
/// formato ficam dobrados em "Mais opções", já com o padrão escolhido (3, automático). Ao terminar, a folha fecha e os murais
/// novos abrem em tela cheia.
struct GenerateBoardsSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    /// Os murais que saíram (quem abriu a folha mostra).
    private let onDone: ([UUID]) -> Void
    /// Aberta de uma meta: na área dela, só ela diz o assunto das fotos (rodada 8b).
    private let goal: Goal?
    @State private var areas: [LifeArea]
    @State private var showsAllAreas = false
    @State private var showsOptions = false
    @State private var count = BoardGeneration.Count.three
    @State private var layout = BoardGeneration.LayoutChoice.automatic
    /// Com quais fotos sair desta vez: vale para os murais novos e não mexe nos que já existem. Começa na última escolha dela aqui
    /// ou, na 1ª vez, na de Você.
    @State private var photos: BoardPhotoChoice?
    @State private var phase: Phase = .form
    @State private var importing = false
    @State private var organizing = false

    enum Phase: Equatable {
        case form, creating
        /// Saíram murais, mas não tudo o que ela pediu: faltaram fotos de alguma área, ou os outros sairiam iguais.
        case partial(AppModel.GenerationResult)
        /// Não saiu nenhum.
        case noPhotos(AppModel.GenerationResult)
    }

    private var photoSource: BoardPhotoChoice { photos ?? model.lastGenerateChoice ?? model.boardPhotos }
    /// "Só as minhas" sem fotos que deem um mural: o que falta.
    private var blocker: MyPhotosOnly.Blocker? { photoSource == .onlyMine && !model.isDemo ? model.ownPhotosBlocker : nil }
    /// No grátis sai 1.
    private var boardCount: BoardGeneration.Count { model.hasUnlimitedBoards ? count : .boards(1) }

    init(areas preset: [LifeArea] = [], goal: Goal? = nil, onDone: @escaping ([UUID]) -> Void) {
        _areas = State(initialValue: goal.map { [$0.area] } ?? preset)
        self.goal = goal
        self.onDone = onDone
    }

    var body: some View {
        Group {
            switch phase {
            case .form: form
            case .creating: creating
            case .partial(let result): partial(result)
            case .noPhotos(let result): noPhotos(result)
            }
        }
        .background(Palette.background)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(30)
        .presentationBackground(Palette.background)
        .albumImportFlow(isPresented: $importing)
        .fullScreenCover(isPresented: $organizing) { OrganizePhotosView().environment(model) }
    }

    // MARK: - A escolha

    private var form: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    title("Com quais áreas?")
                    Text("Pode juntar mais de uma no mesmo mural.").font(Typo.sans(14)).foregroundStyle(Palette.muted)
                        .padding(.top, 4)
                    areaChips.padding(.top, 14)
                    title("Quais fotos?").padding(.top, 28)
                    photoChoice.padding(.top, 12)
                    options.padding(.top, 24)
                }
                .padding(.top, 30)
                .padding(.bottom, 20)
            }
            generateButton.padding(.bottom, 18)
        }
        .padding(.horizontal, 22)
    }

    private func title(_ text: LocalizedStringKey) -> some View {
        Text(text).font(Typo.serif(24)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: Áreas

    /// As das metas dela primeiro; as outras aparecem em "+ Outras áreas".
    private var areaChips: some View {
        let mine = model.myYearAreas
        let isYear = !mine.isEmpty && Set(mine) == Set(areas) && mine.count > 1
        let others = LifeArea.allCases.filter { !mine.contains($0) }
        let shown = showsAllAreas || mine.isEmpty ? mine + others : mine + others.filter { areas.contains($0) }
        return FlowLayout(spacing: 8) {
            if mine.count > 1 {
                Button { withAnimation(.easeOut(duration: 0.15)) { areas = isYear ? [] : mine } } label: {
                    chip(Text("Meu ano · todas as metas"), isOn: isYear)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isYear ? .isSelected : [])
                .accessibilityIdentifier("gerar.meu-ano")
            }
            ForEach(shown, id: \.self) { area in
                let on = areas.contains(area)
                Button { toggle(area) } label: {
                    chip(Text(verbatim: model.areaName(area)), isOn: on, dot: Palette.area(area))
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(on ? .isSelected : [])
            }
            if shown.count < LifeArea.allCases.count {
                Button { withAnimation(.easeOut(duration: 0.2)) { showsAllAreas = true } } label: {
                    Text("+ Outras áreas").font(Typo.sans(14, .medium)).foregroundStyle(Palette.accent)
                        .padding(.horizontal, 15)
                        .frame(minHeight: 42)
                        .overlay(Capsule().stroke(Palette.accent.opacity(0.6), style: StrokeStyle(lineWidth: 1.2, dash: [4, 4])))
                        .contentShape(Capsule())
                }
                .buttonStyle(PressStyle())
                .accessibilityIdentifier("gerar.outras-areas")
            }
        }
    }

    private func toggle(_ area: LifeArea) {
        withAnimation(.easeOut(duration: 0.15)) {
            if let i = areas.firstIndex(of: area) { areas.remove(at: i) } else { areas.append(area) }
        }
    }

    private func chip(_ title: Text, isOn: Bool, dot: Color? = nil) -> some View {
        HStack(spacing: 7) {
            if let dot { Circle().fill(isOn ? Color.white : dot).frame(width: 9, height: 9) }
            title.font(Typo.sans(14, isOn ? .semibold : .regular)).lineLimit(1)
        }
        .foregroundStyle(isOn ? Color.white : Palette.ink)
        .padding(.horizontal, 15)
        .frame(minHeight: 42)
        .background(isOn ? Palette.accent : Palette.card, in: Capsule())
        .contentShape(Capsule())
    }

    // MARK: Fotos

    private var photoChoice: some View {
        let onlyMine = photoSource == .onlyMine
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 4) {
                segment("Só as minhas", isOn: onlyMine) { photos = .onlyMine }
                    .accessibilityIdentifier("gerar.so-minhas")
                segment("Minhas + do \(AppIdentity.name)", isOn: !onlyMine) { photos = .mixed }
                    .accessibilityIdentifier("gerar.misturadas")
            }
            .padding(4)
            .background(Palette.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            if let blocker {
                VStack(alignment: .leading, spacing: 0) {
                    OwnPhotosBlockerText(blocker: blocker).font(Typo.sans(13.5)).foregroundStyle(Palette.ink)
                    fixPhotosButton
                }
            } else {
                Group {
                    if onlyMine {
                        Text("Só as fotos que você trouxe, sem repetir foto no mesmo mural.")
                    } else {
                        Text("Usa as suas primeiro e completa com imagens do \(AppIdentity.name) quando faltar.")
                    }
                }
                .font(Typo.sans(13)).foregroundStyle(Palette.muted).lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Com foto ainda sem área, organizar já resolve; senão, trazer mais.
    private var fixPhotosButton: some View {
        let sorts = model.hasPhotosWithoutArea
        return Button { if sorts { organizing = true } else { importing = true } } label: {
            Group {
                if sorts { Text("Organizar fotos") } else { Text("Adicionar fotos") }
            }
            .font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier("gerar.resolver-fotos")
    }

    private func segment(_ title: LocalizedStringKey, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button { withAnimation(.easeOut(duration: 0.15)) { action() } } label: {
            Text(title).font(Typo.sans(14, isOn ? .semibold : .regular)).foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 6)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(isOn ? Palette.card : Color.clear, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    // MARK: Mais opções

    private var options: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { withAnimation(.easeOut(duration: 0.2)) { showsOptions.toggle() } } label: {
                HStack(spacing: 8) {
                    Text("Mais opções").font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
                    Spacer(minLength: 8)
                    if !showsOptions {
                        (countText + Text(verbatim: " · ") + layoutText(layout)).font(Typo.sans(13)).foregroundStyle(Palette.muted)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    Image(systemName: "chevron.down").font(.system(size: 12, weight: .regular)).foregroundStyle(Palette.muted)
                        .rotationEffect(.degrees(showsOptions ? 180 : 0))
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(showsOptions ? Text("Aberta") : Text("Fechada"))
            .accessibilityIdentifier("gerar.opcoes")
            if showsOptions {
                VStack(alignment: .leading, spacing: 10) {
                    if model.hasUnlimitedBoards {
                        Text("Quantos murais").font(Typo.sans(13)).foregroundStyle(Palette.muted)
                        HStack(spacing: 8) {
                            ForEach(BoardGeneration.Count.options, id: \.self) { number in
                                small(Text(verbatim: "\(number)"), isOn: count == .boards(number)) { count = .boards(number) }
                            }
                        }
                        if !model.snapshot.userPhotos.isEmpty {
                            small(Text("Usar todas as minhas fotos"), isOn: count == .allMyPhotos) { count = .allMyPhotos }
                            if count == .allMyPhotos {
                                Text("Gera quantos murais forem precisos, até 12.").font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                            }
                        }
                    }
                    Text("Formato").font(Typo.sans(13)).foregroundStyle(Palette.muted).padding(.top, 6)
                    HStack(spacing: 8) {
                        ForEach([BoardGeneration.LayoutChoice.automatic, .fixed(.four), .fixed(.six), .fixed(.nine)], id: \.self) { option in
                            small(layoutText(option), isOn: layout == option) { layout = option }
                        }
                    }
                }
                .padding(.bottom, 16)
            }
        }
        .padding(.horizontal, 16)
        .card(16)
    }

    private var countText: Text {
        switch boardCount {
        case .boards(1): Text("1 mural")
        case .boards(let n): Text("\(n) murais")
        case .allMyPhotos: Text("Todas as minhas fotos")
        }
    }

    private func layoutText(_ option: BoardGeneration.LayoutChoice) -> Text {
        switch option {
        case .automatic: Text("Automático")
        case .fixed(let layout): Text("\(layout.photoCount) fotos")
        }
    }

    private func small(_ title: Text, isOn: Bool, action: @escaping () -> Void) -> some View {
        Button { withAnimation(.easeOut(duration: 0.15)) { action() } } label: {
            title.font(Typo.sans(13, isOn ? .semibold : .regular)).foregroundStyle(isOn ? Color.white : Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 4)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(isOn ? Palette.accent : Palette.soft, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    // MARK: O botão

    private var generateButton: some View {
        VStack(alignment: .leading, spacing: 8) {
            if areas.count > 1, !fitsAll {
                Group {
                    if boardCount == .boards(1) {
                        // Um mural só: as últimas não têm quadro.
                        Text("Num mural cabem até \(roomInOneBoard) áreas. As outras ficam de fora.")
                    } else {
                        Text("São muitas áreas para um mural só: elas se dividem entre os murais.")
                    }
                }
                .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            }
            WideButton(title: buttonTitle, icon: areas.isEmpty ? nil : "sparkles") { run() }
                .disabled(areas.isEmpty)
                .opacity(areas.isEmpty ? 0.45 : 1)
                .accessibilityIdentifier("gerar.gerar")
        }
    }

    private var buttonTitle: LocalizedStringKey {
        if areas.isEmpty { return "Escolha pelo menos 1 área" }
        switch boardCount {
        case .boards(1): return "Gerar 1 mural"
        case .boards(let n): return "Gerar \(n) murais"
        case .allMyPhotos: return "Gerar murais"
        }
    }

    private var fitsAll: Bool {
        guard case .boards(let n) = boardCount else { return true }
        return BoardGeneration.fitsAllAreas(areas.count, boards: n, layout: layout)
    }

    private var roomInOneBoard: Int {
        if case .fixed(let one) = layout { one.photoCount } else { Board.maxAreas }
    }

    // MARK: - Gerar

    /// A espera curta deixa ver que algo aconteceu (a conta é rápida).
    private func run() {
        guard !model.isDemo, !areas.isEmpty else { return }
        let goals = goal.map { main in model.snapshot.goals.filter { $0.area != main.area || $0.id == main.id } }
        let source = photoSource, number = boardCount
        model.lastGenerateChoice = source
        phase = .creating
        Task {
            try? await Task.sleep(for: .milliseconds(600))
            let result = model.generateBoards(areas: areas, count: number, layout: layout, goals: goals, photos: source)
            if result.ids.isEmpty {
                phase = .noPhotos(result)
            } else if !result.areasWithoutPhotos.isEmpty || result.repeated > 0 {
                phase = .partial(result)
            } else {
                finish(result.ids)
            }
        }
    }

    private func finish(_ ids: [UUID]) {
        onDone(ids)
        dismiss()
    }

    private var creating: some View {
        VStack(spacing: 16) {
            ProgressView().controlSize(.large).tint(Palette.accent)
            Text("Criando seus murais…").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func partial(_ result: AppModel.GenerationResult) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Group {
                if result.ids.count == 1 { Text("1 mural pronto") } else { Text("\(result.ids.count) murais prontos") }
            }
            .font(Typo.serif(26)).foregroundStyle(Palette.ink)
            .padding(.top, 34)
            if !result.areasWithoutPhotos.isEmpty { MissingPhotosText(areas: result.areasWithoutPhotos, missing: 0) }
            if result.repeated > 0 {
                Text("Com as fotos que você tem, os outros sairiam iguais.").font(Typo.sans(16)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            WideButton(title: "Ver os murais") { finish(result.ids) }
            TextLink(title: "Adicionar fotos", color: Palette.accent) { importing = true }
        }
        .padding(.horizontal, 22)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    /// Nenhum mural saiu: diz o que falta e dá os caminhos.
    private func noPhotos(_ result: AppModel.GenerationResult) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Group {
                if let blocker {
                    OwnPhotosBlockerText(blocker: blocker).font(Typo.sans(16)).foregroundStyle(Palette.ink)
                } else if result.repeated > 0 {
                    Text("Com as fotos que você tem, sairia um mural igual a outro que já está em Murais.")
                        .font(Typo.sans(16)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    MissingPhotosText(areas: result.areasWithoutPhotos, missing: result.missingPhotos)
                }
            }
            .padding(.top, 34)
            WideButton(title: "Adicionar fotos", icon: "photo.badge.plus") { importing = true }
            if model.hasPhotosWithoutArea {
                TextLink(title: "Organizar fotos", color: Palette.accent) { organizing = true }
            }
            if photoSource == .onlyMine {
                TextLink(title: "Incluir as do \(AppIdentity.name)", color: Palette.accent) {
                    photos = .mixed
                    run()
                }
            }
            TextLink(title: "Voltar") { phase = .form }
        }
        .padding(.horizontal, 22)
        .frame(maxHeight: .infinity, alignment: .top)
        .onChange(of: model.snapshot.userPhotos) { _, _ in phase = .form }
    }
}

/// O que falta para "Só as minhas" dar um mural (rodada 10): na folha de gerar e em Você.
struct OwnPhotosBlockerText: View {
    let blocker: MyPhotosOnly.Blocker

    var body: some View { Self.text(blocker).fixedSize(horizontal: false, vertical: true) }

    static func text(_ blocker: MyPhotosOnly.Blocker) -> Text {
        switch blocker {
        case .noPhotos: Text("Você ainda não trouxe fotos.")
        case .withoutArea: Text("Suas fotos ainda estão sem área.")
        case .few(missing: 1): Text("Falta 1 foto para um mural só com as suas.")
        case .few(let missing): Text("Faltam \(missing) fotos para um mural só com as suas.")
        }
    }
}

/// O que faltou para o mural sair (item 71, decisão 47: o mural nunca repete foto): as áreas sem foto dela ou quantas faltam.
struct MissingPhotosText: View {
    let areas: [LifeArea]
    let missing: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(areas, id: \.self) { area in BoardPhotoNoticeText(notice: .noPhotos(area), size: 16) }
            if missing == 1 {
                Text("Falta 1 foto para montar este mural. Traga mais fotos ou inclua as do \(AppIdentity.name).")
            } else if missing > 1 {
                Text("Faltam \(missing) fotos para montar este mural. Traga mais fotos ou inclua as do \(AppIdentity.name).")
            }
        }
        .font(Typo.sans(16)).foregroundStyle(Palette.ink)
        .fixedSize(horizontal: false, vertical: true)
    }
}
