import SwiftUI
import PhotosUI
import LumeaCore

// Rodada 7b (decisão 49): o onboarding novo, 16 telas e 3 condicionais.
// A ordem, as condicionais, o voltar, retomar e o que é salvo ficam no Core (OnboardingPath, OnboardingProgress).
// Os textos ficam todos em `OnboardingCopy`, para trocar num lugar só quando o Redator entregar.

/// O fluxo inteiro. Cada toque grava as respostas e a tela (`AppModel.saveOnboarding`).
/// Modo ensaio ("Ver o onboarding de novo (teste)"): as telas olham isto para não gravar, não criar, não
/// pedir permissão de verdade e não comprar.
private struct OnboardingRehearsalKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var onboardingRehearsal: Bool {
        get { self[OnboardingRehearsalKey.self] }
        set { self[OnboardingRehearsalKey.self] = newValue }
    }
}

struct OnboardingFlow: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var progress: OnboardingProgress
    @State private var forward = true
    /// Modo ensaio: fecha e volta para Você (no fim ou no X).
    private let onExit: (() -> Void)?

    init(progress: OnboardingProgress, onExit: (() -> Void)? = nil) {
        _progress = State(initialValue: progress)
        self.onExit = onExit
    }

    var body: some View {
        let screen = progress.current
        ZStack(alignment: .top) {
            Palette.background.ignoresSafeArea()
            content(screen)
                .id(screen)
                .transition(screenTransition)
            topBar(screen)
        }
        .environment(\.onboardingRehearsal, progress.rehearsal)
        .keyboardOKBar()
        .animation(.easeInOut(duration: reduceMotion ? 0.2 : 0.3), value: screen)
        .onChange(of: progress) { _, new in model.saveOnboarding(new) }
    }

    /// Reduzir Movimento: só esmaece. Sem ele, a tela nova entra pelo lado.
    private var screenTransition: AnyTransition {
        if reduceMotion { return .opacity }
        return .asymmetric(insertion: .move(edge: forward ? .trailing : .leading).combined(with: .opacity),
                           removal: .opacity)
    }

    /// Voltar e a barra de progresso. A barra some nas telas cheias; o voltar some onde não volta.
    @ViewBuilder
    private func topBar(_ screen: OnboardingScreen) -> some View {
        let canGoBack = OnboardingPath.canGoBack(screen)
        let position = OnboardingPath.progressPosition(screen)
        if canGoBack || position != nil || progress.rehearsal {
            HStack(spacing: 14) {
                if canGoBack {
                    GlassCircleButton(systemImage: "chevron.left", label: "Voltar", size: 36, action: back)
                        .accessibilityIdentifier("onboarding.voltar")
                } else {
                    Color.clear.frame(width: 36, height: 36)
                }
                if let position {
                    StepsBar(done: position, total: OnboardingPath.progressTotal)
                } else {
                    Spacer()
                }
                if progress.rehearsal {
                    // O ensaio sai a qualquer momento, sem gravar nada.
                    GlassCircleButton(systemImage: "xmark", label: "Fechar", size: 36) { onExit?() }
                        .accessibilityIdentifier("onboarding.fechar-ensaio")
                } else {
                    Color.clear.frame(width: 36, height: 36)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
    }

    @ViewBuilder
    private func content(_ screen: OnboardingScreen) -> some View {
        switch screen {
        case .welcome: WelcomeScreen(onStart: advance, onRestored: restored)
        case .areas: AreasScreen(answers: $progress.answers, onContinue: advance)
        case .faith: FaithScreen(answers: $progress.answers, onContinue: advance)
        case .dream: DreamScreen(answers: $progress.answers, onContinue: advance)
        case .today: ObstaclesScreen(answers: $progress.answers, onContinue: advance)
        case .breath: BreathScreen(answers: progress.answers, onDone: advance)
        case .tried: TriedScreen(answers: $progress.answers, onContinue: advance)
        case .whyNot: WhyNotScreen(answers: progress.answers, onContinue: advance)
        case .photos: OnboardingPhotosScreen(answers: $progress.answers, onContinue: advance)
        case .building: BuildingScreen(answers: $progress.answers, onDone: advance)
        case .demo: LockDemoScreen(answers: progress.answers, onContinue: advance)
        case .firstStep: FirstStepScreen(answers: progress.answers, onContinue: advance)
        case .moreDreams: MoreDreamsScreen(answers: $progress.answers, onContinue: advance)
        case .commitment: CommitmentScreen(answers: $progress.answers, onContinue: advance)
        case .result: ResultScreen(answers: progress.answers, onContinue: advance)
        case .offer:
            // Decisão 29: fechar (X) e "Continuar com o grátis" seguem em frente. Só a compra leva ao parabéns.
            PaywallScreen(onClose: advance, onFree: advance, onStartTrial: purchased, onRestored: advance,
                          boards: model.onboardingBoards(progress.answers), rehearsal: progress.rehearsal)
        case .congrats: CongratsScreen(onContinue: advance)
        case .nextSteps: NextStepsScreen(answers: $progress.answers, onFinish: advance)
        }
    }

    private func advance() {
        forward = true
        guard !progress.advance(isSubscriber: model.isSubscriber) else { return }
        if progress.rehearsal { onExit?() } else { model.finishOnboarding() }
    }

    private func back() {
        forward = false
        progress.goBack(isSubscriber: model.isSubscriber)
    }

    private func restored() {
        forward = true
        progress.restoredSubscription()
    }

    private func purchased() {
        progress.answers.purchased = true
        advance()
    }
}

/// As respostas das fotos das telas (modo de demonstração): o sonho do Japão, 3 áreas e os murais de exemplo.
enum OnboardingDemo {
    static func progress(at screen: OnboardingScreen) -> OnboardingProgress {
        var answers = OnboardingAnswers(
            areas: [.finances, .healthAndBody, .spirituality],
            dream: String(localized: "Viajar para o Japão em outubro de 2027, com a viagem já paga."),
            obstacles: [.time, .forget], tried: [.lists, .planner], boardsReady: true, moreAreas: [.travel],
            committed: true)
        answers.faithImages = screen == .faith ? nil : false
        answers.purchased = screen == .congrats || screen == .nextSteps
        return OnboardingProgress(answers: answers, current: screen)
    }
}

// MARK: - Textos

/// Todos os textos do onboarding novo, do Redator (`docs/copy/ONBOARDING_NOVO.md`, 21/12/2026).
/// Para trocar um texto: aqui e em `App/scripts/traducoes.py`.
enum OnboardingCopy {
    // 1 · Boas-vindas
    static let welcomeTitle: LocalizedStringKey = "Atinja seus objetivos e seus sonhos"
    static let welcomeSubtitle: LocalizedStringKey = "Seu plano cria um vision board novo todo dia."
    static let start: LocalizedStringKey = "Começar"
    static let haveAccount: LocalizedStringKey = "Já tenho conta"
    static let checking: LocalizedStringKey = "Verificando sua assinatura…"
    static let noSubscription: LocalizedStringKey = "Não encontramos uma assinatura. Você pode começar do zero."

    // 2 · Áreas
    static let areasTitle: LocalizedStringKey = "Escolha o que você quer transformar este ano"
    // Decisão 50 (item 68): sem teto de áreas; o aviso de máximo saiu.
    static let areasSubtitle: LocalizedStringKey = "Escolha uma ou mais. A primeira é o seu foco agora."

    // 2b · Fé
    static let faithTitle: LocalizedStringKey = "Imagens de fé nos seus murais"
    static let faithSubtitle: LocalizedStringKey = "Você escolheu Espiritualidade. Diga como prefere seus murais."
    static let faithYes: LocalizedStringKey = "Incluir imagens de fé"
    static let faithNo: LocalizedStringKey = "Só paz, natureza e gratidão"
    static let faithLater: LocalizedStringKey = "Dá para mudar depois em Você."

    // 3 · Sonho
    static func dreamTitle(_ area: String) -> LocalizedStringKey { "Seu maior sonho em \(area)" }
    // Item 63: as ideias ligam e desligam, várias de uma vez.
    static let dreamSubtitle: LocalizedStringKey = "Toque numa ideia ou escreva com suas palavras."
    /// Item 63 (R21): embaixo das fichas, que elas se somam.
    static let ideasAdd: LocalizedStringKey = "Toque em quantas quiser. Elas entram no seu texto."
    static let dreamField: LocalizedStringKey = "Escreva aqui"
    static let chooseLater: LocalizedStringKey = "Escolho depois"

    // 4 · Hoje
    static let todayTitle: LocalizedStringKey = "O que mais pesa hoje"
    static let todaySubtitle: LocalizedStringKey = "Marque tudo o que for verdade para você."
    static func obstacle(_ o: OnboardingObstacle) -> String {
        switch o {
        case .time: String(localized: "Falta de tempo")
        case .forget: String(localized: "Esqueço no meio do caminho")
        case .motivation: String(localized: "Perco a motivação")
        case .whereToStart: String(localized: "Não sei por onde começar")
        case .other: String(localized: "Outro")
        }
    }
    static let otherField: LocalizedStringKey = "Conte com suas palavras (opcional)"

    // 5 · Respiro (sem número, sem estatística)
    static let breath: LocalizedStringKey = "Escrever o que você quer já é começar."
    static let breathNoDream: LocalizedStringKey = "Cada passo pequeno conta."

    // 6 · Já tentou
    static let triedTitle: LocalizedStringKey = "O que você já usou"
    static let triedSubtitle: LocalizedStringKey = "Marque o que já fez. Não há certo nem errado."
    static func tried(_ t: OnboardingTried) -> String {
        switch t {
        // Item 66: o que a pessoa usa de verdade para metas (o "Pinterest" saiu).
        case .lists: String(localized: "Listas de tarefas")
        case .goalApps: String(localized: "Apps de metas")
        case .planner: String(localized: "Agenda ou planner")
        case .journal: String(localized: "Caderno ou diário")
        case .paperBoard: String(localized: "Mural de papel")
        case .reminders: String(localized: "Alarmes e lembretes")
        case .nothing: String(localized: "Nada ainda")
        }
    }

    // 6b · Por que não deu: só o texto da primeira resposta marcada
    static func whyNotTitle(_ t: OnboardingTried) -> LocalizedStringKey {
        switch t {
        case .lists: "Um passo de cada vez"
        case .goalApps: "Metas com imagem e frase"
        case .paperBoard: "Seu mural, sempre à mão"
        case .planner: "Seus planos à vista"
        case .journal: "Do caderno para o dia a dia"
        case .reminders: "Lembrete com um porquê"
        case .nothing: "Suas imagens, ligadas às metas"
        }
    }
    static func whyNot(_ t: OnboardingTried) -> LocalizedStringKey {
        switch t {
        case .lists: "No \(AppIdentity.name), cada meta vira passos pequenos, e o de hoje aparece primeiro."
        case .goalApps: "Aqui cada meta tem fotos e frases suas, que mudam todo dia e lembram do seu porquê."
        case .paperBoard: "Seu mural passa a ficar no iPhone e muda sozinho na tela de bloqueio."
        case .planner: "No \(AppIdentity.name), o passo de hoje aparece na tela de bloqueio e nos widgets, sem abrir a agenda."
        case .journal: "Você escreve o sonho uma vez, e ele vira passos pequenos e um mural que você vê todo dia."
        case .reminders: "Além do lembrete, você vê as fotos e a frase do seu sonho, para lembrar por que começou."
        case .nothing: "No \(AppIdentity.name), suas fotos viram murais ligados às suas metas e aparecem todo dia."
        }
    }

    // 7 · Suas fotos (itens 64 e 65: para que servem, e o álbum inteiro em primeiro)
    static let photosTitle: LocalizedStringKey = "Traga as fotos dos seus sonhos"
    static let photosSubtitle: LocalizedStringKey =
        "Elas viram os murais da sua tela de bloqueio, que mudam todo dia para você lembrar do que quer. As fotos ficam só no seu iPhone."
    static let chooseAlbum: LocalizedStringKey = "Escolher um álbum"
    static let chooseAlbumLine: LocalizedStringKey = "Se você já separou um álbum de sonhos, ele entra inteiro."
    static let chooseOneByOne: LocalizedStringKey = "Escolher fotos uma a uma"
    static let chooseOneByOneLine: LocalizedStringKey = "Até 9 fotos."
    static let otherAlbum: LocalizedStringKey = "Escolher outro álbum"
    static func photosChosen(_ photoCount: Int, _ photoMax: Int) -> LocalizedStringKey {
        "\(photoCount) de \(photoMax) escolhidas"
    }
    static func albumChosen(_ photoCount: Int, _ album: String, _ area: String) -> LocalizedStringKey {
        "\(photoCount) fotos do álbum \(album). As de \(area) entram no seu primeiro mural."
    }
    static func albumChosenOne(_ album: String) -> LocalizedStringKey {
        "1 foto do álbum \(album). Ela entra no seu primeiro mural."
    }
    /// Limitado ou Negado: o caminho 2 continua aberto (R21).
    static let noWholeAlbum: LocalizedStringKey = "Sem acesso ao álbum inteiro. Você ainda pode escolher as fotos uma a uma."
    static var packPhotos: LocalizedStringKey { "Usamos as fotos do \(AppIdentity.name) por enquanto." }

    // 8 · Montando
    static let building: LocalizedStringKey = "Montando seu primeiro mural"
    static let buildingLine: LocalizedStringKey = "Juntando suas fotos e uma frase para você."
    static let almostReady: LocalizedStringKey = "Quase pronto."

    // 9 · Demonstração
    static let demoTitle: LocalizedStringKey = "Seu mural na tela de bloqueio"
    static let demoStart: LocalizedStringKey = "Toque no mural para ver."
    static func demoTip(_ index: Int) -> LocalizedStringKey {
        switch index {
        case 0: "Este é o seu mural, com as suas fotos."
        case 1: "Esta é a sua frase de hoje."
        default: "Todo dia ele muda sozinho."
        }
    }
    static func demoCount(_ tipNumber: Int, _ tipTotal: Int) -> LocalizedStringKey { "\(tipNumber) de \(tipTotal)" }
    static let demoLabel: LocalizedStringKey = "Mural de exemplo com as suas fotos e a frase de hoje."

    // 10 · Primeiro passo
    static let firstStepTitle: LocalizedStringKey = "Seu primeiro passo"
    static func firstStepSubtitle(_ dream: String) -> LocalizedStringKey { "Para \(dream), comece por aqui." }
    static let firstStepLabel: LocalizedStringKey = "Primeiro passo"
    static let habitLabel: LocalizedStringKey = "Hábito"
    static let looksGood: LocalizedStringKey = "Fica assim"
    static let edit: LocalizedStringKey = "Editar"

    // 11 · Mais sonhos
    static let moreTitle: LocalizedStringKey = "Some outras áreas ao seu ano"
    // A linha "Cada área ganha murais e passos." ficou fora: as áreas do 11 ganham murais (Meu ano), mas não
    // ganham meta nem passos (relato da 7b).
    static let onlyThese: LocalizedStringKey = "Por enquanto, só essas"

    // 12 · Compromisso
    static let commitTitle: LocalizedStringKey = "Um compromisso leve com você"
    static let commitSubtitle: LocalizedStringKey = "Dar um passo pequeno por vez, nos dias em que puder."
    static let commitHold: LocalizedStringKey = "Toque e segure o círculo"
    static let commitKeepHolding: LocalizedStringKey = "Continue segurando até o círculo fechar."
    static let commitHolding: LocalizedStringKey = "Segure…"
    static let commitDone: LocalizedStringKey = "Combinado."
    static let commitNo: LocalizedStringKey = "Agora não"
    static let commitHint: LocalizedStringKey = "Toque duas vezes e segure para se comprometer."

    // 13 · Resultado
    static let resultTitle: LocalizedStringKey = "Seu ano, até aqui"
    static let resultAreas: LocalizedStringKey = "Áreas"
    static let resultDream: LocalizedStringKey = "Seu sonho"
    static let resultStep: LocalizedStringKey = "Seu primeiro passo"
    static func resultBoards(_ boardCount: Int) -> LocalizedStringKey { "Murais prontos: \(boardCount)" }
    static let resultLine: LocalizedStringKey = "Tudo isso fica salvo, e dá para mudar quando quiser."

    // 15 · Parabéns
    static let congratsTitle: LocalizedStringKey = "Tudo liberado"
    static let congratsThanks: LocalizedStringKey = "Obrigado por estar aqui."
    static let congratsTrial: LocalizedStringKey = "Seu teste grátis de 7 dias começou."

    // 16 · O que vem a seguir
    static let nextTitle: LocalizedStringKey = "O que vem a seguir"
    static let nextSubtitle: LocalizedStringKey = "Dois passos rápidos. Dá para fazer depois."
    static let reminderStep: LocalizedStringKey = "Lembrete"
    static let reminderDetail: LocalizedStringKey = "Um aviso por dia com o passo de hoje."
    static let lockStep: LocalizedStringKey = "Tela de bloqueio"
    static let lockDetail: LocalizedStringKey = "Seus murais trocando sozinhos."
    static let doLater: LocalizedStringKey = "Fazer depois"
    static let reminderDone: LocalizedStringKey = "Lembrete pronto."
    // Item 70 (R22.5, seção 7): o álbum Lumea. Nenhum texto diz o que tocar no aviso do iPhone.
    static var albumWhy: Text {
        Text("O álbum \(AppIdentity.name) guarda seus murais no Fotos, para a tela de bloqueio trocá-los sozinha.")
    }
    static func lockAlbumDone(_ boardCount: Int) -> LocalizedStringKey {
        boardCount == 1 ? "Álbum \(AppIdentity.name) criado no Fotos, com 1 mural."
            : "Álbum \(AppIdentity.name) criado no Fotos, com \(boardCount) murais."
    }
    static let albumFailed: LocalizedStringKey = "Não foi possível criar o álbum agora."
    static var noFullAccess: LocalizedStringKey {
        "Sem acesso a todas as fotos, não dá para criar o álbum \(AppIdentity.name). Você pode salvar os murais no Fotos e escolhê-los à mão."
    }
    static let saveBoards: LocalizedStringKey = "Salvar os murais no Fotos"
    static func boardsSaved(_ boardCount: Int) -> LocalizedStringKey {
        boardCount == 1 ? "1 mural salvo no Fotos." : "\(boardCount) murais salvos no Fotos."
    }
    static let refused: LocalizedStringKey = "Sem problema. Dá para ligar depois em Você."
    // "Tudo pronto. Abra seus murais." e "Ver meus murais" ficaram fora: o pedido manda abrir na aba Metas
    // (item 60). Até o Gerente decidir, o botão final é o do Programador.
    static let goToGoals: LocalizedStringKey = "Ir para minhas metas"
}

// MARK: - 1 · Boas-vindas

struct WelcomeScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.onboardingRehearsal) private var rehearsal
    let onStart: () -> Void
    /// "Já tenho conta" achou a assinatura: vai direto para o fim.
    let onRestored: () -> Void
    @State private var restoring = false
    @State private var notFound = false

    /// "Já tenho conta": a Apple devolve as compras desta conta. Com a assinatura, pula para o fim.
    private func restore() {
        guard !restoring, !model.isDemo else { return }
        restoring = true
        notFound = false
        if rehearsal {
            // Ensaio: mostra as duas linhas, sem falar com a App Store.
            Task {
                try? await Task.sleep(nanoseconds: 1_200_000_000)
                restoring = false
                notFound = true
            }
            return
        }
        Task {
            await model.subscriptions.restore()
            restoring = false
            if model.plan == .paid { onRestored() } else { notFound = true }
        }
    }

    var body: some View {
        ZStack {
            DemoPicture(key: "dawn").ignoresSafeArea()
            LinearGradient(stops: [
                .init(color: Palette.background.opacity(0), location: 0.35),
                .init(color: Palette.background.opacity(0.92), location: 0.62),
                .init(color: Palette.background, location: 0.74),
            ], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            GeometryReader { geo in
                VStack(spacing: 14) {
                    Text(verbatim: AppIdentity.name.uppercased())
                        .font(Typo.sans(12, .semibold))
                        .tracking(3.6)
                        .foregroundStyle(Palette.accent)
                    ScreenHeading(title: OnboardingCopy.welcomeTitle, subtitle: OnboardingCopy.welcomeSubtitle,
                                  size: 34, alignment: .center)
                }
                .padding(.horizontal, 28)
                .padding(.top, geo.size.height < 700 ? geo.size.height * 0.5 : geo.size.height * 470 / 844)
                .frame(maxWidth: .infinity)
            }
            .ignoresSafeArea()
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                VStack(spacing: 6) {
                    WideButton(title: OnboardingCopy.start, action: onStart)
                    if restoring || notFound {
                        Group {
                            if restoring { Text(OnboardingCopy.checking) } else { Text(OnboardingCopy.noSubscription) }
                        }
                        .font(Typo.sans(12)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center).frame(maxWidth: .infinity)
                    }
                    TextLink(title: OnboardingCopy.haveAccount, action: restore)
                        .disabled(restoring)
                        .opacity(restoring ? 0.6 : 1)
                        .accessibilityIdentifier("boasvindas.restaurar")
                }
                .padding(.horizontal, Metrics.screenPadding)
                .padding(.bottom, Metrics.bottomExtra)
            }
        }
    }
}

