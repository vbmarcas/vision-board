import SwiftUI
import LumeaCore

/// Tela própria antes de cada aviso do iPhone (rodada 7b, item 60): o desenho do aviso numa moldura, uma linha
/// do que ela ganha e "Continuar", que leva ao aviso de verdade. Nunca diz em que tocar (regra 5.1.1(iv)).
/// "Agora não" fica na lista de "O que vem a seguir", antes desta tela.
struct PermissionPrimer: View {
    enum Kind: String, Identifiable {
        case notifications, photos
        var id: String { rawValue }
    }

    let kind: Kind
    let onContinue: () -> Void
    @State private var busy = false

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer(minLength: 30)
                SystemAlertDrawing(kind: kind)
                // Um título e a linha do ganho (ONBOARDING_NOVO.md, 16a e 16b). Nada diz em que tocar.
                VStack(spacing: 10) {
                    Group {
                        switch kind {
                        case .notifications: Text("Um lembrete por dia")
                        case .photos: Text("Murais na tela de bloqueio")
                        }
                    }
                    .font(Typo.serif(26))
                    .foregroundStyle(Palette.ink)
                    Group {
                        switch kind {
                        case .notifications: Text("Receba o passo de hoje no horário que você escolher.")
                        case .photos: OnboardingCopy.albumWhy
                        }
                    }
                    .font(Typo.sans(15.5))
                    .foregroundStyle(Palette.muted)
                    .lineSpacing(3)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 28)
                .padding(.top, 34)
                .accessibilityElement(children: .combine)
                Spacer(minLength: 20)
                // Item 70: nas fotos, o botão diz o que acontece (o aviso do iOS vem logo depois).
                WideButton(title: kind == .photos ? "Criar o álbum \(AppIdentity.name) no Fotos" : "Continuar") {
                    guard !busy else { return }
                    busy = true
                    onContinue()
                }
                .padding(.horizontal, Metrics.screenPadding)
                .padding(.bottom, Metrics.bottomExtra)
            }
        }
    }
}

