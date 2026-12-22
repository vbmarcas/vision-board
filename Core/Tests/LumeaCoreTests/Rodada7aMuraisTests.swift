import XCTest
@testable import LumeaCore

/// Rodada 7a, itens 51, 52, 53, 56 e 57 (decisão 48): murais de várias áreas, biblioteca e editor.
final class Rodada7aMuraisTests: XCTestCase {
    private let today = DayKey(year: 2026, month: 12, day: 21)!

    private var packCatalog: SubthemeCatalog {
        var map: [String: [String]] = [:]
        for sub in ImageSubthemes.all { map[sub.id] = (1...4).map { "pack:\(sub.id)-0\($0)" } }
        return SubthemeCatalog(map)
    }

    private func photo(_ n: Int, _ area: LifeArea?, secondary: LifeArea? = nil) -> UserPhoto {
        UserPhoto(id: fixedID(1000 + n), area: area, addedOn: today, secondaryArea: secondary)
    }

    private func goal(_ n: Int, _ area: LifeArea, _ text: String = "Meta") -> Goal {
        Goal(id: fixedID(n), area: area, text: text, priorityRank: n)
    }

    private func request(_ areas: [LifeArea], photos: [UserPhoto], choice: BoardPhotoChoice = .mixed,
                         count: BoardGeneration.Count = .three, layout: BoardGeneration.LayoutChoice = .automatic,
                         goals: [Goal] = [], boards: [Board] = [], seed: UInt64 = 7) -> BoardGeneration.Request {
        BoardGeneration.Request(areas: areas, count: count, layout: layout, goals: goals,
                                source: packCatalog.withUserPhotos(photos, choice: choice), existingBoards: boards,
                                today: today,
                                affirmations: Dictionary(uniqueKeysWithValues: areas.map { ($0, ["Frase de \($0.rawValue)"]) }),
                                seed: seed)
    }

    // MARK: - Item 53: gerar de uma ou várias áreas

    /// Viagens + Carreira: só fotos dessas áreas, nunca "Sem área", divididas por igual, frase alternando.
    func testMuralMisturadoSoUsaAsAreasEscolhidas() {
        let mine = (0..<6).map { photo($0, .career) } + (6..<12).map { photo($0, .travel) }
            + (12..<16).map { photo($0, .healthAndBody) } + (16..<20).map { photo($0, nil) }
        let outcome = BoardGeneration.generate(request([.travel, .career], photos: mine))
        XCTAssertEqual(outcome.boards.count, 3)
        let noArea = Set(mine.filter { $0.area == nil }.map(\.photoID))
        let health = Set(mine.filter { $0.area == .healthAndBody }.map(\.photoID))
        for board in outcome.boards {
            XCTAssertEqual(Set(board.areas), [.travel, .career])
            XCTAssertTrue(board.isMixed)
            XCTAssertTrue(board.photos.allSatisfy { [.travel, .career].contains($0.area) })
            XCTAssertTrue(board.photos.allSatisfy { !noArea.contains($0.id) && !health.contains($0.id) })
            XCTAssertTrue(AreaBoards.respectsAreas(board, userPhotos: mine))
            let counts = Dictionary(grouping: board.photos, by: \.area).mapValues(\.count)
            XCTAssertLessThanOrEqual(abs((counts[.travel] ?? 0) - (counts[.career] ?? 0)), 1, "equilibrado")
            XCTAssertEqual(Set(board.photos.map(\.id)).count, board.photos.count, "sem repetir no mural")
        }
        // A frase alterna: Viagens, Carreira, Viagens (e a área da frase vem em 1º).
        XCTAssertEqual(outcome.boards.map(\.area), [.travel, .career, .travel])
        XCTAssertEqual(outcome.boards.map(\.affirmation), ["Frase de travel", "Frase de career", "Frase de travel"])
    }

    /// As fotos dela vêm antes do pacote, e as que não estão em mural vêm antes das outras.
    func testFotosDelaPrimeiroEAsForaDeMuralAntes() {
        let mine = (0..<12).map { photo($0, .career) }
        let old = Board(layout: .four, photos: mine.prefix(4).map { PhotoRef(id: $0.photoID, area: .career) },
                        goalIDs: [], createdOn: today.adding(days: -3), area: .career)
        let outcome = BoardGeneration.generate(request([.career], photos: mine, boards: [old]))
        let first = outcome.boards.flatMap(\.photos).map(\.id)
        let fresh = Set(mine.dropFirst(4).map(\.photoID))
        // 6 + 4 + 9 = 19 quadros: as 8 fora de mural entram, depois as 4 já usadas, e o pacote completa.
        XCTAssertTrue(fresh.isSubset(of: Set(first)))
        let firstEight = Set(outcome.boards[0].photos.map(\.id)).union(outcome.boards[1].photos.prefix(2).map(\.id))
        XCTAssertTrue(firstEight.isSubset(of: fresh), "as que não estão em mural primeiro")
        XCTAssertTrue(outcome.boards.flatMap(\.photos).allSatisfy { $0.area == .career })
    }

