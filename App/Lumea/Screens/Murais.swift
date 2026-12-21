import SwiftUI
import UniformTypeIdentifiers
import LumeaCore

/// Aba Murais, a biblioteca (rodada 7a, itens 51 e 52; decisão 48; textos da seção 8.1 do
/// AJUSTES_FOTOS_E_MURAIS.md). De cima para baixo:
/// - "Murais", o botão de visão (carrossel ou grade) e o "+" (gerar);
/// - os filtros que rolam para o lado: Todos · Favoritos · Misturados · uma ficha por área que tem mural;
/// - o carrossel (um mural por vez, o padrão) ou a grade de 2 colunas; o app lembra a última forma;
/// - a linha da tela de bloqueio.
/// Ordem: o mural de hoje primeiro em "Todos"; depois os favoritos; depois os mais novos. No grátis, os
/// murais fora da troca aparecem com cadeado, e tocar neles abre a folha do limite.
struct MuraisView: View {
    @Environment(AppModel.self) private var model
    /// Foto do fim da tela (modo de demonstração): sem rolagem agora, fica para a compatibilidade.
    var scrollToEnd = false

    @AppStorage("murais.grade") private var asGrid = false
    @AppStorage("murais.filtro") private var filterKey = BoardFilter.all.key
    @State private var selection: UUID?
    @State private var openBoard: Board?
    @State private var editing: Board?
    @State private var showGuide = false
    @State private var showPaywall = false
    @State private var boardLimit = false
    @State private var deletedToast = false
    @State private var saved: UUID?
    @State private var generate: GenerateRequest?

    /// A folha "Gerar murais", com as áreas já marcadas (vazio: nenhuma).
    struct GenerateRequest: Identifiable {
        let id = UUID()
        var areas: [LifeArea]
    }

    private var filter: BoardFilter {
        BoardLibrary.valid(BoardFilter(key: filterKey) ?? .all, in: model.snapshot.boards)
    }

