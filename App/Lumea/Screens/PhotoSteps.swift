import SwiftUI
import LumeaCore

/// O passo a passo visual das fotos (rodada 6, item 42; decisão 46): 5 telas que a pessoa passa com o dedo,
/// cada uma com uma ilustração simples desenhada aqui (telas genéricas, sem logotipo do Pinterest nem da
/// Apple, sem rostos). Textos do Redator (R18, docs/copy/GUIA_FOTOS_VISUAL.md), PROVISÓRIOS.
/// Ensina só o "Baixar imagem" do próprio Pinterest; nunca cita site que baixa a pasta inteira (decisão 44).
struct PhotoStepsView: View {
    @Environment(\.dismiss) private var dismiss
    /// "Importar um álbum" no fim; `nil` quando o guia abre de dentro da própria importação.
    var onImport: (() -> Void)? = nil
    /// Aberto sozinho depois do primeiro mural (sugestão que se pode pular): mostra "Agora não".
    var suggestion = false
    @State private var page: Int
    @State private var showLockGuide = false

    init(onImport: (() -> Void)? = nil, suggestion: Bool = false, start: Int = 0) {
        self.onImport = onImport
        self.suggestion = suggestion
        _page = State(initialValue: min(max(start, 0), 4))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.top, 10)
            TabView(selection: $page) {
                ForEach(0..<5, id: \.self) { index in
                    StepPage(index: index, showLockGuide: { showLockGuide = true }).tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            dots.padding(.vertical, 12)
            VStack(spacing: 6) {
                if page == 4 {
                    Text("Seu mural é pessoal: use imagens suas ou que você tem o direito de guardar para você.")
                        .font(Typo.sans(12)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 4)
                    if let onImport {
                        WideButton(title: "Importar um álbum", icon: "rectangle.stack.badge.plus") {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onImport() }
                        }
                    } else {
                        WideButton(title: "Entendi") { dismiss() }
                    }
                } else {
                    WideButton(title: "Seguinte") { withAnimation { page += 1 } }
                }
                if suggestion {
                    TextLink(title: "Agora não") { dismiss() }
                }
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.bottom, Metrics.bottomExtra)
        }
        .background(Palette.background.ignoresSafeArea())
        .fullScreenCover(isPresented: $showLockGuide) { LockGuideView() }
    }

    private var dots: some View {
        HStack(spacing: 8) {
            ForEach(0..<5, id: \.self) { index in
                Circle().fill(index == page ? Palette.accent : Palette.line).frame(width: 7, height: 7)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text("Passo \(page + 1) de 5"))
    }
}

/// Uma tela do passo a passo: a ilustração, o título e a linha (R18).
private struct StepPage: View {
    let index: Int
    let showLockGuide: () -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                StepIllustration(index: index)
                    .frame(height: 300)
                    .padding(.top, 8)
                    .accessibilityHidden(true)
                VStack(spacing: 8) {
                    title.font(Typo.serif(26)).foregroundStyle(Palette.ink)
                    line.font(Typo.sans(14.5)).foregroundStyle(Palette.muted)
                    extra.font(Typo.sans(12.5)).foregroundStyle(Palette.muted).padding(.top, 4)
                    if index == 4 {
                        Button(action: showLockGuide) {
                            Text("Ver o passo a passo da tela de bloqueio").font(Typo.sans(13.5, .semibold))
                                .foregroundStyle(Palette.accent).frame(minHeight: 44)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 30)
            }
        }
    }

    @ViewBuilder private var title: some View {
        switch index {
        case 0: Text("Pasta no Pinterest")
        case 1: Text("Para o seu iPhone")
        case 2: Text("Álbum no Fotos")
        case 3: Text("Importe no \(AppIdentity.name)")
        default: Text("Na tela de bloqueio")
        }
    }

    @ViewBuilder private var line: some View {
        switch index {
        case 0: Text("Salve as imagens que tocam você numa pasta chamada Vision Board.")
        case 1: Text("Abra cada imagem, toque em ⋯ e em “Baixar imagem”.")
        case 2: Text("Crie o álbum Vision Board e junte fotos suas, da família e de viagens.")
        case 3: Text("Toque em “Importar um álbum”, escolha o Vision Board e confira as áreas.")
        default: Text("Seus murais trocam sozinhos. Veja o passo a passo da tela de bloqueio.")
        }
    }

    @ViewBuilder private var extra: some View {
        switch index {
        case 1: Text("Já tem as imagens num .zip? No app Arquivos, toque no .zip, selecione tudo e escolha “Salvar imagens”.")
        case 3: Text("Fotos que você puser no álbum depois entram sozinhas quando o app abre.")
        default: EmptyView()
        }
    }
}

// MARK: - Ilustrações

