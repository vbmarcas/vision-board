import XCTest

/// Regra do pedido (item 1): o pacote usa só Foundation.
/// O teste lê os arquivos de código e falha se aparecer outro `import`.
/// Ele também prova que a busca acha o `import Foundation`, para não passar sempre.
final class ImportGuardTests: XCTestCase {
    func testPacoteSoImportaFoundation() throws {
        let sources = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()   // LumeaCoreTests
            .deletingLastPathComponent()   // Tests
            .deletingLastPathComponent()   // Core
            .appendingPathComponent("Sources")
            .appendingPathComponent("LumeaCore")
        let files = try FileManager.default.contentsOfDirectory(at: sources, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "swift" }
        XCTAssertFalse(files.isEmpty, "Nenhum arquivo .swift encontrado em \(sources.path)")

        var foundationImports = 0
        for file in files {
            let text = try String(contentsOf: file, encoding: .utf8)
            for line in text.split(whereSeparator: \.isNewline) {
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                guard trimmed.hasPrefix("import ") else { continue }
                if trimmed == "import Foundation" {
                    foundationImports += 1
                } else {
                    XCTFail("\(file.lastPathComponent): import proibido no LumeaCore: \(trimmed)")
                }
            }
        }
        XCTAssertGreaterThan(foundationImports, 0, "A busca não achou nenhum import Foundation: o teste estaria cego.")
    }
}