// MARK: - 2 · Áreas

struct AreasScreen: View {
    @Environment(AppModel.self) private var model
    @Binding var answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: OnboardingCopy.areasTitle, subtitle: OnboardingCopy.areasSubtitle)
            FlowLayout(spacing: 10) {
                ForEach(LifeArea.allCases, id: \.self) { area in
                    let on = answers.areas.contains(area)
                    Button {
                        answers.toggleArea(area)
                    } label: {
                        Chip(title: model.areaName(area), isOn: on)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.top, 26)
        } bottom: {
            ContinueButton(enabled: OnboardingPath.canContinue(.areas, answers), action: onContinue)
        }
    }
}

/// "Continuar" que só acende com uma resposta.
struct ContinueButton: View {
    var title: LocalizedStringKey = "Continuar"
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        WideButton(title: title, action: action)
            .disabled(!enabled)
            .opacity(enabled ? 1 : 0.5)
    }
}

// MARK: - 2b · Fé

struct FaithScreen: View {
    @Binding var answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        OnboardingPage {
            ScreenHeading(title: OnboardingCopy.faithTitle, subtitle: OnboardingCopy.faithSubtitle)
            VStack(spacing: 12) {
                option(OnboardingCopy.faithYes, value: true)
                option(OnboardingCopy.faithNo, value: false)
            }
            .padding(.top, 26)
            Text(OnboardingCopy.faithLater)
                .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                .padding(.top, 12)
        } bottom: {
            ContinueButton(enabled: OnboardingPath.canContinue(.faith, answers), action: onContinue)
        }
    }

    private func option(_ title: LocalizedStringKey, value: Bool) -> some View {
        let selected = answers.faithImages == value
        return Button {
            answers.faithImages = value
        } label: {
            HStack(spacing: 14) {
                Image(systemName: selected ? "largecircle.fill.circle" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(selected ? Palette.accent : Palette.circleOff)
                Text(title).font(Typo.sans(16, .medium)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(16)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(selected ? Palette.accent : Palette.line, lineWidth: selected ? 2 : 1.5))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

// MARK: - 3 · Sonho

struct DreamScreen: View {
    @Environment(AppModel.self) private var model
    @Binding var answers: OnboardingAnswers
    let onContinue: () -> Void
    @State private var draft = ""
    @FocusState private var focused: Bool

    var body: some View {
        let area = answers.mainArea ?? .finances
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: OnboardingCopy.dreamTitle(model.areaName(area)), subtitle: OnboardingCopy.dreamSubtitle)
            VStack(alignment: .leading, spacing: 16) {
                TextField(OnboardingCopy.dreamField, text: $draft, axis: .vertical)
                    .font(Typo.sans(16))
                    .foregroundStyle(Palette.ink)
                    .lineSpacing(5)
                    .lineLimit(3...6)
                    .focused($focused)
                    .returnClosesKeyboard($draft)
                    .padding(16)
                    .frame(minHeight: 120, alignment: .topLeading)
                    .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Palette.accent, lineWidth: 1.5))
                    .accessibilityLabel(Text("Seu sonho"))
                Text("Ideias para tocar").capsLabel(12.5, color: Palette.muted)
                FlowLayout(spacing: 8) {
                    ForEach(DreamIdeas.ideas(for: area), id: \.self) { idea in
                        // Item 63: cada ideia liga e desliga; as ligadas entram no texto, sem apagar o dela.
                        let on = DreamIdeaText.contains(L(idea), in: draft)
                        Button {
                            draft = DreamIdeaText.toggle(L(idea), in: draft)
                        } label: {
                            Chip(title: L(idea), isOn: on)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityAddTraits(on ? .isSelected : [])
                    }
                }
                Text(OnboardingCopy.ideasAdd).font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 22)
        } bottom: {
            ContinueButton(enabled: !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) {
                answers.dream = draft
                onContinue()
            }
            TextLink(title: OnboardingCopy.chooseLater) {
                draft = ""
                answers.dream = nil
                onContinue()
            }
        }
        .onAppear { draft = answers.dream ?? "" }
        // Voltar no meio também guarda o que ela já escreveu.
        .onDisappear { if !draft.isEmpty { answers.dream = draft } }
    }
}

/// Ideias para tocar no passo do sonho. PROVISÓRIAS (o Redator revisa).
enum DreamIdeas {
    /// Chaves do catálogo de textos (traduzidas por `L`).
    static func ideas(for area: LifeArea) -> [String] {
        switch area {
        case .finances: ["Juntar minha reserva", "Quitar dívidas", "Viagem dos sonhos", "Primeiro imóvel"]
        case .healthAndBody: ["Ter mais energia", "Treinar com constância", "Dormir melhor", "Comer bem"]
        case .career: ["Uma nova função", "Mudar de área", "Abrir meu negócio"]
        case .love: ["Um amor tranquilo", "Mais tempo a dois", "Amor-próprio"]
        case .family: ["Mais tempo juntos", "Viajar em família", "Cuidar de quem amo"]
        case .spirituality: ["Meditar todo dia", "Mais paz", "Gratidão diária"]
        case .home: ["Minha casa própria", "Casa organizada", "Um cantinho meu"]
        case .travel: ["Conhecer outro país", "Uma viagem por ano", "Uma viagem só minha"]
        // Item 72 (PROVISÓRIO): o que é de estudo passou para Estudos.
        case .studies: ["Aprender um idioma", "Ler mais livros", "Terminar um curso", "Passar numa prova"]
        case .personalGrowth: ["Ter mais disciplina", "Cuidar da mente", "Um hábito novo"]
        case .leisure: ["Um hobby novo", "Mais tempo com amigos", "Mais natureza"]
        }
    }
}

// MARK: - 4 · Hoje e 6 · Já tentou

struct ObstaclesScreen: View {
    @Binding var answers: OnboardingAnswers
    let onContinue: () -> Void
    /// O "Outro" fica aqui enquanto ela escreve, e vai para as respostas ao seguir ou sair (não a cada tecla).
    @State private var otherDraft = ""

    var body: some View {
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: OnboardingCopy.todayTitle, subtitle: OnboardingCopy.todaySubtitle)
            VStack(spacing: 10) {
                ForEach(OnboardingObstacle.allCases, id: \.self) { item in
                    ChoiceRow(title: OnboardingCopy.obstacle(item), selected: answers.obstacles.contains(item)) {
                        answers.toggleObstacle(item)
                    }
                }
                if answers.obstacles.contains(.other) {
                    TextField(OnboardingCopy.otherField, text: $otherDraft, axis: .vertical)
                        .font(Typo.sans(15))
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1...3)
                        .returnClosesKeyboard($otherDraft)
                        .padding(14)
                        .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.line, lineWidth: 1.5))
                }
            }
            .padding(.top, 24)
        } bottom: {
            ContinueButton(enabled: OnboardingPath.canContinue(.today, answers)) {
                keepOther()
                onContinue()
            }
        }
        .onAppear { otherDraft = answers.obstacleOther ?? "" }
        .onDisappear(perform: keepOther)
    }

    private func keepOther() {
        let text = otherDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard answers.obstacles.contains(.other) else { otherDraft = ""; return }
        if answers.obstacleOther != (text.isEmpty ? nil : text) { answers.obstacleOther = text.isEmpty ? nil : text }
    }
}

