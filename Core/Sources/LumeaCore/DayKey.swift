import Foundation

/// Um dia do calendário (ano, mês, dia), sem hora nem fuso.
///
/// As regras trabalham com `DayKey` para que o app e o widget, no mesmo aparelho,
/// cheguem ao mesmo resultado: a conta de dias é aritmética pura, sem `Calendar`.
public struct DayKey: Codable, Sendable, Hashable, Comparable, CustomStringConvertible {
    public let year: Int
    public let month: Int
    public let day: Int

    /// Cria o dia. Devolve `nil` para data inexistente (ex.: 31/02).
    public init?(year: Int, month: Int, day: Int) {
        guard (1...12).contains(month), day >= 1, day <= DayKey.daysInMonth(year: year, month: month) else { return nil }
        self.year = year
        self.month = month
        self.day = day
    }

    /// Dia a partir do número de dias desde 01/01/1970.
    public init(dayNumber: Int) {
        // Algoritmo "civil_from_days" (Howard Hinnant), calendário gregoriano proléptico.
        let z = dayNumber + 719_468
        let era = (z >= 0 ? z : z - 146_096) / 146_097
        let doe = z - era * 146_097
        let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146_096) / 365
        let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
        let mp = (5 * doy + 2) / 153
        let d = doy - (153 * mp + 2) / 5 + 1
        let m = mp < 10 ? mp + 3 : mp - 9
        self.year = yoe + era * 400 + (m <= 2 ? 1 : 0)
        self.month = m
        self.day = d
    }

    /// O dia de uma data no calendário dado (o app passa o calendário do aparelho).
    public init(date: Date, calendar: Calendar) {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        self.init(year: c.year!, month: c.month!, day: c.day!)!
    }

    /// Número de dias desde 01/01/1970 (pode ser negativo).
    public var dayNumber: Int {
        // Algoritmo "days_from_civil" (Howard Hinnant).
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400
        let yoe = y - era * 400
        let mp = month > 2 ? month - 3 : month + 9
        let doy = (153 * mp + 2) / 5 + day - 1
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
        return era * 146_097 + doe - 719_468
    }

    public func adding(days: Int) -> DayKey { DayKey(dayNumber: dayNumber + days) }

    /// Dias de `self` até `other` (positivo se `other` vem depois).
    public func days(until other: DayKey) -> Int { other.dayNumber - dayNumber }

    public var monthKey: MonthKey { MonthKey(year: year, month: month)! }

    /// Índice da semana (segunda a domingo) contado desde a semana de 01/01/1970.
    public var weekIndex: Int {
        // 01/01/1970 foi quinta-feira; +3 alinha o início da semana na segunda.
        let shifted = dayNumber + 3
        return shifted >= 0 ? shifted / 7 : (shifted - 6) / 7
    }

    public static func < (lhs: DayKey, rhs: DayKey) -> Bool { lhs.dayNumber < rhs.dayNumber }

    public var description: String {
        String(format: "%04d-%02d-%02d", year, month, day)
    }

    static func isLeap(_ year: Int) -> Bool { (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 }

    static func daysInMonth(year: Int, month: Int) -> Int {
        switch month {
        case 2: isLeap(year) ? 29 : 28
        case 4, 6, 9, 11: 30
        default: 31
        }
    }
}

/// Um mês do calendário (ano, mês).
public struct MonthKey: Codable, Sendable, Hashable, Comparable, CustomStringConvertible {
    public let year: Int
    public let month: Int

    public init?(year: Int, month: Int) {
        guard (1...12).contains(month) else { return nil }
        self.year = year
        self.month = month
    }

    /// Meses desde janeiro do ano 0 (para comparar e somar).
    public var index: Int { year * 12 + (month - 1) }

    public static func < (lhs: MonthKey, rhs: MonthKey) -> Bool { lhs.index < rhs.index }

    public var description: String { String(format: "%04d-%02d", year, month) }
}
