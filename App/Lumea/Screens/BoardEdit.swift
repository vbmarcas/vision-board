import SwiftUI
import PhotosUI
import LumeaCore

/// "Editar mural" (rodada 10, decisão 56: só o essencial à vista): as fotos, o formato, a frase e o título. Tocar numa foto
/// abre as outras da mesma área, com "Escolher do iPhone" no alto. No "…", o que se usa pouco: trocar de lugar, trocar todas,
/// ver na tela de bloqueio e excluir. Tudo salva na hora (a troca de hoje usa a versão editada).
/// A ordem muda por toque, não por arrastar: o toque é mais fácil de acertar com uma mão.
struct BoardEditView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let boardID: UUID
    /// Excluiu: quem abriu segue para o próximo mural quando esta tela fechar.
    var onDeleted: (() -> Void)? = nil
    @State private var choosing: Slot?
    /// "Escolher do iPhone": o quadro que vai receber a foto. O seletor só abre depois de a folha fechar.
    @State private var phoneSlot: Int?
    @State private var wantsPhone = false
    @State private var picking = false
    @State private var picked: [PhotosPickerItem] = []
    @State private var changingPhrase = false
    @State private var confirmingDelete = false
    @State private var toast: Toast?
    private enum Toast { case updated, noOther }
    /// O quadro tocado.
    private struct Slot: Identifiable { let id: Int }
    /// "Trocar de lugar": ligado, o 1º toque marca uma foto e o 2º troca as duas.
    @State private var swapping = false
    @State private var firstSwap: Int?
    @State private var title = ""
    @FocusState private var typingTitle: Bool
    @State private var previewing = false
    @State private var adding = false
    @State private var alreadyHere = false
    @State private var layoutShort = false

    private var board: Board? { model.snapshot.boards.first { $0.id == boardID } }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Editar mural").font(Typo.serif(30)).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                moreMenu
            }
            .padding(.top, 14)
            hint
            ScrollView(showsIndicators: false) {
                if let board { content(board) }
            }
            .scrollDismissesKeyboard(.interactively)
            WideButton(title: "Pronto") { finish() }
                .padding(.bottom, Metrics.bottomExtra)
                .accessibilityIdentifier("editar.pronto")
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .keyboardOKBar()
        .overlay(alignment: .bottom) {
            if let toast {
                Group {
                    switch toast {
                    case .updated: Text("Mural atualizado.")
                    case .noOther: Text("Não há outras fotos para este mural.")
                    }
                }
                .font(Typo.sans(13, .medium)).foregroundStyle(Palette.ink)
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
        .sheet(item: $choosing, onDismiss: {
            guard wantsPhone else { return }
            wantsPhone = false
            picking = true
        }) { slot in
            if let board, board.photos.indices.contains(slot.id) {
                PhotoChoiceSheet(current: board.photos[slot.id].id,
                                 choices: model.editChoices(forBoard: boardID, at: slot.id),
                                 onPick: { photoID in
                                     model.replacePhoto(inBoard: boardID, at: slot.id, with: photoID)
                                     choosing = nil
                                     showToast()
                                 },
                                 onPhone: {
                                     phoneSlot = slot.id
                                     wantsPhone = true
                                     choosing = nil
                                 })
                .environment(model)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Palette.background)
            }
        }
        .photosPicker(isPresented: $picking, selection: $picked, maxSelectionCount: 1,
                      matching: .images, preferredItemEncoding: .compatible)
        .onChange(of: picked) { _, items in
            guard let slot = phoneSlot, !items.isEmpty else { return }
            picked = []
            addFromPhone(items, slot: slot)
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
        .alert(Text("Esta foto já está neste mural."), isPresented: $alreadyHere) {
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

    private var moreMenu: some View {
        Menu {
            Button { setSwapping(true) } label: { Label("Trocar de lugar", systemImage: "arrow.left.arrow.right") }
            Button { showToast(model.remountBoard(boardID) ? .updated : .noOther) } label: {
                Label("Trocar todas as fotos", systemImage: "arrow.triangle.2.circlepath")
            }
            Button { previewing = true } label: { Label("Ver na tela de bloqueio", systemImage: "lock.iphone") }
            Divider()
            Button(role: .destructive) { confirmingDelete = true } label: { Label("Excluir este mural", systemImage: "trash") }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.ink)
                .frame(width: 42, height: 42)
                .background(Palette.card, in: Circle())
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(Text("Mais opções do mural"))
        .accessibilityIdentifier("editar.mais")
    }

    @ViewBuilder private var hint: some View {
        HStack(alignment: .firstTextBaseline) {
            Group {
                if swapping { Text("Toque em duas fotos para trocar de lugar.") } else { Text("Toque em uma foto para trocar.") }
            }
            .font(Typo.sans(14)).foregroundStyle(Palette.muted)
            Spacer(minLength: 8)
            if swapping {
                Button { setSwapping(false) } label: {
                    Text("Terminar").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityIdentifier("editar.terminar-troca")
            }
        }
        .padding(.top, swapping ? 0 : 4)
    }

    /// Em partes pequenas, para o compilador conferir os tipos depressa.
    private func content(_ board: Board) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            photosPart(board)
            layoutPart(board)
            textPart(board)
        }
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func photosPart(_ board: Board) -> some View {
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
                }
                .buttonStyle(.plain)
                .accessibilityLabel(swapping ? Text("Trocar de lugar") : Text("Trocar esta foto"))
                .accessibilityAddTraits(firstSwap == index ? .isSelected : [])
                .accessibilityIdentifier("editar.foto")
            }
        }
        .padding(.top, 14)
        if let notice = model.photoNotice(for: board) {
            BoardPhotoNoticeText(notice: notice).padding(.top, 8)
        }
    }

    @ViewBuilder
    private func layoutPart(_ board: Board) -> some View {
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
    }

    @ViewBuilder
    private func textPart(_ board: Board) -> some View {
        section("Frase")
        Button { changingPhrase = true } label: {
            HStack(spacing: 10) {
                Group {
                    if let text = board.affirmation {
                        Text(verbatim: text).font(Typo.serifItalic(18)).foregroundStyle(Palette.ink)
                    } else {
                        Text("Escolher uma frase").font(Typo.sans(15)).foregroundStyle(Palette.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "pencil").font(.system(size: 14, weight: .regular)).foregroundStyle(Palette.accent)
            }
            .padding(14)
            .frame(minHeight: 48)
            .card(14)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityHint(Text("Trocar frase"))
        .accessibilityIdentifier("editar.frase")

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
    }

    private func section(_ title: LocalizedStringKey) -> some View {
        Text(title).capsLabel(11, color: Palette.muted, tracking: 0.12)
            .padding(.top, 22)
            .padding(.bottom, 8)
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
                .font(Typo.sans(13.5, on ? .semibold : .regular))
                .foregroundStyle(on ? Color.white : Palette.ink)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(on ? Palette.accent : Palette.card, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    // MARK: - Ações

    private func setSwapping(_ on: Bool) {
        withAnimation(.easeOut(duration: 0.15)) {
            swapping = on
            firstSwap = nil
        }
    }

    private func tapPhoto(_ index: Int) {
        guard swapping else {
            choosing = Slot(id: index)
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

    /// "Escolher do iPhone": a cópia sem metadados, como em "Adicionar suas fotos"; a área é a do quadro. Se a foto já está no app, vai
    /// para o quadro a que já existe, sem copiar de novo.
    private func addFromPhone(_ items: [PhotosPickerItem], slot: Int) {
        guard !items.isEmpty else { return }
        adding = true
        let known = Set(model.snapshot.userPhotos.compactMap(\.sourceHash))
        Task {
            let result = await AddPhotosFlow.prepare(items, known: known)
            adding = false
            if let draft = result.drafts.first {
                model.addPhoto(draft, toBoard: boardID, slot: slot)
                showToast()
            } else if let hash = result.repeated.first {
                if model.placePhoto(withHash: hash, inBoard: boardID, slot: slot) { showToast() } else { alreadyHere = true }
            }
        }
    }

    private func showToast(_ new: Toast = .updated) {
        withAnimation(.easeOut(duration: 0.2)) { toast = new }
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation(.easeIn(duration: 0.2)) { toast = nil }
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

/// As fotos da área do quadro, para escolher uma, ou outra do iPhone.
private struct PhotoChoiceSheet: View {
    let current: String
    let choices: [String]
    let onPick: (String) -> Void
    let onPhone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Escolha uma foto").font(Typo.serif(24)).foregroundStyle(Palette.ink).padding(.top, 24)
            ScrollView(showsIndicators: false) {
                Button(action: onPhone) {
                    HStack(spacing: 10) {
                        Image(systemName: "photo.badge.plus").font(.system(size: 16, weight: .regular))
                        Text("Escolher do iPhone").font(Typo.sans(15, .semibold))
                        Spacer(minLength: 0)
                    }
                    .foregroundStyle(Palette.accent)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 50)
                    .card(14)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .accessibilityIdentifier("editar.adicionar")
                .padding(.bottom, 8)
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
            case .noPhotos(let area):
                Text("Você ainda não tem fotos de \(model.areaName(area)). Importe um álbum para montar este mural.")
            }
        }
        .font(Typo.sans(size)).foregroundStyle(size > 13 ? Palette.ink : Palette.muted)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
