import SwiftUI
import UserNotifications
import LumeaCore

/// Você (esboço 7): assinatura, lembretes, tela de bloqueio, widgets, voz, revisões, iCloud e privacidade.
struct YouView: View {
    @Environment(AppModel.self) private var model
    @State private var showWidgets = false
    @State private var showGuide = false
    @State private var showPaywall = false
    @State private var choosingReviewDay = false
    @State private var showPhotos = false
    @State private var showCredits = false
    @State private var showPhotoSteps = false
    /// Só nas versões de teste: o onboarding no modo ensaio e a pergunta antes de começar do zero.
    @State private var showRehearsal = false
    @State private var confirmingStartOver = false
    @State private var importingAlbum = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        // Tela baixa (iPhone SE): linhas mais justas, para a última linha (Privacidade) caber inteira acima
        // das abas com a tela parada (rodada 4f, aviso de foto 2 da 4e).
        GeometryReader { proxy in
            content(short: proxy.size.height < 700)
        }
        .background(Palette.background)
    }

    private func content(short: Bool) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: short ? 10 : 14) {
                Text("Você").font(Typo.serif(32)).foregroundStyle(Palette.ink).padding(.horizontal, 4)
                Button { if model.plan == .free { showPaywall = true } } label: { subscriptionCard }
                    .buttonStyle(.plain)
                #if DEBUG || PERSONAL
                testPlanRow
                rehearsalRow
                startOverRow
                #endif
                VStack(spacing: 0) {
                    Button(action: remindersTapped) { row("bell", "Lembretes", value: remindersValue, short: short) }
                        .buttonStyle(.plain)
                    if model.remindersRefused { remindersOff }
                    Button { showGuide = true } label: {
                        row("lock", "Tela de bloqueio", value: String(localized: "Ativa"), short: short)
                    }
                        .buttonStyle(.plain)
                    Button { showWidgets = true } label: { row("square.grid.2x2", "Widgets", short: short) }
                        .buttonStyle(.plain)
                    // Rodada 5a: as fotos da própria pessoa (item 35).
                    Button { showPhotos = true } label: {
                        row("photo.on.rectangle", "Suas fotos", value: photosValue, last: !Recursos.visualizacoes, short: short)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("voce.fotos")
                    // "Minha voz" volta com as visualizações (decisão 46).
                    if Recursos.visualizacoes {
                        row("mic", "Minha voz", value: String(localized: "3 gravações"), last: true, short: short)
                    }
                }
                .padding(.horizontal, 16)
                .card()
                VStack(spacing: 0) {
                    Button { choosingReviewDay = true } label: {
                        row("target", "Revisões", value: String(localized: "Semanal · \(reviewDayName)"), short: short)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("voce.revisoes")
                    // "iCloud · Em breve" saiu da 1.0 (decisão 46): a linha só volta quando a sincronização existir.
                    if CloudSync.isAvailable {
                        row("icloud", "iCloud", value: String(localized: "Sincronizado"), short: short)
                    }
                    // Rodada 6 (item 42): o passo a passo visual das fotos.
                    Button { showPhotoSteps = true } label: {
                        row("book", "Como escolher suas imagens", short: short)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("voce.passo-a-passo")
                    privacyRow
                }
                .padding(.horizontal, 16)
                .card()
                // Rodada 5b (item 39): o guia fica em "Suas fotos" e os créditos, aqui embaixo, para a Privacidade
                // caber sem rolar no iPhone SE.
                Button { showCredits = true } label: {
                    Text("Créditos das imagens").font(Typo.sans(13, .medium)).foregroundStyle(Palette.muted)
                        .underline(color: Palette.line)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("voce.creditos")
            }
            .padding(.horizontal, 18)
            .padding(.top, short ? 4 : 10)
            .padding(.bottom, Metrics.tabBarClearance)
        }
        .background(Palette.background)
        .confirmationDialog(Text("Dia da revisão da semana"), isPresented: $choosingReviewDay, titleVisibility: .visible) {
            // Ordem da semana de segunda a domingo; o domingo é o padrão.
            ForEach([2, 3, 4, 5, 6, 7, 1], id: \.self) { weekday in
                Button(Formats.weekdayName(weekday, model.language).capitalized(with: Formats.locale(model.language))) {
                    model.setReviewWeekday(weekday)
                }
            }
        }
        .fullScreenCover(isPresented: $showWidgets) { HomeWidgetsPreview(showsClose: true) }
        .fullScreenCover(isPresented: $showGuide) { LockGuideView() }
        .fullScreenCover(isPresented: $showPhotos) { UserPhotosView().environment(model) }
        .fullScreenCover(isPresented: $showCredits) { ImageCreditsView() }
        #if DEBUG || PERSONAL
        .fullScreenCover(isPresented: $showRehearsal) {
            OnboardingFlow(progress: .rehearsalStart, onExit: { showRehearsal = false }).environment(model)
        }
        #endif
        .sheet(isPresented: $showPhotoSteps) { PhotoStepsView(onImport: { importingAlbum = true }).environment(model) }
        .albumImportFlow(isPresented: $importingAlbum)
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallScreen(onClose: { showPaywall = false }, onFree: { showPaywall = false },
                          onStartTrial: { showPaywall = false })
                .environment(model)
        }
    }

    #if DEBUG || PERSONAL
    /// Rodada 7a, item 51: "Plano completo (teste)" (seção 8.8 do AJUSTES_FOTOS_E_MURAIS.md). Só existe nos builds
    /// de desenvolvimento: Debug (Xcode) e Personal (o do iPhone da Vanessa). O Archive para a App Store usa a
    /// configuração Release, que só define RELEASE: este código nem entra no app da loja.
    private var testPlanRow: some View {
        Toggle(isOn: Binding(get: { model.fullPlanForTesting }, set: { model.fullPlanForTesting = $0 })) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tudo liberado (teste)").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                Text("Só aparece na versão de teste. Desligue para ver o app como no plano grátis.")
                    .font(Typo.sans(12)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .tint(Palette.accent)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .card()
        .accessibilityIdentifier("voce.plano-teste")
    }

    /// Rodada 7b: "Ver o onboarding de novo (teste)". O fluxo inteiro só para olhar: não grava respostas, não cria
    /// meta nem mural, não pede permissão nem abre compra, e no fim volta para cá (`OnboardingProgress.rehearsal`).
    private var rehearsalRow: some View {
        testRow("Ver o onboarding de novo (teste)", "Só para olhar: nada é gravado, pedido ou comprado.") {
            showRehearsal = true
        }
        .accessibilityIdentifier("voce.onboarding-teste")
    }

    /// 22/12: "Começar do zero (teste)". Apaga o que o app guarda e abre o início como no primeiro dia, de verdade
    /// (`AppModel.startOver`). Pergunta antes, porque não dá para desfazer.
    private var startOverRow: some View {
        testRow("Começar do zero (teste)", "Apaga as metas, os murais e as fotos que estão no app. As fotos do iPhone não mudam.") {
            confirmingStartOver = true
        }
        .accessibilityIdentifier("voce.comecar-do-zero")
        .confirmationDialog(Text("Começar do zero?"), isPresented: $confirmingStartOver, titleVisibility: .visible) {
            Button("Apagar tudo e começar", role: .destructive) { Task { await model.startOver() } }
        } message: {
            Text("As metas, os murais e as cópias das fotos saem do app, e ele abre como no primeiro dia. Não dá para desfazer.")
        }
    }

    private func testRow(_ title: LocalizedStringKey, _ detail: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                    Text(detail).font(Typo.sans(12)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.handle)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .card()
    }
    #endif

    private var reviewDayName: String { Formats.weekdayName(model.reviewWeekday, model.language) }

    /// Lembretes recusados: o app segue igual, e aqui fica o caminho para ligar depois (TEXTOS_ACESSOS).
    private var remindersOff: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Sem lembretes, tudo bem: seu mural do dia continua te esperando na aba Murais. Se quiser avisos depois, ligue em Você.")
                .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button { openSettings() } label: {
                Text("Abrir os Ajustes").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent)
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    private func remindersTapped() {
        guard !model.isDemo else { return }
        if model.remindersStatus == .notDetermined {
            Task { await model.askReminders() }
        } else if model.remindersRefused {
            openSettings()
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    private var remindersValue: String {
        if model.remindersRefused { return String(localized: "Desligados") }
        let times = model.snapshot.settings.notifications.effectiveTimes
        guard let first = times.first else { return String(localized: "Desligados") }
        return String(localized: "\(times.count) por dia · \(Formats.time(first, model.language))")
    }

    /// Cartão da assinatura: o estado que a App Store informa (na demonstração, o teste grátis do esboço).
    private var subscriptionCard: some View {
        let l = model.language
        let prices = PriceTexts(model: model)
        let store = model.subscriptions
        let status = model.isDemo ? SubscriptionStatus.trial : (store.status ?? model.snapshot.settings.lastKnownSubscription ?? .free)
        // Sem resposta da loja sobre a renovação, vale o normal (ligada).
        let renews = model.isDemo || store.willAutoRenew != false
        let end: DayKey? = model.isDemo ? model.today.adding(days: 7) : store.expiration.map { DayKey(date: $0, calendar: Calendar.current) }
        return ZStack(alignment: .leading) {
            DemoPicture(key: "forest")
            VStack(alignment: .leading, spacing: 3) {
                Text("\(AppIdentity.name) completo").capsLabel(11, color: .white.opacity(0.9), tracking: 0.16)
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
                    Text("Murais novos todo dia").font(Typo.serif(22)).foregroundStyle(.white)
                    Text("Conhecer o completo").font(Typo.sans(12.5, .semibold)).foregroundStyle(.white.opacity(0.9))
                }
            }
            .padding(18)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    /// Quantas fotos dela o app guarda ("" sem nenhuma).
    private var photosValue: String? {
        let count = model.isDemo ? model.demoUserPhotos.count : model.snapshot.userPhotos.count
        return count == 0 ? nil : String(count)
    }

    /// Privacidade (decisão 36): versão A de docs/copy/FRASE_PRIVACIDADE.md (app sem sincronização).
    /// Sem "só": o backup do próprio iPhone pode levar uma cópia (auditor-1, achado 2). Com o iCloud, vale a versão B.
    private var privacyRow: some View {
        HStack(spacing: 14) {
            Image(systemName: "checkmark.shield").font(.system(size: 18, weight: .light)).foregroundStyle(Palette.accent)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text("Privacidade").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                Text("Suas metas ficam no seu iPhone. O app não as envia para lugar nenhum.").font(Typo.sans(12)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: 60)
        .accessibilityElement(children: .combine)
    }

    private func row(_ icon: String, _ title: LocalizedStringKey, value: String? = nil, last: Bool = false,
                     short: Bool = false) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 18, weight: .light)).foregroundStyle(Palette.accent).frame(width: 22)
            Text(title).font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
            Spacer()
            if let value {
                Text(verbatim: value).font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
            }
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .light)).foregroundStyle(Palette.handle)
        }
        .frame(minHeight: short ? 46 : 54)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) {
            if !last { Rectangle().fill(Palette.line).frame(height: 1) }
        }
    }
}

