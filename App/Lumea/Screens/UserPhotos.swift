import SwiftUI
import PhotosUI
import LumeaCore

/// Fotos da própria pessoa nos murais (rodada 5a, item 35; decisão 44) e o guia da pasta (item 36).
///
/// - O seletor é o do próprio iPhone (`PhotosPicker`): a pessoa escolhe e o app recebe só essas fotos.
///   Não pede a permissão da galeria (a que já existe continua só para o álbum dos murais).
/// - O app guarda uma cópia de até 1600 px, sem metadados (UserPhotoFiles), e o iPhone sugere a área
///   pelo reconhecimento de imagem do aparelho (PhotoClassifier). Nada sai do iPhone.

// MARK: - Escolher fotos

/// "Adicionar suas fotos": o seletor do iPhone e, depois, a tela de conferência.
struct AddPhotosFlow: ViewModifier {
    @Binding var isPresented: Bool
    @Environment(AppModel.self) private var model
    @State private var picked: [PhotosPickerItem] = []
    @State private var batch: PhotoDraftBatch?
    @State private var working = false
    /// Todas as fotos escolhidas já estavam no app.
    @State private var allRepeated = false

    func body(content: Content) -> some View {
        content
            .photosPicker(isPresented: $isPresented, selection: $picked, maxSelectionCount: 30,
                          matching: .images, preferredItemEncoding: .compatible)
            .onChange(of: picked) { _, items in
                guard !items.isEmpty else { return }
                picked = []
                working = true
                let known = Set(model.snapshot.userPhotos.compactMap(\.sourceHash))
                Task {
                    let result = await Self.prepare(items, known: known)
                    working = false
                    if !result.drafts.isEmpty {
                        batch = PhotoDraftBatch(drafts: result.drafts, repeated: result.repeated)
                    } else if result.repeated > 0 {
                        allRepeated = true
                    }
                }
            }
            .overlay {
                if working {
                    ProgressView()
                        .controlSize(.large)
                        .padding(28)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                }
            }
            .fullScreenCover(item: $batch) { batch in
                PhotoReviewView(drafts: batch.drafts, repeated: batch.repeated).environment(model)
            }
            .alert(Text("Esta foto já está nos seus murais."), isPresented: $allRepeated) {
                Button("Entendi", role: .cancel) {} // botoes.py: o botão de cancelar fecha o aviso
            }
    }

    /// Cópia sem metadados e sugestão de área, uma foto por vez, fora da tela principal.
    /// A mesma foto escolhida de novo (mesmo arquivo) não entra outra vez.
    private static func prepare(_ items: [PhotosPickerItem], known: Set<String>) async
        -> (drafts: [PhotoDraft], repeated: Int)
    {
        var drafts: [PhotoDraft] = []
        var seen = known
        var repeated = 0
        for item in items {
            guard let data = try? await item.loadTransferable(type: Data.self) else { continue }
            let hash = UserPhotoFiles.contentHash(data)
            guard seen.insert(hash).inserted else { repeated += 1; continue }
            let id = UUID()
            let area: LifeArea?? = await Task.detached(priority: .userInitiated) { () -> LifeArea?? in
                guard let image = UserPhotoFiles.save(data, id: id) else { return LifeArea??.none }
                return .some(PhotoClassifier.suggestArea(image))
            }.value
            guard let area else { continue } // a imagem não abriu
            drafts.append(PhotoDraft(id: id, photoID: PhotoSource.userPhotoID(id), area: area, sourceHash: hash))
        }
        return (drafts, repeated)
    }
}

extension View {
    func addPhotosFlow(isPresented: Binding<Bool>) -> some View { modifier(AddPhotosFlow(isPresented: isPresented)) }
}

// MARK: - Conferência

/// Depois da escolha: as fotos em grade, cada uma com a área sugerida; um toque troca a área.
struct PhotoReviewView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State var drafts: [PhotoDraft]
    /// Quantas das escolhidas já estavam no app (aviso de uma linha).
    var repeated = 0
    @State private var choosing: PhotoDraft.ID?
    @State private var showGuide = false
    @State private var saved = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { discard() }
            }
            .padding(.top, 6)
            Text("Suas fotos").font(Typo.serif(30)).foregroundStyle(Palette.ink)
            // Linha curta (R11): o iPhone sugeriu a área de cada foto, no aparelho.
            Text("Conferimos onde cada foto combina. Mude se preferir.")
                .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            if repeated > 0 {
                Text("Esta foto já está nos seus murais.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .padding(.top, 2)
            }
            ScrollView(showsIndicators: false) {
                PhotoGrid(photos: drafts) { choosing = $0.id }
                    .padding(.top, 16)
                    .padding(.bottom, 12)
            }
            VStack(spacing: 6) {
                WideButton(title: "Usar nos murais") { use() }
                    .accessibilityIdentifier("fotos.usar")
                TextLink(title: "Como escolher suas imagens") { showGuide = true }
            }
            .padding(.bottom, Metrics.bottomExtra)
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .areaDialog(choosing: $choosing) { id, area in
            if let i = drafts.firstIndex(where: { $0.id == id }) { drafts[i].area = area }
        }
        .sheet(isPresented: $showGuide) { PhotoGuideView(onAdd: nil) }
    }

    private func use() {
        saved = true
        model.addUserPhotos(drafts)
        dismiss()
    }

    /// Fechou sem usar: as cópias saem do app (a galeria não muda).
    private func discard() {
        if !saved && !model.isDemo { drafts.forEach { UserPhotoFiles.delete($0.id) } }
        dismiss()
    }
}

