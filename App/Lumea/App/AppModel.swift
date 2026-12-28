import Foundation
import Observation
import Photos
import UserNotifications
import WidgetKit
import LumeaCore

/// Estado do app e as regras do LumeaCore ligadas às telas.
@MainActor
@Observable
final class AppModel {
    var snapshot: AppSnapshot
    /// Dia de hoje (fixo em 11/12/2026 no modo de demonstração, igual aos esboços).
    private(set) var today: DayKey
    let language: AILanguage
    /// Fotos por subtema: as do pacote embutido onde houver, os gradientes no resto (rodada 5a).
    let baseCatalog: SubthemeCatalog
    /// O catálogo do motor, com as fotos da pessoa na frente nas áreas delas; com "Só as minhas fotos"
    /// (rodada 6b), só as dela ou, sem nenhuma, os gradientes.
    var catalog: SubthemeCatalog { catalog(for: snapshot.settings.boardPhotos) }

    private func catalog(for choice: BoardPhotoChoice) -> SubthemeCatalog {
        var catalog = baseCatalog.withUserPhotos(snapshot.userPhotos, choice: choice)
        // Rodada 7b, tela 2b: a resposta dela sobre imagens de fé vale mais que o texto das metas.
        catalog.faithChoice = snapshot.settings.faithImages
        return catalog
    }
    let blockCatalog: BlockCatalog
    let isDemo: Bool
    private let store: SnapshotStore?
    /// O que está na tela já está gravado neste iPhone. A conta só anda para a frente com isso (`AccountService.keep`).
    @ObservationIgnored private(set) var isStored: Bool
    /// Aba pedida por um widget ou pelo toque numa notificação (a barra de abas lê e limpa).
    var requestedTab: AppTab?
    /// Compra e direito de uso (StoreKit 2).
    let subscriptions = StoreService()
    /// A conta opcional: login com a Apple e o iCloud da própria pessoa (rodada 9, decisão 55).
    let account: AccountService
    /// Permissões de verdade (rodada 4). `nil` = ainda não perguntou ao sistema.
    private(set) var remindersStatus: UNAuthorizationStatus?
    private(set) var photosStatus: PHAuthorizationStatus?
    /// Os vetores das fotos dela (item 54.3), num arquivo do app; carregados na primeira vez que precisa.
    @ObservationIgnored private var photoVectorsCache: [UUID: PhotoVector]?
    /// Sobe quando a chave de teste muda, para as telas lerem de novo (fica fora do `#if`: o `@Observable` só
    /// acompanha propriedades guardadas, e a chave é calculada).
    private var testPlanTick = 0

    #if DEBUG || PERSONAL
    /// Rodada 7a, item 51: "Plano completo (teste)", só nos builds de desenvolvimento (Debug pelo Xcode e Personal,
    /// o do iPhone dela). O Archive (Release, o envio à Apple) não define DEBUG nem PERSONAL: a chave nem existe lá.
    /// 21/12: começa LIGADA. Na versão de teste tudo vem liberado; desligar serve só para ver o app como no grátis.
    /// Chave nova (a antiga, "lumea.teste.planoCompleto", começava desligada), para a instalação atual já abrir liberada.
    static let testPlanKey = "lumea.teste.tudoLiberado"
    var fullPlanForTesting: Bool {
        get {
            _ = testPlanTick
            return UserDefaults.standard.object(forKey: AppModel.testPlanKey) as? Bool ?? true
        }
        set {
            UserDefaults.standard.set(newValue, forKey: AppModel.testPlanKey)
            testPlanTick += 1
            recordTodayBoard()
            publishForWidgets()
        }
    }
    #endif

    init(snapshot: AppSnapshot, today: DayKey, language: AILanguage, isDemo: Bool, store: SnapshotStore?,
         account: AccountService? = nil) {
        // Murais guardados com gradientes ganham as fotos do pacote (mesmo subtema; sempre a mesma troca).
        var snapshot = snapshot
        // Com "Só as minhas fotos" (rodada 6b), o pacote nunca entra.
        if snapshot.settings.boardPhotos != .onlyMine {
            snapshot.boards = PhotoLibrary.pack.replacingPlaceholders(in: snapshot.boards)
        }
        self.snapshot = snapshot
        self.today = today
        self.language = language
        self.isDemo = isDemo
        self.store = store
        self.isStored = store != nil
        self.account = account ?? AccountService(cloud: nil)
        self.baseCatalog = PhotoLibrary.pack.catalog(fallback: DemoContent.subthemeCatalog)
        self.blockCatalog = DemoContent.blockCatalog
        self.account.model = self
    }

    /// Monta o app: demonstração (argumento `-demo`) ou o pacote salvo no aparelho.
    static func make() -> AppModel {
        let language = AILanguage(languageCode: Locale.preferredLanguages.first ?? "pt-BR")
        if DemoLaunch.isDemo {
            let inOnboarding = DemoLaunch.screen?.onboardingScreen != nil
            var snapshot = DemoContent.snapshot(language: language, onboardingDone: !inOnboarding)
            if DemoLaunch.screen == .reviewAdjust {
                // Foto dos ajustes: uma semana com 1 treino de 3, para aparecer a sugestão (2x) com Aceitar e Manter.
                if let gi = snapshot.goals.firstIndex(where: { $0.id == DemoContent.trainGoalID }) {
                    snapshot.goals[gi].plan.recurringActions[0].unmarkDone(inPeriodOf: DemoContent.today)
                }
            }
            return AppModel(snapshot: snapshot, today: DemoContent.today, language: language, isDemo: true,
                            store: nil, account: DemoLaunch.account)
        }
        let store = try? SnapshotStore(inMemory: false)
        var snapshot = AppSnapshot()
        let account = AccountService.make()
        if let store, case .loaded(let saved) = store.load() { snapshot = saved } else { account.forgetBase() }
        let today = DayKey(date: Date(), calendar: Calendar.current)
        return AppModel(snapshot: snapshot, today: today, language: language, isDemo: false,
                        store: store, account: account)
    }

    func save() {
        isStored = store?.save(snapshot) ?? false
        // Durante o onboarding, só o snapshot: os widgets recebem tudo de uma vez no `finishOnboarding()`
        // (cada ficha e cada toque grava as respostas).
        if snapshot.settings.onboardingDone {
            publishForWidgets()
            account.snapshotChanged()
        }
    }

    // MARK: - Abrir o app (rodada 4)

    /// Ao abrir: loja, widgets, lembretes e álbum. Nada disso no modo de demonstração (fotos das telas).
    func start() async {
        guard !isDemo else { return }
        subscriptions.onChange = { [weak self] status in self?.remember(status) }
        // Ao lado do resto: um álbum grande leva minutos, e o aviso do fim do teste depende do que a loja diz.
        let shop = Task { await subscriptions.start() }
        if erasePending { await eraseEverythingHere() } else { await becameActive() }
        await shop.value
    }

    /// Voltou para o app (ou abriu): o dia pode ter mudado, e a pessoa pode ter mexido nos Ajustes.
    func becameActive() async {
        guard !isDemo else { return }
        // Fora da fila: a internet pode demorar, e nada do que vem a seguir depende da conta.
        Task { await account.becameActive() }
        today = DayKey(date: Date(), calendar: Calendar.current)
        if remountForMyPhotos() { save() }
        recordTodayBoard()
        publishForWidgets()
        await refreshPermissions()
        // A pessoa pode ter desligado a renovação nos Ajustes: a loja é lida de novo (o aviso do teste depende disso).
        // Na 1ª abertura a loja ainda não respondeu; o `start()` cuida dela.
        if subscriptions.status != nil { await subscriptions.refresh() }
        await refreshReminders()
        // Por último: as fotos novas do álbum ligado podem levar alguns segundos e não atrasam o resto.
        await syncLinkedAlbum()
        // Rodada 6b, item 47: uma vez depois da atualização, organiza as fotos sem área e conserta os murais.
        if snapshot.settings.areaFixVersion < AreaBoards.fixVersion { await applyAreaFix() }
        // Rodada 7a, item 54: uma vez, as fotos já importadas passam pelo motor novo (nunca as escolhidas à mão).
        if snapshot.settings.photoEngineVersion < PhotoAreaEngine.version { await reclassifyPhotos() }
    }

    #if DEBUG || PERSONAL
    /// "Começar do zero (teste)" (Você, 22/12): o app volta ao estado de recém-instalado, para ela testar o início
    /// quantas vezes quiser sem apagar o app e instalar de novo pelo Mac.
    /// - Sai tudo o que o app guarda: respostas, metas, murais, as cópias das fotos dela (a galeria do iPhone não
    ///   muda), o álbum ligado, os lembretes agendados e o que o widget lê.
    /// - Fica a chave "Tudo liberado (teste)", para dar para ver o início também como no plano grátis. As permissões
    ///   só o iPhone muda.
    /// - O álbum Lumea do Fotos fica como está. Ao tocar de novo em "Criar o álbum", o app o reaproveita e tira
    ///   dele as imagens antigas (`LockAlbumMirror`).
    func startOver() async { await eraseEverythingHere() }
    #endif

