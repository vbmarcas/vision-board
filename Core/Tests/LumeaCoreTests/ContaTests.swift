import XCTest
@testable import LumeaCore

/// Rodada 9 (decisão 55): a conta no iCloud da pessoa. O que vai para lá, como juntar dois aparelhos e a ida e volta.
final class ContaTests: XCTestCase {
    private let today = day(2026, 12, 23)

    private func goal(_ n: Int, _ text: String, area: LifeArea = .travel, rank: Int = 1, plan: ActionPlan = ActionPlan()) -> Goal {
        Goal(id: fixedID(n), area: area, text: text, priorityRank: rank, plan: plan)
    }

    private func board(_ n: Int, photos: [String] = ["a", "b", "c", "d"], title: String? = nil, pinned: Bool = false) -> Board {
        Board(id: fixedID(n), layout: .four, photos: photos.map { PhotoRef(id: $0, area: .travel) }, goalIDs: [],
              createdOn: today, isPinned: pinned, title: title, area: .travel)
    }

    private func photo(_ n: Int, hash: String? = nil, asset: String? = nil, area: LifeArea? = .travel,
                       byHand: Bool = false) -> UserPhoto {
        UserPhoto(id: fixedID(n), area: area, addedOn: today, sourceHash: hash, assetID: asset,
                  areaSource: byHand ? .manual : .siglip)
    }

    private func used(goals: [Goal] = [], boards: [Board] = [], photos: [UserPhoto] = []) -> AppSnapshot {
        var s = AppSnapshot(goals: goals, boards: boards, userPhotos: photos)
        s.settings.onboardingDone = true
        return s
    }

    // MARK: O que vai para a conta

    func testOQueESoDesteIPhoneNaoVaiParaAConta() throws {
        var mine = used(goals: [goal(1, "Conhecer o Japão")], photos: [photo(10, asset: "galeria/123")])
        mine.settings.lastKnownSubscription = .paid
        mine.linkedAlbum = LinkedAlbum(id: "album-local", title: "Vision Board", photoCount: 40)
        let sent = mine.forAccount
        XCTAssertNotEqual(sent.settings.installationID, mine.settings.installationID)
        XCTAssertNil(sent.settings.lastKnownSubscription, "a assinatura vem da App Store de cada iPhone")
        XCTAssertNil(sent.linkedAlbum)
        XCTAssertNil(sent.userPhotos[0].assetID)
        XCTAssertEqual(sent.goals, mine.goals)
        XCTAssertEqual(sent.forAccount, sent, "de novo dá o mesmo")
        XCTAssertEqual(sent.keepingLocalParts(of: mine), mine, "o que é deste iPhone volta")
        guard case .loaded(let read) = AppSnapshot.decode(sent.encoded()) else { return XCTFail("não leu") }
        XCTAssertEqual(read, sent, "gravar e ler não muda nada: sem mudança, não grava de novo")
    }

    func testDadoAntigoGuardaAsFotosNaConta() throws {
        let old = try JSONDecoder().decode(AppSettings.self, from: Data("{}".utf8))
        XCTAssertTrue(old.accountPhotos)
        var off = AppSettings()
        off.accountPhotos = false
        XCTAssertFalse(try roundTrip(off).accountPhotos)
    }

    // MARK: Juntar

    func testIPhoneNovoRecebeTudo() {
        var account = used(goals: [goal(1, "Inglês", area: .studies)], boards: [board(2)], photos: [photo(3)])
        account.settings.reviewWeekday = 6
        account.settings.boardPhotos = .onlyMine
        account.settings.notifications = NotificationSettings(times: [TimeOfDay(hour: 9, minute: 30)!])
        let new = AppSnapshot()
        let merged = SnapshotMerge.merge(base: nil, local: new, remote: account.forAccount)
        XCTAssertEqual(merged.goals, account.goals)
        XCTAssertEqual(merged.boards, account.boards)
        XCTAssertEqual(merged.userPhotos.map(\.id), [fixedID(3)])
        XCTAssertTrue(merged.settings.onboardingDone, "não passa pelo início de novo")
        XCTAssertEqual(merged.settings.reviewWeekday, 6)
        XCTAssertEqual(merged.settings.boardPhotos, .onlyMine)
        XCTAssertEqual(merged.settings.notifications.times, [TimeOfDay(hour: 9, minute: 30)!])
        XCTAssertEqual(merged.settings.installationID, new.settings.installationID)
    }

    func testIPhoneQuePerdeuOsDadosNaoApagaAConta() {
        let base = used(goals: [goal(1, "Japão")], boards: [board(2)])
        let merged = SnapshotMerge.merge(base: base, local: AppSnapshot(), remote: base)
        XCTAssertEqual(merged.goals.map(\.text), ["Japão"], "em branco não é o mesmo que apagado por ela")
        XCTAssertEqual(merged.boards.count, 1)
        // Quem apagou tudo à mão já passou pelo início: aí vale o que ela fez.
        XCTAssertTrue(SnapshotMerge.merge(base: base, local: used(), remote: base).goals.isEmpty)
    }

