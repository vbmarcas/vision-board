import SwiftUI
import LumeaCore

/// Raiz: onboarding na primeira vez, depois as 4 abas (decisão 37).
/// No modo de demonstração com `-tela <id>`, abre direto a tela pedida (fotos do LumeaUITests).
struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        Group {
            if let screen = DemoLaunch.screen {
                DemoScreenView(screen: screen)
                    .overlay(alignment: .topLeading) {
                        // Marca para o teste saber que a tela abriu (invisível).
                        Text(verbatim: screen.rawValue)
                            .font(.system(size: 1))
                            .foregroundStyle(.clear)
                            .accessibilityIdentifier("tela.\(screen.rawValue)")
                    }
            } else if model.snapshot.settings.onboardingDone {
                MainView()
            } else {
                // Rodada 7b: reabre na tela em que ela parou, com as respostas salvas.
                OnboardingFlow(progress: OnboardingProgress.resume(model.snapshot.settings.onboarding,
                                                                   isSubscriber: model.isSubscriber))
            }
        }
        .tint(Palette.accent)
        .preferredColorScheme(.light)
    }
}

/// As 4 abas com a barra de vidro flutuando por cima. O app abre em Hoje (decisão 56; antes, em Metas).
struct MainView: View {
    @Environment(AppModel.self) private var model
    @State private var tab: AppTab
    private let scrollToEnd: Bool

    init(tab: AppTab = .today, scrollToEnd: Bool = false) {
        _tab = State(initialValue: tab)
        self.scrollToEnd = scrollToEnd
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case .today: TodayView(scrollToEnd: scrollToEnd)
                case .goals: GoalsView(scrollToEnd: scrollToEnd)
                case .boards: MuraisView(scrollToEnd: scrollToEnd)
                case .listen: ListenView()
                case .you: YouView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // Só a barra de abas ignora o teclado (fica parada embaixo dele); as telas sobem com ele (item 62).
            FloatingTabBar(selection: $tab)
                .ignoresSafeArea(.keyboard)
        }
        // Widget ou notificação pediram uma aba.
        .onAppear(perform: takeRequestedTab)
        .onChange(of: model.requestedTab) { _, _ in takeRequestedTab() }
        .background(Palette.background.ignoresSafeArea())
        .keyboardOKBar()
        // Rodada 8b (decisão 54): o guia das fotos não abre mais sozinho aqui. O onboarding já pergunta, uma vez só; quem
        // ficou com as fotos do Lumea acha o guia em Você, em Suas fotos.
    }

    private func takeRequestedTab() {
        guard let requested = model.requestedTab else { return }
        tab = requested
        model.requestedTab = nil
    }
}

/// Cada tela da rodada, aberta direto com os dados de demonstração.
struct DemoScreenView: View {
    @Environment(AppModel.self) private var model
    let screen: DemoScreen

    var body: some View {
        switch screen {
        case .welcome, .areas, .faith, .dream, .today, .breath, .tried, .whyNot, .firstStep, .commitment, .photos,
             .myPhotos, .building, .lockDemo, .result, .paywall, .paywallNoReminders, .congrats, .nextSteps:
            OnboardingFlow(progress: OnboardingDemo.progress(at: screen.onboardingScreen ?? .welcome))
        case .photosAccess: PermissionPrimer(kind: .photos, onContinue: {})  // botoes.py: só a foto 07
        case .reminder: PermissionPrimer(kind: .notifications, onContinue: {})  // botoes.py: só a foto 08
        case .boards: MainView(tab: .boards)
        case .day: MainView(tab: .today)
        case .dayEnd: MainView(tab: .today, scrollToEnd: true)
        case .boardOpen:
            if let board = model.todayBoard { BoardViewer(BoardsToView(boards: model.boards(.all), start: board.id)) }
        case .boardEdit:
            if let board = model.todayBoard { BoardEditView(boardID: board.id) }
        case .goals: MainView(tab: .goals)
        case .goalsEnd: MainView(tab: .goals, scrollToEnd: true)
        case .goalDetail: GoalDetailView(goalID: DemoContent.japanGoalID)
        case .generateSheet:
            MainView(tab: .boards).sheet(isPresented: .constant(true)) {
                GenerateBoardsSheet(areas: model.myYearAreas, onDone: { _ in }).environment(model)
            }
        case .boardsEnd: MainView(tab: .boards, scrollToEnd: true)
        case .lockGuide: LockGuideView()
        case .shortcutGuide: ShortcutGuideSheet().background(Palette.background.ignoresSafeArea())
        case .listen: MainView(tab: .listen)
        case .player:
            PlayerView(topic: .area(.finances), title: String(localized: "O dia da conquista"), length: .seven, photoKey: "sea")
        case .you: MainView(tab: .you)
        case .homeWidgets: HomeWidgetsPreview()
        case .homeWidgetsHidden: HomeWidgetsPreview(hidden: true)
        case .lockScreen: LockScreenPreview()
        case .lockWidgets: LockWidgetsPreview()
        case .lockWidgetsHidden: LockWidgetsPreview(hidden: true)
        case .newGoalForm: NewGoalFlow(start: .plan, onOpenGoal: { _ in }, onClose: {}) // botoes.py: só a foto 22
        case .newGoalReady: NewGoalFlow(start: .ready, onOpenGoal: { _ in }, onClose: {}) // botoes.py: só a foto 22
        case .goalEdit:
            if let goal = model.goal(DemoContent.trainGoalID) { EditGoalView(goal: goal) }
        case .review: WeeklyReviewFlow()
        case .reviewAdjust: WeeklyReviewFlow(start: .adjust, motive: "tempo")
        case .reviewDone: WeeklyReviewFlow(start: .done)
        case .photoReview: PhotoReviewView(drafts: model.demoUserPhotos)
        case .photoGuide: PhotoStepsView(onImport: {})  // botoes.py: só a foto 27
        case .credits: ImageCreditsView()
        case .userPhotos: UserPhotosView()
        case .albums: AlbumImportView(demo: .list)
        case .albumImporting: AlbumImportView(demo: .importing(done: 12, total: 42))
        case .albumLinked: UserPhotosView()
        case .batchReview:
            let drafts = model.demoUserPhotos
            PhotoReviewView(drafts: drafts, album: model.demoAlbums.first, selecting: true,
                            selected: Set([drafts[0].id, drafts[2].id]))
        case .account, .accountOn: AccountView()
        case .accountDelete: DeleteAccountView()
        case .accountDeleted: DeleteAccountView(done: true)
        case .haveAccount: HaveAccountSheet(onStart: {}, onRestoredSubscription: {})  // botoes.py: só a foto 38
        case .subscription: SubscriptionView()
        case .reminders: RemindersView()
        case .privacy: PrivacyPolicyView()
        case .help: HelpView()
        case .testTools: testTools
        case .step1, .step2, .step3:
            PhotoStepsView(onImport: {}, start: screen.stepIndex ?? 0)  // botoes.py: só as fotos 35
        case .boardOpenNoAccess:
            if let board = model.todayBoard { BoardViewer(board: board, download: .refused) }
        case .areaHealth, .areaFinances, .areaCareer, .areaStudies, .areaLove, .areaFamily, .areaSpirituality, .areaHome,
             .areaTravel, .areaSelfCare, .areaGrowth, .areaLeisure:
            if let area = screen.area,
               let board = DemoContent.areaBoard(area, language: model.language, catalog: model.catalog) {
                BoardViewer(board: board)
            }
        }
    }

    @ViewBuilder private var testTools: some View {
        #if DEBUG || PERSONAL
        TestToolsView()
        #else
        EmptyView()
        #endif
    }
}