    /// "Usar todas as minhas fotos": nenhuma foto dela das áreas escolhidas fica de fora.
    func testUsarTodasAsMinhasFotos() {
        let mine = (0..<30).map { photo($0, .career) } + (30..<43).map { photo($0, .travel) } + (43..<50).map { photo($0, .love) }
        let outcome = BoardGeneration.generate(request([.career, .travel], photos: mine, count: .allMyPhotos))
        let used = Set(outcome.boards.flatMap(\.photos).map(\.id))
        let wanted = Set(mine.filter { $0.area == .career || $0.area == .travel }.map(\.photoID))
        XCTAssertTrue(wanted.isSubset(of: used), "todas as 43 entram")
        XCTAssertFalse(used.contains { id in mine.filter { $0.area == .love }.map(\.photoID).contains(id) })
        XCTAssertEqual(outcome.boards.count, 5, "43 fotos: 4 murais de 9 e 1 de 9 para as 7 que sobram")
        XCTAssertLessThanOrEqual(outcome.boards.count, BoardGeneration.maxBoards)
    }

    /// Até 12 murais; com o formato fixo, o mesmo formato em todos.
    func testUsarTodasRespeitaOMaximoEOFormato() {
        let mine = (0..<200).map { photo($0, .career) }
        let outcome = BoardGeneration.generate(request([.career], photos: mine, count: .allMyPhotos))
        XCTAssertEqual(outcome.boards.count, 12)
        XCTAssertEqual(Set(outcome.boards.flatMap(\.photos).map(\.id)).count, 108, "12 × 9, sem repetir")
        let four = BoardGeneration.generate(request([.career], photos: Array(mine.prefix(10)), count: .allMyPhotos,
                                                    layout: .fixed(.four)))
        XCTAssertEqual(four.boards.map(\.layout), [.four, .four, .four])
        XCTAssertEqual(Set(four.boards.flatMap(\.photos).map(\.id)).isSuperset(of: Set(mine.prefix(10).map(\.photoID))), true)
    }

    /// A próxima geração começa pelas fotos dela que ficaram de fora.
    func testProximaGeracaoUsaAsQueFicaramDeFora() {
        let mine = (0..<120).map { photo($0, .career) }
        let first = BoardGeneration.generate(request([.career], photos: mine, count: .allMyPhotos))
        let second = BoardGeneration.generate(request([.career], photos: mine, count: .allMyPhotos, boards: first.boards, seed: 8))
        let left = Set(mine.map(\.photoID)).subtracting(first.boards.flatMap(\.photos).map(\.id))
        XCTAssertEqual(left.count, 12)
        XCTAssertTrue(left.isSubset(of: Set(second.boards[0].photos.map(\.id)).union(second.boards[1].photos.map(\.id))))
    }

    /// "Só as minhas fotos": área sem foto dela fica de fora; nenhuma área com foto, nenhum mural.
    func testSoAsMinhasSemFotoDaAreaNaoUsaAArea() {
        let mine = (0..<5).map { photo($0, .career) }
        let outcome = BoardGeneration.generate(request([.career, .travel], photos: mine, choice: .onlyMine))
        XCTAssertEqual(outcome.areasWithoutPhotos, [.travel])
        XCTAssertTrue(outcome.boards.allSatisfy { $0.areas == [.career] })
        XCTAssertTrue(outcome.boards.flatMap(\.photos).allSatisfy { PhotoSource(photoID: $0.id).isUser })
        XCTAssertEqual(outcome.boards.map(\.layout), [.four, .four, .four], "item 71: 5 fotos, formato de 4, sem repetir")
        XCTAssertTrue(outcome.boards.allSatisfy { Set($0.photos.map(\.id)).count == $0.photos.count })
        let none = BoardGeneration.generate(request([.travel], photos: mine, choice: .onlyMine))
        XCTAssertTrue(none.boards.isEmpty)
        XCTAssertEqual(none.areasWithoutPhotos, [.travel])
    }

