import XCTest
@testable import LumeaCore

/// Rodada 5a: pacote de imagens (item 34), fotos da pessoa e sugestão de área (item 35).
final class ImagePackTests: XCTestCase {
    func item(_ id: String, _ area: String, _ sub: String, licenca: String = "Licença do Pexels") -> ImagePackItem {
        ImagePackItem(id: id, area: area, subtema: sub, arquivo: "\(id).jpg", fonte: "Pexels", autor: "Autor \(id)",
                      pagina: "https://www.pexels.com/photo/\(id)", licenca: licenca, numeroNoPiloto: "S1")
    }

    var pack: ImagePack {
        ImagePack(items: [
            item("health_body.food-01", "health_body", "food"),
            item("health_body.food-02", "health_body", "food"),
            item("health_body.movement-01", "health_body", "movement"),
            item("finances.savings-01", "finances", "savings"),
            item("spirituality.faith-01", "spirituality", "faith", licenca: "Domínio público"),
            item("spirituality.meditation-01", "spirituality", "meditation"),
        ])
    }

    // MARK: - Manifest

    func testLeOManifestEmListaEEmObjeto() throws {
        let json = """
        [{"id": "health_body.food-01", "area": "health_body", "subtema": "food", "arquivo": "health_body.food-01.jpg",
          "fonte": "Pexels", "autor": "Ana", "pagina": "https://www.pexels.com/photo/1", "licenca": "Licença do Pexels",
          "numeroNoPiloto": "S1"}]
        """
        let list = ImagePack.decode(Data(json.utf8))
        XCTAssertEqual(list.items.map(\.id), ["health_body.food-01"])
        XCTAssertEqual(list.items.first?.photoID, "pack:health_body.food-01")
        let wrapped = ImagePack.decode(Data("{\"fotos\": \(json)}".utf8))
        XCTAssertEqual(wrapped, list)
    }

    func testManifestIlegivelOuVazioViraPacoteVazio() {
        XCTAssertTrue(ImagePack.decode(Data()).isEmpty)
        XCTAssertTrue(ImagePack.decode(Data("não é json".utf8)).isEmpty)
        XCTAssertTrue(ImagePack.decode(Data("[]".utf8)).isEmpty)
    }

    func testItemInvalidoFicaDeFora() {
        let p = ImagePack(items: [
            item("a", "health_body", "food"),
            item("b", "health_body", "subtema_que_nao_existe"),
            item("c", "finances", "food"), // área diferente da do subtema
            item("a", "health_body", "food"), // id repetido
            ImagePackItem(id: "d", area: "travel", subtema: "travel.beach", arquivo: "a.jpg"), // arquivo repetido
            ImagePackItem(id: "e", area: "travel", subtema: "travel.beach", arquivo: "e.jpg"), // subtema completo vale
        ])
        XCTAssertEqual(p.items.map(\.id), ["a", "e"])
    }

    func testIdDaFotoPelaOrigem() {
        XCTAssertEqual(PhotoSource(photoID: "pack:health_body.food-01"), .pack("health_body.food-01"))
        let id = fixedID(7)
        XCTAssertEqual(PhotoSource(photoID: PhotoSource.userPhotoID(id)), .user(id))
        XCTAssertEqual(PhotoSource(photoID: "sea-3"), .placeholder)
        XCTAssertEqual(PhotoSource(photoID: "user:não-é-uuid"), .placeholder)
    }

    // MARK: - Catálogo

    func testSubtemaSemFotoNoPacoteFicaComOGradiente() {
        let fallback = DemoContent.subthemeCatalog
        let catalog = pack.catalog(fallback: fallback)
        XCTAssertEqual(catalog.photosBySubtheme["health_body.food"], ["pack:health_body.food-01", "pack:health_body.food-02"])
        XCTAssertEqual(catalog.photosBySubtheme["travel.beach"], fallback.photosBySubtheme["travel.beach"])
        XCTAssertEqual(catalog.photosBySubtheme["health_body.rest"], fallback.photosBySubtheme["health_body.rest"])
        // Todo subtema tem foto: nenhuma área fica sem mural.
        for sub in ImageSubthemes.all { XCTAssertFalse(catalog.photosBySubtheme[sub.id]?.isEmpty ?? true, sub.id) }
    }

