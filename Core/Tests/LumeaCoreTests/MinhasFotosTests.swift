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

    /// Item 47 mudou o item 44: área sem foto dela não usa as das outras áreas; o mural dela não é criado.
    func testAreaSemFotoDelaNaoUsaOutraArea() {
        let photos = [photo(1, .travel), photo(2, .finances), photo(3, nil)]
        let source = packCatalog.withUserPhotos(photos, choice: .onlyMine)
        XCTAssertTrue(source.fullCatalog.photos(in: .love).isEmpty)
        let love = Goal(area: .love, text: "Casar", priorityRank: 1)
        let boards = BoardsMapper.planB(goals: [love], focus: .love, quantity: 3, catalog: source, today: today,
                                        seed: 1, language: .ptBR)
        XCTAssertTrue(boards.isEmpty, "nada de mural vazio nem de gradiente")
        XCTAssertEqual(AreaBoards.notice(area: .love, layout: .six, choice: .onlyMine, userPhotos: photos), .noPhotos(.love))
    }

    func testSemNenhumaFotoDelaNaoHaCatalogo() {
        let catalog = packCatalog.withUserPhotos([photo(1, nil)], choice: .onlyMine).fullCatalog
        XCTAssertTrue(ids(catalog).isEmpty, "nem pacote nem gradiente; a Sem área fica de fora")
        XCTAssertFalse(MyPhotosOnly.canTurnOn([photo(1, nil)]))
        XCTAssertFalse(MyPhotosOnly.canTurnOn([]))
        XCTAssertTrue(MyPhotosOnly.canTurnOn([photo(1, .home)]))
    }

    /// Item 71 (decisão 51): com poucas fotos o mural não repete; sai menor e, abaixo de 4, não sai.
    func testComPoucasFotosOMuralSaiMenorSemRepetir() {
        let photos = [photo(1, .travel), photo(2, .travel)]
        let goal = Goal(area: .travel, text: "Japão", priorityRank: 1)
        let catalog = packCatalog.withUserPhotos(photos, choice: .onlyMine).fullCatalog
        let request = BoardAssemblyRequest(goals: [goal], focusArea: .travel, layout: .six, catalog: catalog,
                                           createdOn: today, seed: 7)
        XCTAssertEqual(BoardAssembler.assemble(request), .failure(.notEnoughPhotos(available: 2, minimum: 4)))
        let five = (1...5).map { photo($0, .travel) }
        let bigger = BoardAssemblyRequest(goals: [goal], focusArea: .travel, layout: .six,
                                          catalog: packCatalog.withUserPhotos(five, choice: .onlyMine).fullCatalog,
                                          createdOn: today, seed: 7)
        guard case .success(let assembly) = BoardAssembler.assemble(bigger) else { return XCTFail("o mural sai") }
        XCTAssertEqual(assembly.board.layout, .four, "5 fotos: o de 4")
        XCTAssertEqual(Set(assembly.board.photos.map(\.id)).count, 4, "sem repetir")
        XCTAssertTrue(MyPhotosOnly.fewPhotos(photos))
        XCTAssertFalse(MyPhotosOnly.fewPhotos((1...4).map { photo($0, .travel) }), "4 já enchem o menor mural")
    }

    func testOsMuraisQueJaExistemSaoRemontados() {
        let photos = [photo(1, .travel), photo(2, .finances), photo(4, .love), photo(5, .finances)]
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
        // Sem fotos dela: nada muda, e o mural sai da troca do dia (só murais só com fotos dela).
        let plain = MyPhotosOnly.remount([loose], catalog: packCatalog.withUserPhotos([], choice: .onlyMine).fullCatalog)
        XCTAssertEqual(plain, [loose])
        XCTAssertFalse(AreaBoards.eligible(loose, choice: .onlyMine))
        XCTAssertTrue(AreaBoards.eligible(result[0], choice: .onlyMine))
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .paid, boards: [loose, result[0]], choice: .onlyMine),
                       [result[0]])
    }

    /// Item 71: tirar uma foto põe outra dela que ainda não está no mural; nunca repete uma que já está.
    func testTirarAFotoComSoAsMinhasNaoRepete() {
        let photos = (1...5).map { photo($0, .travel) }
        let board = Board(id: UUID(), layout: .four, photos: photos.prefix(4).map { PhotoRef(id: $0.photoID, area: .travel) },
                          goalIDs: [], affirmation: nil, createdOn: today)
        let left = photos.filter { $0.id != photos[1].id }
        let catalog = packCatalog.withUserPhotos(left, choice: .onlyMine).fullCatalog
        let result = UserPhotoBoards.remove(photos[1].photoID, from: [board], catalog: catalog)
        XCTAssertEqual(result[0].photos[1].id, photos[4].photoID, "a que não estava no mural")
        XCTAssertEqual(Set(result[0].photos.map(\.id)).count, 4)
        // Sem outra foto dela, nada se repete.
        let few = packCatalog.withUserPhotos(Array(left.prefix(3)), choice: .onlyMine).fullCatalog
        let none = UserPhotoBoards.remove(photos[1].photoID, from: [board], catalog: few)
        XCTAssertEqual(Set(none[0].photos.map(\.id)).count, 4, "sem foto repetida")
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
