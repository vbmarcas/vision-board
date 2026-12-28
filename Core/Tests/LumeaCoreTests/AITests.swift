import XCTest
@testable import LumeaCore

/// Transporte falso: devolve uma resposta fixa (ou um erro) e conta as chamadas.
final class SpyTransport: AITransport, @unchecked Sendable {
    var status: Int
    var body: Data
    var error: Error?
    private(set) var calls: [(url: URL, headers: [String: String], body: Data)] = []

    init(status: Int = 200, body: String = "{}", error: Error? = nil) {
        self.status = status
        self.body = Data(body.utf8)
        self.error = error
    }

    func post(url: URL, body: Data, headers: [String: String], timeout: TimeInterval) async throws -> AIHTTPResponse {
        calls.append((url, headers, body))
        if let error { throw error }
        return AIHTTPResponse(status: status, body: self.body)
    }
}

// Exemplos copiados do contrato (docs/IA_CONTRATO.md).
let contractPlanJSON = """
{ "meta": { "texto": "Perder 6 kg com saúde até março", "numero": 6, "unidade": "kg", "prazoDias": 90 },
  "habitos": [ { "titulo": "Caminhar 30 minutos", "frequencia": "semanal", "vezesPorPeriodo": 3, "valor": null, "unidade": null },
               { "titulo": "Beber água", "frequencia": "diaria", "vezesPorPeriodo": 1, "valor": null, "unidade": null } ],
  "tarefas": [ { "titulo": "Marcar consulta com nutricionista", "prazoDias": 14 } ],
  "marcos": [ { "titulo": "Primeiros 2 kg", "aposDias": 30 }, { "titulo": "Metade", "aposDias": 45 } ],
  "afirmacoes": [ "Meu corpo fica mais forte e leve a cada dia.", "Eu cuido de mim.", "Eu tenho energia." ] }
"""

let contractBoardsJSON = """
{ "murais": [ {
    "titulo": "Energia para brincar",
    "layout": 6,
    "metas": ["M1"],
    "subtemas": [ { "id": "health_body.movement", "peso": 2, "palavras": ["caminhada", "parque"] },
                  { "id": "family.play", "peso": 1, "palavras": [] } ],
    "afirmacoes": [ "Eu tenho energia para os momentos que importam.", "Eu me movo.", "Eu brinco." ] } ] }
"""

let contractReviewJSON = """
{ "sugestao": "Três caminhadas pesaram nesta semana. Que tal duas, com uma mais longa no sábado?",
  "ajustes": [ { "habito": "Caminhar 30 minutos", "vezesPorPeriodo": 2 } ] }
"""

final class AIContractTests: XCTestCase {
    let context = AIRequestContext(installationID: fixedID(77), language: .ptBR)

    func testRespostasDoContratoSaoLidasEValidas() throws {
        let plan = try JSONDecoder().decode(AIPlanResponse.self, from: Data(contractPlanJSON.utf8))
        XCTAssertTrue(plan.isValid)
        XCTAssertEqual(plan.goal.number, 6)
        XCTAssertEqual(plan.habits.first?.frequency, .weekly)
        XCTAssertNil(plan.habits.first?.value)

        let boards = try JSONDecoder().decode(AIBoardsResponse.self, from: Data(contractBoardsJSON.utf8))
        let request = AIBoardsRequest(goals: [.init(id: "M1", area: .healthAndBody, text: "Correr")], focus: nil,
                                      quantity: 1, language: .ptBR)
        XCTAssertTrue(boards.isValid(for: request))
        XCTAssertEqual(boards.boards.first?.boardLayout, .six)
        // Contrato de 11/12: a resposta traz exatamente a quantidade pedida.
        var twoAsked = request
        twoAsked.quantity = 2
        XCTAssertFalse(boards.isValid(for: twoAsked), "1 mural quando pediram 2: fora do formato")
        var doubled = boards
        doubled.boards += boards.boards
        XCTAssertFalse(doubled.isValid(for: request), "2 murais quando pediram 1: fora do formato")

        let review = try JSONDecoder().decode(AIReviewResponse.self, from: Data(contractReviewJSON.utf8))
        XCTAssertTrue(review.isValid)
        XCTAssertEqual(review.adjustments.first?.timesPerPeriod, 2)
    }

