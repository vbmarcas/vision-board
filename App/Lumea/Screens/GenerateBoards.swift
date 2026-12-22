import SwiftUI
import LumeaCore

/// Folha "Gerar murais" (rodada 7a, item 53; decisão 48; textos do Redator na seção 8.2 do
/// AJUSTES_FOTOS_E_MURAIS.md). Abre do "+" da aba Murais, do vazio de um filtro e de "Gerar murais" numa meta
/// (com a área da meta já marcada).
/// 1. Áreas: de 1 a 3, ou "Meu ano" (todas as áreas com meta ativa).
/// 2. Quantos: "3 murais" (padrão) ou "Usar todas as minhas fotos" (até 12).
/// 3. Formato: Automático (padrão), 4, 6 ou 9 fotos.
/// Depois de gerar, a mesma folha mostra os murais criados num carrossel (item 51.1), com "Ver em Murais" e
/// "Gerar outros".
struct GenerateBoardsSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    /// "Ver em Murais": quem abriu a folha mostra os murais criados (a aba Murais seleciona o 1º).
    var onSeeBoards: (([UUID]) -> Void)? = nil
    /// Aberta de uma meta: na área dela, só ela diz o assunto das fotos (rodada 8b).
    private let goal: Goal?

    enum Quantity: Hashable { case three, all }
    enum Format: Hashable { case automatic, four, six, nine }

    @State private var areas: [LifeArea]
    @State private var myYear = false
    @State private var quantity: Quantity = .three
    @State private var format: Format = .automatic
    /// "Você ainda não tem metas ativas." (decisão 50: sem teto de áreas, o aviso de máximo saiu).
    @State private var hint: Hint?
    @State private var creating = false
    @State private var created: [UUID] = []
    @State private var withoutPhotos: [LifeArea] = []
    /// Item 71: "Só as minhas" com menos de 4 fotos para as áreas: quantas faltam.
    @State private var missing = 0
    @State private var importing = false

    enum Hint { case noGoals }

    init(areas preset: [LifeArea] = [], goal: Goal? = nil, onSeeBoards: (([UUID]) -> Void)? = nil) {
        _areas = State(initialValue: goal.map { [$0.area] } ?? preset)
        self.goal = goal
        self.onSeeBoards = onSeeBoards
    }

    private var chosen: [LifeArea] { myYear ? model.myYearAreas : areas }

    var body: some View {
        Group {
            if creating {
                VStack(spacing: 16) {
                    ProgressView().controlSize(.large).tint(Palette.accent)
                    Text("Criando seus murais…").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityElement(children: .combine)
            } else if !created.isEmpty {
                result
            } else if !withoutPhotos.isEmpty || missing > 0 {
                noPhotos
            } else {
                form
            }
        }
        .background(Palette.background)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(30)
        .presentationBackground(Palette.background)
        .albumImportFlow(isPresented: $importing)
    }

    // MARK: - A escolha

    private var form: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Gerar murais").font(Typo.serif(28)).foregroundStyle(Palette.ink)
                        .padding(.top, 26)

                    section("Áreas")
                    Text("Escolha uma ou mais. A primeira é o seu foco agora.").font(Typo.sans(13)).foregroundStyle(Palette.muted)
                        .padding(.bottom, 10)
                    myYearRow
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
                        ForEach(LifeArea.allCases, id: \.self) { area in areaChip(area) }
                    }
                    .padding(.top, 8)
                    if chosen.count > Board.maxAreas {
                        // Decisão 50: cada mural tem até 3 áreas; com mais, o gerador reparte entre os murais.
                        Text("Com mais de 3 áreas, elas se dividem entre os murais.")
                            .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.top, 8)
                    }
                    if let hint {
                        Group {
                            switch hint {
                            case .noGoals: Text("Você ainda não tem metas ativas.")
                            }
                        }
                        .font(Typo.sans(12.5)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                        .transition(.opacity)
                    }

                    section("Quantos")
                    VStack(spacing: 0) {
                        optionRow(selected: quantity == .three, last: false) { quantity = .three } label: {
                            Text("3 murais")
                        }
                        optionRow(selected: quantity == .all, last: true) { quantity = .all } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Usar todas as minhas fotos")
                                Text("Gera quantos murais forem precisos, até 12.")
                                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .card()

                    section("Formato")
                    HStack(spacing: 6) {
                        formatChip(.automatic) { Text("Automático") }
                        formatChip(.four) { Text("4 fotos") }
                        formatChip(.six) { Text("6 fotos") }
                        formatChip(.nine) { Text("9 fotos") }
                    }
                }
                .padding(.bottom, 20)
            }
            WideButton(title: "Gerar", icon: "sparkles") { generate() }
                .disabled(chosen.isEmpty)
                .opacity(chosen.isEmpty ? 0.45 : 1)
                .padding(.bottom, 18)
                .accessibilityIdentifier("gerar.gerar")
        }
        .padding(.horizontal, 22)
    }

    private func section(_ title: LocalizedStringKey) -> some View {
        Text(title).capsLabel(11, color: Palette.muted, tracking: 0.12)
            .padding(.top, 22)
            .padding(.bottom, 6)
    }

    private var myYearRow: some View {
        Button {
            withAnimation(.easeOut(duration: 0.15)) {
                if model.myYearAreas.isEmpty {
                    hint = .noGoals
                } else {
                    myYear.toggle()
                    hint = nil
                }
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: myYear ? "checkmark.circle.fill" : "calendar")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(myYear ? Palette.accent : Palette.muted)
                VStack(alignment: .leading, spacing: 1) {
                    Text("Meu ano").font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
                    Text("Todas as áreas com meta ativa.").font(Typo.sans(12)).foregroundStyle(Palette.muted)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
            .card()
            .overlay {
                if myYear {
                    RoundedRectangle(cornerRadius: Metrics.cardRadius, style: .continuous).stroke(Palette.accent, lineWidth: 1.5)
                }
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(myYear ? .isSelected : [])
        .accessibilityIdentifier("gerar.meu-ano")
    }

    private func areaChip(_ area: LifeArea) -> some View {
        let on = chosen.contains(area)
        return Button { toggle(area) } label: {
            HStack(spacing: 8) {
                Circle().fill(Palette.area(area)).frame(width: 10, height: 10)
                Text(verbatim: model.areaName(area))
                    .font(Typo.sans(13.5, on ? .semibold : .regular))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                if on {
                    Image(systemName: "checkmark").font(.system(size: 12, weight: .semibold)).foregroundStyle(Palette.accent)
                }
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
            .background(on ? Palette.area(area).opacity(0.18) : Color.clear,
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(on ? Palette.area(area) : Palette.line, lineWidth: on ? 1.5 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func optionRow<Label: View>(selected: Bool, last: Bool, action: @escaping () -> Void,
                                        @ViewBuilder label: () -> Label) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                label().font(Typo.sans(15)).foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(selected ? Palette.accent : Palette.handle)
            }
            .padding(.vertical, 10)
            .frame(minHeight: 48)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) { if !last { Rectangle().fill(Palette.line).frame(height: 1) } }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func formatChip(_ option: Format, @ViewBuilder label: () -> Text) -> some View {
        let on = format == option
        return Button { format = option } label: {
            label()
                .font(Typo.sans(12.5, on ? .semibold : .regular))
                .foregroundStyle(on ? Color.white : Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(on ? Palette.accent : Color.clear, in: Capsule())
                .overlay(Capsule().stroke(on ? Palette.accent : Palette.line, lineWidth: 1))
                .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func toggle(_ area: LifeArea) {
        withAnimation(.easeOut(duration: 0.15)) {
            if myYear {
                // Sair do "Meu ano" começa a escolha de novo pela área tocada.
                myYear = false
                areas = [area]
                hint = nil
                return
            }
            if let i = areas.firstIndex(of: area) {
                areas.remove(at: i)
                hint = nil
            } else {
                areas.append(area)
                hint = nil
            }
        }
    }

    // MARK: - Gerar

    private var count: BoardGeneration.Count { quantity == .all ? .allMyPhotos : .three }

    private var layout: BoardGeneration.LayoutChoice {
        switch format {
        case .automatic: .automatic
        case .four: .fixed(.four)
        case .six: .fixed(.six)
        case .nine: .fixed(.nine)
        }
    }

    /// A espera curta deixa ver que algo aconteceu (a conta é rápida).
    private func generate() {
        guard !model.isDemo, !chosen.isEmpty else { return }
        let areas = chosen
        let goals = goal.map { main in model.snapshot.goals.filter { $0.area != main.area || $0.id == main.id } }
        creating = true
        Task {
            try? await Task.sleep(for: .milliseconds(600))
            let result = model.generateBoards(areas: areas, count: count, layout: layout, goals: goals)
            creating = false
            created = result.ids
            withoutPhotos = result.areasWithoutPhotos
            missing = result.ids.isEmpty ? result.missingPhotos : 0
        }
    }

    // MARK: - Resultado

    private var result: some View {
        GeometryReader { geo in
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    GeneratedBoardsCarousel(ids: created, pageHeight: max(300, geo.size.height * 0.58))
                        .padding(.top, 24)
                    ForEach(withoutPhotos, id: \.self) { area in
                        BoardPhotoNoticeText(notice: .noPhotos(area), size: 12.5)
                    }
                    VStack(spacing: 8) {
                        WideButton(title: "Ver em Murais") { seeBoards() }
                            .accessibilityIdentifier("murais-criados.ver")
                        WideButton(title: "Gerar outros", style: .outline) { generate() }
                            .accessibilityIdentifier("murais-criados.gerar-outros")
                    }
                    .padding(.top, 4)
                    .padding(.bottom, 24)
                }
                .padding(.horizontal, 22)
            }
        }
    }

    private func seeBoards() {
        let ids = created.filter { id in model.snapshot.boards.contains { $0.id == id } }
        if let onSeeBoards {
            onSeeBoards(ids)
        } else {
            model.showInBoards(ids)
        }
        dismiss()
    }

    /// "Só as minhas fotos" sem foto dela das áreas: nenhum mural, o aviso com "Importar um álbum".
    private var noPhotos: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(withoutPhotos, id: \.self) { area in
                    BoardPhotoNoticeText(notice: .noPhotos(area), size: 16)
                }
                if missing > 0 {
                    // Item 71 (regra da decisão 47): o mural nunca repete foto; abaixo de 4, diz quantas faltam.
                    Group {
                        if missing == 1 {
                            Text("Falta 1 foto para montar este mural. Importe mais fotos ou inclua as do \(AppIdentity.name).")
                        } else {
                            Text("Faltam \(missing) fotos para montar este mural. Importe mais fotos ou inclua as do \(AppIdentity.name).")
                        }
                    }
                        .font(Typo.sans(16)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.top, 34)
            WideButton(title: "Importar um álbum", icon: "rectangle.stack.badge.plus") { importing = true }
            // R22.5, seção 8: volta às fotos dela e às do Lumea e monta de novo.
            TextLink(title: "Incluir as do \(AppIdentity.name)") {
                model.setBoardPhotos(.mixed)
                generate()
            }
            TextLink(title: "Agora não") { dismiss() }
        }
        .padding(.horizontal, 22)
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

/// Os murais recém-criados num carrossel de página inteira (rodada 7a, item 51.1), com "1 de N" e, em cada
/// mural, Editar, Trocar fotos e Excluir. Fica na folha "Gerar murais" e na folha da meta nova.
struct GeneratedBoardsCarousel: View {
    @Environment(AppModel.self) private var model
    let ids: [UUID]
    var pageHeight: CGFloat = 360
    /// "{M} murais prontos" em cima (a folha da meta nova tem o título dela).
    var showsTitle = true
    @State private var selection: UUID?
    @State private var editing: Board?
    @State private var deleting: UUID?
    @State private var limit = false
    @State private var showPaywall = false
    @State private var toast = false

    var body: some View {
        let boards = ids.compactMap { id in model.snapshot.boards.first { $0.id == id } }
        VStack(alignment: .leading, spacing: 10) {
            if showsTitle {
                Group {
                    if boards.count == 1 {
                        Text("1 mural pronto")
                    } else {
                        Text("\(boards.count) murais prontos")
                    }
                }
                .font(Typo.serif(25)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            }
            if !boards.isEmpty {
                TabView(selection: $selection) {
                    ForEach(boards) { board in
                        page(board).tag(Optional(board.id))
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .frame(height: pageHeight + 118)
                let index = boards.firstIndex { $0.id == selection } ?? 0
                Text("\(index + 1) de \(boards.count)")
                    .font(Typo.sans(12)).foregroundStyle(Palette.muted).monospacedDigit()
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("murais-criados.contagem")
            }
            if model.plan != .paid && boards.count > 1 {
                Text("Seu plano grátis tem 1 mural. Os outros ficam no plano completo.")
                    .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onAppear { if selection == nil { selection = boards.first?.id } }
        .onChange(of: boards.map(\.id)) { _, list in
            if let selection, list.contains(selection) { return }
            selection = list.first
        }
        .overlay(alignment: .bottom) {
            if toast {
                Text("Mural atualizado.").font(Typo.sans(13, .medium)).foregroundStyle(Palette.ink)
                    .padding(.vertical, 10).padding(.horizontal, 16).glass(Capsule())
                    .transition(.opacity)
            }
        }
        .fullScreenCover(item: $editing) { board in BoardEditView(boardID: board.id).environment(model) }
        .confirmationDialog(Text("Excluir este mural"),
                            isPresented: Binding(get: { deleting != nil }, set: { if !$0 { deleting = nil } }),
                            titleVisibility: .visible, presenting: deleting) { id in
            Button("Excluir", role: .destructive) { model.deleteBoard(id) }
            Button("Cancelar", role: .cancel) {} // botoes.py: o cancelar do sistema só fecha a confirmação
        } message: { _ in
            Text("Ele sai da sua lista de murais. Suas fotos continuam salvas.")
        }
        .freeLimitFlow(isPresented: $limit, kind: .boards) { showPaywall = true }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallScreen(onClose: { showPaywall = false }, onFree: { showPaywall = false },
                          onStartTrial: { showPaywall = false })
                .environment(model)
        }
    }

    private func page(_ board: Board) -> some View {
        let locked = model.isLocked(board)
        return VStack(alignment: .leading, spacing: 8) {
            Button { if locked { limit = true } else { editing = board } } label: {
                Collage(board: board, gap: 3, cornerRadius: 0, padding: 0)
                    .frame(maxWidth: .infinity)
                    .frame(height: pageHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .overlay(alignment: .topTrailing) { if locked { LockBadge().padding(10) } }
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(Text("Editar"))
            BoardCaption(board: board)
            HStack(spacing: 8) {
                smallAction("Editar", icon: "pencil") { if locked { limit = true } else { editing = board } }
                    .accessibilityIdentifier("murais-criados.editar")
                smallAction("Trocar fotos", icon: "arrow.triangle.2.circlepath") {
                    if locked { limit = true } else if model.remountBoard(board.id) { showToast() }
                }
                smallAction("Excluir", icon: "trash") { deleting = board.id }
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private func smallAction(_ title: LocalizedStringKey, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon).font(.system(size: 13, weight: .regular))
                Text(title).font(Typo.sans(12, .semibold)).lineLimit(1).minimumScaleFactor(0.8)
            }
            .foregroundStyle(Palette.accent)
            .frame(maxWidth: .infinity, minHeight: 48)
            .card(14)
        }
        .buttonStyle(PressStyle())
    }

    private func showToast() {
        withAnimation(.easeOut(duration: 0.2)) { toast = true }
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation(.easeIn(duration: 0.2)) { toast = false }
        }
    }
}

/// "Viagens + Carreira · frase", e o aviso de poucas fotos da área principal.
struct BoardCaption: View {
    @Environment(AppModel.self) private var model
    let board: Board
    var size: CGFloat = 14

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let title = board.title {
                Text(verbatim: title).font(Typo.sans(size, .semibold)).foregroundStyle(Palette.ink).lineLimit(1)
            }
            Group {
                if let areas = model.areasLabel(board), let text = board.affirmation {
                    Text(verbatim: areas + " · " + text)
                } else if let text = board.affirmation {
                    Text(verbatim: text)
                } else if let areas = model.areasLabel(board) {
                    Text(verbatim: areas)
                }
            }
            .font(Typo.sans(size)).foregroundStyle(Palette.ink)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
            if let area = board.area, let notice = model.photoNotice(area: area, layout: board.layout) {
                BoardPhotoNoticeText(notice: notice, size: 12)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// O cadeado dos murais fora do plano grátis: "Plano completo".
struct LockBadge: View {
    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "lock.fill").font(.system(size: 10, weight: .semibold))
            Text("Plano completo").font(Typo.sans(11, .semibold))
        }
        .foregroundStyle(Palette.ink)
        .padding(.vertical, 6).padding(.horizontal, 10)
        .glass(Capsule())
        .accessibilityElement(children: .combine)
    }
}

/// O coração de favorito (é o mesmo "fixar" de antes).
struct FavoriteButton: View {
    @Environment(AppModel.self) private var model
    let board: Board
    var size: CGFloat = 40

    var body: some View {
        Button { withAnimation(.easeOut(duration: 0.15)) { model.toggleFavorite(board.id) } } label: {
            Image(systemName: board.isFavorite ? "heart.fill" : "heart")
                .font(.system(size: size * 0.4, weight: .regular))
                .foregroundStyle(board.isFavorite ? Color(hex: 0xC5596B) : Palette.ink)
                .frame(width: size, height: size)
                .glass(Circle())
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(board.isFavorite ? Text("Remover dos favoritos") : Text("Favoritar"))
        .accessibilityIdentifier("mural.favorito")
    }
}
