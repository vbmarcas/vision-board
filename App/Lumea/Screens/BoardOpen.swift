import SwiftUI
import LumeaCore

/// O que abrir em tela cheia: os murais para passar de um para o outro, e o mural onde começa.
struct BoardsToView: Identifiable {
    let boards: [Board]
    let start: UUID
    var id: UUID { start }
}

/// Os murais em tela cheia (rodada 10, decisão 56). Arrastar para o lado passa para o próximo. Embaixo, o que ela mais usa:
/// Favoritar, Editar, Baixar e Enviar. No "…", trocar as fotos, ver na tela de bloqueio e excluir.
struct BoardViewer: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.scenePhase) private var scenePhase
    private let given: [Board]
    @State private var selection: UUID?
    /// Os que ela excluiu aqui: saem da fila na hora.
    @State private var gone: Set<UUID> = []
    @State private var download: DownloadState
    @State private var editing: Board?
    /// O mural excluído dentro do editor: sai da fila quando o editor terminar de fechar.
    @State private var deletedInEditor: UUID?
    @State private var previewing: Board?
    @State private var confirmingDelete = false
    @State private var toast: Toast?

    enum DownloadState { case idle, saving, saved, refused }
    enum Toast { case updated, noOther, deleted }

    init(_ view: BoardsToView) {
        given = view.boards
        _selection = State(initialValue: view.start)
        _download = State(initialValue: .idle)
    }

    /// Um mural só. `download` só muda na foto 11-mural-aberto-sem-acesso (o estado sem acesso às Fotos).
    init(board: Board, download: DownloadState = .idle) {
        given = [board]
        _selection = State(initialValue: board.id)
        _download = State(initialValue: download)
    }

    /// Os murais como estão agora (ela pode ter editado um), sem os excluídos.
    private var boards: [Board] {
        given.filter { !gone.contains($0.id) }.map { board in model.snapshot.boards.first { $0.id == board.id } ?? board }
    }

    var body: some View {
        let boards = boards
        let index = boards.firstIndex { $0.id == selection } ?? 0
        ZStack {
            Color.black.ignoresSafeArea()
            TabView(selection: $selection) {
                ForEach(boards) { board in
                    page(board).tag(Optional(board.id))
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()
            if let board = boards[safe: index] {
                controls(board, index: index, count: boards.count)
            } else {
                // Sem mural nenhum, a tela fecha sozinha; o X fica de qualquer jeito.
                closeButton.padding(.horizontal, 18).padding(.top, 8)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
        }
        // Outro mural, ou este mudou: o "Salvo" era da imagem de antes.
        .onChange(of: selection) { _, _ in download = .idle }
        .onChange(of: picture(boards[safe: index])) { _, _ in download = .idle }
        // Voltou dos Ajustes: dá para tentar de novo.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active, download == .refused, !model.isDemo { download = .idle }
        }
        .fullScreenCover(item: $editing, onDismiss: {
            guard let id = deletedInEditor else { return }
            deletedInEditor = nil
            leave(id)
        }) { board in
            BoardEditView(boardID: board.id, onDeleted: { deletedInEditor = board.id }).environment(model)
        }
        .fullScreenCover(item: $previewing) { BoardLockPreview(board: $0).environment(model) }
        .confirmationDialog(Text("Excluir este mural"), isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Excluir", role: .destructive) {
                guard let id = boards[safe: index]?.id, !model.isDemo else { return }
                model.deleteBoard(id)
                leave(id)
            }
            Button("Cancelar", role: .cancel) {} // botoes.py: o cancelar do sistema só fecha a confirmação
        } message: {
            Text("Ele sai da sua lista de murais. Suas fotos continuam salvas.")
        }
    }

    // MARK: - O mural

    private func page(_ board: Board) -> some View {
        ZStack {
            Collage(board: board, gap: 3, cornerRadius: 0, padding: 0).ignoresSafeArea()
            LinearGradient(stops: [
                .init(color: .black.opacity(0.25), location: 0),
                .init(color: .black.opacity(0), location: 0.2),
                .init(color: .black.opacity(0), location: 0.6),
                .init(color: .black.opacity(0.45), location: 1),
            ], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            if let text = board.affirmation {
                AffirmationPlate(text: text, size: 21, opacity: 0.92)
                    .padding(.horizontal, 50)
                    .offset(y: -30)
            }
        }
    }

    // MARK: - Os botões

    private var closeButton: some View {
        GlassCircleButton(systemImage: "xmark", label: "Fechar") { dismiss() }
    }

    private func controls(_ board: Board, index: Int, count: Int) -> some View {
        VStack(spacing: 0) {
            ZStack {
                HStack {
                    closeButton
                    Spacer()
                    moreMenu(board)
                }
                if count > 1 {
                    Text("\(index + 1) de \(count)")
                        .font(Typo.sans(13, .medium)).foregroundStyle(Palette.ink).monospacedDigit()
                        .padding(.vertical, 7).padding(.horizontal, 14)
                        .glass(Capsule())
                        .accessibilityIdentifier("mural.contagem")
                }
            }
            Spacer()
            message.padding(.bottom, 8)
            HStack(spacing: 0) {
                // Favorito é o mesmo "fixar" de antes (rodada 7a, item 52).
                if board.isFavorite {
                    actionButton("heart.fill", "Favorito", color: Palette.heart) { model.toggleFavorite(board.id) }
                        .accessibilityLabel(Text("Remover dos favoritos"))
                } else {
                    actionButton("heart", "Favoritar") { model.toggleFavorite(board.id) }
                }
                actionButton("pencil", "Editar") { editing = board }
                    .accessibilityIdentifier("mural.editar")
                downloadButton(board)
                ShareLink(item: BoardImage(board: board), preview: SharePreview(Text("Mural do dia"))) {
                    actionLabel("square.and.arrow.up", "Enviar")
                }
                .buttonStyle(PressStyle())
            }
            .frame(height: 66)
            .glass(Capsule())
        }
        .padding(.horizontal, 18)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private func moreMenu(_ board: Board) -> some View {
        Menu {
            Button {
                guard !model.isDemo else { return }
                show(model.remountBoard(board.id) ? .updated : .noOther)
            } label: {
                Label("Trocar as fotos", systemImage: "arrow.triangle.2.circlepath")
            }
            Button { previewing = board } label: { Label("Ver na tela de bloqueio", systemImage: "lock.iphone") }
            Divider()
            Button(role: .destructive) { confirmingDelete = true } label: { Label("Excluir", systemImage: "trash") }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.ink)
                .frame(width: 42, height: 42)
                .glass(Circle())
                .contentShape(Rectangle())
        }
        .accessibilityLabel(Text("Mais opções do mural"))
        .accessibilityIdentifier("mural.mais")
    }

    /// O aviso curto acima dos botões.
    @ViewBuilder private var message: some View {
        if download == .refused {
            // Sem acesso às Fotos: diz o que fazer (texto do Redator, R13).
            pill(Text("Para salvar, permita o acesso às Fotos em Ajustes."))
        } else if let toast {
            switch toast {
            case .updated: pill(Text("Mural atualizado."))
            case .noOther: pill(Text("Não há outras fotos para este mural."))
            case .deleted: pill(Text("Mural excluído."))
            }
        }
    }

    private func pill(_ text: Text) -> some View {
        text.font(Typo.sans(12.5, .medium)).foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .padding(.vertical, 8).padding(.horizontal, 14)
            .glass(Capsule())
            .transition(.opacity)
    }

    /// O que sai na imagem baixada.
    private func picture(_ board: Board?) -> [String] {
        guard let board else { return [] }
        return [String(board.layout.photoCount), board.affirmation ?? ""] + board.photos.map(\.id)
    }

    /// "Baixar": guarda a imagem do mural no app Fotos (só adicionar; o aviso do sistema aparece na 1ª vez).
    @ViewBuilder
    private func downloadButton(_ board: Board) -> some View {
        switch download {
        case .idle, .saving:
            actionButton("arrow.down.to.line", "Baixar") {
                guard download == .idle, !model.isDemo else { return }
                download = .saving
                Task {
                    let saved = await PhotoAlbum.saveToLibrary(board)
                    // Ela já passou para outro mural, ou mudou este: o "Salvo" não é daquele.
                    if selection == board.id, download == .saving { download = saved ? .saved : .refused }
                }
            }
        case .saved:
            actionLabel("checkmark", "Salvo")
        case .refused:
            actionButton("gearshape", "Ajustes") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            .accessibilityIdentifier("mural.ajustes")
        }
    }

    private func actionButton(_ icon: String, _ title: LocalizedStringKey, color: Color = Palette.ink,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) { actionLabel(icon, title, color: color) }
            .buttonStyle(PressStyle())
    }

    private func actionLabel(_ icon: String, _ title: LocalizedStringKey, color: Color = Palette.ink) -> some View {
        VStack(spacing: 2) {
            Image(systemName: icon).font(.system(size: 19, weight: .light)).foregroundStyle(color)
            Text(title).font(Typo.sans(10.5, .medium)).foregroundStyle(Palette.ink)
        }
        .frame(maxWidth: .infinity, minHeight: 56)
        .contentShape(Rectangle())
    }

    // MARK: - Ações

    /// O mural excluído sai da fila; fica o vizinho ou, sem nenhum, a tela fecha.
    private func leave(_ id: UUID) {
        let list = boards
        let index = list.firstIndex { $0.id == id } ?? 0
        let neighbor = list[safe: index + 1]?.id ?? (index > 0 ? list[safe: index - 1]?.id : nil)
        gone.insert(id)
        guard let neighbor else { return dismiss() }
        selection = neighbor
        show(.deleted)
    }

    private func show(_ new: Toast) {
        withAnimation(.easeOut(duration: 0.2)) { toast = new }
        Task {
            try? await Task.sleep(for: .seconds(1.8))
            withAnimation(.easeIn(duration: 0.2)) { toast = nil }
        }
    }
}

/// A imagem do mural para "Enviar", feita só quando ela escolhe enviar.
struct BoardImage: Transferable {
    let board: Board

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .jpeg) { item in
            await MainActor.run { PhotoAlbum.render(item.board)?.jpegData(compressionQuality: 0.9) } ?? Data()
        }
    }
}