    func testPedidosSaemComOsNomesDoContrato() throws {
        let plan = AIPlanRequest(dream: "quero emagrecer", area: .healthAndBody, horizon: .ninetyDays, language: .ptBR)
        let planJSON = try JSONSerialization.jsonObject(with: JSONEncoder().encode(plan)) as! [String: Any]
        XCTAssertEqual(Set(planJSON.keys), ["sonho", "area", "prazo", "idioma"])
        XCTAssertEqual(planJSON["prazo"] as? String, "90d")
        XCTAssertEqual(planJSON["idioma"] as? String, "pt-BR")
        XCTAssertEqual(planJSON["area"] as? String, "health_body")

        let boards = AIBoardsRequest(goals: [.init(id: "A1", area: .finances, text: "Japão")], focus: nil, quantity: 3, language: .en)
        let boardsJSON = try JSONSerialization.jsonObject(with: JSONEncoder().encode(boards)) as! [String: Any]
        XCTAssertEqual(Set(boardsJSON.keys), ["metas", "focoDoMes", "quantidade", "idioma"])
        XCTAssertTrue(boardsJSON["focoDoMes"] is NSNull, "focoDoMes sai como null")
        let goal = (boardsJSON["metas"] as! [[String: Any]])[0]
        XCTAssertEqual(Set(goal.keys), ["id", "area", "texto"])
    }

    func testRespostaForaDoFormatoEInvalida() throws {
        var plan = try JSONDecoder().decode(AIPlanResponse.self, from: Data(contractPlanJSON.utf8))
        plan.habits.removeLast()
        XCTAssertFalse(plan.isValid, "1 hábito só: fora do contrato (2 a 3)")

        let request = AIBoardsRequest(goals: [.init(id: "M1", area: .spirituality, text: "Ter paz")], focus: nil,
                                      quantity: 1, language: .ptBR)
        func board(_ subthemes: [String], layout: Int = 6, weight: Int = 1, goals: [String] = ["M1"]) -> AIBoardsResponse {
            AIBoardsResponse(boards: [.init(title: "X", layout: layout, goalIDs: goals,
                                            subthemes: subthemes.map { .init(id: $0, weight: weight) },
                                            affirmations: ["a", "b", "c"])])
        }
        XCTAssertTrue(board(["spirituality.meditation", "spirituality.nature"]).isValid(for: request))
        XCTAssertFalse(board(["spirituality.meditation", "spirituality.unknown"]).isValid(for: request))
        XCTAssertFalse(board(["spirituality.meditation", "spirituality.nature"], layout: 5).isValid(for: request))
        XCTAssertFalse(board(["spirituality.meditation", "spirituality.nature"], weight: 4).isValid(for: request))
        XCTAssertFalse(board(["spirituality.meditation", "spirituality.nature"], goals: ["M9"]).isValid(for: request))
        XCTAssertFalse(board(["spirituality.meditation"]).isValid(for: request), "1 subtema só: fora do contrato (2 a 6)")
        // Fé só quando a meta fala de fé.
        XCTAssertFalse(board(["spirituality.faith", "spirituality.nature"]).isValid(for: request))
        let faithRequest = AIBoardsRequest(goals: [.init(id: "M1", area: .spirituality, text: "Fortalecer minha fé")],
                                           focus: nil, quantity: 1, language: .ptBR)
        XCTAssertTrue(board(["spirituality.faith", "spirituality.nature"]).isValid(for: faithRequest))
    }

    func testMencaoDeFe() {
        XCTAssertTrue(ImageSubthemes.mentionsFaith("Quero fortalecer minha fé"))
        XCTAssertTrue(ImageSubthemes.mentionsFaith("Rezar todas as manhãs"))
        XCTAssertTrue(ImageSubthemes.mentionsFaith("Pray every morning"))
        XCTAssertFalse(ImageSubthemes.mentionsFaith("Meditar 10 minutos e ter paz"))
        XCTAssertFalse(ImageSubthemes.mentionsFaith("Feliz com a família"), "'fe' dentro de outra palavra não conta")
        XCTAssertEqual(ImageSubthemes.of(.spirituality).count, 6)
        XCTAssertEqual(ImageSubthemes.of(.spirituality, includingFaith: true).count, 7)
        XCTAssertEqual(ImageSubthemes.all.count, 65, "58, menos 3 que mudaram de área, mais os 10 da rodada 10")
        XCTAssertEqual(Set(ImageSubthemes.all.map(\.id)).count, 65)
        for area in LifeArea.allCases { XCTAssertGreaterThanOrEqual(ImageSubthemes.of(area).count, 3, "\(area)") }
    }

