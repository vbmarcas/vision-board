import XCTest
@testable import LumeaCore

/// Rodada 6b, item 47: o mural precisa combinar com a meta.
final class MuralDaAreaTests: XCTestCase {
    private let today = DayKey(year: 2026, month: 12, day: 19)!

    private var packCatalog: SubthemeCatalog {
        var map: [String: [String]] = [:]
        for sub in ImageSubthemes.all { map[sub.id] = (1...4).map { "pack:\(sub.id)-0\($0)" } }
        return SubthemeCatalog(map)
    }

    private func photo(_ n: Int, _ area: LifeArea?) -> UserPhoto {
        UserPhoto(id: UUID(uuidString: String(format: "00000000-0000-4000-8000-%012d", n))!, area: area, addedOn: today)
    }

    private func area(of id: String) -> LifeArea? {
        if id.hasPrefix("pack:") { return ImageSubthemes.subtheme(id: String(id.dropFirst(5).split(separator: "-")[0]))?.area }
        return nil
    }

    /// O caso dela: meta de estudo, foco do mês em saúde, fotos importadas de saúde e "Sem área".
    /// Antes, o mural com a frase de estudo saía com metade das fotos do foco (comida).
    func testMetaDeEstudoNaoTrazFotosDeSaudeNemSemArea() {
        let study = Goal(id: fixedID(1), area: .career, text: "Estudar para o concurso", priorityRank: 1)
        let health = Goal(id: fixedID(2), area: .healthAndBody, text: "Comer melhor", priorityRank: 2)
        let mine = [photo(1, .healthAndBody), photo(2, .healthAndBody), photo(3, nil), photo(4, nil)]
        let source = packCatalog.withUserPhotos(mine, choice: .mixed)
        let mineIDs = Set(mine.map(\.photoID))

        // Os murais da meta nova.
        let outcome = BoardGeneration.generate(BoardGeneration.Request(
            areas: [.career], goals: [study, health], source: source, existingBoards: [], today: today,
            affirmations: [.career: ["Cada dia de estudo amplia meus caminhos"]], seed: 3))
        XCTAssertEqual(outcome.boards.count, 3)
        for board in outcome.boards {
            XCTAssertEqual(board.area, .career)
            XCTAssertEqual(Set(board.photos.map(\.area)), [.career])
            XCTAssertTrue(board.photos.allSatisfy { !mineIDs.contains($0.id) }, "nem saúde nem Sem área")
            // Concurso puxa as fotos de prova, de Estudos (rodada 8b).
            XCTAssertTrue(board.photos.allSatisfy { [.career, .studies].contains(area(of: $0.id)) })
        }

        // Plano B (primeiros murais): cada mural é de uma área, e as fotos combinam com a frase.
        let planB = BoardsMapper.planB(goals: [study, health], focus: .healthAndBody, quantity: 3, catalog: source,
                                       today: today, seed: 7, language: .ptBR)
        XCTAssertEqual(planB.count, 3)
        for board in planB {
            let boardArea = try! XCTUnwrap(board.area)
            XCTAssertTrue(board.photos.allSatisfy { $0.area == boardArea }, "uma área só por mural")
            XCTAssertFalse(board.photos.contains { $0.id == mine[2].photoID || $0.id == mine[3].photoID }, "Sem área nunca")
            if boardArea == .career { XCTAssertTrue(board.photos.allSatisfy { !mineIDs.contains($0.id) }) }
        }
        XCTAssertEqual(planB.compactMap(\.area), [.healthAndBody, .career, .healthAndBody])
    }