    func testPrimeiraVezComCoisasNosDoisLadosSomaTudo() {
        let local = used(goals: [goal(1, "Meta daqui")], boards: [board(2)])
        let account = used(goals: [goal(3, "Meta da conta")], boards: [board(4)])
        let merged = SnapshotMerge.merge(base: nil, local: local, remote: account)
        XCTAssertEqual(merged.goals.map(\.text), ["Meta daqui", "Meta da conta"])
        XCTAssertEqual(merged.boards.map(\.id), [fixedID(2), fixedID(4)])
    }

    func testCadaLadoMudaUmaCoisa() {
        let base = used(goals: [goal(1, "A"), goal(2, "B")], boards: [board(5), board(6)])
        var local = base, remote = base
        local.goals[0].text = "A mudada aqui"
        local.goals.append(goal(3, "Nova aqui"))
        local.boards.removeAll { $0.id == fixedID(5) }
        remote.goals[1].text = "B mudada lá"
        remote.goals.append(goal(4, "Nova lá"))
        remote.boards[1].title = "Título de lá"
        let merged = SnapshotMerge.merge(base: base, local: local, remote: remote)
        XCTAssertEqual(merged.goals.map(\.text), ["A mudada aqui", "B mudada lá", "Nova aqui", "Nova lá"])
        XCTAssertEqual(merged.boards.map(\.id), [fixedID(6)], "o mural apagado aqui não volta")
        XCTAssertEqual(merged.boards[0].title, "Título de lá")
        // O outro lado, com as mesmas três versões, chega ao mesmo conteúdo.
        let other = SnapshotMerge.merge(base: base, local: remote, remote: local)
        XCTAssertEqual(Set(other.goals.map(\.text)), Set(merged.goals.map(\.text)))
        XCTAssertEqual(other.boards, merged.boards)
    }

    func testApagadaDeUmLadoEMudadaDoOutroFica() {
        let base = used(goals: [goal(1, "Meta")])
        var edited = base
        edited.goals[0].text = "Meta com texto novo"
        var deleted = base
        deleted.goals = []
        XCTAssertEqual(SnapshotMerge.merge(base: base, local: edited, remote: deleted).goals.map(\.text), ["Meta com texto novo"])
        XCTAssertEqual(SnapshotMerge.merge(base: base, local: deleted, remote: edited).goals.map(\.text), ["Meta com texto novo"])
        XCTAssertTrue(SnapshotMerge.merge(base: base, local: base, remote: deleted).goals.isEmpty, "apagada e sem mudança: sai")
        XCTAssertTrue(SnapshotMerge.merge(base: base, local: deleted, remote: base).goals.isEmpty)
    }

    func testAMesmaMetaMudadaNosDoisCampoACampo() {
        let base = used(goals: [goal(1, "Correr", area: .healthAndBody)])
        var local = base, remote = base
        local.goals[0].text = "Correr 5 km"
        remote.goals[0].nickname = "Corrida"
        remote.goals[0].text = "Correr na praia"
        let merged = SnapshotMerge.merge(base: base, local: local, remote: remote)
        XCTAssertEqual(merged.goals[0].text, "Correr 5 km", "o mesmo campo: vale este iPhone")
        XCTAssertEqual(merged.goals[0].nickname, "Corrida", "o que só o outro mudou entra")
    }

    func testMarcacoesDosHabitosDosDoisLados() {
        var habit = RecurringAction(id: fixedID(20), title: "Treinar", frequency: .weekly, timesPerPeriod: 3)
        habit.markDone(on: day(2026, 12, 21))
        let base = used(goals: [goal(1, "Corpo", plan: ActionPlan(recurringActions: [habit]))])
        var local = base, remote = base
        local.goals[0].plan.recurringActions[0].markDone(on: day(2026, 12, 22))
        remote.goals[0].plan.recurringActions[0].markDone(on: day(2026, 12, 23))
        let days = SnapshotMerge.merge(base: base, local: local, remote: remote).goals[0].plan.recurringActions[0].completions
        XCTAssertEqual(days, [day(2026, 12, 21), day(2026, 12, 22), day(2026, 12, 23)])

        // Desmarcada aqui, marcada outra lá: a desmarcada não volta.
        var undone = base
        undone.goals[0].plan.recurringActions[0].unmarkDone(inPeriodOf: day(2026, 12, 21))
        let after = SnapshotMerge.merge(base: base, local: undone, remote: remote).goals[0].plan.recurringActions[0].completions
        XCTAssertEqual(after, [day(2026, 12, 23)])

        // Sem ponto de partida, o mesmo dia não conta duas vezes.
        let first = SnapshotMerge.merge(base: nil, local: local, remote: remote).goals[0].plan.recurringActions[0].completions
        XCTAssertEqual(first, [day(2026, 12, 21), day(2026, 12, 22), day(2026, 12, 23)])
    }

