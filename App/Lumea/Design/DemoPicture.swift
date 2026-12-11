import SwiftUI
import LumeaCore

/// Imagem de demonstração desenhada no próprio código: os gradientes dos esboços.
/// Nunca foto baixada da internet (pedido da rodada 3). Id de foto demo: `<gradiente>-<n>`.
struct DemoPicture: View {
    let key: String

    init(key: String) { self.key = key }

    /// Pelo id da foto ("sea-3"). Id desconhecido usa um gradiente estável pelo próprio id.
    init(photoID: String) {
        if let k = DemoContent.gradientKey(of: photoID) {
            key = k
        } else {
            let keys = DemoContent.gradientKeys
            key = keys[Int(StableHash.fnv1a(photoID) % UInt64(keys.count))]
        }
    }

    var body: some View {
        switch key {
        case "linen":
            EllipticalGradient(stops: [
                .init(color: Color(hex: 0xFFF7EA), location: 0),
                .init(color: Color(hex: 0xE6D7C2), location: 0.55),
                .init(color: Color(hex: 0xC7B39A), location: 1),
            ], center: UnitPoint(x: 0.3, y: 0.25), startRadiusFraction: 0, endRadiusFraction: 1)
        default:
            let spec = Self.linear[key] ?? Self.linear["sage"]!
            LinearGradient(stops: spec.stops, startPoint: spec.start, endPoint: spec.end)
        }
    }

    struct Spec {
        var stops: [Gradient.Stop]
        var start: UnitPoint
        var end: UnitPoint
    }

    /// Ângulo de CSS (graus, 180 = de cima para baixo) em pontos de início e fim.
    static func spec(_ degrees: Double, _ stops: [(UInt32, Double)]) -> Spec {
        let r = degrees * .pi / 180
        let dx = sin(r) / 2, dy = -cos(r) / 2
        return Spec(stops: stops.map { Gradient.Stop(color: Color(hex: $0.0), location: $0.1) },
                    start: UnitPoint(x: 0.5 - dx, y: 0.5 - dy),
                    end: UnitPoint(x: 0.5 + dx, y: 0.5 + dy))
    }

    static let linear: [String: Spec] = [
        "forest": spec(165, [(0x3F4B38, 0), (0x6F7D5C, 0.55), (0xB9B593, 1)]),
        "mist": spec(170, [(0xC7D5DC, 0), (0x8EA6B4, 1)]),
        "sand": spec(175, [(0xF1D3B3, 0), (0xE0AE84, 0.45), (0xB7754E, 1)]),
        "olive": spec(170, [(0xC9C6A8, 0), (0x8F8F6A, 1)]),
        "lake": spec(180, [(0x6F8C9E, 0), (0xA3B8BB, 0.40), (0x6E8A76, 0.60), (0x2F4A3B, 1)]),
        "sea": spec(180, [(0xE7C7A6, 0), (0xF2DCC3, 0.42), (0xD4C2AE, 0.57), (0x8E9CA2, 0.59), (0x5D717C, 1)]),
        "stone": spec(160, [(0xD9D6D0, 0), (0xAFA9A0, 1)]),
        "sage": spec(170, [(0xDCE3D2, 0), (0xA9B89A, 1)]),
        "rose": spec(170, [(0xF2DCD3, 0), (0xD7A99A, 1)]),
        "sky": spec(180, [(0xBFD3E2, 0), (0xE9EEF0, 1)]),
        "dawn": spec(180, [(0xF3D9C4, 0), (0xE7C0B2, 0.40), (0x9FB3BE, 1)]),
    ]
}