/// Como os widgets ficam na tela inicial: as mesmas telas do widget de verdade (Shared/WidgetViews.swift).
struct HomeWidgetsPreview: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    var showsClose = false
    /// Como o iOS mostra com o iPhone bloqueado: some o que tem `.privacySensitive()` (decisão 41).
    var hidden = false

    var body: some View {
        let day = WidgetDay.make(snapshot: model.snapshot, today: model.today)
        ZStack(alignment: .top) {
            DemoPicture(key: "sky").ignoresSafeArea()
            VStack(spacing: 0) {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 22), GridItem(.flexible(), spacing: 22)], spacing: 22) {
                    BoardWidgetView(day: day)
                        .frame(height: 158).clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .shadow(color: Palette.ink.opacity(0.15), radius: 9, y: 6)
                    AffirmationWidgetView(day: day)
                        .frame(height: 158)
                        .background(Palette.background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                        .shadow(color: Palette.ink.opacity(0.15), radius: 9, y: 6)
                }
                FocusWidgetView(day: day, language: model.language)
                    .frame(height: 158)
                    .background(Palette.background)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .shadow(color: Palette.ink.opacity(0.15), radius: 9, y: 6)
                    .padding(.top, 22)

                LazyVGrid(columns: Array(repeating: GridItem(.fixed(62), spacing: 0), count: 4), spacing: 26) {
                    ForEach(["stone", "rose", "mist", "olive", "sage", "linen", "dawn", "lake"], id: \.self) { key in
                        DemoPicture(key: key).frame(width: 62, height: 62)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 34)
                .accessibilityHidden(true)
                Spacer(minLength: 0)
            }
            .redacted(reason: hidden ? .privacy : [])
            .padding(.horizontal, 22)
            .padding(.top, 26)
            if showsClose {
                HStack {
                    Spacer()
                    GlassCircleButton(systemImage: "xmark", label: "Fechar") { dismiss() }
                }
                .padding(.horizontal, 18)
                .offset(y: -6)
            }
        }
    }
}