    func testAMesmaMarcacaoNosDoisLadosContaUmaVez() {
        var habit = RecurringAction(id: fixedID(20), title: "Meditar", frequency: .daily, timesPerPeriod: 1)
        func plan() -> AppSnapshot { used(goals: [goal(1, "Calma", plan: ActionPlan(recurringActions: [habit]))]) }
        let base = plan()
        habit.markDone(on: day(2026, 12, 22))
        let marked = plan()
        habit.markDone(on: day(2026, 12, 23))
        let next = plan()
        // Marcou no dia 22 nos dois aparelhos (ou a conta recebeu e este iPhone não soube), e no dia 23 só aqui.
        let merged = SnapshotMerge.merge(base: base, local: next, remote: marked)
        XCTAssertEqual(merged.goals[0].plan.recurringActions[0].completions, [day(2026, 12, 22), day(2026, 12, 23)])
        // Juntar de novo o que já foi junto não muda nada.
        XCTAssertEqual(SnapshotMerge.merge(base: base, local: merged, remote: marked), merged)
        XCTAssertEqual(SnapshotMerge.merge(base: base, local: merged, remote: merged), merged)
    }

    func testTarefaFeitaEmUmAparelhoFicaFeita() {
        let task = OneTimeAction(id: fixedID(30), title: "Tirar o passaporte")
        let base = used(goals: [goal(1, "Japão", plan: ActionPlan(oneTimeActions: [task]))])
        var local = base, remote = base
        local.goals[0].plan.oneTimeActions[0].title = "Renovar o passaporte"
        remote.goals[0].plan.oneTimeActions[0].isDone = true
        let merged = SnapshotMerge.merge(base: base, local: local, remote: remote).goals[0].plan.oneTimeActions[0]
        XCTAssertEqual(merged.title, "Renovar o passaporte")
        XCTAssertTrue(merged.isDone)
        // Ao contrário também: feita aqui e com nome novo no outro.
        let other = SnapshotMerge.merge(base: base, local: remote, remote: local).goals[0].plan.oneTimeActions[0]
        XCTAssertEqual(other, merged)
        // Desmarcada aqui e com nome novo no outro: não volta a ficar feita.
        var done = base, undone = base
        done.goals[0].plan.oneTimeActions[0].isDone = true
        var renamed = done
        renamed.goals[0].plan.oneTimeActions[0].title = "Renovar o passaporte"
        undone.goals[0].plan.oneTimeActions[0].isDone = false
        let third = SnapshotMerge.merge(base: done, local: undone, remote: renamed).goals[0].plan.oneTimeActions[0]
        XCTAssertEqual(third.title, "Renovar o passaporte")
        XCTAssertFalse(third.isDone)
    }

    func testEscolhasSoMudamPeloLadoQueMudou() {
        var base = used()
        base.settings.reviewWeekday = 1
        base.settings.areaFixVersion = 2
        var local = base, remote = base
        local.settings.boardPhotos = .onlyMine
        remote.settings.reviewWeekday = 5
        remote.settings.areaFixVersion = 1
        let merged = SnapshotMerge.merge(base: base, local: local, remote: remote)
        XCTAssertEqual(merged.settings.boardPhotos, .onlyMine)
        XCTAssertEqual(merged.settings.reviewWeekday, 5)
        XCTAssertEqual(merged.settings.areaFixVersion, 1, "o conserto dos murais roda de novo para os que vieram de lá")
    }

    func testAMesmaFotoTrazidaNosDoisAparelhosFicaUmaVez() {
        let local = used(boards: [board(2, photos: [PhotoSource.userPhotoID(fixedID(10)), "b", "c", "d"])],
                         photos: [photo(10, hash: "igual")])
        let account = used(boards: [board(3, photos: [PhotoSource.userPhotoID(fixedID(11)), PhotoSource.userPhotoID(fixedID(12)), "c", "d"])],
                           photos: [photo(11, hash: "igual", area: .love, byHand: true), photo(12, hash: "outra")])
        let merged = SnapshotMerge.merge(base: nil, local: local, remote: account)
        XCTAssertEqual(merged.userPhotos.map(\.id), [fixedID(11), fixedID(12)], "fica a da conta, que os outros aparelhos já têm")
        XCTAssertEqual(merged.userPhotos[0].area, .love, "com a área que ela tinha escolhido à mão")
        XCTAssertEqual(merged.boards[0].photos[0].id, PhotoSource.userPhotoID(fixedID(11)), "o mural daqui aponta para ela")
        XCTAssertEqual(merged.boards[1], account.boards[0], "o da conta não muda")
        // O arquivo deste iPhone serve para a que ficou: nada precisa descer.
        let gone = local.userPhotos.filter { old in !merged.userPhotos.contains { $0.id == old.id } }
        XCTAssertEqual(SnapshotMerge.sameFiles(gone: gone, now: merged.userPhotos), [fixedID(11): fixedID(10)])
        // A área escolhida à mão aqui vale para a que ficou, e ela continua sendo a mesma da galeria.
        var mine = photo(10, hash: "igual", area: .travel, byHand: true)
        mine.assetID = "galeria"
        let other = SnapshotMerge.merge(base: nil, local: used(photos: [mine]), remote: used(photos: [photo(11, hash: "igual")]))
        XCTAssertEqual(other.userPhotos.map(\.id), [fixedID(11)])
        XCTAssertEqual(other.userPhotos[0].area, .travel)
        XCTAssertEqual(other.userPhotos[0].assetID, "galeria")
    }

