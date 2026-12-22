import SwiftUI
import LumeaCore

/// O passo a passo visual das fotos (rodada 6, item 42; refeito na 8b, decisão 54): 3 páginas que a pessoa passa com o
/// dedo, cada uma com uma ilustração simples desenhada aqui (telas genéricas, sem logotipo do Pinterest nem da
/// Apple, sem rostos). Textos do Redator (R22.3, docs/copy/GUIA_FOTOS_VISUAL.md). Os nomes dos botões foram conferidos em
/// 22/12/2026 na Central de Ajuda do Pinterest e no manual do iPhone (iOS 27).
/// Ensina só o "Baixar imagem" do próprio Pinterest; nunca cita site que baixa a pasta inteira (decisão 44).
///
/// Abre em Você e em Suas fotos. No início do app, as mesmas páginas ficam dentro da tela 9b (`PhotoStepsPager`): o app não
/// abre mais este guia sozinho depois do onboarding, porque pedia as fotos duas vezes.
struct PhotoStepsView: View {
    @Environment(\.dismiss) private var dismiss
    /// "Escolher um álbum" no fim; `nil` quando o guia abre de dentro da própria importação.
    var onImport: (() -> Void)? = nil
    @State private var page: Int

    init(onImport: (() -> Void)? = nil, start: Int = 0) {
        self.onImport = onImport
        _page = State(initialValue: min(max(start, 0), PhotoStepsPager.count - 1))
    }

    private var isLast: Bool { page == PhotoStepsPager.count - 1 }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.top, 10)
            PhotoStepsPager(page: $page)
                .padding(.bottom, 12)
            VStack(spacing: 6) {
                if isLast {
                    Text("Seu mural é pessoal: use imagens suas ou que você tem o direito de guardar para você.")
                        .font(Typo.sans(12)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, 4)
                    if let onImport {
                        WideButton(title: "Escolher um álbum", icon: "rectangle.stack") {
                            dismiss()
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onImport() }
                        }
                    } else {
                        WideButton(title: "Entendi") { dismiss() }
                    }
                } else {
                    WideButton(title: "Seguinte") { withAnimation { page += 1 } }
                }
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.bottom, Metrics.bottomExtra)
        }
        .background(Palette.background.ignoresSafeArea())
    }
}

/// As 3 páginas com os pontinhos: no guia e na tela 9b do início.
struct PhotoStepsPager: View {
    static let count = 3
    @Binding var page: Int
    /// Na tela 9b sobra menos altura: a ilustração encolhe.
    var compact = false

    var body: some View {
        VStack(spacing: 10) {
            TabView(selection: $page) {
                ForEach(0..<Self.count, id: \.self) { index in
                    StepPage(index: index, compact: compact).tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            dots
        }
    }

    private var dots: some View {
        let stepNumber = page + 1
        return HStack(spacing: 8) {
            ForEach(0..<Self.count, id: \.self) { index in
                Circle().fill(index == page ? Palette.accent : Palette.line).frame(width: 7, height: 7)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text("Passo \(stepNumber) de 3"))
    }
}

/// Uma página do passo a passo: a ilustração, o número, o título e a linha.
private struct StepPage: View {
    let index: Int
    let compact: Bool

    private static let fullHeight: CGFloat = 300

    var body: some View {
        let scale: CGFloat = compact ? 0.72 : 1
        let stepNumber = index + 1
        ScrollView(showsIndicators: false) {
            VStack(spacing: compact ? 12 : 18) {
                StepIllustration(index: index)
                    .frame(height: Self.fullHeight)
                    .scaleEffect(scale)
                    .frame(height: Self.fullHeight * scale)
                    .padding(.top, 8)
                    .accessibilityHidden(true)
                VStack(spacing: 7) {
                    Text("Passo \(stepNumber) de 3").capsLabel(11, color: Palette.accent)
                    title.font(Typo.serif(compact ? 22 : 26)).foregroundStyle(Palette.ink)
                    line.font(Typo.sans(14.5)).foregroundStyle(Palette.ink)
                    extra.font(Typo.sans(12.5)).foregroundStyle(Palette.muted).padding(.top, 2)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, compact ? 6 : 30)
            }
        }
    }

    @ViewBuilder private var title: some View {
        switch index {
        case 0: Text("Junte suas inspirações")
        case 1: Text("Crie um álbum no Fotos")
        default: Text("Escolha o álbum no \(AppIdentity.name)")
        }
    }

    @ViewBuilder private var line: some View {
        switch index {
        case 0: Text("No Pinterest, abra a imagem, toque em ••• no alto e em “Baixar imagem”.")
        case 1: Text("No app Fotos, toque em Coleções, em Álbuns, em + e em “Novo Álbum”. Dê um nome e adicione as imagens.")
        default: Text("Ele entra inteiro, de uma vez, e o app separa as fotos por área.")
        }
    }

    @ViewBuilder private var extra: some View {
        switch index {
        case 0: Text("Também vale um print ou uma foto que você já tem.")
        case 1: Text("Pode chamar de Vision Board.")
        default: Text("Fotos que você puser no álbum depois entram sozinhas quando o app abre.")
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
        case 0: download
        case 1: phone { newAlbum }
        default: phone { importList }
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

    /// O álbum novo se enchendo, com o "+" no alto.
    private var newAlbum: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(verbatim: "Vision Board").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                Image(systemName: "plus.circle.fill").font(.system(size: 20)).foregroundStyle(Palette.accent)
            }
            .padding(.top, 14)
            LazyVGrid(columns: Array(repeating: GridItem(.fixed(48), spacing: 6), count: 3), spacing: 6) {
                ForEach(0..<9, id: \.self) { i in tile(i, 48) }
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
            }
        }
    }

    private var importList: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Escolher um álbum").font(Typo.sans(11.5, .semibold)).foregroundStyle(Palette.ink).padding(.top, 14)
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
}