/// A grade das fotos, cada uma com o rótulo da área.
struct PhotoGrid: View {
    @Environment(AppModel.self) private var model
    let photos: [PhotoDraft]
    let onTap: (PhotoDraft) -> Void

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
            ForEach(photos) { photo in
                Button { onTap(photo) } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        GeometryReader { geo in
                            PhotoTile(photoID: photo.photoID, size: geo.size)
                        }
                        .aspectRatio(1, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        areaLabel(photo.area)
                    }
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(Text(areaName(photo.area)))
            }
        }
    }

    /// A área embaixo da foto, na largura toda do quadro e em até 2 linhas: o nome cabe inteiro mesmo no
    /// iPhone SE ("Desenvolvimento pessoal"), sem letra menor (rodada 5b, item 39).
    private func areaLabel(_ area: LifeArea?) -> some View {
        // 10,5 pt, o mesmo tamanho do rótulo antigo; "Desenvolvimento" (a palavra mais longa) tem ~95 pt e o
        // quadro do SE tem ~105 pt.
        Text(areaName(area))
            .font(Typo.sans(10.5, .semibold, relativeTo: .caption))
            .foregroundStyle(area == nil ? Palette.muted : Palette.ink)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 2)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func areaName(_ area: LifeArea?) -> String {
        area.map { model.language.pick($0.name) } ?? String(localized: "Sem área")
    }
}

extension View {
    /// A lista das 10 áreas e "Sem área" para uma foto; `extra` acrescenta ações (ex.: tirar do app).
    func areaDialog(choosing: Binding<UUID?>, removable: Bool = false, onRemove: @escaping (UUID) -> Void = { _ in },
                    onPick: @escaping (UUID, LifeArea?) -> Void) -> some View {
        modifier(AreaDialog(choosing: choosing, removable: removable, onRemove: onRemove, onPick: onPick))
    }
}

private struct AreaDialog: ViewModifier {
    @Environment(AppModel.self) private var model
    @Binding var choosing: UUID?
    let removable: Bool
    let onRemove: (UUID) -> Void
    let onPick: (UUID, LifeArea?) -> Void

    func body(content: Content) -> some View {
        content.confirmationDialog(Text("Área da foto"), isPresented: Binding(get: { choosing != nil },
                                                                             set: { if !$0 { choosing = nil } }),
                                   titleVisibility: .visible, presenting: choosing) { id in
            ForEach(LifeArea.allCases, id: \.self) { area in
                Button(model.language.pick(area.name)) { onPick(id, area) }
            }
            Button("Sem área") { onPick(id, nil) }
            if removable {
                Button("Tirar do app", role: .destructive) { onRemove(id) }
            }
        } message: { _ in
            if removable { Text("A foto continua na galeria do iPhone.") }
        }
    }
}

// MARK: - Suas fotos (Você)

/// Em Você, "Suas fotos": ver as fotos, trocar a área, tirar do app e escolher mais.
struct UserPhotosView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var choosing: UUID?
    @State private var picking = false
    @State private var showGuide = false

    private var photos: [PhotoDraft] {
        if model.isDemo { return model.demoUserPhotos }
        return model.snapshot.userPhotos.map { PhotoDraft(id: $0.id, photoID: $0.photoID, area: $0.area) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 6)
            Text("Suas fotos").font(Typo.serif(30)).foregroundStyle(Palette.ink)
            ScrollView(showsIndicators: false) {
                if photos.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Suas fotos ainda não chegaram").font(Typo.sans(16, .semibold)).foregroundStyle(Palette.ink)
                        Text("Adicione fotos suas, da família e de viagens. Elas aparecem primeiro nos seus murais.")
                            .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 12)
                } else {
                    PhotoGrid(photos: photos) { choosing = $0.id }
                        .padding(.top, 16)
                        .padding(.bottom, 12)
                }
            }
            VStack(spacing: 6) {
                WideButton(title: "Adicionar suas fotos", icon: "plus") { picking = true }
                TextLink(title: "Como escolher suas imagens") { showGuide = true }
            }
            .padding(.bottom, Metrics.bottomExtra)
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .areaDialog(choosing: $choosing, removable: true, onRemove: { model.removeUserPhoto($0) }) { id, area in
            model.setArea(area, ofUserPhoto: id)
        }
        .addPhotosFlow(isPresented: $picking)
        .sheet(isPresented: $showGuide) { PhotoGuideView(onAdd: { picking = true }) }
    }
}

// MARK: - Guia (item 36)

