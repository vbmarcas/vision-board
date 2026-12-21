import SwiftUI
import LumeaCore

/// A tela de bloqueio em passo a passo visual (rodada 6b, item 46; decisão 27): 5 telas que a pessoa passa
/// com o dedo, no molde do passo a passo das fotos (item 42). Caminho principal: "Fotos Aleatórias" com o
/// álbum do app, sem Atalhos. Item 70: o álbum nasce no botão "Criar o álbum Lumea no Fotos" (o acesso às fotos é
/// pedido nesse toque, nunca ao abrir o guia). Sem acesso total, "Salvar os murais no Fotos", todos de uma vez.
/// O iOS não deixa o app abrir a edição da tela de bloqueio nem os Ajustes certos: fica a instrução.
/// Textos do Redator, PROVISÓRIOS (docs/copy/GUIA_BLOQUEIO_VISUAL.md).
struct LockGuideView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model
    @State private var page = 0
    @State private var showShortcut = false
    /// Item 70: o que aconteceu ao tocar em "Criar o álbum".
    @State private var outcome: PhotoAlbum.CreateOutcome?
    @State private var creating = false
    @State private var savedBoards: Int?
    @State private var saveRefused = false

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
                    GuidePage(illustration: LockIllustration(index: Self.illustration[index]), title: mainTitle(index), line: mainLine(index))
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            GuideDots(page: page, count: 5).padding(.vertical, 12)
            VStack(spacing: 6) {
                albumNotice
                if page == 4 {
                    favoritesToggle
                    WideButton(title: "Entendi") { dismiss() }
                    TextLink(title: "Ver o caminho com Atalhos") { showShortcut = true }
                        .accessibilityIdentifier("guia.atalho")
                } else {
                    WideButton(title: "Seguinte") { withAnimation { page += 1 } }
                }
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.bottom, Metrics.bottomExtra)
        }
        .background(Palette.background.ignoresSafeArea())
        .fullScreenCover(isPresented: $showShortcut) { ShortcutGuideSheet() }
    }

    /// Rodada 7a, item 52: "Trocar só entre os favoritos" (seção 8.1 do AJUSTES_FOTOS_E_MURAIS.md). Sem nenhum
    /// favorito, a troca segue com todos (Entitlements.boardsInDailyRotation).
    @ViewBuilder private var favoritesToggle: some View {
        if !model.isDemo && !model.snapshot.boards.isEmpty {
            Toggle(isOn: Binding(get: { model.rotateOnlyFavorites }, set: { model.setRotateOnlyFavorites($0) })) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Trocar só entre os favoritos").font(Typo.sans(14.5, .medium)).foregroundStyle(Palette.ink)
                    Text("A tela de bloqueio usa só os murais com coração.")
                        .font(Typo.sans(12)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .tint(Palette.accent)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .card()
            .padding(.bottom, 6)
            .accessibilityIdentifier("guia.favoritos")
        }
    }

    /// Item 70: o botão que cria o álbum (com a linha de para que serve antes) e, depois, o que aconteceu.
    /// Sem acesso total, explica e oferece salvar os murais no Fotos, todos de uma vez.
    @ViewBuilder private var albumNotice: some View {
        if !model.isDemo {
            VStack(spacing: 4) {
                if model.rotationPool.isEmpty {
                    note(Text("Gere seus murais antes: o álbum \(AppIdentity.name) ainda está vazio."))
                } else if let count = model.lockAlbumCount {
                    let boardCount = count
                    Text(OnboardingCopy.lockAlbumDone(boardCount))
                        .font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                } else if outcome == .noFullAccess || outcome == .failed {
                    if outcome == .failed {
                        // R22.5, seção 7: falhou ao criar; tenta de novo ou salva os murais.
                        note(Text(OnboardingCopy.albumFailed))
                        TextLink(title: "Tentar de novo") { createAlbum() }
                            .accessibilityIdentifier("guia.tentar-album")
                    } else {
                        note(Text(OnboardingCopy.noFullAccess))
                    }
                    if let savedBoards {
                        let boardCount = savedBoards
                        Text(OnboardingCopy.boardsSaved(boardCount))
                            .font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent)
                        // GUIA_BLOQUEIO_VISUAL, caminho sem acesso total, telas B e C.
                        note(Text("Em “Fotos Aleatórias”, toque em “Selecionar Fotos Manualmente” e escolha seus murais.")) // [conferir]
                        note(Text("Murais novos precisam ser escolhidos de novo. Dar acesso a todas as fotos evita esse passo."))
                    } else {
                        if saveRefused {
                            note(Text("Tudo bem. Você ainda pode baixar ou compartilhar cada mural e usar como fundo de tela quando quiser. Se mudar de ideia, é só ligar em Ajustes."))
                        }
                        TextLink(title: OnboardingCopy.saveBoards) {
                            Task {
                                savedBoards = await model.saveBoardsToPhotos()
                                saveRefused = savedBoards == nil
                            }
                        }
                        .accessibilityIdentifier("guia.salvar-murais")
                    }
                } else {
                    note(OnboardingCopy.albumWhy)
                    WideButton(title: "Criar o álbum \(AppIdentity.name) no Fotos", style: .outline) { createAlbum() }
                    .disabled(creating)
                    .accessibilityIdentifier("guia.criar-album")
                }
            }
            .padding(.bottom, 6)
        }
    }

    private func createAlbum() {
        guard !creating else { return }
        creating = true
        Task {
            outcome = await model.createLockAlbum()
            creating = false
        }
    }

    private func note(_ text: Text) -> some View {
        text.font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// GUIA_BLOQUEIO_VISUAL.md (R22.4): o 1º passo agora é criar o álbum. Cada passo usa o desenho que já existia.
    private static let illustration = [2, 0, 1, 2, 3]

    // Os nomes do iOS marcados [conferir] esperam o print da Vanessa (só "Fotos Aleatórias" está confirmado).
    private func mainTitle(_ index: Int) -> Text {
        switch index {
        case 0: Text("Crie o álbum \(AppIdentity.name)")
        case 1: Text("Segure a tela de bloqueio")
        case 2: Text("Escolha “Fotos Aleatórias”")
        case 3: Text("Escolha o álbum \(AppIdentity.name)")
        default: Text("Troca todo dia")
        }
    }

    private func mainLine(_ index: Int) -> Text {
        switch index {
        case 0: Text("Toque em “Criar o álbum \(AppIdentity.name) no Fotos”. Seus murais ficam lá.")
        case 1: Text("Com o iPhone desbloqueado, toque e segure a tela de bloqueio.") // [conferir]
        case 2: Text("Toque no “+” e escolha “Fotos Aleatórias”.")
        case 3: Text("Em álbuns, escolha “\(AppIdentity.name)”. Seus murais entram aqui.") // [conferir]
        default: Text("Em “Frequência”, escolha “Diariamente” e toque em “Adicionar”.") // [conferir]
        }
    }
}