    /// "Apagar também o que está neste iPhone", com a conta já apagada do iCloud. Fica marcado até acontecer: se o app fechar
    /// na tela que explica o último passo, ele termina ao abrir (`start`).
    private static let erasePendingKey = "lumea.conta.apagarAqui"
    var erasePending: Bool {
        get { !isDemo && UserDefaults.standard.bool(forKey: Self.erasePendingKey) }
        set { if !isDemo { UserDefaults.standard.set(newValue, forKey: Self.erasePendingKey) } }
    }

    /// Deixa o app como recém-instalado. Usado por "Começar do zero (teste)" e por "Apagar conta", com "Apagar também o que
    /// está neste iPhone". Se houver conta, sai dela antes: apagar aqui não apaga o que está no iCloud (isso é o
    /// `AccountService.deleteAccount`).
    func eraseEverythingHere() async {
        guard !isDemo else { return }
        await account.forget()
        store?.eraseAll()
        UserPhotoFiles.deleteAll()
        PhotoVectorStore.deleteAll()
        let defaults = UserDefaults.standard
        for key in Array(defaults.dictionaryRepresentation().keys) {
            // Só as chaves do app: o idioma escolhido nos Ajustes do iPhone também mora aqui.
            let isOurs = ["lumea.", "metas.", "murais."].contains(where: { key.hasPrefix($0) })
            // As chaves das versões de teste ficam como ela deixou.
            if isOurs && !key.hasPrefix("lumea.teste.") { defaults.removeObject(forKey: key) }
        }
        photoVectorsCache = nil
        photoSorting = nil
        lockAlbumCount = nil
        requestedTab = nil
        lastGenerateChoice = nil
        snapshot = AppSnapshot()
        save()
        // O mesmo da 1ª abertura: widgets vazios, lembretes refeitos e as versões do motor de fotos em dia (sem isso,
        // o app organizaria de novo todas as fotos que ela trouxer no início).
        await becameActive()
    }

    // MARK: - Conta (rodada 9)

    /// Sobe quando chegam cópias de fotos pela conta: as telas desenham de novo as que estavam sem imagem.
    private(set) var photosTick = 0

    func photosMoved() { photosTick += 1 }

    /// Os murais com estas fotos ganham a imagem certa também no widget.
    func photosArrived(_ ids: Set<UUID>) {
        photosTick += 1
        let names = Set(ids.map { PhotoSource.userPhotoID($0) })
        WidgetBoardImages.forget(snapshot.boards.filter { board in board.photos.contains { names.contains($0.id) } })
        publishForWidgets()
    }

    /// "Guardar também as minhas fotos" (Sua conta). Desligar tira as cópias do iCloud; as deste iPhone ficam.
    func setAccountPhotos(_ on: Bool) {
        guard !isDemo, snapshot.settings.accountPhotos != on else { return }
        snapshot.settings.accountPhotos = on
        save()
        Task { await account.sync() }
    }

    /// "Já tenho conta" trouxe metas ou murais: o início não precisa aparecer.
    func skipOnboardingAfterRestore() {
        if !snapshot.settings.onboardingDone { finishOnboarding() }
    }

    /// O pacote da conta, já junto com o deste iPhone (`SnapshotMerge`): vale na hora.
    func adopt(_ merged: AppSnapshot) {
        guard !isDemo else { return }
        let before = snapshot.userPhotos
        snapshot = merged
        isStored = store?.save(snapshot) ?? false
        tidyPhotoFiles(from: before)
        recordTodayBoard()
        publishForWidgets()
        Task { await refreshReminders() }
    }

    /// As fotos que saíram ao juntar com a conta. A que já estava lá com outro código aproveita o arquivo daqui; a que ela tirou
    /// em outro aparelho sai deste também (a galeria do iPhone não muda).
    private func tidyPhotoFiles(from before: [UserPhoto]) {
        let now = Set(snapshot.userPhotos.map(\.id))
        let gone = before.filter { !now.contains($0.id) }
        guard !gone.isEmpty else { return }
        // Sem gravar as metas, o app reabriria com as de antes: os arquivos delas ficam.
        guard isStored else { return }
        var vectors = photoVectors
        var stuck: Set<UUID> = []
        for (kept, old) in SnapshotMerge.sameFiles(gone: gone, now: snapshot.userPhotos) {
            if !UserPhotoFiles.rename(old, to: kept) { stuck.insert(old) }
            if vectors[kept] == nil { vectors[kept] = vectors[old] }
        }
        for photo in gone where !stuck.contains(photo.id) {
            vectors[photo.id] = nil
            UserPhotoFiles.delete(photo.id)
        }
        photoVectors = vectors
    }

    /// Retrato do dia no App Group para o widget, e o pedido para ele se redesenhar.
    private func publishForWidgets() {
        guard !isDemo else { return }
        // O widget e o atalho "Mural do dia" seguem o plano que vale aqui, inclusive com "Tudo liberado (teste)". Só com o que a loja
        // disse por último, o mural deles seria outro.
        var shared = snapshot
        if Plan.resolve(current: nil, lastKnown: shared.settings.lastKnownSubscription) != plan {
            shared.settings.lastKnownSubscription = plan == .paid ? .paid : .free
        }
        SharedStore.write(shared)
        WidgetBoardImages.write(snapshot.boards.filter { !$0.isHidden })
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// A loja respondeu: guarda o status e refaz os lembretes (o aviso do fim do teste depende do teste e da renovação).
    private func remember(_ status: SubscriptionStatus) {
        if snapshot.settings.lastKnownSubscription != status {
            snapshot.settings.lastKnownSubscription = status
            save()
        }
        Task { await refreshReminders() }
    }

    // MARK: - Lembretes e fotos (permissões de verdade)

    func refreshPermissions() async {
        remindersStatus = await Reminders.status()
        photosStatus = PhotoAlbum.status
        if !isDemo { lockAlbumCount = PhotoAlbum.mirroredCount }
    }

    var remindersRefused: Bool { remindersStatus == .denied }

    /// Lembretes permitidos de verdade. A tela de assinatura só promete o aviso do fim do teste com eles
    /// (`TrialReminder.willRemind`). Nas fotos, a tela "09-assinatura-sem-lembretes" mostra o outro caso.
    var remindersAllowed: Bool {
        if isDemo { return DemoLaunch.screen != .paywallNoReminders }
        return remindersStatus == .authorized || remindersStatus == .provisional || remindersStatus == .ephemeral
    }

    /// Depois da tela própria "Lembrete": o aviso do sistema.
    func askReminders() async {
        guard !isDemo else { return }
        _ = await Reminders.requestPermission()
        await refreshPermissions()
        await refreshReminders()
    }

    // MARK: Álbum Lumea (item 70, decisão 51)

    /// Quantos murais o álbum Lumea tem (`nil`: o álbum não existe ou não há acesso total). A aba Murais usa isto
    /// para dizer a verdade: "Álbum Lumea · N murais" ou "Tela de bloqueio · Configurar", nunca "ativa".
    private(set) var lockAlbumCount: Int?

    /// "Criar o álbum Lumea no Fotos" (guia da tela de bloqueio e tela 16 do onboarding).
    func createLockAlbum() async -> PhotoAlbum.CreateOutcome {
        guard !isDemo else { return .created(rotationPool.count) }
        let outcome = await PhotoAlbum.createAlbum(boards: rotationPool)
        await refreshPermissions()
        if case .created(let count) = outcome { lockAlbumCount = count }
        return outcome
    }

    /// O álbum fica igual aos murais da troca do dia. Junta as mudanças: roda quando o app vai para o segundo plano.
    func mirrorLockAlbum() async {
        guard !isDemo, lockAlbumCount != nil || PhotoAlbum.mirroredCount != nil else { return }
        lockAlbumCount = await PhotoAlbum.mirror(boards: rotationPool)
    }

    /// Sem acesso total: "Salvar os murais no Fotos", todos de uma vez. Devolve quantos gravou (`nil`: sem acesso).
    func saveBoardsToPhotos() async -> Int? {
        guard !isDemo else { return rotationPool.count }
        return await PhotoAlbum.saveAllToLibrary(rotationPool)
    }

    /// Uma vez de cada vez, e só a última de várias seguidas (girar o relógio muda o horário muitas vezes por segundo). Duas ao
    /// mesmo tempo deixariam um lembrete num horário que ela já trocou.
    func refreshReminders() async {
        guard !isDemo else { return }
        remindersTurn += 1
        let turn = remindersTurn
        let previous = remindersTask
        let task = Task {
            await previous?.value
            if turn == remindersTurn { await rescheduleReminders() }
        }
        remindersTask = task
        await task.value
    }

    @ObservationIgnored private var remindersTurn = 0
    @ObservationIgnored private var remindersTask: Task<Void, Never>?

    private func rescheduleReminders() async {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: Date())
        let now = TimeOfDay(hour: parts.hour ?? 0, minute: parts.minute ?? 0) ?? NotificationSettings.defaultTime
        var planned = NotificationPlanner.plan(today: today, now: now, settings: snapshot.settings.notifications,
                                               pool: rotationPool, goals: snapshot.goals, log: snapshot.log, focus: snapshot.focus)
        if let review = ReviewReminder.plan(today: today, now: now, settings: snapshot.settings, goals: snapshot.goals,
                                            canReview: canReview) {
            planned.append(review)
        }
        // Dia 5 do teste grátis (só com lembretes permitidos e renovação ligada; senão, nada é agendado).
        if subscriptions.status == .trial, let start = subscriptions.trialStart,
           let trial = TrialReminder.plan(trialStart: DayKey(date: start, calendar: Calendar.current),
                                          willAutoRenew: subscriptions.willAutoRenew ?? true,
                                          remindersAllowed: remindersAllowed, today: today, now: now,
                                          settings: snapshot.settings.notifications) {
            planned.append(trial)
        }
        // A loja ainda não respondeu: o aviso já agendado fica como está.
        await Reminders.reschedule(planned, language: language, keepsTrialNotice: subscriptions.status == nil)
    }