    func testFeSoQuandoAMetaFalaDeFe() {
        let catalog = pack.catalog(fallback: DemoContent.subthemeCatalog)
        XCTAssertFalse(catalog.fullCatalog.photos(in: .spirituality).map(\.id).contains("pack:spirituality.faith-01"))
        XCTAssertTrue(catalog.fullCatalog(includingFaith: true).photos(in: .spirituality).map(\.id).contains("pack:spirituality.faith-01"))
        let meditar = Goal(id: fixedID(51), area: .spirituality, text: "Meditar todo dia", priorityRank: 1)
        let orar = Goal(id: fixedID(52), area: .spirituality, text: "Orar todas as manhãs", priorityRank: 1)
        XCTAssertFalse(SubthemeCatalog.faithAllowed(for: [meditar]))
        XCTAssertTrue(SubthemeCatalog.faithAllowed(for: [orar]))
        // O plano B só põe pintura de Fé no mural quando a meta fala de fé.
        for seed in 0..<10 as Range<UInt64> {
            let boards = BoardsMapper.planB(goals: [meditar], focus: .spirituality, quantity: 3, catalog: catalog,
                                            today: day(2027, 1, 1), seed: seed, language: .ptBR)
            XCTAssertFalse(boards.flatMap(\.photos).contains { $0.id == "pack:spirituality.faith-01" })
        }
    }

    func testCreditosNaOrdemDasAreasEDominioPublico() {
        let credits = pack.credits
        XCTAssertEqual(credits.first?.area, "health_body")
        XCTAssertEqual(credits.map(\.area).last, "spirituality")
        XCTAssertEqual(credits.filter(\.isPublicDomain).map(\.id), ["spirituality.faith-01"])
        XCTAssertTrue(item("x", "spirituality", "faith", licenca: "Public Domain Mark 1.0").isPublicDomain)
        XCTAssertFalse(item("x", "travel", "beach", licenca: "Unsplash License").isPublicDomain)
    }

    func testMuraisGuardadosTrocamOGradientePelaFotoDoPacote() throws {
        let fallback = DemoContent.subthemeCatalog
        let foodPlaceholders = fallback.photosBySubtheme["health_body.food"]!
        let beach = fallback.photosBySubtheme["travel.beach"]![0]
        let board = Board(id: fixedID(1), layout: .four,
                          photos: [PhotoRef(id: foodPlaceholders[0], area: .healthAndBody),
                                   PhotoRef(id: foodPlaceholders[1], area: .healthAndBody),
                                   PhotoRef(id: foodPlaceholders[2], area: .healthAndBody),
                                   PhotoRef(id: beach, area: .travel)],
                          goalIDs: [], createdOn: day(2027, 1, 1))
        let swapped = pack.replacingPlaceholders(in: [board])[0]
        // Os 2 de comida viram as 2 de comida do pacote; o 3º, outra da área; a praia (sem pacote) fica.
        XCTAssertEqual(Set(swapped.photos.prefix(2).map(\.id)), ["pack:health_body.food-01", "pack:health_body.food-02"])
        XCTAssertEqual(swapped.photos[2].id, "pack:health_body.movement-01")
        XCTAssertEqual(swapped.photos[3].id, beach)
        XCTAssertEqual(Set(swapped.photos.map(\.id)).count, 4, "sem foto repetida")
        // Sempre a mesma troca, e trocar de novo não muda nada.
        XCTAssertEqual(pack.replacingPlaceholders(in: [board]), [swapped])
        XCTAssertEqual(pack.replacingPlaceholders(in: [swapped]), [swapped])
        XCTAssertEqual(ImagePack.empty.replacingPlaceholders(in: [board]), [board])
    }

    // MARK: - Fotos da pessoa

