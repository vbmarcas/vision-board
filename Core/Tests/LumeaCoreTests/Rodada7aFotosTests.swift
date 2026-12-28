import XCTest
@testable import LumeaCore

/// Rodada 7a, itens 54 e 55: o motor de separação das fotos e o "Organizar fotos".
final class Rodada7aFotosTests: XCTestCase {
    private let today = DayKey(year: 2026, month: 12, day: 21)!
    private let words = PhotoTextAreas.bundled

    // MARK: - 54.1 Texto na imagem

    func testDicionarioCobreAsDezAreasEOsSubtemas() {
        XCTAssertNotNil(PhotoTextAreas(json: PalavrasDasAreas.json), "o JSON precisa ler")
        XCTAssertEqual(words.version, 1)
        XCTAssertEqual(Set(words.entries.map(\.area)), Set(LifeArea.allCases))
        let subs = Set(words.entries.compactMap(\.subthemeID))
        XCTAssertEqual(subs, Set(ImageSubthemes.all.map(\.id)), "todo subtema tem palavras")
        for entry in words.entries {
            XCTAssertEqual(entry.keyword, PhotoTextAreas.normalize(entry.keyword), "sem acento e minúsculo: \(entry.keyword)")
        }
    }

    func testFrasesCaemNaAreaCerta() {
        let cases: [(String, LifeArea)] = [
            ("Dinheiro bem cuidado: investir hoje é wealth amanhã", .finances),
            ("Tenho fé, Deus cuida de tudo. Blessed", .spirituality),
            ("Grateful and blessed every single day", .spirituality),
            ("Estudar todo dia até a aprovação no concurso", .studies), // decisão 52: provas e concursos são de Estudos
            ("Wanderlust: the world is waiting for your next trip", .travel),
            ("Eu me amo e mereço amor próprio todos os dias", .selfCare), // decisão 56
            ("Domingo de skincare: limpeza de pele e máscara facial", .selfCare),
            ("Outfit of the day: my style, my rules", .selfCare),
            ("Girls night: good friends, good times", .family), // decisão 56: amigos são de Família
            ("Morning workout, stay strong and sweat it out", .healthAndBody),
            ("Read more books this year, every night", .studies), // decisão 52: leitura é de Estudos
        ]
        for (text, area) in cases {
            let verdict = words.verdict(for: text)
            XCTAssertEqual(verdict?.decision?.area, area, text)
        }
        XCTAssertEqual(words.verdict(for: "Tenho fé, Deus cuida de tudo. Blessed")?.ranked.first?.subthemeID,
                       "spirituality.faith")
    }

    func testTextoCurtoOuSemPalavraNaoDecide() {
        XCTAssertNil(words.verdict(for: "COFFEE SHOP"), "menos de 4 palavras: não vota")
        XCTAssertNil(words.verdict(for: "the quick brown fox jumps")?.decision)
        // Empate de uma palavra em cada área é dúvida no texto.
        XCTAssertNil(words.verdict(for: "money and yoga for the weekend")?.decision)
    }

    func testPrefixoEExpressao() {
        let hits = words.hits(in: "Investimentos e financial freedom").map(\.keyword)
        XCTAssertTrue(hits.contains("invest"))
        XCTAssertTrue(hits.contains("financial freedom"))
        XCTAssertFalse(words.hits(in: "I love my planet").contains { $0.subthemeID == "home.garden" })
    }

    // MARK: - 54.2 e 54.3 Vetores

    private func vector(_ values: [Float], kind: PhotoVectorKind = .siglip) -> PhotoVector {
        PhotoVector(kind: kind, values: values)
    }

    /// Vetores falsos: cada área num eixo de um espaço com uma dimensão por área (11 desde Estudos).
    private func fakeAreaVectors(limit: Double = 0.5, margin: Double = 0.1) -> AreaVectors {
        var areas: [LifeArea: PhotoVector] = [:]
        for (i, area) in LifeArea.allCases.enumerated() {
            var v = [Float](repeating: 0, count: LifeArea.allCases.count)
            v[i] = 1
            areas[area] = vector(v)
        }
        return AreaVectors(model: "teste", dimension: LifeArea.allCases.count, limit: limit, margin: margin, areas: areas)
    }

    private func axis(_ area: LifeArea, _ weight: Float = 1, plus other: LifeArea? = nil, _ otherWeight: Float = 0) -> PhotoVector {
        var v = [Float](repeating: 0.05, count: LifeArea.allCases.count)
        v[LifeArea.allCases.firstIndex(of: area)!] = weight
        if let other { v[LifeArea.allCases.firstIndex(of: other)!] = otherWeight }
        return vector(v)
    }