    var body: some View {
        let boards = model.boards(filter)
        GeometryReader { geo in
            VStack(alignment: .leading, spacing: 0) {
                header
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                if model.snapshot.boards.isEmpty {
                    emptyState.padding(.horizontal, 20).padding(.top, 24)
                    Spacer(minLength: 0)
                } else {
                    chips.padding(.top, 10)
                    if boards.isEmpty {
                        emptyFilter.padding(.horizontal, 20).padding(.top, 24)
                        Spacer(minLength: 0)
                    } else if asGrid {
                        grid(boards)
                    } else {
                        carousel(boards, height: max(240, geo.size.height * 0.5))
                    }
                }
                lockLine
                    .padding(.horizontal, 20)
                    .padding(.bottom, Metrics.tabBarClearance)
            }
        }
        .background(Palette.background)
        .overlay(alignment: .bottom) {
            if deletedToast {
                Text("Mural excluído.").font(Typo.sans(13, .medium)).foregroundStyle(Palette.ink)
                    .padding(.vertical, 10).padding(.horizontal, 16).glass(Capsule())
                    .padding(.bottom, Metrics.tabBarClearance + 40)
                    .transition(.opacity)
            }
        }
        .onAppear {
            model.recordTodayBoard()
            takeRequest()
            keepSelection(model.boards(filter).map(\.id))
        }
        .onChange(of: model.requestedBoardID) { _, _ in takeRequest() }
        .onChange(of: boards.map(\.id)) { _, ids in keepSelection(ids) }
        .fullScreenCover(item: $openBoard) { BoardFullView(board: $0).environment(model) }
        .fullScreenCover(item: $editing) { board in
            BoardEditView(boardID: board.id, onDeleted: { showDeleted() }).environment(model)
        }
        .fullScreenCover(isPresented: $showGuide) { LockGuideView().environment(model) }
        .sheet(item: $generate) { request in
            GenerateBoardsSheet(areas: request.areas, onSeeBoards: { ids in show(ids) })
                .environment(model)
        }
        .freeLimitFlow(isPresented: $boardLimit, kind: .boards) { showPaywall = true }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallScreen(onClose: { showPaywall = false }, onFree: { showPaywall = false }, onStartTrial: {
                showPaywall = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { generate = GenerateRequest(areas: []) }
            })
            .environment(model)
        }
    }

    // MARK: - Topo e filtros

    private var header: some View {
        HStack(alignment: .center, spacing: 10) {
            Text("Murais").font(Typo.serif(32)).foregroundStyle(Palette.ink)
            Spacer()
            if !model.snapshot.boards.isEmpty {
                Button { withAnimation(.easeOut(duration: 0.2)) { asGrid.toggle() } } label: {
                    Image(systemName: asGrid ? "rectangle.portrait" : "square.grid.2x2")
                        .font(.system(size: 16, weight: .regular)).foregroundStyle(Palette.ink)
                        .frame(width: 44, height: 44).glass(Circle())
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(asGrid ? Text("Ver em carrossel") : Text("Ver em grade"))
                .accessibilityIdentifier("murais.forma")
            }
            Button { askGenerate([]) } label: {
                Image(systemName: "plus").font(.system(size: 18, weight: .regular)).foregroundStyle(Palette.ink)
                    .frame(width: 44, height: 44).glass(Circle())
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(Text("Gerar murais"))
            .accessibilityIdentifier("murais.gerar")
        }
    }

    private var chips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(model.boardChips) { chip in chipButton(chip) }
            }
            .padding(.horizontal, 20)
        }
    }

    private func chipButton(_ chip: BoardFilterChip) -> some View {
        let on = chip.filter == filter
        return Button {
            withAnimation(.easeOut(duration: 0.2)) { filterKey = chip.filter.key }
        } label: {
            HStack(spacing: 6) {
                if case .area(let area) = chip.filter {
                    Circle().fill(Palette.area(area)).frame(width: 8, height: 8)
                }
                chipTitle(chip)
                    .font(Typo.sans(13, on ? .semibold : .regular))
                    .foregroundStyle(on ? Color.white : Palette.ink)
                    .lineLimit(1)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 36)
            .background(on ? Palette.accent : Color.clear, in: Capsule())
            .overlay(Capsule().stroke(on ? Palette.accent : Palette.line, lineWidth: 1))
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityIdentifier("murais.filtro." + chip.filter.key)
    }

    private func chipTitle(_ chip: BoardFilterChip) -> Text {
        switch chip.filter {
        case .all: return Text("Todos · \(chip.count)")
        case .favorites: return Text("Favoritos · \(chip.count)")
        case .mixed: return Text("Misturados · \(chip.count)")
        case .area(let area): return Text(verbatim: model.areaName(area) + " · " + String(chip.count))
        }
    }

    // MARK: - Carrossel

    private func carousel(_ boards: [Board], height: CGFloat) -> some View {
        VStack(spacing: 0) {
            TabView(selection: $selection) {
                ForEach(boards) { board in
                    page(board, height: height).tag(Optional(board.id))
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            let index = boards.firstIndex { $0.id == selection } ?? 0
            Text("\(index + 1) de \(boards.count)")
                .font(Typo.sans(12)).foregroundStyle(Palette.muted).monospacedDigit()
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("murais.contagem")
        }
    }

    private func page(_ board: Board, height: CGFloat) -> some View {
        let isToday = board.id == model.todayBoard?.id && filter == .all
        let locked = model.isLocked(board)
        return VStack(alignment: .leading, spacing: 10) {
            Button { tap(board) } label: {
                Collage(board: board, gap: 3, cornerRadius: 0, padding: 0)
                    .frame(maxWidth: .infinity)
                    .frame(height: height)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(alignment: .topLeading) {
                        if isToday {
                            Text("Mural de hoje").font(Typo.sans(11.5, .semibold)).foregroundStyle(Palette.ink)
                                .padding(.vertical, 6).padding(.horizontal, 12).glass(Capsule())
                                .padding(12)
                        } else if locked {
                            LockBadge().padding(12)
                        }
                    }
            }
            .buttonStyle(PressStyle())
            .accessibilityIdentifier(isToday ? "hoje.mural" : "murais.mural")
            .accessibilityLabel(Text("Abrir o mural do dia"))
            .overlay(alignment: .topTrailing) { FavoriteButton(board: board).padding(10) }
            BoardCaption(board: board)
            HStack(spacing: 10) {
                Button { if locked { boardLimit = true } else { editing = board } } label: {
                    actionLabel("Editar", icon: "pencil")
                }
                .buttonStyle(PressStyle())
                .accessibilityIdentifier("murais.editar")
                if locked {
                    Button { boardLimit = true } label: { actionLabel("Compartilhar", icon: "square.and.arrow.up") }
                        .buttonStyle(PressStyle())
                } else {
                    shareMenu(board)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    /// "Compartilhar": Baixar (no app Fotos) e Enviar.
    private func shareMenu(_ board: Board) -> some View {
        Menu {
            Button {
                guard !model.isDemo else { return }
                Task { if await PhotoAlbum.saveToLibrary(board) { saved = board.id } }
            } label: {
                if saved == board.id {
                    Label("Salvo", systemImage: "checkmark")
                } else {
                    Label("Baixar", systemImage: "arrow.down.to.line")
                }
            }
            ShareLink(item: BoardImage(board: board), preview: SharePreview(Text("Mural do dia"))) {
                Label("Enviar", systemImage: "square.and.arrow.up")
            }
        } label: {
            actionLabel("Compartilhar", icon: "square.and.arrow.up")
        }
        .accessibilityIdentifier("murais.compartilhar")
    }

    private func actionLabel(_ title: LocalizedStringKey, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 13, weight: .regular))
            Text(title).font(Typo.sans(14, .semibold))
        }
        .foregroundStyle(Palette.accent)
        .frame(maxWidth: .infinity, minHeight: 44)
        .card()
    }

    // MARK: - Grade

    private func grid(_ boards: [Board]) -> some View {
        ScrollView(showsIndicators: false) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 16) {
                ForEach(boards) { board in gridTile(board) }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 12)
        }
    }

    private func gridTile(_ board: Board) -> some View {
        let isToday = board.id == model.todayBoard?.id && filter == .all
        let locked = model.isLocked(board)
        return VStack(alignment: .leading, spacing: 6) {
            Button {
                if locked {
                    boardLimit = true
                } else {
                    // Tocar na grade abre o carrossel nesse mural.
                    selection = board.id
                    withAnimation(.easeOut(duration: 0.2)) { asGrid = false }
                }
            } label: {
                Collage(board: board, gap: 2, cornerRadius: 0, padding: 0)
                    .frame(maxWidth: .infinity)
                    .aspectRatio(0.8, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(alignment: .topLeading) {
                        if isToday {
                            Text("Mural de hoje").font(Typo.sans(10, .semibold)).foregroundStyle(Palette.ink)
                                .padding(.vertical, 4).padding(.horizontal, 8).glass(Capsule())
                                .padding(8)
                        } else if locked {
                            Image(systemName: "lock.fill").font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(Palette.ink)
                                .frame(width: 26, height: 26).glass(Circle()).padding(8)
                                .accessibilityLabel(Text("Plano completo"))
                        }
                    }
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(Text("Ver em carrossel"))
            .overlay(alignment: .topTrailing) { FavoriteButton(board: board, size: 34).padding(6) }
            if let areas = model.areasLabel(board) {
                Text(verbatim: areas).capsLabel(10, color: Palette.muted, tracking: 0.08).lineLimit(1)
            }
            if let text = board.affirmation {
                Text(verbatim: text).font(Typo.sans(12.5)).foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: - Vazios e tela de bloqueio

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Nenhum mural ainda").font(Typo.sans(17, .semibold)).foregroundStyle(Palette.ink)
            if model.snapshot.goals.isEmpty {
                Text("Crie uma meta e gere murais com as suas fotos.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                WideButton(title: "Criar uma meta") { model.requestedTab = .goals }
                    .padding(.top, 8)
            } else {
                Text("Gere murais a partir das suas metas.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                WideButton(title: "Gerar murais", icon: "sparkles") { askGenerate([]) }
                    .padding(.top, 8)
            }
        }
    }

    /// Filtro sem mural: uma linha e o botão de gerar.
    private var emptyFilter: some View {
        VStack(alignment: .leading, spacing: 10) {
            switch filter {
            case .favorites:
                Text("Nenhum favorito ainda. Toque no coração de um mural.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
            case .mixed:
                Text("Nenhum mural misturado ainda.").font(Typo.sans(14)).foregroundStyle(Palette.muted)
                WideButton(title: "Gerar murais", icon: "sparkles", style: .outline) { askGenerate([]) }
            case .area(let area):
                Text("Nenhum mural de \(model.areaName(area)) ainda.").font(Typo.sans(14)).foregroundStyle(Palette.muted)
                WideButton(title: "Gerar murais de \(model.areaName(area))", icon: "sparkles", style: .outline) {
                    askGenerate([area])
                }
            case .all:
                EmptyView()
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// A linha pequena do fim, com o plural certo (1 mural / N murais).
    /// Item 70: diz a verdade. O app não sabe se ela trocou o fundo, então nunca "ativa": diz se o álbum existe.
    private var lockLine: some View {
        let albumCount = model.lockAlbumCount
        return Button { showGuide = true } label: {
            HStack(spacing: 8) {
                Image(systemName: "lock").font(.system(size: 12, weight: .regular)).foregroundStyle(Palette.accent)
                Group {
                    if let boardCount = albumCount, boardCount > 0 { // 0: o álbum antigo, antes da 1ª atualização
                        if boardCount == 1 {
                            Text("Álbum \(AppIdentity.name) · 1 mural")
                        } else {
                            Text("Álbum \(AppIdentity.name) · \(boardCount) murais")
                        }
                    } else if model.rotationPool.isEmpty {
                        Text("Tela de bloqueio: nenhum mural ainda")
                    } else {
                        Text("Tela de bloqueio · Configurar")
                    }
                }
                .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .light)).foregroundStyle(Palette.handle)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier("murais.bloqueio")
    }

    // MARK: - Ações

    /// Tocar no mural: abre em tela cheia; o bloqueado do grátis abre a folha do limite.
    private func tap(_ board: Board) {
        if model.isLocked(board) { boardLimit = true } else { openBoard = board }
    }

    /// "+" e os botões de gerar. No grátis, a folha do limite antes da assinatura (item 49).
    private func askGenerate(_ areas: [LifeArea]) {
        guard model.canGenerateBoards else {
            boardLimit = true
            return
        }
        generate = GenerateRequest(areas: areas)
    }

    /// "Ver em Murais" da folha: o filtro da área gerada e o 1º mural criado.
    private func show(_ ids: [UUID]) {
        let created = model.snapshot.boards.filter { ids.contains($0.id) }
        if !created.isEmpty { filterKey = BoardGeneration.filterAfterGenerating(created).key }
        asGrid = false
        selection = ids.first
    }

    /// O pedido de outra tela ("Ver em Murais" de uma meta): o filtro e o mural.
    private func takeRequest() {
        guard let id = model.requestedBoardID else { return }
        if let requested = model.requestedBoardFilter { filterKey = requested.key }
        asGrid = false
        selection = id
        model.requestedBoardID = nil
        model.requestedBoardFilter = nil
    }

    private func keepSelection(_ ids: [UUID]) {
        if selection == nil || !ids.contains(where: { $0 == selection }) { selection = ids.first }
    }

    private func showDeleted() {
        withAnimation(.easeOut(duration: 0.2)) { deletedToast = true }
        Task {
            try? await Task.sleep(for: .seconds(1.8))
            withAnimation(.easeIn(duration: 0.2)) { deletedToast = false }
        }
    }
}

/// A imagem do mural para "Enviar", feita só quando ela escolhe enviar.
private struct BoardImage: Transferable {
    let board: Board

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .jpeg) { item in
            await MainActor.run { PhotoAlbum.render(item.board)?.jpegData(compressionQuality: 0.9) } ?? Data()
        }
    }
}
