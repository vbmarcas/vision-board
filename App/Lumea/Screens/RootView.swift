import SwiftUI
import LumeaCore

/// Raiz: onboarding na primeira vez, depois as 5 abas.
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
                OnboardingFlow()
            }
        }
        .tint(Palette.accent)
        .preferredColorScheme(.light)
    }
}

/// As 5 abas com a barra de vidro flutuando por cima.
struct MainView: View {
    @State private var tab: AppTab
    private let sheetGoal: Goal?

    init(tab: AppTab = .today, sheetGoal: Goal? = nil) {
        _tab = State(initialValue: tab)
        self.sheetGoal = sheetGoal
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case .today: TodayView()
                case .goals: GoalsView(sheetGoal: sheetGoal)
                case .boards: BoardsView()
                case .listen: ListenView()
                case .you: YouView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            FloatingTabBar(selection: $tab)
        }
        .background(Palette.background.ignoresSafeArea())
        .ignoresSafeArea(.keyboard)
    }
}

/// Cada tela da rodada, aberta direto com os dados de demonstração.
struct DemoScreenView: View {
    @Environment(AppModel.self) private var model
    let screen: DemoScreen

    var body: some View {
        switch screen {
        case .welcome: OnboardingFlow(start: .welcome)
        case .areas: OnboardingFlow(start: .areas)
        case .dream: OnboardingFlow(start: .dream)
        case .plan: OnboardingFlow(start: .plan)
        case .firstBoard: OnboardingFlow(start: .firstBoard)
        case .affirmation: OnboardingFlow(start: .affirmation)
        case .photosAccess: OnboardingFlow(start: .photosAccess)
        case .reminder: OnboardingFlow(start: .reminder)
        case .paywall: OnboardingFlow(start: .paywall)
        case .today: MainView(tab: .today)
        case .boardOpen:
            if let board = model.todayBoard { BoardFullView(board: board) }
        case .goals: MainView(tab: .goals)
        case .goalDetail: GoalDetailView(goalID: DemoContent.japanGoalID)
        case .newGoalSheet:
            MainView(tab: .goals, sheetGoal: Goal(id: DemoContent.runGoalID, area: .healthAndBody,
                                                 text: String(localized: "Correr 5 km"), priorityRank: 4))
        case .boards: MainView(tab: .boards)
        case .lockGuide: LockGuideView()
        case .listen: MainView(tab: .listen)
        case .player:
            PlayerView(topic: .area(.finances), title: String(localized: "O dia da conquista"), length: .seven, photoKey: "sea")
        case .you: MainView(tab: .you)
        case .homeWidgets: HomeWidgetsPreview()
        case .lockScreen: LockScreenPreview()
        case .newGoalForm: NewGoalFlow(start: .plan, onSaved: { _ in }, onClose: {})
        }
    }
}