/// O caminho avançado, opcional: uma automação do app Atalhos com a ação "Mural do dia" (App Shortcut do
/// app, `LumeaShortcuts`) e a "Definir Foto do Papel de Parede" do iPhone. 5 telas, com "Abrir Atalhos".
/// O atalho pronto por link do iCloud fica para depois (alguém precisa criá-lo uma vez no iPhone).
struct ShortcutGuideSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var page = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                GlassCircleButton(systemImage: "chevron.left", label: "Voltar", plain: true) { dismiss() }
                Spacer()
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.top, 10)
            TabView(selection: $page) {
                ForEach(0..<5, id: \.self) { index in
                    GuidePage(illustration: ShortcutIllustration(index: index), title: title(index), line: line(index))
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            GuideDots(page: page, count: 5).padding(.vertical, 12)
            VStack(spacing: 6) {
                if page == 0 {
                    // Abre o app Atalhos (link público da Apple); nunca um link privado dos Ajustes.
                    WideButton(title: "Abrir Atalhos", icon: "square.stack.3d.up") {
                        if let url = URL(string: "shortcuts://") { openURL(url) }
                    }
                    .accessibilityIdentifier("guia.abrir-atalhos")
                }
                if page == 4 {
                    WideButton(title: "Entendi") { dismiss() }
                } else {
                    WideButton(title: "Seguinte", style: page == 0 ? .outline : .filled) { withAnimation { page += 1 } }
                }
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.bottom, Metrics.bottomExtra)
        }
        .background(Palette.background.ignoresSafeArea())
    }

    private func title(_ index: Int) -> Text {
        switch index {
        case 0: Text("Abra o app Atalhos")
        case 1: Text("Nova automação")
        case 2: Text("Todo dia, sem aviso")
        case 3: Text("Duas ações")
        default: Text("Sem pré-visualização")
        }
    }

    private func line(_ index: Int) -> Text {
        switch index {
        case 0: Text("Toque em “Abrir Atalhos”. A ação “Mural do dia” já está lá.")
        case 1: Text("Na aba Automação, toque em “Nova Automação” e em “Hora do Dia”.")
        case 2: Text("Escolha “Diariamente” e “Executar Imediatamente”.")
        case 3: Text("Adicione “Mural do dia” e, depois dela, “Definir Foto do Papel de Parede”.")
        default: Text("Em “Definir Foto…”, desligue “Mostrar Pré-visualização” e toque em “OK”.")
        }
    }
}

