import SwiftUI
import LumeaCore

/// Mural do dia aberto, em tela cheia (Baixar, Enviar, Favoritar).
/// "Editar" saiu na rodada 4e: não havia editor, e botão que não faz nada é recusado pela Apple (auditor-1, achado 4).
struct BoardFullView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let board: Board
    /// A imagem do mural (a mesma do álbum), para enviar.
    @State private var image: UIImage?
    @State private var download: DownloadState

    enum DownloadState { case idle, saving, saved, refused }

    /// `download` só muda na foto 11-mural-aberto-sem-acesso (o estado sem acesso às Fotos).
    init(board: Board, download: DownloadState = .idle) {
        self.board = board
        _download = State(initialValue: download)
    }

    var body: some View {
        let current = model.snapshot.boards.first { $0.id == board.id } ?? board
        ZStack {
            Collage(board: current, gap: 3, cornerRadius: 0, padding: 0).ignoresSafeArea()
            LinearGradient(stops: [
                .init(color: .black.opacity(0.25), location: 0),
                .init(color: .black.opacity(0), location: 0.2),
                .init(color: .black.opacity(0), location: 0.6),
                .init(color: .black.opacity(0.45), location: 1),
            ], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            if let text = current.affirmation {
                AffirmationPlate(text: text, size: 21, opacity: 0.92)
                    .padding(.horizontal, 50)
                    .offset(y: -30)
            }
            VStack {
                HStack {
                    GlassCircleButton(systemImage: "xmark", label: "Fechar") { dismiss() }
                    Spacer()
                }
                Spacer()
                // Sem acesso às Fotos: diz o que fazer (texto do Redator, R13).
                if download == .refused {
                    Text("Para salvar, permita o acesso às Fotos em Ajustes.")
                        .font(Typo.sans(12.5, .medium)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 8).padding(.horizontal, 14)
                        .glass(Capsule())
                        .padding(.bottom, 6)
                }
                HStack {
                    downloadButton(current)
                    if let image {
                        ShareLink(item: Image(uiImage: image),
                                  preview: SharePreview(Text("Mural do dia"), image: Image(uiImage: image))) {
                            actionLabel("square.and.arrow.up", "Enviar")
                        }
                        .buttonStyle(PressStyle())
                    } else {
                        actionLabel("square.and.arrow.up", "Enviar").opacity(0.4)
                    }
                    // Rodada 7a, item 52: o "Fixar" virou o coração de favorito (é o mesmo campo).
                    if current.isFavorite {
                        actionButton("heart.fill", "Favorito") { model.toggleFavorite(current.id) }
                            .accessibilityLabel(Text("Remover dos favoritos"))
                    } else {
                        actionButton("heart", "Favoritar") { model.toggleFavorite(current.id) }
                    }
                }
                .frame(height: 66)
                .glass(Capsule())
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 12)
        }
        .task { image = PhotoAlbum.render(current) }
    }

    /// "Baixar": guarda a imagem do mural no app Fotos (só adicionar; o aviso do sistema aparece na 1ª vez).
    @ViewBuilder
    private func downloadButton(_ board: Board) -> some View {
        switch download {
        case .idle, .saving:
            actionButton("arrow.down.to.line", "Baixar") {
                guard download == .idle, !model.isDemo else { return }
                download = .saving
                Task { download = await PhotoAlbum.saveToLibrary(board) ? .saved : .refused }
            }
        case .saved:
            actionLabel("checkmark", "Salvo")
        case .refused:
            actionLabel("exclamationmark.circle", "Sem acesso")
        }
    }

    private func actionButton(_ icon: String, _ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) { actionLabel(icon, title) }
            .buttonStyle(PressStyle())
    }

    private func actionLabel(_ icon: String, _ title: LocalizedStringKey) -> some View {
        VStack(spacing: 2) {
            Image(systemName: icon).font(.system(size: 19, weight: .light))
            Text(title).font(Typo.sans(10.5, .medium))
        }
        .foregroundStyle(Palette.ink)
        .frame(maxWidth: .infinity, minHeight: 56)
        .contentShape(Rectangle())
    }
}
