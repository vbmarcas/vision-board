import SwiftUI
import LumeaCore

/// "Editar" de um mural (rodada 6b, itens 45 e 48): trocar uma foto, a frase, todas as fotos, e excluir.
/// Abre da aba Murais e da folha dos murais criados. Tudo salva na hora (a troca de hoje usa a versão
/// editada). As fotos para escolher são só da área do mural (item 47), pela escolha "Fotos dos murais".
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

    private var board: Board? { model.snapshot.boards.first { $0.id == boardID } }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 6)
            Text("Editar mural").font(Typo.serif(30)).foregroundStyle(Palette.ink)
            Text("Toque em uma foto para trocar.")
                .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                .padding(.top, 4)
            ScrollView(showsIndicators: false) {
                if let board {
                    content(board)
                }
            }
            WideButton(title: "Pronto") { dismiss() }
                .padding(.bottom, Metrics.bottomExtra)
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .overlay(alignment: .bottom) {
            if toast {
                Text("Mural atualizado.").font(Typo.sans(13, .medium)).foregroundStyle(Palette.ink)
                    .padding(.vertical, 10).padding(.horizontal, 16).glass(Capsule())
                    .padding(.bottom, 90)
                    .transition(.opacity)
            }
        }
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

    @ViewBuilder
    private func content(_ board: Board) -> some View {
        let area = BoardEditing.area(of: board)
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
            ForEach(Array(board.photos.enumerated()), id: \.offset) { index, photo in
                Button { choosingSlot = index } label: {
                    Color.clear
                        .aspectRatio(1, contentMode: .fit)
                        .overlay { GeometryReader { geo in PhotoTile(photoID: photo.id, size: geo.size) } }
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay(alignment: .bottomTrailing) {
                            Image(systemName: "arrow.triangle.2.circlepath")
                                .font(.system(size: 11, weight: .semibold)).foregroundStyle(Palette.ink)
                                .frame(width: 24, height: 24).glass(Circle()).padding(5)
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text("Trocar esta foto"))
            }
        }
        .padding(.top, 16)
        if let area, let notice = model.photoNotice(area: area, layout: board.layout) {
            BoardPhotoNoticeText(notice: notice).padding(.top, 8)
        }
        VStack(alignment: .leading, spacing: 8) {
            Text("Frase").capsLabel(11, color: Palette.muted, tracking: 0.12)
            if let text = board.affirmation {
                Text(text).font(Typo.serifItalic(19)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            editAction("Trocar frase", icon: "text.quote") { changingPhrase = true }
                .accessibilityIdentifier("editar.frase")
        }
        .padding(.top, 22)
        VStack(alignment: .leading, spacing: 2) {
            editAction("Trocar todas as fotos", icon: "arrow.triangle.2.circlepath") {
                if model.remountBoard(boardID) { showToast() }
            }
            .accessibilityIdentifier("editar.todas")
            if let area {
                Text("Escolhemos outras fotos da área \(model.areaName(area)).")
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

    private func showToast() {
        withAnimation(.easeOut(duration: 0.2)) { toast = true }
        Task {
            try? await Task.sleep(for: .seconds(1.6))
            withAnimation(.easeIn(duration: 0.2)) { toast = false }
        }
    }
}

/// "Trocar frase": as sugestões da área e "Escrever a minha".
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
        let area = board.flatMap { BoardEditing.area(of: $0) }
        VStack(alignment: .leading, spacing: 12) {
            Text("Trocar frase").font(Typo.serif(24)).foregroundStyle(Palette.ink).padding(.top, 24)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 8) {
                    if let area {
                        Text("Sugestões para \(model.areaName(area))").capsLabel(11, color: Palette.muted, tracking: 0.12)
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
                            Text("Escrever a minha").font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.accent)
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
            case .repeatsMine(let area):
                Text("Poucas fotos de \(model.areaName(area)). O mural repete as que você tem.")
            case .noPhotos(let area):
                Text("Você ainda não tem fotos de \(model.areaName(area)). Importe um álbum para montar este mural.")
            }
        }
        .font(Typo.sans(size)).foregroundStyle(size > 13 ? Palette.ink : Palette.muted)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
