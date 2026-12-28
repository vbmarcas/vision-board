import Foundation

// Rodada 9 (decisão 55): a conta do Lumea.
//
// A pessoa entra com a conta da Apple, e o que ela fez no app fica guardado no iCloud dela (banco privado do CloudKit).
// Não há servidor nosso: nós não recebemos nome, e-mail, metas nem fotos. A conta é opcional (regra 5.1.1(v) da Apple).
//
// Aqui fica tudo o que dá para testar sem iPhone: o que vai para a conta, como juntar dois aparelhos sem perder nada e a
// ordem das etapas. O iCloud de verdade fica no app (`CloudKitAccount`), atrás do protocolo `AccountCloud`.

// MARK: - O que vai para a conta

extension AppSnapshot {
    /// O pacote como vai para a conta: sem o que só vale neste iPhone (o álbum ligado, a assinatura, o início pela metade,
    /// o código desta instalação e o endereço de cada foto na galeria).
    public var forAccount: AppSnapshot {
        var copy = self
        copy.settings.installationID = AppSnapshot.noInstallation
        copy.settings.lastKnownSubscription = nil
        copy.settings.onboarding = nil
        copy.settings.iCloudSync = false
        copy.linkedAlbum = nil
        for i in copy.userPhotos.indices { copy.userPhotos[i].assetID = nil }
        return copy
    }

    /// O contrário: o pacote que veio da conta, com o que é deste iPhone de volta.
    public func keepingLocalParts(of local: AppSnapshot) -> AppSnapshot {
        var result = self
        result.settings.installationID = local.settings.installationID
        result.settings.lastKnownSubscription = local.settings.lastKnownSubscription
        result.settings.onboarding = result.settings.onboardingDone ? nil : local.settings.onboarding
        result.settings.iCloudSync = local.settings.iCloudSync
        result.linkedAlbum = local.linkedAlbum
        let assets = Dictionary(local.userPhotos.map { ($0.id, $0.assetID) }, uniquingKeysWith: { a, _ in a })
        for i in result.userPhotos.indices { result.userPhotos[i].assetID = assets[result.userPhotos[i].id] ?? nil }
        return result
    }

    private static let noInstallation = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0))

    /// Como um app recém-instalado: nada dela aqui.
    public var isBlank: Bool {
        !settings.onboardingDone && dreams.isEmpty && goals.isEmpty && boards.isEmpty && userPhotos.isEmpty
    }
}

// MARK: - Juntar dois aparelhos

/// Junta o que está neste iPhone com o que está na conta, comparando os dois com o último ponto em que eram iguais
/// (`base`). Regras:
/// - só um lado mudou: vale o que mudou;
/// - criado em um lado só: fica;
/// - apagado em um lado e sem mudança no outro: sai. Apagado em um e mudado no outro: fica (nada do que ela escreveu
///   some sem ela pedir);
/// - a mesma coisa mudada nos dois: campo a campo; no mesmo campo, vale este iPhone. As marcações dos hábitos se somam.
/// - sem `base` (a primeira vez neste iPhone): os dois se somam. O mesmo quando o app daqui está em branco: um iPhone que
///   perdeu os dados recebe tudo de volta e nunca apaga a conta.
public enum SnapshotMerge {
    public static func merge(base: AppSnapshot?, local: AppSnapshot, remote: AppSnapshot) -> AppSnapshot {
        let old = (local.isBlank ? AppSnapshot() : base ?? AppSnapshot()).forAccount
        let here = local.forAccount
        let there = remote.forAccount
        var result = here

        result.dreams = items(old.dreams, here.dreams, there.dreams) { _, mine, _ in mine }
        result.goals = items(old.goals, here.goals, there.goals, both: goal)
        result.boards = items(old.boards, here.boards, there.boards, both: board)
        result.userPhotos = items(old.userPhotos, here.userPhotos, there.userPhotos, both: photo)
        result.log = log(here.log, there.log)
        result.focus = pick(old.focus, here.focus, there.focus)
        result.lastGeneration = [here.lastGeneration, there.lastGeneration].compactMap { $0 }.max()
        result.settings = settings(old.settings, here.settings, there.settings)
        mergeSamePhotos(&result, mine: Set(here.userPhotos.map(\.id)))
        return result.keepingLocalParts(of: local)
    }

    /// Três versões de um valor só.
    static func pick<T: Equatable>(_ old: T, _ here: T, _ there: T) -> T { here == old ? there : here }