/// "Como escolher suas imagens" (decisão 44). Texto do Redator em docs/copy/GUIA_FOTOS.md (R11), PROVISÓRIO
/// até a Vanessa aprovar. Ensina só o "Baixar imagem" do próprio Pinterest, uma imagem por vez; nenhum site
/// ou app que baixe um painel inteiro (decisão 44).
struct PhotoGuideView: View {
    @Environment(\.dismiss) private var dismiss
    /// "Adicionar suas fotos" no fim do guia; `nil` quando o guia abre da própria tela de conferência.
    var onAdd: (() -> Void)?

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                ScreenHeading(title: "Como escolher suas imagens",
                              subtitle: "Quanto mais a imagem toca você, mais o mural inspira.", size: 26)
                    .padding(.top, 28)
                Text("Escolha imagens que acolhem você e que fazem você se sentir bem. Elas são para o seu mural, só para o seu uso.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                GuideStep(n: 1, title: "Reúna no Pinterest",
                          detail: "Salve as imagens que tocam você num painel só seu, chamado “Vision Board”.")
                GuideStep(n: 2, title: "Baixe uma por vez",
                          detail: "Abra a imagem, toque em ⋯ e depois em “Baixar imagem”. Ela vai para o app Fotos.")
                VStack(alignment: .leading, spacing: 6) {
                    GuideStep(n: 3, title: "Crie um álbum",
                              detail: "No app Fotos, toque em Álbuns, depois em + e em “Novo Álbum”. Dê o nome “Vision Board”.")
                    Text("Para pôr uma foto no álbum, toque e segure nela e escolha “Adicionar ao Álbum”.")
                        .font(Typo.sans(12)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.leading, 44)
                }
                GuideStep(n: 4, title: "Junte suas fotos",
                          detail: "Coloque no álbum também fotos suas, da sua família e das suas viagens.")
                GuideStep(n: 5, title: "Escolha no \(AppIdentity.name)",
                          detail: "Toque em “Adicionar suas fotos” e escolha o álbum “Vision Board”.")
                Text("Seu mural é pessoal: use imagens suas ou que você tem o direito de guardar para você.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                VStack(spacing: 6) {
                    if let onAdd {
                        WideButton(title: "Adicionar suas fotos", icon: "plus") {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onAdd() }
                        }
                        TextLink(title: "Agora não") { dismiss() }
                    } else {
                        WideButton(title: "Entendi") { dismiss() }
                    }
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Palette.background.ignoresSafeArea())
    }
}

/// Um passo numerado (o mesmo desenho do guia do atalho).
struct GuideStep: View {
    let n: Int
    let title: LocalizedStringKey
    let detail: LocalizedStringKey

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Text(verbatim: "\(n)")
                .font(Typo.sans(14, .semibold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(Palette.accent, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.sans(15, .semibold)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(detail).font(Typo.sans(13)).foregroundStyle(Palette.muted).lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 4)
        }
    }
}

// MARK: - Créditos (item 34)

/// "Créditos das imagens": autor, fonte e link de cada foto do pacote, pelo manifest.
/// As pinturas mostram "Domínio público". Texto PROVISÓRIO até o Redator (R11).
struct ImageCreditsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 6)
            Text("Créditos das imagens").font(Typo.serif(28)).foregroundStyle(Palette.ink)
            Text("Fotos de quem as fez, com a licença de cada uma.")
                .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                .padding(.top, 4)
            // Por área, lidos do manifest (rodada 5b): nenhuma lista escrita à mão.
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(PhotoLibrary.pack.creditSections) { section in
                        Text(verbatim: model.language.pick(section.area.name))
                            .capsLabel(11.5, color: Palette.muted, tracking: 0.12)
                            .padding(.horizontal, 4)
                            .padding(.top, 18)
                            .padding(.bottom, 8)
                        VStack(spacing: 0) {
                            ForEach(section.items) { item in row(item, last: item.id == section.items.last?.id) }
                        }
                        .padding(.horizontal, 16)
                        .card()
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .padding(.horizontal, 18)
        .background(Palette.background.ignoresSafeArea())
    }

    private func row(_ item: ImagePackItem, last: Bool) -> some View {
        let source = item.fonte ?? ""
        // As pinturas: "Domínio público"; as fotos dos bancos: a licença de cada banco.
        let license: String = item.isPublicDomain ? String(localized: "Domínio público")
            : source == "Pexels" ? String(localized: "Licença do Pexels")
            : source == "Unsplash" ? String(localized: "Licença do Unsplash")
            : source == "Pixabay" ? String(localized: "Licença do Pixabay") : ""
        let line = [source, license].filter { !$0.isEmpty }.joined(separator: " · ")
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: item.autor ?? source).font(Typo.sans(14, .medium)).foregroundStyle(Palette.ink)
                    .lineLimit(2)
                Text(verbatim: line).font(Typo.sans(12)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
            if let page = item.pagina.flatMap(URL.init(string:)) {
                Link(destination: page) {
                    Image(systemName: "arrow.up.right").font(.system(size: 13, weight: .regular))
                        .foregroundStyle(Palette.accent)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(Text("Abrir a página da imagem"))
            }
        }
        .frame(minHeight: 52)
        .overlay(alignment: .bottom) { if !last { Rectangle().fill(Palette.line).frame(height: 1) } }
    }
}