struct TriedScreen: View {
    @Binding var answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: OnboardingCopy.triedTitle, subtitle: OnboardingCopy.triedSubtitle)
            VStack(spacing: 10) {
                ForEach(OnboardingTried.allCases, id: \.self) { item in
                    ChoiceRow(title: OnboardingCopy.tried(item), selected: answers.tried.contains(item)) {
                        answers.toggleTried(item)
                    }
                }
            }
            .padding(.top, 24)
        } bottom: {
            ContinueButton(enabled: OnboardingPath.canContinue(.tried, answers), action: onContinue)
        }
    }
}

/// Uma linha de escolha múltipla (quadradinho com marca).
struct ChoiceRow: View {
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: selected ? "checkmark.square.fill" : "square")
                    .font(.system(size: 20))
                    .foregroundStyle(selected ? Palette.accent : Palette.circleOff)
                Text(verbatim: title).font(Typo.sans(16, .medium)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(selected ? Palette.accent : Palette.line, lineWidth: selected ? 2 : 1.5))
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

// MARK: - 5 · Respiro

/// Entra, fica ~2,5 s e some sozinho. Com o VoiceOver ligado, fica mais tempo para dar tempo de ouvir.
/// Fala só do que ela acabou de fazer: escreveu o sonho, ou deixou para depois.
struct BreathScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let answers: OnboardingAnswers
    let onDone: () -> Void
    @State private var shown = false

    var body: some View {
        VStack {
            Spacer()
            Group {
                if answers.dreamText != nil { Text(OnboardingCopy.breath) } else { Text(OnboardingCopy.breathNoDream) }
            }
            .font(Typo.serif(28))
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .lineSpacing(4)
            .opacity(shown ? 1 : 0)
            .offset(y: shown || reduceMotion ? 0 : 8)
            Spacer()
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity)
        .task {
            withAnimation(.easeOut(duration: 0.5)) { shown = true }
            guard !model.isDemo else { return } // a foto da tela fica parada
            let total = UIAccessibility.isVoiceOverRunning ? 6.0 : OnboardingPath.breathSeconds
            try? await Task.sleep(nanoseconds: UInt64((total - 0.5) * 1_000_000_000))
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: 0.4)) { shown = false }
            try? await Task.sleep(nanoseconds: 450_000_000)
            guard !Task.isCancelled else { return }
            onDone()
        }
    }
}