    /// Três versões de uma lista de coisas com id. A ordem deste iPhone vem primeiro.
    static func items<T: Identifiable & Equatable>(_ old: [T], _ here: [T], _ there: [T],
                                                   both: (T?, T, T) -> T) -> [T] {
        func index(_ list: [T]) -> [T.ID: T] { Dictionary(list.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a }) }
        let before = index(old), theirs = index(there), mine = index(here)
        var result: [T] = []
        for item in here {
            let base = before[item.id]
            if let other = theirs[item.id] {
                if item == other || other == base { result.append(item) }
                else if item == base { result.append(other) }
                else { result.append(both(base, item, other)) }
            } else if item != base {
                result.append(item) // nova aqui, ou apagada lá e mudada aqui
            }
        }
        for item in there where mine[item.id] == nil && item != before[item.id] { result.append(item) }
        return result
    }

    // MARK: A mesma coisa mudada nos dois lados

    private static func goal(_ base: Goal?, _ here: Goal, _ there: Goal) -> Goal {
        var result = here
        if let base {
            result.dreamID = pick(base.dreamID, here.dreamID, there.dreamID)
            result.area = pick(base.area, here.area, there.area)
            result.text = pick(base.text, here.text, there.text)
            result.nickname = pick(base.nickname, here.nickname, there.nickname)
            result.priorityRank = pick(base.priorityRank, here.priorityRank, there.priorityRank)
            result.targetDate = pick(base.targetDate, here.targetDate, there.targetDate)
            result.concludedOn = pick(base.concludedOn, here.concludedOn, there.concludedOn)
        }
        let old = base?.plan ?? ActionPlan()
        result.plan.oneTimeActions = items(old.oneTimeActions, here.plan.oneTimeActions, there.plan.oneTimeActions) { _, a, b in
            var a = a
            a.isDone = a.isDone || b.isDone
            return a
        }
        result.plan.recurringActions = items(old.recurringActions, here.plan.recurringActions, there.plan.recurringActions,
                                             both: habit)
        result.plan.milestones = items(old.milestones, here.plan.milestones, there.plan.milestones) { _, a, b in
            var a = a
            a.isReached = a.isReached || b.isReached
            return a
        }
        return result
    }

    /// As marcações dos dois aparelhos se somam: cada dia fica com o que tinha, mais o que cada lado marcou ou desmarcou.
    private static func habit(_ base: RecurringAction?, _ here: RecurringAction, _ there: RecurringAction) -> RecurringAction {
        func count(_ action: RecurringAction?) -> [DayKey: Int] {
            (action?.completions ?? []).reduce(into: [:]) { $0[$1, default: 0] += 1 }
        }
        let old = count(base), mine = count(here), theirs = count(there)
        var days: [DayKey] = []
        for day in Set(mine.keys).union(theirs.keys) {
            let a = mine[day] ?? 0, b = theirs[day] ?? 0
            let total = base == nil ? max(a, b) : max(0, a + b - (old[day] ?? 0))
            days += Array(repeating: day, count: total)
        }
        let frequency = base.map { pick($0.frequency, here.frequency, there.frequency) } ?? here.frequency
        return RecurringAction(
            id: here.id,
            title: base.map { pick($0.title, here.title, there.title) } ?? here.title,
            frequency: frequency,
            timesPerPeriod: base.map { pick($0.timesPerPeriod, here.timesPerPeriod, there.timesPerPeriod) } ?? here.timesPerPeriod,
            amountPerOccurrence: base.map { pick($0.amountPerOccurrence, here.amountPerOccurrence, there.amountPerOccurrence) }
                ?? here.amountPerOccurrence,
            targetTotal: base.map { pick($0.targetTotal, here.targetTotal, there.targetTotal) } ?? here.targetTotal,
            completions: days.sorted(),
            when: base.map { pick($0.when, here.when, there.when) } ?? here.when)
    }

    private static func board(_ base: Board?, _ here: Board, _ there: Board) -> Board {
        guard let base else { return here }
        var result = here
        // As fotos e o formato andam juntos; o resto, campo a campo.
        if here.photos == base.photos && here.layout == base.layout {
            result.photos = there.photos
            result.layout = there.layout
            result.areas = there.areas
        }
        result.affirmation = pick(base.affirmation, here.affirmation, there.affirmation)
        result.title = pick(base.title, here.title, there.title)
        result.isPinned = pick(base.isPinned, here.isPinned, there.isPinned)
        result.isHidden = pick(base.isHidden, here.isHidden, there.isHidden)
        result.goalIDs = pick(base.goalIDs, here.goalIDs, there.goalIDs)
        return result
    }

    /// A área que ela escolheu à mão vale mais que a do motor.
    private static func photo(_ base: UserPhoto?, _ here: UserPhoto, _ there: UserPhoto) -> UserPhoto {
        there.isChosenByHand && !here.isChosenByHand ? there : here
    }

    private static func log(_ here: DailyBoardLog, _ there: DailyBoardLog) -> DailyBoardLog {
        var result = there
        for pick in here.picks { result.record(pick) }
        return result
    }

    private static func settings(_ old: AppSettings, _ here: AppSettings, _ there: AppSettings) -> AppSettings {
        var result = here
        result.aiConsent = pick(old.aiConsent, here.aiConsent, there.aiConsent)
        result.onboardingDone = here.onboardingDone || there.onboardingDone
        result.notifications = pick(old.notifications, here.notifications, there.notifications)
        result.reviewWeekday = pick(old.reviewWeekday, here.reviewWeekday, there.reviewWeekday)
        result.lastReviewWeek = [here.lastReviewWeek, there.lastReviewWeek].compactMap { $0 }.max()
        result.boardPhotos = pick(old.boardPhotos, here.boardPhotos, there.boardPhotos)
        result.rotateOnlyFavorites = pick(old.rotateOnlyFavorites, here.rotateOnlyFavorites, there.rotateOnlyFavorites)
        result.faithImages = pick(old.faithImages, here.faithImages, there.faithImages)
        result.yearAreas = pick(old.yearAreas, here.yearAreas, there.yearAreas)
        result.accountPhotos = pick(old.accountPhotos, here.accountPhotos, there.accountPhotos)
        // Os consertos de versão rodam de novo se um dos lados ainda não passou por eles.
        result.areaFixVersion = min(here.areaFixVersion, there.areaFixVersion)
        result.photoEngineVersion = min(here.photoEngineVersion, there.photoEngineVersion)
        return result
    }

    /// A mesma foto trazida nos dois aparelhos antes de a conta existir (mesmo arquivo, ids diferentes) fica uma vez só,
    /// de preferência a deste iPhone, que já tem o arquivo. Os murais passam a apontar para a que ficou.
    private static func mergeSamePhotos(_ snapshot: inout AppSnapshot, mine: Set<UUID>) {
        var kept: [String: Int] = [:]
        var replaced: [String: String] = [:]
        var photos: [UserPhoto] = []
        let ordered = snapshot.userPhotos.filter { mine.contains($0.id) } + snapshot.userPhotos.filter { !mine.contains($0.id) }
        for photo in ordered {
            guard let hash = photo.sourceHash, let i = kept[hash] else {
                if let hash = photo.sourceHash { kept[hash] = photos.count }
                photos.append(photo)
                continue
            }
            // Duas cópias que já eram dela no mesmo aparelho não são assunto da conta.
            guard !mine.contains(photo.id) else { photos.append(photo); continue }
            replaced[photo.photoID] = photos[i].photoID
            if photo.isChosenByHand && !photos[i].isChosenByHand { photos[i].chooseByHand(photo.area) }
        }
        guard !replaced.isEmpty else { return }
        snapshot.userPhotos = photos
        for b in snapshot.boards.indices {
            for p in snapshot.boards[b].photos.indices {
                if let id = replaced[snapshot.boards[b].photos[p].id] { snapshot.boards[b].photos[p].id = id }
            }
        }
    }
}

