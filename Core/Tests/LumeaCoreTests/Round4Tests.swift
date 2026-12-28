import XCTest
@testable import LumeaCore

/// Rodada 4: apelido da meta (item 14, decisão 34) e App Attest (item 20).
final class GoalNicknameTests: XCTestCase {
    func testLimpezaDoApelido() {
        XCTAssertEqual(GoalNickname.clean("Japão"), "Japão")
        XCTAssertEqual(GoalNickname.clean("  Corpo  "), "Corpo")
        XCTAssertEqual(GoalNickname.clean("\"Reserva.\""), "Reserva", "aspas e ponto nas pontas saem")
        XCTAssertEqual(GoalNickname.clean("Casa   nova"), "Casa nova", "espaços extras viram um")
        XCTAssertEqual(GoalNickname.clean("Corpo forte e leve"), "Corpo forte", "mais de 2 palavras: as 2 primeiras")
        XCTAssertEqual(GoalNickname.clean("Independência financeira"), "Independência",
                       "2 palavras passam de 16: fica a 1ª, sem cortar palavra no meio")
        XCTAssertNil(GoalNickname.clean("Extraordinariamente"), "1 palavra com mais de 16: vale o nome da área")
        XCTAssertNil(GoalNickname.clean("   "))
        XCTAssertNil(GoalNickname.clean("..."))
        XCTAssertNil(GoalNickname.clean(nil))
        XCTAssertEqual(GoalNickname.clean("Dezesseis letras"), "Dezesseis letras", "16 caracteres cabem")
        XCTAssertEqual(GoalNickname.clean("Dezesseis letrass"), "Dezesseis", "17 não cabem")
    }

    func testNomeCurtoDeCadaAreaCabeNaRegra() {
        for area in LifeArea.allCases {
            for language in AILanguage.allCases {
                let name = language.pick(area.shortName)
                XCTAssertTrue(GoalNickname.isValid(name), "\(area) \(language): \(name)")
            }
        }
    }

    func testMetaSemApelidoUsaONomeCurtoDaArea() throws {
        let old = #"{"id":"00000000-0000-0000-0000-000000000001","area":"health_body","text":"Correr","priorityRank":1,"#
            + #""plan":{"oneTimeActions":[],"recurringActions":[]}}"#
        let goal = try JSONDecoder().decode(Goal.self, from: Data(old.utf8))
        XCTAssertNil(goal.nickname, "dado antigo, sem apelido, continua abrindo")
        XCTAssertEqual(goal.shortName(.ptBR), "Corpo")
        XCTAssertEqual(goal.shortName(.en), "Body")

        var named = goal
        named.nickname = "Maratona"
        let again = try JSONDecoder().decode(Goal.self, from: JSONEncoder().encode(named))
        XCTAssertEqual(again.shortName(.ptBR), "Maratona", "o apelido é guardado e lido de volta")
    }

    func testCriarMetaLimpaOApelido() {
        let goal = Goal(area: .finances, text: "Juntar", priorityRank: 1, nickname: "  Reserva de emergência já ")
        XCTAssertEqual(goal.nickname, "Reserva de")
        XCTAssertNil(Goal(area: .finances, text: "Juntar", priorityRank: 1, nickname: "").nickname)
    }

    func testApelidoDaIAEntraNaMeta() throws {
        let json = """
        { "meta": { "texto": "Perder 6 kg com saúde até março", "apelido": "Corpo", "numero": 6, "unidade": "kg", "prazoDias": 90 },
          "habitos": [ { "titulo": "Caminhar", "frequencia": "semanal", "vezesPorPeriodo": 3, "valor": null, "unidade": null },
                       { "titulo": "Água", "frequencia": "diaria", "vezesPorPeriodo": 1, "valor": null, "unidade": null } ],
          "tarefas": [ { "titulo": "Consulta", "prazoDias": 14 } ],
          "marcos": [ { "titulo": "2 kg", "aposDias": 30 }, { "titulo": "4 kg", "aposDias": 60 } ],
          "afirmacoes": [ "a", "b", "c" ] }
        """
        var response = try JSONDecoder().decode(AIPlanResponse.self, from: Data(json.utf8))
        XCTAssertTrue(response.isValid)
        XCTAssertEqual(response.goal.nickname, "Corpo")
        let today = DayKey(year: 2026, month: 12, day: 11)!
        XCTAssertEqual(PlanMapper.goal(from: response, area: .healthAndBody, dreamID: nil, today: today, priorityRank: 1).nickname,
                       "Corpo")

        response.goal.nickname = "Um corpo forte, leve e saudável"
        XCTAssertTrue(response.isValid, "apelido fora da regra não derruba a resposta")
        XCTAssertEqual(PlanMapper.goal(from: response, area: .healthAndBody, dreamID: nil, today: today, priorityRank: 1).nickname,
                       "Um corpo")

        response.goal.nickname = nil
        let goal = PlanMapper.goal(from: response, area: .healthAndBody, dreamID: nil, today: today, priorityRank: 1)
        XCTAssertNil(goal.nickname, "sem apelido: a tela usa o nome curto da área")
        XCTAssertEqual(goal.shortName(.ptBR), "Corpo")
    }

