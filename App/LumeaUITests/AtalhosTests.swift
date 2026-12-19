import XCTest

/// Rodada 5b (item 38): os nomes do app Atalhos, da Apple, como o simulador mostra em PT-BR e em EN, para
/// conferir os [conferir] do Redator (docs/copy/TEXTOS_4E.md, seção 7). Abre o Atalhos, segue o caminho do
/// passo a passo e guarda uma foto e a árvore da tela (com os nomes dos botões) em cada passo.
///
/// Nada aqui reprova a execução: o Atalhos é do sistema e pode faltar ou mudar no simulador; aí ficam só as
/// fotos que deu para tirar. Só no iPhone grande, para poupar minutos de Mac.
final class AtalhosTests: XCTestCase {
    func testNomesDoAppAtalhos() throws {
        // Rodada 6: pulado para poupar o minuto de Mac; os nomes já foram vistos na 5b (relato da 5b).
        try XCTSkipIf(true, "Rodada 6: sem a sonda do Atalhos (uma execução de Mac só)")
        guard !Fotos.aparelho.contains("-se") else { return }
        let options = XCTExpectedFailure.Options()
        options.isStrict = false
        XCTExpectFailure("O Atalhos é do sistema: só fotos, sem reprovar", options: options) {
            for idioma in Idioma.todos { percorrer(idioma) }
        }
    }

    private func percorrer(_ idioma: Idioma) {
        let app = XCUIApplication(bundleIdentifier: "com.apple.shortcuts")
        app.launchArguments = idioma.argumentos
        app.launch()
        defer { app.terminate() }
        guard app.wait(for: .runningForeground, timeout: 12) else { return }
        Thread.sleep(forTimeInterval: 2)
        dispensarAvisos(app)
        guardar(app, "1-inicio", idioma)

        // Passo 1: Automação e depois "Nova automação" (ou +).
        guard tocar(app.tabBars.buttons, ["Automation", "Automação"]) else { return }
        Thread.sleep(forTimeInterval: 1.2)
        dispensarAvisos(app)
        guardar(app, "2-automacao", idioma)
        let nova = tocar(app.buttons, ["New Automation", "Nova Automação", "Nova automação", "Create Personal Automation",
                                       "Criar Automação Pessoal"])
        if !nova { _ = tocar(app.navigationBars.buttons, ["Add", "Adicionar", "plus"]) }
        Thread.sleep(forTimeInterval: 1.2)
        guardar(app, "3-gatilhos", idioma)

        // Passo 2: "Hora do Dia" e o modo de executar.
        guard tocarContendo(app, ["Time of Day", "Hora do Dia", "Horário do Dia", "Hora do dia"]) else { return }
        Thread.sleep(forTimeInterval: 1.2)
        guardar(app, "4-hora-do-dia", idioma)
        guard tocar(app.buttons, ["Next", "Seguinte", "Avançar"]) else { return }
        Thread.sleep(forTimeInterval: 1.2)
        guardar(app, "5-nova-automacao", idioma)

        // Passo 4: a ação do papel de parede, pela busca de ações.
        _ = tocarContendo(app, ["New Blank Automation", "Nova Automação em Branco", "Nova automação em branco"])
        Thread.sleep(forTimeInterval: 1.2)
        _ = tocarContendo(app, ["Add Action", "Adicionar Ação", "Adicionar ação"])
        Thread.sleep(forTimeInterval: 1.5)
        let busca = app.searchFields.firstMatch
        if busca.waitForExistence(timeout: 3) {
            busca.tap()
            busca.typeText(idioma.codigo == "en" ? "Wallpaper" : "Papel de Parede")
            Thread.sleep(forTimeInterval: 1.5)
        }
        guardar(app, "6-acao-papel-de-parede", idioma)
    }

    /// A foto e a árvore da tela (os nomes exatos dos botões, com maiúsculas) do passo.
    private func guardar(_ app: XCUIApplication, _ passo: String, _ idioma: Idioma) {
        Fotos.salvar(app, numero: "40", nome: "atalhos-\(passo)", idioma: idioma.codigo, em: self)
        guard let pasta = ProcessInfo.processInfo.environment["TELAS_DIR"], !pasta.isEmpty else { return }
        let arquivo = URL(fileURLWithPath: pasta)
            .appendingPathComponent("40-atalhos-\(passo)-\(idioma.codigo)-\(Fotos.aparelho).txt")
        try? app.debugDescription.write(to: arquivo, atomically: true, encoding: .utf8)
    }

    private func tocar(_ query: XCUIElementQuery, _ nomes: [String]) -> Bool {
        let alvo = query.matching(NSPredicate(format: "label IN %@ OR identifier IN %@", nomes, nomes)).firstMatch
        guard alvo.waitForExistence(timeout: 3), alvo.isHittable else { return false }
        alvo.tap()
        return true
    }

    private func tocarContendo(_ app: XCUIApplication, _ nomes: [String]) -> Bool {
        let filtro = NSCompoundPredicate(orPredicateWithSubpredicates: nomes.map { NSPredicate(format: "label CONTAINS %@", $0) })
        let alvo = app.descendants(matching: .any).matching(filtro).firstMatch
        guard alvo.waitForExistence(timeout: 3), alvo.isHittable else { return false }
        alvo.tap()
        return true
    }

    /// Telas de boas-vindas ou avisos do próprio sistema na 1ª abertura.
    private func dispensarAvisos(_ app: XCUIApplication) {
        for _ in 0..<3 {
            guard tocar(app.buttons, ["Continue", "Continuar", "Not Now", "Agora Não", "Agora não", "OK", "Dismiss"]) else { return }
            Thread.sleep(forTimeInterval: 0.8)
        }
    }
}