    func testTabelaDeErrosDoContrato() {
        XCTAssertEqual(AIFailure.from(status: 200, body: Data()), nil)
        XCTAssertEqual(AIFailure.from(status: 400, body: Data())?.action, .planB)
        XCTAssertEqual(AIFailure.from(status: 401, body: Data())?.action, .planB)
        XCTAssertEqual(AIFailure.from(status: 402, body: Data())?.action, .showSubscription)
        XCTAssertEqual(AIFailure.from(status: 422, body: Data(#"{"recusa":"Vamos com calma."}"#.utf8))?.action,
                       .showRefusal("Vamos com calma."))
        XCTAssertEqual(AIFailure.from(status: 429, body: Data())?.action, .tryTomorrowAndPlanB)
        XCTAssertEqual(AIFailure.from(status: 500, body: Data())?.action, .planB)
        XCTAssertEqual(AIFailure.from(status: 503, body: Data())?.action, .planB)
        XCTAssertEqual(AIFailure.from(status: 418, body: Data())?.action, .planB)
        XCTAssertEqual(AIFailure.network.action, .planB)
        XCTAssertEqual(AIFailure.timeout.action, .planB)
    }

    func testClienteRealMontaEnderecoECabecalhos() async {
        let spy = SpyTransport(body: contractPlanJSON)
        let client = HTTPAIClient(baseString: "https://ia.exemplo.test", transport: spy)
        XCTAssertEqual(client.url(for: .plan)?.absoluteString, "https://ia.exemplo.test/v1/plano")
        XCTAssertEqual(client.url(for: .boards)?.absoluteString, "https://ia.exemplo.test/v1/mural")
        XCTAssertEqual(client.url(for: .review)?.absoluteString, "https://ia.exemplo.test/v1/revisao")

        let paidContext = AIRequestContext(installationID: fixedID(77), language: .en, attestation: nil, signedTransaction: "jws")
        let result = await client.plan(.init(dream: "x", area: .finances, horizon: .year, language: .en), context: paidContext)
        XCTAssertNotNil(try? result.get())
        let headers = spy.calls.first?.headers ?? [:]
        XCTAssertEqual(headers["X-Lumea-Instalacao"], fixedID(77).uuidString)
        XCTAssertEqual(headers["X-Lumea-Idioma"], "en")
        XCTAssertNil(headers["X-Lumea-Atestado"], "atestado vazio nesta rodada")
        XCTAssertNil(headers["X-Lumea-Assinatura"], "plano é grátis: sem assinatura no cabeçalho")
        XCTAssertEqual(paidContext.headers(for: .boards)["X-Lumea-Assinatura"], "jws")
    }

    func testEnderecoVazioOuInvalidoEPlanoB() async {
        for base in [nil, "", "   ", "ia.sem.esquema", "ftp://x.test", "http://x.test"] {
            let spy = SpyTransport(body: contractPlanJSON)
            let client = HTTPAIClient(baseString: base, transport: spy)
            XCTAssertFalse(client.isConfigured, "\(String(describing: base))")
            let result = await client.plan(.init(dream: "x", area: .finances, horizon: .year, language: .ptBR), context: context)
            XCTAssertEqual(result.failureValue, .notConfigured)
            XCTAssertTrue(spy.calls.isEmpty)
        }
    }

    func testFalhasDoTransporte() async {
        let request = AIPlanRequest(dream: "x", area: .finances, horizon: .year, language: .ptBR)
        let timeout = HTTPAIClient(baseString: "https://x.test", transport: SpyTransport(error: AITransportError.timeout))
        let timeoutResult = await timeout.plan(request, context: context)
        XCTAssertEqual(timeoutResult.failureValue, .timeout)
        let offline = HTTPAIClient(baseString: "https://x.test", transport: SpyTransport(error: AITransportError.network))
        let offlineResult = await offline.plan(request, context: context)
        XCTAssertEqual(offlineResult.failureValue, .network)
        let garbage = HTTPAIClient(baseString: "https://x.test", transport: SpyTransport(body: "{\"meta\": 1}"))
        let garbageResult = await garbage.plan(request, context: context)
        XCTAssertEqual(garbageResult.failureValue, .invalidResponse)
        let empty = HTTPAIClient(baseString: "https://x.test", transport: SpyTransport(body: contractPlanJSON))
        let emptyResult = await empty.plan(.init(dream: "  ", area: .finances, horizon: .year, language: .ptBR), context: context)
        XCTAssertEqual(emptyResult.failureValue, .badRequest, "sonho vazio nem sai do aparelho")
    }
}

final class AIServiceTests: XCTestCase {
    let ctx = AIRequestContext(installationID: fixedID(1), language: .ptBR)
    let today = day(2026, 12, 11)

    func testSemConsentimentoNadaSaiDoAparelho() async {
        let spy = SpyTransport(body: contractPlanJSON)
        let service = AIService(client: HTTPAIClient(baseString: "https://x.test", transport: spy), hasConsent: false, context: ctx)
        let plan = await service.makePlan(dream: "Viajar", area: .travel, horizon: .year)
        guard case .planB(let value, let reason) = plan else { return XCTFail("esperava plano B") }
        XCTAssertEqual(reason, .noConsent)
        XCTAssertTrue(value.isValid)
        let boards = await service.makeBoards(goals: DemoContent.snapshot(language: .ptBR).goals, focus: .finances, quantity: 3,
                                              catalog: DemoContent.subthemeCatalog, today: today, seed: 1)
        XCTAssertEqual(boards.value?.count, 3)
        XCTAssertTrue(spy.calls.isEmpty, "sem consentimento, nenhuma chamada")
    }

    func testCodigosViramAcoes() async {
        func service(_ status: Int, _ body: String = "{}") -> AIService {
            AIService(client: HTTPAIClient(baseString: "https://x.test", transport: SpyTransport(status: status, body: body)),
                      hasConsent: true, context: ctx)
        }
        let refused = await service(422, #"{"recusa":"Vamos pensar numa meta com cuidado."}"#)
            .makePlan(dream: "x", area: .healthAndBody, horizon: .ninetyDays)
        guard case .refused(let text) = refused else { return XCTFail("esperava recusa") }
        XCTAssertEqual(text, "Vamos pensar numa meta com cuidado.")

        let refusedEmpty = await service(422, "{}").makePlan(dream: "x", area: .healthAndBody, horizon: .ninetyDays)
        guard case .refused(let fallbackText) = refusedEmpty else { return XCTFail("esperava recusa") }
        XCTAssertEqual(fallbackText, PlanTemplates.defaultRefusal.ptBR)

        let paid = await service(402).makeBoards(goals: DemoContent.snapshot(language: .ptBR).goals, focus: nil, quantity: 3,
                                                 catalog: DemoContent.subthemeCatalog, today: today, seed: 1)
        guard case .needsSubscription = paid else { return XCTFail("esperava assinatura") }

        let limit = await service(429).makePlan(dream: "Juntar reserva", area: .finances, horizon: .year)
        guard case .tryTomorrow(let plan) = limit else { return XCTFail("esperava tente amanhã") }
        XCTAssertTrue(plan.isValid)

        for status in [400, 401, 500, 502] {
            let outcome = await service(status).makePlan(dream: "Juntar reserva", area: .finances, horizon: .year)
            guard case .planB(_, let reason) = outcome else { return XCTFail("\(status): esperava plano B") }
            XCTAssertEqual(reason.action, .planB)
        }

        let noServer = await AIService(client: nil, hasConsent: true, context: ctx)
            .makePlan(dream: "x", area: .finances, horizon: .year)
        guard case .planB(_, let reason) = noServer else { return XCTFail("esperava plano B") }
        XCTAssertEqual(reason, .notConfigured)
    }

    func testClienteFalsoDevolveOsExemplos() async {
        let service = AIService(client: FakeAIClient(), hasConsent: true, context: ctx)
        let plan = await service.makePlan(dream: "quero emagrecer", area: .healthAndBody, horizon: .ninetyDays)
        XCTAssertTrue(plan.usedAI)
        XCTAssertTrue(plan.value!.isValid)

        let snapshot = DemoContent.snapshot(language: .ptBR)
        let boards = await service.makeBoards(goals: snapshot.goals, focus: .finances, quantity: 3,
                                              catalog: DemoContent.subthemeCatalog, today: today, seed: 7)
        XCTAssertTrue(boards.usedAI)
        let made = boards.value!
        XCTAssertEqual(made.map(\.layout), [.six, .four, .nine])
        XCTAssertEqual(made.map(\.title), ["Energia para brincar", "Calma e rotina", "Meu ano"])
        XCTAssertEqual(Set(made.flatMap(\.photos).map(\.id)).count, made.flatMap(\.photos).count, "sem foto repetida")
        // As fotos saem dos subtemas pedidos.
        let first = Set(["health_body.movement", "family.play"].flatMap { DemoContent.subthemeCatalog.photosBySubtheme[$0]! })
        XCTAssertTrue(made[0].photos.allSatisfy { first.contains($0.id) })

        let review = await service.review(goal: snapshot.goals[1],
                                          answers: .init(wentWell: "a", gotStuck: "b", change: "c"), today: today)
        XCTAssertEqual(review.value??.adjustments.count, 1)

        let failing = AIService(client: FakeAIClient(failure: .server(500)), hasConsent: true, context: ctx)
        let fallbackReview = await failing.review(goal: snapshot.goals[1], answers: .init(wentWell: "", gotStuck: "", change: ""),
                                                  today: today)
        guard case .planB(let nothing, _) = fallbackReview else { return XCTFail("esperava plano B") }
        XCTAssertNil(nothing, "sem IA, a revisão não inventa sugestão")
    }
}

final class PlanBTests: XCTestCase {
    func testPlanoPorModeloSegueOFormatoDoContrato() {
        for area in LifeArea.allCases {
            for language in AILanguage.allCases {
                for horizon in AIHorizon.allCases {
                    let plan = PlanTemplates.plan(dream: "  Meu sonho  ", area: area, horizon: horizon, language: language)
                    XCTAssertTrue(plan.isValid, "\(area) \(language) \(horizon)")
                    XCTAssertEqual(plan.goal.text, "Meu sonho")
                    XCTAssertEqual(plan.goal.days, horizon.days)
                }
            }
        }
        let long = PlanTemplates.plan(dream: String(repeating: "a", count: 300), area: .finances, horizon: .year, language: .ptBR)
        XCTAssertEqual(long.goal.text.count, 120)
    }

    func testBibliotecaDeAfirmacoes() {
        // Palavras inteiras (e começo de palavra): "coração" não é "oração".
        let banned = ["deus", "god", "jesus", "senhor", "lord", "amém", "amen", "oração", "prayer", "bíblia", "bible",
                      "igreja", "church", "abençoad", "blessed", "divin", "garantid", "guarantee"]
        func hasBanned(_ text: String) -> Bool {
            let words = text.lowercased().split { !$0.isLetter }.map(String.init)
            return words.contains { w in banned.contains { w.hasPrefix($0) } }
        }
        // Controles: acha quando existe e não confunde "coração".
        XCTAssertTrue(hasBanned("Obrigado, Deus."))
        XCTAssertFalse(hasBanned("Meu coração tem espaço."))
        var all: [String] = []
        for area in LifeArea.allCases {
            let items = AffirmationLibrary.affirmations(for: area)
            XCTAssertEqual(items.count, 5, "\(area)")
            for item in items {
                for text in [item.ptBR, item.en] {
                    XCTAssertFalse(text.isEmpty)
                    XCTAssertFalse(hasBanned(text), "palavra proibida: \(text)")
                    all.append(text)
                }
            }
        }
        XCTAssertEqual(Set(all).count, all.count, "sem afirmação repetida")
        XCTAssertTrue(AffirmationLibrary.isProvisional)
    }

    func testMetaSaiDoPlano() {
        let today = day(2026, 12, 11)
        let goal = PlanMapper.goal(from: AISamples.plan(.ptBR), area: .healthAndBody, dreamID: fixedID(3), today: today,
                                   priorityRank: 1, id: fixedID(9))
        XCTAssertEqual(goal.id, fixedID(9))
        XCTAssertEqual(goal.targetDate, today.adding(days: 90))
        XCTAssertEqual(goal.plan.recurringActions.map(\.frequency), [.weekly, .daily])
        XCTAssertEqual(goal.plan.recurringActions.first?.timesPerPeriod, 3)
        XCTAssertEqual(goal.plan.oneTimeActions.first?.date, today.adding(days: 14))
        XCTAssertEqual(goal.plan.milestones.map(\.date), [today.adding(days: 30), today.adding(days: 60)])
        XCTAssertEqual(goal.progress, 0, "a tarefa ainda não foi feita")
    }

    func testMuraisDoPlanoB() {
        let snapshot = DemoContent.snapshot(language: .en)
        let boards = BoardsMapper.planB(goals: snapshot.goals, focus: .finances, quantity: 3,
                                        catalog: DemoContent.subthemeCatalog, today: DemoContent.today, seed: 3, language: .en)
        XCTAssertEqual(boards.map(\.layout), [.six, .four, .nine])
        XCTAssertEqual(boards.first?.title?.contains("December"), true, "1º mural: o mês (murais.json)")
        XCTAssertTrue(boards.allSatisfy { $0.affirmation != nil })
        XCTAssertEqual(BoardsMapper.planB(goals: [], focus: nil, quantity: 1, catalog: DemoContent.subthemeCatalog,
                                          today: DemoContent.today, seed: 3, language: .ptBR).count, 1,
                       "sem metas, ainda sai um mural")
    }
}

final class SnapshotAndDemoTests: XCTestCase {
    func testPacoteSalvoIdaEVolta() {
        let snapshot = DemoContent.snapshot(language: .ptBR)
        XCTAssertEqual(AppSnapshot.decode(snapshot.encoded()), .loaded(snapshot))
        XCTAssertEqual(AppSnapshot.decode(Data()), .empty)
        XCTAssertEqual(AppSnapshot.decode(Data("não é json".utf8)), .unreadable)
        XCTAssertEqual(AppSnapshot.decode(Data(#"{"schemaVersion": 99}"#.utf8)), .newerVersion)
        // Dado antigo, sem marcos nem ajustes novos.
        let old = #"{"goals":[{"id":"00000000-0000-0000-0000-000000000001","area":"finances","text":"x","priorityRank":1,"plan":{"oneTimeActions":[],"recurringActions":[]}}]}"#
        guard case .loaded(let loaded) = AppSnapshot.decode(Data(old.utf8)) else { return XCTFail("não leu dado antigo") }
        XCTAssertEqual(loaded.goals.first?.plan.milestones, [])
        XCTAssertFalse(loaded.settings.aiConsent, "sem consentimento salvo, a IA fica desligada")
        XCTAssertFalse(loaded.settings.iCloudSync)
    }

    func testDemoIgualAoEsboco() {
        for language in AILanguage.allCases {
            let s = DemoContent.snapshot(language: language)
            XCTAssertEqual(s.goals.count, 3)
            XCTAssertEqual(s.focus.focus(on: DemoContent.today), .finances)
            let resolution = DailyBoardEngine.resolve(on: DemoContent.today, pool: s.boards, goals: s.goals, log: s.log)
            XCTAssertEqual(resolution.result.board?.id, DemoContent.boardIDs[0], "Hoje mostra o mural do esboço")
            let saving = s.goals[0].plan.recurringActions[0]
            XCTAssertEqual(saving.accumulated, 3500)
            XCTAssertEqual(saving.isDone(inPeriodOf: DemoContent.today), false)
            let training = s.goals[1].plan.recurringActions[0]
            XCTAssertEqual(training.count(inPeriodOf: DemoContent.today), 2)
            XCTAssertTrue(s.boards.allSatisfy { b in b.photos.allSatisfy { DemoContent.gradientKey(of: $0.id) != nil } })
            XCTAssertEqual(s.boards.map(\.photos.count), [6, 4, 9, 6])
        }
        XCTAssertEqual(DemoContent.gradientKey(of: "sea-3"), "sea")
        XCTAssertNil(DemoContent.gradientKey(of: "health_body-3"))
        // Cada subtema tem fotos demo.
        XCTAssertTrue(ImageSubthemes.all.allSatisfy { DemoContent.subthemeCatalog.photosBySubtheme[$0.id]?.count == 4 })
    }

    func testVisualizacaoDemoNosTresTempos() {
        for length in VisualizationLength.allCases {
            for language in ["pt-BR", "en"] {
                let plan = VisualizationAssembler.assemble(
                    VisualizationRequest(topic: .area(.finances), length: length, moment: .morning, language: language,
                                         day: DemoContent.today),
                    catalog: DemoContent.blockCatalog)
                XCTAssertFalse(plan.blocks.isEmpty)
                XCTAssertTrue(plan.blocks.contains { $0.kind == .mentalContrast }, "a linha do obstáculo aparece")
                XCTAssertLessThanOrEqual(abs(plan.totalSeconds - length.seconds), length.seconds / 10, "\(length) \(language)")
            }
        }
    }
}

extension Result {
    var failureValue: Failure? {
        if case .failure(let f) = self { return f }
        return nil
    }
}
