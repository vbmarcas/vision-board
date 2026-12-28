import XCTest
@testable import LumeaCore

/// O pacote de imagens de verdade (rodada 5b, item 37; decisão 45): lê o `manifest.json` do app pelo caminho
/// do repositório e confere a pasta inteira. O manifest e as fotos são do Pesquisador; o teste só confere.
final class PacoteRealTests: XCTestCase {
    /// `<repo>/App/Lumea/Resources/Imagens`, a partir deste arquivo (`<repo>/Core/Tests/LumeaCoreTests/`).
    static let pasta: URL = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("App/Lumea/Resources/Imagens")

    /// Os itens do manifest como estão no arquivo, antes de qualquer filtro.
    private func itensDoArquivo() throws -> [ImagePackItem] {
        let data = try Data(contentsOf: Self.pasta.appendingPathComponent("manifest.json"))
        if let list = try? JSONDecoder().decode([ImagePackItem].self, from: data) { return list }
        struct Wrapped: Decodable { var itens: [ImagePackItem]?; var fotos: [ImagePackItem]?; var items: [ImagePackItem]? }
        let wrapped = try JSONDecoder().decode(Wrapped.self, from: data)
        return wrapped.itens ?? wrapped.fotos ?? wrapped.items ?? []
    }

    /// O pacote como o app carrega: com as fotos que mudaram de área (item 72a, `PackRetag`).
    private func pacote() throws -> ImagePack { ImagePack(items: PackRetag.apply(try itensDoArquivo())) }

    /// Item 72a: a lista embutida é a mesma de `ferramentas/siglip/retag_pacote.json`, e toda foto dela existe.
    func testRetagIgualAoArquivoDoClassificador() throws {
        let file = Self.pasta.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().appendingPathComponent("ferramentas/siglip/retag_pacote.json")
        struct Row: Decodable { var id: String; var area: String; var subtema: String }
        struct Retag: Decodable { var fotos: [Row] }
        let rows = try JSONDecoder().decode(Retag.self, from: Data(contentsOf: file)).fotos
        XCTAssertEqual(rows.count, PackRetag.photos.count)
        for row in rows {
            XCTAssertEqual(PackRetag.photos[row.id]?.area, row.area, row.id)
            XCTAssertEqual(PackRetag.photos[row.id]?.subtheme, row.subtema, row.id)
            XCTAssertEqual(ImageSubthemes.subtheme(id: row.subtema)?.area.rawValue, row.area, "\(row.id): subtema e área")
        }
        let ids = Set(try itensDoArquivo().map(\.id))
        XCTAssertEqual(Set(rows.map(\.id)).subtracting(ids), [], "fotos do retag fora do manifest")
        let pack = try pacote()
        XCTAssertEqual(pack.items.filter { $0.area == "studies" }.count, 48, "as 14 do retag, as 31 da rodada 8b e as 3 de medicina")
        XCTAssertFalse(pack.items.contains { $0.subthemeID == "personal_growth.skills" && $0.id < "personal_growth.skills-07" },
                       "as aquarelas foram para Arte")
        XCTAssertEqual(pack.item(photoID: PhotoSource.packPhotoID("finances.freedom-01"))?.area, "travel", "a mulher de chapéu")
    }

    func testManifestSemItemInvalidoNemRepetido() throws {
        let itens = try itensDoArquivo()
        XCTAssertFalse(itens.isEmpty, "manifest vazio")
        XCTAssertEqual(Set(itens.map(\.id)).count, itens.count, "id repetido")
        XCTAssertEqual(Set(itens.map(\.arquivo)).count, itens.count, "arquivo repetido")
        for item in itens {
            let sub = ImageSubthemes.subtheme(id: item.subthemeID)
            XCTAssertNotNil(sub, "\(item.id): subtema fora da lista (\(item.subtema))")
            XCTAssertEqual(sub?.area.rawValue, item.area, "\(item.id): área não bate com o subtema")
            XCTAssertFalse((item.autor ?? "").trimmingCharacters(in: .whitespaces).isEmpty, "\(item.id): sem autor")
            XCTAssertFalse((item.fonte ?? "").isEmpty, "\(item.id): sem fonte")
            XCTAssertFalse((item.licenca ?? "").isEmpty, "\(item.id): sem licença")
        }
        // Nenhum item cai no filtro do app.
        XCTAssertEqual(try pacote().items.count, itens.count)
    }

