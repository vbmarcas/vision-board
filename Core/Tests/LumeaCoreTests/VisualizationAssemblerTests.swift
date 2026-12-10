import XCTest
@testable import LumeaCore

/// Catálogo de exemplo em JSON (os áudios reais ainda não existem).
/// Formato de cada linha: id, tipo, assunto, momento ("" = qualquer), segundos.
private let sampleRows: [(String, String, String, String, Int)] = [
    ("o1", "opening", "any", "", 15), ("o2", "opening", "any", "", 45),
    ("o3", "opening", "any", "morning", 30), ("o4", "opening", "any", "night", 35),
    ("b1", "breathing", "any", "", 20), ("b2", "breathing", "any", "", 60), ("b3", "breathing", "any", "", 120),
    ("r1", "relaxation", "any", "", 60), ("r2", "relaxation", "any", "", 120),
    ("s-any-1", "scene", "any", "", 45), ("s-any-2", "scene", "any", "", 180),
    ("s-health-1", "scene", "area:health_body", "", 45), ("s-health-2", "scene", "area:health_body", "", 150),
    ("s-health-3", "scene", "area:health_body", "", 240),
    ("s-travel-1", "scene", "area:travel", "", 90), ("s-travel-2", "scene", "area:travel", "", 200),
    ("s-sleep-1", "scene", "theme:sleep", "night", 180),
    ("f1", "future_self", "any", "", 90), ("f2", "future_self", "any", "", 180),
    ("a1", "affirmations", "any", "", 25), ("a2", "affirmations", "any", "", 60), ("a3", "affirmations", "any", "", 120),
    ("c1", "mental_contrast", "any", "", 25), ("c2", "mental_contrast", "any", "", 60), ("c3", "mental_contrast", "any", "", 90),
    ("g1", "gratitude", "any", "", 15), ("g2", "gratitude", "any", "", 45),
    ("e1", "closing", "any", "morning", 15), ("e2", "closing", "any", "night", 40), ("e3", "closing", "any", "", 20),
]

func sampleCatalogJSON(languages: [String] = ["pt-BR", "en"], rows: [(String, String, String, String, Int)] = sampleRows,
                       schemaVersion: Int = 1) -> Data {
    var items: [String] = []
    for lang in languages {
        for (id, kind, topic, moment, seconds) in rows {
            let momentJSON = moment.isEmpty ? "null" : "\"\(moment)\""
            items.append("""
            {"id":"\(lang)-\(id)","kind":"\(kind)","topic":"\(topic)","moment":\(momentJSON),\
            "language":"\(lang)","durationSeconds":\(seconds),"fileID":"\(lang)/\(id).m4a"}
            """)
        }
    }
    return Data("{\"schemaVersion\":\(schemaVersion),\"blocks\":[\(items.joined(separator: ","))]}".utf8)
}

final class VisualizationAssemblerTests: XCTestCase {
    let catalog = try! BlockCatalog.load(from: sampleCatalogJSON())
    let today = day(2027, 3, 10)

    func request(_ topic: VisualizationTopic = .area(.healthAndBody), _ length: VisualizationLength = .seven,
                 _ moment: DayMoment = .morning, language: String = "pt-BR", on d: DayKey? = nil,
                 recording: PersonalRecording? = nil) -> VisualizationRequest {
        VisualizationRequest(topic: topic, length: length, moment: moment, language: language, day: d ?? today,
                             personalAffirmations: recording)
    }

    func assertOrder(_ plan: VisualizationPlan, file: StaticString = #filePath, line: UInt = #line) {
        let kinds = plan.blocks.map(\.kind)
        let indices = kinds.map { BlockKind.allCases.firstIndex(of: $0)! }
        XCTAssertEqual(indices, indices.sorted(), "Fora da ordem: \(kinds)", file: file, line: line)
        XCTAssertEqual(Set(kinds).count, kinds.count, "Tipo repetido", file: file, line: line)
        for kind in BlockKind.allCases where !kind.isOptional {
            XCTAssertTrue(kinds.contains(kind), "Faltou \(kind)", file: file, line: line)
        }
    }

    // MARK: - 3 durações × manhã e noite

    func testTresDuracoesManhaENoiteDentroDeDezPorCento() {
        for length in VisualizationLength.allCases {
            for moment in DayMoment.allCases {
                for offset in 0..<15 {
                    let plan = VisualizationAssembler.assemble(request(.area(.healthAndBody), length, moment,
                                                                       on: today.adding(days: offset)), catalog: catalog)
                    let deviation = abs(Double(plan.totalSeconds - length.seconds)) / Double(length.seconds)
                    XCTAssertLessThanOrEqual(deviation, 0.10, "\(length) \(moment): \(plan.totalSeconds) s")
                    XCTAssertEqual(plan.warnings, [])
                    assertOrder(plan)
                    let ids = plan.blocks.compactMap(\.blockID)
                    XCTAssertTrue(ids.allSatisfy { $0.hasPrefix("pt-BR-") })
                    let other = moment == .morning ? ["pt-BR-o4", "pt-BR-e2"] : ["pt-BR-o3", "pt-BR-e1"]
                    XCTAssertTrue(Set(ids).isDisjoint(with: other), "Bloco do outro momento do dia")
                    XCTAssertTrue(ids.contains { $0.hasPrefix("pt-BR-s-health") }, "Cena da área")
                }
            }
        }
    }