// MARK: - 6b · Por que não deu

/// Só o texto da primeira resposta marcada, na ordem das fichas. Diz o que o Lumea faz, não o que falhou.
struct WhyNotScreen: View {
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        let item = answers.whyNotAnswer ?? .lists
        OnboardingPage {
            Spacer(minLength: 30)
            VStack(alignment: .leading, spacing: 12) {
                ScreenHeading(title: OnboardingCopy.whyNotTitle(item), subtitle: OnboardingCopy.whyNot(item))
            }
            .accessibilityElement(children: .combine)
        } bottom: {
            WideButton(title: "Continuar", action: onContinue)
        }
    }
}

// MARK: - 7 · Suas fotos

/// Itens 64 e 65 (decisão 50): para que servem as fotos e 2 caminhos, o álbum primeiro.
/// 1. "Escolher um álbum": pede o acesso às fotos na hora do toque, mostra os álbuns e traz o álbum inteiro para
///    Suas fotos, separado por área pelo motor da 7a (sem a conferência no meio), com o progresso.
/// 2. "Escolher fotos uma a uma": o seletor do iPhone (até 9), sem pedir acesso à galeria.
/// Escolher de novo troca as da vez anterior (`replaceOnboardingPhotos`) e não duplica as que já estavam no app.
/// Depois vem "Nos seus murais" (item 71). No ensaio nada é pedido nem copiado.
struct OnboardingPhotosScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.onboardingRehearsal) private var rehearsal
    @Environment(\.openURL) private var openURL
    @Binding var answers: OnboardingAnswers
    let onContinue: () -> Void
    @State private var picked: [PhotosPickerItem] = []
    @State private var working = false
    @State private var access: AlbumAccess = .notDetermined
    /// A lista de álbuns aberta (depois do acesso).
    @State private var albums: [DeviceAlbum]?
    @State private var importing: (done: Int, total: Int)?

    /// O nome do álbum de exemplo do ensaio (R21: "Exemplo").
    private static var rehearsalAlbum: String { String(localized: "Exemplo") }

    var body: some View {
        let chosen = answers.photoIDs
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: OnboardingCopy.photosTitle, subtitle: OnboardingCopy.photosSubtitle)
            if let importing {
                let done = importing.done, total = importing.total
                VStack(spacing: 16) {
                    ProgressView(value: Double(done), total: Double(max(total, 1)))
                        .tint(Palette.accent)
                    Text("Trazendo as fotos… \(done) de \(total)")
                        .font(Typo.sans(14, .medium)).foregroundStyle(Palette.ink).monospacedDigit()
                }
                .padding(.top, 40)
                .accessibilityElement(children: .combine)
            } else if let albums {
                albumList(albums)
            } else if chosen.isEmpty {
                VStack(spacing: 12) {
                    Button { Task { await chooseAlbum() } } label: {
                        optionCard(icon: "rectangle.stack", title: OnboardingCopy.chooseAlbum,
                                   line: OnboardingCopy.chooseAlbumLine, main: true)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityIdentifier("fotos-onboarding.album")
                    singlesPicker {
                        optionCard(icon: "photo.on.rectangle.angled", title: OnboardingCopy.chooseOneByOne,
                                   line: OnboardingCopy.chooseOneByOneLine, main: false)
                    }
                    if access == .denied { deniedNote }
                }
                .padding(.top, 24)
                .disabled(working)
            } else {
                chosenView(chosen)
            }
        } bottom: {
            if importing != nil || albums != nil {
                EmptyView()
            } else if chosen.isEmpty {
                TextLink(title: OnboardingCopy.chooseLater, action: onContinue)
                Text(OnboardingCopy.packPhotos)
                    .font(Typo.sans(12)).foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, -8)
            } else {
                WideButton(title: "Continuar") {
                    // A escolha vale já para os murais do "montando" (tela 8).
                    if !rehearsal { model.setBoardPhotos(currentChoice) }
                    onContinue()
                }
            }
        }
        .overlay {
            if working {
                ProgressView()
                    .controlSize(.large)
                    .padding(28)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
        }
        .onChange(of: picked) { _, items in
            guard !items.isEmpty else { return }
            picked = []
            chooseSingles(items)
        }
    }

    // MARK: Partes

    private func optionCard(icon: String, title: LocalizedStringKey, line: LocalizedStringKey, main: Bool) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 24)).foregroundStyle(Palette.accent)
                .frame(width: 34)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(Typo.sans(16, .semibold)).foregroundStyle(Palette.ink)
                Text(line).font(Typo.sans(13)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .light)).foregroundStyle(Palette.handle)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .stroke(main ? Palette.accent : Palette.line, lineWidth: main ? 2 : 1.5))
        .contentShape(Rectangle())
    }

    private func singlesPicker<L: View>(@ViewBuilder label: () -> L) -> some View {
        PhotosPicker(selection: $picked, maxSelectionCount: OnboardingAnswers.maxPhotos,
                     matching: .images, preferredItemEncoding: .compatible, label: label)
            .buttonStyle(PressStyle())
            .disabled(working)
            .accessibilityIdentifier("fotos-onboarding.uma-a-uma")
    }

    /// Sem acesso às fotos (textos do item 41): o caminho 2 continua ali em cima.
    private var deniedNote: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(OnboardingCopy.noWholeAlbum)
                .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            Button { openSettings() } label: {
                Text("Abrir Ajustes").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func albumList(_ albums: [DeviceAlbum]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if access == .limited {
                // Texto do item 41: com "Limitado", só o que o iPhone liberou.
                Text(OnboardingCopy.noWholeAlbum)
                    .font(Typo.sans(13)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                Button { openSettings() } label: {
                    Text("Abrir Ajustes").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
            if albums.isEmpty {
                Text("Nenhum álbum com fotos neste iPhone.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
            } else {
                VStack(spacing: 0) {
                    ForEach(albums) { album in
                        Button { Task { await importAlbum(album) } } label: {
                            AlbumRow(album: album, last: album.id == albums.last?.id)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 14)
                .card()
            }
            singlesPicker {
                Text(OnboardingCopy.chooseOneByOne).font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
            }
            TextLink(title: "Voltar") { self.albums = nil }
        }
        .padding(.top, 22)
    }

    private func chosenView(_ chosen: [UUID]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Group {
                if let album = answers.albumTitle {
                    let photoCount = chosen.count
                    Text(photoCount == 1 ? OnboardingCopy.albumChosenOne(album)
                         : OnboardingCopy.albumChosen(photoCount, album, model.areaName(answers.mainArea ?? .finances)))
                        .font(Typo.sans(14.5, .medium)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    let photoCount = chosen.count
                    Text(OnboardingCopy.photosChosen(photoCount, OnboardingAnswers.maxPhotos))
                        .capsLabel(12.5, color: Palette.muted)
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                ForEach(shown(chosen), id: \.self) { id in
                    Color.clear
                        .aspectRatio(1, contentMode: .fit)
                        .overlay {
                            if rehearsal {
                                // Ensaio: as fotos não são copiadas para o app; fica o lugar delas.
                                Palette.card.overlay {
                                    Image(systemName: "photo").font(.system(size: 20)).foregroundStyle(Palette.muted)
                                }
                            } else {
                                PhotoTile(photoID: PhotoSource.userPhotoID(id), size: CGSize(width: 110, height: 110))
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
            }
            HStack(spacing: 18) {
                Button { Task { await chooseAlbum() } } label: {
                    Text(OnboardingCopy.otherAlbum).font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                singlesPicker {
                    Text(OnboardingCopy.chooseOneByOne).font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
            }
            .disabled(working)
            BoardPhotosQuestion(choice: Binding(get: { currentChoice }, set: { answers.boardPhotos = $0 }), ownPhotos: ownPhotos)
                .padding(.top, 4)
            if access == .denied { deniedNote }
        }
        .padding(.top, 24)
    }

    /// Até 9 na grade, as da área principal primeiro (as que vão para o primeiro mural).
    private func shown(_ chosen: [UUID]) -> [UUID] {
        guard !rehearsal, let main = answers.mainArea else { return Array(chosen.prefix(9)) }
        let byID = Dictionary(model.snapshot.userPhotos.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        let first = chosen.filter { byID[$0]?.belongs(to: main) == true }
        return Array((first + chosen.filter { !first.contains($0) }).prefix(9))
    }

    /// As fotos dela com área (no ensaio, as de mentira).
    private var ownPhotos: Int {
        rehearsal ? answers.photoIDs.count : MyPhotosOnly.usable(model.snapshot.userPhotos).count
    }

    /// Guardada nas respostas: ir e voltar no onboarding não perde a escolha.
    private var currentChoice: BoardPhotoChoice { answers.boardPhotos ?? .suggested(ownPhotos: ownPhotos) }

    // MARK: Ações

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }

    /// Caminho 1: o acesso é pedido aqui, na hora do toque (uma permissão por tela).
    private func chooseAlbum() async {
        if rehearsal {
            // Ensaio: sem pedir acesso e sem copiar; simula um álbum de 120 fotos.
            answers.photoIDs = (0..<120).map { _ in UUID() }
            answers.albumTitle = Self.rehearsalAlbum
            return
        }
        var current = AlbumLibrary.access
        if current == .notDetermined { current = await AlbumLibrary.requestAccess() }
        access = current
        await model.refreshPermissions()
        guard current == .full || current == .limited else { return } // sem acesso: fica o caminho 2
        albums = AlbumLibrary.albums()
    }

    private func importAlbum(_ album: DeviceAlbum) async {
        guard importing == nil else { return }
        importing = (0, album.count)
        let previous = answers.photoIDs
        // As que já estavam no app (fora as da vez anterior, que saem) não entram de novo.
        let existing = model.snapshot.userPhotos.filter { !previous.contains($0.id) }
        let imported = await AlbumImporter.importNew(albumID: album.id, existing: existing,
                                                     examples: model.learnedExamples) { done, total in
            importing = (done, total)
        }
        importing = nil
        guard let imported else { return }
        model.replaceOnboardingPhotos(previous, with: imported.drafts)
        model.linkAlbum(imported.album)
        answers.photoIDs = imported.drafts.map(\.id)
        answers.albumTitle = imported.drafts.isEmpty ? nil : imported.album.title
        albums = nil
    }

    /// Caminho 2: o seletor do iPhone. Cada foto passa pelo motor do item 54.
    private func chooseSingles(_ items: [PhotosPickerItem]) {
        albums = nil
        if rehearsal {
            answers.photoIDs = items.map { _ in UUID() }
            answers.albumTitle = nil
            return
        }
        working = true
        let previous = answers.photoIDs
        let fromAlbum = answers.albumTitle != nil
        let known = Set(model.snapshot.userPhotos.filter { !previous.contains($0.id) }.compactMap(\.sourceHash))
        let examples = model.learnedExamples
        Task {
            let result = await AddPhotosFlow.prepare(items, known: known, examples: examples)
            model.replaceOnboardingPhotos(previous, with: result.drafts)
            // Trocou o álbum pelas uma a uma: o álbum deixa de ficar ligado (não traz as fotos de volta sozinho).
            if fromAlbum { model.unlinkAlbum() }
            answers.photoIDs = result.drafts.map(\.id)
            answers.albumTitle = nil
            working = false
        }
    }
}

// MARK: - 8 · Montando

/// O primeiro mural se juntando, quadro por quadro (~3 s). Tela cheia, sem botão e sem voltar.
struct BuildingScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.onboardingRehearsal) private var rehearsal
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var answers: OnboardingAnswers
    let onDone: () -> Void
    @State private var board: Board?
    @State private var revealed = 0
    @State private var almost = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Group {
                if let board {
                    AssemblingCollage(board: board, revealed: revealed)
                } else {
                    RoundedRectangle(cornerRadius: 18, style: .continuous).fill(Palette.card)
                }
            }
            .frame(width: 236, height: 300)
            .shadow(color: Palette.ink.opacity(0.16), radius: 16, x: 0, y: 10)
            .accessibilityHidden(true)
            VStack(spacing: 8) {
                Text(OnboardingCopy.building)
                    .font(Typo.serif(26))
                    .foregroundStyle(Palette.ink)
                Group {
                    if almost { Text(OnboardingCopy.almostReady) } else { Text(OnboardingCopy.buildingLine) }
                }
                .font(Typo.sans(15)).foregroundStyle(Palette.muted)
                .transition(.opacity)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 32)
            .accessibilityElement(children: .combine)
            Spacer()
        }
        .frame(maxWidth: .infinity)
        .task { await run() }
    }

    private func run() async {
        if rehearsal { model.rehearseOnboarding(&answers) } else { model.buildOnboarding(&answers) }
        board = model.onboardingBoards(answers).first
        let pieces = max(board?.photos.count ?? 1, 1)
        if reduceMotion {
            withAnimation(.easeInOut(duration: 0.6)) { revealed = pieces }
        } else {
            let each = OnboardingPath.buildingSeconds * 0.75 / Double(pieces)
            for i in 1...pieces {
                try? await Task.sleep(nanoseconds: UInt64(each * 1_000_000_000))
                guard !Task.isCancelled else { return }
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { revealed = i }
                if i == pieces / 2 + 1 { withAnimation(.easeInOut(duration: 0.3)) { almost = true } }
            }
        }
        guard !model.isDemo else { return } // a foto da tela fica parada
        if reduceMotion {
            try? await Task.sleep(nanoseconds: UInt64(OnboardingPath.buildingSeconds * 0.5 * 1_000_000_000))
            withAnimation(.easeInOut(duration: 0.3)) { almost = true }
        }
        let rest = reduceMotion ? OnboardingPath.buildingSeconds * 0.5 : OnboardingPath.buildingSeconds * 0.25
        try? await Task.sleep(nanoseconds: UInt64(rest * 1_000_000_000))
        guard !Task.isCancelled else { return }
        onDone()
    }
}

/// O mural com tampas sobre os quadros que ainda não apareceram.
struct AssemblingCollage: View {
    let board: Board
    let revealed: Int
    private let gap: CGFloat = 4

    var body: some View {
        GeometryReader { geo in
            let grid = Collage.cells(for: board.layout)
            let w = geo.size.width - gap * 2
            let h = geo.size.height - gap * 2
            let cw = (w - gap * CGFloat(grid.columns - 1)) / CGFloat(grid.columns)
            let ch = (h - gap * CGFloat(grid.rows - 1)) / CGFloat(grid.rows)
            ZStack(alignment: .topLeading) {
                Collage(board: board, gap: gap, cornerRadius: 18)
                ForEach(Array(grid.frames.enumerated()), id: \.offset) { index, f in
                    let width = cw * CGFloat(f.2) + gap * CGFloat(f.2 - 1)
                    let height = ch * CGFloat(f.3) + gap * CGFloat(f.3 - 1)
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Palette.card)
                        .frame(width: max(0, width), height: max(0, height))
                        .offset(x: gap + CGFloat(f.0) * (cw + gap), y: gap + CGFloat(f.1) * (ch + gap))
                        .opacity(index < revealed ? 0 : 1)
                        .scaleEffect(index < revealed ? 0.92 : 1)
                }
            }
        }
    }
}

// MARK: - 9 · Demonstração

/// A tela de bloqueio desenhada, com o mural e a frase dela. "Toque no mural para ver."; cada toque mostra
/// uma seta (1 de 3, 2 de 3, 3 de 3); na 3ª aparece "Continuar". Com letra muito grande, a explicação vira
/// um cartão embaixo do desenho.
struct LockDemoScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    /// -1: ainda não tocou. 0 a 2: a seta mostrada.
    @State private var tip = -1
    private let tipTotal = 3

    var body: some View {
        let board = model.onboardingBoards(answers).first
        let bigText = typeSize.isAccessibilitySize
        ZStack {
            Color(hex: 0x141E18).ignoresSafeArea()
            VStack(spacing: 16) {
                Text(OnboardingCopy.demoTitle)
                    .font(Typo.serif(24)).foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .padding(.top, 56)
                    .padding(.horizontal, 24)
                Button(action: next) {
                    mock(board: board, showsBubble: !bigText)
                }
                .buttonStyle(PressStyle())
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(OnboardingCopy.demoLabel))
                .accessibilityValue(tipValue)
                .accessibilityHint(tip < 0 ? Text(OnboardingCopy.demoStart) : Text(verbatim: ""))
                .accessibilityIdentifier("demonstracao.mural")
                if bigText && tip >= 0 {
                    tipCard.padding(.horizontal, 22)
                }
                if tip < 0 {
                    Text(OnboardingCopy.demoStart)
                        .font(Typo.sans(14)).foregroundStyle(.white.opacity(0.8))
                        .accessibilityHidden(true)
                }
                Spacer(minLength: 0)
                if tip >= tipTotal - 1 {
                    WideButton(title: "Continuar", action: onContinue)
                        .padding(.horizontal, Metrics.screenPadding)
                        .padding(.bottom, Metrics.bottomExtra)
                        .transition(.opacity)
                }
            }
        }
        .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.35, dampingFraction: 0.85), value: tip)
    }

    /// No VoiceOver: a seta de agora e "1 de 3".
    private var tipValue: Text {
        guard tip >= 0 else { return Text(verbatim: "") }
        return Text(OnboardingCopy.demoTip(tip)) + Text(verbatim: ", ") + Text(OnboardingCopy.demoCount(tip + 1, tipTotal))
    }

    private func next() {
        if tip + 1 < tipTotal { tip += 1 } else { onContinue() }
    }

    /// Onde a seta aponta: as fotos, a frase, a data (a troca do dia).
    private var target: CGFloat { [0.80, 0.52, 0.14][max(0, min(tip, 2))] }

    private func mock(board: Board?, showsBubble: Bool) -> some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .top) {
                if let board {
                    Collage(board: board, gap: 2, cornerRadius: 0, padding: 0, affirmation: board.affirmation,
                            affirmationSize: 15)
                } else {
                    DemoPicture(key: "sea")
                }
                VStack(spacing: 0) {
                    Text(verbatim: Formats.weekdayDayMonth(model.today, model.language))
                        .font(.system(size: 11, weight: .medium))
                    Text(verbatim: "7:42").font(.system(size: 50, weight: .light))
                }
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.3), radius: 5)
                .padding(.top, 26)
                if showsBubble && tip >= 0 {
                    bubble
                        .frame(width: w - 36)
                        .position(x: w / 2, y: h * target + 44)
                        .transition(.opacity)
                        .id(tip)
                }
            }
            .frame(width: w, height: h)
        }
        .frame(width: 236, height: 470)
        .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 34, style: .continuous).stroke(Color.white, lineWidth: 5))
        .shadow(color: .black.opacity(0.35), radius: 18, x: 0, y: 12)
    }

    /// A seta para cima e a explicação, com "1 de 3".
    private var bubble: some View {
        VStack(spacing: 0) {
            Image(systemName: "arrowtriangle.up.fill")
                .font(.system(size: 14))
                .foregroundStyle(Palette.card)
                .offset(y: 3)
            tipCard
        }
    }

    private var tipCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(OnboardingCopy.demoCount(max(tip, 0) + 1, tipTotal)).capsLabel(11, color: Palette.accent)
            Text(OnboardingCopy.demoTip(max(tip, 0)))
                .font(Typo.sans(14, .medium)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityHidden(true)
    }
}

