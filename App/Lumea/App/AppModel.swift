import Foundation
import Observation
import Photos
import UserNotifications
import WidgetKit
import LumeaCore

/// Uma linha da lista "Hoje": ação pontual ou hábito de uma meta.
struct TodayAction: Identifiable, Equatable {
    enum Kind: Equatable { case recurring, oneTime }
    let id: UUID
    let goalID: UUID
    let kind: Kind
    let title: String
    let subtitle: String
    let isDone: Bool
}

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
    var catalog: SubthemeCatalog { baseCatalog.withUserPhotos(snapshot.userPhotos, choice: snapshot.settings.boardPhotos) }
    let blockCatalog: BlockCatalog
    let isDemo: Bool
    private let store: SnapshotStore?
    /// Aba pedida por um widget ou pelo toque numa notificação (a barra de abas lê e limpa).
    var requestedTab: AppTab?
    /// Compra e direito de uso (StoreKit 2).
    let subscriptions = StoreService()
    /// Permissões de verdade (rodada 4). `nil` = ainda não perguntou ao sistema.
    private(set) var remindersStatus: UNAuthorizationStatus?
    private(set) var photosStatus: PHAuthorizationStatus?

    init(snapshot: AppSnapshot, today: DayKey, language: AILanguage, isDemo: Bool, store: SnapshotStore?) {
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
        self.baseCatalog = PhotoLibrary.pack.catalog(fallback: DemoContent.subthemeCatalog)
        self.blockCatalog = DemoContent.blockCatalog
    }

    /// Monta o app: demonstração (argumento `-demo`) ou o pacote salvo no aparelho.
    static func make() -> AppModel {
        let language = AILanguage(languageCode: Locale.preferredLanguages.first ?? "pt-BR")
        if DemoLaunch.isDemo {
            let onboardingScreens: [DemoScreen] = [.welcome, .areas, .dream, .plan, .firstBoard, .affirmation,
                                                   .photosAccess, .reminder, .paywall]
            let inOnboarding = DemoLaunch.screen.map(onboardingScreens.contains) ?? false
            var snapshot = DemoContent.snapshot(language: language, onboardingDone: !inOnboarding)
            if DemoLaunch.screen == .reviewAdjust {
                // Foto dos ajustes: uma semana com 1 treino de 3, para aparecer a sugestão (2x) com Aceitar e Manter.
                if let gi = snapshot.goals.firstIndex(where: { $0.id == DemoContent.trainGoalID }) {
                    snapshot.goals[gi].plan.recurringActions[0].unmarkDone(inPeriodOf: DemoContent.today)
                }
            }
            return AppModel(snapshot: snapshot, today: DemoContent.today, language: language, isDemo: true,
                            store: nil)
        }
        let store = try? SnapshotStore(inMemory: false)
        var snapshot = AppSnapshot()
        if let store, case .loaded(let saved) = store.load() { snapshot = saved }
        let today = DayKey(date: Date(), calendar: Calendar.current)
        return AppModel(snapshot: snapshot, today: today, language: language, isDemo: false,
                        store: store)
    }

    func save() {
        store?.save(snapshot)
        publishForWidgets()
    }

    // MARK: - Abrir o app (rodada 4)

    /// Ao abrir: loja, widgets, lembretes e álbum. Nada disso no modo de demonstração (fotos das telas).
    func start() async {
        guard !isDemo else { return }
        subscriptions.onChange = { [weak self] status in self?.remember(status) }
        await becameActive()
        await subscriptions.start()
    }

    /// Voltou para o app (ou abriu): o dia pode ter mudado, e a pessoa pode ter mexido nos Ajustes.
    func becameActive() async {
        guard !isDemo else { return }
        today = DayKey(date: Date(), calendar: Calendar.current)
        if remountForMyPhotos() { save() }
        recordTodayBoard()
        publishForWidgets()
        await refreshPermissions()
        // A pessoa pode ter desligado a renovação nos Ajustes: a loja é lida de novo (o aviso do teste depende disso).
        // Na 1ª abertura a loja ainda não começou; o `start()` cuida dela logo depois.
        if subscriptions.status != nil { await subscriptions.refresh() }
        await refreshReminders()
        await saveBoardToAlbum()
        // Por último: as fotos novas do álbum ligado podem levar alguns segundos e não atrasam o resto.
        await syncLinkedAlbum()
        // Rodada 6b, item 47: uma vez depois da atualização, organiza as fotos sem área e conserta os murais.
        if snapshot.settings.areaFixVersion < AreaBoards.fixVersion { await applyAreaFix() }
    }

    /// Retrato do dia no App Group para o widget, e o pedido para ele se redesenhar.
    private func publishForWidgets() {
        guard !isDemo else { return }
        SharedStore.write(snapshot)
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
    }

    var remindersRefused: Bool { remindersStatus == .denied }

    /// Lembretes permitidos de verdade. A tela de assinatura só promete o aviso do fim do teste com eles
    /// (`TrialReminder.willRemind`). Nas fotos, a tela "09-assinatura-sem-lembretes" mostra o outro caso.
    var remindersAllowed: Bool {
        if isDemo { return DemoLaunch.screen != .paywallNoReminders }
        return remindersStatus == .authorized || remindersStatus == .provisional || remindersStatus == .ephemeral
    }
    var photosRefused: Bool { photosStatus == .denied || photosStatus == .restricted }

    /// Depois da tela própria "Lembrete": o aviso do sistema.
    func askReminders() async {
        guard !isDemo else { return }
        _ = await Reminders.requestPermission()
        await refreshPermissions()
        await refreshReminders()
    }

    /// Depois da tela própria "Acesso às fotos": o aviso do sistema, e o mural de hoje no álbum.
    func askPhotos() async {
        guard !isDemo else { return }
        _ = await PhotoAlbum.requestAccess()
        await refreshPermissions()
        await saveBoardToAlbum()
    }

    func refreshReminders() async {
        guard !isDemo else { return }
        let parts = Calendar.current.dateComponents([.hour, .minute], from: Date())
        let now = TimeOfDay(hour: parts.hour ?? 0, minute: parts.minute ?? 0) ?? NotificationSettings.defaultTime
        var planned = NotificationPlanner.plan(today: today, now: now, settings: snapshot.settings.notifications,
                                               pool: rotationPool, goals: snapshot.goals, log: snapshot.log)
        // Dia 5 do teste grátis (só com lembretes permitidos e renovação ligada; senão, nada é agendado).
        if subscriptions.status == .trial, let start = subscriptions.trialStart,
           let trial = TrialReminder.plan(trialStart: DayKey(date: start, calendar: Calendar.current),
                                          willAutoRenew: subscriptions.willAutoRenew ?? true,
                                          remindersAllowed: remindersAllowed, today: today, now: now,
                                          settings: snapshot.settings.notifications) {
            planned.append(trial)
        }
        await Reminders.reschedule(planned, language: language)
    }

    /// Horário do lembrete da manhã (o primeiro da lista).
    func setMorningReminder(_ time: TimeOfDay) {
        var times = snapshot.settings.notifications.times
        if times.isEmpty { times = [time] } else { times[0] = time }
        snapshot.settings.notifications.times = times
        save()
        Task { await refreshReminders() }
    }

    private func saveBoardToAlbum() async {
        guard !isDemo, let board = todayBoard else { return }
        _ = await PhotoAlbum.saveBoardOfTheDay(board, day: today)
    }

    /// Link de um widget (`lumea://murais`, `lumea://metas`).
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
        Plan.resolve(current: isDemo ? nil : subscriptions.status, lastKnown: snapshot.settings.lastKnownSubscription)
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

    // MARK: - Metas e foco

    var goals: [Goal] { GoalRanking.ordered(snapshot.goals) }

    var focusArea: LifeArea? { snapshot.focus.focus(on: today) }

    func goal(_ id: UUID) -> Goal? { snapshot.goals.first { $0.id == id } }

    /// Progresso da meta de foco (a de maior prioridade na área do foco).
    var focusProgress: Double? {
        guard let area = focusArea else { return nil }
        return goals.first { $0.area == area }.flatMap { progress(of: $0) }
    }

    /// Progresso mostrado na tela (o mesmo do widget).
    func progress(of goal: Goal) -> Double? { GoalTexts.progress(goal, today: today) }

    func areaName(_ area: LifeArea) -> String { language.pick(area.name) }

    // MARK: - Mural do dia (DailyBoardEngine)

    var rotationPool: [Board] {
        Entitlements.boardsInDailyRotation(plan: plan, boards: snapshot.boards, choice: snapshot.settings.boardPhotos)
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

    // MARK: - Ações de hoje

    var todayActions: [TodayAction] {
        var rows: [TodayAction] = []
        for goal in goals {
            for action in goal.plan.recurringActions {
                let done = action.completions.contains(today)
                let full = action.isDone(inPeriodOf: today)
                guard done || !full else { continue }
                // Só o apelido na linha de baixo, como no esboço Tela9 (rodada 4d, item 28).
                rows.append(TodayAction(id: action.id, goalID: goal.id, kind: .recurring, title: action.title,
                                        subtitle: goal.shortName(language), isDone: done))
            }
            for action in goal.plan.oneTimeActions where !action.isDone {
                guard let date = action.date, date <= today else { continue }
                rows.append(TodayAction(id: action.id, goalID: goal.id, kind: .oneTime, title: action.title,
                                        subtitle: goal.shortName(language), isDone: false))
            }
        }
        return rows
    }

    func subtitle(for action: RecurringAction, in goal: Goal) -> String {
        GoalTexts.subtitle(for: action, in: goal, today: today, language: language)
    }

    func toggle(_ row: TodayAction) {
        guard let gi = snapshot.goals.firstIndex(where: { $0.id == row.goalID }) else { return }
        switch row.kind {
        case .recurring:
            guard let ai = snapshot.goals[gi].plan.recurringActions.firstIndex(where: { $0.id == row.id }) else { return }
            if row.isDone {
                snapshot.goals[gi].plan.recurringActions[ai].unmarkDone(inPeriodOf: today)
            } else {
                _ = snapshot.goals[gi].plan.recurringActions[ai].markDone(on: today)
            }
        case .oneTime:
            guard let oi = snapshot.goals[gi].plan.oneTimeActions.firstIndex(where: { $0.id == row.id }) else { return }
            snapshot.goals[gi].plan.oneTimeActions[oi].isDone.toggle()
        }
        save()
    }

    /// Marca ou desmarca um passo das seções de Metas (rodada 6b, item 50).
    func toggle(step: GoalAgenda.Step) {
        toggle(TodayAction(id: step.id, goalID: step.goalID, kind: step.kind == .recurring ? .recurring : .oneTime,
                           title: step.title, subtitle: "", isDone: step.isDone))
    }

    func toggleOneTime(goalID: UUID, actionID: UUID) {
        guard let gi = snapshot.goals.firstIndex(where: { $0.id == goalID }),
              let oi = snapshot.goals[gi].plan.oneTimeActions.firstIndex(where: { $0.id == actionID }) else { return }
        snapshot.goals[gi].plan.oneTimeActions[oi].isDone.toggle()
        save()
    }

    // MARK: - Murais

    /// Fixados primeiro; o resto na ordem em que entrou.
    var boardsNewestFirst: [Board] {
        snapshot.boards.filter(\.isPinned) + snapshot.boards.filter { !$0.isPinned }
    }

    func togglePin(_ id: UUID) {
        guard let i = snapshot.boards.firstIndex(where: { $0.id == id }) else { return }
        snapshot.boards[i].isPinned.toggle()
        save()
    }

    var canGenerateBoards: Bool { Entitlements.canUse(.readyMadeBoards, plan: plan) }

    /// GERAR NOVOS pelo motor. Murais novos entram na reserva do dia.
    func generateBoards() {
        let boards = makeBoards(goals: snapshot.goals, focus: focusArea, quantity: 3,
                                seed: StableHash.fnv1a("lumea.gerar.\(today.dayNumber).\(snapshot.boards.count)"))
        if !boards.isEmpty {
            snapshot.boards.append(contentsOf: boards)
            snapshot.lastGeneration = today
            save()
            Task { await refreshReminders() }
        }
    }

    /// Folha "Gerar murais com esta meta?" (NewGoalBoardsPlanner). Devolve o resultado para a folha mostrar
    /// os murais criados (rodada 6b, item 45). A variação pelo número de murais faz "Gerar outros" no mesmo
    /// dia dar murais novos, com outros ids.
    @discardableResult
    func applyNewGoal(_ goalID: UUID, choice: NewGoalBoardsChoice) -> NewGoalBoardsOutcome? {
        guard let goal = goal(goalID) else { return nil }
        let others = snapshot.goals.filter { $0.id != goalID }
        let before = Set(snapshot.boards.map(\.id))
        var outcome = NewGoalBoardsPlanner.apply(choice, newGoal: goal, existingGoals: others, boards: snapshot.boards,
                                                 focusArea: focusArea,
                                                 catalog: boardCatalog,
                                                 today: today,
                                                 affirmations: AffirmationLibrary.affirmations(for: goal.area, language: language),
                                                 variant: snapshot.boards.count)
        // Nunca dois murais com o mesmo id.
        var seen = Set<UUID>()
        outcome.boards = outcome.boards.filter { seen.insert($0.id).inserted }
        outcome.addedBoardIDs = outcome.addedBoardIDs.filter { !before.contains($0) }
        snapshot.boards = outcome.boards
        save()
        publishForWidgets()
        Task { await refreshReminders() }
        return outcome
    }

    /// O catálogo de fotos dos murais pela escolha da pessoa (fotos do pacote ou só as dela).
    var boardCatalog: PhotoCatalog {
        catalog.fullCatalog(includingFaith: SubthemeCatalog.faithAllowed(for: snapshot.goals))
    }

    // MARK: - Fotos dos murais (rodada 6b, item 44)

    var boardPhotos: BoardPhotoChoice { snapshot.settings.boardPhotos }

    /// "Só as minhas fotos" só liga com foto importada (com área); devolve `false` quando não ligou.
    @discardableResult
    func setBoardPhotos(_ choice: BoardPhotoChoice) -> Bool {
        guard !isDemo else { return false }
        if choice == .onlyMine && !MyPhotosOnly.canTurnOn(snapshot.userPhotos) { return false }
        guard snapshot.settings.boardPhotos != choice else { return true }
        snapshot.settings.boardPhotos = choice
        remountForMyPhotos()
        save()
        publishForWidgets()
        Task { await saveBoardToAlbum() }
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

    /// As fotos dela ainda sem área passam pela Vision, uma por vez, fora da tela principal (a tela segue
    /// respondendo). A área dada vira sugestão, como na importação: ela muda em Suas fotos.
    func sortPhotosByArea() async {
        guard !isDemo, !sortingPhotos else { return }
        let pending = snapshot.userPhotos.filter { $0.area == nil }.map(\.id)
        guard !pending.isEmpty else { return }
        sortingPhotos = true
        defer { sortingPhotos = false }
        photoSorting = .running(done: 0, total: pending.count)
        var sorted: [UUID] = []
        var failed = 0
        for (i, id) in pending.enumerated() {
            let outcome = await Task.detached(priority: .utility) { PhotoClassifier.classify(savedPhoto: id) }.value
            switch outcome {
            case .area(let area):
                // Ela pode ter escolhido a área enquanto isso: a escolha dela vale.
                if let index = snapshot.userPhotos.firstIndex(where: { $0.id == id && $0.area == nil }) {
                    snapshot.userPhotos[index].area = area
                    sorted.append(id)
                }
            case .noMatch: break
            case .failed: failed += 1
            }
            photoSorting = .running(done: i + 1, total: pending.count)
        }
        if failed == pending.count {
            photoSorting = .failed
            return
        }
        snapshot.boards = UserPhotoBoards.place(snapshot.userPhotos.filter { sorted.contains($0.id) }, in: snapshot.boards)
        photoSorting = .finished(sorted: sorted.count, left: snapshot.userPhotos.filter { $0.area == nil }.count)
        save()
    }

    /// O conserto do item 47: primeiro as fotos ganham área, depois os murais voltam a ter fotos só da área deles.
    /// Se a Vision falhou em todas, os murais são consertados assim mesmo e o app tenta de novo ao abrir.
    private func applyAreaFix() async {
        await sortPhotosByArea()
        let goals = snapshot.goals
        let source = catalog
        let repaired = AreaBoards.repair(snapshot.boards, goals: goals) {
            AreaBoards.catalog(area: $0, goals: goals, source: source)
        }
        if repaired != snapshot.boards { snapshot.boards = repaired }
        if photoSorting != .failed { snapshot.settings.areaFixVersion = AreaBoards.fixVersion }
        save()
        publishForWidgets()
    }

    /// "Organizar de novo", depois da falha.
    func retryPhotoSorting() async { await applyAreaFix() }

    /// As fotos dela que ainda não têm área (não entram nos murais).
    var photosWithoutArea: Int { snapshot.userPhotos.filter { $0.area == nil }.count }

    /// O aviso do mural da área (seção 3 do AJUSTES_FOTOS_E_MURAIS.md).
    func photoNotice(area: LifeArea, layout: BoardLayout = .six) -> BoardPhotoNotice? {
        AreaBoards.notice(area: area, layout: layout, choice: snapshot.settings.boardPhotos, userPhotos: snapshot.userPhotos)
    }

    // MARK: - Editar um mural (rodada 6b, item 45)

    // Rodada 6b, item 48: as regras ficam no Core (`BoardEditing`); aqui, salvar sozinho e avisar o widget.

    /// As fotos que podem ir para o quadro `index` do mural (só da área dele, pela escolha "Fotos dos murais").
    func editChoices(forBoard id: UUID, at index: Int) -> [String] {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return [] }
        let catalog = BoardEditing.area(of: board).map {
            AreaBoards.catalog(area: $0, goals: snapshot.goals, source: catalog)
        } ?? boardCatalog
        return BoardEditing.choices(for: board, at: index, catalog: catalog)
    }

    func replacePhoto(inBoard id: UUID, at index: Int, with photoID: String) {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return }
        let catalog = BoardEditing.area(of: board).map {
            AreaBoards.catalog(area: $0, goals: snapshot.goals, source: catalog)
        } ?? boardCatalog
        updateBoard(BoardEditing.replacingPhoto(board, at: index, with: photoID, catalog: catalog))
    }

    /// A frase do mural; vazia tira a frase.
    func setAffirmation(_ text: String, ofBoard id: UUID) {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return }
        updateBoard(BoardEditing.settingAffirmation(board, text))
    }

    /// "Trocar frase": as frases da área do mural.
    func phraseSuggestions(forBoard id: UUID) -> [String] {
        guard let board = snapshot.boards.first(where: { $0.id == id }) else { return [] }
        return BoardEditing.phraseSuggestions(for: board, goals: snapshot.goals, language: language)
    }

    /// "Trocar todas as fotos". Devolve `false` quando a área não tem fotos para o mural.
    @discardableResult
    func remountBoard(_ id: UUID) -> Bool {
        guard let board = snapshot.boards.first(where: { $0.id == id }), let area = BoardEditing.area(of: board) else { return false }
        let catalog = AreaBoards.catalog(area: area, goals: snapshot.goals, source: catalog)
        let seed = StableHash.fnv1a(id.uuidString + String(Date().timeIntervalSince1970))
        guard let remounted = BoardEditing.remountingAll(board, catalog: catalog, seed: seed) else { return false }
        updateBoard(remounted)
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

    /// A aba Murais: o mural de hoje primeiro, depois os outros (fixados primeiro). No grátis, só os liberados.
    var carouselBoards: [Board] {
        let open = Set(rotationPool.map(\.id))
        let list = boardsNewestFirst.filter { plan == .paid || open.contains($0.id) }
        guard let today = todayBoard, let index = list.firstIndex(where: { $0.id == today.id }) else { return list }
        var ordered = list
        ordered.remove(at: index)
        return [today] + ordered
    }

    // MARK: - Fotos da própria pessoa (rodada 5a, item 35)

    /// "Usar nos murais": guarda as fotos com a área escolhida e já põe nos murais da área (fora dos fixados).
    func addUserPhotos(_ drafts: [PhotoDraft]) {
        guard !isDemo, !drafts.isEmpty else { return }
        let photos = drafts.map { UserPhoto(id: $0.id, area: $0.area, addedOn: today, sourceHash: $0.sourceHash,
                                            assetID: $0.assetID) }
        snapshot.userPhotos += photos
        snapshot.boards = UserPhotoBoards.place(photos, in: snapshot.boards)
        remountForMyPhotos()
        save()
        Task { await saveBoardToAlbum() }
    }

    /// Troca a área de uma foto: sai dos murais da área antiga e entra nos da nova.
    func setArea(_ area: LifeArea?, ofUserPhoto id: UUID) {
        guard !isDemo, let index = snapshot.userPhotos.firstIndex(where: { $0.id == id }),
              snapshot.userPhotos[index].area != area else { return }
        let photoID = PhotoSource.userPhotoID(id)
        snapshot.userPhotos[index].area = area
        let fallback = catalog.fullCatalog(includingFaith: SubthemeCatalog.faithAllowed(for: snapshot.goals))
        snapshot.boards = UserPhotoBoards.remove(photoID, from: snapshot.boards, catalog: fallback)
        snapshot.boards = UserPhotoBoards.place([snapshot.userPhotos[index]], in: snapshot.boards)
        save()
    }

    /// Tira a foto do app (a galeria do iPhone não muda) e dos murais.
    func removeUserPhoto(_ id: UUID) {
        guard !isDemo else { return }
        snapshot.userPhotos.removeAll { $0.id == id }
        let fallback = catalog.fullCatalog(includingFaith: SubthemeCatalog.faithAllowed(for: snapshot.goals))
        snapshot.boards = UserPhotoBoards.remove(PhotoSource.userPhotoID(id), from: snapshot.boards, catalog: fallback)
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
        guard let result = await AlbumImporter.importNew(albumID: linked.id, existing: snapshot.userPhotos) else { return }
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

    func setReviewWeekday(_ weekday: Int) {
        guard (1...7).contains(weekday) else { return }
        snapshot.settings.reviewWeekday = weekday
        save()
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
}