    /// Horário do lembrete da manhã (o primeiro da lista).
    func setMorningReminder(_ time: TimeOfDay) {
        var times = snapshot.settings.notifications.times
        if times.isEmpty { times = [time] } else { times[0] = time }
        setReminderTimes(times)
    }

    /// Os horários dos lembretes (Você → Lembretes): de 0 a 3 por dia. Horário escolhido por ela sempre vale, inclusive entre
    /// 22h e 7h (antes, 6h30 era aceito na tela e o lembrete nunca chegava).
    func setReminderTimes(_ times: [TimeOfDay]) {
        guard !isDemo else { return }
        let chosen = Array(times.prefix(NotificationSettings.maxPerDay))
        snapshot.settings.notifications = NotificationSettings(times: chosen,
                                                               allowQuietHours: chosen.contains(where: \.isInQuietHours))
        save()
        Task { await refreshReminders() }
    }

    /// "Lembrar de rever a semana" (Você → Lembretes, rodada 10).
    func setReviewReminder(_ on: Bool) {
        guard !isDemo, snapshot.settings.reviewReminder != on else { return }
        snapshot.settings.reviewReminder = on
        save()
        Task { await refreshReminders() }
    }

    /// Link de um widget (`lumea://hoje`, `lumea://murais`, `lumea://metas`).
    func open(_ url: URL) {
        if let tab = AppTab(link: url) { requestedTab = tab }
    }

    // MARK: - Personalização (sem IA, decisão 36)

    /// Plano de um sonho pelo motor (docs/PERSONALIZACAO.md). O texto do sonho nunca sai do iPhone.
    func makeGoal(dream: String, area: LifeArea, horizon: AIHorizon, priorityRank: Int = 1) -> Goal {
        let plan = Personalization.plan(dream: dream, area: area, horizon: horizon, language: language, today: today)
        return PlanMapper.goal(from: plan.response, area: area, dreamID: nil, today: today, priorityRank: priorityRank)
    }

    /// Murais pelo motor: fotos pelos subtemas das metas, títulos e afirmações da biblioteca.
    func makeBoards(goals: [Goal], focus: LifeArea?, quantity: Int, seed: UInt64) -> [Board] {
        BoardsMapper.planB(goals: goals, focus: focus, quantity: quantity, catalog: catalog, today: today, seed: seed,
                           language: language)
    }

    // MARK: - Plano (assinatura)

    /// Da loja agora; sem resposta dela (ou na demonstração), o último status guardado.
    var plan: Plan {
        #if DEBUG || PERSONAL
        if fullPlanForTesting && !isDemo { return .paid }
        #endif
        return Plan.resolve(current: isDemo ? nil : subscriptions.status, lastKnown: snapshot.settings.lastKnownSubscription)
    }

    var canCreateGoal: Bool { Entitlements.canCreateGoal(plan: plan, goals: snapshot.goals) }

    /// Meta nova (formulário do "+"). Respeita o limite do grátis; devolve `false` se não coube.
    @discardableResult
    func addGoal(_ goal: Goal) -> Bool {
        guard canCreateGoal else { return false }
        var goal = goal
        goal.priorityRank = (snapshot.goals.map(\.priorityRank).max() ?? 0) + 1
        snapshot.goals.append(goal)
        save()
        Task { await refreshReminders() }
        return true
    }

    // MARK: - Seu plano (rodada 8a)

    /// A meta nova do "+": o texto, o apelido e o prazo vêm do motor (como antes); os passos, só os que ela marcou.
    /// Sem marcos prontos. "Escolher depois" passa a escolha sem passos.
    func makeGoal(dream: String, horizon: AIHorizon, choice: PlanChoice) -> Goal {
        var goal = makeGoal(dream: dream, area: choice.area, horizon: horizon)
        goal.plan = PlanEngine.plan(choice, replacing: ActionPlan(), today: today)
        return goal
    }

    /// Troca os passos da meta pelos da escolha. Os que continuam guardam as marcações.
    func applyPlan(_ choice: PlanChoice, toGoal id: UUID) {
        guard !isDemo, let gi = snapshot.goals.firstIndex(where: { $0.id == id }) else { return }
        snapshot.goals[gi].plan = PlanEngine.plan(choice, replacing: snapshot.goals[gi].plan, today: today)
        save()
        Task { await refreshReminders() }
    }

    /// Editar (menu "…" da meta): o texto, o apelido, a data, a área e os passos. Sem `targetDate`, a data fica como está.
    func updateGoal(_ id: UUID, text: String, nickname: String?, targetDate: DayKey? = nil, choice: PlanChoice) {
        guard !isDemo, let gi = snapshot.goals.firstIndex(where: { $0.id == id }) else { return }
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if !clean.isEmpty { snapshot.goals[gi].text = clean }
        snapshot.goals[gi].nickname = GoalNickname.clean(nickname)
        if let targetDate { snapshot.goals[gi].targetDate = targetDate }
        snapshot.goals[gi].area = choice.area
        snapshot.goals[gi].plan = PlanEngine.plan(choice, replacing: snapshot.goals[gi].plan, today: today)
        save()
        Task { await refreshReminders() }
    }

    /// "Concluir": vai para Concluídas e deixa de contar no limite do grátis.
    func concludeGoal(_ id: UUID) {
        change(id) {
            $0.concludedOn = today
            $0.pausedOn = nil
        }
    }

    /// "Pausar" (rodada 10): sai de Hoje, dos lembretes e do widget. Nada se perde: os passos e as marcações ficam.
    func pauseGoal(_ id: UUID) { change(id) { $0.pausedOn = today } }

    /// "Retomar": volta para as metas em andamento, do ponto em que parou.
    func resumeGoal(_ id: UUID) { change(id) { $0.pausedOn = nil } }

    /// Muda uma meta, salva e refaz os lembretes.
    private func change(_ id: UUID, _ edit: (inout Goal) -> Void) {
        guard !isDemo, let gi = snapshot.goals.firstIndex(where: { $0.id == id }) else { return }
        edit(&snapshot.goals[gi])
        save()
        Task { await refreshReminders() }
    }

    /// "Reabrir" (8a.1, item 10): a meta que ela concluiu volta para as metas em andamento.
    func reopenGoal(_ id: UUID) {
        change(id) { $0.concludedOn = nil }
    }

    /// Marca ou desmarca um hábito, em Hoje e na meta aberta (8a.1, item 5). Marcado hoje: desmarca. Se o período ainda pede vez:
    /// marca. Semana ou mês completos em outro dia: o toque desfaz a última marcação.
    func toggleHabitToday(goalID: UUID, actionID: UUID) {
        guard let gi = snapshot.goals.firstIndex(where: { $0.id == goalID }),
              let ai = snapshot.goals[gi].plan.recurringActions.firstIndex(where: { $0.id == actionID }) else { return }
        if snapshot.goals[gi].plan.recurringActions[ai].completions.contains(today)
            || !snapshot.goals[gi].plan.recurringActions[ai].markDone(on: today) {
            snapshot.goals[gi].plan.recurringActions[ai].unmarkDone(inPeriodOf: today)
        }
        save()
        // O lembrete de mais tarde diz o passo que falta, não o que ela acabou de marcar.
        Task { await refreshReminders() }
    }

    /// "Apagar": sai das listas, dos lembretes e do widget. Os murais dela continuam em Murais.
    func deleteGoal(_ id: UUID) {
        guard !isDemo else { return }
        snapshot.goals.removeAll { $0.id == id }
        save()
        Task { await refreshReminders() }
    }