// MARK: - 10 · Primeiro passo

/// O primeiro passo e o hábito da meta da área 1. "Fica assim" aceita; "Editar" troca os nomes.
struct FirstStepScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.onboardingRehearsal) private var rehearsal
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    @State private var editing = false
    @State private var step = ""
    @State private var habit = ""

    var body: some View {
        let goal = model.onboardingGoal(answers)
        let firstStep = goal?.plan.oneTimeActions.first
        let firstHabit = goal?.plan.recurringActions.first
        let dream = answers.dreamText ?? goal?.text ?? ""
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: OnboardingCopy.firstStepTitle, subtitle: OnboardingCopy.firstStepSubtitle(dream))
            VStack(alignment: .leading, spacing: 12) {
                if firstStep != nil {
                    stepCard(label: OnboardingCopy.firstStepLabel, detail: nil, text: $step)
                }
                if let firstHabit {
                    stepCard(label: OnboardingCopy.habitLabel, detail: FrequencyText.header(firstHabit.frequency), text: $habit)
                }
            }
            .padding(.top, 22)
        } bottom: {
            WideButton(title: OnboardingCopy.looksGood) {
                if editing, !rehearsal, let goal { model.renameFirstSteps(goalID: goal.id, step: step, habit: habit) }
                onContinue()
            }
            if !editing {
                TextLink(title: OnboardingCopy.edit) { editing = true }
            }
        }
        .onAppear {
            step = firstStep?.title ?? ""
            habit = firstHabit?.title ?? ""
        }
    }

    private func stepCard(label: LocalizedStringKey, detail: LocalizedStringKey?, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label).capsLabel(12, color: Palette.accent)
                Spacer()
                if let detail { Text(detail).font(Typo.sans(12)).foregroundStyle(Palette.muted) }
            }
            if editing {
                TextField("", text: text, axis: .vertical)
                    .font(Typo.sans(16, .medium))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1...3)
                    .returnClosesKeyboard(text)
                    .padding(10)
                    .background(Palette.background, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityLabel(Text(label))
            } else {
                Text(verbatim: text.wrappedValue)
                    .font(Typo.sans(16, .medium)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}

// MARK: - 11 · Mais sonhos

struct MoreDreamsScreen: View {
    @Environment(AppModel.self) private var model
    @Binding var answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: OnboardingCopy.moreTitle)
            FlowLayout(spacing: 10) {
                ForEach(LifeArea.allCases.filter { !answers.areas.contains($0) }, id: \.self) { area in
                    let on = answers.moreAreas.contains(area)
                    Button {
                        answers.toggleMoreArea(area)
                    } label: {
                        Chip(title: model.areaName(area), isOn: on)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            .padding(.top, 26)
        } bottom: {
            ContinueButton(enabled: !answers.moreAreas.isEmpty, action: onContinue)
            TextLink(title: OnboardingCopy.onlyThese) {
                answers.moreAreas = []
                onContinue()
            }
        }
    }
}

// MARK: - 12 · Compromisso

struct CommitmentScreen: View {
    @Binding var answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        OnboardingPage {
            Spacer(minLength: 24)
            VStack(spacing: 18) {
                ScreenHeading(title: OnboardingCopy.commitTitle, subtitle: OnboardingCopy.commitSubtitle,
                              alignment: .center)
                HoldCircle(hint: OnboardingCopy.commitHint) {
                    answers.committed = true
                    onContinue()
                }
                .padding(.top, 22)
            }
            .frame(maxWidth: .infinity)
        } bottom: {
            TextLink(title: OnboardingCopy.commitNo) {
                answers.committed = false
                onContinue()
            }
        }
    }
}