    func testConsertosDeVersaoNaoVoltamAtras() {
        var before = used(goals: [goal(1, "Meta")])
        before.settings.photoEngineVersion = 2
        before.settings.areaFixVersion = 1
        var after = before
        after.settings.photoEngineVersion = 3
        after.settings.areaFixVersion = 2
        func versions(_ base: AppSnapshot?, _ local: AppSnapshot, _ remote: AppSnapshot) -> [Int] {
            let settings = SnapshotMerge.merge(base: base, local: local, remote: remote).settings
            return [settings.photoEngineVersion, settings.areaFixVersion]
        }
        XCTAssertEqual(versions(before, after, before), [3, 2], "feito aqui: a conta passa para a versão nova")
        XCTAssertEqual(versions(before, before, after), [3, 2], "feito no outro aparelho")
        XCTAssertEqual(versions(nil, after, before), [2, 1], "a primeira vez: o que veio da conta ainda não passou por eles")
        var new = AppSnapshot()
        new.settings.photoEngineVersion = 3
        new.settings.areaFixVersion = 2
        XCTAssertEqual(versions(nil, new, before), [2, 1], "iPhone novo: tudo veio da conta")
    }

    func testDadosDaquiQueNaoAbriramNaoApagamAConta() {
        let account = used(goals: [goal(1, "Japão")], boards: [board(2)])
        let base = AccountBase(accountID: fixedID(50), snapshot: account, photos: [])
        // O banco não abriu, e ela refez o início: já não está em branco, e o que falta não foi apagado por ela.
        let again = used(goals: [goal(3, "Meta refeita")])
        let merged = SnapshotMerge.merge(base: base.forgotten.snapshot, local: again, remote: account)
        XCTAssertEqual(Set(merged.goals.map(\.text)), ["Japão", "Meta refeita"])
        XCTAssertEqual(merged.boards.count, 1)
        XCTAssertEqual(base.forgotten.accountID, base.accountID)
    }

    // MARK: As fotos

    func testPlanoDasFotos() {
        let photos = [photo(1), photo(2), photo(3)]
        let here: Set<UUID> = [fixedID(1), fixedID(2)]
        let account: Set<UUID> = [fixedID(2), fixedID(3), fixedID(9)]
        let plan = AccountPhotoPlan(photos: photos, here: here, inAccount: account, keepsPhotos: true)
        XCTAssertEqual(plan.upload, [fixedID(1)])
        XCTAssertEqual(plan.download, [fixedID(3)])
        XCTAssertEqual(plan.remove, [fixedID(9)], "a que ela tirou do app sai da conta")
        let off = AccountPhotoPlan(photos: photos, here: here, inAccount: account, keepsPhotos: false)
        XCTAssertEqual(off.upload, [])
        XCTAssertEqual(off.download, [fixedID(3)], "a que só existe na conta desce antes de sair de lá")
        XCTAssertEqual(off.remove, [fixedID(2), fixedID(9)])
    }

    // MARK: A ida e volta

    func testPrimeiroIPhoneCriaAContaEOSegundoRecebe() async throws {
        let cloud = FakeCloud()
        let first = Phone(used(goals: [goal(1, "Japão")], boards: [board(2)], photos: (10..<23).map { photo($0) }))
        await first.keepFiles(Set((10..<23).map(fixedID)))
        let a = await first.sync(cloud)
        XCTAssertNil(a.problem)
        XCTAssertEqual(a.photosLeft, 0)
        let saved = await cloud.photos
        XCTAssertEqual(saved.count, 13)

        let second = Phone(AppSnapshot())
        let b = await second.sync(cloud)
        XCTAssertNil(b.problem)
        XCTAssertEqual(b.base?.accountID, a.base?.accountID)
        let restored = await second.snapshot
        XCTAssertEqual(restored.goals.map(\.text), ["Japão"])
        XCTAssertTrue(restored.settings.onboardingDone)
        let files = await second.files
        XCTAssertEqual(files.count, 13, "as fotos desceram")
    }

    func testSemMudancaNaoGravaDeNovo() async {
        let cloud = FakeCloud()
        let phone = Phone(used(goals: [goal(1, "Japão")]))
        _ = await phone.sync(cloud)
        let before = await cloud.stores
        _ = await phone.sync(cloud)
        _ = await phone.sync(cloud)
        let after = await cloud.stores
        XCTAssertEqual(before, after)
    }

    func testDoisAparelhosGravandoJuntosNaoPerdemNada() async {
        let cloud = FakeCloud()
        let a = Phone(used(goals: [goal(1, "Japão")]))
        _ = await a.sync(cloud)
        let b = Phone(AppSnapshot())
        _ = await b.sync(cloud)
        let fromA = goal(2, "Meta do A"), fromB = goal(3, "Meta do B")
        await a.change { $0.goals.append(fromA) }
        await b.change { $0.goals.append(fromB) }
        // O B grava enquanto o A está no meio da ida e volta: o A lê de novo e junta.
        await cloud.whenLoaded { _ = await b.sync(cloud) }
        let result = await a.sync(cloud)
        XCTAssertNil(result.problem)
        let mine = await a.snapshot
        XCTAssertEqual(Set(mine.goals.map(\.text)), ["Japão", "Meta do A", "Meta do B"])
        _ = await b.sync(cloud)
        let theirs = await b.snapshot
        XCTAssertEqual(Set(theirs.goals.map(\.text)), ["Japão", "Meta do A", "Meta do B"])
    }

