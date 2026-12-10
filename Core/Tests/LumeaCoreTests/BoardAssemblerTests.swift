import XCTest
@testable import LumeaCore

final class BoardAssemblerTests: XCTestCase {
    let health = Goal(id: fixedID(1), area: .healthAndBody, text: "Emagrecer 10 kg", priorityRank: 1)
    let travel = Goal(id: fixedID(2), area: .travel, text: "Japão", priorityRank: 2)
    let career = Goal(id: fixedID(3), area: .career, text: "Promoção", priorityRank: 3)

    func request(_ goals: [Goal], focus: LifeArea?, layout: BoardLayout, catalog: PhotoCatalog,
                 seed: UInt64 = 1, required: LifeArea? = nil, avoid: Set<String> = []) -> BoardAssemblyRequest {
        BoardAssemblyRequest(goals: goals, focusArea: focus, layout: layout, catalog: catalog,
                             createdOn: day(2027, 1, 1), affirmation: "Eu cuido de mim.",
                             avoidPhotoIDs: avoid, requiredArea: required, seed: seed)
    }

    func testFocoFicaComMetadeEmCadaLayout() throws {
        let catalog = makeCatalog(count: 20)
        for (layout, expected) in [(BoardLayout.four, 2), (.six, 3), (.nine, 5)] {
            for seed in 0..<20 as Range<UInt64> {
                let board = try BoardAssembler.assemble(
                    request([health, travel, career], focus: .healthAndBody, layout: layout, catalog: catalog, seed: seed)
                ).get().board
                XCTAssertEqual(board.photos.count, layout.photoCount)
                XCTAssertEqual(board.photoCountByArea[.healthAndBody], expected, "\(layout) seed \(seed)")
                XCTAssertEqual(Set(board.photos.map(\.id)).count, layout.photoCount, "Sem foto repetida")
            }
        }
    }

    func testOutrasAreasPeloPesoDoRanking() throws {
        // Foco em Casa (sem meta): o resto se divide entre Saúde (peso 3), Viagens (2) e Carreira (1).
        let catalog = makeCatalog(count: 40)
        var counts: [LifeArea: Int] = [:]
        for seed in 0..<600 as Range<UInt64> {
            let board = try BoardAssembler.assemble(
                request([health, travel, career], focus: .home, layout: .four, catalog: catalog, seed: seed)
            ).get().board
            for (area, n) in board.photoCountByArea where area != .home { counts[area, default: 0] += n }
        }
        // 2 quadros por mural fora do foco: a área mais importante aparece mais, a menos importante menos.
        XCTAssertGreaterThan(counts[.healthAndBody]!, counts[.travel]!)
        XCTAssertGreaterThan(counts[.travel]!, counts[.career]!)
        XCTAssertGreaterThan(counts[.career]!, 0, "A de menor peso ainda aparece")
    }

    func testUmaAreaDeCadaAntesDeRepetir() throws {
        let catalog = makeCatalog(count: 20)
        let board = try BoardAssembler.assemble(
            request([health, travel, career], focus: .home, layout: .nine, catalog: catalog)
        ).get().board
        // 9 fotos: 5 do foco + 4 para 3 áreas → todas as 3 aparecem.
        XCTAssertNotNil(board.photoCountByArea[.healthAndBody])
        XCTAssertNotNil(board.photoCountByArea[.travel])
        XCTAssertNotNil(board.photoCountByArea[.career])
    }

    func testFocoDoMesSemMetaNaquelaArea() throws {
        let catalog = makeCatalog(count: 20)
        let board = try BoardAssembler.assemble(
            request([travel], focus: .spirituality, layout: .six, catalog: catalog)
        ).get().board
        XCTAssertEqual(board.photoCountByArea[.spirituality], 3, "O foco fica com metade mesmo sem meta")
        XCTAssertEqual(board.photoCountByArea[.travel], 3)
        XCTAssertEqual(board.goalIDs, [travel.id], "Metas do mural: só as que têm foto")
    }

