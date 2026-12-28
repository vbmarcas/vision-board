import XCTest
@testable import LumeaCore

/// Rodada 6 (item 41): importar um álbum inteiro, o álbum ligado e a mudança de área em lote.
final class AlbumImportTests: XCTestCase {
    private func asset(_ id: String, _ minutes: Int?) -> AlbumAsset {
        AlbumAsset(id: id, created: minutes.map { Date(timeIntervalSince1970: TimeInterval($0 * 60)) })
    }

    private func photo(_ n: Int, asset: String?, hash: String? = nil, area: LifeArea? = .travel) -> UserPhoto {
        UserPhoto(id: fixedID(n), area: area, addedOn: day(2027, 1, 1), sourceHash: hash, assetID: asset)
    }

    func testSoAsFotosNovasDaMaisRecenteParaAMaisAntiga() {
        let album = [asset("a", 10), asset("b", 30), asset("c", nil), asset("d", 20), asset("b", 30)]
        let plan = AlbumImport.plan(album: album, imported: [photo(1, asset: "d")])
        XCTAssertEqual(plan.toImport, ["b", "a", "c"], "nova primeiro, sem data no fim, sem repetir")
        XCTAssertEqual(plan.alreadyImported, 1)
        XCTAssertEqual(plan.overCap, 0)
        XCTAssertEqual(plan.removedFromAlbum, [])
    }

    func testTetoFicaComAsMaisRecentes() {
        let album = (0..<305).map { (i: Int) in asset("f\(i)", i) }
        let plan = AlbumImport.plan(album: album, imported: [])
        XCTAssertEqual(AlbumImport.maxPerAlbum, 300)
        XCTAssertEqual(plan.toImport.count, 300)
        XCTAssertEqual(plan.overCap, 5)
        XCTAssertEqual(plan.toImport.first, "f304")
        XCTAssertFalse(plan.toImport.contains("f4"), "as 5 mais antigas ficam de fora")
        // Já com 300 dentro, nada mais entra; a mais nova do álbum entra no lugar só da contagem do teto.
        let full = AlbumImport.plan(album: album, imported: (5..<305).map { photo($0, asset: "f\($0)") })
        XCTAssertEqual(full.toImport, [])
        XCTAssertEqual(full.alreadyImported, 300)
    }

    func testFotoQueSaiuDoAlbumNaoEApagada() {
        let imported = [photo(1, asset: "a"), photo(2, asset: "gone"), photo(3, asset: nil)]
        let plan = AlbumImport.plan(album: [asset("a", 1), asset("b", 2)], imported: imported)
        XCTAssertEqual(plan.toImport, ["b"])
        XCTAssertEqual(plan.removedFromAlbum, [fixedID(2)], "só avisa; a foto avulsa (sem álbum) não conta")
    }

    func testDeduplicaPeloIdDoAlbumOuPelaMarcaDoArquivo() {
        var dedup = PhotoDeduplicator(existing: [photo(1, asset: "a", hash: "h1")])
        XCTAssertFalse(dedup.accept(assetID: "a", hash: "novo"))
        XCTAssertFalse(dedup.accept(assetID: "outro", hash: "h1"), "a mesma foto escolhida avulsa antes")
        XCTAssertTrue(dedup.accept(assetID: "b", hash: "h2"))
        XCTAssertFalse(dedup.accept(assetID: "b", hash: "h3"), "a mesma foto duas vezes no mesmo lote")
        XCTAssertFalse(dedup.accept(assetID: nil, hash: "h2"))
        XCTAssertTrue(dedup.accept(assetID: nil, hash: nil))
    }

    func testMudarAreaEmLoteEUmaAreaPorFoto() {
        let photos = [photo(1, asset: "a", area: .travel), photo(2, asset: "b", area: nil),
                      photo(3, asset: "c", area: .love), photo(4, asset: "d", area: nil)]
        let changed = photos.settingArea(.family, for: [fixedID(1), fixedID(2)])
        XCTAssertEqual(changed.map(\.area), [.family, .family, .love, nil])
        XCTAssertEqual(photos.settingArea(nil, for: [fixedID(3)]).map(\.area), [.travel, nil, nil, nil])
        XCTAssertEqual(photos.noAreaFirst.map(\.id), [fixedID(2), fixedID(4), fixedID(1), fixedID(3)])
    }