    func testFotosDaPessoaTemPrioridadeNaAreaDela() throws {
        let mine = (0..<3).map { UserPhoto(id: fixedID(100 + $0), area: .healthAndBody, addedOn: day(2027, 1, 1)) }
        let semArea = UserPhoto(id: fixedID(200), area: nil, addedOn: day(2027, 1, 1))
        let catalog = pack.catalog(fallback: DemoContent.subthemeCatalog).withUserPhotos(mine + [semArea])
        let goal = Goal(id: fixedID(53), area: .healthAndBody, text: "Correr 5 km", priorityRank: 1)
        for seed in 0..<20 as Range<UInt64> {
            let boards = BoardsMapper.planB(goals: [goal], focus: .healthAndBody, quantity: 3, catalog: catalog,
                                            today: day(2027, 1, 1), seed: seed, language: .ptBR)
            XCTAssertFalse(boards.isEmpty)
            for board in boards {
                let health = board.photos.filter { $0.area == .healthAndBody }.map(\.id)
                // As 3 fotos dela estão em todo mural da área, mesmo já usadas no mural anterior.
                XCTAssertTrue(mine.allSatisfy { health.contains($0.photoID) }, "seed \(seed)")
                XCTAssertFalse(board.photos.contains { $0.id == semArea.photoID }, "Sem área não entra")
            }
        }
    }

    func testFotosDaPessoaMisturadasComAsDoPacoteQuandoFaltam() throws {
        let mine = [UserPhoto(id: fixedID(1), area: .finances, addedOn: day(2027, 1, 1))]
        let packOnly = ["pack:finances.savings-01", "pack:finances.savings-02", "pack:finances.savings-03"]
        let catalog = SubthemeCatalog(["finances.savings": packOnly]).withUserPhotos(mine)
        for seed in 0..<10 as Range<UInt64> {
            let request = BoardAssemblyRequest(goals: [], focusArea: .finances, layout: .four,
                                               catalog: catalog.fullCatalog, createdOn: day(2027, 1, 1), seed: seed)
            let ids = try BoardAssembler.assemble(request).get().board.photos.map(\.id)
            XCTAssertEqual(Set(ids), Set([mine[0].photoID] + packOnly), "1 dela e 3 do pacote")
        }
    }

    func testFotosDaPessoaNoPacoteSalvo() throws {
        var snapshot = AppSnapshot()
        snapshot.userPhotos = [UserPhoto(id: fixedID(1), area: .travel, addedOn: day(2027, 1, 1)),
                               UserPhoto(id: fixedID(2), area: nil, addedOn: day(2027, 1, 2))]
        guard case .loaded(let loaded) = AppSnapshot.decode(snapshot.encoded()) else { return XCTFail() }
        XCTAssertEqual(loaded.userPhotos, snapshot.userPhotos)
        // Pacote antigo, sem o campo: lê com a lista vazia.
        guard case .loaded(let old) = AppSnapshot.decode(Data("{\"schemaVersion\": 1}".utf8)) else { return XCTFail() }
        XCTAssertEqual(old.userPhotos, [])
    }

    // MARK: - Sugestão de área (Vision)

    func testTabelaDoVisionSoTemSubtemasDaLista() {
        for (label, sub) in PhotoAreaSuggester.table {
            XCTAssertNotNil(ImageSubthemes.subtheme(id: sub), "\(label) → \(sub)")
            XCTAssertEqual(label, label.lowercased())
        }
        // Todas as 10 áreas podem ser sugeridas.
        let areas = Set(PhotoAreaSuggester.table.values.compactMap { ImageSubthemes.subtheme(id: $0)?.area })
        XCTAssertEqual(areas, Set(LifeArea.allCases))
    }

    func testSugereAAreaPelosRotulos() {
        XCTAssertEqual(PhotoAreaSuggester.suggest([("beach", 0.9), ("sky", 0.8), ("outdoor", 0.7)]),
                       .init(area: .travel, subthemeID: "travel.beach"))
        XCTAssertEqual(PhotoAreaSuggester.suggest([("food", 0.5), ("Salad", 0.4)])?.area, .healthAndBody)
        // Soma por área: dois rótulos de casa vencem um de viagem mais forte.
        XCTAssertEqual(PhotoAreaSuggester.suggest([("airplane", 0.5), ("sofa", 0.4), ("living_room", 0.4)])?.area, .home)
    }

