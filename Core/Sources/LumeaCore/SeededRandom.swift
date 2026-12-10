import Foundation

/// Gerador pseudoaleatório com semente (SplitMix64).
///
/// Mesma semente, mesma sequência, em qualquer aparelho e em qualquer execução.
/// (O `Hasher` do Swift não serve: muda a cada execução.)
public struct SeededRandom: RandomNumberGenerator, Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        state = seed
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// Número em [0, 1).
    public mutating func nextUnit() -> Double {
        Double(next() >> 11) * (1.0 / 9_007_199_254_740_992.0)
    }

    /// Índice sorteado com peso. Pesos ≤ 0 nunca saem. `nil` se nenhum peso é positivo.
    public mutating func weightedIndex(_ weights: [Double]) -> Int? {
        let total = weights.reduce(0) { $0 + max(0, $1) }
        guard total > 0 else { return nil }
        var r = nextUnit() * total
        var last: Int?
        for (i, w) in weights.enumerated() where w > 0 {
            last = i
            if r < w { return i }
            r -= w
        }
        return last
    }

    /// Embaralha em ordem determinística (Fisher-Yates).
    public mutating func shuffled<T>(_ items: [T]) -> [T] {
        var array = items
        guard array.count > 1 else { return array }
        for i in stride(from: array.count - 1, to: 0, by: -1) {
            let j = Int(next() % UInt64(i + 1))
            array.swapAt(i, j)
        }
        return array
    }
}

/// Hash estável FNV-1a de 64 bits (igual em toda execução, ao contrário do `Hasher`).
public enum StableHash {
    public static func fnv1a(_ text: String) -> UInt64 {
        var hash: UInt64 = 0xCBF2_9CE4_8422_2325
        for byte in text.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01B3
        }
        return hash
    }
}
