import AuthenticationServices
import Foundation
import Observation
import LumeaCore

/// A conta do Lumea (rodada 9, decisão 55): "Iniciar sessão com a Apple" para entrar e o iCloud da própria pessoa para guardar.
///
/// As exigências da Apple e onde cada uma é cumprida:
/// - **Opcional** (5.1.1(v)): o app inteiro funciona sem conta. Ela é oferecida em Você, no fim do início e em "Já tenho conta".
/// - **Só o necessário** (5.1.1(iii)): não pedimos nome nem e-mail à Apple. Fica aqui só o código que ela dá a esta pessoa.
/// - **Apagar dentro do app** (5.1.1(v)): `deleteAccount` apaga tudo do iCloud e, se ela quiser, deste iPhone.
/// - **Desfazer o login da Apple** (nota técnica TN3194): sem servidor não há o que revogar por código. A nota manda apagar os
///   dados, mostrar o caminho nos Ajustes (a tela faz isso) e sair da conta quando a Apple avisa (`credentialRevokedNotification`).
@MainActor
@Observable
final class AccountService {
    enum SignInOutcome: Equatable {
        /// `restored`: esta conta já tinha metas ou murais guardados, e eles vieram para este iPhone.
        case signedIn(restored: Bool)
        case cancelled
        case failed
    }

    /// O que este iPhone guarda sobre a conta.
    private struct Record: Codable {
        /// O código que a Apple dá a esta pessoa neste app. Não é o e-mail nem o nome.
        var userID: String
        var lastSync: Date?
        /// O último ponto em que este iPhone e a conta estavam iguais.
        var base: AccountBase?
        /// Acabou de entrar, e nada foi junto ainda (`AccountSync.run`).
        var joining = true
        /// Saiu da conta. O ponto de partida fica guardado: se ela entrar de novo neste iPhone daqui a um mês, o que está aqui
        /// não passa por cima do que é mais novo, e o que ela apagou no outro não volta.
        var signedOut = false
    }

    private var record: Record?
    /// A conta de que ela saiu neste iPhone.
    @ObservationIgnored private var past: Record?
    private(set) var isSyncing = false
    /// Fotos que ainda faltam subir ou descer.
    private(set) var photosLeft = 0
    private(set) var problem: AccountProblem?
    /// A conta não está mais no iCloud deste iPhone: foi apagada em outro aparelho ou nos Ajustes, ou o iPhone passou para o
    /// iCloud de outra pessoa. O app saiu dela sozinho, com tudo o que tinha aqui.
    private(set) var closedElsewhere = false

    @ObservationIgnored weak var model: AppModel?
    @ObservationIgnored private let cloud: (any AccountCloud)?
    @ObservationIgnored private let file: URL?
    @ObservationIgnored private var pending: Task<Void, Never>?
    @ObservationIgnored private var running: Task<Void, Never>?
    @ObservationIgnored private var again = false
    @ObservationIgnored private var foundSaved = false
    /// Quem espera o pacote chegar ao entrar na conta (as fotos seguem depois, sem prender a tela).
    @ObservationIgnored private var waitingPackage: CheckedContinuation<Void, Never>?
    @ObservationIgnored private var started = false
    /// Apagando a conta: nenhuma ida e volta começa no meio (ela poderia criar de novo o que está sendo apagado).
    @ObservationIgnored private var erasing = false

    /// O espaço do app no iCloud (`LUMEA_ICLOUD` no xcconfig). Vazio nos builds sem assinatura (simulador): sem o direito de
    /// iCloud o CloudKit derruba o app, então a conta nem aparece.
    static var containerID: String? {
        guard let value = Bundle.main.object(forInfoDictionaryKey: "LumeaICloud") as? String,
              value.hasPrefix("iCloud."), value.count > "iCloud.".count else { return nil }
        return value
    }