    func testContaApagadaEmOutroAparelhoNaoApagaEsteIPhone() async {
        let cloud = FakeCloud()
        let phone = Phone(used(goals: [goal(1, "Japão")], photos: [photo(5)]))
        await phone.keepFiles([fixedID(5)])
        _ = await phone.sync(cloud)
        await cloud.erase()
        let result = await phone.sync(cloud)
        XCTAssertTrue(result.accountGone)
        let kept = await phone.snapshot
        XCTAssertEqual(kept.goals.count, 1, "as metas daqui ficam")
        let exists = await cloud.exists
        XCTAssertFalse(exists, "a conta apagada não renasce sozinha")
    }

    func testOutraContaNoICloudNaoApagaNadaDaqui() async {
        let cloud = FakeCloud()
        let phone = Phone(used(goals: [goal(1, "Japão")]))
        _ = await phone.sync(cloud)
        // O iCloud do iPhone trocou de dono: lá existe a conta de outra pessoa.
        let other = FakeCloud()
        let stranger = Phone(used(goals: [goal(7, "Meta de outra pessoa")]))
        _ = await stranger.sync(other)
        let result = await phone.sync(other)
        XCTAssertTrue(result.accountGone)
        let kept = await phone.snapshot
        XCTAssertEqual(kept.goals.map(\.text), ["Japão"])
        let untouched = await other.goalTexts
        XCTAssertEqual(untouched, ["Meta de outra pessoa"])
    }

    func testEntrarDeNovoNaoTrazCoisaVelhaPorCima() async {
        let cloud = FakeCloud()
        let old = Phone(used(goals: [goal(1, "Japão"), goal(2, "Apagada depois")]))
        _ = await old.sync(cloud)
        // Saiu da conta neste, usou o outro por um mês, e volta a entrar neste.
        let new = Phone(AppSnapshot())
        _ = await new.sync(cloud)
        await new.change { $0.goals[0].text = "Japão e Coreia"; $0.goals.remove(at: 1) }
        _ = await new.sync(cloud)
        let result = await old.sync(cloud, joining: true)
        XCTAssertNil(result.problem)
        let texts = await old.snapshot.goals.map(\.text), there = await cloud.goalTexts
        XCTAssertEqual(texts, ["Japão e Coreia"])
        XCTAssertEqual(there, ["Japão e Coreia"])
    }

    func testEntrarDepoisDeAContaTerSidoRefeitaSomaTudo() async {
        let cloud = FakeCloud()
        let old = Phone(used(goals: [goal(1, "Daqui")]))
        _ = await old.sync(cloud)
        await cloud.erase()
        let new = Phone(used(goals: [goal(2, "Da conta nova")]))
        _ = await new.sync(cloud)
        let result = await old.sync(cloud, joining: true)
        XCTAssertFalse(result.accountGone, "ela acabou de entrar: não é a hora de sair sozinho")
        let texts = await cloud.goalTexts
        XCTAssertEqual(Set(texts), ["Daqui", "Da conta nova"])
        // Sem nada lá, entrar cria a conta com o que está aqui.
        await cloud.erase()
        let again = await old.sync(cloud, joining: true)
        XCTAssertFalse(again.accountGone)
        XCTAssertNil(again.problem)
        let back = await cloud.goalTexts
        XCTAssertEqual(back.count, 2)
    }

    func testVersaoMaisNovaOuPacoteIlegivelNuncaSaoSobrescritos() async throws {
        let cloud = FakeCloud()
        var newer = used(goals: [goal(1, "Da versão nova")])
        newer.schemaVersion = AppSnapshot.schemaVersion + 1
        await cloud.put(newer.encoded())
        let phone = Phone(used(goals: [goal(2, "Daqui")]))
        let a = await phone.sync(cloud)
        XCTAssertEqual(a.problem, .needsUpdate)
        await cloud.put(Data("lixo".utf8))
        let b = await phone.sync(cloud)
        XCTAssertEqual(b.problem, .unreadable)
        let stores = await cloud.stores
        XCTAssertEqual(stores, 0)
    }

    func testICloudCheioGuardaAsMetasEDizQuantasFotosFaltam() async {
        let cloud = FakeCloud()
        await cloud.limitPhotos(to: 7)
        let phone = Phone(used(goals: [goal(1, "Japão")], photos: (10..<22).map { photo($0) }))
        await phone.keepFiles(Set((10..<22).map(fixedID)))
        let result = await phone.sync(cloud)
        XCTAssertEqual(result.problem, .full)
        XCTAssertEqual(result.photosLeft, 7, "a 1ª leva de 5 subiu; as outras 7 esperam espaço")
        let texts = await cloud.goalTexts
        XCTAssertEqual(texts, ["Japão"], "as metas foram")
        // Liberou espaço: só as que faltavam sobem.
        await cloud.limitPhotos(to: 100)
        let sentBefore = await cloud.sent
        let again = await phone.sync(cloud)
        XCTAssertNil(again.problem)
        XCTAssertEqual(again.photosLeft, 0)
        let sentAfter = await cloud.sent
        XCTAssertEqual(sentAfter - sentBefore, 7)
    }