    // MARK: - Metas e foco

    var goals: [Goal] { GoalRanking.ordered(snapshot.goals) }

    func goal(_ id: UUID) -> Goal? { snapshot.goals.first { $0.id == id } }

    /// As metas em andamento, na ordem dela.
    var activeGoals: [Goal] { goals.filter(GoalAgenda.isActive) }

    /// A meta em foco (rodada 10): a do foco do mês ou, sem foco escolhido, a primeira. A mesma do widget.
    var focusGoal: Goal? { WidgetDay.focusGoal(goals, focus: snapshot.focus, today: today) }

    /// "Deixar em foco": a meta vira a primeira (os murais dela saem mais no mural do dia), e a área dela é o foco do mês.
    func setFocus(goal id: UUID) {
        guard !isDemo, let goal = goal(id) else { return }
        snapshot.goals = GoalRanking.puttingFirst(id, in: snapshot.goals)
        snapshot.focus.setFocus(goal.area, for: today.monthKey)
        save()
        Task { await refreshReminders() }
    }

    /// "Qual o foco deste mês?" em Hoje: nos primeiros dias do mês, com mais de uma meta em andamento.
    var asksMonthFocus: Bool { snapshot.focus.asks(on: today) && activeGoals.count > 1 }

    /// Progresso mostrado na tela (o mesmo do widget). `nil`: a meta ainda não tem passos.
    func progress(of goal: Goal) -> Double? { GoalProgress.overall(goal, today: today) }

    func areaName(_ area: LifeArea) -> String { language.pick(area.name) }

    /// O nome curto, para onde o espaço é pouco: "Finanças", "Autocuidado".
    func areaShortName(_ area: LifeArea) -> String { language.pick(area.shortName) }

    // MARK: - Mural do dia (DailyBoardEngine)

    var rotationPool: [Board] {
        Entitlements.boardsInDailyRotation(plan: plan, boards: snapshot.boards, choice: snapshot.settings.boardPhotos,
                                           onlyFavorites: snapshot.settings.rotateOnlyFavorites)
    }

    var todayBoard: Board? {
        DailyBoardEngine.resolve(on: today, pool: rotationPool, goals: snapshot.goals, log: snapshot.log).result.board
    }

    /// Fixa o mural do dia no registro (o mural fica o mesmo o dia todo).
    func recordTodayBoard() {
        let resolution = DailyBoardEngine.resolve(on: today, pool: rotationPool, goals: snapshot.goals, log: snapshot.log)
        if resolution.logChanged {
            snapshot.log = resolution.log
            save()
        }
    }

    // MARK: - Passos de hoje

    /// Os passos de hoje, na ordem do dia. Os marcados hoje continuam na lista.
    var todaySteps: [GoalAgenda.Step] { GoalAgenda.today(goals, today: today) }

    /// Os passos com data nos próximos 7 dias.
    var nextDays: [GoalAgenda.Day] { GoalAgenda.week(goals, today: today) }

    /// Marca ou desmarca um passo de hoje (ou o "Desfazer" do aviso).
    func toggle(step: GoalAgenda.Step) {
        switch step.kind {
        case .recurring: toggleHabitToday(goalID: step.goalID, actionID: step.id)
        case .oneTime: toggleOneTime(goalID: step.goalID, actionID: step.id)
        }
    }

    func toggleOneTime(goalID: UUID, actionID: UUID) {
        guard let gi = snapshot.goals.firstIndex(where: { $0.id == goalID }),
              let oi = snapshot.goals[gi].plan.oneTimeActions.firstIndex(where: { $0.id == actionID }) else { return }
        let done = snapshot.goals[gi].plan.oneTimeActions[oi].isDone
        snapshot.goals[gi].plan.oneTimeActions[oi].setDone(!done, on: today)
        save()
        Task { await refreshReminders() }
    }

    // MARK: - Murais (biblioteca, rodada 7a, item 52)

    /// Os murais do filtro, os mais novos primeiro. No grátis, os bloqueados aparecem (com cadeado).
    func boards(_ filter: BoardFilter) -> [Board] { BoardLibrary.boards(snapshot.boards, filter: filter) }

    /// No grátis, o mural fora da troca do dia fica com cadeado.
    func isLocked(_ board: Board) -> Bool { BoardLibrary.isLocked(board, plan: plan, rotation: rotationPool) }

    /// O coração: favorito é o mesmo "fixar" de antes.
    func toggleFavorite(_ id: UUID) {
        guard !isDemo, let board = snapshot.boards.first(where: { $0.id == id }) else { return }
        updateBoard(BoardEditing.togglingFavorite(board))
        recordTodayBoard()
    }

    /// "Trocar só entre os favoritos" (Você → Tela de bloqueio).
    var rotateOnlyFavorites: Bool { snapshot.settings.rotateOnlyFavorites }

    /// Rodada 7b, tela 2b: "Imagens de fé nos seus murais", que dá para mudar depois em Você, em Fotos.
    /// Aparece para quem tem Espiritualidade. Vale para os murais novos; os de agora ficam como estão.
    var showsFaithChoice: Bool {
        snapshot.settings.faithImages != nil || snapshot.goals.contains { $0.area == .spirituality }
    }

    var faithImagesOn: Bool { catalog.allowsFaith(for: snapshot.goals) }

    func setFaithImages(_ on: Bool) {
        guard !isDemo, snapshot.settings.faithImages != on else { return }
        snapshot.settings.faithImages = on
        save()
    }

    func setRotateOnlyFavorites(_ on: Bool) {
        guard !isDemo, snapshot.settings.rotateOnlyFavorites != on else { return }
        snapshot.settings.rotateOnlyFavorites = on
        recordTodayBoard()
        save()
        publishForWidgets()
    }

    /// As áreas do mural: "Viagens", "Viagens + Carreira" ou, a partir de 4, "Misturado · 4 áreas".
    func areasLabel(_ board: Board) -> String? {
        let areas = BoardLibrary.areas(of: board)
        switch areas.count {
        case 0: return nil
        case 1: return areaName(areas[0])
        case 2, 3: return areas.map { areaShortName($0) }.joined(separator: " + ")
        default: return String(localized: "Misturado · \(areas.count) áreas")
        }
    }

    /// O nome do mural na grade: o título dela ou, sem ele, as áreas.
    func boardName(_ board: Board) -> String {
        if let title = board.title, !title.isEmpty { return title }
        return areasLabel(board) ?? String(localized: "Mural")
    }

    /// A linha de baixo na grade: "Mural de hoje", as áreas (quando em cima está o título) ou o dia em que ele saiu.
    func boardDetail(_ board: Board, isToday: Bool) -> String {
        if isToday { return String(localized: "Mural de hoje") }
        if board.title?.isEmpty == false, let areas = areasLabel(board) { return areas }
        return Formats.dayAndMonth(board.createdOn, language)
    }

    /// Os murais pedidos, na ordem pedida, para a tela cheia (os que ela acabou de gerar, os de uma meta).
    func viewer(_ ids: [UUID], start: UUID? = nil) -> BoardsToView? {
        let boards = ids.compactMap { id in snapshot.boards.first { $0.id == id } }
        guard let first = start ?? boards.first?.id, boards.contains(where: { $0.id == first }) else { return nil }
        return BoardsToView(boards: boards, start: first)
    }

    /// No grátis, só enquanto ela não tem nenhum (aí sai 1).
    var canGenerateBoards: Bool { Entitlements.canCreateBoard(plan: plan, boards: snapshot.boards) }
    /// Quantos quiser: do plano completo.
    var hasUnlimitedBoards: Bool { Entitlements.canUse(.readyMadeBoards, plan: plan) }

    /// O que a folha "Gerar murais" mostra depois de gerar.
    struct GenerationResult: Equatable {
        var ids: [UUID]
        /// As áreas pedidas sem nenhuma foto (com "Só as minhas fotos").
        var areasWithoutPhotos: [LifeArea]
        /// Item 71: nenhum mural saiu por ter menos de 4 fotos dela; quantas faltam.
        var missingPhotos: Int = 0
        /// Quantos ficaram de fora por sair com as mesmas fotos de outro.
        var repeated: Int = 0
    }