    /// "Meu ano": as áreas das metas ativas; com mais de 3, cada mural fica com 3 em rodízio.
    func testMeuAno() {
        let goals = [goal(1, .career), goal(2, .travel), goal(3, .love), goal(4, .home), goal(5, .career)]
        XCTAssertEqual(BoardGeneration.myYearAreas(goals), [.career, .travel, .love, .home])
        let groups = BoardGeneration.areaGroups([.career, .travel, .love, .home], boards: 3)
        XCTAssertTrue(groups.allSatisfy { $0.count == 3 && Set($0).count == 3 })
        XCTAssertEqual(Set(groups.flatMap { $0 }), [.career, .travel, .love, .home])
        let outcome = BoardGeneration.generate(request([.career, .travel, .love, .home], photos: []))
        XCTAssertTrue(outcome.boards.allSatisfy { $0.areas.count <= Board.maxAreas })
    }

    /// A 2ª área (casal viajando): a foto também vale nos murais dessa área.
    func testFotoComSegundaAreaEntraNasDuas() {
        let couple = photo(1, .love, secondary: .travel)
        let trips = (2..<5).map { photo($0, .travel) }
        let outcome = BoardGeneration.generate(request([.travel], photos: [couple] + trips, choice: .onlyMine))
        XCTAssertFalse(outcome.boards.isEmpty)
        XCTAssertTrue(outcome.boards.allSatisfy { $0.photos.contains { $0.id == couple.photoID && $0.area == .travel } })
        XCTAssertTrue(outcome.boards.allSatisfy { $0.photos.allSatisfy { $0.area == .travel } })
        XCTAssertTrue(AreaBoards.respectsAreas(outcome.boards[0], userPhotos: [couple] + trips))
        // Item 71: com 1 foto só, nenhum mural (nunca repete).
        XCTAssertTrue(BoardGeneration.generate(request([.travel], photos: [couple], choice: .onlyMine)).boards.isEmpty)
    }

    /// O mural usa os subtemas da meta (concurso puxa as fotos de prova, rodada 8b), também no misturado.
    func testUsaOSubtemaDaMeta() {
        let study = Goal(area: .career, text: "Estudar para o concurso", priorityRank: 1)
        let outcome = BoardGeneration.generate(request([.career], photos: [], goals: [study]))
        let preferred = AreaBoards.subthemes(area: .career, goals: [study])
        XCTAssertEqual(preferred.first, "studies.exams")
        let first = outcome.boards[0].photos.map(\.id)
        XCTAssertTrue(first.allSatisfy { id in preferred.contains { id.contains($0) } }, "\(first)")
        XCTAssertTrue(outcome.boards.allSatisfy { $0.photos.contains { $0.id.contains("studies.exams") } }, "em todos os murais")
    }

    /// Migração: o mural da 6b (uma área) vira `areas: [área]`, e o de antes (sem área) fica vazio.
    func testMigracaoDosMuraisDeUmaArea() throws {
        let json = """
        [{"id":"\(fixedID(1).uuidString)","layout":4,"photos":[],"goalIDs":[],"createdOn":{"year":2026,"month":12,"day":19},
          "isPinned":true,"isHidden":false,"area":"career"},
         {"id":"\(fixedID(2).uuidString)","layout":6,"photos":[],"goalIDs":[],"createdOn":{"year":2026,"month":12,"day":1},
          "isPinned":false,"isHidden":false}]
        """
        let boards = try JSONDecoder().decode([Board].self, from: Data(json.utf8))
        XCTAssertEqual(boards[0].areas, [.career])
        XCTAssertEqual(boards[0].area, .career)
        XCTAssertTrue(boards[0].isFavorite)
        XCTAssertEqual(boards[1].areas, [])
        let mixed = Board(layout: .six, photos: [], goalIDs: [], createdOn: today, areas: [.travel, .career, .travel, .love, .home])
        XCTAssertEqual(mixed.areas, [.travel, .career, .love], "sem repetir, no máximo 3")
        let again = try JSONDecoder().decode(Board.self, from: JSONEncoder().encode(mixed))
        XCTAssertEqual(again, mixed)
        // Pôr a área principal que o mural já tem não desfaz o misturado.
        var copy = mixed
        copy.area = .career
        XCTAssertEqual(copy.areas, [.travel, .career, .love])
        copy.area = .home
        XCTAssertEqual(copy.areas, [.home])
    }

