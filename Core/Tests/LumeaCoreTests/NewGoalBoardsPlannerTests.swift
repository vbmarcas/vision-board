import XCTest
@testable import LumeaCore

final class NewGoalBoardsPlannerTests: XCTestCase {
    let health = Goal(id: fixedID(1), area: .healthAndBody, text: "Emagrecer 10 kg", priorityRank: 1)
    let career = Goal(id: fixedID(3), area: .career, text: "Promoção", priorityRank: 2)
    let travel = Goal(id: fixedID(2), area: .travel, text: "Japão", priorityRank: 3)
    let today = day(2027, 2, 1)
    let catalog = makeCatalog(count: 30)

    func currentBoards() -> [Board] {
        let layouts: [BoardLayout] = [.four, .six, .nine, .six]
        return layouts.enumerated().map { i, layout in
            try! BoardAssembler.assemble(BoardAssemblyRequest(
                goals: [health, career], focusArea: .healthAndBody, layout: layout, catalog: catalog,
                createdOn: day(2027, 1, 1), seed: UInt64(i))).get().board
        }
    }

    func apply(_ choice: NewGoalBoardsChoice, boards: [Board], catalog: PhotoCatalog? = nil) -> NewGoalBoardsOutcome {
        NewGoalBoardsPlanner.apply(choice, newGoal: travel, existingGoals: [health, career], boards: boards,
                                   focusArea: .healthAndBody, catalog: catalog ?? self.catalog, today: today,
                                   affirmations: ["Eu viajo com leveza.", "Eu vivo o Japão."])
    }

    // MARK: - Agora não

    func testAgoraNaoNadaMuda() {
        let boards = currentBoards()
        let outcome = apply(.notNow, boards: boards)
        XCTAssertEqual(outcome.boards, boards)
        XCTAssertTrue(outcome.addedBoardIDs.isEmpty && outcome.changedBoardIDs.isEmpty && outcome.issues.isEmpty)
    }

    // MARK: - Gerar 3 murais

    func testGerarTresMuraisComAMetaNovaEAsAtuais() {
        let boards = currentBoards()
        let outcome = apply(.generateThree, boards: boards)
        XCTAssertEqual(outcome.addedBoardIDs.count, 3)
        XCTAssertEqual(outcome.boards.count, boards.count + 3)
        XCTAssertEqual(Array(outcome.boards.prefix(boards.count)), boards, "Os atuais não mudam")
        XCTAssertTrue(outcome.issues.isEmpty)

        let added = outcome.boards.filter { outcome.addedBoardIDs.contains($0.id) }
        XCTAssertEqual(added.map(\.layout), NewGoalBoardsPlanner.generatedLayouts)
        XCTAssertEqual(Set(added.map(\.id)).count, 3)
        for board in added {
            XCTAssertEqual(board.createdOn, today)
            XCTAssertTrue(board.goalIDs.contains(travel.id), "Inclui a meta nova")
            XCTAssertTrue(board.goalIDs.contains(health.id), "Inclui as atuais")
            XCTAssertGreaterThanOrEqual(board.photoCountByArea[.travel] ?? 0,
                                        NewGoalBoardsPlanner.newGoalSlots(for: board.layout))
            XCTAssertEqual(board.photoCountByArea[.healthAndBody], (board.layout.photoCount + 1) / 2, "Foco segue com metade")
        }
        XCTAssertEqual(added.compactMap(\.affirmation), ["Eu viajo com leveza.", "Eu vivo o Japão.", "Eu viajo com leveza."])
        // Os três murais não repetem composição entre si.
        XCTAssertEqual(Set(added.map(\.compositionKey)).count, 3)
    }

    func testGerarTresEDeterministico() {
        let boards = currentBoards()
        XCTAssertEqual(apply(.generateThree, boards: boards), apply(.generateThree, boards: boards))
    }

    func testGerarTresSemFotoDaAreaDaMetaNova() {
        var dict = catalog.photosByArea
        dict[.travel] = nil
        let outcome = apply(.generateThree, boards: currentBoards(), catalog: PhotoCatalog(dict))
        XCTAssertTrue(outcome.issues.contains(.noPhotosForArea(.travel)))
        XCTAssertEqual(outcome.addedBoardIDs.count, 3, "Os murais saem mesmo assim, com as outras metas")
    }

    // MARK: - Incluir nos murais atuais

    func testIncluirTrocaFotosDosNaoFixados() {
        var boards = currentBoards()
        boards[1].isPinned = true
        boards[3].isHidden = true
        let outcome = apply(.includeInCurrent, boards: boards)

        XCTAssertEqual(outcome.boards.count, boards.count, "Nenhum mural novo")
        XCTAssertEqual(outcome.boards[1], boards[1], "Fixado não muda")
        XCTAssertEqual(outcome.boards[3], boards[3], "Escondido não muda")
        XCTAssertEqual(Set(outcome.changedBoardIDs), [boards[0].id, boards[2].id])

        for i in [0, 2] {
            let before = boards[i], after = outcome.boards[i]
            let slots = NewGoalBoardsPlanner.newGoalSlots(for: after.layout)
            XCTAssertEqual(after.id, before.id)
            XCTAssertEqual(after.layout, before.layout)
            XCTAssertEqual(after.photos.count, before.photos.count)
            XCTAssertEqual(after.photoCountByArea[.travel], slots)
            XCTAssertTrue(after.goalIDs.contains(travel.id))
            XCTAssertEqual(Set(after.photos.map(\.id)).count, after.photos.count, "Sem foto repetida")
            // Só "parte" das fotos muda: exatamente as da meta nova.
            let changedSlots = zip(before.photos, after.photos).filter { $0 != $1 }.count
            XCTAssertEqual(changedSlots, slots)
        }
    }

    func testIncluirTiraPrimeiroAAreaDeMenorPesoEPreservaOFoco() {
        let boards = currentBoards()
        let outcome = apply(.includeInCurrent, boards: boards)
        for (before, after) in zip(boards, outcome.boards) {
            let careerBefore = before.photoCountByArea[.career] ?? 0
            let slots = NewGoalBoardsPlanner.newGoalSlots(for: before.layout)
            if careerBefore >= slots {
                XCTAssertEqual(after.photoCountByArea[.healthAndBody], before.photoCountByArea[.healthAndBody],
                               "Foco intacto quando a área de menor peso cobre a troca")
            }
        }
    }

    func testIncluirSemFotoDaAreaNaoMudaNada() {
        var dict = catalog.photosByArea
        dict[.travel] = nil
        let boards = currentBoards()
        let outcome = apply(.includeInCurrent, boards: boards, catalog: PhotoCatalog(dict))
        XCTAssertEqual(outcome.boards, boards)
        XCTAssertEqual(outcome.issues, [.noPhotosForArea(.travel)])
    }

    func testIncluirComTodosFixadosAvisa() {
        var boards = currentBoards()
        for i in boards.indices { boards[i].isPinned = true }
        let outcome = apply(.includeInCurrent, boards: boards)
        XCTAssertEqual(outcome.boards, boards)
        XCTAssertEqual(outcome.issues, [.noEditableBoards])
    }

    func testIncluirDuasVezesNaoTrocaDeNovo() {
        let once = apply(.includeInCurrent, boards: currentBoards())
        let twice = apply(.includeInCurrent, boards: once.boards)
        XCTAssertEqual(twice.boards, once.boards)
        XCTAssertTrue(twice.changedBoardIDs.isEmpty)
    }

    func testFracaoDaMetaNova() {
        XCTAssertEqual(BoardLayout.allCases.map(NewGoalBoardsPlanner.newGoalSlots), [1, 2, 3])
    }
}
