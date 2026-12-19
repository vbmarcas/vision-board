import SwiftUI
import LumeaCore

/// Tela própria antes de cada acesso (docs/copy/TEXTOS_ACESSOS.md), com "Continuar" e "Agora não".
/// "Continuar" leva ao aviso de verdade do sistema; "Agora não" segue sem pedir nada.
struct PrePermissionScreen: View {
    enum Kind { case photos, notifications }

    @Environment(AppModel.self) private var model
    let kind: Kind
    let onContinue: () -> Void
    let onLater: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: kind == .photos ? 52 : 62)
            Group {
                switch kind {
                case .photos:
                    LockScreenMock(width: 190, height: 300)
                    VStack(spacing: 12) {
                        // Rodada 6 (R19): o mesmo acesso serve para importar o álbum dela e para o álbum dos murais.
                        Text("Suas fotos nos murais")
                            .font(Typo.serif(29)).multilineTextAlignment(.center)
                        Text("Para usar o seu álbum e trocar a tela de bloqueio, o \(AppIdentity.name) precisa de acesso às suas fotos.")
                            .font(Typo.sans(15)).foregroundStyle(Palette.muted).multilineTextAlignment(.center).lineSpacing(4)
                    }
                    .padding(.top, 42)
                case .notifications:
                    IconBadge(systemImage: "bell", size: 64, iconSize: 28)
                    VStack(spacing: 14) {
                        Text("Seu mural novo, na hora que você escolher")
                            .font(Typo.serif(29)).multilineTextAlignment(.center)
                        Group {
                            if Recursos.visualizacoes {
                                Text("Um lembrete por dia com o mural, o seu passo de hoje e a visualização.")
                            } else {
                                Text("Um lembrete por dia com o seu mural e o seu passo de hoje.")
                            }
                        }
                            .font(Typo.sans(15)).foregroundStyle(Palette.muted).multilineTextAlignment(.center).lineSpacing(4)
                    }
                    .padding(.top, 14)
                    reminderTimes.padding(.top, 34)
                }
            }
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, kind == .photos ? 28 : 22)
            Spacer(minLength: 0)
            VStack(spacing: 6) {
                WideButton(title: "Continuar", action: onContinue)
                TextLink(title: "Agora não", action: onLater)
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.bottom, Metrics.bottomExtra)
        }
    }

    private var reminderTimes: some View {
        let morning = model.snapshot.settings.notifications.times.first ?? NotificationSettings.defaultTime
        return VStack(spacing: 0) {
            timeRow(title: "Manhã", subtitle: Recursos.visualizacoes ? "Mural novo + visualização" : "Mural novo e passo do dia",
                    value: Formats.time(morning, model.language))
                .overlay(alignment: .trailing) { MorningTimePicker(time: morning).padding(.trailing, 16) }
            Rectangle().fill(Palette.line).frame(height: 1)
            timeRow(title: "Noite", subtitle: "Desligado", value: "—")
        }
        .card()
    }

    private func timeRow(title: LocalizedStringKey, subtitle: LocalizedStringKey, value: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(Typo.sans(15, .medium))
                Text(subtitle).font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            }
            Spacer()
            Text(verbatim: value)
                .font(Typo.sans(15, .semibold))
                .foregroundStyle(Palette.accent)
                .padding(.vertical, 7)
                .padding(.horizontal, 12)
                .background(Palette.soft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 58)
    }
}

/// Escolha do horário: o seletor do sistema fica por cima do valor, quase invisível, para o desenho seguir o esboço.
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

/// O iPhone com o mural na tela de bloqueio (desenho, não foto).
struct LockScreenMock: View {
    @Environment(AppModel.self) private var model
    var width: CGFloat = 190
    var height: CGFloat = 300

    var body: some View {
        ZStack(alignment: .top) {
            if let board = model.todayBoard ?? model.snapshot.boards.first {
                Collage(board: board, gap: 2, cornerRadius: 0, padding: 0)
            } else {
                DemoPicture(key: "sea")
            }
            VStack(spacing: 0) {
                Text(verbatim: Formats.weekdayDayMonth(model.today, model.language))
                    .font(.system(size: 10, weight: .medium))
                Text(verbatim: "7:42").font(.system(size: 46, weight: .light))
            }
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.3), radius: 5)
            .padding(.top, 28)
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(Color.white, lineWidth: 5))
        .shadow(color: Palette.ink.opacity(0.22), radius: 17, x: 0, y: 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Exemplo da tela de bloqueio com o mural"))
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
}
#endif