    /// O mural prefere o assunto da meta (rodada 8b: concurso puxa as fotos de prova, mesmo guardado em Carreira).
    func testDentroDaAreaPrefereOSubtemaDaMeta() {
        let study = Goal(area: .career, text: "Estudar para o concurso", priorityRank: 1)
        let subs = AreaBoards.subthemes(area: .career, goals: [study])
        XCTAssertEqual(subs, ["studies.exams", "studies.reading"])
        let catalog = AreaBoards.catalog(area: .career, goals: [study], source: packCatalog)
        let ids = catalog.photos(in: .career).map(\.id)
        // 4 fotos por subtema aqui: as 8 do assunto e, para encher o mural de 9, o resto da área depois delas.
        XCTAssertTrue(ids.prefix(8).allSatisfy { $0.hasPrefix("pack:studies.exams-") || $0.hasPrefix("pack:studies.reading-") })
        XCTAssertTrue(ids.dropFirst(8).allSatisfy { area(of: $0) == .career })
        XCTAssertTrue(LifeArea.allCases.filter { $0 != .career }.allSatisfy { catalog.photos(in: $0).isEmpty })
    }

    /// Modo misto: as dela da área primeiro, depois o pacote da mesma área; nunca outra área.
    func testMistoDelaPrimeiroDepoisOPacoteDaArea() {
        let money = Goal(area: .finances, text: "Guardar R$ 10.000 de reserva", priorityRank: 1)
        let mine = [photo(1, .finances), photo(2, .travel)]
        let catalog = AreaBoards.catalog(area: .finances, goals: [money],
                                         source: packCatalog.withUserPhotos(mine, choice: .mixed))
        let ids = catalog.photos(in: .finances).map(\.id)
        XCTAssertEqual(ids.first, mine[0].photoID)
        XCTAssertFalse(ids.contains(mine[1].photoID))
        // Da área, ou da reserva do assunto (o planner, em "guardar dinheiro").
        XCTAssertTrue(ids.dropFirst().allSatisfy { area(of: $0) == .finances || $0.hasPrefix("pack:personal_growth.discipline-") })
        // O aviso sai do que está no mural (rodada 10).
        func board(_ ids: [String]) -> Board {
            Board(layout: .four, photos: ids.map { PhotoRef(id: $0, area: $0 == mine[1].photoID ? .travel : .finances) }, goalIDs: [],
                  createdOn: today, areas: [.finances, .travel])
        }
        let pack = Array(ids.dropFirst().prefix(3))
        XCTAssertEqual(AreaBoards.notice(for: board([mine[0].photoID] + pack), userPhotos: mine), .filledWithPack(.finances))
        XCTAssertNil(AreaBoards.notice(for: board(pack), userPhotos: mine), "ela tem uma foto que não entrou: não faltou foto dela")
        XCTAssertNil(AreaBoards.notice(for: board([mine[0].photoID, mine[1].photoID]), userPhotos: mine), "só com as dela")
        XCTAssertNil(AreaBoards.notice(for: board(pack), userPhotos: [mine[1]]), "sem foto dela na área, sem aviso")
    }

    /// Item 71 (decisão 51): "Só as minhas" nunca repete; com poucas fotos o mural sai menor; com menos de 4, não sai.
    func testSoAsMinhasNaoRepeteSaiMenorOuNaoCria() {
        let money = Goal(area: .finances, text: "Guardar dinheiro", priorityRank: 1)
        let trip = Goal(area: .travel, text: "Conhecer o Japão", priorityRank: 2)
        let few = [photo(1, .finances), photo(2, .finances), photo(3, nil)]
        let none = BoardsMapper.planB(goals: [money, trip], focus: .finances, quantity: 3,
                                      catalog: packCatalog.withUserPhotos(few, choice: .onlyMine),
                                      today: today, seed: 3, language: .ptBR)
        XCTAssertTrue(none.isEmpty, "2 fotos: nenhum mural, e nada repetido")

        let mine = (1...5).map { photo($0, .finances) } + [photo(9, nil)]
        let source = packCatalog.withUserPhotos(mine, choice: .onlyMine)
        let boards = BoardsMapper.planB(goals: [money, trip], focus: .finances, quantity: 3, catalog: source,
                                        today: today, seed: 3, language: .ptBR)
        XCTAssertFalse(boards.isEmpty)
        XCTAssertTrue(boards.allSatisfy { $0.area == .finances }, "a de viagem não sai: ela não tem foto de viagem")
        let allowed = Set(mine.filter { $0.area != nil }.map(\.photoID))
        for board in boards {
            XCTAssertEqual(board.layout, .four, "5 fotos: o formato de 4")
            XCTAssertEqual(Set(board.photos.map(\.id)).count, board.photos.count, "sem foto repetida")
            XCTAssertTrue(Set(board.photos.map(\.id)).isSubset(of: allowed))
        }

        let outcome = BoardGeneration.generate(BoardGeneration.Request(
            areas: [.travel], goals: [money, trip], source: source, existingBoards: boards, today: today, seed: 3))
        XCTAssertTrue(outcome.boards.isEmpty)
        XCTAssertEqual(outcome.areasWithoutPhotos, [.travel])
    }

