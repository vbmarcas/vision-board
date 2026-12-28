import StoreKit
import SwiftUI
import LumeaCore

// A assinatura em Você (rodada 9, decisão 55): o estado que a App Store informa e tudo o que a Apple pede que esteja à mão:
// gerenciar e cancelar, restaurar, usar um código, pedir reembolso, termos e privacidade. Comprar continua na `PaywallScreen`.

/// O cartão com a foto: o estado em uma ou duas linhas.
struct SubscriptionCard: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let l = model.language
        let prices = PriceTexts(model: model)
        let store = model.subscriptions
        let status = model.isDemo ? LumeaCore.SubscriptionStatus.trial : (store.status ?? model.snapshot.settings.lastKnownSubscription ?? .free)
        // Sem resposta da loja sobre a renovação, vale o normal (ligada).
        let renews = model.isDemo || store.willAutoRenew != false
        let end: DayKey? = model.isDemo ? model.today.adding(days: 7) : store.expiration.map { DayKey(date: $0, calendar: Calendar.current) }
        ZStack(alignment: .leading) {
            DemoPicture(key: "forest")
            VStack(alignment: .leading, spacing: 3) {
                Text("\(AppIdentity.name) completo").capsLabel(11, color: .white.opacity(0.9), tracking: 0.16)
                if store.paymentProblem {
                    Text("Pagamento pendente").font(Typo.serif(22)).foregroundStyle(.white)
                    Text("Toque para arrumar").font(Typo.sans(12.5, .semibold)).foregroundStyle(.white.opacity(0.9))
                } else {
                    switch status {
                    case .trial:
                        if let end {
                            Text("Teste grátis até \(Formats.dayMonth(end, l))").font(Typo.serif(22)).foregroundStyle(.white)
                        } else {
                            Text("Teste grátis ativo").font(Typo.serif(22)).foregroundStyle(.white)
                        }
                        // Renovação desligada: não há "depois" para cobrar (auditor-1, achado 13).
                        if let annual = prices.annual, renews {
                            Text("Depois, \(annual) por ano").font(Typo.sans(12.5)).foregroundStyle(.white.opacity(0.9))
                        }
                    case .paid:
                        Text("Assinatura ativa").font(Typo.serif(22)).foregroundStyle(.white)
                        if let end {
                            // Renovação desligada: a assinatura termina nessa data (auditor-1, achado 13).
                            Group {
                                if renews {
                                    Text("Renova em \(Formats.dayMonth(end, l))")
                                } else {
                                    Text("Vale até \(Formats.dayMonth(end, l))")
                                }
                            }
                            .font(Typo.sans(12.5)).foregroundStyle(.white.opacity(0.9))
                        }
                    case .free:
                        Text("Um mural para cada meta").font(Typo.serif(22)).foregroundStyle(.white)
                        Text("Conhecer o completo").font(Typo.sans(12.5, .semibold)).foregroundStyle(.white.opacity(0.9))
                    }
                }
            }
            .padding(18)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

/// O estado da assinatura numa linha (Você → "Lumea completo").
enum SubscriptionLine {
    @MainActor static func text(_ model: AppModel) -> String {
        let store = model.subscriptions
        if store.paymentProblem { return String(localized: "Pagamento pendente") }
        let end: DayKey? = model.isDemo ? model.today.adding(days: 7) : store.expiration.map { DayKey(date: $0, calendar: Calendar.current) }
        switch model.isDemo ? .trial : (store.status ?? model.snapshot.settings.lastKnownSubscription ?? .free) {
        case .trial:
            guard let end else { return String(localized: "Teste grátis ativo") }
            return String(localized: "Teste grátis até \(Formats.dayMonth(end, model.language))")
        case .paid:
            guard let end else { return String(localized: "Assinatura ativa") }
            // Renovação desligada: a assinatura termina nessa data.
            return store.willAutoRenew != false ? String(localized: "Renova em \(Formats.dayMonth(end, model.language))")
                                                : String(localized: "Vale até \(Formats.dayMonth(end, model.language))")
        case .free:
            return String(localized: "Conhecer")
        }
    }
}

struct SubscriptionView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var showPlans = false
    @State private var showPrivacy = false
    @State private var managing = false
    @State private var redeeming = false
    @State private var refunding = false
    @State private var working = false
    @State private var note: LocalizedStringKey?

    private var status: LumeaCore.SubscriptionStatus {
        model.isDemo ? .trial : (model.subscriptions.status ?? model.snapshot.settings.lastKnownSubscription ?? .free)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 10)
            Text("Sua assinatura").font(Typo.serif(30)).foregroundStyle(Palette.ink)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 16) {
                    SubscriptionCard()
                    if model.subscriptions.paymentProblem { paymentCard }
                    if status == .free {
                        whatIsIncluded
                    } else if model.isDemo || model.subscriptions.activeProductID != nil {
                        plan // qual plano é, só depois que a loja disser
                    }
                    if let note {
                        Text(note).font(Typo.sans(13)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    actions
                    Text("Quem cobra é a Apple, na sua conta. A assinatura renova sozinha até você cancelar. Ao cancelar, ela vale até o fim do período já pago.")
                        .font(Typo.sans(12.5)).foregroundStyle(Palette.muted).lineSpacing(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 18)
                .padding(.bottom, 24)
            }
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .fullScreenCover(isPresented: $showPlans) {
            PaywallScreen(onClose: { showPlans = false }, onFree: { showPlans = false }, onStartTrial: { showPlans = false })
                .environment(model)
        }
        .sheet(isPresented: $showPrivacy) { PrivacyPolicyView() }
        .manageSubscriptionsSheet(isPresented: $managing)
        .offerCodeRedemption(isPresented: $redeeming) { result in
            if case .failure = result { note = "Não deu certo agora. Tente de novo em instantes." }
            Task { await model.subscriptions.refresh() }
        }
        .modifier(RefundSheet(transactionID: model.subscriptions.transactionID, isPresented: $refunding) { sent in
            if sent { note = "Pedido enviado. A Apple responde por e-mail." }
        })
        // Ela pode ter cancelado ou trocado de plano na folha da Apple.
        .onChange(of: managing) { _, open in
            if !open { Task { await model.subscriptions.refresh() } }
        }
    }

    /// A cobrança falhou: a folha da Apple é onde se troca a forma de pagamento.
    private var paymentCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("A Apple não conseguiu cobrar").font(Typo.sans(15, .semibold)).foregroundStyle(Palette.ink)
            Text("Confira a forma de pagamento para o completo continuar ligado. Nada do que você criou se perde.")
                .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
            Button { manage() } label: {
                Text("Conferir o pagamento").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
            }
            .buttonStyle(.plain)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private var whatIsIncluded: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("O que entra no completo").font(Typo.sans(16, .semibold)).foregroundStyle(Palette.ink)
            included("target", "Metas sem limite", "No grátis, até 3.")
            included("square.grid.2x2", "Murais sem limite", "Com uma área ou várias juntas. No grátis, 1.")
            included("calendar", "Revisão guiada da semana", "O que funcionou, o que pesou e o que mudar.")
            WideButton(title: "Ver os planos") { showPlans = true }
                .accessibilityIdentifier("assinatura.planos")
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func included(_ icon: String, _ title: LocalizedStringKey, _ line: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 12) {
            IconBadge(systemImage: icon, size: 34, iconSize: 15)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                Text(line).font(Typo.sans(13)).foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    /// Quem assina: qual plano é e quanto custa.
    @ViewBuilder private var plan: some View {
        let prices = PriceTexts(model: model)
        let yearly = model.isDemo || model.subscriptions.activeProductID == StoreConfig.annualID
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Group {
                    if yearly { Text("Plano anual") } else { Text("Plano mensal") }
                }
                .font(Typo.sans(15, .semibold)).foregroundStyle(Palette.ink)
                if status == .trial {
                    Text("No teste grátis").font(Typo.sans(13)).foregroundStyle(Palette.muted)
                }
            }
            Spacer(minLength: 8)
            if let price = yearly ? prices.annual : prices.monthly {
                Group {
                    if yearly { Text("\(price) por ano") } else { Text("\(price) por mês") }
                }
                .font(Typo.sans(14.5, .medium)).foregroundStyle(Palette.ink)
            }
        }
        .padding(16)
        .card()
    }

    private var actions: some View {
        VStack(spacing: 0) {
            if status != .free {
                action("creditcard", "Gerenciar ou cancelar") { manage() }
                    .accessibilityIdentifier("assinatura.gerenciar")
            }
            action("arrow.clockwise", "Restaurar compras") { restore() }
                .disabled(working)
                .accessibilityIdentifier("assinatura.restaurar")
            action("ticket", "Usar um código") { useCode() }
            if model.subscriptions.transactionID != nil {
                action("arrow.uturn.backward", "Pedir reembolso") { refunding = true }
            }
            Link(destination: StoreConfig.termsURL) { label("doc.text", "Termos de uso") }
            action("checkmark.shield", "Política de privacidade", last: true) { showPrivacy = true }
        }
        .padding(.horizontal, 16)
        .card()
    }

    private func action(_ icon: String, _ title: LocalizedStringKey, last: Bool = false, run: @escaping () -> Void) -> some View {
        Button(action: run) { label(icon, title, last: last) }.buttonStyle(.plain)
    }

    private func label(_ icon: String, _ title: LocalizedStringKey, last: Bool = false) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 17, weight: .light)).foregroundStyle(Palette.accent).frame(width: 22)
            Text(title).font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .light)).foregroundStyle(Palette.handle)
        }
        .frame(minHeight: 52)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { if !last { Rectangle().fill(Palette.line).frame(height: 1) } }
    }

    // MARK: - Ações

    private func manage() {
        guard !model.isDemo else { return }
        #if DEBUG || PERSONAL
        if model.subscriptions.testSubscription != nil {
            note = "Assinatura de mentira: mude o estado em Ferramentas de teste."
            return
        }
        #endif
        managing = true
    }

    private func useCode() {
        guard !model.isDemo else { return }
        redeeming = true
    }

    private func restore() {
        guard !model.isDemo, !working else { return }
        working = true
        note = nil
        Task {
            await model.subscriptions.restore()
            working = false
            note = status == .free ? "Não encontramos uma assinatura nesta conta da Apple." : "Sua assinatura está ativa neste iPhone."
        }
    }
}

/// A folha de reembolso da Apple, que só abre para uma compra de verdade (sem compra, o botão nem aparece). Fica sempre no lugar:
/// se ela só entrasse depois da compra, a tela inteira seria refeita por baixo dos planos abertos.
private struct RefundSheet: ViewModifier {
    let transactionID: UInt64?
    @Binding var isPresented: Bool
    let onSent: (Bool) -> Void

    func body(content: Content) -> some View {
        content.refundRequestSheet(for: transactionID ?? 0, isPresented: $isPresented) { result in
            if case .success(.success) = result { onSent(true) } else { onSent(false) }
        }
    }
}