// MARK: - As fotos dela na conta

/// Que cópias de fotos sobem, descem ou saem da conta.
public struct AccountPhotoPlan: Sendable, Equatable {
    public var upload: [UUID]
    public var download: [UUID]
    public var remove: [UUID]

    public var isEmpty: Bool { upload.isEmpty && download.isEmpty && remove.isEmpty }

    /// - `here`: as fotos com arquivo neste iPhone. `inAccount`: as que já estão na conta.
    /// - `keepsPhotos` desligado ("Guardar também as minhas fotos"): nada sobe, e a cópia da conta sai quando o arquivo já
    ///   está neste iPhone. A que só existe na conta desce antes.
    public init(photos: [UserPhoto], here: Set<UUID>, inAccount: Set<UUID>, keepsPhotos: Bool) {
        let wanted = photos.map(\.id)
        let known = Set(wanted)
        upload = keepsPhotos ? wanted.filter { here.contains($0) && !inAccount.contains($0) } : []
        download = wanted.filter { !here.contains($0) && inAccount.contains($0) }
        remove = inAccount.filter { !known.contains($0) || (!keepsPhotos && here.contains($0)) }
            .sorted { $0.uuidString < $1.uuidString }
    }
}

// MARK: - Guardar na conta

/// O que deu errado ao guardar na conta. As telas dizem o que fazer em cada caso.
public enum AccountProblem: String, Error, Codable, Sendable, Equatable {
    /// O iPhone está sem iCloud, ou com o iCloud bloqueado.
    case noICloud
    /// O iCloud da pessoa está sem espaço.
    case full
    /// Sem internet, ou o iCloud fora do ar por um momento. O app tenta de novo sozinho.
    case offline
    /// Outro aparelho gravou com uma versão mais nova do app.
    case needsUpdate
    /// O pacote da conta não abriu. O app nunca grava por cima dele.
    case unreadable
    case other
}

