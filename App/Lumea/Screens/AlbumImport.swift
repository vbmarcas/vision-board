import SwiftUI
import LumeaCore

/// "Importar um álbum" (rodada 6, item 41; decisão 46): a lista dos álbuns do iPhone, o progresso e a conferência
/// das áreas. Textos do Redator (R19, docs/copy/TEXTOS_1_0_SEM_AUDIO.md), PROVISÓRIOS até a Vanessa aprovar.
struct AlbumImportView: View {
    enum Phase: Equatable {
        case loading, list, denied
        case importing(done: Int, total: Int)
        case review
        case finished(count: Int)
    }

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var phase: Phase
    @State private var access: AlbumAccess = .notDetermined
    @State private var albums: [DeviceAlbum] = []
    @State private var result: AlbumImportResult?
    @State private var pickingSingles = false
    private let demo: Bool

    /// `demo`: a fase fixa das fotos das telas (31 e 32), com os álbuns de exemplo.
    init(demo phase: Phase? = nil) {
        _phase = State(initialValue: phase ?? .loading)
        demo = phase != nil
    }

    var body: some View {
        Group {
            if phase == .review, let result {
                PhotoReviewView(drafts: result.drafts, album: result.album, overCap: result.overCap)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    HStack {
                        Spacer()
                        GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
                    }
                    .padding(.top, 6)
                    Text("Importar um álbum").font(Typo.serif(30)).foregroundStyle(Palette.ink)
                    content.frame(maxHeight: .infinity, alignment: .top)
                }
                .padding(.horizontal, Metrics.screenPadding)
                .background(Palette.background.ignoresSafeArea())
            }
        }
        .task { await start() }
        .addPhotosFlow(isPresented: $pickingSingles)
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .loading:
            ProgressView().controlSize(.large).frame(maxWidth: .infinity).padding(.top, 60)
        case .list:
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 14) {
                    if access == .limited { limitedNote }
                    if albums.isEmpty {
                        Text("Nenhum álbum com fotos neste iPhone.")
                            .font(Typo.sans(14)).foregroundStyle(Palette.muted).padding(.top, 8)
                        WideButton(title: "Adicionar suas fotos", icon: "plus", style: .outline) { pickingSingles = true }
                    } else {
                        VStack(spacing: 0) {
                            ForEach(albums) { album in
                                Button { Task { await importAlbum(album) } } label: {
                                    AlbumRow(album: album, last: album.id == albums.last?.id)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 14)
                        .card()
                    }
                }
                .padding(.top, 16)
                .padding(.bottom, 24)
            }
        case .denied:
            VStack(alignment: .leading, spacing: 14) {
                Text("Sem acesso às fotos, não dá para importar um álbum. Você ainda pode escolher fotos avulsas.")
                    .font(Typo.sans(14.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                WideButton(title: "Abrir Ajustes") { openSettings() }
                WideButton(title: "Adicionar suas fotos", icon: "plus", style: .outline) { pickingSingles = true }
            }
            .padding(.top, 16)
        case .importing(let done, let total):
            VStack(spacing: 16) {
                ProgressView(value: Double(done), total: Double(max(total, 1)))
                    .tint(Palette.accent)
                // Rodada 6b, item 47: a cópia e a sugestão de área (Vision) andam juntas, uma foto por vez.
                Text("Organizando as fotos por área… \(done) de \(total)").font(Typo.sans(14, .medium))
                    .foregroundStyle(Palette.ink).monospacedDigit()
            }
            .padding(.top, 60)
            .accessibilityElement(children: .combine)
        case .finished(let count):
            VStack(alignment: .leading, spacing: 14) {
                Text("\(count) fotos importadas").font(Typo.sans(16, .semibold)).foregroundStyle(Palette.ink)
                if let album = result?.album {
                    Text("Álbum ligado: \(album.title)").font(Typo.sans(14)).foregroundStyle(Palette.muted)
                }
                Text("Fotos novas no álbum entram sozinhas quando você abre o app.")
                    .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if model.boardPhotos == .mixed {
                    Text("Para usar só as suas, mude em Você, em Fotos dos murais.")
                        .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                WideButton(title: "Entendi") { dismiss() }.padding(.top, 8)
            }
            .padding(.top, 16)
        case .review:
            EmptyView()
        }
    }

    /// Acesso limitado: só o que o iPhone liberou, com o botão do próprio iOS para escolher mais (R19).
    private var limitedNote: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Você permitiu só algumas fotos. Para importar o álbum inteiro, permita todas em Ajustes.")
                .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 18) {
                Button { AlbumLibrary.presentLimitedPicker() } label: {
                    Text("Escolher mais fotos").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                Button { openSettings() } label: {
                    Text("Abrir Ajustes").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .card()
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    /// O acesso é pedido aqui, na hora (nunca na abertura do app).
    private func start() async {
        if demo {
            albums = model.demoAlbums
            access = .full
            return
        }
        guard phase == .loading else { return }
        var current = AlbumLibrary.access
        if current == .notDetermined { current = await AlbumLibrary.requestAccess() }
        access = current
        if current == .denied || current == .notDetermined {
            phase = .denied
            return
        }
        albums = AlbumLibrary.albums()
        phase = .list
        await model.refreshPermissions()
    }

    private func importAlbum(_ album: DeviceAlbum) async {
        guard !demo else { return }
        phase = .importing(done: 0, total: album.count)
        let imported = await AlbumImporter.importNew(albumID: album.id, existing: model.snapshot.userPhotos,
                                                   examples: model.learnedExamples) { done, total in
            phase = .importing(done: done, total: total)
        }
        guard let imported else {
            phase = .list
            return
        }
        result = imported
        if imported.drafts.isEmpty {
            // Nada novo: o álbum fica ligado do mesmo jeito.
            model.linkAlbum(imported.album)
            phase = .finished(count: 0)
        } else {
            phase = .review
        }
    }
}

/// Uma linha da lista: capa, nome e número de fotos (também na tela 7 do onboarding, item 64).
struct AlbumRow: View {
    let album: DeviceAlbum
    let last: Bool
    @State private var cover: UIImage?

    var body: some View {
        HStack(spacing: 14) {
            Group {
                if let photoID = album.coverPhotoID {
                    GeometryReader { geo in PhotoTile(photoID: photoID, size: geo.size) }
                } else if let cover {
                    Image(uiImage: cover).resizable().scaledToFill()
                } else {
                    Palette.line
                }
            }
            .frame(width: 58, height: 58)
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: album.title).font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink).lineLimit(2)
                Text("\(album.count) fotos").font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .light)).foregroundStyle(Palette.handle)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { if !last { Rectangle().fill(Palette.line).frame(height: 1) } }
        .task {
            guard album.coverPhotoID == nil, cover == nil else { return }
            cover = await AlbumLibrary.cover(albumID: album.id, side: 174)
        }
    }
}

extension View {
    /// Abre "Importar um álbum" em tela cheia.
    func albumImportFlow(isPresented: Binding<Bool>) -> some View { modifier(AlbumImportFlow(isPresented: isPresented)) }
}

/// Repassa o modelo para a tela cheia, como o AddPhotosFlow.
private struct AlbumImportFlow: ViewModifier {
    @Binding var isPresented: Bool
    @Environment(AppModel.self) private var model

    func body(content: Content) -> some View {
        content.fullScreenCover(isPresented: $isPresented) { AlbumImportView().environment(model) }
    }
}