/// Os widgets da tela de bloqueio (Shared/LockViews.swift, o mesmo código do widget), para as fotos
/// 21-widgets-bloqueio. Com `hidden`, como o iOS mostra com o iPhone bloqueado (decisão 41).
struct LockWidgetsPreview: View {
    @Environment(AppModel.self) private var model
    var hidden = false

    var body: some View {
        let day = WidgetDay.make(snapshot: model.snapshot, today: model.today)
        let board = model.todayBoard ?? model.snapshot.boards.first
        ZStack {
            if let board {
                Collage(board: board, gap: 2, cornerRadius: 0, padding: 0).ignoresSafeArea()
            }
            Color.black.opacity(0.3).ignoresSafeArea()
            VStack(spacing: 0) {
                LockInlineView(day: day, language: model.language)
                    .font(.system(size: 17, weight: .medium))
                    .lineLimit(1)
                Text(verbatim: "7:42").font(.system(size: 92, weight: .light)).tracking(-2)
                HStack(spacing: 12) {
                    LockCircularView(day: day)
                        .frame(width: 72, height: 72)
                        .background(.ultraThinMaterial, in: Circle())
                    LockRectangularView(day: day, language: model.language)
                        .padding(.horizontal, 10)
                        .frame(width: 170, height: 72)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .padding(.top, 8)
                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .foregroundStyle(.white)
            .tint(.white)
            .environment(\.colorScheme, .dark)
            .redacted(reason: hidden ? .privacy : [])
        }
        .statusBarHidden(true)
    }
}

/// A tela de bloqueio com o mural do dia (desenho do que o Photo Shuffle e o widget fazem).
struct LockScreenPreview: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let board = model.todayBoard ?? model.snapshot.boards.first
        let goal = model.goals.first { $0.area == model.focusArea } ?? model.goals.first
        ZStack {
            if let board {
                Collage(board: board, gap: 2, cornerRadius: 0, padding: 0).ignoresSafeArea()
            }
            Color.black.opacity(0.12).ignoresSafeArea()
            VStack(spacing: 0) {
                Text(verbatim: Formats.weekdayDayMonth(model.today, model.language))
                    .font(.system(size: 17, weight: .medium))
                Text(verbatim: "7:42").font(.system(size: 92, weight: .light)).tracking(-2)
                HStack(spacing: 10) {
                    if let goal, let p = model.progress(of: goal) {
                        pill(Text(verbatim: "\(goal.shortName(model.language)) · \(Int((p * 100).rounded()))%"))
                    }
                    if Recursos.visualizacoes {
                        pill(Text("Visualizar · 3 min"))
                    } else if let step = WidgetDay.nextStep(of: goal, today: model.today) {
                        // 1.0 sem visualizações: o passo de hoje da meta do foco.
                        pill(Text("Passo de hoje: \(step)")).lineLimit(1)
                    }
                }
                .padding(.top, 10)
                Spacer()
            }
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.25), radius: 7)
            .padding(.top, 20)
            if let text = board?.affirmation {
                AffirmationPlate(text: text, size: 19, opacity: 0.88)
                    .padding(.horizontal, 54)
                    .offset(y: 60)
            }
        }
        .statusBarHidden(true)
    }

    private func pill(_ text: Text) -> some View {
        // (a barra de status some: na tela de bloqueio de verdade o relógio grande já está lá)
        text.font(.system(size: 12.5, weight: .semibold))
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(.ultraThinMaterial, in: Capsule())
            .environment(\.colorScheme, .dark)
    }
}