    /// "Gerar murais" (rodada 7a, item 53): 1 ou mais áreas (decisão 50; ou "Meu ano"), "3 murais" ou "Usar todas as minhas
    /// fotos", e o formato. Os murais novos entram na reserva do dia e vêm primeiro na aba Murais.
    /// `goals` (rodada 8b): as metas que dizem o assunto das fotos e da frase; `nil`: todas as das áreas.
    /// `photos` (rodada 10): com quais fotos sair desta vez. "Só as minhas" aqui vale para os murais novos e não mexe nos outros;
    /// misturar com as do Lumea muda também a escolha de Você (senão as do Lumea sairiam sozinhas depois). `nil`: a de Você.
    @discardableResult
    func generateBoards(areas: [LifeArea], count: BoardGeneration.Count = .three,
                        layout: BoardGeneration.LayoutChoice = .automatic, goals: [Goal]? = nil,
                        photos: BoardPhotoChoice? = nil, firstBoardInOrder: Bool = false) -> GenerationResult {
        guard !isDemo, !areas.isEmpty else { return GenerationResult(ids: [], areasWithoutPhotos: []) }
        if photos == .mixed { setBoardPhotos(.mixed) }
        let goals = goals ?? snapshot.goals
        var phrases: [LifeArea: [String]] = [:]
        for area in areas {
            // As frases das metas da área primeiro; a cada geração começa por outra, para não repetir.
            let list = BoardEditing.phraseSuggestions(for: Board(layout: .four, photos: [], goalIDs: [], createdOn: today, area: area),
                                                      goals: goals, language: language)
            let shift = list.isEmpty ? 0 : snapshot.boards.filter { $0.areas.contains(area) }.count % list.count
            phrases[area] = Array(list[shift...] + list[..<shift])
        }
        let seed = StableHash.fnv1a("lumea.gerar.\(today.dayNumber).\(snapshot.boards.count).\(Date().timeIntervalSince1970)")
        let outcome = BoardGeneration.generate(BoardGeneration.Request(
            areas: areas, count: count, layout: layout, goals: goals, source: catalog(for: photos ?? boardPhotos),
            existingBoards: snapshot.boards, today: today, affirmations: phrases, seed: seed,
            firstBoardInOrder: firstBoardInOrder))
        let existing = Set(snapshot.boards.map(\.id))
        let added = outcome.boards.filter { !existing.contains($0.id) }
        if !added.isEmpty {
            snapshot.boards.append(contentsOf: added)
            snapshot.lastGeneration = today
            recordTodayBoard()
            save()
            Task { await refreshReminders() }
        }
        return GenerationResult(ids: added.map(\.id), areasWithoutPhotos: outcome.areasWithoutPhotos,
                                missingPhotos: outcome.missingPhotos, repeated: outcome.repeated)
    }

    /// "Meu ano": as áreas com meta ativa.
    var myYearAreas: [LifeArea] { BoardGeneration.myYearAreas(snapshot.goals, extra: snapshot.settings.yearAreas) }

    /// O mural da meta nova (tela "Pronto", rodada 10): sai sozinho, com as fotos do assunto dela. No grátis, só se ela ainda não
    /// tem mural.
    func makeBoard(forGoal id: UUID) -> GenerationResult? {
        guard canGenerateBoards, let goal = goal(id) else { return nil }
        return generateBoards(areas: [goal.area], count: .boards(1), goals: [goal])
    }

    /// O catálogo de fotos dos murais pela escolha da pessoa (fotos do pacote ou só as dela).
    var boardCatalog: PhotoCatalog {
        catalog.fullCatalog(includingFaith: catalog.allowsFaith(for: snapshot.goals))
    }

    /// As fotos que podem ocupar um quadro que ficou vago: as do assunto das metas de cada área (rodada 8b).
    private var fittingCatalog: PhotoCatalog {
        AreaBoards.catalog(areas: Array(LifeArea.allCases), goals: snapshot.goals, source: catalog)
    }

    /// As metas de um mural: as ligadas a ele; se nenhuma existe mais, todas.
    private func goals(of board: Board) -> [Goal] {
        let own = snapshot.goals.filter { board.goalIDs.contains($0.id) }
        return own.isEmpty ? snapshot.goals : own
    }

    // MARK: - Fotos dos murais (rodada 6b, item 44)

    var boardPhotos: BoardPhotoChoice { snapshot.settings.boardPhotos }

    /// Por que "Só as minhas" não liga agora (`nil`: liga).
    var ownPhotosBlocker: MyPhotosOnly.Blocker? { MyPhotosOnly.blocker(snapshot.userPhotos) }
    /// Há fotos dela esperando uma área.
    var hasPhotosWithoutArea: Bool { !isDemo && snapshot.userPhotos.contains { $0.area == nil } }
    /// A última escolha em "Quais fotos?" da folha de gerar murais, enquanto o app está aberto.
    @ObservationIgnored var lastGenerateChoice: BoardPhotoChoice?

    /// "Só as minhas fotos" só liga com fotos dela para um mural (4, com área); devolve `false` quando não ligou.
    @discardableResult
    func setBoardPhotos(_ choice: BoardPhotoChoice) -> Bool {
        guard !isDemo else { return false }
        if choice == .onlyMine && !MyPhotosOnly.canTurnOn(snapshot.userPhotos) { return false }
        guard snapshot.settings.boardPhotos != choice else { return true }
        snapshot.settings.boardPhotos = choice
        remountForMyPhotos()
        save()
        publishForWidgets()
        return true
    }

    /// Com "Só as minhas fotos", os murais que já existem trocam as fotos do pacote pelas da pessoa.
    /// Devolve `true` quando algum mural mudou.
    @discardableResult
    private func remountForMyPhotos() -> Bool {
        guard snapshot.settings.boardPhotos == .onlyMine else { return false }
        let remounted = MyPhotosOnly.remount(snapshot.boards, catalog: boardCatalog)
        guard remounted != snapshot.boards else { return false }
        snapshot.boards = remounted
        return true
    }

    // MARK: - Organizar as fotos por área (rodada 6b, item 47)

    enum PhotoSorting: Equatable {
        case running(done: Int, total: Int)
        case finished(sorted: Int, left: Int)
        case failed
    }
    /// O estado que a tela Suas fotos mostra (`nil`: nada a dizer).
    private(set) var photoSorting: PhotoSorting?
    private var sortingPhotos = false

    /// As fotos dela ainda sem área passam pelo motor (rodada 7a, item 54), uma por vez, fora da tela principal
    /// (a tela segue respondendo). A área dada vira sugestão, como na importação: ela muda em Suas fotos.
    func sortPhotosByArea() async {
        await classifyPhotos(snapshot.userPhotos.filter { $0.area == nil && !$0.isChosenByHand }.map(\.id))
    }

    /// Rodada 7a, item 54: ao atualizar o app, todas as fotos já importadas passam pelo motor novo, com o
    /// progresso em Suas fotos. As que ela escolheu à mão nunca mudam; as de antes da 7a só mudam com certeza.
    private func reclassifyPhotos() async {
        // Já rodando (ou demonstração): fica para a próxima abertura, sem marcar a versão como feita.
        guard !isDemo, !sortingPhotos else { return }
        let failed = await classifyPhotos(snapshot.userPhotos.filter(PhotoAreaEngine.needsReclassifying).map(\.id))
        if !failed { snapshot.settings.photoEngineVersion = PhotoAreaEngine.version }
        save()
        publishForWidgets()
    }

    /// Passa as fotos pelo motor. Foto que mudou de área sai dos murais da área antiga e entra nos da nova.
    /// Devolve `true` quando a Vision falhou em todas (o app tenta de novo ao abrir).
    @discardableResult
    private func classifyPhotos(_ pending: [UUID]) async -> Bool {
        guard !isDemo, !sortingPhotos else { return false }
        guard !pending.isEmpty else { return false }
        sortingPhotos = true
        defer { sortingPhotos = false }
        photoSorting = .running(done: 0, total: pending.count)
        var vectors = photoVectors
        var changed: [UUID] = []
        var failed = 0
        for (i, id) in pending.enumerated() {
            let known = examples(from: vectors)
            let read = await Task.detached(priority: .utility) { () -> (PhotoClassification, PhotoVector?)? in
                let reading = PhotoClassifier.read(savedPhoto: id)
                guard !reading.failed else { return nil }
                return (PhotoClassifier.classify(reading, examples: known, photoID: id), reading.vector)
            }.value
            // As fotos saíram do app no meio (ela tirou todas, ou começou do zero): não há mais o que organizar.
            guard !snapshot.userPhotos.isEmpty else {
                photoSorting = nil
                return false
            }
            photoSorting = .running(done: i + 1, total: pending.count)
            guard let read else { failed += 1; continue }
            if let vector = read.1 { vectors[id] = vector }
            // Ela pode ter escolhido a área enquanto isso: a escolha dela vale.
            guard let index = snapshot.userPhotos.firstIndex(where: { $0.id == id }),
                  !snapshot.userPhotos[index].isChosenByHand else { continue }
            let before = snapshot.userPhotos[index]
            let after = PhotoAreaEngine.merge(read.0, into: before)
            snapshot.userPhotos[index] = after
            if after.area != before.area || after.secondaryArea != before.secondaryArea { changed.append(id) }
        }
        photoVectors = vectors
        if failed == pending.count {
            photoSorting = .failed
            return true
        }
        let fallback = fittingCatalog
        for id in changed {
            guard let photo = snapshot.userPhotos.first(where: { $0.id == id }) else { continue }
            snapshot.boards = UserPhotoBoards.remove(photo.photoID, from: snapshot.boards, catalog: fallback)
            snapshot.boards = UserPhotoBoards.place([photo], in: snapshot.boards)
        }
        let sortedCount = pending.filter { id in snapshot.userPhotos.first { $0.id == id }?.area != nil }.count
        photoSorting = .finished(sorted: sortedCount, left: snapshot.userPhotos.filter { $0.area == nil }.count)
        save()
        return false
    }

