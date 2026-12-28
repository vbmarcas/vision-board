import AuthenticationServices
import StoreKit
import SwiftUI
import LumeaCore

// A conta (rodada 9, decisão 55): criar, ver se está tudo guardado, sair e apagar. As regras ficam no `AccountService`.

// MARK: - O botão da Apple

/// "Continuar com a Apple", o botão da própria Apple (o texto vem no idioma do iPhone). Não pede nome nem e-mail.
struct AppleSignInButton: View {
    @Environment(AppModel.self) private var model
    let onDone: (AccountService.SignInOutcome) -> Void
    @State private var busy = false

    var body: some View {
        SignInWithAppleButton(.continue) { request in
            request.requestedScopes = []
        } onCompletion: { result in
            guard !busy else { return }
            busy = true
            Task {
                let outcome = await model.account.signIn(result)
                busy = false
                onDone(outcome)
            }
        }
        .signInWithAppleButtonStyle(.black)
        .frame(height: Metrics.buttonHeight)
        .clipShape(RoundedRectangle(cornerRadius: Metrics.buttonRadius, style: .continuous))
        .opacity(busy ? 0.4 : 1)
        .overlay { if busy { ProgressView().tint(Palette.accent) } }
        .disabled(busy)
        .accessibilityIdentifier("conta.entrar")
    }
}

/// Para que serve, em três linhas, e o botão. Usado em Você e no fim do início.
struct AccountPitch: View {
    let onDone: (AccountService.SignInOutcome) -> Void
    @State private var failed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 16) {
                point("arrow.triangle.2.circlepath", "Trocou de iPhone, tudo volta",
                      "Suas metas, seus murais e suas fotos ficam guardados no seu iCloud.")
                point("key", "Sem senha nova", "Você entra com a sua conta da Apple.")
                point("hand.raised", "Nós não recebemos nada",
                      "Nem nome, nem e-mail, nem metas, nem fotos. Só você acessa o que está no seu iCloud.")
            }
            VStack(spacing: 8) {
                AppleSignInButton { outcome in
                    failed = outcome == .failed
                    onDone(outcome)
                }
                if failed {
                    Text("Não deu certo agora. Tente de novo em instantes.")
                        .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                        .multilineTextAlignment(.center)
                }
                Text("É opcional. O app funciona igual sem conta.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private func point(_ icon: String, _ title: LocalizedStringKey, _ line: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 14) {
            IconBadge(systemImage: icon, size: 36, iconSize: 16)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.sans(15, .semibold)).foregroundStyle(Palette.ink)
                Text(line).font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Você → Sua conta

struct AccountView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var confirmingSignOut = false
    @State private var deleting = false
    @State private var showPrivacy = false
    /// Uma linha depois de entrar, quando já havia coisas na conta.
    @State private var restored = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.top, 10)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Sua conta").font(Typo.serif(30)).foregroundStyle(Palette.ink)
                    if model.account.isSignedIn { signedIn } else { signedOut }
                    Button { showPrivacy = true } label: {
                        Text("Política de privacidade").font(Typo.sans(13, .medium)).foregroundStyle(Palette.muted)
                            .underline(color: Palette.line)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, Metrics.screenPadding)
                .padding(.bottom, 24)
            }
        }
        .background(Palette.background.ignoresSafeArea())
        .sheet(isPresented: $showPrivacy) { PrivacyPolicyView() }
        .fullScreenCover(isPresented: $deleting, onDismiss: finishErasing) {
            DeleteAccountView().environment(model)
        }
    }

    /// "Apagar também o que está neste iPhone": só depois de a tela que explica o último passo fechar.
    /// Esta também fecha antes: o app volta para a primeira tela, e nada pode ficar aberto por cima dela.
    private func finishErasing() {
        guard model.erasePending else { return }
        dismiss()
        Task {
            try? await Task.sleep(nanoseconds: 600_000_000)
            await model.eraseEverythingHere()
        }
    }

    // MARK: Sem conta

    @ViewBuilder private var signedOut: some View {
        if model.account.closedElsewhere {
            Text("Sua conta não está mais neste iCloud, e o app saiu dela. O que está neste iPhone continua aqui.")
                .font(Typo.sans(14)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .card()
        }
        AccountPitch { outcome in
            if case .signedIn(let found) = outcome { restored = found }
        }
    }

    // MARK: Com conta

    @ViewBuilder private var signedIn: some View {
        AccountStatusCard(restored: restored)
        VStack(alignment: .leading, spacing: 0) {
            Toggle(isOn: Binding(get: { model.snapshot.settings.accountPhotos }, set: { model.setAccountPhotos($0) })) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Guardar também as minhas fotos").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                    Text("São cópias menores e usam o espaço do seu iCloud. Sem elas, vão só as metas e os murais.")
                        .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .tint(Palette.accent)
            .padding(.vertical, 14)
            .accessibilityIdentifier("conta.fotos")
        }
        .padding(.horizontal, 16)
        .card()
        VStack(spacing: 0) {
            actionRow("rectangle.portrait.and.arrow.right", "Sair da conta", color: Palette.ink, last: false) {
                confirmingSignOut = true
            }
            .accessibilityIdentifier("conta.sair")
            .confirmationDialog(Text("Sair da conta?"), isPresented: $confirmingSignOut, titleVisibility: .visible) {
                Button("Sair da conta") { Task { await model.account.signOut() } }
            } message: {
                Text("Tudo continua neste iPhone. O que já foi guardado continua no seu iCloud e volta quando você entrar de novo.")
            }
            actionRow("trash", "Apagar conta", color: Palette.danger, last: true) { deleting = true }
                .accessibilityIdentifier("conta.apagar")
        }
        .padding(.horizontal, 16)
        .card()
    }

    private func actionRow(_ icon: String, _ title: LocalizedStringKey, color: Color, last: Bool,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon).font(.system(size: 17, weight: .light)).foregroundStyle(color).frame(width: 22)
                Text(title).font(Typo.sans(15, .medium)).foregroundStyle(color)
                Spacer(minLength: 0)
            }
            .frame(minHeight: 54)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) { if !last { Rectangle().fill(Palette.line).frame(height: 1) } }
        }
        .buttonStyle(.plain)
    }
}

