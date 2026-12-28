import XCTest
import LumeaCore
@testable import Lumea

/// Rodada 7a, item 54 (antes 6b, item 47): quantas das fotos do pacote o motor acerta, no total e por camada (texto, o que ela
/// ensinou, SigLIP, Vision). O gabarito é a área em que cairia uma foto assim, subida pela pessoa: a do pacote (`PackRetag`),
/// menos nas fotos que ilustram a meta de outra área (`calibracao.cena` do arquivo, feito por ferramentas/siglip/calibrar.py).
/// Mede todas as fotos do pacote: as das 12 áreas (rodada 10) também entraram na calibração.
/// A Vision e o Core ML só rodam no iPhone ou no simulador: este teste roda no Mac.
/// O resultado sai no log ("CLASSIFICADOR: …") e como anexo do teste.
/// Meta da rodada 7a: 85% certas e no máximo 10% sem área (com o `SigLIPImagem.mlpackage` no app).
final class ClassificadorTests: XCTestCase {
    func testAcertosNasFotosDoPacote() throws {
        let items = PhotoLibrary.pack.items
        try XCTSkipIf(items.isEmpty, "o pacote de imagens não está no app")
        let scene = try Self.sceneAreas()
        var right = 0, noArea = 0, failed = 0
        /// Por camada que decidiu: (certas, decididas).
        var byLayer: [PhotoAreaLayer: (right: Int, total: Int)] = [:]
        var misses: [String] = []
        for item in items {
            guard let url = PhotoLibrary.url(for: item.photoID),
                  let image = PhotoLibrary.thumbnail(url: url, maxPixel: 600) else { failed += 1; continue }
            let reading = PhotoClassifier.read(image)
            if reading.failed { failed += 1; continue }
            // Sem exemplos: no pacote não há escolha dela para aprender.
            let result = PhotoClassifier.classify(reading, examples: [])
            guard let area = result.area, let layer = result.layer else {
                noArea += 1
                misses.append("\(item.id) → sem área")
                continue
            }
            let ok = area.rawValue == scene[item.id] ?? item.area
            if ok { right += 1 } else { misses.append("\(item.id) → \(area.rawValue) (\(layer.rawValue))") }
            let old = byLayer[layer] ?? (0, 0)
            byLayer[layer] = (old.right + (ok ? 1 : 0), old.total + 1)
        }
        let total = items.count
        func percent(_ n: Int, _ of: Int) -> String { of == 0 ? "-" : String(format: "%.1f%%", Double(n) * 100 / Double(of)) }
        var lines = ["CLASSIFICADOR: \(right) de \(total) certas (\(percent(right, total))); "
            + "\(total - right - noArea - failed) em outra área; \(noArea) sem área (\(percent(noArea, total))); "
            + "\(failed) falhas; SigLIP no app: \(SigLIPModel.isAvailable ? "sim" : "não")"]
        for layer in PhotoAreaEngine.order {
            let n = byLayer[layer] ?? (0, 0)
            lines.append("  camada \(layer.rawValue): decidiu \(n.total), certas \(n.right) (\(percent(n.right, n.total)))")
        }
        print(lines.joined(separator: "\n"))
        let attachment = XCTAttachment(string: (lines + misses).joined(separator: "\n"))
        attachment.name = "classificador.txt"
        attachment.lifetime = .keepAlways
        add(attachment)
        XCTAssertEqual(failed, 0, "a Vision não rodou")
        XCTAssertGreaterThan(right + (total - right - noArea - failed), total / 2, "a maior parte precisa ganhar uma área")
        if SigLIPModel.isAvailable {
            XCTAssertGreaterThanOrEqual(Double(right) / Double(total), 0.85, "meta da rodada 7a: 85% certas")
            XCTAssertLessThanOrEqual(Double(noArea) / Double(total), 0.10, "meta da rodada 7a: no máximo 10% sem área")
        }
    }

    /// Foto do pacote → a área da cena, quando não é a do pacote.
    private static func sceneAreas() throws -> [String: String] {
        let url = try XCTUnwrap(PhotoClassifier.areaVectorsURL, "areas_siglip.json não está no app")
        let file = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        return try XCTUnwrap((file["calibracao"] as? [String: Any])?["cena"] as? [String: String], "sem o gabarito de cena")
    }
}