// MARK: - Peças do guia

/// Uma tela do guia: a ilustração, o título e a linha.
private struct GuidePage<Illustration: View>: View {
    let illustration: Illustration
    let title: Text
    let line: Text

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                illustration.frame(height: 300).padding(.top, 8).accessibilityHidden(true)
                VStack(spacing: 8) {
                    title.font(Typo.serif(26)).foregroundStyle(Palette.ink)
                    line.font(Typo.sans(14.5)).foregroundStyle(Palette.muted)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 30)
            }
        }
    }
}

private struct GuideDots: View {
    let page: Int
    let count: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<count, id: \.self) { index in
                Circle().fill(index == page ? Palette.accent : Palette.line).frame(width: 7, height: 7)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text("Passo \(page + 1) de \(count)"))
    }
}

/// O contorno de um celular genérico, como no passo a passo das fotos (sem marca e sem rostos).
private func guidePhone<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
    content()
        .padding(10)
        .frame(width: 180, height: 300, alignment: .top)
        .background(Palette.background)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 28, style: .continuous).stroke(Palette.ink.opacity(0.75), lineWidth: 5))
        .shadow(color: Palette.ink.opacity(0.12), radius: 12, y: 8)
}

private func guideTile(_ id: String, _ side: CGFloat, radius: CGFloat = 6) -> some View {
    PhotoTile(photoID: PhotoSource.packPhotoID(id), size: CGSize(width: side, height: side))
        .frame(width: side, height: side)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
}

private let guidePicks = ["spirituality.nature-01", "health_body.food-03", "finances.freedom-02", "spirituality.meditation-02"]

private struct LockIllustration: View {
    let index: Int