    /// Os vetores das fotos dela (para aprender com as escolhas).
    private var photoVectors: [UUID: PhotoVector] {
        get {
            if let photoVectorsCache { return photoVectorsCache }
            let loaded = isDemo ? [:] : PhotoVectorStore.load()
            photoVectorsCache = loaded
            return loaded
        }
        set {
            photoVectorsCache = newValue
            if !isDemo { PhotoVectorStore.save(newValue) }
        }
    }

    private func examples(from vectors: [UUID: PhotoVector]) -> [LearnedExample] {
        PhotoAreaMemory.examples(photos: snapshot.userPhotos, vectors: vectors)
    }

    /// Os exemplos para a importação (o que ela já organizou à mão).
    var learnedExamples: [LearnedExample] { examples(from: photoVectors) }

    /// Guarda o vetor de uma foto que ela organizou e que ainda não tinha (a importação de antes da 7a).
    private func rememberVector(of id: UUID) {
        guard !isDemo, photoVectors[id] == nil else { return }
        Task {
            let vector = await Task.detached(priority: .utility) { PhotoClassifier.read(savedPhoto: id).vector }.value
            if let vector { photoVectors[id] = vector }
        }
    }

    // MARK: - Organizar fotos (rodada 7a, item 55)

    /// Ela escolheu a área da foto da vez. Os murais que já existem não mudam: a foto vale na próxima geração.
    func choose(_ area: LifeArea, in queue: inout PhotoSortingQueue) {
        guard !isDemo else { return queue.skip() }
        let id = queue.current
        var photos = snapshot.userPhotos
        queue.choose(area, photos: &photos)
        snapshot.userPhotos = photos
        save()
        if let id { rememberVector(of: id) }
    }

    func undo(in queue: inout PhotoSortingQueue) {
        var photos = snapshot.userPhotos
        queue.undo(photos: &photos)
        guard !isDemo else { return }
        snapshot.userPhotos = photos
        save()
    }

    /// As 3 áreas dos botões grandes.
    func sortingSuggestions(for id: UUID) -> [LifeArea] {
        guard let photo = snapshot.userPhotos.first(where: { $0.id == id }) else { return Array(LifeArea.allCases.prefix(3)) }
        return PhotoSortingQueue.suggestions(for: photo, goalAreas: myYearAreas)
    }

    /// O conserto do item 47: primeiro as fotos ganham área, depois os murais voltam a ter fotos só da área deles.
    /// Rodada 8b: e a foto do pacote que não tem a ver com a meta do mural dá lugar a uma do assunto.
    /// Se a Vision falhou em todas, os murais são consertados assim mesmo e o app tenta de novo ao abrir.
    private func applyAreaFix() async {
        await sortPhotosByArea()
        let goals = snapshot.goals
        let source = catalog
        let sameArea = AreaBoards.repair(snapshot.boards, goals: goals) {
            AreaBoards.catalog(area: $0, goals: goals, source: source)
        }
        let repaired = AreaBoards.refit(sameArea, goals: goals, source: source)
        if repaired != snapshot.boards { snapshot.boards = repaired }
        if photoSorting != .failed { snapshot.settings.areaFixVersion = AreaBoards.fixVersion }
        save()
        publishForWidgets()
    }

    /// "Organizar de novo", depois da falha.
    func retryPhotoSorting() async {
        if snapshot.settings.areaFixVersion < AreaBoards.fixVersion { await applyAreaFix() }
        if snapshot.settings.photoEngineVersion < PhotoAreaEngine.version { await reclassifyPhotos() } else { await sortPhotosByArea() }
    }

    /// As fotos dela que ainda não têm área (não entram nos murais).
    var photosWithoutArea: Int { snapshot.userPhotos.filter { $0.area == nil }.count }

    /// O aviso sob o mural: as fotos dela acabaram e as do Lumea completaram.
    func photoNotice(for board: Board) -> BoardPhotoNotice? { AreaBoards.notice(for: board, userPhotos: snapshot.userPhotos) }

    // MARK: - Editar um mural (rodada 6b, item 45)

    // Rodada 6b, item 48: as regras ficam no Core (`BoardEditing`); aqui, salvar sozinho e avisar o widget.

    /// O catálogo do mural: só as áreas dele (decisões 47 e 48), pela escolha "Fotos dos murais", com as fotos do assunto
    /// das metas dele. `withRest`: mais o resto da área, para ela escolher à mão em "Trocar foto" (rodada 8b).
    private func editCatalog(_ board: Board, withRest: Bool = false) -> PhotoCatalog {
        let areas = BoardEditing.areas(of: board)
        return areas.isEmpty ? boardCatalog
            : AreaBoards.catalog(areas: areas, goals: goals(of: board), source: catalog, withRest: withRest)
    }

