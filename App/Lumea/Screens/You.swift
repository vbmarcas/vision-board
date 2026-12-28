import SwiftUI
import UserNotifications
import LumeaCore

/// Você (esboço 7; refeita na rodada 9): assinatura, conta, lembretes, tela de bloqueio, widgets, fotos, revisões, privacidade e
/// ajuda. Cada linha diz o estado de verdade e abre a tela dela.
struct YouView: View {
    @Environment(AppModel.self) private var model
    @State private var showWidgets = false
    @State private var showGuide = false
    @State private var showSubscription = false
    @State private var showAccount = false
    @State private var showReminders = false
    @State private var choosingReviewDay = false
    @State private var showPhotos = false
    @State private var showCredits = false
    @State private var showPhotoSteps = false
    @State private var importingAlbum = false
    @State private var showPrivacy = false
    @State private var showHelp = false
    /// Só nas versões de teste.
    @State private var showTests = false

    var body: some View {
        // Tela baixa (iPhone SE): linhas mais justas.
        GeometryReader { proxy in
            rows(short: proxy.size.height < 700)
        }
        .background(Palette.background)
        .fullScreenCover(isPresented: $showSubscription) { SubscriptionView().environment(model) }
        .fullScreenCover(isPresented: $showAccount) { AccountView().environment(model) }
        .fullScreenCover(isPresented: $showReminders) { RemindersView().environment(model) }
        .fullScreenCover(isPresented: $showHelp) { HelpView().environment(model) }
        .sheet(isPresented: $showPrivacy) { PrivacyPolicyView() }
        #if DEBUG || PERSONAL
        .fullScreenCover(isPresented: $showTests) { TestToolsView().environment(model) }
        #endif
    }

    private func rows(short: Bool) -> some View {
        list(short: short)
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
            .sheet(isPresented: $showPhotoSteps) { PhotoStepsView(onImport: { importingAlbum = true }).environment(model) }
            .albumImportFlow(isPresented: $importingAlbum)
    }

