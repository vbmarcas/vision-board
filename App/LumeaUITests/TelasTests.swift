import XCTest

/// Abre cada tela da rodada 3 com os dados de demonstração (`-demo -tela <id>`, sem tocar a tela)
/// e salva uma foto por idioma: `NN-nome-idioma-aparelho.png`.
/// A lista repete `DemoScreen` do app (o teste não importa o código do app).
final class TelasTests: XCTestCase {
    static let telas = [
        "01-boas-vindas", "02-areas", "03-sonho", "04-plano", "05-primeiro-mural", "06-afirmacao",
        "07-acesso-fotos", "08-lembrete", "09-assinatura", "09-assinatura-sem-lembretes", "10-murais", "11-mural-aberto", "12-metas", "12-metas-fim",
        "13-meta", "14-folha-gerar-murais", "15-murais-fim", "16-guia-bloqueio", "16-guia-atalho", "17-ouvir", "18-player",
        "19-voce", "20-widgets", "20-widgets-escondidos", "21-tela-de-bloqueio", "21-widgets-bloqueio",
        "21-widgets-bloqueio-escondidos", "22-meta-nova-plano", "23-revisao", "24-revisao-ajustes", "25-revisao-fim",
        "26-suas-fotos-conferencia", "27-guia-fotos", "28-creditos", "29-suas-fotos", "11-mural-aberto-sem-acesso",
    ]

    /// Rodada 5b: as telas da 4e com texto novo também em EN (o resto só em PT-BR, para poupar minutos de Mac).
    static let telasTambemEmIngles: Set<String> = [
        "09-assinatura-sem-lembretes", "11-mural-aberto-sem-acesso", "16-guia-bloqueio", "16-guia-atalho", "19-voce",
        "26-suas-fotos-conferencia", "28-creditos",
    ]

    /// O mural do dia de cada uma das 10 áreas: só no iPhone grande e em EN (decisão 45, rodada 5b).
    static let muraisDasAreas = ["health_body", "finances", "career", "love", "family", "spirituality", "home",
                                 "travel", "personal_growth", "leisure"].map { "30-mural-\($0)" }

    override func setUp() {
        continueAfterFailure = true
    }

    func testFotosDasTelas() {
        var naoAbriram: [String] = []
        let grande = !Fotos.aparelho.contains("-se")
        var fila: [(String, Idioma)] = Self.telas.map { ($0, Idioma.ptBR) }
        fila += Self.telas.filter(Self.telasTambemEmIngles.contains).map { ($0, Idioma.en) }
        if grande { fila += Self.muraisDasAreas.map { ($0, Idioma.en) } }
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