/// Os sinais do iCloud que o motor resolve sozinho.
public enum AccountSignal: Error, Sendable, Equatable {
    /// O lugar da conta não existe: nunca foi criado, ou foi apagado.
    case missing
    /// Outro aparelho gravou depois da leitura: ler de novo e juntar.
    case changed
}

/// O que está na conta agora.
public struct AccountPackage: Sendable, Equatable {
    /// Sorteado quando a conta nasce. Se mudar, é outra conta: nada deste iPhone é apagado por causa dela.
    public var accountID: UUID
    public var data: Data
    /// As fotos com cópia na conta.
    public var photos: Set<UUID>
    /// A versão da gravação, para não passar por cima de outro aparelho.
    public var tag: String

    public init(accountID: UUID, data: Data, photos: Set<UUID>, tag: String) {
        self.accountID = accountID
        self.data = data
        self.photos = photos
        self.tag = tag
    }
}

/// O último ponto em que este iPhone e a conta estavam iguais.
public struct AccountBase: Codable, Sendable, Equatable {
    public var accountID: UUID
    public var snapshot: AppSnapshot
    public var photos: Set<UUID>

    public init(accountID: UUID, snapshot: AppSnapshot, photos: Set<UUID>) {
        self.accountID = accountID
        self.snapshot = snapshot
        self.photos = photos
    }
}

/// O que aconteceu com um pedido de fotos.
public struct AccountPhotoFetch: Sendable, Equatable {
    /// As que chegaram e já estão na pasta do app.
    public var came: Set<UUID>
    /// As que o iCloud garante que não tem. Qualquer outra falha fica de fora das duas listas: a foto continua na lista da conta
    /// e o app tenta de novo depois (pode ser a única cópia que existe).
    public var missing: Set<UUID>

    public init(came: Set<UUID> = [], missing: Set<UUID> = []) {
        self.came = came
        self.missing = missing
    }
}

/// O lugar da conta. No app é o iCloud da pessoa; nos testes, um de mentira.
/// Os erros são `AccountProblem` ou `AccountSignal`.
public protocol AccountCloud: Sendable {
    /// O pacote guardado; `nil` quando o lugar existe e está vazio. Lança `.missing` quando o lugar não existe.
    func load() async throws -> AccountPackage?
    func create() async throws
    /// Grava por cima da versão `tag` (`nil`: a primeira). Lança `.changed` se a conta mudou depois da leitura.
    func store(_ data: Data, accountID: UUID, photos: Set<UUID>, replacing tag: String?) async throws -> String
    /// Sobe as cópias e devolve as que foram.
    func sendPhotos(_ ids: [UUID]) async throws -> Set<UUID>
    /// Traz as cópias para a pasta do app.
    func fetchPhotos(_ ids: [UUID]) async throws -> AccountPhotoFetch
    func removePhotos(_ ids: [UUID]) async throws
    /// Apaga tudo o que o Lumea guardou na conta.
    func eraseAll() async throws
}

public struct AccountSyncResult: Sendable, Equatable {
    /// O novo ponto de partida; `nil` se nem o pacote chegou à conta.
    public var base: AccountBase?
    public var problem: AccountProblem?
    /// Fotos que ainda faltam subir ou descer.
    public var photosLeft: Int
    /// A conta foi apagada em outro aparelho (ou nos Ajustes): sair dela aqui, sem mexer no que está no iPhone.
    public var accountGone: Bool

    public init(base: AccountBase?, problem: AccountProblem? = nil, photosLeft: Int = 0, accountGone: Bool = false) {
        self.base = base
        self.problem = problem
        self.photosLeft = photosLeft
        self.accountGone = accountGone
    }
}

/// Uma ida e volta à conta: ler, juntar, gravar o pacote e, por último, as fotos.
public enum AccountSync {
    static let attempts = 4
    static let photosPerTrip = 5