/// O desenho do aviso do iPhone, numa moldura: o ícone, duas linhas e dois botões iguais, sem texto.
/// Nenhum botão tem destaque (regra 5.1.1(iv)).
struct SystemAlertDrawing: View {
    let kind: PermissionPrimer.Kind

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 36, style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: 0xC9D3C6), Color(hex: 0x9FB0A0)], startPoint: .top, endPoint: .bottom))
            VStack(spacing: 0) {
                VStack(spacing: 10) {
                    IconBadge(systemImage: kind == .notifications ? "bell" : "photo.on.rectangle", size: 40, iconSize: 18)
                    Capsule().fill(Color(hex: 0x3A3A3C, opacity: 0.55)).frame(width: 150, height: 9)
                    Capsule().fill(Color(hex: 0x3A3A3C, opacity: 0.25)).frame(width: 190, height: 7)
                    Capsule().fill(Color(hex: 0x3A3A3C, opacity: 0.25)).frame(width: 120, height: 7)
                }
                .padding(.vertical, 20)
                Rectangle().fill(Color(hex: 0x3A3A3C, opacity: 0.2)).frame(height: 1)
                HStack(spacing: 0) {
                    buttonSlot
                    Rectangle().fill(Color(hex: 0x3A3A3C, opacity: 0.2)).frame(width: 1)
                    buttonSlot
                }
                .frame(height: 46)
            }
            .frame(width: 250)
            .background(Color.white.opacity(0.82), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .frame(width: 290, height: 300)
        .overlay(RoundedRectangle(cornerRadius: 36, style: .continuous).stroke(Color.white, lineWidth: 5))
        .shadow(color: Palette.ink.opacity(0.18), radius: 16, x: 0, y: 10)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Desenho do aviso do iPhone"))
    }

    /// Os dois botões do desenho são iguais: nenhum tem cor, peso ou texto diferente.
    private var buttonSlot: some View {
        Capsule().fill(Color(hex: 0x3A3A3C, opacity: 0.3)).frame(width: 64, height: 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct MorningTimePicker: View {
    @Environment(AppModel.self) private var model
    let time: TimeOfDay

    var body: some View {
        DatePicker(selection: Binding(get: { date(time) }, set: { pick($0) }), displayedComponents: .hourAndMinute) {
            Text("Horário do lembrete")
        }
        .labelsHidden()
        .frame(width: 76, height: 36)
        .opacity(0.02)
        .accessibilityLabel(Text("Horário do lembrete"))
    }

    private func date(_ t: TimeOfDay) -> Date {
        Calendar.current.date(bySettingHour: t.hour, minute: t.minute, second: 0, of: Date()) ?? Date()
    }

    private func pick(_ date: Date) {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        if let t = TimeOfDay(hour: parts.hour ?? 8, minute: parts.minute ?? 0) { model.setMorningReminder(t) }
    }
}

// MARK: - 9 · Assinatura

#if LUMEA_DEMO
/// Só nas fotos das telas (modo de demonstração, sem loja): os preços PROVISÓRIOS do Lumea.storekit.
/// O app de verdade mostra sempre o preço que a App Store informa (`StoreService`).
enum DemoPrices {
    static func annual(_ l: AILanguage) -> String { l == .ptBR ? "R$ 129,90" : "$39.99" }
    static func annualPerMonth(_ l: AILanguage) -> String { l == .ptBR ? "R$ 10,83" : "$3.33" }
    static func monthly(_ l: AILanguage) -> String { l == .ptBR ? "R$ 24,90" : "$7.99" }
    static func savings(_ l: AILanguage) -> Int? {
        l == .ptBR ? SubscriptionSavings.percent(annual: Decimal(string: "129.90")!, monthly: Decimal(string: "24.90")!)
                   : SubscriptionSavings.percent(annual: Decimal(string: "39.99")!, monthly: Decimal(string: "7.99")!)
    }
}
#endif

/// Preços para a tela: da loja; na demonstração, os de exemplo.
struct PriceTexts {
    var annual: String?
    var annualPerMonth: String?
    var monthly: String?
    /// "Economize N%": o número já formatado ("57%"), ou `nil` sem os dois preços.
    var savings: String?

    @MainActor
    init(model: AppModel) {
        let store = model.subscriptions
        annual = store.price(store.annual)
        annualPerMonth = store.annualPerMonth
        monthly = store.price(store.monthly)
        #if LUMEA_DEMO
        var percent = store.savingsPercent
        // Na versão de teste aberta pelo ícone, os preços previstos (StoreService.usesTestStore).
        if annual == nil && (model.isDemo || store.usesTestStore) {
            annual = DemoPrices.annual(model.language)
            annualPerMonth = DemoPrices.annualPerMonth(model.language)
            monthly = DemoPrices.monthly(model.language)
            percent = DemoPrices.savings(model.language)
        }
        #else
        let percent = store.savingsPercent
        #endif
        savings = percent.map { (Double($0) / 100).formatted(.percent.precision(.fractionLength(0))) }
    }
}

/// Rodada 6b, item 49: a folha curta antes da assinatura, quando o grátis chega ao limite. Uma linha e
/// dois botões (seção 6 do AJUSTES_FOTOS_E_MURAIS.md); a assinatura não abre de repente.
/// Item 69: a folha do limite e, ao tocar em "Ver os planos", os planos. Os planos só abrem depois que a folha
/// terminou de fechar (`onDismiss`): antes era um atraso fixo de 0,4 s, e em iPhone mais lento a tela dos planos
/// tentava abrir com a folha ainda na tela e não aparecia.
struct FreeLimitFlow: ViewModifier {
    @Binding var isPresented: Bool
    let kind: FreeLimitSheet.Kind
    let showPlans: () -> Void
    @Environment(AppModel.self) private var model
    @State private var wantsPlans = false

    func body(content: Content) -> some View {
        content.sheet(isPresented: $isPresented, onDismiss: {
            guard wantsPlans else { return }
            wantsPlans = false
            showPlans()
        }) {
            FreeLimitSheet(kind: kind, onPlans: {
                wantsPlans = true
                isPresented = false
            })
            .environment(model)
        }
    }
}

extension View {
    func freeLimitFlow(isPresented: Binding<Bool>, kind: FreeLimitSheet.Kind, showPlans: @escaping () -> Void) -> some View {
        modifier(FreeLimitFlow(isPresented: isPresented, kind: kind, showPlans: showPlans))
    }
}

struct FreeLimitSheet: View {
    enum Kind { case goals, boards }
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let kind: Kind
    let onPlans: () -> Void
    /// Quem já usou o teste grátis não ganha outro: a frase não promete.
    private var offersTrial: Bool { model.isDemo || model.subscriptions.isEligibleForTrial }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                Group {
                    switch kind {
                    case .goals: Text("Seu plano grátis chegou a 3 metas.")
                    case .boards: Text("Seu plano grátis tem 1 mural")
                    }
                }
                .font(Typo.serif(23)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 30)
                if kind == .boards {
                    // Seção 5 do AJUSTES_FOTOS_E_MURAIS.md (o "+" da aba Murais).
                    Group {
                        if offersTrial {
                            Text("Para criar mais murais, assine o plano completo. Teste grátis por 7 dias.")
                        } else {
                            Text("Para criar mais murais, assine o plano completo.")
                        }
                    }
                        .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                WideButton(title: "Ver planos", action: onPlans)
                    .accessibilityIdentifier("limite.planos")
                TextLink(title: "Agora não") { dismiss() }
            }
            .padding(.horizontal, 22)
        }
        .scrollBounceBehavior(.basedOnSize) // só rola com a letra grande
        .presentationDetents([.height(kind == .boards ? 300 : 250)])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(30)
        .presentationBackground(Palette.background)
    }
}