    func testTodoArquivoExisteNaPastaENadaSobra() throws {
        let itens = try itensDoArquivo()
        let naPasta = Set(try FileManager.default.contentsOfDirectory(atPath: Self.pasta.path)
            .filter { $0.lowercased().hasSuffix(".jpg") })
        let faltando = itens.map(\.arquivo).filter { !naPasta.contains($0) }
        XCTAssertEqual(faltando, [], "arquivos do manifest que não estão na pasta")
        // Foto na pasta sem item no manifest só aumenta o app (e fica sem crédito).
        let sobrando = naPasta.subtracting(itens.map(\.arquivo)).sorted()
        XCTAssertEqual(sobrando, [], "fotos na pasta fora do manifest")
    }

    func testTodoSubtemaTemPeloMenosSeisFotos() throws {
        let pack = try pacote()
        // Com o retag (item 72a), alguns subtemas ficaram com menos de 6 fotos próprias; a rodada 8b completou os que são
        // o assunto principal de uma meta comum (`FotosDaMetaTests`). Estes têm 5 e sempre entram com outros.
        let five: Set<String> = [
            "finances.investing", "health_body.energy", "leisure.outdoors", "leisure.photography",
            "love.couple", "personal_growth.skills", "spirituality.meditation",
        ]
        let catalog = pack.catalog(fallback: SubthemeCatalog([:])).photosBySubtheme // com os empréstimos
        var poucas: [String] = []
        for sub in ImageSubthemes.all {
            let count = (catalog[sub.id] ?? []).count
            if count < (five.contains(sub.id) ? 5 : 6) { poucas.append("\(sub.id): \(count)") }
        }
        XCTAssertEqual(poucas, [], "subtemas com menos fotos que o mínimo")
        XCTAssertEqual(Set(pack.items.map(\.area)), Set(LifeArea.allCases.map(\.rawValue)), "as 12 áreas")
    }

    /// Com foto em todas as áreas, o gradiente vira só reserva: nenhum mural de exemplo cai nele.
    func testNenhumMuralDeExemploCaiNoGradiente() throws {
        let pack = try pacote()
        let catalog = pack.catalog(fallback: DemoContent.subthemeCatalog)
        for sub in ImageSubthemes.all {
            XCTAssertTrue(catalog.photosBySubtheme[sub.id]?.allSatisfy { PhotoSource(photoID: $0) != .placeholder } ?? false,
                          "\(sub.id) ainda usa gradiente")
        }
        for language in [AILanguage.ptBR, .en] {
            // Os murais da demonstração (os que o app guardou com gradientes trocam pelas fotos).
            let boards = pack.replacingPlaceholders(in: DemoContent.snapshot(language: language).boards)
            for board in boards {
                XCTAssertTrue(board.photos.allSatisfy { PhotoSource(photoID: $0.id) != .placeholder }, "\(board.title ?? "")")
                XCTAssertEqual(Set(board.photos.map(\.id)).count, board.photos.count, "foto repetida no mural")
                XCTAssertFalse(board.photos.contains { pack.item(photoID: $0.id)?.subthemeID == "spirituality.faith" },
                               "Fé sem meta de fé")
            }
            // O mural do dia de cada uma das 10 áreas (fotos 30-mural-<área>).
            for area in LifeArea.allCases {
                let board = try XCTUnwrap(DemoContent.areaBoard(area, language: language, catalog: catalog), area.rawValue)
                let ids = board.photos.map(\.id)
                XCTAssertTrue(ids.allSatisfy { PhotoSource(photoID: $0) != .placeholder }, "\(area.rawValue): gradiente")
                XCTAssertEqual(Set(ids).count, ids.count, "\(area.rawValue): foto repetida")
                XCTAssertTrue(board.photos.contains { $0.area == area }, "\(area.rawValue): sem foto da área")
                // Um subtema vazio usa as fotos emprestadas de outro (ImageSubthemes.standIns), e o assunto da meta pode estar
                // em outra área do pacote (rodada 8b).
                let subject = Set(AreaBoards.packPhotos(area: area, goals: [DemoContent.areaGoal(area, language: language)],
                                                        source: catalog).groups.flatMap(\.photos))
                XCTAssertTrue(board.photos.allSatisfy { photo in
                    guard let real = pack.item(photoID: photo.id) else { return false }
                    if real.area == photo.area.rawValue || subject.contains(photo.id) || real.lugar != nil { return true }
                    return ImageSubthemes.standIns.contains { id, sources in
                        ImageSubthemes.subtheme(id: id)?.area == photo.area && sources.contains(real.subthemeID)
                    }
                }, "\(area.rawValue): foto marcada com a área errada")
                XCTAssertFalse(ids.contains { pack.item(photoID: $0)?.subthemeID == "spirituality.faith" }, "Fé sem meta de fé")
            }
        }
    }

