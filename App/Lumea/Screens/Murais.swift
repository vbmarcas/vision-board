import SwiftUI
import LumeaCore

/// Aba Murais (decisão 37, esboço Tela8MuraisQuatroAbas): junta o antigo Hoje e os Murais.
/// De cima para baixo: o mural do dia com o ritual, as ações de hoje, "Esta semana" e "Seus murais".
struct MuraisView: View {
    @Environment(AppModel.self) private var model
    /// Foto do fim da tela (modo de demonstração): rola até "Seus murais" ao abrir.
    var scrollToEnd = false

    @State private var openBoard: Board?
    @State private var playing = false
    @State private var showGuide = false
    @State private var showReview = false
    @State private var showNewGoal = false
    @State private var sheetGoal: Goal?
    @State private var paywall: PaywallReason?
    /// A tela rolou até a data passar por baixo da barra de status: aparece o fundo dela, como no iOS.
    @State private var scrolled = false

    /// O que abre depois da assinatura, se a pessoa começar o teste.
    enum PaywallReason: String, Identifiable {
        case review, newGoal, boards
        var id: String { rawValue }
    }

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
                        WideButton(title: "Ritual da manhã · 5 min", icon: "play.fill") { playing = true }
                        focusRow
                        todaySection
                        weekSection.padding(.top, 10)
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
        .fullScreenCover(isPresented: $showReview) { WeeklyReviewFlow().environment(model) }
        .fullScreenCover(isPresented: $showNewGoal) {
            NewGoalFlow(onSaved: { goal in
                showNewGoal = false
                // Depois de salvar: "Gerar murais com esta meta?" (NewGoalBoardsPlanner), como em Metas.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { sheetGoal = goal }
            }, onClose: { showNewGoal = false })
            .environment(model)
        }
        .sheet(item: $sheetGoal) { goal in
            NewGoalBoardsSheet(goal: goal)
                .presentationDetents([.height(480)])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(30)
                .presentationBackground(Palette.background)
        }
        .fullScreenCover(item: $paywall) { reason in
            PaywallScreen(onClose: { paywall = nil }, onFree: { paywall = nil }, onStartTrial: {
                paywall = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { show(reason) }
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

    // MARK: - 2 · Hoje

    private var focusRow: some View {
        HStack(spacing: 12) {
            if let area = model.focusArea {
                Text("Foco de \(Formats.monthName(model.today, model.language))")
                    .capsLabel(11, color: Palette.accent)
                    .lineLimit(1)
                    .fixedSize()
                Text(verbatim: model.areaName(area))
                    .font(Typo.sans(14, .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ProgressLine(value: model.focusProgress ?? 0).frame(width: Metrics.isNarrow ? 50 : 90)
            } else {
                Text("Escolha o foco do mês em Metas")
                    .font(Typo.sans(13.5, .medium)).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .card(14)
    }

    private var todaySection: some View {
        VStack(spacing: 0) {
            SectionTitle(title: "Hoje")
            let rows = model.todayActions
            if rows.isEmpty {
                Text("Nada para hoje. Aproveite o dia.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 14)
            }
            ForEach(Array(rows.enumerated()), id: \.element.id) { i, row in
                CheckRow(title: row.title, subtitle: row.subtitle, isDone: row.isDone,
                         showsDivider: i < rows.count - 1) {
                    withAnimation(.easeOut(duration: 0.2)) { model.toggle(row) }
                }
            }
        }
    }

    // MARK: - 3 · Esta semana

    private var weekSection: some View {
        VStack(spacing: 10) {
            SectionTitle(title: "Esta semana")
            HStack(alignment: .top, spacing: 10) {
                weekCard(icon: "arrow.clockwise", title: "Revisar a semana", detail: reviewDetail) {
                    if model.canReview { show(.review) } else { paywall = .review }
                }
                .accessibilityIdentifier("murais.revisar")
                weekCard(icon: "plus", title: "Planejar algo novo", detail: String(localized: "meta ou ação")) {
                    if model.canCreateGoal { show(.newGoal) } else { paywall = .newGoal }
                }
                .accessibilityIdentifier("murais.planejar")
            }
        }
    }

    /// "domingo · 3 min", ou "feita nesta semana".
    private var reviewDetail: String {
        if model.reviewDoneThisWeek { return String(localized: "feita nesta semana") }
        let day = Formats.weekdayName(model.reviewWeekday, model.language)
        return String(localized: "\(day) · \(WeeklyReview.minutes) min")
    }

    private func weekCard(icon: String, title: LocalizedStringKey, detail: String,
                          action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                Image(systemName: icon).font(.system(size: 15, weight: .medium)).foregroundStyle(Palette.accent)
                    .padding(.bottom, 2)
                Text(title).font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                    .fixedSize(horizontal: false, vertical: true)
                Text(verbatim: detail).font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 78, alignment: .topLeading)
            .card(16)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }

    // MARK: - 4 · Seus murais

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

    private func show(_ reason: PaywallReason) {
        switch reason {
        case .review: showReview = true
        case .newGoal: showNewGoal = true
        case .boards: model.generateBoards()
        }
    }

    private func generate() {
        guard model.canGenerateBoards else {
            paywall = .boards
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