struct PaywallScreen: View {
    @Environment(AppModel.self) private var model
    let onClose: () -> Void
    let onFree: () -> Void
    let onStartTrial: () -> Void
    /// "Restaurar compras" achou a assinatura. Sem isso, segue como a compra (`onStartTrial`).
    var onRestored: (() -> Void)? = nil
    /// Rodada 7b, tela 14: os murais dela já prontos, no topo da oferta.
    var boards: [Board] = []
    /// Modo ensaio do onboarding: só mostra a oferta. Assinar segue como compra, sem abrir a App Store.
    var rehearsal = false
    @State private var annual = true
    @State private var busy = false
    @State private var message: LocalizedStringKey?
    /// Rodada 6b, item 49: os preços da loja ainda carregando, e quantas vezes não vieram.
    @State private var loadingPrices = false
    @State private var priceFailures = 0
    @State private var showPrivacy = false

    private var trial: Bool { model.isDemo || model.subscriptions.isEligibleForTrial }

    var body: some View {
        ZStack(alignment: .top) {
            Palette.background.ignoresSafeArea()
            if boards.isEmpty {
                DemoPicture(key: "sage")
                    .frame(height: 190)
                    .overlay(LinearGradient(stops: [.init(color: Palette.background.opacity(0), location: 0.3),
                                                    .init(color: Palette.background, location: 1)],
                                            startPoint: .top, endPoint: .bottom))
                    .ignoresSafeArea(edges: .top)
            }
            // Cabe inteira na maioria dos iPhones; na tela baixa ou com o texto grande, rola (nada fica cortado).
            ViewThatFits(in: .vertical) {
                offer
                ScrollView(showsIndicators: false) { offer }
            }
        }
        .task {
            if !model.isDemo && model.subscriptions.products.isEmpty { await loadPrices() }
        }
        .sheet(isPresented: $showPrivacy) { PrivacyPolicyView() }
    }