    /// O conserto da 6b não estraga um misturado: as fotos das áreas dele ficam.
    func testConsertoMantemOMisturado() {
        let board = Board(layout: .four, photos: [PhotoRef(id: "pack:travel.beach-01", area: .travel),
                                                  PhotoRef(id: "pack:career.study-01", area: .career),
                                                  PhotoRef(id: "pack:travel.beach-02", area: .travel),
                                                  PhotoRef(id: "pack:home.decor-01", area: .home)],
                          goalIDs: [], createdOn: today, areas: [.travel, .career])
        let repaired = AreaBoards.repair([board], goals: []) { area in
            AreaBoards.catalog(area: area, goals: [], source: self.packCatalog)
        }[0]
        XCTAssertEqual(repaired.areas, [.travel, .career])
        XCTAssertEqual(Array(repaired.photos.prefix(3)), Array(board.photos.prefix(3)))
        XCTAssertEqual(repaired.photos[3].area, .travel)
    }

    // MARK: - Item 52: biblioteca

    private func board(_ n: Int, _ areas: [LifeArea], day: Int, favorite: Bool = false) -> Board {
        Board(id: fixedID(n), layout: .four, photos: [], goalIDs: [], createdOn: today.adding(days: -day),
              isPinned: favorite, areas: areas)
    }

    /// Favoritos primeiro, depois os mais novos; no mesmo dia, o último que entrou primeiro.
    func testOrdemFavoritosENovosPrimeiro() {
        let boards = [board(1, [.career], day: 10), board(2, [.travel], day: 0), board(3, [.love], day: 5, favorite: true),
                      board(4, [.home], day: 0)]
        XCTAssertEqual(BoardLibrary.ordered(boards).map(\.id), [fixedID(3), fixedID(4), fixedID(2), fixedID(1)])
        // Em "Todos", o mural de hoje vem primeiro.
        XCTAssertEqual(BoardLibrary.boards(boards, filter: .all, todayID: fixedID(1)).first?.id, fixedID(1))
        XCTAssertEqual(BoardLibrary.boards(boards, filter: .favorites, todayID: fixedID(1)).map(\.id), [fixedID(3)])
    }

    /// Fichas: Todos, Favoritos, Misturados e uma por área com mural (o misturado conta nas duas áreas).
    func testFichasEContagens() {
        let boards = [board(1, [.career], day: 1), board(2, [.travel, .career], day: 0), board(3, [.love], day: 2, favorite: true)]
        let chips = BoardLibrary.chips(boards)
        XCTAssertEqual(chips.map(\.filter), [.all, .favorites, .mixed, .area(.career), .area(.love), .area(.travel)])
        XCTAssertEqual(chips.map(\.count), [3, 1, 1, 2, 1, 1])
        XCTAssertEqual(BoardLibrary.boards(boards, filter: .mixed, todayID: nil).map(\.id), [fixedID(2)])
        XCTAssertEqual(BoardLibrary.boards(boards, filter: .area(.career), todayID: nil).map(\.id), [fixedID(2), fixedID(1)])
        XCTAssertEqual(BoardLibrary.valid(.area(.home), in: boards), .all)
        XCTAssertEqual(BoardFilter(key: BoardFilter.area(.travel).key), .area(.travel))
        XCTAssertEqual(BoardFilter(key: "misturados"), .mixed)
    }

    /// Depois de gerar, a aba mostra a área gerada (ou "Misturados").
    func testFiltroDepoisDeGerar() {
        XCTAssertEqual(BoardGeneration.filterAfterGenerating([board(1, [.career], day: 0)]), .area(.career))
        XCTAssertEqual(BoardGeneration.filterAfterGenerating([board(1, [.career, .travel], day: 0)]), .mixed)
    }

    /// Grátis: os murais fora da troca aparecem com cadeado.
    func testCadeadoNoGratis() {
        let boards = [board(1, [.career], day: 3), board(2, [.travel], day: 0)]
        let rotation = Entitlements.boardsInDailyRotation(plan: .free, boards: boards)
        XCTAssertEqual(rotation.map(\.id), [fixedID(2)])
        XCTAssertTrue(BoardLibrary.isLocked(boards[0], plan: .free, rotation: rotation))
        XCTAssertFalse(BoardLibrary.isLocked(boards[1], plan: .free, rotation: rotation))
        XCTAssertFalse(BoardLibrary.isLocked(boards[0], plan: .paid, rotation: rotation))
    }