    var body: some View {
        switch index {
        case 0:
            guidePhone {
                VStack(spacing: 6) {
                    Text(verbatim: "9:41").font(.system(size: 38, weight: .semibold, design: .rounded))
                        .foregroundStyle(Palette.ink).padding(.top, 30)
                    Spacer()
                    Image(systemName: "hand.point.up.left.fill").font(.system(size: 40)).foregroundStyle(Palette.accent)
                    Spacer()
                }
            }
        case 1:
            HStack(spacing: 14) {
                VStack(spacing: 6) {
                    Image(systemName: "plus.circle.fill").font(.system(size: 44)).foregroundStyle(Palette.accent)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("Fotos Aleatórias").font(Typo.sans(12, .semibold)).foregroundStyle(Palette.ink)
                    LazyVGrid(columns: [GridItem(.fixed(52), spacing: 6), GridItem(.fixed(52), spacing: 6)], spacing: 6) {
                        ForEach(guidePicks, id: \.self) { guideTile($0, 52) }
                    }
                }
                .padding(12)
                .card(16)
            }
        case 2:
            guidePhone {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Álbuns").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.ink).padding(.top, 14)
                    ForEach(Array(["Vision Board", AppIdentity.name, String(localized: "Recentes")].enumerated()), id: \.offset) { i, name in
                        HStack(spacing: 8) {
                            guideTile(guidePicks[i], 34)
                            Text(verbatim: name).font(Typo.sans(12, i == 1 ? .semibold : .regular)).foregroundStyle(Palette.ink)
                            Spacer(minLength: 0)
                            if i == 1 { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Palette.accent) }
                        }
                    }
                }
            }
        case 3:
            HStack(spacing: 18) {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(0..<4, id: \.self) { i in
                        HStack(spacing: 8) {
                            Image(systemName: i == 1 ? "largecircle.fill.circle" : "circle")
                                .foregroundStyle(i == 1 ? Palette.accent : Palette.circleOff)
                            RoundedRectangle(cornerRadius: 3).fill(i == 1 ? Palette.ink.opacity(0.7) : Palette.line)
                                .frame(width: 70, height: 8)
                        }
                    }
                }
                .padding(16)
                .card(16)
                Image(systemName: "calendar.circle").font(.system(size: 54, weight: .light)).foregroundStyle(Palette.accent)
            }
        default:
            HStack(spacing: 10) {
                guidePhone { guideTile(guidePicks[0], 160, radius: 20) }.scaleEffect(0.7).frame(width: 130)
                Image(systemName: "arrow.right").font(.system(size: 22, weight: .light)).foregroundStyle(Palette.accent)
                guidePhone { guideTile(guidePicks[2], 160, radius: 20) }.scaleEffect(0.7).frame(width: 130)
            }
        }
    }
}

private struct ShortcutIllustration: View {
    let index: Int

    var body: some View {
        switch index {
        case 0:
            VStack(spacing: 16) {
                Image(systemName: "square.stack.3d.up.fill").font(.system(size: 60)).foregroundStyle(Palette.accent)
                box("Mural do dia")
            }
        case 1:
            HStack(spacing: 16) {
                Image(systemName: "plus.circle.fill").font(.system(size: 40)).foregroundStyle(Palette.accent)
                Image(systemName: "clock").font(.system(size: 54, weight: .light)).foregroundStyle(Palette.ink)
            }
        case 2:
            VStack(spacing: 12) {
                Image(systemName: "clock.badge.checkmark").font(.system(size: 54, weight: .light)).foregroundStyle(Palette.ink)
                Toggle(isOn: .constant(true)) { Text("Executar Imediatamente").font(Typo.sans(12.5)) }
                    .tint(Palette.accent).frame(width: 230).allowsHitTesting(false)
            }
        case 3:
            VStack(spacing: 8) {
                box("Mural do dia")
                Image(systemName: "arrow.down").foregroundStyle(Palette.accent)
                box("Definir Foto do Papel de Parede")
            }
        default:
            VStack(spacing: 12) {
                box("Definir Foto do Papel de Parede")
                Toggle(isOn: .constant(false)) { Text("Mostrar Pré-visualização").font(Typo.sans(12.5)) }
                    .tint(Palette.accent).frame(width: 230).allowsHitTesting(false)
            }
        }
    }

    private func box(_ title: LocalizedStringKey) -> some View {
        Text(title).font(Typo.sans(13, .semibold)).foregroundStyle(Palette.ink)
            .padding(.vertical, 12).padding(.horizontal, 18)
            .card(14)
    }
}
