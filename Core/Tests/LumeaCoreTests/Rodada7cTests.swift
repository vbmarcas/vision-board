import XCTest
@testable import LumeaCore

/// Rodada 7c (decisões 50 e 51): os achados do 1º teste no iPhone.
final class Rodada7cTests: XCTestCase {
    private let today = DayKey(year: 2026, month: 12, day: 21)!

    private var packCatalog: SubthemeCatalog {
        var map: [String: [String]] = [:]
        for sub in ImageSubthemes.all { map[sub.id] = (1...4).map { "pack:\(sub.id)-0\($0)" } }
        return SubthemeCatalog(map)
    }

    private func photo(_ n: Int, _ area: LifeArea?, hash: String? = nil, secondary: LifeArea? = nil) -> UserPhoto {
        UserPhoto(id: fixedID(3000 + n), area: area, addedOn: today, sourceHash: hash, secondaryArea: secondary)
    }

    private func request(_ areas: [LifeArea], photos: [UserPhoto], choice: BoardPhotoChoice = .mixed,
                         layout: BoardGeneration.LayoutChoice = .automatic, seed: UInt64 = 5) -> BoardGeneration.Request {
        BoardGeneration.Request(areas: areas, count: .three, layout: layout, goals: [],
                                source: packCatalog.withUserPhotos(photos, choice: choice), existingBoards: [],
                                today: today,
                                affirmations: Dictionary(uniqueKeysWithValues: areas.map { ($0, ["Frase de \($0.rawValue)"]) }),
                                seed: seed)
    }

