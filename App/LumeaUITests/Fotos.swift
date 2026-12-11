import XCTest

/// Idiomas das fotos: cada um vira argumentos de abertura do app.
struct Idioma {
    let codigo: String
    let argumentos: [String]

    static let ptBR = Idioma(codigo: "pt-BR", argumentos: ["-AppleLanguages", "(pt-BR)", "-AppleLocale", "pt_BR"])
    static let en = Idioma(codigo: "en", argumentos: ["-AppleLanguages", "(en)", "-AppleLocale", "en_US"])
    static let todos = [ptBR, en]
}

/// Salva a foto da tela como `NN-nome-idioma-aparelho.png`.
/// A pasta vem de TELAS_DIR (o workflow passa TEST_RUNNER_TELAS_DIR). Sem a pasta,
/// a foto fica só como anexo do resultado do teste.
enum Fotos {
    static func salvar(_ app: XCUIApplication, numero: String, nome: String, idioma: String, em teste: XCTestCase) {
        let png = XCUIScreen.main.screenshot().pngRepresentation
        let arquivo = "\(numero)-\(nome)-\(idioma)-\(aparelho).png"

        let anexo = XCTAttachment(data: png, uniformTypeIdentifier: "public.png")
        anexo.name = arquivo
        anexo.lifetime = .keepAlways
        teste.add(anexo)

        guard let pasta = ProcessInfo.processInfo.environment["TELAS_DIR"], !pasta.isEmpty else { return }
        let url = URL(fileURLWithPath: pasta).appendingPathComponent(arquivo)
        try? FileManager.default.createDirectory(atPath: pasta, withIntermediateDirectories: true)
        do {
            try png.write(to: url)
        } catch {
            XCTFail("Não salvou \(arquivo): \(error)")
        }
    }

    /// Nome curto do simulador: "iphone-16", "iphone-se-3rd-generation".
    static var aparelho: String {
        let nome = ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] ?? "iphone"
        let permitido = Set("abcdefghijklmnopqrstuvwxyz0123456789")
        var saida = ""
        for c in nome.lowercased() {
            if permitido.contains(c) {
                saida.append(c)
            } else if saida.last != "-" {
                saida.append("-")
            }
        }
        return saida.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }
}
