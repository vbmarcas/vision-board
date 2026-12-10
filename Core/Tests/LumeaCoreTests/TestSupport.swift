import Foundation
@testable import LumeaCore

/// Atalhos para os testes.
func day(_ y: Int, _ m: Int, _ d: Int) -> DayKey { DayKey(year: y, month: m, day: d)! }
func month(_ y: Int, _ m: Int) -> MonthKey { MonthKey(year: y, month: m)! }

/// UUID fixo a partir de um número, para testes repetíveis.
func fixedID(_ n: Int) -> UUID {
    UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", n))!
}

/// Catálogo com `count` fotos por área, ids "area-i".
func makeCatalog(count: Int, areas: [LifeArea] = LifeArea.allCases) -> PhotoCatalog {
    var dict: [LifeArea: [String]] = [:]
    for area in areas { dict[area] = (0..<count).map { "\(area.rawValue)-\($0)" } }
    return PhotoCatalog(dict)
}

func roundTrip<T: Codable & Equatable>(_ value: T) throws -> T {
    let data = try JSONEncoder().encode(value)
    return try JSONDecoder().decode(T.self, from: data)
}