    func testDesligarAsFotosTiraDaContaENaoDoIPhone() async {
        let cloud = FakeCloud()
        let phone = Phone(used(photos: [photo(1), photo(2)]))
        await phone.keepFiles([fixedID(1), fixedID(2)])
        _ = await phone.sync(cloud)
        await phone.change { $0.settings.accountPhotos = false }
        let result = await phone.sync(cloud)
        XCTAssertNil(result.problem)
        let left = await cloud.photos
        XCTAssertTrue(left.isEmpty)
        let files = await phone.files
        XCTAssertEqual(files.count, 2)
    }

    func testICloudCheioTiraAsFotosAntesDeGuardar() async {
        let cloud = FakeCloud()
        let phone = Phone(used(goals: [goal(1, "Japão")], photos: [photo(1), photo(2)]))
        await phone.keepFiles([fixedID(1), fixedID(2)])
        _ = await phone.sync(cloud)
        await cloud.fill() // nada mais cabe, nem o pacote, até sair alguma foto
        await phone.change { $0.settings.accountPhotos = false; $0.goals[0].text = "Japão em abril" }
        let result = await phone.sync(cloud)
        XCTAssertNil(result.problem, "o app sugere desligar as fotos: isso precisa abrir espaço")
        let left = await cloud.photos, listed = await cloud.listedPhotos, texts = await cloud.goalTexts
        XCTAssertTrue(left.isEmpty)
        XCTAssertTrue(listed.isEmpty)
        XCTAssertEqual(texts, ["Japão em abril"])
    }

    func testInternetQueCaiDepoisDeApagarNaoDeixaAListaMentir() async {
        let cloud = FakeCloud()
        let phone = Phone(used(goals: [goal(1, "Meta")], photos: [photo(1), photo(2)]))
        await phone.keepFiles([fixedID(1), fixedID(2)])
        _ = await phone.sync(cloud)
        await phone.change { $0.settings.accountPhotos = false }
        await cloud.dropAfterRemoving() // apagou as fotos, e a lista não chegou a ser gravada
        _ = await phone.sync(cloud, closing: true)
        let gone = await cloud.photos, listed = await cloud.listedPhotos
        XCTAssertTrue(gone.isEmpty)
        XCTAssertEqual(listed.count, 2, "a lista da conta ainda diz que elas estão lá")
        // Ligou de novo: o app sabe que elas saíram e sobe as duas.
        await cloud.fail(with: nil)
        await phone.change { $0.settings.accountPhotos = true }
        let result = await phone.sync(cloud)
        XCTAssertNil(result.problem)
        let back = await cloud.photos
        XCTAssertEqual(back, [fixedID(1), fixedID(2)], "\"Tudo guardado\" precisa ser verdade")
    }

    func testSemInternetFicaParaDepois() async {
        let cloud = FakeCloud()
        await cloud.fail(with: .offline)
        let phone = Phone(used(goals: [goal(1, "Japão")]))
        let result = await phone.sync(cloud)
        XCTAssertEqual(result.problem, .offline)
        XCTAssertNil(result.base)
        await cloud.fail(with: nil)
        let again = await phone.sync(cloud)
        XCTAssertNil(again.problem)
        XCTAssertNotNil(again.base)
    }

    func testErroDePassagemNaoDaAFotoPorPerdida() async {
        let cloud = FakeCloud()
        let old = Phone(used(photos: [photo(1), photo(2)]))
        await old.keepFiles([fixedID(1), fixedID(2)])
        _ = await old.sync(cloud)
        // O iPhone antigo não existe mais: a conta tem a única cópia, e uma das fotos falha na primeira tentativa.
        await cloud.stumble(on: fixedID(2))
        let new = Phone(AppSnapshot())
        let first = await new.sync(cloud)
        XCTAssertEqual(first.photosLeft, 1)
        XCTAssertNotNil(first.problem, "a tela diz que ainda falta")
        let listed = await cloud.listedPhotos
        XCTAssertEqual(listed, [fixedID(1), fixedID(2)], "continua na lista da conta")
        await cloud.stumble(on: nil)
        let second = await new.sync(cloud)
        XCTAssertNil(second.problem)
        let files = await new.files
        XCTAssertEqual(files, [fixedID(1), fixedID(2)])
    }

    func testFecharOAppNoMeioDasFotosNaoTrazDeVoltaOQueElaApagou() async {
        let cloud = FakeCloud()
        let phone = Phone(used(goals: [goal(1, "Japão")]))
        _ = await phone.sync(cloud)
        let mistake = goal(2, "Meta por engano"), picture = photo(5)
        await phone.change { $0.goals.append(mistake); $0.userPhotos = [picture] }
        await phone.keepFiles([fixedID(5)])
        // As metas chegam à conta, e o app fecha enquanto a foto sobe.
        await phone.sync(cloud, closing: true)
        let texts = await cloud.goalTexts
        XCTAssertEqual(texts, ["Japão", "Meta por engano"])
        await phone.change { $0.goals.removeAll { $0.id == mistake.id } }
        let result = await phone.sync(cloud)
        XCTAssertNil(result.problem)
        let here = await phone.snapshot, there = await cloud.goalTexts
        XCTAssertEqual(here.goals.map(\.text), ["Japão"], "a meta apagada não volta")
        XCTAssertEqual(there, ["Japão"])
    }