    func testSigLIPAceitaComLimiteEFolga() {
        let vectors = fakeAreaVectors()
        XCTAssertEqual(vectors.verdict(for: axis(.career))?.decision?.area, .career)
        XCTAssertNil(vectors.verdict(for: vector([Float](repeating: 1, count: LifeArea.allCases.count)))?.decision, "tudo igual: sem certeza")
        // Regra do areas_siglip.json: sem a folga sobre a 2ª, sem área (o SigLIP não guarda duas áreas).
        XCTAssertNil(vectors.verdict(for: axis(.love, 1, plus: .travel, 0.95))!.decision)
        XCTAssertEqual(vectors.verdict(for: axis(.love, 1, plus: .travel, 0.5))!.decision?.area, .love)
        XCTAssertNil(vectors.verdict(for: vector([1, 2, 3])), "outro tamanho não vota")
        XCTAssertNil(vectors.verdict(for: axis(.career).withKind(.featurePrint)), "outro modelo não vota")
    }

    /// A nota da área é a média dos 3 maiores cossenos das frases dela; o subtema é o da frase mais parecida.
    func testSigLIPNotaEAMediaDasTresMaioresFrases() {
        // 3 dimensões: a foto é o eixo x. Carreira tem 4 frases com cossenos 1, 0.8, 0.6 e 0 com a foto;
        // as outras áreas, uma frase no eixo z (cosseno 0).
        func unit(_ cos: Float) -> PhotoVector { vector([cos, (1 - cos * cos).squareRoot(), 0]) }
        var phrases = [AreaPhrase(area: .career, subthemeID: "career.study", vector: unit(0.6)),
                       AreaPhrase(area: .career, vector: unit(1)),
                       AreaPhrase(area: .career, subthemeID: "career.workspace", vector: unit(0.8)),
                       AreaPhrase(area: .career, vector: unit(0))]
        for area in LifeArea.allCases where area != .career { phrases.append(AreaPhrase(area: area, vector: vector([0, 0, 1]))) }
        let vectors = AreaVectors(model: "teste", dimension: 3, limit: 0.7, margin: 0.1, phrases: phrases)
        let verdict = vectors.verdict(for: vector([1, 0, 0]))!
        let career = verdict.ranked.first!
        XCTAssertEqual(career.area, .career)
        XCTAssertEqual(career.score, 0.8, accuracy: 0.0001, "(1 + 0,8 + 0,6) / 3, a frase de cosseno 0 fica de fora")
        XCTAssertEqual(career.subthemeID, "career.workspace", "a frase com subtema de maior cosseno")
        XCTAssertEqual(verdict.decision?.area, .career)
        // O limite vem do arquivo: com a nota mínima acima de 0,8, a mesma foto fica sem área.
        XCTAssertNil(AreaVectors(model: "teste", dimension: 3, limit: 0.81, margin: 0.1, phrases: phrases)
            .verdict(for: vector([1, 0, 0]))!.decision)
    }

    private func siglipFile(dimension: Int = 4, limits: [String: Any] = ["nota": 0.0625, "folga": 0.0025],
                            rule: String = "top3", skip: LifeArea? = nil) throws -> Data {
        var rows: [[String: Any]] = []
        for (i, area) in LifeArea.allCases.enumerated() where area != skip {
            var v = [Double](repeating: 0, count: dimension)
            v[i % dimension] = 1
            rows.append(["area": area.rawValue, "subtema": NSNull(), "texto": "frase", "vetor": v])
        }
        rows.append(["area": "career", "subtema": "career.study", "texto": "estudo", "vetor": [1.0] + [Double](repeating: 0, count: dimension - 1)])
        rows.append(["area": "career", "subtema": "nao.existe", "texto": "x", "vetor": [1.0] + [Double](repeating: 0, count: dimension - 1)])
        let file: [String: Any] = ["versao": 1, "modelo": "google/siglip2-base-patch16-256", "dimensao": dimension,
                                   "data": "2026-12-21", "entrada": ["largura": 256, "altura": 256],
                                   "regra": ["tipo": rule], "limites": limits, "frases": rows]
        return try JSONSerialization.data(withJSONObject: file)
    }

