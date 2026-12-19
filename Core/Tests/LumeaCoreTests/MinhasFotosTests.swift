import XCTest
@testable import LumeaCore

/// Rodada 6b, item 44: "Só as minhas fotos" nos murais.
final class MinhasFotosTests: XCTestCase {
    private let today = DayKey(year: 2026, month: 12, day: 19)!

    /// Um catálogo como o do app: fotos do pacote (`pack:`) em todos os subtemas.
    private var packCatalog: SubthemeCatalog {
        var map: [String: [String]] = [:]
        for sub in ImageSubthemes.all { map[sub.id] = (1...4).map { "pack:\(sub.id)-0\($0)" } }
        return SubthemeCatalog(map)
    }

    private func photo(_ n: Int, _ area: LifeArea?) -> UserPhoto {
        UserPhoto(id: UUID(uuidString: String(format: "00000000-0000-4000-8000-%012d", n))!, area: area, addedOn: today)
    }

    private func ids(_ catalog: PhotoCatalog) -> [String] {
        LifeArea.allCases.flatMap { catalog.photos(in: $0).map(\.id) }
    }

    func testSoAsMinhasNuncaUsaAsDoPacote() {
        let photos = [photo(1, .travel), photo(2, .travel), photo(3, .finances)]
        let catalog = packCatalog.withUserPhotos(photos, choice: .onlyMine).fullCatalog(includingFaith: true)
        XCTAssertFalse(ids(catalog).contains { $0.hasPrefix("pack:") })
        XCTAssertEqual(Set(catalog.photos(in: .travel).map(\.id)), [photos[0].photoID, photos[1].photoID])
        XCTAssertEqual(catalog.photos(in: .finances).map(\.id), [photos[2].photoID])
        XCTAssertTrue(catalog.repeatsToFill)
        // O padrão continua misturando: as dela primeiro, as do pacote depois.
        let mixed = packCatalog.withUserPhotos(photos, choice: .mixed).fullCatalog
        XCTAssertEqual(mixed.photos(in: .travel).first?.id, photos[0].photoID)
        XCTAssertTrue(ids(mixed).contains { $0.hasPrefix("pack:") })
        XCTAssertFalse(mixed.repeatsToFill)
    }

    func testAreaSemFotoDelaUsaAsDasOutrasAreas() {
        let photos = [photo(1, .travel), photo(2, .finances), photo(3, nil)]
        let catalog = packCatalog.withUserPhotos(photos, choice: .onlyMine).fullCatalog
        XCTAssertEqual(Set(catalog.photos(in: .love).map(\.id)), [photos[0].photoID, photos[1].photoID],
                       "a área sem foto dela usa as dela das outras áreas; a Sem área fica de fora")
    }

    func testSemNenhumaFotoDelaFicamOsGradientes() {
        let catalog = packCatalog.withUserPhotos([photo(1, nil)], choice: .onlyMine).fullCatalog
        let all = ids(catalog)
        XCTAssertFalse(all.isEmpty)
        XCTAssertTrue(all.allSatisfy { PhotoSource(photoID: $0) == .placeholder }, "nunca as do pacote")
        XCTAssertFalse(MyPhotosOnly.canTurnOn([photo(1, nil)]))
        XCTAssertFalse(MyPhotosOnly.canTurnOn([]))
        XCTAssertTrue(MyPhotosOnly.canTurnOn([photo(1, .home)]))
    }

    func testComPoucasFotosOMuralRepeteAsQueHa() {
        let photos = [photo(1, .travel), photo(2, .travel)]
        let goal = Goal(area: .travel, text: "Japão", priorityRank: 1)
        let catalog = packCatalog.withUserPhotos(photos, choice: .onlyMine).fullCatalog
        let request = BoardAssemblyRequest(goals: [goal], focusArea: .travel, layout: .six, catalog: catalog,
                                           createdOn: today, seed: 7)
        guard case .success(let assembly) = BoardAssembler.assemble(request) else { return XCTFail("o mural sai") }
        XCTAssertEqual(assembly.board.layout, .six, "não sai menor")
        XCTAssertEqual(Set(assembly.board.photos.map(\.id)), [photos[0].photoID, photos[1].photoID])
        XCTAssertTrue(MyPhotosOnly.fewPhotos(photos))
        XCTAssertFalse(MyPhotosOnly.fewPhotos((1...4).map { photo($0, .travel) }), "4 já enchem o menor mural")
        // Sem a opção, o mesmo caso continua como antes: 2 fotos da área não fazem mural sozinhas.
        let plain = BoardAssemblyRequest(goals: [goal], focusArea: .travel, layout: .six,
                                         catalog: PhotoCatalog([.travel: photos.map(\.photoID)]), createdOn: today, seed: 7)
        XCTAssertEqual(BoardAssembler.assemble(plain), .failure(.notEnoughPhotos(available: 2, minimum: 4)))
    }

