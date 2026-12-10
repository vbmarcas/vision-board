import XCTest
@testable import LumeaCore

final class AppIdentityTests: XCTestCase {
    func testNomeDoAppNumLugarSo() {
        XCTAssertEqual(AppIdentity.name, "Lumea")
    }
}
