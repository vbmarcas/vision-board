import SwiftUI
import LumeaCore

/// Aba Murais (decisões 37 e 38, esboço Tela9MetasPrimeiro): a inspiração.
/// De cima para baixo: o mural do dia com a afirmação e o ritual, e "Seus murais".
/// As ações de hoje e "Esta semana" ficam em Metas (decisão 38).
struct MuraisView: View {
    @Environment(AppModel.self) private var model
    /// Foto do fim da tela (modo de demonstração): rola até "Seus murais" ao abrir.
    var scrollToEnd = false

    @State private var openBoard: Board?
    @State private var playing = false
    @State private var showGuide = false
    @State private var showPaywall = false
    /// "Adicionar suas fotos" (rodada 5a): o seletor do iPhone e a conferência.
    @State private var picking = false
    /// A tela rolou até a data passar por baixo da barra de status: aparece o fundo dela, como no iOS.
    @State private var scrolled = false

    var body: some View {
        // A altura da barra de status vem de fora da área que ignora o topo (lá dentro ela é zero).
        GeometryReader { geo in
            page(statusBar: geo.safeAreaInsets.top > 0 ? geo.safeAreaInsets.top : Self.windowTopInset)
        }
    }

    @ViewBuilder
    private func page(statusBar: CGFloat) -> some View {
        let board = model.todayBoard
        ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    header(board)
                        .background {
                            GeometryReader { geo in
                                Color.clear.preference(key: HeaderOffsetKey.self,
                                                       value: geo.frame(in: .named("murais")).minY)
                            }
                        }
                    VStack(spacing: 14) {
                        // O ritual só volta com as visualizações (decisão 46).
                        if Recursos.visualizacoes {
                            WideButton(title: "Ritual da manhã · 5 min", icon: "play.fill") { playing = true }
                        }
                        boardsSection.padding(.top, 10)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, Metrics.tabBarClearance)
                    // Âncora abaixo do espaço da barra de abas: rolar até ela mostra o fim inteiro.
                    Color.clear.frame(height: 1).id("fim")
                }
            }
            .modifier(ScrollWatch(scrolled: $scrolled))
            .coordinateSpace(name: "murais")
            .onPreferenceChange(HeaderOffsetKey.self) { minY in
                // A data fica a ~110 pt do fim do mural (470): some sob a barra de status perto de -330.
                let now = minY < -300
                if now != scrolled { withAnimation(.easeOut(duration: 0.15)) { scrolled = now } }
            }
            .task {
                guard scrollToEnd else { return }
                try? await Task.sleep(for: .milliseconds(200))
                proxy.scrollTo("fim", anchor: .bottom)
            }
        }
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .top) {
            // Fundo da barra de status só com a tela rolada (o mural do dia continua até o topo).
            // Fundo sólido (um material ainda deixaria o texto aparecer, borrado).
            Rectangle().fill(Palette.background)
                .frame(height: statusBar)
                .ignoresSafeArea(edges: .top)
                .opacity(scrolled ? 1 : 0)
                .allowsHitTesting(false)
        }
        .background(Palette.background)
        .onAppear { model.recordTodayBoard() }
        .fullScreenCover(item: $openBoard) { BoardFullView(board: $0) }
        .fullScreenCover(isPresented: $playing) {
            PlayerView(topic: .area(model.focusArea ?? .healthAndBody),
                       title: String(localized: "Ritual da manhã"), length: .seven, photoKey: "dawn")
        }
        .fullScreenCover(isPresented: $showGuide) { LockGuideView() }
        .addPhotosFlow(isPresented: $picking)
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallScreen(onClose: { showPaywall = false }, onFree: { showPaywall = false }, onStartTrial: {
                showPaywall = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { model.generateBoards() }
            })
            .environment(model)
        }
    }

    /// Altura da barra de status pela janela (reserva, se a leitura do GeometryReader vier zero).
    private static var windowTopInset: CGFloat {
        let window = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows).first { $0.isKeyWindow }
        return window?.safeAreaInsets.top ?? 0
    }

    // MARK: - 1 · Mural do dia

    private func header(_ board: Board?) -> some View {
        ZStack(alignment: .bottom) {
            Group {
                if let board {
                    Button { openBoard = board } label: {
                        Collage(board: board, gap: 3, cornerRadius: 0, padding: 0)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("hoje.mural")
                    .accessibilityLabel(Text("Abrir o mural do dia"))
                } else {
                    DemoPicture(key: "mist")
                }
            }
            .frame(height: 470)
            LinearGradient(stops: [
                .init(color: Palette.background.opacity(0), location: 0.40),
                .init(color: Palette.background.opacity(0.92), location: 0.74),
                .init(color: Palette.background, location: 0.86),
            ], startPoint: .top, endPoint: .bottom)
            .allowsHitTesting(false)
            VStack(spacing: 4) {
                Text(verbatim: Formats.weekdayDayMonth(model.today, model.language).uppercased()
                     + " · " + String(localized: "Mural de hoje").uppercased())
                    .font(Typo.sans(11.5, .semibold))
                    .tracking(2)
                    .foregroundStyle(Palette.accent)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                if let text = board?.affirmation {
                    Text(text)
                        .font(Typo.serifItalic(25))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 6)
        }
        .frame(height: 470)
    }

    // MARK: - 2 · Seus murais

    private var otherBoards: [Board] {
        let todayID = model.todayBoard?.id
        return model.boardsNewestFirst.filter { $0.id != todayID }
    }

    private var boardsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                SectionTitle(title: "Seus murais")
                Button(action: generate) {
                    Text("Gerar novos").capsLabel(12.5, color: Palette.accent)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(PressStyle())
                .fixedSize()
                .accessibilityIdentifier("murais.gerar")
            }
            .padding(.bottom, -10)
            let boards = otherBoards
            if boards.isEmpty {
                Text("Seus outros murais aparecem aqui.")
                    .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4), spacing: 8) {
                    ForEach(boards) { board in
                        Button { openBoard = board } label: { thumbnail(board) }
                            .buttonStyle(PressStyle())
                            .accessibilityLabel(Text(verbatim: board.title ?? String(localized: "Mural")))
                    }
                }
            }
            Button { picking = true } label: {
                HStack(spacing: 8) {
                    Image(systemName: "photo.badge.plus").font(.system(size: 13, weight: .regular)).foregroundStyle(Palette.accent)
                    Text("Adicionar suas fotos")
                        .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .light)).foregroundStyle(Palette.handle)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityIdentifier("murais.fotos")
            Button { showGuide = true } label: {
                HStack(spacing: 8) {
                    Image(systemName: "lock").font(.system(size: 13, weight: .regular)).foregroundStyle(Palette.accent)
                    Text("Tela de bloqueio ativa · \(model.rotationPool.count) murais")
                        .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.system(size: 12, weight: .light)).foregroundStyle(Palette.handle)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressStyle())
            .accessibilityIdentifier("murais.bloqueio")
        }
    }

    private func thumbnail(_ board: Board) -> some View {
        Collage(board: board, gap: 2, cornerRadius: 12, padding: 0)
            .frame(height: 92)
            .overlay(alignment: .topTrailing) {
                if board.isPinned {
                    Image(systemName: "pin")
                        .font(.system(size: 10, weight: .regular))
                        .foregroundStyle(Palette.ink)
                        .frame(width: 22, height: 22)
                        .glass(Circle())
                        .padding(5)
                        .accessibilityLabel(Text("Fixado"))
                }
            }
    }

    // MARK: - Ações

    private func generate() {
        guard model.canGenerateBoards else {
            showPaywall = true
            return
        }
        withAnimation(.easeOut(duration: 0.2)) { model.generateBoards() }
    }
}

/// Posição do mural do dia dentro da rolagem (para o fundo da barra de status).
private struct HeaderOffsetKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

/// No iOS 18, a rolagem também diz direto quanto rolou (reforço da leitura pela posição do mural).
private struct ScrollWatch: ViewModifier {
    @Binding var scrolled: Bool

    func body(content: Content) -> some View {
        if #available(iOS 18.0, *) {
            content.onScrollGeometryChange(for: Bool.self) { geo in
                geo.contentOffset.y + geo.contentInsets.top > 300
            } action: { _, now in
                if now != scrolled { scrolled = now }
            }
        } else {
            content
        }
    }
}