    func testOsMuraisQueJaExistemSaoRemontados() {
        let photos = [photo(1, .travel), photo(2, .finances)]
        let catalog = packCatalog.withUserPhotos(photos, choice: .onlyMine).fullCatalog
        let refs = [PhotoRef(id: "pack:travel.japan-01", area: .travel), PhotoRef(id: photos[1].photoID, area: .finances),
                    PhotoRef(id: "pack:finances.savings-02", area: .finances), PhotoRef(id: "sage-3", area: .love)]
        let loose = Board(id: UUID(), layout: .four, photos: refs, goalIDs: [], affirmation: nil, createdOn: today)
        var pinned = loose
        pinned.id = UUID()
        pinned.isPinned = true
        let result = MyPhotosOnly.remount([loose, pinned], catalog: catalog)
        XCTAssertTrue(result[0].photos.allSatisfy { PhotoSource(photoID: $0.id).isUser }, "nenhuma do pacote nem gradiente")
        XCTAssertEqual(result[0].photos[0].id, photos[0].photoID, "a de viagem vira a foto dela de viagem")
        XCTAssertEqual(result[0].photos[1], refs[1], "a foto que já é dela não muda")
        XCTAssertEqual(result[0].photos.map(\.area), refs.map(\.area), "cada quadro fica na mesma área")
        XCTAssertEqual(result[1], pinned, "mural fixado não muda")
        XCTAssertEqual(MyPhotosOnly.remount([loose, pinned], catalog: catalog), result, "sempre a mesma troca")
        // Sem fotos dela: as do pacote viram gradiente e o gradiente fica.
        let plain = MyPhotosOnly.remount([loose], catalog: packCatalog.withUserPhotos([], choice: .onlyMine).fullCatalog)
        XCTAssertTrue(plain[0].photos.allSatisfy { !$0.id.hasPrefix("pack:") })
        XCTAssertEqual(plain[0].photos[3], refs[3])
    }

    func testTirarAFotoComSoAsMinhasRepeteOutraDela() {
        let photos = [photo(1, .travel), photo(2, .travel)]
        let board = Board(id: UUID(), layout: .four, photos: [
            PhotoRef(id: photos[0].photoID, area: .travel), PhotoRef(id: photos[1].photoID, area: .travel),
            PhotoRef(id: photos[0].photoID, area: .travel), PhotoRef(id: photos[1].photoID, area: .travel),
        ], goalIDs: [], affirmation: nil, createdOn: today)
        let left = [photos[0]]
        let catalog = packCatalog.withUserPhotos(left, choice: .onlyMine).fullCatalog
        let result = UserPhotoBoards.remove(photos[1].photoID, from: [board], catalog: catalog)
        XCTAssertTrue(result[0].photos.allSatisfy { $0.id == photos[0].photoID })
    }

    func testAEscolhaFicaGuardadaEOAntigoAbreComOPadrao() throws {
        var snapshot = AppSnapshot()
        XCTAssertEqual(snapshot.settings.boardPhotos, .mixed)
        snapshot.settings.boardPhotos = .onlyMine
        let data = try JSONEncoder().encode(snapshot)
        guard case .loaded(let back) = AppSnapshot.decode(data) else { return XCTFail("abre") }
        XCTAssertEqual(back.settings.boardPhotos, .onlyMine)
        let old = try JSONDecoder().decode(AppSettings.self, from: Data(#"{"onboardingDone":true}"#.utf8))
        XCTAssertEqual(old.boardPhotos, .mixed)
    }

    /// Item 45: "Gerar outros" no mesmo dia dá murais novos, com outros ids.
    func testGerarOutrosDaOutrosMurais() {
        let goal = Goal(area: .travel, text: "Japão", priorityRank: 1)
        let catalog = packCatalog.fullCatalog
        let first = NewGoalBoardsPlanner.apply(.generateThree, newGoal: goal, existingGoals: [], boards: [],
                                               focusArea: nil, catalog: catalog, today: today)
        let again = NewGoalBoardsPlanner.apply(.generateThree, newGoal: goal, existingGoals: [], boards: first.boards,
                                               focusArea: nil, catalog: catalog, today: today, variant: 3)
        XCTAssertEqual(first.addedBoardIDs.count, 3)
        XCTAssertEqual(again.addedBoardIDs.count, 3)
        XCTAssertTrue(Set(first.addedBoardIDs).isDisjoint(with: again.addedBoardIDs))
        XCTAssertEqual(Set(again.boards.map(\.id)).count, 6)
    }
}