    private func list(short: Bool) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: short ? 10 : 14) {
                Text("Você").font(Typo.serif(32)).foregroundStyle(Palette.ink).padding(.horizontal, 4)
                Button { showSubscription = true } label: { SubscriptionCard() }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("voce.assinatura")
                VStack(spacing: 0) {
                    if model.account.isAvailable {
                        Button { showAccount = true } label: {
                            row("person.crop.circle", "Sua conta", value: accountValue, short: short)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("voce.conta")
                    }
                    // Rodada 5a: as fotos da própria pessoa (item 35).
                    Button { showPhotos = true } label: {
                        row("photo.on.rectangle", "Suas fotos", value: photosValue, short: short)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("voce.fotos")
                    Button { showReminders = true } label: { row("bell", "Lembretes", value: remindersValue, short: short) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("voce.lembretes")
                    Button { choosingReviewDay = true } label: {
                        row("target", "Revisões", value: String(localized: "Semanal · \(reviewDayName)"),
                            last: !Recursos.visualizacoes, short: short)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("voce.revisoes")
                    // "Minha voz" volta com as visualizações (decisão 46).
                    if Recursos.visualizacoes {
                        row("mic", "Minha voz", value: String(localized: "3 gravações"), last: true, short: short)
                    }
                }
                .padding(.horizontal, 16)
                .card()
                VStack(spacing: 0) {
                    Button { showGuide = true } label: { row("lock", "Tela de bloqueio", value: lockValue, short: short) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("voce.bloqueio")
                    Button { showWidgets = true } label: { row("square.grid.2x2", "Widgets", short: short) }
                        .buttonStyle(.plain)
                    // Rodada 6 (item 42): o passo a passo visual das fotos.
                    Button { showPhotoSteps = true } label: {
                        row("book", "Como escolher suas imagens", last: true, short: short)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("voce.passo-a-passo")
                }
                .padding(.horizontal, 16)
                .card()
                VStack(spacing: 0) {
                    Button { showHelp = true } label: { row("questionmark.circle", "Ajuda", short: short) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("voce.ajuda")
                    Button { showPrivacy = true } label: { privacyRow }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("voce.privacidade")
                }
                .padding(.horizontal, 16)
                .card()
                #if DEBUG || PERSONAL
                Button { showTests = true } label: {
                    row("hammer", "Ferramentas de teste", last: true, short: short)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
                .card()
                .accessibilityIdentifier("voce.testes")
                #endif
                footer
            }
            .padding(.horizontal, 18)
            .padding(.top, short ? 4 : 10)
            .padding(.bottom, Metrics.tabBarClearance)
        }
    }

    // MARK: - O estado de cada linha

    private var reviewDayName: String { Formats.weekdayName(model.reviewWeekday, model.language) }

    private var accountValue: String {
        guard model.account.isSignedIn else { return String(localized: "Criar") }
        return model.account.problem == nil ? String(localized: "Tudo guardado") : String(localized: "Conferir")
    }

    /// Sem permissão ou sem horário: desligados.
    private var remindersValue: String {
        let times = model.snapshot.settings.notifications.effectiveTimes
        guard model.remindersAllowed, let first = times.first else { return String(localized: "Desligados") }
        return String(localized: "\(times.count) por dia · \(Formats.time(first, model.language))")
    }

    /// Item 70 (decisão 51): o app não sabe se ela trocou o fundo, então nunca diz "ativa": diz se o álbum existe.
    private var lockValue: String {
        guard let boardCount = model.isDemo ? model.rotationPool.count : model.lockAlbumCount, boardCount > 0 else {
            return String(localized: "Configurar")
        }
        return boardCount == 1 ? String(localized: "1 mural no álbum") : String(localized: "\(boardCount) murais no álbum")
    }

    /// Quantas fotos dela o app guarda ("" sem nenhuma).
    private var photosValue: String? {
        let count = model.isDemo ? model.demoUserPhotos.count : model.snapshot.userPhotos.count
        return count == 0 ? nil : String(count)
    }

    // MARK: - Partes

    /// Privacidade (docs/copy/FRASE_PRIVACIDADE.md): a versão A sem conta, a versão B com a conta (as metas também no iCloud dela).
    private var privacyRow: some View {
        HStack(spacing: 14) {
            Image(systemName: "checkmark.shield").font(.system(size: 18, weight: .light)).foregroundStyle(Palette.accent)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 1) {
                Text("Privacidade").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                Group {
                    if model.account.isSignedIn {
                        Text("Suas metas ficam no seu iPhone e no seu iCloud. Nós não as recebemos.")
                    } else {
                        Text("Suas metas ficam no seu iPhone. O app não as envia para lugar nenhum.")
                    }
                }
                .font(Typo.sans(12)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .light)).foregroundStyle(Palette.handle)
        }
        .frame(minHeight: 62)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var footer: some View {
        VStack(spacing: 0) {
            Button { showCredits = true } label: {
                Text("Créditos das imagens").font(Typo.sans(13, .medium)).foregroundStyle(Palette.muted)
                    .underline(color: Palette.line)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("voce.creditos")
            Text("Versão \(AppVersion.text)").font(Typo.sans(12)).foregroundStyle(Palette.muted)
        }
        .frame(maxWidth: .infinity)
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

/// A versão que a pessoa lê em Você (a mesma da App Store).
enum AppVersion {
    static var text: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        #if DEBUG || PERSONAL
        return "\(version) (\(build)) · \(round)"
        #else
        return "\(version) (\(build))"
        #endif
    }

    #if DEBUG || PERSONAL
    /// Qual rodada está instalada: some as dúvidas de "será que instalou a nova?". Sobe a cada entrega ao Mac.
    static let round = "rodada 9"
    #endif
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