    /// - `join`: recebe o pacote da conta (`nil`: vazia), junta com o deste iPhone na hora, já aplica e devolve o que vai
    ///   para a conta (`forAccount`). Quem junta é o app, na linha principal, com o estado daquele momento.
    /// - `photosHere`: as fotos com arquivo neste iPhone. `progress`: quantas fotos faltam.
    public static func run(cloud: any AccountCloud, base: AccountBase?,
                           photosHere: @Sendable () async -> Set<UUID>,
                           join: @Sendable (AppSnapshot?) async -> AppSnapshot,
                           progress: @Sendable (Int) async -> Void = { _ in }) async -> AccountSyncResult {
        for _ in 0..<attempts {
            do {
                return try await trip(cloud, base, photosHere, join, progress)
            } catch AccountSignal.changed {
                continue // outro aparelho gravou no meio: lê de novo
            } catch AccountSignal.missing {
                return AccountSyncResult(base: base, accountGone: true) // apagada no meio do caminho
            } catch let problem as AccountProblem {
                return AccountSyncResult(base: base, problem: problem)
            } catch {
                return AccountSyncResult(base: base, problem: error is CancellationError ? .offline : .other)
            }
        }
        return AccountSyncResult(base: base, problem: .offline)
    }

    private static func trip(_ cloud: any AccountCloud, _ base: AccountBase?,
                             _ photosHere: @Sendable () async -> Set<UUID>,
                             _ join: @Sendable (AppSnapshot?) async -> AppSnapshot,
                             _ progress: @Sendable (Int) async -> Void) async throws -> AccountSyncResult {
        var package: AccountPackage?
        do {
            package = try await cloud.load()
        } catch AccountSignal.missing {
            // Já havia conta e o lugar sumiu: ela foi apagada. Nunca criar de novo sozinho.
            guard base == nil else { return AccountSyncResult(base: base, accountGone: true) }
            try await cloud.create()
        }
        if let base, package?.accountID != base.accountID { return AccountSyncResult(base: base, accountGone: true) }

        var remote: AppSnapshot?
        if let package {
            switch AppSnapshot.decode(package.data) {
            case .loaded(let saved): remote = saved
            case .empty: remote = nil
            case .newerVersion: throw AccountProblem.needsUpdate
            case .unreadable: throw AccountProblem.unreadable
            }
        }
        try Task.checkCancellation()

        // 1. O pacote: metas, murais e escolhas. É pequeno e o mais importante.
        let merged = await join(remote)
        let data = merged.encoded()
        let accountID = package?.accountID ?? UUID()
        var inAccount = package?.photos ?? []
        var tag = package?.tag
        if package == nil || remote?.forAccount != merged {
            tag = try await cloud.store(data, accountID: accountID, photos: inAccount, replacing: tag)
        }
        var result = AccountSyncResult(base: AccountBase(accountID: accountID, snapshot: merged, photos: inAccount))

        // 2. As fotos, aos poucos: primeiro as que faltam aqui, depois as que faltam lá.
        let plan = AccountPhotoPlan(photos: merged.userPhotos, here: await photosHere(), inAccount: inAccount,
                                    keepsPhotos: merged.settings.accountPhotos)
        guard !plan.isEmpty else { return result }
        var left = plan.download.count + plan.upload.count
        await progress(left)
        do {
            for group in plan.download.inGroups(of: photosPerTrip) {
                try Task.checkCancellation()
                let result = try await cloud.fetchPhotos(group)
                // Estava na lista e não na conta: o aparelho que tem o arquivo sobe de novo.
                inAccount.subtract(result.missing)
                left -= result.came.count + result.missing.count
                await progress(left)
            }
            for group in plan.upload.inGroups(of: photosPerTrip) {
                try Task.checkCancellation()
                let sent = try await cloud.sendPhotos(group)
                inAccount.formUnion(sent)
                left -= sent.count
                await progress(left)
            }
            if !plan.remove.isEmpty {
                try await cloud.removePhotos(plan.remove)
                inAccount.subtract(plan.remove)
            }
        } catch let problem as AccountProblem {
            result.problem = problem
        } catch is CancellationError {
            result.problem = .offline
        }
        result.photosLeft = max(0, left)
        if left > 0 && result.problem == nil { result.problem = .other } // alguma foto não foi ou não veio: tenta de novo depois
        // 3. A lista das fotos que chegaram, mesmo quando faltou alguma.
        if inAccount != package?.photos ?? [] {
            _ = try await cloud.store(data, accountID: accountID, photos: inAccount, replacing: tag)
            result.base?.photos = inAccount
        }
        return result
    }
}

extension Array {
    /// Em grupos de até `size`, na ordem.
    func inGroups(of size: Int) -> [[Element]] {
        stride(from: 0, to: count, by: Swift.max(1, size)).map { Array(self[$0..<Swift.min($0 + Swift.max(1, size), count)]) }
    }
}