    /// A oferta, na ordem que a Apple pede: o que entra, por quanto tempo, quanto custa (o valor cobrado é o maior), como renova,
    /// restaurar, termos e privacidade (3.1.2 e a página de assinaturas da Apple).
    private var offer: some View {
        let prices = PriceTexts(model: model)
        // Sem preço, nunca um traço: o aviso com "Tentar de novo" e o botão de assinar desligado.
        let missing = prices.annual == nil || prices.monthly == nil
        let dash = ""
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", size: 40, action: onClose)
            }
            .padding(.top, 6)
            if !boards.isEmpty {
                // Encolhe primeiro quando falta altura (iPhone SE): os preços e os links de baixo não saem da tela.
                HStack(spacing: 8) {
                    ForEach(boards.prefix(3)) { board in
                        Collage(board: board, gap: 2, cornerRadius: 10)
                            .aspectRatio(0.62, contentMode: .fit)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(minHeight: 64, maxHeight: 130)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Seus murais prontos"))
            }
            // Os espaços entre os blocos encolhem na tela baixa (iPhone SE em EN), para os três links de
            // baixo caberem inteiros com a tela parada (rodada 4f). O texto e o preço não diminuem.
            Spacer(minLength: 12).frame(maxHeight: 26)
            // No onboarding (rodada 7b, tela 14), com os murais dela no topo.
            VStack(alignment: .leading, spacing: 6) {
                if boards.isEmpty {
                    Text("Um mural para cada meta sua")
                } else {
                    Text("Seus murais já estão prontos")
                }
            }
            .font(Typo.serif(29))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            Text("Metas e murais sem limite, áreas misturadas no mesmo mural e a revisão guiada da semana.")
                .font(Typo.sans(14)).foregroundStyle(Palette.muted).lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
            Spacer(minLength: 14).frame(maxHeight: 34)
            // As datas do teste só valem para quem vai começar o teste agora: o anual, na primeira vez.
            if annual && trial {
                VStack(alignment: .leading, spacing: 12) {
                    timelineRow("sparkle", "Hoje", "Tudo liberado")
                    // A promessa do aviso só aparece quando ele vai ser agendado (TrialReminder, rodada 4e).
                    if TrialReminder.willRemind(remindersAllowed: model.remindersAllowed) {
                        timelineRow("bell", "Dia 5", "Lembramos que o teste acaba")
                    } else {
                        timelineRow("bell", "Dia 5", "Para parar, cancele antes do fim do teste, nos Ajustes do iPhone")
                    }
                    if let annualPrice = prices.annual {
                        timelineRow("star", "Dia 7", "Cobrança de \(annualPrice). Cancele antes, se quiser")
                    }
                }
            }
            Spacer(minLength: 18) // o selo de economia sobe uns 10 pontos acima do cartão
            if missing {
                pricesUnavailable
            } else {
                VStack(spacing: 12) {
                    planOption(title: "Anual", price: prices.annual ?? dash,
                               detail: trial ? "7 dias grátis · \(prices.annualPerMonth ?? dash) por mês"
                                             : "\(prices.annualPerMonth ?? dash) por mês",
                               selected: annual, tag: savingsTag(prices)) { annual = true }
                    planOption(title: "Mensal", price: prices.monthly ?? dash, detail: "sem teste grátis",
                               selected: !annual, tag: nil) { annual = false }
                }
            }
            Spacer(minLength: 12)
            VStack(spacing: 6) {
                if let message {
                    Text(message).font(Typo.sans(12)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center).frame(maxWidth: .infinity)
                }
                #if DEBUG || PERSONAL
                if model.subscriptions.usesTestStore && !model.isDemo {
                    Text("Versão de teste: a compra é de mentira e nada é cobrado.")
                        .font(Typo.sans(12, .medium)).foregroundStyle(Palette.accent)
                        .multilineTextAlignment(.center).frame(maxWidth: .infinity)
                }
                #endif
                WideButton(title: !annual ? "Assinar o mensal" : trial ? "Começar 7 dias grátis" : "Assinar o anual",
                           action: buy)
                    .disabled(busy || missing)
                    .opacity(busy || missing ? 0.5 : 1)
                    .accessibilityIdentifier("assinatura.assinar")
                if !missing {
                    renewal(prices)
                        .font(Typo.sans(11.5)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                }
                if boards.isEmpty {
                    TextLink(title: "Continuar com o grátis", action: onFree)
                } else {
                    TextLink(title: "Continuar grátis", action: onFree)
                    Text("O plano grátis tem até 3 metas e 1 mural.")
                        .font(Typo.sans(11.5)).foregroundStyle(Palette.muted)
                        .frame(maxWidth: .infinity)
                        .padding(.top, -8)
                }
                HStack(spacing: 4) {
                    Button("Restaurar compras", action: restore)
                    Text(verbatim: "·")
                    Link("Termos", destination: StoreConfig.termsURL)
                    Text(verbatim: "·")
                    Button("Privacidade") { showPrivacy = true }
                }
                .font(Typo.sans(11))
                .foregroundStyle(Palette.muted)
                .tint(Palette.muted)
                .frame(maxWidth: .infinity)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, 8)
        }
        .padding(.horizontal, 22)
    }

    /// O que vai ser cobrado, de quanto em quanto tempo e até quando, logo embaixo do botão.
    private func renewal(_ prices: PriceTexts) -> Text {
        let yearly = prices.annual ?? "", monthly = prices.monthly ?? ""
        if !annual { return Text("\(monthly) por mês. Renova sozinha até você cancelar.") }
        if trial { return Text("7 dias grátis; depois, \(yearly) por ano. Renova sozinha até você cancelar.") }
        return Text("\(yearly) por ano. Renova sozinha até você cancelar.")
    }

    /// Os preços que não vieram da loja: o aviso, "Tentar de novo" e, se continuar falhando, o apoio.
    private var pricesUnavailable: some View {
        VStack(alignment: .leading, spacing: 6) {
            if loadingPrices {
                ProgressView().tint(Palette.accent).frame(maxWidth: .infinity, minHeight: 60)
            } else {
                Text("Não foi possível carregar os preços agora.")
                    .font(Typo.sans(14.5, .medium)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if priceFailures > 1 {
                    Text("Confira sua conexão. Você pode continuar no plano grátis.")
                        .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button { Task { await loadPrices() } } label: {
                    Text("Tentar de novo").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("assinatura.tentar")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.card))
    }

    private func loadPrices() async {
        loadingPrices = true
        await model.subscriptions.loadProducts()
        loadingPrices = false
        if model.subscriptions.annual == nil || model.subscriptions.monthly == nil { priceFailures += 1 }
    }

    /// Compra pela App Store. Só segue quando a Apple confirma; cancelar não mostra erro.
    private func buy() {
        if model.isDemo || rehearsal { onStartTrial(); return }
        guard !busy else { return }
        #if DEBUG || PERSONAL
        if model.subscriptions.usesTestStore {
            busy = true
            Task {
                await model.subscriptions.buyForTesting(annual: annual)
                busy = false
                onStartTrial()
            }
            return
        }
        #endif
        guard let product = annual ? model.subscriptions.annual : model.subscriptions.monthly else {
            message = "Não deu para falar com a App Store agora. Tente de novo em instantes."
            return
        }
        busy = true
        message = nil
        Task {
            let outcome = await model.subscriptions.purchase(product)
            busy = false
            switch outcome {
            case .purchased: onStartTrial()
            case .pending: message = "Compra aguardando aprovação. O app libera assim que a Apple confirmar."
            case .failed: message = "Não deu certo agora. Tente de novo em instantes."
            case .cancelled: break
            }
        }
    }

    /// "Restaurar compras": a Apple devolve as compras desta conta.
    private func restore() {
        guard !busy else { return }
        if model.isDemo { return }
        if rehearsal { (onRestored ?? onStartTrial)(); return }
        busy = true
        message = nil
        Task {
            await model.subscriptions.restore()
            busy = false
            if model.plan == .paid { (onRestored ?? onStartTrial)() } else { message = "Não encontramos uma assinatura nesta conta da Apple." }
        }
    }

    /// Selo do anual (economize N por cento), calculado com os preços da loja. Sem os preços, sem selo
    /// (nada de selo de "mais escolhido": não há venda que prove, ONBOARDING_NOVO.md, tela 14).
    private func savingsTag(_ prices: PriceTexts) -> LocalizedStringKey? {
        guard let savings = prices.savings else { return nil }
        return "Economize \(savings)"
    }

    private func timelineRow(_ icon: String, _ title: LocalizedStringKey, _ detail: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 12) {
            IconBadge(systemImage: icon, size: 26, iconSize: 12)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(Typo.sans(14, .semibold)).foregroundStyle(Palette.ink)
                Text(detail).font(Typo.sans(12.5)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func planOption(title: LocalizedStringKey, price: String, detail: LocalizedStringKey, selected: Bool,
                            tag: LocalizedStringKey?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    if selected {
                        Circle().fill(Color(hex: 0xDDE6DC))
                        Circle().fill(Palette.accent).padding(6)
                    } else {
                        Circle().strokeBorder(Palette.circleOff, lineWidth: 1.5)
                    }
                }
                .frame(width: 22, height: 22)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.sans(15.5, .semibold))
                    Text(detail).font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                        .lineLimit(Metrics.isNarrow ? 2 : 1).minimumScaleFactor(0.85)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Text(verbatim: price).font(Typo.sans(15, .semibold))
            }
            .foregroundStyle(Palette.ink)
            .padding(16)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(selected ? Palette.accent : Palette.line, lineWidth: selected ? 2 : 1.5))
            .overlay(alignment: .topTrailing) {
                if let tag {
                    Text(tag)
                        .font(Typo.sans(11, .semibold))
                        .textCase(.uppercase)
                        .tracking(0.66)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Palette.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .offset(x: -14, y: -11)
                }
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