/// 21/12, achado dela no iPhone: o botão de segurar não respondia e a mão parecia tocável. Agora o alvo é um só,
/// o círculo grande com a mão. Segurar ~1,5 s fecha o anel, com vibração que cresce; soltar antes esvazia e mostra
/// "Continue segurando…". Usa `DragGesture(minimumDistance: 0)`: o `onLongPressGesture` não concluía no iPhone dela.
/// Com o VoiceOver, a ação padrão (toque duplo) conclui.
struct HoldCircle: View {
    let hint: LocalizedStringKey
    var duration: Double = 1.5
    let onDone: () -> Void
    @State private var fill: CGFloat = 0
    @State private var holding = false
    @State private var done = false
    @State private var released = false
    @State private var timer: Task<Void, Never>?

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle().fill(holding || done ? Palette.accent : Palette.card)
                Circle().stroke(Palette.line, lineWidth: 6)
                Circle().trim(from: 0, to: fill)
                    .stroke(Palette.accent, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Image(systemName: done ? "checkmark" : "hand.raised.fill")
                    .font(.system(size: 44))
                    .foregroundStyle(holding || done ? Color.white : Palette.accent)
            }
            .frame(width: 150, height: 150)
            .scaleEffect(holding ? 0.95 : 1)
            .animation(.easeOut(duration: 0.15), value: holding)
            .contentShape(Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in if !holding && !done { start() } }
                    .onEnded { _ in if !done { release() } }
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(OnboardingCopy.commitHold))
            .accessibilityHint(Text(hint))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { finish() }
            .accessibilityIdentifier("compromisso.segurar")
            Group {
                if done { Text(OnboardingCopy.commitDone) }
                else if holding { Text(OnboardingCopy.commitHolding) }
                else if released { Text(OnboardingCopy.commitKeepHolding) }
                else { Text(OnboardingCopy.commitHold) }
            }
            .font(Typo.sans(15, .semibold))
            .foregroundStyle(Palette.accent)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func start() {
        holding = true
        released = false
        withAnimation(.linear(duration: duration)) { fill = 1 }
        timer?.cancel()
        timer = Task { @MainActor in
            let steps = 10
            for i in 1...steps {
                try? await Task.sleep(nanoseconds: UInt64(duration / Double(steps) * 1_000_000_000))
                guard !Task.isCancelled else { return }
                UIImpactFeedbackGenerator(style: .medium).impactOccurred(intensity: CGFloat(i) / CGFloat(steps))
            }
            finish()
        }
    }

    private func release() {
        timer?.cancel()
        holding = false
        released = true
        withAnimation(.easeOut(duration: 0.25)) { fill = 0 }
    }

    private func finish() {
        guard !done else { return }
        done = true
        holding = false
        timer?.cancel()
        fill = 1
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000) // "Combinado." fica um instante
            onDone()
        }
    }
}