    func testPlanoBUsaONomeCurtoDaArea() {
        let pt = PlanTemplates.plan(dream: "Viajar para o Japão", area: .finances, horizon: .year, language: .ptBR)
        let en = PlanTemplates.plan(dream: "Travel to Japan", area: .finances, horizon: .year, language: .en)
        XCTAssertEqual(pt.goal.nickname, "Finanças")
        XCTAssertEqual(en.goal.nickname, "Money")
    }

    func testExemploDoContratoTemApelido() {
        XCTAssertEqual(AISamples.plan(.ptBR).goal.nickname, "Corpo")
        XCTAssertEqual(AISamples.plan(.en).goal.nickname, "Body")
    }

    func testMetasDaDemonstracaoTemApelido() {
        let goals = DemoContent.snapshot(language: .ptBR, onboardingDone: true).goals
        XCTAssertEqual(goals.first { $0.id == DemoContent.japanGoalID }?.shortName(.ptBR), "Japão")
        XCTAssertEqual(goals.first { $0.id == DemoContent.trainGoalID }?.shortName(.ptBR), "Corpo")
        XCTAssertEqual(DemoContent.snapshot(language: .en, onboardingDone: true).goals
            .first { $0.id == DemoContent.japanGoalID }?.shortName(.en), "Japan")
    }
}

/// Assina de mentira: devolve um cabeçalho fixo e guarda o que recebeu.
actor SpySigner: AIRequestSigner {
    let value: String?
    private(set) var signed: [(installationID: String, path: String, body: Data)] = []
    private(set) var statuses: [Int] = []

    init(value: String?) { self.value = value }

    func header(installationID: String, path: String, body: Data) async -> String? {
        signed.append((installationID, path, body))
        return value
    }

    func record(status: Int) async { statuses.append(status) }
}

final class AppAttestTests: XCTestCase {
    let id = "1E1F2A3B-0000-4000-8000-00000000ABCD"

    func testDadosAssinadosByteAByte() {
        XCTAssertEqual(String(decoding: AppAttestFormat.attestationClientData(installationID: id), as: UTF8.self),
                       "lumea-atestado:\(id)")
        let body = Data([0x7B, 0x7D, 0x00, 0xFF])
        let data = AppAttestFormat.assertionClientData(installationID: id, path: "/v1/plano", body: body)
        XCTAssertEqual(data, Data("\(id)\n/v1/plano\n".utf8) + body, "texto, quebra de linha, caminho, quebra e o corpo cru")
    }

    func testFormatoDoCabecalho() {
        let assertion = Data([1, 2, 3])
        let attestation = Data([250, 251])
        XCTAssertEqual(AppAttestFormat.header(keyID: "a2V5", assertion: assertion, attestation: nil), "v1.a2V5.AQID")
        XCTAssertEqual(AppAttestFormat.header(keyID: "a2V5", assertion: assertion, attestation: attestation), "v1.a2V5.AQID.+vs=")
        let parts = AppAttestFormat.header(keyID: "a2V5+/=", assertion: assertion, attestation: attestation).split(separator: ".")
        XCTAssertEqual(parts.count, 4, "base64 não tem ponto: o servidor separa em 4 partes")
    }

    func testQuandoRefazerAChave() {
        var state = AppAttestState()
        XCTAssertEqual(state.nextStep, .createKeyAndAttest)

        state = AppAttestState(keyID: "k1", attestation: Data([1]))
        XCTAssertEqual(state.nextStep, .sendAttestation)
        XCTAssertEqual(state.recording(status: 200), AppAttestState(keyID: "k1", attestation: nil, accepted: true))
        XCTAssertEqual(state.recording(status: 429).nextStep, .assertOnly, "429 já passou pelo atestado")
        XCTAssertEqual(state.recording(status: 401), AppAttestState(), "401: chave fora, a próxima cria outra")

        let accepted = AppAttestState(keyID: "k1", accepted: true)
        XCTAssertEqual(accepted.nextStep, .assertOnly)
        XCTAssertEqual(accepted.recording(status: 401).nextStep, .createKeyAndAttest)

        XCTAssertEqual(AppAttestState(keyID: "k1").nextStep, .replaceKey,
                       "chave sem atestado guardado e não aceita: a Apple não atesta de novo, refaz")
        XCTAssertEqual(AppAttestState().recording(status: 200), AppAttestState(), "sem chave, nada a aceitar")
    }

