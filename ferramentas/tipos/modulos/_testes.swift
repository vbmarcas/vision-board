// Junto com os testes, em conferir.py: o que o XCTest da Apple tem e o do Windows não.
import XCTest
class XCTAttachment {
    enum Lifetime { case keepAlways, deleteOnSuccess }
    init(string: String) {}
    var name: String?
    var lifetime = Lifetime.deleteOnSuccess
}
extension XCTestCase { func add(_ attachment: XCTAttachment) {} }