// MARK: - 13 · Resultado

/// O que ela respondeu, sem julgamento.
struct ResultScreen: View {
    @Environment(AppModel.self) private var model
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    var body: some View {
        let goal = model.onboardingGoal(answers)
        let boardCount = model.onboardingBoards(answers).count
        let areas = (answers.areas + answers.moreAreas).map { model.areaName($0) }.joined(separator: ", ")
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: OnboardingCopy.resultTitle, subtitle: OnboardingCopy.resultLine)
            VStack(spacing: 0) {
                row(OnboardingCopy.resultAreas) { Text(verbatim: areas) }
                if let dream = answers.dreamText {
                    divider
                    row(OnboardingCopy.resultDream) { Text(verbatim: dream) }
                }
                if let first = goal?.plan.oneTimeActions.first {
                    divider
                    row(OnboardingCopy.resultStep) { Text(verbatim: first.title) }
                }
                divider
                HStack(spacing: 12) {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Palette.accent).font(.system(size: 15))
                    Text(OnboardingCopy.resultBoards(boardCount)).font(Typo.sans(15.5, .medium)).foregroundStyle(Palette.ink)
                    Spacer(minLength: 0)
                }
                .padding(16)
            }
            .card()
            .padding(.top, 24)
        } bottom: {
            WideButton(title: "Continuar", action: onContinue)
        }
    }

    private var divider: some View { Rectangle().fill(Palette.line).frame(height: 1).padding(.leading, 16) }

    private func row<V: View>(_ label: LocalizedStringKey, @ViewBuilder value: () -> V) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(Palette.accent).font(.system(size: 15))
            VStack(alignment: .leading, spacing: 3) {
                Text(label).capsLabel(11.5, color: Palette.muted)
                value().font(Typo.sans(15.5, .medium)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - 15 · Parabéns

/// Só depois de uma compra. Confete leve; com Reduzir Movimento, só um esmaecer.
struct CongratsScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onContinue: () -> Void
    @State private var shown = false

    var body: some View {
        let trial = model.subscriptions.status == .trial
        ZStack {
            if !reduceMotion { ConfettiView().ignoresSafeArea().accessibilityHidden(true) }
            OnboardingPage {
                Spacer(minLength: 60)
                VStack(spacing: 18) {
                    IconBadge(systemImage: "sparkles", size: 72, iconSize: 32)
                        .scaleEffect(shown || reduceMotion ? 1 : 0.6)
                    ScreenHeading(title: OnboardingCopy.congratsTitle,
                                  subtitle: trial ? OnboardingCopy.congratsTrial : OnboardingCopy.congratsThanks,
                                  alignment: .center)
                }
                .opacity(shown ? 1 : 0)
                .frame(maxWidth: .infinity)
            } bottom: {
                WideButton(title: "Continuar", action: onContinue)
            }
        }
        .onAppear {
            withAnimation(reduceMotion ? .easeInOut(duration: 0.4) : .spring(response: 0.5, dampingFraction: 0.7)) {
                shown = true
            }
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
    }
}

/// Confete que cai uma vez (~3 s) e para.
struct ConfettiView: View {
    @State private var start = Date()
    @State private var finished = false
    private let pieces: [(x: Double, speed: Double, spin: Double, delay: Double, color: Color)] = (0..<36).map { i in
        let colors: [Color] = [Palette.accent, Color(hex: 0xE3B66B), Color(hex: 0xD98E73), Color(hex: 0x9DB8A5)]
        let r = { (k: Int) -> Double in Double((i * 7919 + k * 104_729) % 1000) / 1000 }
        return (r(1), 0.55 + r(2) * 0.6, r(3) * 6 - 3, r(4) * 0.6, colors[i % colors.count])
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: finished)) { context in
            let t = context.date.timeIntervalSince(start)
            Canvas { canvas, size in
                guard t < 3.2 else { return }
                for p in pieces {
                    let time = max(0, t - p.delay)
                    let y = -20 + time * p.speed * size.height * 0.45
                    guard y < size.height + 20 else { continue }
                    let x = p.x * size.width + sin(time * 3 + p.spin) * 14
                    var piece = canvas
                    piece.translateBy(x: x, y: y)
                    piece.rotate(by: .radians(time * p.spin))
                    piece.opacity = max(0, 1 - t / 3.2)
                    piece.fill(Path(CGRect(x: -4, y: -2.5, width: 8, height: 5)), with: .color(p.color))
                }
            }
        }
        .allowsHitTesting(false)
        .task {
            try? await Task.sleep(nanoseconds: 3_400_000_000)
            finished = true
        }
    }
}

// MARK: - 16 · O que vem a seguir

/// Um caminho de 2 passos: o lembrete e a tela de bloqueio. O passo atual tem "Continuar" e "Fazer depois";
/// cada um concluído ganha a sua comemoração.
struct NextStepsScreen: View {
    @Environment(AppModel.self) private var model
    @Environment(\.onboardingRehearsal) private var rehearsal
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var answers: OnboardingAnswers
    let onFinish: () -> Void
    @State private var asking: PermissionPrimer.Kind?
    @State private var showGuide = false
    /// Passos deixados para depois nesta visita (voltam a aparecer se o app reabrir aqui).
    @State private var later: Set<PermissionPrimer.Kind> = []
    /// Item 70: sem acesso total, o app não cria o álbum; fica "Salvar os murais no Fotos".
    @State private var noFullAccess = false
    @State private var savedBoards: Int?

    private var current: PermissionPrimer.Kind? {
        if !answers.reminderStepDone && !later.contains(.notifications) { return .notifications }
        if !answers.lockStepDone && !later.contains(.photos) { return .photos }
        return nil
    }

