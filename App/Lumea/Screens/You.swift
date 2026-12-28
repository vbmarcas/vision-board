import SwiftUI
import LumeaCore

/// Você (rodada 10, decisão 56), em grupos curtos: tela de bloqueio, lembretes, fotos, plano e conta, ajuda. Cada linha diz o
/// estado de verdade e abre a tela dela.
struct YouView: View {
    @Environment(AppModel.self) private var model
    @State private var showGuide = false
    @State private var showWidgets = false
    @State private var showReminders = false
    @State private var showPhotos = false
    @State private var choosingBoardPhotos = false
    /// "Só as minhas fotos" sem fotos que deem um mural.
    @State private var noPhotosYet = false
    @State private var importingAlbum = false
    @State private var organizing = false
    @State private var showSubscription = false
    @State private var showAccount = false
    @State private var showHelp = false
    @State private var showPrivacy = false
    @State private var showCredits = false
    /// Só nas versões de teste.
    @State private var showTests = false

    var body: some View {
        // Tela baixa (iPhone SE): linhas mais justas.
        GeometryReader { proxy in
            list(short: proxy.size.height < 700)
        }
        .background(Palette.background)
        .fullScreenCover(isPresented: $showGuide) { LockGuideView().environment(model) }
        .fullScreenCover(isPresented: $showWidgets) { HomeWidgetsPreview(showsClose: true).environment(model) }
        .fullScreenCover(isPresented: $showReminders) { RemindersView().environment(model) }
        .fullScreenCover(isPresented: $showPhotos) { UserPhotosView().environment(model) }
        .modifier(BoardPhotosChoice(isPresented: $choosingBoardPhotos, noPhotosYet: $noPhotosYet,
                                    onImport: { importingAlbum = true }, onOrganize: { organizing = true }))
        .fullScreenCover(isPresented: $organizing) { OrganizePhotosView().environment(model) }
        .albumImportFlow(isPresented: $importingAlbum)
        .fullScreenCover(isPresented: $showSubscription) { SubscriptionView().environment(model) }
        .fullScreenCover(isPresented: $showAccount) { AccountView().environment(model) }
        .fullScreenCover(isPresented: $showHelp) { HelpView().environment(model) }
        .sheet(isPresented: $showPrivacy) { PrivacyPolicyView() }
        .fullScreenCover(isPresented: $showCredits) { ImageCreditsView() }
        #if DEBUG || PERSONAL
        .fullScreenCover(isPresented: $showTests) { TestToolsView().environment(model) }
        #endif
    }

