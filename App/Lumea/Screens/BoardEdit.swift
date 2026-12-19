import SwiftUI
import LumeaCore

/// "Editar" de um mural (rodada 6b, item 45): trocar uma foto e a frase. Abre da folha dos murais criados.
/// Na 4e o "Editar" tinha saído porque não havia editor; este é o editor. As fotos para escolher seguem
/// a escolha "Fotos dos murais" (com "Só as minhas fotos", só as da pessoa).
struct BoardEditView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let boardID: UUID
    @State private var text = ""
    @State private var choosingSlot: Int?
    @FocusState private var typing: Bool

    private var board: Board? { model.snapshot.boards.first { $0.id == boardID } }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { finish() }
            }
            .padding(.top, 6)
            Text("Editar mural").font(Typo.serif(30)).foregroundStyle(Palette.ink)
            Text("Toque em uma foto para trocar.")
                .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                .padding(.top, 4)
            ScrollView(showsIndicators: false) {
                if let board {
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
                            .accessibilityLabel(Text("Trocar a foto \(index + 1)"))
                        }
                    }
                    .padding(.top, 16)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Frase").capsLabel(11, color: Palette.muted, tracking: 0.12)
                        TextField("Escreva a frase do mural", text: $text, axis: .vertical)
                            .font(Typo.sans(15)).foregroundStyle(Palette.ink)
                            .lineLimit(2...4)
                            .focused($typing)
                            .padding(14)
                            .card()
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 12)
                }
            }
            .scrollDismissesKeyboard(.interactively)
            WideButton(title: "Pronto") { finish() }
                .padding(.bottom, Metrics.bottomExtra)
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .onAppear { text = board?.affirmation ?? "" }
        .sheet(isPresented: Binding(get: { choosingSlot != nil }, set: { if !$0 { choosingSlot = nil } })) {
            if let slot = choosingSlot, let board, board.photos.indices.contains(slot) {
                PhotoChoiceSheet(current: board.photos[slot].id,
                                 choices: model.editChoices(for: board.photos[slot].area)) { photoID in
                    model.replacePhoto(inBoard: boardID, at: slot, with: photoID)
                    choosingSlot = nil
                }
                .environment(model)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Palette.background)
            }
        }
    }

    private func finish() {
        model.setAffirmation(text, ofBoard: boardID)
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