    func testClienteMandaOAtestadoComOCaminhoDoPedido() async throws {
        let transport = SpyTransport(body: contractPlanJSON)
        let signer = SpySigner(value: "v1.k.AQID")
        let client = HTTPAIClient(baseString: "https://ia.exemplo.com/api", transport: transport, signer: signer)
        let context = AIRequestContext(installationID: UUID(uuidString: id)!, language: .ptBR)
        _ = await client.plan(AIPlanRequest(dream: "Correr", area: .healthAndBody, horizon: .ninetyDays, language: .ptBR),
                              context: context)
        XCTAssertEqual(transport.calls.first?.headers["X-Lumea-Atestado"], "v1.k.AQID")
        let signed = await signer.signed
        XCTAssertEqual(signed.first?.path, "/api/v1/plano", "o caminho que o servidor lê na URL")
        XCTAssertEqual(signed.first?.installationID, id, "o mesmo texto do cabeçalho X-Lumea-Instalacao")
        XCTAssertEqual(signed.first?.body, transport.calls.first?.body, "assina exatamente o corpo enviado")
        let statuses = await signer.statuses
        XCTAssertEqual(statuses, [200])
    }

    func testSemAssinanteOuSemProvaNaoVaiCabecalho() async {
        let context = AIRequestContext(installationID: UUID(uuidString: id)!, language: .ptBR)
        let request = AIPlanRequest(dream: "Correr", area: .healthAndBody, horizon: .ninetyDays, language: .ptBR)

        let t1 = SpyTransport(body: contractPlanJSON)
        _ = await HTTPAIClient(baseString: "https://ia.exemplo.com", transport: t1).plan(request, context: context)
        XCTAssertNil(t1.calls.first?.headers["X-Lumea-Atestado"], "simulador: sem cabeçalho")

        let t2 = SpyTransport(status: 401, body: "{}")
        let signer = SpySigner(value: nil)
        let result = await HTTPAIClient(baseString: "https://ia.exemplo.com", transport: t2, signer: signer)
            .plan(request, context: context)
        XCTAssertNil(t2.calls.first?.headers["X-Lumea-Atestado"])
        XCTAssertEqual(result, .failure(.invalidAttestation), "401 → plano B, como o contrato manda")
        let statuses = await signer.statuses
        XCTAssertEqual(statuses, [401])
    }

    func testFalhaDeRedeNaoMexeNoEstadoDoAtestado() async {
        let transport = SpyTransport(error: AITransportError.network)
        let signer = SpySigner(value: "v1.k.AQID")
        let context = AIRequestContext(installationID: UUID(uuidString: id)!, language: .ptBR)
        _ = await HTTPAIClient(baseString: "https://ia.exemplo.com", transport: transport, signer: signer)
            .plan(AIPlanRequest(dream: "Correr", area: .healthAndBody, horizon: .ninetyDays, language: .ptBR), context: context)
        let statuses = await signer.statuses
        XCTAssertTrue(statuses.isEmpty, "sem resposta do servidor, nada a registrar")
    }
}

final class WidgetDayTests: XCTestCase {
    func testRetratoDoDiaDaDemonstracao() {
        let snapshot = DemoContent.snapshot(language: .ptBR, onboardingDone: true)
        let day = WidgetDay.make(snapshot: snapshot, today: DemoContent.today)
        XCTAssertEqual(day.board?.id, DemoContent.boardIDs[0], "o mesmo mural que o Hoje registrou")
        XCTAssertEqual(day.affirmation, "Cada passo que eu dou me aproxima do Japão.")
        XCTAssertEqual(day.focusArea, .finances)
        XCTAssertEqual(day.focusGoal?.id, DemoContent.japanGoalID)
        XCTAssertEqual(day.actionsTotal, 4, "com o passo sem data do dia (decisão 56)")
        XCTAssertEqual(day.actionsDone, 1)
    }

    func testOMuralTrocaNoDiaSeguinteSemOApp() throws {
        let snapshot = DemoContent.snapshot(language: .ptBR, onboardingDone: true)
        let tomorrow = WidgetDay.make(snapshot: snapshot, today: DemoContent.today.adding(days: 1))
        XCTAssertNotNil(tomorrow.board)
        let data = try JSONEncoder().encode(snapshot)
        guard case .loaded(let back) = AppSnapshot.decode(data) else { return XCTFail("o widget lê o mesmo arquivo") }
        XCTAssertEqual(WidgetDay.make(snapshot: back, today: DemoContent.today.adding(days: 1)), tomorrow)
    }

    func testSemMetasNemMurais() {
        let day = WidgetDay.make(snapshot: AppSnapshot(), today: DemoContent.today)
        XCTAssertNil(day.board)
        XCTAssertNil(day.focusGoal)
        XCTAssertEqual(day.actionsTotal, 0)
    }
}