    func testLeOArquivoDoSigLIP() throws {
        let parsed = try XCTUnwrap(AreaVectors(data: siglipFile()))
        XCTAssertEqual(parsed.dimension, 4)
        XCTAssertEqual(parsed.limit, 0.0625, "o limite vem do arquivo")
        XCTAssertEqual(parsed.margin, 0.0025, "a folga vem do arquivo")
        XCTAssertEqual(parsed.topCount, 3)
        XCTAssertEqual(parsed.phrases.count, LifeArea.allCases.count + 2, "uma frase por área e as 2 de subtema")
        XCTAssertEqual(parsed.phrases.compactMap(\.subthemeID), ["career.study"], "subtema desconhecido vira frase sem subtema")
        let other = try XCTUnwrap(AreaVectors(data: try siglipFile(limits: ["nota": 0.2, "folga": 0.05])))
        XCTAssertEqual(other.limit, 0.2)
        XCTAssertEqual(other.margin, 0.05)
        XCTAssertNil(AreaVectors(data: try siglipFile(skip: .leisure)), "faltando área: o motor segue sem o SigLIP")
        XCTAssertNil(AreaVectors(data: try siglipFile(limits: [:])), "sem limites: sem SigLIP")
        XCTAssertNil(AreaVectors(data: try siglipFile(rule: "media")), "regra que o app não conhece: sem SigLIP")
        XCTAssertNil(AreaVectors(data: Data("{}".utf8)))
    }

