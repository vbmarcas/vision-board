import XCTest
import LumeaCore
@testable import Lumea

/// Item 18: o retrato do dia passa do app para o widget pelo App Group.
final class SharedStoreTests: XCTestCase {
    func testRetratoVaiEVoltaPeloAppGroup() throws {
        XCTAssertEqual(SharedStore.groupID, "group.com.vbmarcas.lumea", "o identificador vem do .xcconfig")
        guard let url = SharedStore.containerURL else {
            // Sem assinatura (simulador do GitHub), o sistema pode não dar a pasta do grupo.
            throw XCTSkip("APP GROUP: containerURL nil para \(SharedStore.groupID ?? "-") (sem assinatura)")
        }
        print("APP GROUP: pasta \(url.path)")
        let snapshot = DemoContent.snapshot(language: .ptBR, onboardingDone: true)
        XCTAssertTrue(SharedStore.write(snapshot), "gravou no App Group")
        let back = try XCTUnwrap(SharedStore.read(), "o widget lê o mesmo arquivo")
        XCTAssertEqual(WidgetDay.make(snapshot: back, today: DemoContent.today),
                       WidgetDay.make(snapshot: snapshot, today: DemoContent.today))
    }
}