    func testSemRotuloConhecidoOuFracoFicaSemArea() {
        XCTAssertNil(PhotoAreaSuggester.suggest([]))
        XCTAssertNil(PhotoAreaSuggester.suggest([("sky", 0.9), ("outdoor", 0.9)]))
        XCTAssertNil(PhotoAreaSuggester.suggest([("beach", 0.1)]), "abaixo de 0,15")
        XCTAssertNil(PhotoAreaSuggester.suggest([("beach", 0.04), ("sea", 0.04), ("ocean", 0.04)]), "rótulos abaixo de 0,05")
    }

    /// Rodada 6b, item 47: imagens no estilo Pinterest caem numa área, e o rótulo vem em qualquer grafia.
    func testImagensDeVisionBoardCaemNumaArea() {
        XCTAssertEqual(PhotoAreaSuggester.suggest([("dessert", 0.4), ("structure", 0.6)])?.area, .healthAndBody)
        XCTAssertEqual(PhotoAreaSuggester.suggest([("interior_room", 0.5), ("furniture", 0.3)])?.area, .home)
        XCTAssertEqual(PhotoAreaSuggester.suggest([("Potted Plant", 0.2)])?.area, .home)
        XCTAssertEqual(PhotoAreaSuggester.suggest([("desk", 0.3), ("laptop", 0.2)])?.area, .career)
        XCTAssertEqual(PhotoAreaSuggester.suggest([("currency", 0.25)])?.area, .finances)
        // Rodada 7a, item 54: a frase não vai mais para Desenvolvimento pela Vision (a camada de texto lê a frase).
        XCTAssertNil(PhotoAreaSuggester.suggest([("text", 0.6), ("document", 0.4)]))
        XCTAssertEqual(PhotoAreaSuggester.suggest([("sports_car", 0.3)])?.area, .finances)
    }

    // MARK: - Fotos da pessoa nos murais que já existem

    func testUsarNosMuraisPoeAsFotosNaAreaDelasForaDosFixados() {
        let fallback = DemoContent.subthemeCatalog
        let health = fallback.photosBySubtheme["health_body.food"]!
        let travel = fallback.photosBySubtheme["travel.beach"]!
        func board(_ n: Int, pinned: Bool = false) -> Board {
            Board(id: fixedID(n), layout: .four,
                  photos: [PhotoRef(id: health[0], area: .healthAndBody), PhotoRef(id: health[1], area: .healthAndBody),
                           PhotoRef(id: travel[0], area: .travel), PhotoRef(id: travel[1], area: .travel)],
                  goalIDs: [], createdOn: day(2027, 1, 1), isPinned: pinned)
        }
        let mine = [UserPhoto(id: fixedID(90), area: .travel, addedOn: day(2027, 1, 2)),
                    UserPhoto(id: fixedID(91), area: nil, addedOn: day(2027, 1, 2))]
        let placed = UserPhotoBoards.place(mine, in: [board(1), board(2, pinned: true)])
        let ids = placed[0].photos.map(\.id)
        XCTAssertTrue(ids.contains(mine[0].photoID))
        XCTAssertEqual(placed[0].photos.filter { $0.area == .travel }.count, 2, "fica na área dela")
        XCTAssertEqual(Array(ids.prefix(2)), Array(health.prefix(2)), "a outra área não muda")
        XCTAssertFalse(ids.contains(mine[1].photoID), "Sem área não entra")
        XCTAssertEqual(placed[1], board(2, pinned: true), "mural fixado não muda")
        XCTAssertEqual(UserPhotoBoards.place(mine, in: placed), placed, "pôr de novo não duplica")

        // Tirar a foto do app: o quadro volta para uma foto da mesma área, sem repetir no mural.
        let catalog = fallback.withUserPhotos(mine).fullCatalog
        let removed = UserPhotoBoards.remove(mine[0].photoID, from: placed, catalog: catalog)
        XCTAssertFalse(removed[0].photos.contains { $0.id == mine[0].photoID })
        XCTAssertEqual(removed[0].photos.filter { $0.area == .travel }.count, 2)
        XCTAssertEqual(Set(removed[0].photos.map(\.id)).count, 4)
    }
}
