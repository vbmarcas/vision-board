import XCTest

/// Abre cada tela da rodada 3 com os dados de demonstração (`-demo -tela <id>`, sem tocar a tela)
/// e salva uma foto por idioma: `NN-nome-idioma-aparelho.png`.
/// A lista repete `DemoScreen` do app (o teste não importa o código do app).
final class TelasTests: XCTestCase {
    static let telas = [
        "01-boas-vindas", "02-areas", "onb-02b-fe", "03-sonho", "onb-04-hoje", "onb-05-respiro", "onb-06-ja-tentou",
        "onb-06b-por-que-nao-deu", "onb-07-seu-plano", "onb-08-compromisso", "onb-09-fotos", "onb-09b-seu-album",
        "onb-10-montando", "onb-11-demonstracao", "onb-12-resultado", "onb-14-parabens",
        "onb-15-a-seguir", "07-acesso-fotos", "08-lembrete", "09-assinatura", "09-assinatura-sem-lembretes", "10-murais", "11-mural-aberto", "12-metas", "12-metas-fim",
        "13-meta", "14-folha-gerar-murais", "15-murais-fim", "16-guia-bloqueio", "16-guia-atalho", "17-ouvir", "18-player",
        "19-voce", "20-widgets", "20-widgets-escondidos", "21-tela-de-bloqueio", "21-widgets-bloqueio",
        "21-widgets-bloqueio-escondidos", "22-meta-nova-plano", "23-revisao", "24-revisao-ajustes", "25-revisao-fim",
        "26-suas-fotos-conferencia", "27-guia-fotos", "28-creditos", "29-suas-fotos", "11-mural-aberto-sem-acesso",
        "31-albuns", "32-importando", "33-album-ligado", "34-conferencia-lote",
        "35-passo-1", "35-passo-2", "35-passo-3",
    ]

    /// Rodada 6 (uma execução de Mac, ~15 minutos no mês): só as telas que mudaram, em PT-BR nos dois aparelhos.
    static let rodada6 = [
        "07-acesso-fotos", "08-lembrete", "10-murais", "12-metas", "19-voce", "20-widgets",
        "21-tela-de-bloqueio", "21-widgets-bloqueio", "29-suas-fotos", "31-albuns", "32-importando", "33-album-ligado", "34-conferencia-lote",
        "35-passo-1", "35-passo-2", "35-passo-3",
    ]

    /// Rodada 7b: o onboarding novo inteiro (decisão 49), com as duas telas de permissão do passo 16.
    static let rodada7b = [
        "01-boas-vindas", "02-areas", "onb-02b-fe", "03-sonho", "onb-04-hoje", "onb-05-respiro", "onb-06-ja-tentou",
        "onb-06b-por-que-nao-deu", "onb-07-seu-plano", "onb-08-compromisso", "onb-09-fotos", "onb-09b-seu-album",
        "onb-10-montando", "onb-11-demonstracao", "onb-12-resultado", "09-assinatura",
        "onb-14-parabens", "onb-15-a-seguir", "08-lembrete", "07-acesso-fotos",
    ]

    /// As telas do álbum também em EN, só no iPhone grande.
    static let rodada6EmIngles = ["31-albuns", "32-importando", "33-album-ligado", "34-conferencia-lote"]

    /// Rodada 5b: as telas da 4e com texto novo também em EN (o resto só em PT-BR, para poupar minutos de Mac).
    static let telasTambemEmIngles: Set<String> = [
        "09-assinatura-sem-lembretes", "11-mural-aberto-sem-acesso", "16-guia-bloqueio", "16-guia-atalho", "19-voce",
        "26-suas-fotos-conferencia", "28-creditos",
    ]

    /// O mural do dia de cada uma das 10 áreas: só no iPhone grande e em EN (decisão 45, rodada 5b).
    static let muraisDasAreas = ["health_body", "finances", "career", "love", "family", "spirituality", "home",
                                 "travel", "personal_growth", "leisure"].map { "30-mural-\($0)" }

    /// Rodada 9 (decisão 55): a conta, a assinatura, os lembretes, a privacidade, a ajuda e as fotos do início.
    static let rodada9 = [
        "onb-09-fotos", "onb-15-a-seguir", "09-assinatura", "19-voce", "36-conta", "36-conta-ligada", "37-apagar-conta",
        "37-conta-apagada", "38-ja-tenho-conta", "39-assinatura-em-voce", "40-lembretes", "41-privacidade", "42-ajuda",
        "43-ferramentas-de-teste",
    ]

    override func setUp() {
        continueAfterFailure = true
    }

    func testFotosDasTelas() {
        var naoAbriram: [String] = []
        let grande = !Fotos.aparelho.contains("-se")
        // Rodada 9: a fila curta são as telas novas, em PT-BR nos dois aparelhos e em EN só no grande.
        // A lista inteira (`telas`, `rodada7b`, `telasTambemEmIngles`, `muraisDasAreas`) fica para quando houver minutos de Mac.
        var fila: [(String, Idioma)] = Self.rodada9.map { ($0, Idioma.ptBR) }
        if grande { fila += Self.rodada9.map { ($0, Idioma.en) } }
        for (tela, idioma) in fila {
            do {
                let app = XCUIApplication()
                app.launchArguments = ["-demo", "-tela", tela] + idioma.argumentos
                app.launch()
                let marca = app.descendants(matching: .any)["tela.\(tela)"]
                if !marca.waitForExistence(timeout: 12) {
                    naoAbriram.append("\(tela) \(idioma.codigo)")
                }
                // Folhas e fontes terminam de aparecer.
                Thread.sleep(forTimeInterval: tela.hasPrefix("14") ? 1.6 : 0.8)
                XCTAssertEqual(app.state, .runningForeground, "\(tela) \(idioma.codigo): o app fechou")
                let partes = tela.split(separator: "-", maxSplits: 1).map(String.init)
                Fotos.salvar(app, numero: partes[0], nome: partes[1], idioma: idioma.codigo, em: self)
                app.terminate()
            }
        }
        XCTAssertTrue(naoAbriram.isEmpty, "Telas sem a marca de abertura: \(naoAbriram)")
    }
}
