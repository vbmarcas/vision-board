import SwiftUI
import PhotosUI
import LumeaCore

/// "Editar mural" (rodada 6b, itens 45 e 48; rodada 7a, item 56; textos da seção 8.5 do
/// AJUSTES_FOTOS_E_MURAIS.md). De cima para baixo: as fotos (tocar troca a foto; em "Trocar de lugar", tocar
/// em duas troca as duas de lugar), o formato (4, 6 ou 9), "Adicionar do iPhone", o título, a frase, o
/// favorito, "Ver na tela de bloqueio", "Trocar todas as fotos" e "Excluir este mural". Tudo salva na hora (a
/// troca de hoje usa a versão editada). As fotos para escolher são só das áreas do mural (decisões 47 e 48).
/// A ordem muda por toque, não por arrastar: o arrastar numa grade precisa de teste no aparelho (sem Mac
/// nesta rodada), e o toque é mais fácil de acertar com uma mão.
struct BoardEditView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let boardID: UUID
    /// Depois de excluir: quem abriu mostra "Mural excluído." (a aba Murais).
    var onDeleted: (() -> Void)? = nil
    @State private var choosingSlot: Int?
    @State private var changingPhrase = false
    @State private var confirmingDelete = false
    @State private var toast = false
    /// "Trocar de lugar": ligado, o 1º toque marca uma foto e o 2º troca as duas.
    @State private var swapping = false
    @State private var firstSwap: Int?
    @State private var title = ""
    @FocusState private var typingTitle: Bool
    @State private var previewing = false
    @State private var picking = false
    @State private var picked: [PhotosPickerItem] = []
    @State private var adding = false
    @State private var alreadyHere = false
    @State private var layoutShort = false

    private var board: Board? { model.snapshot.boards.first { $0.id == boardID } }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { finish() }
            }
            .padding(.top, 6)
            Text("Editar mural").font(Typo.serif(30)).foregroundStyle(Palette.ink)
            Group {
                if swapping {
                    Text("Toque em duas fotos para trocar de lugar.")
                } else {
                    Text("Toque em uma foto para trocar.")
                }
            }
            .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
            .padding(.top, 4)
            ScrollView(showsIndicators: false) {
                if let board {
                    content(board)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            WideButton(title: "Pronto") { finish() }
                .padding(.bottom, Metrics.bottomExtra)
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .keyboardOKBar()
        .overlay(alignment: .bottom) {
            if toast {
                Text("Mural atualizado.").font(Typo.sans(13, .medium)).foregroundStyle(Palette.ink)
                    .padding(.vertical, 10).padding(.horizontal, 16).glass(Capsule())
                    .padding(.bottom, 90)
                    .transition(.opacity)
            }
        }
        .overlay {
            if adding {
                ProgressView()
                    .controlSize(.large)
                    .padding(28)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
        .onAppear { title = board?.title ?? "" }
        .sheet(isPresented: Binding(get: { choosingSlot != nil }, set: { if !$0 { choosingSlot = nil } })) {
            if let slot = choosingSlot, let board, board.photos.indices.contains(slot) {
                PhotoChoiceSheet(current: board.photos[slot].id,
                                 choices: model.editChoices(forBoard: boardID, at: slot)) { photoID in
                    model.replacePhoto(inBoard: boardID, at: slot, with: photoID)
                    choosingSlot = nil
                    showToast()
                }
                .environment(model)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Palette.background)
            }
        }
        .sheet(isPresented: $changingPhrase) {
            PhraseSheet(boardID: boardID) { showToast() }
                .environment(model)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Palette.background)
        }
        .fullScreenCover(isPresented: $previewing) {
            if let board { BoardLockPreview(board: board).environment(model) }
        }
        .photosPicker(isPresented: $picking, selection: $picked, maxSelectionCount: 1,
                      matching: .images, preferredItemEncoding: .compatible)
        .onChange(of: picked) { _, items in addFromPhone(items) }
        .alert(Text("Esta foto já está nos seus murais."), isPresented: $alreadyHere) {
            Button("Entendi", role: .cancel) {} // botoes.py: o botão de cancelar fecha o aviso
        }
        .confirmationDialog(Text("Excluir este mural"), isPresented: $confirmingDelete, titleVisibility: .visible) {
            Button("Excluir", role: .destructive) {
                model.deleteBoard(boardID)
                onDeleted?()
                dismiss()
            }
            Button("Cancelar", role: .cancel) {} // botoes.py: o cancelar do sistema só fecha a confirmação
        } message: {
            if model.snapshot.boards.count == 1 {
                Text("Ele sai da sua lista de murais. Suas fotos continuam salvas.") + Text(verbatim: "\n")
                    + Text("A tela de bloqueio deixa de trocar até você gerar outro mural.")
            } else {
                Text("Ele sai da sua lista de murais. Suas fotos continuam salvas.")
            }
        }
    }

    /// Em partes pequenas, para o compilador conferir os tipos depressa.
    private func content(_ board: Board) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            photosPart(board)
            layoutPart(board)
            textPart(board)
            morePart(board)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func photosPart(_ board: Board) -> some View {
        let area = BoardEditing.area(of: board)
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
            ForEach(Array(board.photos.enumerated()), id: \.offset) { index, photo in
                Button { tapPhoto(index) } label: {
                    Color.clear
                        .aspectRatio(1, contentMode: .fit)
                        .overlay { GeometryReader { geo in PhotoTile(photoID: photo.id, size: geo.size) } }
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay {
                            if firstSwap == index {
                                RoundedRectangle(cornerRadius: 10, style: .continuous).stroke(Palette.accent, lineWidth: 3)
                            }
                        }
                        .overlay(alignment: .bottomTrailing) {
                            Image(systemName: swapping ? "arrow.left.arrow.right" : "arrow.triangle.2.circlepath")
                                .font(.system(size: 11, weight: .semibold)).foregroundStyle(Palette.ink)
                                .frame(width: 24, height: 24).glass(Circle()).padding(5)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(swapping ? Text("Trocar de lugar") : Text("Trocar esta foto"))
                .accessibilityAddTraits(firstSwap == index ? .isSelected : [])
            }
        }
        .padding(.top, 16)
        if let area, let notice = model.photoNotice(area: area, layout: board.layout) {
            BoardPhotoNoticeText(notice: notice).padding(.top, 8)
        }
    }

    @ViewBuilder
    private func layoutPart(_ board: Board) -> some View {
        section("Ordem das fotos")
        Group {
            if swapping {
                editAction("Pronto", icon: "checkmark") { toggleSwapping() }
            } else {
                editAction("Trocar de lugar", icon: "arrow.left.arrow.right") { toggleSwapping() }
            }
        }
        .accessibilityIdentifier("editar.trocar-lugar")

        section("Formato")
        HStack(spacing: 6) {
            layoutChip(.four, board: board) { Text("4 fotos") }
            layoutChip(.six, board: board) { Text("6 fotos") }
            layoutChip(.nine, board: board) { Text("9 fotos") }
        }
        if layoutShort {
            Text("Poucas fotos destas áreas para este formato. Tente um formato menor.")
                .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 6)
        }

        VStack(alignment: .leading, spacing: 2) {
            editAction("Adicionar do iPhone", icon: "photo.badge.plus") { picking = true }
                .accessibilityIdentifier("editar.adicionar")
            Text("A foto entra com a área do mural.")
                .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
        }
        .padding(.top, 14)
    }

    @ViewBuilder
    private func textPart(_ board: Board) -> some View {
        section("Título")
        TextField("Nome do mural", text: $title)
            .font(Typo.sans(15)).foregroundStyle(Palette.ink)
            .focused($typingTitle)
            .submitLabel(.done)
            .onSubmit { saveTitle() }
            .onChange(of: typingTitle) { _, focused in if !focused { saveTitle() } }
            .padding(.horizontal, 14)
            .frame(minHeight: 48)
            .card(14)
            .accessibilityIdentifier("editar.titulo")

        section("Frase")
        if let text = board.affirmation {
            Text(text).font(Typo.serifItalic(19)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        editAction("Trocar frase", icon: "text.quote") { changingPhrase = true }
            .accessibilityIdentifier("editar.frase")
    }

    @ViewBuilder
    private func morePart(_ board: Board) -> some View {
        VStack(spacing: 0) {
            Button { withAnimation(.easeOut(duration: 0.15)) { model.toggleFavorite(boardID) } } label: {
                HStack(spacing: 10) {
                    Image(systemName: board.isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(board.isFavorite ? Color(hex: 0xC5596B) : Palette.accent)
                    Text("Favorito").font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
                    Spacer(minLength: 0)
                    Image(systemName: board.isFavorite ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(board.isFavorite ? Palette.accent : Palette.handle)
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(board.isFavorite ? Text("Remover dos favoritos") : Text("Favoritar"))
            .accessibilityIdentifier("editar.favorito")
        }
        .padding(.top, 18)

        VStack(alignment: .leading, spacing: 2) {
            editAction("Ver na tela de bloqueio", icon: "lock.iphone") { previewing = true }
                .accessibilityIdentifier("editar.previa")
            Text("Assim o mural aparece com o relógio.")
                .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
        }
        .padding(.top, 6)

        VStack(alignment: .leading, spacing: 2) {
            editAction("Trocar todas as fotos", icon: "arrow.triangle.2.circlepath") {
                if model.remountBoard(boardID) { showToast() }
            }
            .accessibilityIdentifier("editar.todas")
            if let areas = model.areasLabel(board) {
                Text("Escolhemos outras fotos da área \(areas).")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 14)
        Button(role: .destructive) { confirmingDelete = true } label: {
            Text("Excluir este mural").font(Typo.sans(14.5, .semibold)).foregroundStyle(Color.red)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.top, 22)
        .padding(.bottom, 16)
        .accessibilityIdentifier("editar.excluir")
    }

    private func section(_ title: LocalizedStringKey) -> some View {
        Text(title).capsLabel(11, color: Palette.muted, tracking: 0.12)
            .padding(.top, 22)
            .padding(.bottom, 6)
    }

    private func layoutChip(_ layout: BoardLayout, board: Board, @ViewBuilder label: () -> Text) -> some View {
        let on = board.layout == layout
        return Button {
            guard !on else { return }
            withAnimation(.easeOut(duration: 0.2)) {
                layoutShort = !model.changeLayout(layout, ofBoard: boardID)
                firstSwap = nil
            }
            if !layoutShort { showToast() }
        } label: {
            label()
                .font(Typo.sans(13, on ? .semibold : .regular))
                .foregroundStyle(on ? Color.white : Palette.ink)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(on ? Palette.accent : Color.clear, in: Capsule())
                .overlay(Capsule().stroke(on ? Palette.accent : Palette.line, lineWidth: 1))
                .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func editAction(_ title: LocalizedStringKey, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon).font(.system(size: 13, weight: .regular)).foregroundStyle(Palette.accent)
                Text(title).font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.accent)
                Spacer(minLength: 0)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }

    // MARK: - Ações

    private func toggleSwapping() {
        withAnimation(.easeOut(duration: 0.15)) {
            swapping.toggle()
            firstSwap = nil
        }
    }

    private func tapPhoto(_ index: Int) {
        guard swapping else {
            choosingSlot = index
            return
        }
        if let first = firstSwap {
            firstSwap = nil
            guard first != index else { return }
            withAnimation(.easeOut(duration: 0.2)) { model.swapPhotos(inBoard: boardID, first, index) }
        } else {
            firstSwap = index
        }
    }

    private func saveTitle() {
        guard let board, (board.title ?? "") != title.trimmingCharacters(in: .whitespacesAndNewlines) else { return }
        model.setTitle(title, ofBoard: boardID)
    }

    private func finish() {
        saveTitle()
        dismiss()
    }

    /// "Adicionar do iPhone": a cópia sem metadados, como em "Adicionar suas fotos"; a área é a do mural.
    private func addFromPhone(_ items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        picked = []
        adding = true
        let known = Set(model.snapshot.userPhotos.compactMap(\.sourceHash))
        Task {
            let result = await AddPhotosFlow.prepare(items, known: known)
            adding = false
            if let draft = result.drafts.first {
                model.addPhoto(draft, toBoard: boardID, slot: firstSwap)
                firstSwap = nil
                showToast()
            } else if result.repeated > 0 {
                alreadyHere = true
            }
        }
    }

    private func showToast() {
        withAnimation(.easeOut(duration: 0.2)) { toast = true }
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation(.easeIn(duration: 0.2)) { toast = false }
        }
    }
}

/// "Ver na tela de bloqueio" (item 56): o mural do tamanho da tela, como o app grava no álbum, com o relógio
/// por cima. A frase fica no meio, fora do lugar do relógio (no iPhone SE a tela é mais baixa e o iPhone corta
/// em cima e embaixo; o meio continua igual).
struct BoardLockPreview: View {
    @Environment(\.dismiss) private var dismiss
    let board: Board

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Collage(board: board, gap: 4, cornerRadius: 0, padding: 0,
                    affirmation: board.affirmation, affirmationSize: 19)
                .aspectRatio(393.0 / 852.0, contentMode: .fill)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipped()
                .ignoresSafeArea()
            VStack(spacing: 2) {
                Text(Date.now, format: .dateTime.weekday(.wide).day().month(.wide))
                    .font(.system(size: 19, weight: .semibold))
                Text(Date.now, format: .dateTime.hour().minute())
                    .font(.system(size: 88, weight: .semibold, design: .rounded))
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
            }
            .foregroundStyle(Color.white)
            .shadow(color: Color.black.opacity(0.25), radius: 8)
            .padding(.top, 54)
            .frame(maxHeight: .infinity, alignment: .top)
            .accessibilityHidden(true)
            VStack(spacing: 4) {
                Spacer()
                Text("Assim o mural aparece com o relógio.")
                    .font(Typo.sans(13, .medium)).foregroundStyle(Palette.ink)
                    .padding(.vertical, 8).padding(.horizontal, 14).glass(Capsule())
                WideButton(title: "Pronto") { dismiss() }
                    .padding(.horizontal, Metrics.screenPadding)
                    .padding(.bottom, Metrics.bottomExtra)
            }
        }
    }
}

/// "Trocar frase": as sugestões das áreas do mural e "Escreva a sua".
private struct PhraseSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let boardID: UUID
    let onChanged: () -> Void
    @State private var writing = false
    @State private var own = ""
    @FocusState private var typing: Bool

    var body: some View {
        let board = model.snapshot.boards.first { $0.id == boardID }
        VStack(alignment: .leading, spacing: 12) {
            Text("Trocar frase").font(Typo.serif(24)).foregroundStyle(Palette.ink).padding(.top, 24)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 8) {
                    if let areas = board.flatMap({ model.areasLabel($0) }) {
                        Text("Sugestões para \(areas)").capsLabel(11, color: Palette.muted, tracking: 0.12)
                    }
                    ForEach(model.phraseSuggestions(forBoard: boardID), id: \.self) { text in
                        Button { use(text) } label: {
                            Text(verbatim: text).font(Typo.serifItalic(17)).foregroundStyle(Palette.ink)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                .padding(.horizontal, 14).padding(.vertical, 6)
                                .card()
                        }
                        .buttonStyle(PressStyle())
                    }
                    if writing {
                        TextField("Sua frase", text: $own, axis: .vertical)
                            .font(Typo.sans(15)).foregroundStyle(Palette.ink)
                            .lineLimit(2...4)
                            .focused($typing)
                            .returnClosesKeyboard($own)
                            .padding(14)
                            .card()
                            .padding(.top, 8)
                        WideButton(title: "Usar esta frase") { use(own) }
                            .disabled(own.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    } else {
                        Button {
                            writing = true
                            typing = true
                        } label: {
                            Text("Escreva a sua").font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.accent)
                                .frame(minHeight: 44)
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)
                    }
                }
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .padding(.horizontal, Metrics.screenPadding)
        .keyboardOKBar() // folha própria: a barra do OK não vem da tela de baixo
    }

    private func use(_ text: String) {
        model.setAffirmation(text, ofBoard: boardID)
        onChanged()
        dismiss()
    }
}

/// As fotos da área do quadro, para escolher uma.
private struct PhotoChoiceSheet: View {
    let current: String
    let choices: [String]
    let onPick: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Escolha uma foto").font(Typo.serif(24)).foregroundStyle(Palette.ink).padding(.top, 24)
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                    ForEach(choices, id: \.self) { photoID in
                        Button { onPick(photoID) } label: {
                            Color.clear
                                .aspectRatio(1, contentMode: .fit)
                                .overlay { GeometryReader { geo in PhotoTile(photoID: photoID, size: geo.size) } }
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .overlay {
                                    if photoID == current {
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .stroke(Palette.accent, lineWidth: 3)
                                    }
                                }
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(photoID == current ? .isSelected : [])
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .padding(.horizontal, Metrics.screenPadding)
    }
}

/// O aviso de poucas fotos da área (rodada 6b, item 47; seção 3 do AJUSTES_FOTOS_E_MURAIS.md), em letra
/// pequena, sob o mural ou no resultado do "Gerar murais". Sem pergunta e sem culpa.
struct BoardPhotoNoticeText: View {
    @Environment(AppModel.self) private var model
    let notice: BoardPhotoNotice
    var size: CGFloat = 13

    var body: some View {
        Group {
            switch notice {
            case .filledWithPack(let area):
                Text("Poucas fotos de \(model.areaName(area)). Completei com fotos do \(AppIdentity.name).")
            case .fewerTiles(_, let tiles):
                // Item 71 (decisão 51): o mural nunca repete foto; com poucas, fica com menos quadros (R22.5, seção 8).
                Text("O mural ficou com \(tiles) quadros, porque você tem poucas fotos para estas áreas.")
            case .noPhotos(let area):
                Text("Você ainda não tem fotos de \(model.areaName(area)). Importe um álbum para montar este mural.")
            }
        }
        .font(Typo.sans(size)).foregroundStyle(size > 13 ? Palette.ink : Palette.muted)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