    private func noRepeats(_ board: Board, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Set(board.photos.map(\.id)).count, board.photos.count, "foto repetida no mural", file: file, line: line)
    }

    // MARK: - Item 63: ideias do sonho

    func testIdeiasDoSonhoLigamEDesligam() {
        var text = "Quero me sentir bem"
        text = DreamIdeaText.toggle("Dormir melhor", in: text)
        text = DreamIdeaText.toggle("Comer bem", in: text)
        XCTAssertEqual(text, "Quero me sentir bem, Dormir melhor, Comer bem", "o texto dela fica; as ideias entram com \", \"")
        XCTAssertTrue(DreamIdeaText.contains("dormir melhor", in: text), "o chip fica marcado")
        text = DreamIdeaText.toggle("Dormir melhor", in: text)
        XCTAssertEqual(text, "Quero me sentir bem, Comer bem", "tocar de novo tira só a ideia")
        XCTAssertFalse(DreamIdeaText.contains("Dormir melhor", in: text))
        text = DreamIdeaText.toggle("Comer bem", in: text)
        XCTAssertEqual(text, "Quero me sentir bem")

        // Texto vazio: a ideia sozinha; tirar a primeira não deixa vírgula sobrando.
        var empty = DreamIdeaText.toggle("Mais paz", in: "  ")
        XCTAssertEqual(empty, "Mais paz")
        empty = DreamIdeaText.toggle("Gratidão diária", in: empty)
        XCTAssertEqual(DreamIdeaText.toggle("Mais paz", in: empty), "Gratidão diária")
        XCTAssertEqual(DreamIdeaText.toggle("Mais paz", in: "Mais paz"), "")
        XCTAssertEqual(DreamIdeaText.toggle("Comer bem", in: "Quero muito,"), "Quero muito, Comer bem")
    }

    // MARK: - Item 66: o que você já usou

    func testJaUsouListaNovaEPinterestAntigoViraAppsDeMetas() throws {
        XCTAssertEqual(OnboardingTried.allCases, [.lists, .goalApps, .planner, .journal, .paperBoard, .reminders, .nothing])
        let old = Data(#"{"areas":["career"],"tried":["pinterest","goalApps","journal"]}"#.utf8)
        let answers = try JSONDecoder().decode(OnboardingAnswers.self, from: old)
        XCTAssertEqual(answers.tried, [.goalApps, .journal], "pinterest vira goalApps, sem repetir")
        XCTAssertEqual(answers.areas, [.career], "o resto das respostas não se perde")
        let lone = try JSONDecoder().decode(OnboardingAnswers.self, from: Data(#"{"tried":["pinterest"]}"#.utf8))
        XCTAssertEqual(lone.tried, [.goalApps])
        // Nada grava "pinterest" de novo.
        let encoded = String(decoding: try JSONEncoder().encode(lone), as: UTF8.self)
        XCTAssertFalse(encoded.contains("pinterest"))
        // 6b: a 1ª marcada na ordem nova.
        var a = OnboardingAnswers()
        a.toggleTried(.reminders)
        a.toggleTried(.planner)
        XCTAssertEqual(a.whyNotAnswer, .planner)
    }

    // MARK: - Item 68: sem teto de 3 áreas

    func testOnboardingCom5Areas() {
        var a = OnboardingAnswers()
        for area in [LifeArea.career, .finances, .travel, .love, .home] { a.toggleArea(area) }
        XCTAssertEqual(a.areas, [.career, .finances, .travel, .love, .home])
        XCTAssertEqual(a.mainArea, .career, "a 1ª tocada é a do sonho e do primeiro mural")
        XCTAssertTrue(OnboardingPath.canContinue(.areas, a))
        XCTAssertEqual(a.yearAreas, [.finances, .travel, .love, .home], "as outras vão para o Meu ano")
        var settings = AppSettings()
        settings.save(onboarding: OnboardingProgress(answers: a, current: .dream))
        XCTAssertEqual(settings.yearAreas, [.finances, .travel, .love, .home])
    }

    func testGerarMuraisCom6AreasTodasAparecem() {
        let areas: [LifeArea] = [.career, .finances, .travel, .love, .home, .leisure]
        let outcome = BoardGeneration.generate(request(areas, photos: []))
        XCTAssertEqual(outcome.boards.count, 3)
        XCTAssertTrue(outcome.boards.allSatisfy { $0.areas.count <= Board.maxAreas })
        XCTAssertEqual(Set(outcome.boards.flatMap(\.areas)), Set(areas), "toda área aparece em algum mural")
        outcome.boards.forEach { noRepeats($0) }
    }

    // MARK: - Item 71: nunca foto repetida

    func testMuralDe9Com7FotosViraDe6SemRepetir() {
        let mine = (0..<7).map { photo($0, .travel) }
        let outcome = BoardGeneration.generate(request([.travel], photos: mine, choice: .onlyMine, layout: .fixed(.nine)))
        XCTAssertFalse(outcome.boards.isEmpty)
        XCTAssertEqual(outcome.boards[0].layout, .six)
        XCTAssertEqual(outcome.boards[0].photos.count, 6)
        outcome.boards.forEach { noRepeats($0) }
    }

    func testTresMuraisDeTresAreasSemRepetirEntreEles() {
        let outcome = BoardGeneration.generate(request([.career, .travel, .home], photos: []))
        XCTAssertEqual(outcome.boards.count, 3)
        let all = outcome.boards.flatMap { $0.photos.map(\.id) }
        XCTAssertEqual(Set(all).count, all.count, "nenhuma foto em 2 murais enquanto houver outra")
    }

    func testSoAsMinhasNuncaUsaOPacoteEFaltaDiz() {
        let mine = (0..<5).map { photo($0, .career) } + (5..<9).map { photo($0, .home) }
        let outcome = BoardGeneration.generate(request([.career, .home], photos: mine, choice: .onlyMine))
        XCTAssertFalse(outcome.boards.isEmpty)
        XCTAssertTrue(outcome.boards.flatMap(\.photos).allSatisfy { PhotoSource(photoID: $0.id).isUser })
        outcome.boards.forEach { noRepeats($0) }
        // Menos de 4: nenhum mural, e a tela sabe quantas faltam.
        let few = BoardGeneration.generate(request([.career], photos: Array(mine.prefix(2)), choice: .onlyMine))
        XCTAssertTrue(few.boards.isEmpty)
        XCTAssertEqual(few.missingPhotos, 2)
    }

    /// A mesma imagem trazida 2 vezes (ids diferentes, o mesmo `sourceHash`) conta uma vez só.
    func testMesmaImagemComIdsDiferentesNaoRepete() {
        let mine = [photo(1, .leisure, hash: "rede-livro"), photo(2, .leisure, hash: "rede-livro")]
            + (3..<8).map { photo($0, .leisure, hash: "h\($0)") }
        XCTAssertEqual(mine.distinctImages.count, 6)
        let outcome = BoardGeneration.generate(request([.leisure], photos: mine, choice: .onlyMine))
        for board in outcome.boards {
            XCTAssertFalse(board.photos.contains { $0.id == mine[1].photoID }, "a cópia não entra")
            noRepeats(board)
        }
    }

    /// A foto com 2ª área está nas listas das 2 áreas: o montador antigo podia pôr as 2 no mesmo mural.
    func testFotoComSegundaAreaNaoRepeteNoMontador() {
        let shared = photo(1, .leisure, secondary: .personalGrowth)
        let mine = [shared] + (2..<6).map { photo($0, .leisure) } + (6..<10).map { photo($0, .personalGrowth) }
        let catalog = packCatalog.withUserPhotos(mine, choice: .onlyMine).fullCatalog(includingFaith: false)
        let goals = [Goal(area: .leisure, text: "Descansar", priorityRank: 1),
                     Goal(area: .personalGrowth, text: "Ler mais", priorityRank: 2)]
        for seed in UInt64(1)...20 {
            let result = BoardAssembler.assemble(BoardAssemblyRequest(goals: goals, focusArea: .leisure, layout: .nine,
                                                                       catalog: catalog, createdOn: today, seed: seed))
            guard case .success(let assembly) = result else { return XCTFail("deveria montar") }
            noRepeats(assembly.board)
            XCTAssertTrue(assembly.board.photos.allSatisfy { PhotoSource(photoID: $0.id).isUser })
        }
    }

    /// Trocou para "Só as minhas": o mural com foto do pacote é refeito só com as dela, menor se precisar, sem repetir.
    func testTrocarParaSoAsMinhasRefazSemRepetir() {
        let mine = (0..<5).map { photo($0, .travel) }
        let packIDs = (1...4).map { "pack:travel.beach-0\($0)" } + (1...4).map { "pack:travel.cities-0\($0)" } + ["pack:travel.mountains-01"]
        let board = Board(layout: .nine, photos: packIDs.map { PhotoRef(id: $0, area: .travel) }, goalIDs: [],
                          createdOn: today, area: .travel)
        let catalog = packCatalog.withUserPhotos(mine, choice: .onlyMine).fullCatalog(includingFaith: false)
        let remounted = MyPhotosOnly.remount([board], catalog: catalog)[0]
        XCTAssertEqual(remounted.layout, .four)
        XCTAssertTrue(remounted.photos.allSatisfy { PhotoSource(photoID: $0.id).isUser })
        noRepeats(remounted)
        XCTAssertTrue(AreaBoards.eligible(remounted, choice: .onlyMine))
        // Com menos de 4 dela, fica como está (e sai da troca do dia).
        let few = packCatalog.withUserPhotos(Array(mine.prefix(2)), choice: .onlyMine).fullCatalog(includingFaith: false)
        XCTAssertEqual(MyPhotosOnly.remount([board], catalog: few)[0], board)
    }

    // MARK: - Item 64: o primeiro mural do onboarding

    func testPrimeiroMuralUsaAAreaPrincipalDepoisAsOutrasEPorUltimoOPacote() {
        let career = (0..<3).map { photo($0, .career) }
        let travel = (3..<7).map { photo($0, .travel) }
        var r = request([.career, .travel, .home], photos: career + travel)
        r.firstBoardInOrder = true
        let outcome = BoardGeneration.generate(r)
        let first = outcome.boards[0]
        XCTAssertEqual(first.layout, .nine)
        XCTAssertEqual(Set(first.photos.prefix(3).map(\.id)), Set(career.map(\.photoID)), "a área principal primeiro")
        XCTAssertEqual(Set(first.photos.dropFirst(3).prefix(4).map(\.id)), Set(travel.map(\.photoID)), "depois a 2ª área")
        XCTAssertTrue(first.photos.suffix(2).allSatisfy { !PhotoSource(photoID: $0.id).isUser }, "o pacote só completa")
        XCTAssertEqual(first.areas.first, .career)
        noRepeats(first)
        // Com 9 dela da área principal, o mural é todo dela, dessa área.
        let many = (10..<22).map { photo($0, .career) }
        var r2 = request([.career, .travel], photos: many + travel)
        r2.firstBoardInOrder = true
        let board = BoardGeneration.generate(r2).boards[0]
        XCTAssertTrue(board.photos.allSatisfy { $0.area == .career && PhotoSource(photoID: $0.id).isUser })
    }

    // MARK: - Item 70: o álbum Lumea espelha os murais

    private func board(_ n: Int, _ photos: [String], phrase: String? = "Frase") -> Board {
        Board(id: fixedID(n), layout: .four, photos: photos.map { PhotoRef(id: $0, area: .travel) }, goalIDs: [],
              affirmation: phrase, createdOn: today, area: .travel)
    }

    func testAlbumEspelhaNovoEditadoEExcluido() {
        let a = board(1, ["p1", "p2", "p3", "p4"]), b = board(2, ["p5", "p6", "p7", "p8"]), c = board(3, ["p9", "p10", "p11", "p12"])
        // Álbum vazio: todos entram, nada sai.
        let first = LockAlbumMirror.plan(boards: [a, b, c], current: [], inAlbum: [])
        XCTAssertEqual(first.toAdd.map(\.id), [a.id, b.id, c.id])
        XCTAssertTrue(first.toRemove.isEmpty)
        let entries = [a, b, c].enumerated().map {
            LockAlbumEntry(boardID: $0.element.id, fingerprint: LockAlbumMirror.fingerprint($0.element), assetID: "asset\($0.offset)")
        }
        // Nada mudou: nada a fazer.
        XCTAssertTrue(LockAlbumMirror.plan(boards: [a, b, c], current: entries, inAlbum: entries.map(\.assetID)).isEmpty)
        // b editado (outra frase), c excluído, d novo.
        var edited = b
        edited.affirmation = "Outra frase"
        let d = board(4, ["p13", "p14", "p15", "p16"])
        let plan = LockAlbumMirror.plan(boards: [a, edited, d], current: entries,
                                        inAlbum: entries.map(\.assetID) + ["velha-de-um-dia"])
        XCTAssertEqual(plan.toAdd.map(\.id), [edited.id, d.id], "o editado entra de novo, o novo entra")
        XCTAssertEqual(Set(plan.toRemove), ["asset1", "asset2", "velha-de-um-dia"],
                       "sai a imagem antiga do editado, a do excluído e a do jeito antigo")
        XCTAssertEqual(plan.kept.map(\.boardID), [a.id])
        // Trocar a ordem das fotos também muda a imagem.
        var swapped = a
        swapped.photos.swapAt(0, 1)
        XCTAssertNotEqual(LockAlbumMirror.fingerprint(swapped), LockAlbumMirror.fingerprint(a))
        // A imagem que ela tirou do álbum por fora volta; a que já saiu não é tirada de novo.
        let gone = LockAlbumMirror.plan(boards: [a, b], current: entries, inAlbum: ["asset1"])
        XCTAssertEqual(gone.toAdd.map(\.id), [a.id])
        XCTAssertEqual(gone.toRemove, [], "asset0 e asset2 já não estão no álbum")
    }

    // MARK: - Item 72a: a área Estudos

    func testEstudosEntraLogoDepoisDeCarreira() {
        XCTAssertEqual(LifeArea.allCases.count, 11)
        let list = LifeArea.allCases
        XCTAssertEqual(list[list.firstIndex(of: .career)! + 1], .studies)
        XCTAssertEqual(LifeArea.studies.rawValue, "studies")
        XCTAssertEqual(LifeArea.studies.name.ptBR, "Estudos")
        XCTAssertEqual(LifeArea.studies.name.en, "Studies")
        XCTAssertEqual(ImageSubthemes.of(.studies).map(\.id),
                       ["studies.languages", "studies.reading", "studies.course", "studies.exams"])
    }

    func testSnapshotAntigoDecodificaComEstudos() throws {
        // Um onboarding salvo antes de Estudos, e um com ela.
        let old = #"{"areas":["career","personal_growth"],"photoIDs":[],"tried":["pinterest"]}"#
        let decoded = try JSONDecoder().decode(OnboardingAnswers.self, from: Data(old.utf8))
        XCTAssertEqual(decoded.areas, [.career, .personalGrowth])
        let new = #"{"areas":["studies","career"]}"#
        XCTAssertEqual(try JSONDecoder().decode(OnboardingAnswers.self, from: Data(new.utf8)).areas, [.studies, .career])
    }

    func testMuralDeEstudosSaiComFotosEmprestadasDoPacote() {
        let catalog = SubthemeCatalog(["personal_growth.reading": (1...6).map { "pack:livro\($0)" },
                                       "career.study": (1...6).map { "pack:diploma\($0)" }])
        XCTAssertFalse(catalog.photosBySubtheme["studies.reading"]?.isEmpty ?? true, "Estudos usa as de leitura")
        let full = catalog.fullCatalog
        XCTAssertGreaterThanOrEqual(full.photos(in: .studies).count, 9, "dá para um mural de 9")
        // Quando o pacote tiver fotos próprias de Estudos, o empréstimo some.
        let own = SubthemeCatalog(["studies.reading": ["pack:estudo1"], "personal_growth.reading": ["pack:livro1"]])
        XCTAssertEqual(own.photosBySubtheme["studies.reading"], ["pack:estudo1"])
    }

    func testAprenderInglesEscolheUmaReceitaDeEstudos() throws {
        let library = try LibraryFolder.library
        let plan = Personalization.plan(dream: "aprender inglês", area: .studies, horizon: AIHorizon.allCases[0],
                                        language: .ptBR, today: today, library: library)
        XCTAssertTrue(plan.recipeID.hasPrefix("studies."), "receita: \(plan.recipeID)")
        XCTAssertTrue(plan.response.isValid)
    }

    func testSigLIPSemVetorDeEstudosContinuaValendo() {
        // O arquivo de vetores das 10 áreas antigas (sem Estudos) não desliga a camada.
        let rows = LifeArea.allCases.filter { $0 != .studies }.map { area in
            #"{"area":"\#(area.rawValue)","vetor":[1,0,0]}"#
        }.joined(separator: ",")
        let json = #"{"modelo":"teste","dimensao":3,"limites":{"nota":0.06,"folga":0.002},"frases":[\#(rows)]}"#
        XCTAssertNotNil(AreaVectors(data: Data(json.utf8)), "sem Estudos nos vetores, as outras áreas seguem")
    }
}

