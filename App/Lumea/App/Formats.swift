import Foundation
import LumeaCore

/// Datas e valores no idioma do app.
enum Formats {
    static func locale(_ language: AILanguage) -> Locale {
        Locale(identifier: language == .ptBR ? "pt_BR" : "en_US")
    }

    static func date(_ day: DayKey) -> Date {
        var c = DateComponents()
        c.year = day.year
        c.month = day.month
        c.day = day.day
        c.hour = 12
        return Calendar(identifier: .gregorian).date(from: c) ?? Date()
    }

    private static func formatter(_ template: String, _ language: AILanguage) -> DateFormatter {
        let f = DateFormatter()
        f.locale = locale(language)
        f.calendar = Calendar(identifier: .gregorian)
        f.setLocalizedDateFormatFromTemplate(template)
        return f
    }

    /// "quinta, 11 de dezembro" / "Thursday, December 11".
    static func weekdayDayMonth(_ day: DayKey, _ language: AILanguage) -> String {
        formatter("EEEEdMMMM", language).string(from: date(day)).replacingOccurrences(of: "-feira", with: "")
    }

    /// "domingo" / "Sunday" (1 = domingo … 7 = sábado).
    static func weekdayName(_ weekday: Int, _ language: AILanguage) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale(language)
        let names = calendar.standaloneWeekdaySymbols
        return names[(max(1, min(7, weekday)) - 1) % names.count].replacingOccurrences(of: "-feira", with: "")
    }

    /// "dezembro" / "December".
    static func monthName(_ day: DayKey, _ language: AILanguage) -> String {
        let f = DateFormatter()
        f.locale = locale(language)
        f.dateFormat = "LLLL"
        return f.string(from: date(day))
    }

    /// "out/2027" / "Oct 2027".
    static func monthYear(_ day: DayKey, _ language: AILanguage) -> String {
        let f = DateFormatter()
        f.locale = locale(language)
        f.dateFormat = language == .ptBR ? "MMM/yyyy" : "MMM yyyy"
        return f.string(from: date(day)).replacingOccurrences(of: ".", with: "")
    }

    /// "Quinta · 24" / "Thursday · 24" (rodada 6b, item 50: Esta semana).
    static func weekdayAndDay(_ day: DayKey, _ language: AILanguage) -> String {
        let name = formatter("EEEE", language).string(from: date(day)).replacingOccurrences(of: "-feira", with: "")
        return name.prefix(1).uppercased() + name.dropFirst() + " · " + String(day.day)
    }

    /// "24 de dezembro" / "December 24".
    static func dayAndMonth(_ day: DayKey, _ language: AILanguage) -> String {
        formatter("dMMMM", language).string(from: date(day))
    }

    /// "23 de dezembro de 2026" / "December 23, 2026".
    static func fullDate(_ day: DayKey, _ language: AILanguage) -> String {
        formatter("dMMMMyyyy", language).string(from: date(day))
    }

    /// "02/12" / "12/02".
    static func dayMonth(_ day: DayKey, _ language: AILanguage) -> String {
        formatter("ddMM", language).string(from: date(day))
    }

    /// "março" / "March" (prazo de tarefa no plano).
    static func monthOnly(_ day: DayKey, _ language: AILanguage) -> String {
        monthName(day, language)
    }

    /// "R$ 3.500" / "$3,500".
    static func money(_ value: Double, _ language: AILanguage) -> String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = locale(language)
        f.maximumFractionDigits = 0
        return f.string(from: NSNumber(value: value)) ?? "\(Int(value))"
    }

    /// "7:30" (manhã) no formato do idioma.
    static func time(_ t: TimeOfDay, _ language: AILanguage) -> String {
        var c = DateComponents()
        c.hour = t.hour
        c.minute = t.minute
        let date = Calendar(identifier: .gregorian).date(from: c) ?? Date()
        let f = DateFormatter()
        f.locale = locale(language)
        f.dateFormat = language == .ptBR ? "H:mm" : "h:mm a"
        return f.string(from: date)
    }

    /// "hoje 14:32" / "23 de dez. de 2026 14:32", no idioma do app (a última vez que a conta foi guardada).
    static func moment(_ date: Date, _ language: AILanguage) -> String {
        let f = DateFormatter()
        f.locale = locale(language)
        f.dateStyle = .medium
        f.timeStyle = .short
        f.doesRelativeDateFormatting = true
        return f.string(from: date)
    }

    /// "2:56" (minutos:segundos do player).
    static func clock(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