    func testAlbumLigadoNoPacoteSalvo() throws {
        var snapshot = AppSnapshot()
        snapshot.linkedAlbum = LinkedAlbum(id: "album-1", title: "Vision Board", photoCount: 42)
        snapshot.userPhotos = [photo(1, asset: "a")]
        guard case .loaded(let loaded) = AppSnapshot.decode(snapshot.encoded()) else { return XCTFail() }
        XCTAssertEqual(loaded.linkedAlbum, snapshot.linkedAlbum)
        XCTAssertEqual(loaded.userPhotos.first?.assetID, "a")
        // Pacote antigo, sem os campos novos.
        guard case .loaded(let old) = AppSnapshot.decode(Data(#"{"schemaVersion":1,"userPhotos":[{"id":"00000000-0000-4000-8000-000000000001","addedOn":{"year":2027,"month":1,"day":1}}]}"#.utf8)) else {
            return XCTFail("pacote antigo")
        }
        XCTAssertNil(old.linkedAlbum)
        XCTAssertNil(old.userPhotos.first?.assetID)
    }

    // MARK: - 1.0 sem visualizações (item 40)

    func testUmaChaveEscondeAsVisualizacoes() {
        XCTAssertFalse(Recursos.visualizacoes, "a 1.0 sai sem visualizações (decisão 46)")
        let without = NotificationTexts.dailyBoardBody(area: .travel, visualizations: false)
        let with = NotificationTexts.dailyBoardBody(area: .travel, visualizations: true)
        for text in [without, NotificationTexts.generalInviteTitle(visualizations: false), NotificationTexts.generalInviteBody] {
            XCTAssertFalse((text.ptBR + text.en).lowercased().contains("visualiz"), text.ptBR)
        }
        XCTAssertTrue(with.ptBR.contains("visualização"), "a 1.1 liga de volta")
        XCTAssertEqual(NotificationTexts.dailyBoardBody(area: .travel), without)
        XCTAssertTrue(without.ptBR.contains("Viagens") && without.en.contains("Travel"))
    }
}

/// Rodada 6: o "Passo de hoje" do widget, sem as visualizações.
final class PassoDeHojeTests: XCTestCase {
    func testPassoDeHojeEAAcaoQueFaltaHoje() {
        let today = DayKey(year: 2026, month: 12, day: 19)!
        var feita = RecurringAction(title: "Meditar 10 min", frequency: .daily)
        _ = feita.markDone(on: today)
        let falta = RecurringAction(title: "Caminhar 20 min", frequency: .daily)
        let goal = Goal(area: .healthAndBody, text: "Mais energia", priorityRank: 1,
                        plan: ActionPlan(oneTimeActions: [OneTimeAction(title: "Marcar o check-up")],
                                         recurringActions: [feita, falta]))
        XCTAssertEqual(WidgetDay.nextStep(of: goal, today: today), "Caminhar 20 min")
    }

    /// Só o que é para hoje (rodada 10): o passo de outro mês não é "Passo de hoje".
    func testSemAcaoRepetidaVemAUnicaDoDia() {
        let today = DayKey(year: 2026, month: 12, day: 19)!
        var feita = RecurringAction(title: "Guardar R$ 500", frequency: .monthly)
        _ = feita.markDone(on: today)
        let goal = Goal(area: .finances, text: "Japão", priorityRank: 1,
                        plan: ActionPlan(oneTimeActions: [
                            OneTimeAction(title: "Passaporte", date: DayKey(year: 2027, month: 2, day: 1)!),
                            OneTimeAction(title: "Pesquisar voos", date: DayKey(year: 2027, month: 1, day: 10)!),
                            OneTimeAction(title: "Já feita", date: DayKey(year: 2026, month: 12, day: 1)!, isDone: true),
                        ], recurringActions: [feita]))
        XCTAssertNil(WidgetDay.nextStep(of: goal, today: today))
        let day = DayKey(year: 2027, month: 1, day: 10)!
        var january = goal
        _ = january.plan.recurringActions[0].markDone(on: day)
        XCTAssertEqual(WidgetDay.nextStep(of: january, today: day), "Pesquisar voos")
        XCTAssertNil(WidgetDay.nextStep(of: nil, today: today))
    }

    func testOWidgetDaDemonstracaoTemPasso() {
        let snapshot = DemoContent.snapshot(language: .ptBR, onboardingDone: true)
        let day = WidgetDay.make(snapshot: snapshot, today: DemoContent.today)
        XCTAssertEqual(day.nextStep, WidgetDay.nextStep(of: day.focusGoal, today: DemoContent.today))
        XCTAssertNotNil(day.nextStep, "a meta do foco da demonstração tem passo por fazer")
    }
}