    func testRespostaPerdidaNaoContaAMarcacaoEmDobro() async {
        let cloud = FakeCloud()
        let habit = RecurringAction(id: fixedID(20), title: "Meditar", frequency: .daily, timesPerPeriod: 1)
        let phone = Phone(used(goals: [goal(1, "Calma", plan: ActionPlan(recurringActions: [habit]))]))
        _ = await phone.sync(cloud)
        let first = day(2026, 12, 22), second = day(2026, 12, 23)
        await phone.change { $0.goals[0].plan.recurringActions[0].markDone(on: first) }
        await cloud.loseNextAnswer() // gravou, e a internet caiu antes da resposta
        let lost = await phone.sync(cloud)
        XCTAssertEqual(lost.problem, .offline)
        XCTAssertFalse(lost.saved, "sem a resposta, a tela não diz que guardou")
        await phone.change { $0.goals[0].plan.recurringActions[0].markDone(on: second) }
        let result = await phone.sync(cloud)
        XCTAssertNil(result.problem)
        XCTAssertTrue(result.saved)
        let here = await phone.snapshot
        XCTAssertEqual(here.goals[0].plan.recurringActions[0].completions, [first, second])
    }

    func testAsFotosContinuamDeOndePararam() async {
        let cloud = FakeCloud()
        let all = (100..<160).map { photo($0) }
        let phone = Phone(used(goals: [goal(1, "Japão")], photos: all))
        await phone.keepFiles(Set(all.map(\.id)))
        await cloud.drop(afterSending: 45) // a internet cai com 45 das 60 fotos na conta
        let result = await phone.sync(cloud, closing: true)
        XCTAssertEqual(result.problem, .offline)
        XCTAssertTrue(result.saved, "as metas já estavam guardadas")
        XCTAssertEqual(result.photosLeft, 15)
        await cloud.drop(afterSending: .max)
        await cloud.fail(with: nil)
        let again = await phone.sync(cloud)
        XCTAssertNil(again.problem)
        let sent = await cloud.sent, listed = await cloud.listedPhotos
        XCTAssertEqual(sent, 65, "a lista tinha ido com 40: só a última leva sobe de novo")
        XCTAssertEqual(listed.count, 60)
    }

    func testOutroAparelhoNoMeioDasFotosNaoFazSubirTudoDeNovo() async {
        let cloud = FakeCloud()
        let a = Phone(used(goals: [goal(1, "Japão")]))
        _ = await a.sync(cloud)
        let b = Phone(AppSnapshot())
        _ = await b.sync(cloud)
        let all = (100..<112).map { photo($0) }, fromB = goal(3, "Meta do B")
        await a.change { $0.userPhotos = all }
        await a.keepFiles(Set(all.map(\.id)))
        await b.change { $0.goals.append(fromB) }
        await cloud.whenSent { _ = await b.sync(cloud) } // o B grava enquanto as fotos do A sobem
        let result = await a.sync(cloud)
        XCTAssertNil(result.problem)
        let sent = await cloud.sent, listed = await cloud.listedPhotos, mine = await a.snapshot
        XCTAssertEqual(sent, 12, "cada foto sobe uma vez")
        XCTAssertEqual(listed.count, 12)
        XCTAssertEqual(mine.goals.map(\.text), ["Japão", "Meta do B"])
    }

    func testFotoQueSumiuDaContaSobeDeNovo() async {
        let cloud = FakeCloud()
        let a = Phone(used(photos: [photo(1)]))
        await a.keepFiles([fixedID(1)])
        _ = await a.sync(cloud)
        await cloud.losePhoto(fixedID(1))
        // Um aparelho sem o arquivo descobre que ela não está lá e corrige a lista.
        let b = Phone(AppSnapshot())
        _ = await b.sync(cloud)
        _ = await a.sync(cloud)
        let photos = await cloud.photos
        XCTAssertEqual(photos, [fixedID(1)])
    }
}

// MARK: - Um iPhone e um iCloud de mentira

private actor Phone {
    private(set) var snapshot: AppSnapshot
    private(set) var files: Set<UUID> = []
    private var base: AccountBase?

    init(_ snapshot: AppSnapshot) { self.snapshot = snapshot }

    func keepFiles(_ ids: Set<UUID>) { files = ids }
    func change(_ edit: @Sendable (inout AppSnapshot) -> Void) { edit(&snapshot) }

    private func keep(_ new: AccountBase) { base = new }

    private func join(_ base: AccountBase?, _ remote: AppSnapshot?) -> AppSnapshot {
        if let remote { snapshot = SnapshotMerge.merge(base: base?.snapshot, local: snapshot, remote: remote) }
        return snapshot.forAccount
    }

    private func received(_ ids: Set<UUID>) { files.formUnion(ids) }

    /// `closing`: o app fecha antes do fim. Só vale o que foi gravado no caminho (`keep`).
    @discardableResult
    func sync(_ cloud: FakeCloud, closing: Bool = false, joining: Bool = false) async -> AccountSyncResult {
        let mine = PhoneCloud(cloud: cloud) { [weak self] in await self?.received($0) }
        let result = await AccountSync.run(cloud: mine, base: base, joining: joining, photosHere: { await self.files },
                                           join: { await self.join($0, $1) }, keep: { await self.keep($0) })
        if !closing { base = result.accountGone ? nil : result.base }
        return result
    }
}