    /// Rodada 2b: a soma é a mais próxima possível da duração pedida. O teste confere contra
    /// todas as combinações do catálogo, contadas uma a uma.
    func testSomaMaisProximaDaDuracaoPedida() {
        for topic in [VisualizationTopic.area(.healthAndBody), .area(.travel), .theme(.sleep)] {
            for length in VisualizationLength.allCases {
                for moment in DayMoment.allCases {
                    let best = closestPossibleSum(topic: topic, moment: moment, target: length.seconds)
                    var sequences = Set<[String]>()
                    for offset in 0..<10 {
                        let plan = VisualizationAssembler.assemble(request(topic, length, moment, on: today.adding(days: offset)),
                                                                   catalog: catalog)
                        XCTAssertEqual(abs(plan.totalSeconds - length.seconds), abs(best - length.seconds),
                                       "\(topic) \(length) \(moment): \(plan.totalSeconds) s, melhor \(best) s")
                        sequences.insert(plan.blocks.map(\.fileID))
                    }
                    if length != .three {
                        XCTAssertGreaterThan(sequences.count, 1, "Sem variação: \(topic) \(length) \(moment)")
                    }
                }
            }
        }
    }

    /// Força bruta: todas as combinações (um bloco por tipo; opcionais podem ficar de fora).
    private func closestPossibleSum(topic: VisualizationTopic, moment: DayMoment, target: Int) -> Int {
        let usable = catalog.blocks.filter { $0.language == "pt-BR" && ($0.moment == nil || $0.moment == moment) }
        var sums = [0]
        for kind in BlockKind.allCases {
            let ofKind = usable.filter { $0.kind == kind }
            let specific = ofKind.filter { $0.topic == .specific(topic) }
            var durations = (specific.isEmpty ? ofKind.filter { $0.topic == .any } : specific).map(\.durationSeconds)
            if kind.isOptional { durations.append(0) }
            sums = sums.flatMap { s in durations.map { s + $0 } }
        }
        return sums.min { abs($0 - target) < abs($1 - target) }!
    }

    func testBlocosOpcionaisEntramConformeOTempo() {
        // Em 3 min não cabem relaxamento nem eu do futuro.
        for offset in 0..<10 {
            let plan = VisualizationAssembler.assemble(request(length: .three, on: today.adding(days: offset)), catalog: catalog)
            XCTAssertFalse(plan.blocks.contains { $0.kind.isOptional })
        }
        // Em 12 min, eles aparecem em parte dos dias.
        let withOptional = (0..<30).filter { offset in
            VisualizationAssembler.assemble(request(length: .twelve, on: today.adding(days: offset)), catalog: catalog)
                .blocks.contains { $0.kind.isOptional }
        }
        XCTAssertFalse(withOptional.isEmpty)
    }

    func request(length: VisualizationLength, on d: DayKey) -> VisualizationRequest {
        request(.area(.healthAndBody), length, .morning, on: d)
    }

    // MARK: - Variação

    func testVariaEntreDiasEIgualNoMesmoDia() {
        let r = request(.area(.travel), .seven, .night)
        XCTAssertEqual(VisualizationAssembler.assemble(r, catalog: catalog), VisualizationAssembler.assemble(r, catalog: catalog))
        let sequences = Set((0..<14).map { offset in
            VisualizationAssembler.assemble(request(.area(.travel), .seven, .night, on: today.adding(days: offset)),
                                            catalog: catalog).blocks.map(\.fileID)
        })
        XCTAssertGreaterThan(sequences.count, 3)
    }

    // MARK: - Voz da pessoa

    func testGravacaoDaPessoaEntraNoLugarDasAfirmacoes() {
        let rec = PersonalRecording(fileID: "minhas-afirmacoes-2027-03.m4a", durationSeconds: 75)
        for length in VisualizationLength.allCases {
            let plan = VisualizationAssembler.assemble(request(length: length, on: today).with(recording: rec), catalog: catalog)
            let affirmations = plan.blocks.filter { $0.kind == .affirmations }
            XCTAssertEqual(affirmations.count, 1)
            XCTAssertEqual(affirmations.first?.fileID, rec.fileID)
            XCTAssertEqual(affirmations.first?.isPersonalRecording, true)
            XCTAssertNil(affirmations.first?.blockID)
            XCTAssertEqual(plan.blocks.filter(\.isPersonalRecording).count, 1)
            assertOrder(plan)
        }
    }

    // MARK: - Bordas