    var body: some View {
        OnboardingPage(scrolls: true) {
            ScreenHeading(title: OnboardingCopy.nextTitle, subtitle: OnboardingCopy.nextSubtitle)
            VStack(spacing: 12) {
                stepRow(.notifications, number: 1, title: OnboardingCopy.reminderStep, detail: OnboardingCopy.reminderDetail,
                        done: answers.reminderStepDone, granted: rehearsal || model.remindersAllowed,
                        doneText: OnboardingCopy.reminderDone)
                if answers.reminderStepDone && model.remindersAllowed && !model.isDemo && !rehearsal {
                    reminderTime
                }
                stepRow(.photos, number: 2, title: OnboardingCopy.lockStep, detail: OnboardingCopy.lockDetail,
                        done: answers.lockStepDone, granted: lockGranted,
                        doneText: OnboardingCopy.lockAlbumDone(rehearsal ? model.rotationPool.count : (model.lockAlbumCount ?? 0)))
                if answers.lockStepDone && noFullAccess && !rehearsal { saveBoardsRow }
            }
            .padding(.top, 26)
            .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.4, dampingFraction: 0.75),
                       value: answers)
            .animation(.easeInOut(duration: 0.2), value: later)
        } bottom: {
            WideButton(title: OnboardingCopy.goToGoals, action: onFinish)
        }
        .fullScreenCover(item: $asking) { kind in
            PermissionPrimer(kind: kind) { Task { await ask(kind) } }
                .environment(model)
        }
        .fullScreenCover(isPresented: $showGuide, onDismiss: { complete(.photos) }) {
            LockGuideView().environment(model)
        }
    }

    /// O aviso do iPhone; recusar também conta como passo feito (o app oferece religar em Você).
    private func ask(_ kind: PermissionPrimer.Kind) async {
        if rehearsal {
            // Ensaio: só a tela de explicação; nenhum aviso do iPhone, nenhum álbum.
            asking = nil
            complete(kind)
            return
        }
        switch kind {
        case .notifications:
            await model.askReminders()
            asking = nil
            complete(.notifications)
        case .photos:
            // Item 70: cria o álbum Lumea com os murais da troca do dia; com ele, abre o guia da tela de bloqueio.
            let outcome = await model.createLockAlbum()
            asking = nil
            if case .created = outcome {
                noFullAccess = false
                try? await Task.sleep(nanoseconds: 600_000_000)
                showGuide = true
            } else {
                noFullAccess = true
                complete(.photos)
            }
        }
    }

    private func complete(_ kind: PermissionPrimer.Kind) {
        let granted = kind == .notifications ? (rehearsal || model.remindersAllowed) : lockGranted
        switch kind {
        case .notifications: answers.reminderStepDone = true
        case .photos: answers.lockStepDone = true
        }
        if granted { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    }

    /// O álbum existe de verdade (nunca "pronta" sem álbum).
    private var lockGranted: Bool { rehearsal || model.lockAlbumCount != nil }

    /// Sem acesso total: explica e oferece salvar todos os murais de uma vez.
    private var saveBoardsRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(OnboardingCopy.noFullAccess)
                .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            if let savedBoards {
                let boardCount = savedBoards
                Text(OnboardingCopy.boardsSaved(boardCount)).font(Typo.sans(13.5, .semibold)).foregroundStyle(Palette.accent)
            } else {
                Button { Task { savedBoards = await model.saveBoardsToPhotos() } } label: {
                    Text(OnboardingCopy.saveBoards).font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("seguir.salvar-murais")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    /// O horário do lembrete da manhã (o mesmo seletor de antes).
    private var reminderTime: some View {
        let morning = model.snapshot.settings.notifications.times.first ?? NotificationSettings.defaultTime
        return HStack {
            Text("Horário do lembrete").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
            Spacer()
            Text(verbatim: Formats.time(morning, model.language))
                .font(Typo.sans(15, .semibold))
                .foregroundStyle(Palette.accent)
                .padding(.vertical, 7)
                .padding(.horizontal, 12)
                .background(Palette.soft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay { MorningTimePicker(time: morning) }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .card()
    }

    private func stepRow(_ kind: PermissionPrimer.Kind, number: Int, title: LocalizedStringKey,
                         detail: LocalizedStringKey, done: Bool, granted: Bool, doneText: LocalizedStringKey) -> some View {
        let isCurrent = current == kind
        return HStack(alignment: .top, spacing: 14) {
            ZStack {
                Circle().fill(done || isCurrent ? Palette.accent : Palette.stepOff)
                if done {
                    Image(systemName: granted ? "checkmark" : "clock")
                        .font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                        .transition(reduceMotion ? AnyTransition.opacity : AnyTransition.scale.combined(with: .opacity))
                } else {
                    Text(verbatim: "\(number)").font(Typo.sans(14, .semibold))
                        .foregroundStyle(isCurrent ? .white : Palette.muted)
                }
            }
            .frame(width: 32, height: 32)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(Typo.sans(16, .semibold)).foregroundStyle(Palette.ink)
                if done {
                    Group {
                        if granted { Text(doneText) } else { Text(OnboardingCopy.refused) }
                    }
                    .font(Typo.sans(13.5)).foregroundStyle(granted ? Palette.accent : Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
                } else {
                    Text(detail).font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    if isCurrent {
                        HStack(spacing: 18) {
                            Button { asking = kind } label: {
                                Text("Continuar").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                                    .frame(minHeight: 44)
                            }
                            .buttonStyle(.plain)
                            Button { later.insert(kind) } label: {
                                Text(OnboardingCopy.doLater).font(Typo.sans(14, .medium)).foregroundStyle(Palette.muted)
                                    .frame(minHeight: 44)
                            }
                            .buttonStyle(.plain)
                        }
                    } else if later.contains(kind) {
                        Button { later.remove(kind) } label: {
                            Text("Continuar").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                                .frame(minHeight: 44)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
            .stroke(isCurrent ? Palette.accent : Palette.line, lineWidth: isCurrent ? 2 : 1))
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Plano (usado também em Meta nova)

/// Cartão do plano de uma meta (área, prazo, ações pontuais e hábitos).
struct GoalPlanCard: View {
    @Environment(AppModel.self) private var model
    let goal: Goal

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(model.areaName(goal.area)) · Meta").capsLabel(12, color: Palette.accent)
                Spacer()
                if let target = goal.targetDate {
                    Text("até \(Formats.monthYear(target, model.language))")
                        .font(Typo.sans(12)).foregroundStyle(Palette.muted)
                }
            }
            Text(goal.text)
                .font(Typo.serif(21))
                .foregroundStyle(Palette.ink)
                .lineSpacing(2)
                .padding(.top, 6)
                .padding(.bottom, 4)
                .fixedSize(horizontal: false, vertical: true)
            if !goal.plan.oneTimeActions.isEmpty {
                Text("De vez em quando").capsLabel(12, color: Palette.muted).padding(.top, 10)
                ForEach(goal.plan.oneTimeActions) { action in
                    CheckRow(title: action.title,
                             subtitle: action.date.map { String(localized: "até \(Formats.monthOnly($0, model.language))") }
                                ?? String(localized: "sem data"),
                             isDone: action.isDone)
                }
            }
            ForEach(RecurrenceFrequency.allCases, id: \.self) { frequency in
                let habits = goal.plan.recurringActions.filter { $0.frequency == frequency }
                if !habits.isEmpty {
                    Text(FrequencyText.header(frequency)).capsLabel(12, color: Palette.muted).padding(.top, 12)
                    ForEach(Array(habits.enumerated()), id: \.element.id) { i, habit in
                        CheckRow(title: habit.title, subtitle: model.subtitle(for: habit, in: goal)
                                    .components(separatedBy: " · ").dropFirst().joined(separator: " · "),
                                 isDone: false, showsDivider: i < habits.count - 1)
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 6)
        .card()
    }
}

enum FrequencyText {
    static func header(_ f: RecurrenceFrequency) -> LocalizedStringKey {
        switch f {
        case .daily: "Todo dia"
        case .weekly: "Toda semana"
        case .monthly: "Todo mês"
        }
    }
}

// MARK: - Página comum do onboarding

/// Título no alto, conteúdo, botões no pé (como nos esboços).
struct OnboardingPage<Content: View, Bottom: View>: View {
    var scrolls: Bool = false
    @ViewBuilder let content: () -> Content
    @ViewBuilder let bottom: () -> Bottom

    init(scrolls: Bool = false, @ViewBuilder content: @escaping () -> Content, @ViewBuilder bottom: @escaping () -> Bottom) {
        self.scrolls = scrolls
        self.content = content
        self.bottom = bottom
    }

    var body: some View {
        VStack(spacing: 0) {
            if scrolls {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 0) { content() }
                        .padding(.horizontal, 20)
                        .padding(.top, 58)
                        .padding(.bottom, 16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(KeyboardTapCatcher())
                }
                // 21/12 (item 62): arrastar a tela fecha o teclado.
                .scrollDismissesKeyboard(.interactively)
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    content()
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 22)
                .padding(.top, 58)
            }
            // Com o teclado aberto, esta parte sobe junto e fica visível acima dele (nada aqui ignora o teclado).
            VStack(spacing: 6) { bottom() }
                .padding(.horizontal, Metrics.screenPadding)
                .padding(.bottom, Metrics.bottomExtra)
        }
        .background(KeyboardTapCatcher())
    }
}

/// Fundo que fecha o teclado num toque fora dos campos (item 62). Fica atrás do conteúdo: os botões e os campos
/// continuam recebendo o toque deles.
struct KeyboardTapCatcher: View {
    var body: some View {
        Color.clear
            .contentShape(Rectangle())
            .onTapGesture { Keyboard.hide() }
            .accessibilityHidden(true)
    }
}