/// O iCloud visto de um aparelho: as fotos que chegam vão para os arquivos dele.
private struct PhoneCloud: AccountCloud {
    let cloud: FakeCloud
    let received: @Sendable (Set<UUID>) async -> Void

    func load() async throws -> AccountPackage? { try await cloud.load() }
    func create() async throws { try await cloud.create() }
    func store(_ data: Data, accountID: UUID, photos: Set<UUID>, replacing tag: String?) async throws -> String {
        try await cloud.store(data, accountID: accountID, photos: photos, replacing: tag)
    }
    func sendPhotos(_ ids: [UUID]) async throws -> Set<UUID> { try await cloud.sendPhotos(ids) }
    func fetchPhotos(_ ids: [UUID]) async throws -> AccountPhotoFetch {
        let fetch = try await cloud.fetchPhotos(ids)
        await received(fetch.came)
        return fetch
    }
    func removePhotos(_ ids: [UUID]) async throws { try await cloud.removePhotos(ids) }
    func eraseAll() async throws { await cloud.erase() }
}

private actor FakeCloud {
    private(set) var exists = false
    private(set) var photos: Set<UUID> = []
    private(set) var stores = 0
    private(set) var sent = 0
    private var package: AccountPackage?
    private var version = 0
    private var limit = Int.max
    private var failure: AccountProblem?
    private var stumbles: UUID?
    private var afterLoad: (@Sendable () async -> Void)?
    private var afterSend: (@Sendable () async -> Void)?
    private var losesAnswer = false
    private var isFull = false
    private var dropsAfter = Int.max
    private var dropsAfterRemoving = false

    var goalTexts: [String] {
        guard let package, case .loaded(let s) = AppSnapshot.decode(package.data) else { return [] }
        return s.goals.map(\.text)
    }

    func limitPhotos(to n: Int) { limit = n }
    func fail(with problem: AccountProblem?) { failure = problem }
    func whenLoaded(_ action: @escaping @Sendable () async -> Void) { afterLoad = action }
    func losePhoto(_ id: UUID) { photos.remove(id) }
    func stumble(on id: UUID?) { stumbles = id }
    func whenSent(_ action: @escaping @Sendable () async -> Void) { afterSend = action }
    /// A próxima gravação chega, mas quem gravou não fica sabendo.
    func loseNextAnswer() { losesAnswer = true }
    /// Sem espaço até alguma foto sair.
    func fill() { isFull = true }
    /// Sem internet depois de `n` fotos enviadas.
    func drop(afterSending n: Int) { dropsAfter = n }
    /// Sem internet depois de apagar fotos.
    func dropAfterRemoving() { dropsAfterRemoving = true }
    var listedPhotos: Set<UUID> { package?.photos ?? [] }
    func erase() { exists = false; package = nil; photos = [] }
    func put(_ data: Data) {
        exists = true
        version += 1
        package = AccountPackage(accountID: fixedID(999), data: data, photos: [], tag: "v\(version)")
    }

    func load() async throws -> AccountPackage? {
        if let failure { throw failure }
        guard exists else { throw AccountSignal.missing }
        let found = package
        if let action = afterLoad {
            afterLoad = nil
            await action()
        }
        return found
    }

    func create() throws {
        if let failure { throw failure }
        exists = true
    }

    func store(_ data: Data, accountID: UUID, photos: Set<UUID>, replacing tag: String?) throws -> String {
        if let failure { throw failure }
        guard exists else { throw AccountSignal.missing }
        guard package?.tag == tag else { throw AccountSignal.changed }
        if isFull { throw AccountProblem.full }
        version += 1
        stores += 1
        package = AccountPackage(accountID: accountID, data: data, photos: photos, tag: "v\(version)")
        if losesAnswer {
            losesAnswer = false
            throw AccountProblem.offline
        }
        return "v\(version)"
    }

    func sendPhotos(_ ids: [UUID]) async throws -> Set<UUID> {
        if let failure { throw failure }
        guard photos.count + ids.count <= limit else { throw AccountProblem.full }
        photos.formUnion(ids)
        sent += ids.count
        if sent >= dropsAfter { failure = .offline }
        if let action = afterSend {
            afterSend = nil
            await action()
        }
        return Set(ids)
    }

    func fetchPhotos(_ ids: [UUID]) throws -> AccountPhotoFetch {
        if let failure { throw failure }
        let asked = Set(ids).subtracting([stumbles].compactMap { $0 })
        return AccountPhotoFetch(came: photos.intersection(asked), missing: asked.subtracting(photos))
    }

    func removePhotos(_ ids: [UUID]) throws {
        if let failure { throw failure }
        photos.subtract(ids)
        isFull = false
        if dropsAfterRemoving {
            dropsAfterRemoving = false
            failure = .offline
        }
    }
}