    /// Com o pacote completo, as fotos da pessoa continuam na frente e a Fé continua só com meta de fé.
    func testFotosDaPessoaEFeComOPacoteCompleto() throws {
        let pack = try pacote()
        let mine = (0..<2).map { UserPhoto(id: fixedID(300 + $0), area: .travel, addedOn: day(2027, 1, 1)) }
        let catalog = pack.catalog(fallback: DemoContent.subthemeCatalog).withUserPhotos(mine)
        let viajar = Goal(id: fixedID(60), area: .travel, text: "Conhecer o Japão", priorityRank: 1)
        let orar = Goal(id: fixedID(61), area: .spirituality, text: "Orar todas as manhãs", priorityRank: 2)
        var feApareceu = false
        for seed in 0..<12 as Range<UInt64> {
            let boards = BoardsMapper.planB(goals: [viajar, orar], focus: .travel, quantity: 3, catalog: catalog,
                                            today: day(2027, 1, 1), seed: seed, language: .ptBR)
            for board in boards {
                let ids = board.photos.map(\.id)
                XCTAssertEqual(Set(ids).count, ids.count, "foto repetida no mural")
                if board.photos.contains(where: { $0.area == .travel }) {
                    XCTAssertTrue(mine.allSatisfy { ids.contains($0.photoID) }, "seed \(seed): as fotos dela na frente")
                }
                feApareceu = feApareceu || ids.contains { pack.item(photoID: $0)?.subthemeID == "spirituality.faith" }
            }
        }
        XCTAssertTrue(feApareceu, "com meta de fé, as pinturas podem entrar")
        let meditar = Goal(id: fixedID(62), area: .spirituality, text: "Meditar todo dia", priorityRank: 1)
        for seed in 0..<12 as Range<UInt64> {
            let ids = BoardsMapper.planB(goals: [meditar], focus: .spirituality, quantity: 3, catalog: catalog,
                                         today: day(2027, 1, 1), seed: seed, language: .ptBR).flatMap(\.photos).map(\.id)
            XCTAssertFalse(ids.contains { pack.item(photoID: $0)?.subthemeID == "spirituality.faith" }, "seed \(seed)")
        }
    }

    /// Os créditos saem do manifest, por área, e todo autor aparece.
    func testCreditosPorAreaComTodosOsAutores() throws {
        let pack = try pacote()
        let credits = pack.credits
        XCTAssertEqual(credits.count, pack.items.count)
        let sections = pack.creditSections
        XCTAssertEqual(sections.map(\.area), LifeArea.allCases.filter { a in pack.items.contains { $0.area == a.rawValue } })
        XCTAssertEqual(sections.flatMap(\.items).map(\.id), credits.map(\.id))
    }
}