    func testAreaSemCenaUsaACenaQualquer() {
        let plan = VisualizationAssembler.assemble(request(.area(.love)), catalog: catalog)
        XCTAssertEqual(plan.warnings, [.sceneFallbackToAny])
        let scene = plan.blocks.first { $0.kind == .scene }!
        XCTAssertTrue(scene.blockID!.hasPrefix("pt-BR-s-any"))
        let theme = VisualizationAssembler.assemble(request(.theme(.anxiety)), catalog: catalog)
        XCTAssertEqual(theme.warnings, [.sceneFallbackToAny])
    }

    func testTemaComCenaSoDeNoite() {
        let night = VisualizationAssembler.assemble(request(.theme(.sleep), .seven, .night), catalog: catalog)
        XCTAssertEqual(night.blocks.first { $0.kind == .scene }?.blockID, "pt-BR-s-sleep-1")
        XCTAssertEqual(night.warnings, [])
        let morning = VisualizationAssembler.assemble(request(.theme(.sleep), .seven, .morning), catalog: catalog)
        XCTAssertEqual(morning.warnings, [.sceneFallbackToAny], "A cena de sono é só de noite")
    }

    func testDuracaoImpossivelDevolveAMaisProximaEAvisa() throws {
        let short = sampleRows.filter { $0.4 <= 45 }
        let shortCatalog = try BlockCatalog.load(from: sampleCatalogJSON(rows: short))
        let plan = VisualizationAssembler.assemble(request(.area(.healthAndBody), .twelve, .morning), catalog: shortCatalog)
        // A mais próxima possível: o bloco mais longo de cada tipo (45+20+45+25+25+45+20).
        XCTAssertEqual(plan.totalSeconds, 225)
        XCTAssertEqual(plan.warnings, [.durationAdjusted(requestedSeconds: 720, actualSeconds: 225)])
        assertOrder(plan)

        let long = sampleRows.filter { $0.4 >= 60 }
        let longPlan = VisualizationAssembler.assemble(request(.area(.healthAndBody), .three, .morning),
                                                       catalog: try BlockCatalog.load(from: sampleCatalogJSON(rows: long)))
        XCTAssertTrue(longPlan.warnings.contains(.durationAdjusted(requestedSeconds: 180, actualSeconds: longPlan.totalSeconds)))
        XCTAssertGreaterThan(longPlan.totalSeconds, 198)
    }

    func testIdiomaSemBlocosUsaIngles() {
        let plan = VisualizationAssembler.assemble(request(language: "es"), catalog: catalog)
        XCTAssertEqual(plan.warnings, [.languageFallback(requested: "es", used: "en")])
        XCTAssertTrue(plan.blocks.allSatisfy { $0.blockID!.hasPrefix("en-") })
        assertOrder(plan)
    }

    func testCatalogoVazioNaoTrava() throws {
        let empty = BlockCatalog(blocks: [])
        let plan = VisualizationAssembler.assemble(request(language: "pt-BR"), catalog: empty)
        XCTAssertEqual(plan.blocks, [])
        XCTAssertEqual(plan.warnings, [.languageFallback(requested: "pt-BR", used: "en"), .emptyCatalog])
    }

    func testTipoQueFaltaSaiComAviso() throws {
        let noGratitude = try BlockCatalog.load(from: sampleCatalogJSON(rows: sampleRows.filter { $0.1 != "gratitude" }))
        let plan = VisualizationAssembler.assemble(request(), catalog: noGratitude)
        XCTAssertEqual(plan.warnings, [.missingKind(.gratitude)])
        XCTAssertFalse(plan.blocks.contains { $0.kind == .gratitude })
    }

    // MARK: - Catálogo

    func testCatalogoJSONComVersaoDeEsquema() throws {
        XCTAssertEqual(catalog.blocks.count, sampleRows.count * 2)
        XCTAssertEqual(catalog.blocks.first { $0.id == "en-s-sleep-1" }?.topic, .specific(.theme(.sleep)))
        XCTAssertEqual(catalog.blocks.first { $0.id == "en-s-sleep-1" }?.moment, .night)
        XCTAssertNil(catalog.blocks.first { $0.id == "en-b1" }?.moment)
        XCTAssertThrowsError(try BlockCatalog.load(from: sampleCatalogJSON(schemaVersion: 2))) { error in
            XCTAssertEqual(error as? BlockCatalog.LoadError, .unsupportedSchema(2))
        }
        let bad = try BlockCatalog.load(from: sampleCatalogJSON(languages: ["en"], rows: [("x", "opening", "any", "", 0)]))
        XCTAssertTrue(bad.blocks.isEmpty, "Bloco de duração zero é descartado")
        XCTAssertThrowsError(try BlockCatalog.load(from: Data(#"{"schemaVersion":1,"blocks":[{"id":"x"}]}"#.utf8)))
        XCTAssertEqual(try roundTrip(catalog), catalog)
    }
}

private extension VisualizationRequest {
    func with(recording: PersonalRecording) -> VisualizationRequest {
        var copy = self
        copy.personalAffirmations = recording
        return copy
    }
}