    /// A Fé continua com a regra dela: só entra quando a meta fala de fé.
    func testFeContinuaComARegraDela() {
        let calm = Goal(area: .spirituality, text: "Meditar todo dia", priorityRank: 1)
        let ids = AreaBoards.catalog(area: .spirituality, goals: [calm], source: packCatalog).photos(in: .spirituality).map(\.id)
        XCTAssertFalse(ids.contains { $0.hasPrefix("pack:spirituality.faith-") })
    }

    /// Os murais que já existem e ficaram errados são consertados uma vez: fotos de outra área viram da área.
    func testConsertaOsMuraisAntigos() {
        let study = Goal(id: fixedID(1), area: .career, text: "Estudar", priorityRank: 1)
        let health = Goal(id: fixedID(2), area: .healthAndBody, text: "Comer melhor", priorityRank: 2)
        let old = Board(layout: .four,
                        photos: [PhotoRef(id: "pack:health_body.food-01", area: .healthAndBody),
                                 PhotoRef(id: "pack:career.study-01", area: .career),
                                 PhotoRef(id: "pack:health_body.food-02", area: .healthAndBody),
                                 PhotoRef(id: "pack:home.decor-01", area: .home)],
                        goalIDs: [health.id, study.id], affirmation: "Cada dia de estudo amplia meus caminhos",
                        createdOn: today, isPinned: true, title: "Carreira")
        let fixed = AreaBoards.repair([old], goals: [study, health]) {
            AreaBoards.catalog(area: $0, goals: [study, health], source: self.packCatalog)
        }
        XCTAssertEqual(fixed[0].area, .career)
        XCTAssertEqual(Set(fixed[0].photos.map(\.area)), [.career])
        XCTAssertEqual(fixed[0].photos[1], old.photos[1], "a que já era da área fica")
        XCTAssertEqual(Set(fixed[0].photos.map(\.id)).count, 4, "sem repetir")
        XCTAssertEqual(fixed[0].goalIDs, [study.id])
        // Consertar de novo não muda nada.
        XCTAssertEqual(AreaBoards.repair(fixed, goals: [study, health]) {
            AreaBoards.catalog(area: $0, goals: [study, health], source: self.packCatalog)
        }, fixed)
    }