    func testSemFocoESemMetasUsaOCatalogoTodo() throws {
        let board = try BoardAssembler.assemble(
            request([], focus: nil, layout: .four, catalog: makeCatalog(count: 3))
        ).get().board
        XCTAssertEqual(board.photos.count, 4)
        XCTAssertTrue(board.goalIDs.isEmpty)
    }

    func testFaltaFotoNaAreaDoFocoCompletaComOutras() throws {
        var dict = makeCatalog(count: 10).photosByArea
        dict[.healthAndBody] = ["h-0"]
        let board = try BoardAssembler.assemble(
            request([health, travel], focus: .healthAndBody, layout: .six, catalog: PhotoCatalog(dict))
        ).get().board
        XCTAssertEqual(board.photos.count, 6)
        XCTAssertEqual(board.photoCountByArea[.healthAndBody], 1)
        XCTAssertEqual(board.photoCountByArea[.travel], 5)
    }

    func testCatalogoComMenosFotosQueOLayoutDiminuiOMural() throws {
        let catalog = PhotoCatalog([.travel: ["t0", "t1", "t2", "t3", "t4"], .healthAndBody: ["h0", "h1"]])
        let assembly = try BoardAssembler.assemble(
            request([health, travel], focus: .healthAndBody, layout: .nine, catalog: catalog)
        ).get()
        XCTAssertTrue(assembly.usedSmallerLayout)
        XCTAssertEqual(assembly.board.layout, .six)
        XCTAssertEqual(assembly.board.photos.count, 6)
    }

    func testMenosDeQuatroFotosFalhaComOMotivo() {
        let catalog = PhotoCatalog([.travel: ["t0", "t1"], .healthAndBody: ["h0"], .love: ["l0", "l1"]])
        let result = BoardAssembler.assemble(request([health, travel], focus: .healthAndBody, layout: .four, catalog: catalog))
        XCTAssertEqual(result, .failure(.notEnoughPhotos(available: 3, minimum: 4)),
                       "Fotos de áreas fora do mural não contam")
        let empty = BoardAssembler.assemble(request([health], focus: nil, layout: .nine, catalog: PhotoCatalog([:])))
        XCTAssertEqual(empty, .failure(.notEnoughPhotos(available: 0, minimum: 4)))
    }

    func testAreaObrigatoriaFicaComUmQuarto() throws {
        let catalog = makeCatalog(count: 20)
        for (layout, expected) in [(BoardLayout.four, 1), (.six, 2), (.nine, 3)] {
            let board = try BoardAssembler.assemble(
                request([health, travel, career], focus: .healthAndBody, layout: layout, catalog: catalog, required: .love)
            ).get().board
            XCTAssertGreaterThanOrEqual(board.photoCountByArea[.love] ?? 0, expected, "\(layout)")
        }
    }

    func testEvitaFotosJaUsadasQuandoDa() throws {
        let catalog = makeCatalog(count: 8, areas: [.healthAndBody, .travel])
        let first = try BoardAssembler.assemble(request([health, travel], focus: .healthAndBody, layout: .four, catalog: catalog)).get().board
        let second = try BoardAssembler.assemble(request([health, travel], focus: .healthAndBody, layout: .four, catalog: catalog,
                                                         seed: 2, avoid: Set(first.photos.map(\.id)))).get().board
        XCTAssertTrue(Set(first.photos.map(\.id)).isDisjoint(with: second.photos.map(\.id)))
    }

    func testMesmaSementeMesmoMural() throws {
        let catalog = makeCatalog(count: 20)
        let a = try BoardAssembler.assemble(request([health, travel], focus: .travel, layout: .nine, catalog: catalog, seed: 99)).get()
        let b = try BoardAssembler.assemble(request([travel, health], focus: .travel, layout: .nine, catalog: catalog, seed: 99)).get()
        XCTAssertEqual(a, b)
    }
}