    /// As fotos que podem ir para o quadro `index` do mural (só das áreas dele).
    func editChoices(forBoard id: UUID, at index: Int) -> [String] {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return [] }
        return BoardEditing.choices(for: board, at: index, catalog: editCatalog(board, withRest: true))
    }

    func replacePhoto(inBoard id: UUID, at index: Int, with photoID: String) {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return }
        updateBoard(BoardEditing.replacingPhoto(board, at: index, with: photoID, catalog: editCatalog(board, withRest: true)))
    }

    /// A frase do mural; vazia tira a frase.
    func setAffirmation(_ text: String, ofBoard id: UUID) {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return }
        updateBoard(BoardEditing.settingAffirmation(board, text))
    }

    /// O título do mural (item 56); vazio tira o título.
    func setTitle(_ text: String, ofBoard id: UUID) {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return }
        updateBoard(BoardEditing.settingTitle(board, text))
    }

    /// "Trocar de lugar" (item 56).
    func swapPhotos(inBoard id: UUID, _ a: Int, _ b: Int) {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return }
        updateBoard(BoardEditing.swapping(board, a, b))
    }

    /// O formato (item 56). Devolve `false` quando as áreas não têm fotos para o formato maior.
    @discardableResult
    func changeLayout(_ layout: BoardLayout, ofBoard id: UUID) -> Bool {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return false }
        let seed = StableHash.fnv1a(id.uuidString + "|formato|" + String(Date().timeIntervalSince1970))
        guard let changed = BoardEditing.changingLayout(board, to: layout, catalog: editCatalog(board), seed: seed) else { return false }
        updateBoard(changed)
        return true
    }

    /// "Trocar frase": as frases das áreas do mural.
    func phraseSuggestions(forBoard id: UUID) -> [String] {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return [] }
        return BoardEditing.phraseSuggestions(for: board, goals: goals(of: board), language: language)
    }

    /// "Trocar todas as fotos". Devolve `false` quando não há outras fotos para o mural (a tela avisa).
    @discardableResult
    func remountBoard(_ id: UUID) -> Bool {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return false }
        let seed = StableHash.fnv1a(id.uuidString + String(Date().timeIntervalSince1970))
        guard let remounted = BoardEditing.remountingAll(board, catalog: editCatalog(board), seed: seed),
              Set(remounted.photos.map(\.id)) != Set(board.photos.map(\.id)) else { return false }
        updateBoard(remounted)
        return true
    }

    /// "Adicionar do iPhone" (item 55): a foto entra no app com a área do mural (escolha dela) e no quadro
    /// `slot` (sem quadro: no 1º que não é foto dela).
    func addPhoto(_ draft: PhotoDraft, toBoard id: UUID, slot: Int?) {
        guard !isDemo, let board = snapshot.boards.first(where: { $0.id == id }) else { return }
        let area = slot.flatMap { board.photos.indices.contains($0) ? board.photos[$0].area : nil } ?? BoardEditing.area(of: board)
        var photo = UserPhoto(id: draft.id, area: area, addedOn: today, sourceHash: draft.sourceHash, assetID: draft.assetID)
        photo.chooseByHand(area)
        snapshot.userPhotos.append(photo)
        if let vector = draft.vector { photoVectors[draft.id] = vector }
        var edited = board
        let target = slot ?? board.photos.indices.first { !PhotoSource(photoID: board.photos[$0].id).isUser } ?? board.photos.indices.last
        if let target, let area {
            if edited.areas.isEmpty { edited.areas = BoardEditing.areas(of: board) }
            edited.photos[target] = PhotoRef(id: photo.photoID, area: area)
        }
        snapshot.boards = snapshot.boards.map { $0.id == id ? edited : $0 }
        save()
        publishForWidgets()
    }

    /// "Escolher do iPhone" com uma foto que já está no app: a mesma vai para o quadro, e a área do quadro passa a ser a dela (a de
    /// antes vira a 2ª: a foto não sai dos outros murais). Área que ela já tinha escolhido à mão continua a principal. `false`: a foto
    /// já está neste mural.
    func placePhoto(withHash hash: String, inBoard id: UUID, slot: Int) -> Bool {
        guard !isDemo, let board = snapshot.boards.first(where: { $0.id == id }), board.photos.indices.contains(slot),
              let index = snapshot.userPhotos.firstIndex(where: { $0.sourceHash == hash }) else { return false }
        let photoID = snapshot.userPhotos[index].photoID, area = board.photos[slot].area
        guard !board.photos.contains(where: { $0.id == photoID }) else { return false }
        if !snapshot.userPhotos[index].belongs(to: area) {
            let before = snapshot.userPhotos[index].area
            if before != nil, snapshot.userPhotos[index].isChosenByHand {
                snapshot.userPhotos[index].secondaryArea = area
            } else {
                snapshot.userPhotos[index].chooseByHand(area)
                snapshot.userPhotos[index].secondaryArea = before
            }
        }
        var edited = board
        edited.photos[slot] = PhotoRef(id: photoID, area: area)
        updateBoard(edited)
        return true
    }

    /// "Excluir este mural", inclusive o único. As fotos dela continuam no app; o álbum "Lumea" não recebe
    /// mural novo até ela gerar outro.
    func deleteBoard(_ id: UUID) {
        guard !isDemo, snapshot.boards.contains(where: { $0.id == id }) else { return }
        snapshot.boards = BoardEditing.deleting(id, from: snapshot.boards)
        recordTodayBoard()
        save()
        publishForWidgets()
        Task { await refreshReminders() }
    }

    /// Salva o mural editado; a troca de hoje e o widget passam a usar esta versão.
    private func updateBoard(_ board: Board) {
        guard !isDemo, let b = snapshot.boards.firstIndex(where: { $0.id == board.id }), snapshot.boards[b] != board else { return }
        snapshot.boards[b] = board
        save()
        publishForWidgets()
    }

    // MARK: - Fotos da própria pessoa (rodada 5a, item 35)

    /// "Usar nos murais": guarda as fotos com a área escolhida e já põe nos murais da área (fora dos fixados).
    func addUserPhotos(_ drafts: [PhotoDraft]) {
        guard !isDemo, !drafts.isEmpty else { return }
        // Rodada 7a, item 54: o que o motor achou fica guardado (2ª área, subtema, as 3 mais prováveis); a área
        // que ela mudou na conferência é escolha dela.
        let photos = drafts.map { draft -> UserPhoto in
            var photo = UserPhoto(id: draft.id, area: nil, addedOn: today, sourceHash: draft.sourceHash, assetID: draft.assetID)
            if draft.changedByHand {
                photo.chooseByHand(draft.area)
            } else if let result = draft.classification {
                photo.apply(result)
                photo.area = draft.area
            } else {
                photo.area = draft.area
            }
            return photo
        }
        var vectors = photoVectors
        for draft in drafts { if let vector = draft.vector { vectors[draft.id] = vector } }
        if drafts.contains(where: { $0.vector != nil }) { photoVectors = vectors }
        snapshot.userPhotos += photos
        snapshot.boards = UserPhotoBoards.place(photos, in: snapshot.boards)
        remountForMyPhotos()
        save()
    }

    /// Troca a área de uma foto: sai dos murais da área antiga e entra nos da nova.
    func setArea(_ area: LifeArea?, ofUserPhoto id: UUID) {
        guard !isDemo, let index = snapshot.userPhotos.firstIndex(where: { $0.id == id }),
              snapshot.userPhotos[index].area != area else { return }
        let photoID = PhotoSource.userPhotoID(id)
        // A escolha dela vale para sempre e ensina o motor (rodada 7a, item 54.3).
        snapshot.userPhotos[index].chooseByHand(area)
        rememberVector(of: id)
        snapshot.boards = UserPhotoBoards.remove(photoID, from: snapshot.boards, catalog: fittingCatalog)
        snapshot.boards = UserPhotoBoards.place([snapshot.userPhotos[index]], in: snapshot.boards)
        save()
    }

    /// Tira a foto do app (a galeria do iPhone não muda) e dos murais.
    func removeUserPhoto(_ id: UUID) {
        guard !isDemo else { return }
        snapshot.userPhotos.removeAll { $0.id == id }
        if photoVectors[id] != nil { photoVectors[id] = nil }
        snapshot.boards = UserPhotoBoards.remove(PhotoSource.userPhotoID(id), from: snapshot.boards, catalog: fittingCatalog)
        UserPhotoFiles.delete(id)
        save()
    }

    // MARK: - Álbum ligado (rodada 6, item 41)

    /// "Usar nos murais" depois de importar um álbum: o álbum fica ligado.
    func linkAlbum(_ album: DeviceAlbum) {
        guard !isDemo else { return }
        snapshot.linkedAlbum = LinkedAlbum(id: album.id, title: album.title, photoCount: album.count)
        save()
    }

    /// "Desligar": as fotos já importadas continuam no app.
    func unlinkAlbum() {
        guard !isDemo else { return }
        snapshot.linkedAlbum = nil
        save()
    }

    /// O álbum ligado (na demonstração, o de exemplo).
    var shownLinkedAlbum: LinkedAlbum? {
        isDemo ? (DemoLaunch.screen == .albumLinked ? LinkedAlbum(id: "demo", title: "Vision Board", photoCount: 42) : nil)
               : snapshot.linkedAlbum
    }

    private var syncingAlbum = false

    /// Ao abrir ou voltar para o app: as fotos novas do álbum ligado entram sozinhas, com a área sugerida,
    /// sem pedir nada (só com o acesso já dado). Foto apagada do álbum não sai do app.
    func syncLinkedAlbum() async {
        guard !isDemo, !syncingAlbum, let linked = snapshot.linkedAlbum,
              AlbumLibrary.access == .full || AlbumLibrary.access == .limited else { return }
        syncingAlbum = true
        defer { syncingAlbum = false }
        guard let result = await AlbumImporter.importNew(albumID: linked.id, existing: snapshot.userPhotos,
                                                         examples: learnedExamples) else { return }
        // Ela desligou o álbum (ou começou do zero) enquanto as fotos vinham: elas não entram.
        guard snapshot.linkedAlbum?.id == linked.id else {
            result.drafts.forEach { UserPhotoFiles.delete($0.id) }
            return
        }
        if !result.drafts.isEmpty { addUserPhotos(result.drafts) }
        if snapshot.linkedAlbum?.photoCount != result.album.count || snapshot.linkedAlbum?.title != result.album.title {
            snapshot.linkedAlbum = LinkedAlbum(id: linked.id, title: result.album.title, photoCount: result.album.count)
            save()
        }
    }

    /// Álbuns de exemplo para as fotos das telas: capas do próprio pacote.
    var demoAlbums: [DeviceAlbum] {
        [DeviceAlbum(id: "demo-vb", title: "Vision Board", count: 42, coverPhotoID: PhotoSource.packPhotoID("spirituality.nature-01")),
         DeviceAlbum(id: "demo-fam", title: demoText("Família", "Family"), count: 64,
                     coverPhotoID: PhotoSource.packPhotoID("health_body.food-03")),
         DeviceAlbum(id: "demo-trip", title: demoText("Viagens 2025", "Trips 2025"), count: 18,
                     coverPhotoID: PhotoSource.packPhotoID("finances.freedom-02"))]
    }

    private func demoText(_ pt: String, _ en: String) -> String { language == .ptBR ? pt : en }

    /// Fotos de exemplo para as fotos das telas (modo de demonstração): fotos do próprio pacote.
    var demoUserPhotos: [PhotoDraft] {
        let picks = ["finances.freedom-02", "health_body.food-03", "spirituality.nature-01", "finances.savings-04",
                     "health_body.movement-05", "spirituality.meditation-02"]
        let items = picks.compactMap { PhotoLibrary.pack.item(photoID: PhotoSource.packPhotoID($0)) }
        return items.enumerated().map { i, item in
            PhotoDraft(id: UUID(uuidString: String(format: "00000000-0000-4000-8000-0000000C%04d", i))!,
                       photoID: item.photoID,
                       area: i == 3 ? nil : LifeArea(rawValue: item.area))
        }
    }

    // MARK: - Revisão da semana (rodada 4b, item 24)

    /// A revisão guiada é do pago (decisão 29); no grátis, o cartão abre a assinatura.
    var canReview: Bool { Entitlements.canUse(.guidedReviews, plan: plan) }

    /// Dia escolhido em Você (1 = domingo … 7 = sábado); sem escolha, domingo.
    var reviewWeekday: Int { WeeklyReview.weekday(snapshot.settings) }

    var reviewDoneThisWeek: Bool { WeeklyReview.isDone(snapshot.settings, today: today) }

    /// Há hábito para rever (de meta em andamento).
    var hasHabitsToReview: Bool { !WeeklyReview.goals(snapshot.goals, today: today).isEmpty }

    /// O convite "Revisar a semana" em Hoje: no dia dela e nos 2 seguintes, enquanto ela não reviu.
    var isReviewDue: Bool { canReview && hasHabitsToReview && WeeklyReview.isDue(snapshot.settings, today: today) }

    func setReviewWeekday(_ weekday: Int) {
        guard !isDemo, (1...7).contains(weekday) else { return }
        snapshot.settings.reviewWeekday = weekday
        save()
        Task { await refreshReminders() }
    }

    /// Frase e ajustes do motor (`revisao.json`) para a semana revista. Nada sai do iPhone.
    func reviewSuggestion(for goal: Goal, motiveID: String?) -> AIReviewResponse? {
        Personalization.review(goal: goal, motiveID: motiveID, today: WeeklyReview.reviewedDay(today: today),
                               language: language)
    }

    /// Grava o que a pessoa aceitou (vezes por semana, ação trocada) e marca a semana como revista.
    func finishReview(_ choices: [UUID: WeeklyReview.Choice]) {
        for gi in snapshot.goals.indices {
            for habit in snapshot.goals[gi].plan.recurringActions {
                if let choice = choices[habit.id] {
                    WeeklyReview.apply(choice, habitID: habit.id, to: &snapshot.goals[gi])
                }
            }
        }
        WeeklyReview.markDone(&snapshot.settings, today: today)
        save()
        Task { await refreshReminders() }
    }

    // MARK: - Visualizações (montador de blocos)

    func visualization(for topic: VisualizationTopic, length: VisualizationLength) -> VisualizationPlan {
        VisualizationAssembler.assemble(
            VisualizationRequest(topic: topic, length: length, moment: .morning, language: language.rawValue, day: today),
            catalog: blockCatalog)
    }

    // MARK: - Onboarding novo (rodada 7b, itens 59 e 60)

    /// Quem assina pula a oferta. Na demonstração, ninguém assina.
    var isSubscriber: Bool { !isDemo && plan == .paid }

    /// Cada resposta é salva na hora, junto com a tela. Depois do fim, não grava mais nada.
    func saveOnboarding(_ progress: OnboardingProgress) {
        guard !progress.rehearsal, !snapshot.settings.onboardingDone else { return }
        snapshot.settings.save(onboarding: progress)
        if !isDemo { save() }
    }

    /// 9b · As fotos escolhidas (o álbum inteiro ou uma a uma). Escolher de novo troca as da vez anterior.
    /// Qual escolha de fotos do início está valendo. Ela pode voltar e escolher outro álbum com o primeiro ainda entrando.
    @ObservationIgnored var onboardingPhotosTurn = 0

    /// Item 64: tudo de uma vez (um álbum pode ter 300 fotos; antes era uma gravação por foto).
    func replaceOnboardingPhotos(_ previous: [UUID], with drafts: [PhotoDraft]) {
        guard !isDemo else { return }
        let gone = Set(previous).intersection(snapshot.userPhotos.map(\.id))
        if !gone.isEmpty {
            snapshot.userPhotos.removeAll { gone.contains($0.id) }
            var vectors = photoVectors
            let hadVectors = gone.contains { vectors[$0] != nil }
            let fallback = fittingCatalog
            for id in gone {
                vectors[id] = nil
                snapshot.boards = UserPhotoBoards.remove(PhotoSource.userPhotoID(id), from: snapshot.boards, catalog: fallback)
                UserPhotoFiles.delete(id)
            }
            if hadVectors { photoVectors = vectors }
        }
        if drafts.isEmpty { save() } else { addUserPhotos(drafts) }
    }

    /// 9 · "Usar as fotos do Lumea": as que ela tinha trazido na 9b saem, e o álbum deixa de ficar ligado.
    func usePackPhotos(_ answers: inout OnboardingAnswers) {
        let previous = answers.photoIDs
        answers.ownPhotos = false
        answers.photoIDs = []
        answers.albumTitle = nil
        answers.boardPhotos = nil
        guard !isDemo else { return }
        if !previous.isEmpty { replaceOnboardingPhotos(previous, with: []) }
        if snapshot.linkedAlbum != nil { unlinkAlbum() }
        setBoardPhotos(.mixed)
    }

    /// 9 · Uma amostra das fotos do Lumea para o sonho dela (o cartão "Usar as fotos do Lumea"). O assunto vem do
    /// texto, sem criar a meta.
    func packPreview(_ answers: OnboardingAnswers, count: Int = 4) -> [String] {
        let area = answers.mainArea ?? .finances
        let goals = answers.dreamText.map { [Goal(area: area, text: $0, priorityRank: 1)] } ?? []
        var source = baseCatalog
        source.faithChoice = answers.faithImages
        return Array(AreaBoards.catalog(area: area, goals: goals, source: source).photos(in: area).map(\.id).prefix(count))
    }

    /// 10 · Montando: a meta da 1ª área (quando ela escreveu o sonho), já com os passos da tela 7, e os murais das áreas
    /// em foco, com as fotos dela. Se ela voltou e montou de novo, sai o que a vez anterior criou.
    func buildOnboarding(_ answers: inout OnboardingAnswers) {
        guard !isDemo else {
            answers.boardIDs = Array(snapshot.boards.prefix(3).map(\.id))
            answers.goalID = snapshot.goals.first { $0.area == .finances }?.id
            answers.boardsReady = true
            return
        }
        if let old = answers.goalID { snapshot.goals.removeAll { $0.id == old } }
        let oldBoards = Set(answers.boardIDs)
        snapshot.boards.removeAll { oldBoards.contains($0.id) }
        answers.goalID = nil
        answers.boardIDs = []
        if let area = answers.mainArea, let dream = answers.dreamText {
            var goal = makeGoal(dream: dream, area: area, horizon: .year, priorityRank: 1)
            // Sem os marcos prontos: os passos são só os que ela marcou em "Seu plano" (tela 7, antes daqui desde a 8b).
            let choice = answers.plan?.area == area ? answers.plan : nil
            goal.plan = choice.map { PlanEngine.plan($0, replacing: ActionPlan(), today: today) } ?? ActionPlan()
            goal.priorityRank = (snapshot.goals.map(\.priorityRank).max() ?? 0) + 1
            snapshot.goals.append(goal)
            answers.goalID = goal.id
        }
        // Item 64: o 1º mural com as fotos dela da área principal, depois da 2ª e da 3ª, e só então o pacote.
        var ids = generateBoards(areas: answers.areas, firstBoardInOrder: true).ids
        if ids.isEmpty {
            // Nunca fica sem mural: o motor antigo, com as metas e a 1ª área.
            let boards = makeBoards(goals: snapshot.goals, focus: answers.mainArea, quantity: 3, seed: 11)
            snapshot.boards.append(contentsOf: boards)
            ids = boards.map(\.id)
            recordTodayBoard()
        }
        answers.boardIDs = ids
        answers.boardsReady = true
        save()
        Task { await refreshReminders() }
    }

    /// Modo ensaio, tela 10: em vez de criar, aponta para os murais e a meta que ela já tem (das áreas escolhidas
    /// primeiro). Não cria, não muda e não grava nada.
    func rehearseOnboarding(_ answers: inout OnboardingAnswers) {
        let chosen = answers.areas
        let ordered = snapshot.boards.filter { !Set($0.areas).isDisjoint(with: chosen) }
            + snapshot.boards.filter { Set($0.areas).isDisjoint(with: chosen) }
        answers.boardIDs = ordered.prefix(3).map(\.id)
        answers.goalID = (answers.mainArea.flatMap { area in snapshot.goals.first { $0.area == area } }
            ?? snapshot.goals.first)?.id
        answers.boardsReady = true
    }

    /// Os murais do onboarding, na ordem em que foram criados.
    func onboardingBoards(_ answers: OnboardingAnswers) -> [Board] {
        if isDemo { return Array(snapshot.boards.prefix(3)) }
        return answers.boardIDs.compactMap { id in snapshot.boards.first { $0.id == id } }
    }

    /// A meta da 1ª área, criada no "montando".
    func onboardingGoal(_ answers: OnboardingAnswers) -> Goal? {
        if isDemo { return snapshot.goals.first { $0.area == .finances } }
        return answers.goalID.flatMap { goal($0) }
    }

    /// Fim: o app abre em Hoje, com o mural do dia e os passos. O onboarding não aparece de novo.
    func finishOnboarding() {
        snapshot.settings.finishOnboarding()
        requestedTab = .today
        guard !isDemo else { return }
        save() // com `onboardingDone`, publica os widgets: a meta, os murais e o mural de hoje
        Task { await refreshReminders() }
    }
}
