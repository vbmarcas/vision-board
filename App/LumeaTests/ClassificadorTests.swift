import XCTest
import LumeaCore
@testable import Lumea

/// Rodada 6b, item 47: quantas das 252 fotos do pacote a sugestão de área (Vision) acerta, com a área do
/// manifest como gabarito. A Vision só roda no iPhone ou no simulador: este teste roda no Mac.
/// O resultado sai no log ("CLASSIFICADOR: …") e como anexo do teste.
final class ClassificadorTests: XCTestCase {
    func testAcertosNasFotosDoPacote() throws {
        let items = PhotoLibrary.pack.items
        try XCTSkipIf(items.isEmpty, "o pacote de imagens não está no app")
        var right = 0, noMatch = 0, failed = 0
        var misses: [String] = []
        for item in items {
            guard let url = PhotoLibrary.url(for: item.photoID),
                  let image = PhotoLibrary.thumbnail(url: url, maxPixel: 600) else { failed += 1; continue }
            switch PhotoClassifier.classify(image) {
            case .area(let area):
                if area.rawValue == item.area { right += 1 } else { misses.append("\(item.id) → \(area.rawValue)") }
            case .noMatch:
                noMatch += 1
                misses.append("\(item.id) → sem área")
            case .failed:
                failed += 1
            }
        }
        let summary = "CLASSIFICADOR: \(right) de \(items.count) certas; \(misses.count - noMatch) em outra área; "
            + "\(noMatch) sem área; \(failed) falhas da Vision"
        print(summary)
        let attachment = XCTAttachment(string: ([summary] + misses).joined(separator: "\n"))
        attachment.name = "classificador.txt"
        attachment.lifetime = .keepAlways
        add(attachment)
        XCTAssertEqual(failed, 0, "a Vision não rodou")
        XCTAssertGreaterThan(right + (misses.count - noMatch), items.count / 2, "a maior parte precisa ganhar uma área")
    }
}