/// Preços para a tela: da loja; na demonstração, os de exemplo.
struct PriceTexts {
    var annual: String?
    var annualPerMonth: String?
    var monthly: String?

    @MainActor
    init(model: AppModel) {
        let store = model.subscriptions
        annual = store.price(store.annual)
        annualPerMonth = store.annualPerMonth
        monthly = store.price(store.monthly)
        #if LUMEA_DEMO
        if model.isDemo && annual == nil {
            annual = DemoPrices.annual(model.language)
            annualPerMonth = DemoPrices.annualPerMonth(model.language)
            monthly = DemoPrices.monthly(model.language)
        }
        #endif
    }
}

/// Rodada 6b, item 49: a folha curta antes da assinatura, quando o grátis chega ao limite. Uma linha e
/// dois botões (seção 6 do AJUSTES_FOTOS_E_MURAIS.md); a assinatura não abre de repente.
struct FreeLimitSheet: View {
    enum Kind { case goals, boards }
    @Environment(\.dismiss) private var dismiss
    let kind: Kind
    let onPlans: () -> Void

    var body: some View {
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
                Text("Para criar mais murais, assine o plano completo. Teste grátis por 7 dias.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            WideButton(title: "Ver planos", action: onPlans)
                .accessibilityIdentifier("limite.planos")
            TextLink(title: "Agora não") { dismiss() }
        }
        .padding(.horizontal, 22)
        .frame(maxHeight: .infinity, alignment: .top)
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
    @State private var annual = true
    @State private var busy = false
    @State private var message: LocalizedStringKey?
    /// Rodada 6b, item 49: os preços da loja ainda carregando, e quantas vezes não vieram.
    @State private var loadingPrices = false
    @State private var priceFailures = 0

    private var trial: Bool { model.isDemo || model.subscriptions.isEligibleForTrial }

    var body: some View {
        let prices = PriceTexts(model: model)
        // Sem preço, nunca um traço: o aviso com "Tentar de novo" e o botão de assinar desligado.
        let missing = prices.annual == nil || prices.monthly == nil
        let dash = ""
        ZStack(alignment: .top) {
            Palette.background.ignoresSafeArea()
            DemoPicture(key: "sage")
                .frame(height: 190)
                .overlay(LinearGradient(stops: [.init(color: Palette.background.opacity(0), location: 0.3),
                                                .init(color: Palette.background, location: 1)],
                                        startPoint: .top, endPoint: .bottom))
                .ignoresSafeArea(edges: .top)
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Spacer()
                    GlassCircleButton(systemImage: "xmark", label: "Fechar", size: 40, action: onClose)
                }
                .padding(.top, 6)
                // Os espaços entre os blocos encolhem na tela baixa (iPhone SE em EN), para os três links de
                // baixo caberem inteiros com a tela parada (rodada 4f). O texto e o preço não diminuem.
                Spacer(minLength: 12).frame(maxHeight: 26)
                Text("Murais novos todo dia, para todas as suas metas")
                    .font(Typo.serif(29))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 16).frame(maxHeight: 48)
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
                Spacer(minLength: 18) // o selo "Mais escolhido" sobe uns 10 pontos acima do cartão
                if missing {
                    pricesUnavailable
                } else {
                    VStack(spacing: 12) {
                        planOption(title: "Anual", price: prices.annual ?? dash,
                                   detail: trial ? "7 dias grátis · \(prices.annualPerMonth ?? dash) por mês"
                                                 : "\(prices.annualPerMonth ?? dash) por mês",
                                   selected: annual, tag: "Mais escolhido") { annual = true }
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
                    WideButton(title: !annual ? "Assinar o mensal" : trial ? "Começar 7 dias grátis" : "Assinar o anual",
                               action: buy)
                        .disabled(busy || missing)
                        .opacity(busy || missing ? 0.5 : 1)
                    TextLink(title: "Continuar com o grátis", action: onFree)
                    HStack(spacing: 4) {
                        Button("Restaurar compras", action: restore)
                        Text(verbatim: "·")
                        Link("Termos", destination: StoreConfig.termsURL)
                        Text(verbatim: "·")
                        Link("Privacidade", destination: StoreConfig.privacyURL)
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
        .task {
            if !model.isDemo && model.subscriptions.products.isEmpty { await loadPrices() }
        }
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
        if model.isDemo { onStartTrial(); return }
        guard !busy else { return }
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
        busy = true
        message = nil
        Task {
            await model.subscriptions.restore()
            busy = false
            if model.plan == .paid { onStartTrial() } else { message = "Não encontramos uma assinatura nesta conta da Apple." }
        }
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
