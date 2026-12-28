import Foundation

/// Foco do mês: uma área por mês.
public struct MonthlyFocus: Codable, Sendable, Equatable {
    public var month: MonthKey
    public var area: LifeArea

    public init(month: MonthKey, area: LifeArea) {
        self.month = month
        self.area = area
    }
}

/// Os focos de cada mês. Garante uma área só por mês: definir de novo troca a anterior.
public struct FocusSchedule: Codable, Sendable, Equatable {
    public private(set) var entries: [MonthlyFocus]

    public init(entries: [MonthlyFocus] = []) {
        self.entries = []
        for entry in entries { setFocus(entry.area, for: entry.month) }
    }

    public mutating func setFocus(_ area: LifeArea, for month: MonthKey) {
        entries.removeAll { $0.month == month }
        entries.append(MonthlyFocus(month: month, area: area))
        entries.sort { $0.month < $1.month }
    }

    public mutating func clearFocus(for month: MonthKey) {
        entries.removeAll { $0.month == month }
    }

    public func focus(for month: MonthKey) -> LifeArea? {
        entries.first { $0.month == month }?.area
    }

    public func focus(on day: DayKey) -> LifeArea? { focus(for: day.monthKey) }

    /// "Qual o foco deste mês?" em Hoje (rodada 10): do dia 1 ao 3, enquanto ela não escolheu.
    public func asks(on day: DayKey) -> Bool { day.day <= 3 && focus(on: day) == nil }
}
