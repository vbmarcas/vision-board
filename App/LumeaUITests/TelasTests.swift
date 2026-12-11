import XCTest

/// Abre cada tela com dados de demonstração e salva uma foto por idioma.
final class TelasTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    func test00AppMinimo() {
        for idioma in Idioma.todos {
            let app = XCUIApplication()
            app.launchArguments = idioma.argumentos
            app.launch()
            XCTAssertTrue(app.staticTexts["app.nome"].waitForExistence(timeout: 15))
            Fotos.salvar(app, numero: "00", nome: "app-minimo", idioma: idioma.codigo, em: self)
            app.terminate()
        }
    }
}
