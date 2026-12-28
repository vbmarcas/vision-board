#if DEBUG || PERSONAL
import SwiftUI
import LumeaCore

/// Você → Ferramentas de teste. Só existe nas versões de teste: Debug (Xcode) e Personal (a do iPhone da Vanessa). O envio à Apple
/// usa a configuração Release, que não define nenhuma das duas: este arquivo nem entra no app da loja.
struct TestToolsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var subscription: TestSubscription?
    @State private var showRehearsal = false
    @State private var confirmingStartOver = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 10)
            ScreenHeading(title: "Ferramentas de teste", subtitle: "Só aparecem na versão de teste.", size: 30)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    freePass
                    subscriptionPicker
                    testRow("Ver o onboarding de novo (teste)",
                            "Dá para escolher suas fotos de verdade. Nada é gravado nem comprado.") { showRehearsal = true }
                        .accessibilityIdentifier("teste.onboarding")
                    startOver
                    installed
                }
                .padding(.top, 20)
                .padding(.bottom, 24)
            }
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .onAppear { subscription = model.subscriptions.testSubscription }
        .fullScreenCover(isPresented: $showRehearsal) {
            OnboardingFlow(progress: .rehearsalStart, onExit: { showRehearsal = false }).environment(model)
        }
    }

    /// Rodada 7a, item 51: tudo liberado, para testar sem passar pela assinatura.
    private var freePass: some View {
        Toggle(isOn: Binding(get: { model.fullPlanForTesting }, set: { model.fullPlanForTesting = $0 })) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tudo liberado (teste)").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                Text("Desligue para testar o plano grátis e a assinatura.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .tint(Palette.accent)
        .padding(16)
        .card()
        .accessibilityIdentifier("teste.liberado")
    }

    /// Rodada 9: cada situação de assinatura, sem pagar e sem esperar os dias passarem.
    private var subscriptionPicker: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("Assinatura de mentira").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                Spacer(minLength: 8)
                Picker(selection: Binding(get: { subscription }, set: { choose($0) })) {
                    Text("A da loja").tag(TestSubscription?.none)
                    Text("Grátis").tag(TestSubscription?.some(.free))
                    Text("Teste grátis, 1º dia").tag(TestSubscription?.some(.trial))
                    Text("Teste grátis, 5º dia").tag(TestSubscription?.some(.trialDay5))
                    Text("Anual ativa").tag(TestSubscription?.some(.year))
                    Text("Mensal ativa").tag(TestSubscription?.some(.month))
                    Text("Cancelada, ainda vale").tag(TestSubscription?.some(.ending))
                    Text("Pagamento com problema").tag(TestSubscription?.some(.paymentProblem))
                } label: {
                    Text("Assinatura de mentira")
                }
                .labelsHidden()
                .tint(Palette.accent)
            }
            Text("Mostra como o app fica em cada situação. Nada é cobrado.")
                .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .card()
        .accessibilityIdentifier("teste.assinatura")
    }

    private func choose(_ test: TestSubscription?) {
        subscription = test
        Task { await model.subscriptions.setTestSubscription(test) }
    }

    /// 22/12: o app volta ao primeiro dia, de verdade (`AppModel.startOver`). Pergunta antes, porque não dá para desfazer.
    private var startOver: some View {
        testRow("Começar do zero (teste)", "Apaga as metas, os murais e as fotos que estão no app. As fotos do iPhone não mudam.") {
            confirmingStartOver = true
        }
        .accessibilityIdentifier("teste.comecar-do-zero")
        .confirmationDialog(Text("Começar do zero?"), isPresented: $confirmingStartOver, titleVisibility: .visible) {
            Button("Apagar tudo e começar", role: .destructive) {
                dismiss() // esta tela fecha antes de o app voltar para a primeira
                Task {
                    try? await Task.sleep(nanoseconds: 600_000_000)
                    await model.startOver()
                }
            }
        } message: {
            Text("As metas, os murais e as cópias das fotos saem do app, e ele abre como no primeiro dia. Não dá para desfazer.")
        }
    }

    /// O que esta instalação tem: responde "será que veio tudo do Mac?" sem precisar perguntar.
    private var installed: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Nesta instalação").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
            check(true, Text("Versão \(AppVersion.text)"))
            check(model.account.isAvailable, Text("Conta com a Apple e iCloud"))
            check(SigLIPModel.isAvailable, Text("Modelo que separa as fotos por assunto"))
            check(!model.subscriptions.products.isEmpty, Text("Preços vindos da loja"))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func check(_ ok: Bool, _ text: Text) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: ok ? "checkmark" : "xmark").font(.system(size: 12, weight: .semibold))
                .foregroundStyle(ok ? Palette.accent : Palette.muted)
            text.font(Typo.sans(13.5)).foregroundStyle(ok ? Palette.ink : Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(ok ? Text("Tem") : Text("Não tem"))
    }

    private func testRow(_ title: LocalizedStringKey, _ detail: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                    Text(detail).font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .light)).foregroundStyle(Palette.handle)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(16)
        .card()
    }
}
#endif