    static var defaultFile: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Conta", isDirectory: true).appendingPathComponent("conta.json")
    }

    /// A de verdade: `AccountService(cloud: CloudKitAccount(...), file: defaultFile)`. Sem `cloud`, a conta não aparece.
    init(cloud: (any AccountCloud)?, file: URL? = nil) {
        self.cloud = cloud
        self.file = file
        if cloud != nil, let file, let data = try? Data(contentsOf: file),
           let saved = try? JSONDecoder().decode(Record.self, from: data) {
            if saved.signedOut { past = saved } else { record = saved }
        }
    }

    /// Os dados do app não abriram neste iPhone (ou são outros): o ponto de partida guardado não vale mais. Com ele, o que falta
    /// aqui pareceria apagado por ela e sumiria da conta. Vai para o arquivo na hora: ela pode refazer o início e fechar o app
    /// antes de a conta responder.
    func forgetBase() {
        guard var known = record ?? past, let base = known.base else { return }
        known.base = base.forgotten
        if known.signedOut { past = known } else { record = known }
        write(known)
    }

    static func make() -> AccountService {
        AccountService(cloud: containerID.map { CloudKitAccount(containerID: $0) }, file: defaultFile)
    }

    #if LUMEA_DEMO
    /// Para as fotos das telas: nada é lido nem gravado.
    static func demo(signedIn: Bool, at date: Date = Date()) -> AccountService {
        let account = AccountService(cloud: nil)
        account.demoAvailable = true
        if signedIn { account.record = Record(userID: "demo", lastSync: date) }
        return account
    }
    #endif
    @ObservationIgnored private var demoAvailable = false

    // MARK: - O que as telas mostram

    var isAvailable: Bool { cloud != nil || demoAvailable }
    var isSignedIn: Bool { record != nil }
    var lastSync: Date? { record?.lastSync }

    // MARK: - Abrir o app

    /// Ao abrir ou voltar para o app: confere se o login da Apple ainda vale e busca o que mudou em outro aparelho.
    func becameActive() async {
        guard cloud != nil, let userID = record?.userID else { return }
        if !started {
            started = true
            listenForRevocation()
        }
        if await Self.isRevoked(userID) {
            await signOut()
            return
        }
        await sync()
    }

    /// A pessoa tirou o Lumea da lista de apps com login da Apple, nos Ajustes.
    private func listenForRevocation() {
        NotificationCenter.default.addObserver(forName: ASAuthorizationAppleIDProvider.credentialRevokedNotification,
                                               object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in await self?.signOut() }
        }
    }

    /// Só quando a Apple respondeu mesmo: um erro (sem internet, por exemplo) não tira ninguém da conta.
    private static func isRevoked(_ userID: String) async -> Bool {
        await withCheckedContinuation { continuation in
            ASAuthorizationAppleIDProvider().getCredentialState(forUserID: userID) { state, error in
                continuation.resume(returning: error == nil && state == .revoked)
            }
        }
    }

    // MARK: - Entrar e sair

    /// A resposta do botão "Continuar com a Apple".
    func signIn(_ result: Result<ASAuthorization, Error>) async -> SignInOutcome {
        switch result {
        case .success(let authorization):
            guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential else { return .failed }
            return await open(userID: credential.user)
        case .failure(let error):
            return (error as? ASAuthorizationError)?.code == .canceled ? .cancelled : .failed
        }
    }

    /// Entra e busca o que estiver guardado. Volta assim que as metas e os murais chegaram: as fotos continuam vindo em
    /// segundo plano. Se o iCloud não respondeu, a conta fica aberta e o app tenta de novo sozinho.
    func open(userID: String) async -> SignInOutcome {
        guard cloud != nil else { return .failed }
        packageArrived() // ninguém fica esperando uma entrada anterior
        await stop()
        var new = Record(userID: userID)
        if let known = record ?? past, known.userID == userID { new.base = known.base } // a mesma pessoa, neste mesmo iPhone
        record = new
        past = nil
        problem = nil
        closedElsewhere = false
        foundSaved = false
        keep()
        await withCheckedContinuation { continuation in
            waitingPackage = continuation
            Task {
                await self.sync()
                self.packageArrived()
            }
        }
        if foundSaved { model?.skipOnboardingAfterRestore() }
        return .signedIn(restored: foundSaved)
    }

    private func packageArrived() {
        waitingPackage?.resume()
        waitingPackage = nil
    }

    /// "Sair da conta": tudo continua neste iPhone, e o que foi guardado continua no iCloud dela.
    func signOut() async {
        await stop()
        leave()
    }

    /// "Começar do zero" e "Apagar também o que está neste iPhone": sai da conta e não guarda nada sobre ela.
    func forget() async {
        await stop()
        close()
    }

    /// "Apagar conta": tira do iCloud tudo o que o Lumea guardou e sai da conta aqui. O que está neste iPhone sai depois, se
    /// ela quiser (`AppModel.eraseEverythingHere`). `nil`: apagada. Se o iCloud não respondeu, nada muda.
    func deleteAccount() async -> AccountProblem? {
        guard let cloud else { return .other }
        erasing = true
        defer { erasing = false }
        await stop()
        closedElsewhere = false
        do {
            guard try await isMine(cloud) else { return .otherICloud }
            try await cloud.eraseAll()
        } catch let problem as AccountProblem {
            return problem
        } catch {
            return .other
        }
        close()
        return nil
    }

    /// O que está no iCloud deste iPhone é a conta dela? Com o iPhone no iCloud de outra pessoa, apagar tiraria o que é da outra.
    private func isMine(_ cloud: any AccountCloud) async throws -> Bool {
        guard let mine = record?.base?.accountID else { return true }
        do {
            return try await cloud.load().map { $0.accountID == mine } ?? true
        } catch AccountSignal.missing {
            return true // não há nada lá
        } catch AccountProblem.unreadable {
            return true // não abre, e ela quer apagar
        }
    }

    private func stop() async {
        pending?.cancel()
        pending = nil
        again = false
        guard let current = running else { return }
        current.cancel()
        await current.value
        if running == current { running = nil }
    }

    /// Sai da conta e guarda de onde parou. Se as metas não puderam ser gravadas neste iPhone (cheio, por exemplo), guarda só de
    /// que conta ele era, pelo mesmo motivo de `keep()`.
    private func leave() {
        guard var left = record else { return }
        close()
        left.signedOut = true
        if model?.isStored == false { left.base = left.base?.forgotten }
        past = left
        write(left)
    }

    private func close() {
        record = nil
        past = nil
        problem = nil
        photosLeft = 0
        if let file { try? FileManager.default.removeItem(at: file) }
    }

    // MARK: - Guardar

    /// Algo mudou no app: guarda dali a pouco, juntando as mudanças seguidas numa ida só.
    func snapshotChanged() {
        guard record != nil, cloud != nil, !erasing else { return }
        pending?.cancel()
        pending = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 8_000_000_000)
            guard !Task.isCancelled else { return }
            self?.pending = nil
            await self?.sync()
        }
    }

    /// O app foi para o segundo plano: guarda o que estava esperando, ou usa o tempo que o iOS dá (uns 30 segundos) para
    /// adiantar o que está no meio.
    func flush() async {
        guard pending != nil else {
            await running?.value
            return
        }
        pending?.cancel()
        pending = nil
        await sync()
    }

    /// Uma ida e volta à conta (`AccountSync`). Chamada no meio de outra, a que está correndo dá mais uma volta no fim.
    func sync() async {
        guard record != nil, cloud != nil, !erasing else { return }
        if let running {
            again = true
            await running.value
            return
        }
        let task = Task { await self.goAndBack() }
        running = task
        await task.value
        if running == task { running = nil }
    }

    private func goAndBack() async {
        guard let cloud else { return }
        isSyncing = true
        defer { isSyncing = false }
        repeat {
            again = false
            let filesBefore = UserPhotoFiles.saved
            let result = await AccountSync.run(
                cloud: cloud, base: record?.base, joining: record?.joining ?? false,
                photosHere: { UserPhotoFiles.saved },
                join: { base, remote in await self.join(remote, base: base) },
                keep: { base in await self.keep(base) },
                progress: { left in await self.show(photosLeft: left) })
            let arrived = UserPhotoFiles.saved.subtracting(filesBefore)
            if !arrived.isEmpty { model?.photosArrived(arrived) }
            // Saiu da conta, ou pediu para apagar, enquanto isto corria.
            guard record != nil, !Task.isCancelled else { return }
            if result.accountGone {
                leave()
                closedElsewhere = true
                return
            }
            if let base = result.base { record?.base = base }
            if result.saved {
                record?.lastSync = Date()
                record?.joining = false // também quando não havia nada a juntar
            }
            problem = result.problem
            photosLeft = result.photosLeft
            keep()
        } while again && problem == nil
    }

    /// Junta o que veio da conta com o estado deste momento e já aplica (tudo na linha principal, sem nada no meio).
    private func join(_ remote: AppSnapshot?, base: AccountBase?) -> AppSnapshot {
        guard let model, record != nil else { return (remote ?? AppSnapshot()).forAccount }
        if let remote {
            if !remote.goals.isEmpty || !remote.boards.isEmpty { foundSaved = true }
            let merged = SnapshotMerge.merge(base: base?.snapshot, local: model.snapshot, remote: remote)
            if merged != model.snapshot { model.adopt(merged) }
        }
        return model.snapshot.forAccount
    }

    /// A 1ª chamada vem logo depois de o pacote chegar (`AccountSync.trip`); as seguintes, a cada leva de fotos.
    private func show(photosLeft left: Int) {
        photosLeft = left
        packageArrived()
        model?.photosMoved()
    }

    /// O novo ponto de partida, gravado na hora: se o app fechar no meio das fotos, a próxima vez continua daqui.
    private func keep(_ base: AccountBase) {
        guard record != nil else { return }
        record?.base = base
        record?.joining = false
        keep()
    }

    /// Grava com a mesma proteção do resto dos dados do app. Só com as metas deste iPhone já gravadas: um ponto de partida mais
    /// novo que elas faria o que falta aqui parecer apagado por ela, e sumiria da conta.
    private func keep() {
        if let record, model?.isStored ?? true { write(record) }
    }

    private func write(_ record: Record) {
        guard let file, let data = try? JSONEncoder().encode(record) else { return }
        try? FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
    }
}