    /// "Trocar só entre os favoritos": só os favoritos; sem favorito, todos.
    func testTrocarSoEntreOsFavoritos() {
        let boards = [board(1, [.career], day: 3, favorite: true), board(2, [.travel], day: 0)]
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .paid, boards: boards, onlyFavorites: true).map(\.id), [fixedID(1)])
        let none = [board(1, [.career], day: 3), board(2, [.travel], day: 0)]
        XCTAssertEqual(Entitlements.boardsInDailyRotation(plan: .paid, boards: none, onlyFavorites: true).count, 2)
    }

    /// Item 57: "Murais desta meta": os que têm a meta ou a área dela.
    func testMuraisDestaMeta() {
        let g = goal(9, .travel)
        var withGoal = board(1, [.home], day: 1)
        withGoal.goalIDs = [g.id]
        let boards = [withGoal, board(2, [.travel, .career], day: 0), board(3, [.love], day: 0)]
        XCTAssertEqual(BoardLibrary.boards(for: g, in: boards).map(\.id), [fixedID(2), fixedID(1)])
    }

    // MARK: - Item 56: editor

    private func mixedBoard() -> Board {
        Board(layout: .four, photos: [PhotoRef(id: "pack:travel.beach-01", area: .travel),
                                      PhotoRef(id: "pack:career.study-01", area: .career),
                                      PhotoRef(id: "pack:travel.beach-02", area: .travel),
                                      PhotoRef(id: "pack:career.study-02", area: .career)],
              goalIDs: [], createdOn: today, areas: [.travel, .career])
    }

    func testEditarMisturadoSoOfereceAsAreasDele() {
        let b = mixedBoard()
        let catalog = AreaBoards.catalog(areas: [.travel, .career], goals: [], source: packCatalog)
        let choices = BoardEditing.choices(for: b, at: 0, catalog: catalog)
        XCTAssertFalse(choices.isEmpty)
        XCTAssertTrue(choices.allSatisfy { $0.contains("travel.") || $0.contains("career.") })
        XCTAssertTrue(choices.first!.contains("travel."), "a área do quadro primeiro")
        let changed = BoardEditing.replacingPhoto(b, at: 0, with: "pack:career.team-01", catalog: catalog)
        XCTAssertEqual(changed.photos[0], PhotoRef(id: "pack:career.team-01", area: .career))
        XCTAssertEqual(BoardEditing.replacingPhoto(b, at: 0, with: "pack:home.decor-01", catalog: catalog), b, "outra área não entra")
        let remounted = BoardEditing.remountingAll(b, catalog: catalog, seed: 3)!
        XCTAssertEqual(Dictionary(grouping: remounted.photos, by: \.area).mapValues(\.count), [.travel: 2, .career: 2])
    }

    func testTrocarFormatoOrdemETitulo() {
        let b = mixedBoard()
        let catalog = AreaBoards.catalog(areas: [.travel, .career], goals: [], source: packCatalog)
        let nine = BoardEditing.changingLayout(b, to: .nine, catalog: catalog, seed: 1)!
        XCTAssertEqual(nine.layout, .nine)
        XCTAssertEqual(nine.photos.count, 9)
        XCTAssertEqual(Array(nine.photos.prefix(4)), b.photos, "as que estavam ficam")
        XCTAssertEqual(Set(nine.photos.map(\.id)).count, 9)
        XCTAssertTrue(nine.photos.allSatisfy { [.travel, .career].contains($0.area) })
        let counts = Dictionary(grouping: nine.photos, by: \.area).mapValues(\.count)
        XCTAssertLessThanOrEqual(abs((counts[.travel] ?? 0) - (counts[.career] ?? 0)), 1)
        let four = BoardEditing.changingLayout(nine, to: .four, catalog: catalog, seed: 1)!
        XCTAssertEqual(four.photos, b.photos)
        let mineOnly = PhotoCatalog([.travel: ["user:a"]], repeatsToFill: false)
        XCTAssertNil(BoardEditing.changingLayout(b, to: .nine, catalog: mineOnly, seed: 1))
        let swapped = BoardEditing.swapping(b, 0, 3)
        XCTAssertEqual(swapped.photos[0], b.photos[3])
        XCTAssertEqual(swapped.photos[3], b.photos[0])
        XCTAssertEqual(BoardEditing.settingTitle(b, "  Japão e carreira  ").title, "Japão e carreira")
        XCTAssertNil(BoardEditing.settingTitle(b, "   ").title)
        XCTAssertTrue(BoardEditing.togglingFavorite(b).isFavorite)
        XCTAssertTrue(BoardEditing.togglingFavorite(b).isPinned, "favorito é o mesmo fixar")
    }

    func testFrasesDoMisturadoVemDasDuasAreas() {
        let b = mixedBoard()
        let phrases = BoardEditing.phraseSuggestions(for: b, goals: [], language: .ptBR)
        let travel = AffirmationLibrary.affirmations(for: .travel, language: .ptBR)
        let career = AffirmationLibrary.affirmations(for: .career, language: .ptBR)
        XCTAssertTrue(phrases.contains { travel.contains($0) })
        XCTAssertTrue(phrases.contains { career.contains($0) })
    }
}