    /// Mural antigo salvo sem o campo `area` continua abrindo.
    func testMuralAntigoSemAreaDecodifica() throws {
        let board = Board(layout: .four, photos: [], goalIDs: [], createdOn: today)
        var json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(board)) as! [String: Any]
        json["area"] = nil
        let decoded = try JSONDecoder().decode(Board.self, from: JSONSerialization.data(withJSONObject: json))
        XCTAssertNil(decoded.area)
    }

    // MARK: - Editar um mural (item 48)

    private func careerBoard() -> Board {
        Board(layout: .four,
              photos: (1...4).map { PhotoRef(id: "pack:career.study-0\($0)", area: .career) },
              goalIDs: [], affirmation: "Eu estudo com calma.", createdOn: today, area: .career)
    }

    func testTrocarUmaFotoSoComFotoDaArea() {
        let mine = [photo(1, .career), photo(2, .healthAndBody)]
        let catalog = packCatalog.withUserPhotos(mine, choice: .mixed).fullCatalog(includingFaith: false)
        let board = careerBoard()
        let choices = BoardEditing.choices(for: board, at: 0, catalog: catalog)
        XCTAssertEqual(choices.first, mine[0].photoID, "as dela primeiro")
        XCTAssertFalse(choices.contains(mine[1].photoID), "nunca outra área")
        XCTAssertFalse(choices.contains { board.photos.map(\.id).contains($0) }, "nem as que já estão no mural")
        let edited = BoardEditing.replacingPhoto(board, at: 2, with: mine[0].photoID, catalog: catalog)
        XCTAssertEqual(edited.photos[2], PhotoRef(id: mine[0].photoID, area: .career))
        XCTAssertEqual(BoardEditing.replacingPhoto(board, at: 2, with: mine[1].photoID, catalog: catalog), board)
        XCTAssertEqual(BoardEditing.replacingPhoto(board, at: 2, with: "pack:health_body.food-01", catalog: catalog), board)
        // Só as minhas: as do pacote não são escolha.
        let onlyMine = packCatalog.withUserPhotos(mine, choice: .onlyMine).fullCatalog(includingFaith: false)
        XCTAssertEqual(BoardEditing.choices(for: board, at: 0, catalog: onlyMine), [mine[0].photoID])
    }

    func testTrocarAFrase() {
        let board = careerBoard()
        XCTAssertEqual(BoardEditing.settingAffirmation(board, "  Eu aprendo todo dia.\n").affirmation, "Eu aprendo todo dia.")
        XCTAssertNil(BoardEditing.settingAffirmation(board, "   ").affirmation)
        let study = Goal(area: .career, text: "Estudar para o concurso", priorityRank: 1)
        let suggestions = BoardEditing.phraseSuggestions(for: board, goals: [study], language: .ptBR)
        XCTAssertFalse(suggestions.isEmpty)
        XCTAssertFalse(suggestions.contains("Eu estudo com calma."), "sem a atual")
        XCTAssertEqual(Set(suggestions).count, suggestions.count)
        let health = AffirmationLibrary.affirmations(for: .healthAndBody, language: .ptBR)
        XCTAssertTrue(Set(suggestions).isDisjoint(with: health.filter {
            !AffirmationLibrary.affirmations(for: .career, language: .ptBR).contains($0)
        }), "só frases da área do mural")
    }

    func testTrocarTodasAsFotosEExcluir() {
        let catalog = packCatalog.fullCatalog(includingFaith: false)
        let board = careerBoard()
        let remounted = try! XCTUnwrap(BoardEditing.remountingAll(board, catalog: catalog, seed: 9))
        XCTAssertEqual(remounted.photos.count, 4)
        XCTAssertTrue(remounted.photos.allSatisfy { $0.area == .career && $0.id.hasPrefix("pack:career.") })
        XCTAssertTrue(Set(remounted.photos.map(\.id)).isDisjoint(with: board.photos.map(\.id)), "outras fotos")
        XCTAssertEqual(remounted.id, board.id)
        XCTAssertEqual(remounted.affirmation, board.affirmation)
        // Só as minhas, com 1 foto da área: não repete (item 71), então não dá para trocar todas.
        let one = packCatalog.withUserPhotos([photo(1, .career)], choice: .onlyMine).fullCatalog(includingFaith: false)
        XCTAssertNil(BoardEditing.remountingAll(board, catalog: one, seed: 1))
        let none = packCatalog.withUserPhotos([], choice: .onlyMine).fullCatalog(includingFaith: false)
        XCTAssertNil(BoardEditing.remountingAll(board, catalog: none, seed: 1))
        // Excluir, inclusive o único.
        XCTAssertEqual(BoardEditing.deleting(board.id, from: [board]), [])
        XCTAssertEqual(BoardEditing.deleting(UUID(), from: [board]), [board])
    }
}