    private func list(short: Bool) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: short ? 16 : 20) {
                Text("Você").font(Typo.serif(32)).foregroundStyle(Palette.ink).padding(.horizontal, 2)
                    .accessibilityAddTraits(.isHeader)
                lockGroup(short)
                reminderGroup(short)
                photoGroup(short)
                planGroup(short)
                helpGroup(short)
                #if DEBUG || PERSONAL
                YouGroup {
                    Button { showTests = true } label: { YouRow(title: Text("Ferramentas de teste"), last: true, short: short) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("voce.testes")
                }
                #endif
                footer
            }
            .padding(.horizontal, 18)
            .padding(.top, short ? 4 : 10)
            .padding(.bottom, Metrics.tabBarClearance)
        }
    }

    // MARK: - Tela de bloqueio

    private func lockGroup(_ short: Bool) -> some View {
        YouGroup(title: "Tela de bloqueio") {
            Button { showGuide = true } label: {
                YouRow(title: Text("Álbum \(AppIdentity.name)"), value: lockValue, isOn: albumCount > 0, short: short)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("voce.bloqueio")
            Button { showWidgets = true } label: { YouRow(title: Text("Widgets"), last: true, short: short) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("voce.widgets")
        }
    }

    private var albumCount: Int { model.isDemo ? model.rotationPool.count : (model.lockAlbumCount ?? 0) }

    /// Item 70 (decisão 51): o app não sabe se ela trocou o fundo, então nunca diz "ativa": diz o que está no álbum.
    private var lockValue: String {
        switch albumCount {
        case 0: String(localized: "Criar")
        case 1: String(localized: "1 mural")
        default: String(localized: "\(albumCount) murais")
        }
    }

    // MARK: - Lembretes

    private func reminderGroup(_ short: Bool) -> some View {
        YouGroup(title: "Lembretes") {
            Button { showReminders = true } label: {
                YouRow(title: Text("Lembrete do dia"), value: reminderValue, short: short)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("voce.lembretes")
            Button { if model.canReview { showReminders = true } else { showSubscription = true } } label: {
                YouRow(title: Text("Revisão da semana"), value: reviewValue, last: !Recursos.visualizacoes, short: short)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("voce.revisoes")
            // "Minha voz" volta com as visualizações (decisão 46).
            if Recursos.visualizacoes {
                YouRow(title: Text("Minha voz"), value: String(localized: "3 gravações"), last: true, short: short)
            }
        }
    }

    /// Sem permissão ou sem horário: desligado.
    private var reminderValue: String {
        let times = model.snapshot.settings.notifications.effectiveTimes
        guard model.remindersAllowed, let first = times.first else { return String(localized: "Desligado") }
        return times.count == 1 ? Formats.time(first, model.language) : String(localized: "\(times.count) por dia")
    }

    private var reviewValue: String {
        guard model.canReview else { return String(localized: "No completo") }
        return Formats.weekdayName(model.reviewWeekday, model.language).capitalized(with: Formats.locale(model.language))
    }

    // MARK: - Fotos

    private func photoGroup(_ short: Bool) -> some View {
        let faith = model.showsFaithChoice && !model.isDemo
        return YouGroup(title: "Fotos") {
            Button { showPhotos = true } label: { YouRow(title: Text("Suas fotos"), value: photosValue, short: short) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("voce.fotos")
            Button { choosingBoardPhotos = true } label: {
                YouRow(title: Text("Fotos dos murais"), value: boardPhotosValue, last: !faith, short: short)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("voce.fotos-dos-murais")
            if faith {
                // Rodada 7b, tela 2b: a escolha do onboarding, para mudar depois.
                Toggle(isOn: Binding(get: { model.faithImagesOn }, set: { model.setFaithImages($0) })) {
                    Text("Incluir imagens de fé").font(Typo.sans(15)).foregroundStyle(Palette.ink)
                }
                .tint(Palette.accent)
                .frame(minHeight: short ? 46 : 52)
                .accessibilityIdentifier("voce.fe")
            }
        }
    }

    /// Quantas fotos dela o app guarda.
    private var photosValue: String {
        let count = model.isDemo ? model.demoUserPhotos.count : model.snapshot.userPhotos.count
        return count == 0 ? String(localized: "Adicionar") : String(count)
    }

    private var boardPhotosValue: String {
        model.boardPhotos == .onlyMine ? String(localized: "Só as minhas") : String(localized: "Minhas + do \(AppIdentity.name)")
    }

    // MARK: - Plano e conta

    private func planGroup(_ short: Bool) -> some View {
        let account = model.account.isAvailable
        return YouGroup(title: "Plano e conta") {
            Button { showSubscription = true } label: {
                YouRow(title: Text("\(AppIdentity.name) completo"), value: SubscriptionLine.text(model), last: !account, short: short)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("voce.assinatura")
            if account {
                Button { showAccount = true } label: {
                    YouRow(title: Text("Sua conta"), value: accountValue, last: true, short: short)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("voce.conta")
            }
        }
    }

    private var accountValue: String {
        guard model.account.isSignedIn else { return String(localized: "Criar") }
        return model.account.problem == nil ? String(localized: "Tudo guardado") : String(localized: "Conferir")
    }

    // MARK: - Ajuda, privacidade e rodapé

    private func helpGroup(_ short: Bool) -> some View {
        YouGroup {
            Button { showHelp = true } label: { YouRow(title: Text("Ajuda"), short: short) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("voce.ajuda")
            Button { showPrivacy = true } label: { YouRow(title: Text("Privacidade"), last: true, short: short) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("voce.privacidade")
        }
    }

    /// A frase da privacidade (docs/copy/FRASE_PRIVACIDADE.md): a versão A sem conta, a B com a conta (as metas também no iCloud dela).
    private var footer: some View {
        VStack(spacing: 0) {
            Group {
                if model.account.isSignedIn {
                    Text("Suas metas ficam no seu iPhone e no seu iCloud. Nós não as recebemos.")
                } else {
                    Text("Suas metas ficam no seu iPhone. O app não as envia para lugar nenhum.")
                }
            }
            .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            Button { showCredits = true } label: {
                Text("Créditos das imagens").font(Typo.sans(12.5, .medium)).foregroundStyle(Palette.muted)
                    .underline(color: Palette.line)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("voce.creditos")
            Text("Versão \(AppVersion.text)").font(Typo.sans(12)).foregroundStyle(Palette.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 12)
    }
}

/// Um grupo de linhas, com o nome em cima.
struct YouGroup<Rows: View>: View {
    var title: LocalizedStringKey? = nil
    @ViewBuilder let rows: () -> Rows

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let title {
                Text(title).capsLabel(11, color: Palette.muted, tracking: 0.12).padding(.horizontal, 4)
                    .accessibilityAddTraits(.isHeader)
            }
            VStack(spacing: 0) { rows() }
                .padding(.horizontal, 16)
                .card(16)
        }
    }
}

/// Uma linha: o nome, o estado de agora e a seta.
struct YouRow: View {
    let title: Text
    var value: String? = nil
    /// O ponto verde ao lado do estado.
    var isOn = false
    var last = false
    var short = false

    var body: some View {
        HStack(spacing: 8) {
            title.font(Typo.sans(15)).foregroundStyle(Palette.ink).lineLimit(1)
            Spacer(minLength: 10)
            if isOn { Circle().fill(Palette.accent).frame(width: 7, height: 7).accessibilityHidden(true) }
            if let value {
                Text(verbatim: value).font(Typo.sans(14)).foregroundStyle(Palette.muted)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Image(systemName: "chevron.right").font(.system(size: 12, weight: .light)).foregroundStyle(Palette.handle)
        }
        .frame(minHeight: short ? 46 : 52)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) {
            if !last { Rectangle().fill(Palette.line).frame(height: 1) }
        }
    }
}

/// "Fotos dos murais": só as dela ou as dela e as do Lumea (itens 44 e 71). Mudar para "Só as minhas" refaz os que já existem.
private struct BoardPhotosChoice: ViewModifier {
    @Environment(AppModel.self) private var model
    @Binding var isPresented: Bool
    @Binding var noPhotosYet: Bool
    let onImport: () -> Void
    let onOrganize: () -> Void

    func body(content: Content) -> some View {
        content
            .confirmationDialog(Text("Fotos dos murais"), isPresented: $isPresented, titleVisibility: .visible) {
                Button("Só as minhas fotos") {
                    guard !model.setBoardPhotos(.onlyMine), !model.isDemo else { return }
                    // Uma tela de cada vez: o aviso só abre depois de a escolha fechar (as do sistema não avisam quando fecham).
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { noPhotosYet = true }
                }
                Button("As minhas e as do \(AppIdentity.name)") { model.setBoardPhotos(.mixed) }
                Button("Cancelar", role: .cancel) {} // botoes.py: o cancelar do sistema só fecha a escolha
            } message: {
                Text("Com “Só as minhas fotos”, os murais que já existem também mudam.")
            }
            .alert(OwnPhotosBlockerText.text(model.ownPhotosBlocker ?? .noPhotos), isPresented: $noPhotosYet) {
                if model.hasPhotosWithoutArea {
                    Button("Organizar fotos") {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onOrganize() }
                    }
                }
                Button("Importar um álbum") {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { onImport() }
                }
                Button("Agora não", role: .cancel) {} // botoes.py: só fecha o aviso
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
    static let round = "rodada 10"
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
            // Em Você, com a explicação embaixo: rola na tela baixa ou com a letra grande.
            if showsClose {
                ScrollView(showsIndicators: false) { widgets(day).padding(.top, 50).padding(.bottom, 24) }
                HStack {
                    Spacer()
                    GlassCircleButton(systemImage: "xmark", label: "Fechar") { dismiss() }
                }
                .padding(.horizontal, 18)
            } else {
                widgets(day).padding(.top, 26)
            }
        }
    }

    private func widgets(_ day: WidgetDay) -> some View {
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

            if showsClose {
                howTo.padding(.top, 26)
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(62), spacing: 0), count: 4), spacing: 26) {
                    ForEach(["stone", "rose", "mist", "olive", "sage", "linen", "dawn", "lake"], id: \.self) { key in
                        DemoPicture(key: key).frame(width: 62, height: 62)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 34)
                .accessibilityHidden(true)
            }
            Spacer(minLength: 0)
        }
        .redacted(reason: hidden ? .privacy : [])
        .padding(.horizontal, 22)
    }

    /// Onde fica no iPhone. Nomes dos botões conferidos em 28/12/2026 no site da Apple (support.apple.com/pt-br/102638 e o
    /// Manual do iPhone, "Adicione, edite e remova widgets").
    private var howTo: some View {
        VStack(alignment: .leading, spacing: 14) {
            step(Text("Na tela de início"),
                 Text("Segure um espaço vazio até os apps tremerem. No alto, toque em Editar e em “Adicionar Widget”. Procure \(AppIdentity.name)."))
            step(Text("Na tela de bloqueio"),
                 Text("Segure a tela de bloqueio, toque em “Personalizar” e no espaço embaixo da hora."))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func step(_ title: Text, _ line: Text) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            title.font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.ink)
            line.font(Typo.sans(13.5)).foregroundStyle(Palette.muted).lineSpacing(2)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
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
        let goal = model.focusGoal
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