/// Telas genéricas desenhadas em SwiftUI, no estilo do app. As "fotos" são do pacote (sem rostos).
private struct StepIllustration: View {
    let index: Int
    /// O idioma do iPhone (o mesmo que o AppModel usa), sem depender do modelo.
    private let language = AILanguage(languageCode: Locale.preferredLanguages.first ?? "pt-BR")

    private static let picks = ["spirituality.nature-01", "health_body.food-03", "finances.freedom-02",
                                "spirituality.meditation-02", "health_body.movement-05", "finances.savings-04",
                                "spirituality.gratitude-01", "health_body.rest-02", "spirituality.yoga-01"]
    private var photos: [String] { Self.picks.map(PhotoSource.packPhotoID) }

    var body: some View {
        switch index {
        case 0: phone { folder(title: "Vision Board", columns: 2, count: 6) }
        case 1: download
        case 2: phone { folder(title: "Vision Board", columns: 3, count: 9) }
        case 3: phone { importList }
        default: lockScreen
        }
    }

    /// O contorno de um celular genérico.
    private func phone<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        content()
            .padding(10)
            .frame(width: 180, height: 300, alignment: .top)
            .background(Palette.background)
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Palette.ink.opacity(0.75), lineWidth: 5))
            .shadow(color: Palette.ink.opacity(0.12), radius: 12, y: 8)
    }

    private func tile(_ i: Int, _ side: CGFloat, radius: CGFloat = 6) -> some View {
        PhotoTile(photoID: photos[i % photos.count], size: CGSize(width: side, height: side))
            .frame(width: side, height: side)
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
    }

    private func folder(title: String, columns: Int, count: Int) -> some View {
        let side: CGFloat = columns == 2 ? 72 : 48
        return VStack(alignment: .leading, spacing: 8) {
            Text(verbatim: title).font(Typo.sans(13, .semibold)).foregroundStyle(Palette.ink).padding(.top, 14)
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(side), spacing: 6), count: columns), spacing: 6) {
                ForEach(0..<count, id: \.self) { i in tile(i, side) }
            }
        }
    }

    private var download: some View {
        HStack(spacing: 22) {
            ZStack(alignment: .topTrailing) {
                tile(0, 130, radius: 14)
                Image(systemName: "ellipsis").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.ink)
                    .frame(width: 30, height: 30).background(Circle().fill(Palette.background)).padding(8)
            }
            VStack(spacing: 10) {
                Image(systemName: "arrow.down.circle.fill").font(.system(size: 30)).foregroundStyle(Palette.accent)
                Image(systemName: "iphone").font(.system(size: 44, weight: .light)).foregroundStyle(Palette.ink)
                Image(systemName: "doc.zipper").font(.system(size: 22, weight: .light)).foregroundStyle(Palette.muted)
                    .padding(.top, 10)
            }
        }
    }

    private var importList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Importar um álbum").font(Typo.sans(11.5, .semibold)).foregroundStyle(Palette.ink).padding(.top, 14)
            ForEach(Array(["Vision Board", language == .ptBR ? "Viagens" : "Trips"].enumerated()), id: \.offset) { i, name in
                HStack(spacing: 8) {
                    tile(i + 2, 30)
                    Text(verbatim: name).font(Typo.sans(11, .medium)).foregroundStyle(Palette.ink)
                    Spacer(minLength: 0)
                    if i == 0 { Image(systemName: "checkmark.circle.fill").font(.system(size: 13)).foregroundStyle(Palette.accent) }
                }
            }
            Rectangle().fill(Palette.line).frame(height: 1).padding(.vertical, 4)
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { i in
                    VStack(alignment: .leading, spacing: 3) {
                        tile(i + 4, 46)
                        Text(verbatim: language.pick([LifeArea.travel, .family, .home][i].name))
                            .font(Typo.sans(8.5, .semibold)).foregroundStyle(Palette.ink).lineLimit(1)
                    }
                }
            }
        }
    }

    private var lockScreen: some View {
        HStack(spacing: 14) {
            Image(systemName: "arrow.triangle.2.circlepath").font(.system(size: 22, weight: .light)).foregroundStyle(Palette.accent)
            ZStack(alignment: .top) {
                VStack(spacing: 3) {
                    HStack(spacing: 3) { tile(0, 78, radius: 0); tile(4, 78, radius: 0) }
                    HStack(spacing: 3) { tile(2, 78, radius: 0); tile(6, 78, radius: 0) }
                    HStack(spacing: 3) { tile(8, 78, radius: 0); tile(1, 78, radius: 0) }
                }
                Text(verbatim: "7:42").font(.system(size: 44, weight: .light)).foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.3), radius: 6).padding(.top, 34)
            }
            .frame(width: 160, height: 280)
            .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Palette.ink.opacity(0.75), lineWidth: 5))
            Image(systemName: "arrow.triangle.2.circlepath").font(.system(size: 22, weight: .light)).foregroundStyle(Palette.accent)
        }
    }
}