/// O estado da conta: guardado, guardando ou o que impede, sempre com o que fazer.
struct AccountStatusCard: View {
    @Environment(AppModel.self) private var model
    var restored = false

    var body: some View {
        let account = model.account
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 14) {
                IconBadge(systemImage: icon, size: 40, iconSize: 18)
                VStack(alignment: .leading, spacing: 3) {
                    title.font(Typo.sans(16, .semibold)).foregroundStyle(Palette.ink)
                    detail.font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            if account.isSyncing {
                ProgressView().tint(Palette.accent)
            } else {
                Button { Task { await model.account.sync() } } label: {
                    Text("Guardar agora").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("conta.guardar")
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private var icon: String {
        if model.account.problem != nil { return "exclamationmark.icloud" }
        return model.account.isSyncing ? "arrow.triangle.2.circlepath" : "checkmark.icloud"
    }

    private var title: Text {
        let account = model.account
        if account.isSyncing { return Text("Guardando no seu iCloud") }
        if account.problem != nil { return Text("Ainda não está tudo guardado") }
        return restored ? Text("Suas coisas estão de volta") : Text("Tudo guardado no seu iCloud")
    }

    private var detail: Text {
        let account = model.account
        let photoCount = account.photosLeft
        if account.isSyncing {
            if photoCount > 1 { return Text("Faltam \(photoCount) fotos. Pode usar o app normalmente.") }
            return Text("Leva só um instante.")
        }
        if let problem = account.problem { return AccountTexts.problem(problem, photosLeft: photoCount) }
        guard let last = account.lastSync else { return Text("O app guarda sozinho quando algo muda.") }
        return Text("Última vez: \(Formats.moment(last, model.language))")
    }
}

/// O que cada problema quer dizer para ela.
enum AccountTexts {
    static func problem(_ problem: AccountProblem, photosLeft photoCount: Int) -> Text {
        switch problem {
        case .noICloud, .otherICloud:
            Text("Este iPhone está sem iCloud. Entre nele em Ajustes, no seu nome, para guardar suas coisas.")
        case .full:
            photoCount > 1
                ? Text("Seu iCloud está sem espaço. Faltam \(photoCount) fotos: libere espaço ou desligue as fotos aqui embaixo.")
                : Text("Seu iCloud está sem espaço. Libere espaço para guardar o que falta.")
        case .offline: Text("Sem conexão com o iCloud agora. O app tenta de novo sozinho.")
        case .needsUpdate: Text("Outro aparelho seu usa uma versão mais nova do \(AppIdentity.name). Atualize o app aqui.")
        case .unreadable: Text("Não conseguimos abrir o que está na conta. Nada foi apagado nem trocado: fale com a gente em Ajuda.")
        case .other: Text("Não deu para guardar agora. O app tenta de novo sozinho.")
        }
    }

    /// Ao apagar a conta: nada muda até o iCloud responder.
    static func deleteProblem(_ problem: AccountProblem) -> Text {
        switch problem {
        case .noICloud:
            Text("Este iPhone está sem iCloud. Entre nele em Ajustes, no seu nome, para apagar o que está guardado lá.")
        case .otherICloud:
            Text("Este iPhone está com outro iCloud. Entre no seu, em Ajustes, para apagar o que está guardado lá.")
        default: Text("O iCloud não respondeu, e nada foi apagado. Tente de novo em instantes.")
        }
    }
}

// MARK: - Apagar conta

/// Exigência da Apple (5.1.1(v)): apagar a conta e os dados dela dentro do app, sem pedir contato com ninguém. Avisa que a
/// assinatura é cobrada pela Apple e continua, com o botão para cancelar, e mostra o último passo, que só dá para fazer nos
/// Ajustes: tirar o Lumea da lista de apps com login da Apple (nota técnica TN3194).
struct DeleteAccountView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var alsoHere = true
    @State private var confirming = false
    @State private var working = false
    @State private var problem: AccountProblem?
    @State private var done: Bool
    @State private var managing = false

    init(done: Bool = false) { _done = State(initialValue: done) }

    /// A assinatura de verdade (a chave de teste não conta).
    private var hasSubscription: Bool {
        model.isDemo || model.subscriptions.status == .paid || model.subscriptions.status == .trial
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                if !working && !done {
                    GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
                } else {
                    Color.clear.frame(width: 42, height: 42)
                }
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.top, 10)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    if done { finished } else { explanation }
                }
                .padding(.horizontal, Metrics.screenPadding)
                .padding(.bottom, 24)
            }
            VStack(spacing: 6) {
                if done {
                    WideButton(title: "Concluir") { dismiss() }
                        .accessibilityIdentifier("apagar.concluir")
                } else {
                    deleteButton
                    TextLink(title: "Manter minha conta") { dismiss() }
                        .disabled(working)
                }
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.bottom, Metrics.bottomExtra)
        }
        .background(Palette.background.ignoresSafeArea())
        .interactiveDismissDisabled()
        .manageSubscriptionsSheet(isPresented: $managing)
    }

    @ViewBuilder private var explanation: some View {
        Text("Apagar conta").font(Typo.serif(30)).foregroundStyle(Palette.ink)
        Text("Isto apaga do seu iCloud tudo o que o \(AppIdentity.name) guardou: metas, murais, escolhas e as cópias das fotos. Não dá para desfazer.")
            .font(Typo.sans(15)).foregroundStyle(Palette.ink).lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
        Toggle(isOn: $alsoHere) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Apagar também o que está neste iPhone").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                Text("O app volta ao começo. As fotos da sua galeria não mudam.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .tint(Palette.accent)
        .disabled(working)
        .padding(16)
        .card()
        .accessibilityIdentifier("apagar.aqui")
        if hasSubscription {
            VStack(alignment: .leading, spacing: 6) {
                Text("Sua assinatura não acaba junto").font(Typo.sans(15, .semibold)).foregroundStyle(Palette.ink)
                Text("Quem cobra é a Apple. Para parar a cobrança, cancele antes de apagar a conta.")
                    .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                Button { if !model.isDemo { managing = true } } label: {
                    Text("Gerenciar assinatura").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .card()
        }
        if let problem {
            AccountTexts.deleteProblem(problem)
                .font(Typo.sans(13.5)).foregroundStyle(Palette.danger)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var deleteButton: some View {
        Button { confirming = true } label: {
            Group {
                if working { ProgressView().tint(.white) } else { Text("Apagar conta") }
            }
            .font(Typo.sans(15, .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: Metrics.buttonHeight)
            .background(Palette.danger, in: RoundedRectangle(cornerRadius: Metrics.buttonRadius, style: .continuous))
        }
        .buttonStyle(PressStyle())
        .disabled(working)
        .accessibilityIdentifier("apagar.conta")
        .confirmationDialog(Text("Apagar a conta?"), isPresented: $confirming, titleVisibility: .visible) {
            Button("Apagar conta", role: .destructive, action: erase)
        } message: {
            if alsoHere {
                Text("Sai do seu iCloud e deste iPhone. Não dá para desfazer.")
            } else {
                Text("Sai do seu iCloud. O que está neste iPhone continua aqui. Não dá para desfazer.")
            }
        }
    }

    private func erase() {
        guard !working, !model.isDemo else { return }
        working = true
        problem = nil
        Task {
            problem = await model.account.deleteAccount()
            working = false
            guard problem == nil else { return }
            if alsoHere { model.erasePending = true } // termina quando esta tela fechar (ou na próxima abertura)
            done = true
        }
    }

    @ViewBuilder private var finished: some View {
        Text("Conta apagada").font(Typo.serif(30)).foregroundStyle(Palette.ink)
        Text("O que o \(AppIdentity.name) tinha guardado no seu iCloud foi apagado.")
            .font(Typo.sans(15)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
        VStack(alignment: .leading, spacing: 8) {
            Text("O último passo é nos Ajustes do iPhone").font(Typo.sans(15, .semibold)).foregroundStyle(Palette.ink)
            Text("Para tirar o \(AppIdentity.name) dos apps com login da Apple, abra Ajustes, toque no seu nome, em “Iniciar Sessão com a Apple”, no \(AppIdentity.name) e em Apagar.")
                .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
            Link(destination: StoreConfig.appleSignInHelpURL) {
                Text("Ver como, no site da Apple").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}

// MARK: - "Já tenho conta" (boas-vindas)

/// Entrar com a mesma conta e trazer tudo. Quem só tem a assinatura, sem conta, restaura por aqui também.
struct HaveAccountSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    /// Entrou, e a conta ainda estava vazia: segue o início, já com a conta ligada.
    let onStart: () -> Void
    /// A assinatura voltou, sem conta: segue o caminho de antes.
    let onRestoredSubscription: () -> Void
    @State private var state = Stage.start

    private enum Stage { case start, nothingSaved, failed, checking, noSubscription }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 16)
            VStack(spacing: 18) {
                IconBadge(systemImage: "icloud.and.arrow.down", size: 64, iconSize: 28)
                ScreenHeading(title: "Que bom ter você de volta",
                              subtitle: "Entre com a mesma conta da Apple para trazer suas metas, seus murais e suas fotos.",
                              size: 27, alignment: .center)
            }
            .padding(.top, 8)
            Spacer(minLength: 18)
            VStack(spacing: 8) {
                note
                if state == .nothingSaved {
                    WideButton(title: "Começar") { close(then: onStart) }
                } else {
                    AppleSignInButton { outcome in
                        switch outcome {
                        case .signedIn(let restored):
                            // Com metas guardadas, o app já abriu nelas e esta folha some com o início.
                            state = restored ? .start : .nothingSaved
                        case .failed: state = .failed
                        case .cancelled: state = .start
                        }
                    }
                }
                TextLink(title: "Restaurar só a assinatura", action: restoreSubscription)
                    .disabled(state == .checking)
                    .accessibilityIdentifier("boasvindas.so-assinatura")
            }
            .padding(.bottom, Metrics.bottomExtra)
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Palette.background)
    }

    @ViewBuilder private var note: some View {
        Group {
            switch state {
            case .start: EmptyView()
            case .checking: Text(OnboardingCopy.checking)
            case .noSubscription: Text(OnboardingCopy.noSubscription)
            case .failed: Text("Não deu certo agora. Tente de novo em instantes.")
            case .nothingSaved:
                if let problem = model.account.problem {
                    AccountTexts.problem(problem, photosLeft: 0)
                } else {
                    Text("Ainda não há nada guardado nesta conta. A partir de agora, tudo o que você criar fica nela.")
                }
            }
        }
        .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func restoreSubscription() {
        guard !model.isDemo, state != .checking else { return }
        state = .checking
        Task {
            await model.subscriptions.restore()
            if model.plan == .paid { close(then: onRestoredSubscription) } else { state = .noSubscription }
        }
    }

    /// A tela só muda depois que a folha terminou de fechar.
    private func close(then action: @escaping () -> Void) {
        dismiss()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { action() }
    }
}

/// No fim do início ("O que vem a seguir"): criar a conta, sem sair do lugar.
struct CreateAccountSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    /// Modo ensaio: só olhar.
    var rehearsal = false
    let onDone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Text("Crie sua conta").font(Typo.serif(28)).foregroundStyle(Palette.ink)
                Spacer(minLength: 12)
                GlassCircleButton(systemImage: "xmark", label: "Fechar", size: 36, plain: true) { dismiss() }
            }
            .padding(.top, 26)
            ScrollView(showsIndicators: false) {
                Group {
                    if rehearsal {
                        AccountPitch { _ in }
                            .allowsHitTesting(false)
                    } else {
                        AccountPitch { outcome in
                            guard case .signedIn = outcome else { return }
                            onDone()
                            dismiss()
                        }
                    }
                }
                .padding(.top, 22)
                .padding(.bottom, 24)
            }
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(Palette.background)
    }
}
