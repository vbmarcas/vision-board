import SwiftUI
import LumeaCore

/// Os pedidos que saem de mais de uma tela (rodada 10): meta nova, gerar murais e revisar a semana. Cada um cuida do limite do
/// grátis e da assinatura, então a tela só diz o que ela quer.
/// Uma tela de cada vez: a próxima só abre no `onDismiss` da anterior. Com um atraso fixo, num iPhone mais lento ela tentaria abrir
/// com a outra ainda na tela, e não abriria.

/// "Gerar murais", com as áreas já marcadas (vazio: nenhuma) ou com a meta que diz o assunto das fotos.
struct GenerateRequest: Identifiable {
    let id = UUID()
    var areas: [LifeArea] = []
    var goal: Goal? = nil
}

/// No limite do grátis: a folha curta e, se ela quiser, a assinatura. `then` roda depois de assinar.
private struct PlanLimitFlow: ViewModifier {
    @Environment(AppModel.self) private var model
    @Binding var isPresented: Bool
    let kind: FreeLimitSheet.Kind
    let then: (() -> Void)?
    @State private var showPaywall = false
    @State private var subscribed = false

    func body(content: Content) -> some View {
        content
            .freeLimitFlow(isPresented: $isPresented, kind: kind) { showPaywall = true }
            .fullScreenCover(isPresented: $showPaywall, onDismiss: {
                guard subscribed else { return }
                subscribed = false
                then?()
            }) {
                PaywallScreen(onClose: { showPaywall = false }, onFree: { showPaywall = false }, onStartTrial: {
                    subscribed = true
                    showPaywall = false
                })
                .environment(model)
            }
    }
}

/// "+": o formulário da meta nova.
private struct NewGoalAsk: ViewModifier {
    @Environment(AppModel.self) private var model
    @Binding var isAsked: Bool
    let onOpen: (Goal) -> Void
    @State private var showFlow = false
    @State private var limit = false
    /// "Ver minha meta": a que abre quando o formulário terminar de fechar.
    @State private var toOpen: Goal?

    func body(content: Content) -> some View {
        content
            .onChange(of: isAsked) { _, asked in
                guard asked else { return }
                isAsked = false
                if model.canCreateGoal { showFlow = true } else { limit = true }
            }
            .fullScreenCover(isPresented: $showFlow, onDismiss: {
                guard let goal = toOpen else { return }
                toOpen = nil
                onOpen(goal)
            }) {
                NewGoalFlow(onOpenGoal: { goal in
                    toOpen = goal
                    showFlow = false
                }, onClose: { showFlow = false })
                .environment(model)
            }
            .planLimitFlow(isPresented: $limit, kind: .goals) { showFlow = true }
    }
}

/// A folha "Gerar murais".
private struct GenerateAsk: ViewModifier {
    @Environment(AppModel.self) private var model
    @Binding var request: GenerateRequest?
    let onDone: ([UUID]) -> Void
    @State private var sheet: GenerateRequest?
    @State private var waiting: GenerateRequest?
    @State private var limit = false
    /// Os murais que saíram: abrem quando a folha terminar de fechar.
    @State private var created: [UUID] = []

    func body(content: Content) -> some View {
        content
            .onChange(of: request?.id) { _, _ in
                guard let asked = request else { return }
                request = nil
                if model.canGenerateBoards {
                    sheet = asked
                } else {
                    waiting = asked
                    limit = true
                }
            }
            .sheet(item: $sheet, onDismiss: {
                guard !created.isEmpty else { return }
                let ids = created
                created = []
                onDone(ids)
            }) { asked in
                GenerateBoardsSheet(areas: asked.areas, goal: asked.goal, onDone: { created = $0 }).environment(model)
            }
            .planLimitFlow(isPresented: $limit, kind: .boards) { sheet = waiting }
    }
}

/// A revisão da semana. Do plano completo (decisão 29): no grátis, abre a assinatura.
private struct ReviewAsk: ViewModifier {
    @Environment(AppModel.self) private var model
    @Binding var isAsked: Bool
    @State private var showReview = false
    @State private var showPaywall = false
    @State private var subscribed = false

    func body(content: Content) -> some View {
        content
            .onChange(of: isAsked) { _, asked in
                guard asked else { return }
                isAsked = false
                if model.canReview { showReview = true } else { showPaywall = true }
            }
            .fullScreenCover(isPresented: $showReview) { WeeklyReviewFlow().environment(model) }
            .fullScreenCover(isPresented: $showPaywall, onDismiss: {
                guard subscribed else { return }
                subscribed = false
                showReview = true
            }) {
                PaywallScreen(onClose: { showPaywall = false }, onFree: { showPaywall = false }, onStartTrial: {
                    subscribed = true
                    showPaywall = false
                })
                .environment(model)
            }
    }
}

extension View {
    /// O limite do plano grátis (3 metas, 1 mural) e a assinatura.
    func planLimitFlow(isPresented: Binding<Bool>, kind: FreeLimitSheet.Kind, then: (() -> Void)? = nil) -> some View {
        modifier(PlanLimitFlow(isPresented: isPresented, kind: kind, then: then))
    }

    /// Meta nova, do sonho ao "Pronto". `onOpen`: ela tocou em "Ver minha meta".
    func newGoalFlow(isAsked: Binding<Bool>, onOpen: @escaping (Goal) -> Void) -> some View {
        modifier(NewGoalAsk(isAsked: isAsked, onOpen: onOpen))
    }

    /// "Gerar murais". `onDone`: os murais que ela acabou de criar e quer ver.
    func generateBoardsFlow(_ request: Binding<GenerateRequest?>, onDone: @escaping ([UUID]) -> Void) -> some View {
        modifier(GenerateAsk(request: request, onDone: onDone))
    }

    /// "Revisar a semana".
    func weeklyReviewFlow(isAsked: Binding<Bool>) -> some View { modifier(ReviewAsk(isAsked: isAsked)) }
}