    /// O arquivo de verdade (ferramentas/siglip/calibrar.py), se estiver no repositório. Confere o que não pode faltar, sem
    /// prender números que mudam a cada calibração. Rodada 9: até aqui ele não tinha nenhuma frase de Estudos, e ninguém viu.
    func testLeOArquivoDeVerdade() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("App/Lumea/Resources/Classificador/areas_siglip.json")
        guard let data = try? Data(contentsOf: url) else { throw XCTSkip("areas_siglip.json não está no repositório") }
        let parsed = try XCTUnwrap(AreaVectors(data: data))
        XCTAssertEqual(parsed.dimension, 768)
        XCTAssertEqual(Set(parsed.phrases.map(\.area)), Set(LifeArea.allCases), "toda área tem frases, inclusive Estudos")
        let covered = Set(parsed.phrases.compactMap(\.subthemeID))
        // Os dois nomes antigos não têm frases: as fotos deles foram para Estudos (PackRetag).
        XCTAssertEqual(Set(ImageSubthemes.all.map(\.id)).subtracting(covered), ["career.study", "personal_growth.reading"])
        XCTAssertTrue((0.04...0.1).contains(parsed.limit), "limite \(parsed.limit)")
        XCTAssertTrue((0...0.02).contains(parsed.margin), "folga \(parsed.margin)")
        XCTAssertEqual(parsed.topCount, 3)
        // Uma foto igual a uma frase de Viagens tem a nota mais alta em Viagens.
        let travel = try XCTUnwrap(parsed.phrases.first { $0.area == .travel })
        XCTAssertEqual(parsed.verdict(for: travel.vector)?.ranked.first?.area, .travel)
    }

    func testAprendeComAsEscolhasDela() {
        let examples = [
            LearnedExample(photoID: fixedID(1), area: .career, subthemeID: "career.workspace", vector: axis(.healthAndBody)),
            LearnedExample(photoID: fixedID(2), area: .career, vector: axis(.healthAndBody, 0.98)),
            LearnedExample(photoID: fixedID(3), area: .travel, vector: axis(.travel)),
        ]
        // Uma xícara de café parecida com as que ela pôs em Carreira segue a escolha dela.
        let verdict = PhotoAreaMemory.verdict(for: axis(.healthAndBody, 0.99), examples: examples)
        XCTAssertEqual(verdict?.decision?.area, .career)
        XCTAssertEqual(verdict?.ranked.first?.subthemeID, "career.workspace")
        XCTAssertNil(PhotoAreaMemory.verdict(for: axis(.love), examples: examples), "nada parecido: não vota")
        XCTAssertNil(PhotoAreaMemory.verdict(for: axis(.healthAndBody).withKind(.featurePrint), examples: examples))
        // Os exemplos são só as fotos que ela organizou à mão e que têm vetor.
        var byHand = UserPhoto(id: fixedID(10), area: nil, addedOn: today)
        byHand.chooseByHand(.career)
        let auto = UserPhoto(id: fixedID(11), area: .travel, addedOn: today, areaSource: .vision)
        let list = PhotoAreaMemory.examples(photos: [byHand, auto], vectors: [fixedID(10): axis(.career), fixedID(11): axis(.travel)])
        XCTAssertEqual(list.map(\.photoID), [fixedID(10)])
    }

    // MARK: - Camadas juntas

    func testAPrimeiraCamadaComCertezaDecide() {
        let text = words.verdict(for: "Investir hoje para ter liberdade financeira amanhã")!
        let vision = PhotoAreaSuggester.verdict([(identifier: "dessert", confidence: 0.9)])
        XCTAssertEqual(vision.decision?.area, .healthAndBody)
        let result = PhotoAreaEngine.combine([vision, text])
        XCTAssertEqual(result.area, .finances, "o texto vem antes da Vision")
        XCTAssertEqual(result.layer, .text)
        XCTAssertEqual(result.likelyAreas.first, .finances)
        XCTAssertTrue(result.likelyAreas.contains(.healthAndBody))

        let memory = PhotoAreaMemory.verdict(for: axis(.healthAndBody), examples: [
            LearnedExample(photoID: fixedID(1), area: .career, vector: axis(.healthAndBody))])!
        let siglip = fakeAreaVectors().verdict(for: axis(.healthAndBody))!
        XCTAssertEqual(PhotoAreaEngine.combine([siglip, vision, memory]).area, .career, "a escolha dela antes do modelo")
        XCTAssertEqual(PhotoAreaEngine.combine([siglip, vision]).layer, .siglip)
        XCTAssertEqual(PhotoAreaEngine.combine([vision]).layer, .vision)
    }

    /// O achado da Vanessa: a xícara de café ia para Saúde e a frase ia para Desenvolvimento.
    func testCafeEFraseNaoDecidemPelaVision() {
        XCTAssertNil(PhotoAreaSuggester.verdict([(identifier: "coffee", confidence: 0.8), (identifier: "cup", confidence: 0.6),
                                                 (identifier: "mug", confidence: 0.5)]).decision)
        XCTAssertNil(PhotoAreaSuggester.verdict([(identifier: "text", confidence: 0.9), (identifier: "document", confidence: 0.6),
                                                 (identifier: "paper", confidence: 0.4)]).decision)
        let quote = words.verdict(for: "Eu confio no meu caminho e agradeço a Deus todos os dias")
        XCTAssertEqual(quote?.decision?.area, .spirituality, "a frase vai pela camada de texto")
    }

    func testSemCertezaGuardaAsTresMaisProvaveis() {
        let vision = PhotoAreaSuggester.verdict([(identifier: "dessert", confidence: 0.07), (identifier: "laptop", confidence: 0.06),
                                                 (identifier: "beach", confidence: 0.05)])
        XCTAssertNil(vision.decision)
        let result = PhotoAreaEngine.combine([vision])
        XCTAssertNil(result.area)
        XCTAssertNil(result.layer)
        XCTAssertEqual(result.likelyAreas, [.healthAndBody, .career, .travel])
        XCTAssertEqual(PhotoAreaEngine.combine([]).likelyAreas, [])
    }

    // MARK: - Reclassificar e a escolha dela

    func testEscolhaDelaNuncaMuda() {
        var photo = UserPhoto(id: fixedID(1), area: .healthAndBody, addedOn: today)
        photo.chooseByHand(.career)
        let result = PhotoClassification(area: .travel, secondaryArea: nil, subthemeID: nil, layer: .siglip, likelyAreas: [.travel])
        XCTAssertFalse(PhotoAreaEngine.needsReclassifying(photo))
        XCTAssertEqual(PhotoAreaEngine.merge(result, into: photo), photo)
        var copy = photo
        copy.apply(result)
        XCTAssertEqual(copy.area, .career)
    }

    func testFotoAntigaSoMudaComCerteza() {
        let old = UserPhoto(id: fixedID(1), area: .healthAndBody, addedOn: today)
        let unsure = PhotoClassification(area: nil, secondaryArea: nil, subthemeID: nil, layer: nil, likelyAreas: [.career, .healthAndBody])
        let kept = PhotoAreaEngine.merge(unsure, into: old)
        XCTAssertEqual(kept.area, .healthAndBody, "pode ter sido escolha dela na 6b")
        XCTAssertEqual(kept.likelyAreas, [.career, .healthAndBody])
        let sure = PhotoClassification(area: .career, secondaryArea: .travel, subthemeID: "career.workspace", layer: .text,
                                       likelyAreas: [.career, .travel])
        let changed = PhotoAreaEngine.merge(sure, into: old)
        XCTAssertEqual(changed.area, .career)
        XCTAssertEqual(changed.secondaryArea, .travel)
        XCTAssertEqual(changed.subthemeID, "career.workspace")
        XCTAssertEqual(changed.areaSource, .text)
        // Foto nova, já da 7a, sem certeza: fica "Sem área ainda".
        let fresh = UserPhoto(id: fixedID(2), area: .healthAndBody, addedOn: today, areaSource: .vision)
        XCTAssertNil(PhotoAreaEngine.merge(unsure, into: fresh).area)
    }

    func testFotoAntigaSemOsCamposNovosAindaLe() throws {
        let json = #"{"id":"\#(fixedID(1).uuidString)","area":"career","addedOn":{"year":2026,"month":12,"day":1}}"#
        let photo = try JSONDecoder().decode(UserPhoto.self, from: Data(json.utf8))
        XCTAssertEqual(photo.area, .career)
        XCTAssertNil(photo.areaSource)
        XCTAssertNil(photo.secondaryArea)
        XCTAssertFalse(photo.isChosenByHand)
    }

    // MARK: - Item 55: Organizar fotos

    private func photos() -> [UserPhoto] {
        [UserPhoto(id: fixedID(1), area: nil, addedOn: today, likelyAreas: [.career, .travel, .home]),
         UserPhoto(id: fixedID(2), area: .love, addedOn: today.adding(days: -9)),
         UserPhoto(id: fixedID(3), area: nil, addedOn: today.adding(days: -5)),
         UserPhoto(id: fixedID(4), area: nil, addedOn: today)]
    }

    func testFilaUmaPorUmaComPularEDesfazer() {
        var all = photos()
        var queue = PhotoSortingQueue(photos: all)
        XCTAssertEqual(queue.photoIDs, [fixedID(3), fixedID(1), fixedID(4)], "a mais antiga primeiro")
        XCTAssertEqual(queue.total, 3)
        XCTAssertEqual(queue.number, 1)
        queue.choose(.career, photos: &all)
        XCTAssertEqual(all[2].area, .career)
        XCTAssertTrue(all[2].isChosenByHand)
        queue.skip()
        XCTAssertNil(all[0].area, "pulou: continua sem área")
        XCTAssertEqual(queue.number, 3)
        queue.undo(photos: &all)
        XCTAssertEqual(queue.current, fixedID(1))
        queue.undo(photos: &all)
        XCTAssertEqual(queue.current, fixedID(3))
        XCTAssertNil(all[2].area, "desfez: a foto volta a ser como era")
        XCTAssertFalse(all[2].isChosenByHand)
        queue.choose(.home, photos: &all)
        queue.choose(.travel, photos: &all)
        queue.choose(.love, photos: &all)
        XCTAssertTrue(queue.isFinished)
        XCTAssertEqual(queue.sortedCount, 3)
        queue.skip()
        XCTAssertEqual(queue.number, 3)
    }

    func testAsTresSugestoes() {
        let p = photos()
        XCTAssertEqual(PhotoSortingQueue.suggestions(for: p[0], goalAreas: [.finances]), [.career, .travel, .home])
        XCTAssertEqual(PhotoSortingQueue.suggestions(for: p[2], goalAreas: [.finances, .career]),
                       [.finances, .career, .healthAndBody])
    }

    /// A foto organizada não mexe nos murais que já existem; vale na próxima geração.
    func testFotoOrganizadaValeNaProximaGeracao() {
        var all = photos()
        let board = Board(layout: .four, photos: (1...4).map { PhotoRef(id: "pack:career.study-0\($0)", area: .career) },
                          goalIDs: [], createdOn: today, area: .career)
        var queue = PhotoSortingQueue(photos: all)
        queue.choose(.career, photos: &all)
        XCTAssertEqual(board.photos.map(\.id), (1...4).map { "pack:career.study-0\($0)" })
        var map: [String: [String]] = [:]
        for sub in ImageSubthemes.all { map[sub.id] = ["pack:\(sub.id)-01"] }
        let request = BoardGeneration.Request(areas: [.career], goals: [],
                                              source: SubthemeCatalog(map).withUserPhotos(all, choice: .mixed),
                                              existingBoards: [board], today: today, seed: 1)
        let next = BoardGeneration.generate(request)
        XCTAssertTrue(next.boards[0].photos.contains { $0.id == PhotoSource.userPhotoID(fixedID(3)) })
    }

    func testFiltrosDeSuasFotos() {
        var p = photos()
        p[1].secondaryArea = .travel
        XCTAssertEqual(UserPhotoFilter.available(p), [.all, .area(.love), .area(.travel), .withoutArea])
        XCTAssertEqual(p.filter(UserPhotoFilter.withoutArea.matches).count, 3)
        XCTAssertEqual(p.filter(UserPhotoFilter.area(.travel).matches).map(\.id), [fixedID(2)])
    }
}

private extension PhotoVector {
    func withKind(_ kind: PhotoVectorKind) -> PhotoVector { PhotoVector(kind: kind, values: values) }
}
