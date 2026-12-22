import Foundation

/// O plano que o motor montou, no formato do contrato (`docs/IA_CONTRATO.md`), e de onde ele veio.
public struct PersonalizedPlan: Sendable, Equatable {
    public var response: AIPlanResponse
    /// Receita escolhida (`finances.reserva`) ou a genérica da área (`finances.generica`).
    public var recipeID: String
    /// Outra área combinou bem mais com o sonho (regra 2). Só um aviso: o motor nunca troca sozinho.
    public var suggestedArea: LifeArea?
    /// Subtemas de imagem da receita (para os murais).
    public var subthemes: [LibraryRecipe.Subtheme]
}

/// Motor de personalização sem IA (decisão 36, `docs/PERSONALIZACAO.md`, regras 1 a 8).
///
/// Lê o sonho, a área e o prazo; escolhe a receita da biblioteca e preenche com o valor, o mês e o lugar.
/// Tudo no iPhone: o texto da pessoa nunca sai do aparelho.
public enum Personalization {
    /// Teto do apelido e das faixas do contrato.
    static let habitRange = 2...3
    static let taskRange = 1...2
    static let milestoneRange = 2...4
    static let affirmationRange = 3...5

    public static func plan(dream: String, area: LifeArea, horizon: AIHorizon, language: AILanguage, today: DayKey,
                            library: PersonalizationLibrary = .bundled) -> PersonalizedPlan {
        let tokens = TextMatch.tokens(dream)
        let areaLibrary = library.area(area)
        let (recipe, score) = chooseRecipe(tokens: tokens, in: areaLibrary)

        // Regra 2: outra área com pelo menos 2 palavras a mais vira sugestão.
        var suggested: LifeArea?
        var best = score + 1
        for other in LifeArea.allCases where other != area {
            let (_, otherScore) = chooseRecipe(tokens: tokens, in: library.area(other))
            if otherScore > best { best = otherScore; suggested = other }
        }

        let deadline = DeadlineFinder.find(tokens: tokens, today: today, horizon: horizon)
        let number = NumberFinder.find(recipe.numberKind, in: dream, days: deadline.days)
        let place = PlaceFinder.find(tokens: tokens, places: library.places)
        let nickname = Self.nickname(place: place, recipe: recipe, area: area, language: language)

        var values: [String: String] = [
            "mes": Formatting.month(deadline.month, language),
            "apelido": nickname,
        ]
        if let number {
            values["valor"] = Formatting.amount(number.value, unit: number.unit, language)
            values["numero"] = Formatting.number(number.value, language)
            values["unidade"] = number.unit.label(language)
        }
        if let place {
            values["lugar"] = language.pick(place.place)
            values["doLugar"] = language.pick(place.fromPlace)
            values["paraLugar"] = language.pick(place.toPlace)
        }
        let context = Fill(values: values, number: number, place: place, days: deadline.days, language: language)

        let generic = areaLibrary.generic
        let fallback = LibraryFallback.area(area).generic
        let goalText = (recipe.goalVersions + generic.goalVersions + fallback.goalVersions)
            .lazy.compactMap { context.render($0) }.first ?? language.pick(area.name)

        let habits = fill(recipe.habits, generic.habits, fallback.habits, range: habitRange) { context.habit($0) }
        let tasks = fill(recipe.tasks, generic.tasks, fallback.tasks, range: taskRange) { task in
            context.render(task.title).map { AIPlanResponse.Task(title: $0, days: max(0, min(task.days, deadline.days))) }
        }
        let milestones = fill(recipe.milestones, generic.milestones, fallback.milestones, range: milestoneRange) { m in
            context.render(m.title).map {
                AIPlanResponse.Milestone(title: $0, afterDays: Int((min(1, max(0, m.fraction)) * Double(deadline.days)).rounded()))
            }
        }

        // Regra 7: afirmações escolhidas com semente: a mesma pessoa vê a mesma escolha no mesmo dia.
        var random = SeededRandom(seed: StableHash.fnv1a("\(tokens.joined(separator: " "))|\(recipe.id)|\(today.dayNumber)"))
        var affirmations = random.shuffled(recipe.affirmations.compactMap { context.render($0) })
        let extras = (library.generalAffirmations[area] ?? []) + generic.affirmations + AffirmationLibrary.affirmations(for: area)
        for text in extras.compactMap({ context.render($0) }) where affirmations.count < affirmationRange.upperBound {
            if !affirmations.contains(text) { affirmations.append(text) }
        }

        let response = AIPlanResponse(
            goal: .init(text: goalText, number: number?.value, unit: number?.unit.label(language),
                        days: deadline.days, nickname: nickname),
            habits: habits, tasks: tasks, milestones: milestones,
            affirmations: Array(affirmations.prefix(affirmationRange.upperBound)))
        return PersonalizedPlan(response: response, recipeID: recipe.id, suggestedArea: suggested,
                                subthemes: recipe.subthemes)
    }

    /// Regra 2: dentro da área, ganha quem tiver mais palavras encontradas; empate fica com a ordem do arquivo;
    /// nenhuma palavra, a genérica.
    public static func chooseRecipe(tokens: [String], in area: LibraryArea) -> (recipe: LibraryRecipe, score: Int) {
        var best: (LibraryRecipe, Int) = (area.generic, 0)
        for recipe in area.recipes {
            let score = recipe.allWords.filter { TextMatch.contains($0, in: tokens) }.count
            if score > best.1 { best = (recipe, score) }
        }
        return best
    }

    /// Lugar do sonho (vale em qualquer área); senão, o apelido da receita; senão, o nome curto da área.
    static func nickname(place: LibraryPlace?, recipe: LibraryRecipe, area: LifeArea, language: AILanguage) -> String {
        let options = [place.map { language.pick($0.place) }, recipe.nickname.map(language.pick)]
        for option in options.compactMap({ $0 }) where GoalNickname.isValid(option) { return option }
        return language.pick(area.shortName)
    }

    /// Monta uma faixa do contrato: a receita, completada pela genérica e, por último, pela de emergência.
    private static func fill<Item, Out: Equatable>(_ first: [Item], _ second: [Item], _ third: [Item], range: ClosedRange<Int>,
                                                   _ make: (Item) -> Out?) -> [Out] {
        var result: [Out] = []
        for (index, list) in [first, second, third].enumerated() {
            if index > 0 && result.count >= range.lowerBound { break }
            for item in list where result.count < range.upperBound {
                if let out = make(item), !result.contains(out) { result.append(out) }
            }
        }
        return result
    }
}

// MARK: - Lacunas

/// Preenche as lacunas de uma frase. Frase com lacuna sem dado é pulada (`nil`).
struct Fill {
    let values: [String: String]
    let number: FoundNumber?
    let place: LibraryPlace?
    let days: Int
    let language: AILanguage

    static let known: Set<String> = ["valor", "numero", "unidade", "parcela", "mes", "lugar", "doLugar", "paraLugar", "apelido"]

    static func gaps(in text: String) -> [String] {
        let gap = try! NSRegularExpression(pattern: #"\{([A-Za-z0-9]+)\}"#)
        let range = NSRange(text.startIndex..., in: text)
        return gap.matches(in: text, range: range).compactMap { Range($0.range(at: 1), in: text).map { String(text[$0]) } }
    }

    func render(_ text: LocalizedText, extra: [String: String] = [:]) -> String? {
        var result = language.pick(text)
        for name in Self.gaps(in: result) {
            guard let value = extra[name] ?? values[name] else { return nil }
            result = result.replacingOccurrences(of: "{\(name)}", with: value)
        }
        let trimmed = result.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    /// Hábito, com a parcela (regra 8: parcela × períodos até o prazo cobre o valor).
    func habit(_ habit: LibraryRecipe.Habit) -> AIPlanResponse.Habit? {
        if habit.needsNumber && number == nil { return nil }
        if habit.needsPlace && place == nil { return nil }
        var extra: [String: String] = [:]
        var value: Double?
        let usesInstallment = Self.gaps(in: language.pick(habit.title)).contains("parcela")
        if usesInstallment {
            guard let number else { return nil }
            let amount = Installment.amount(total: number.value, frequency: habit.frequency, days: days,
                                            wholeUnits: number.unit.isMoney)
            value = amount
            extra["parcela"] = Formatting.installment(amount, unit: number.unit, frequency: habit.frequency, language)
        }
        guard let title = render(habit.title, extra: extra) else { return nil }
        return AIPlanResponse.Habit(title: title, frequency: habit.frequency, timesPerPeriod: max(1, habit.timesPerPeriod),
                                    value: value, unit: value == nil ? nil : number?.unit.label(language))
    }
}

/// Regra 8: a parcela cabe no prazo.
enum Installment {
    /// Períodos inteiros do hábito até o prazo (pelo menos 1).
    static func periods(_ frequency: AIFrequency, days: Int) -> Int {
        switch frequency {
        case .daily: max(1, days)
        case .weekly: max(1, days / 7)
        case .monthly: max(1, days / 30)
        }
    }

    /// Regra 8 para uma meta já em andamento: as parcelas que faltam cabem nos períodos até o prazo?
    /// Conta o período de hoje se ele ainda não foi marcado. Sem valor ou sem alvo: não há o que conferir.
    public static func fits(_ habit: RecurringAction, deadline: DayKey, today: DayKey) -> Bool {
        guard let per = habit.amountPerOccurrence, per > 0, let target = habit.targetTotal else { return true }
        let missing = max(0, target - (habit.accumulated ?? 0))
        let needed = Int((missing / per).rounded(.up))
        return needed <= periodsLeft(habit, deadline: deadline, today: today)
    }

    /// Períodos livres de hoje até o prazo (o de hoje entra se ainda não foi marcado).
    public static func periodsLeft(_ habit: RecurringAction, deadline: DayKey, today: DayKey) -> Int {
        guard today <= deadline else { return 0 }
        let thisOne = habit.count(inPeriodOf: today) < max(1, habit.timesPerPeriod) ? 1 : 0
        let after: Int = switch habit.frequency {
        case .monthly: (deadline.year * 12 + deadline.month) - (today.year * 12 + today.month)
        case .weekly: today.days(until: deadline) / 7
        default: today.days(until: deadline)
        }
        return thisOne + after
    }

    /// Valor ÷ períodos, arredondado para cima (inteiro para dinheiro, uma casa para o resto).
    static func amount(total: Double, frequency: AIFrequency, days: Int, wholeUnits: Bool) -> Double {
        let raw = total / Double(periods(frequency, days: days))
        return wholeUnits ? raw.rounded(.up) : (raw * 10).rounded(.up) / 10
    }
}

// MARK: - Regra 1: texto normalizado

public enum TextMatch {
    /// Minúsculas, sem acento, sem pontuação, em palavras.
    public static func tokens(_ text: String) -> [String] {
        fold(text).split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX")).lowercased()
    }

    /// A palavra da receita aparece no sonho? Vale o começo da palavra ("econom" pega "economia").
    /// Expressão de várias palavras: todas, nessa ordem, e o começo vale só para a última.
    public static func contains(_ keyword: String, in tokens: [String]) -> Bool {
        contains(parts: Self.tokens(keyword), in: tokens)
    }

    /// O mesmo, com a palavra da receita já em pedaços normalizados.
    static func contains(parts: [String], in tokens: [String]) -> Bool {
        guard let last = parts.last, !tokens.isEmpty, parts.count <= tokens.count else { return false }
        let head = parts.dropLast()
        for start in 0...(tokens.count - parts.count) {
            var ok = true
            for (offset, word) in head.enumerated() where tokens[start + offset] != word { ok = false; break }
            if ok && tokens[start + parts.count - 1].hasPrefix(last) { return true }
        }
        return false
    }

    /// Nome exato (sem o começo de palavra): usado nos lugares.
    static func containsExactly(_ name: [String], in tokens: [String]) -> Bool {
        guard !name.isEmpty, name.count <= tokens.count else { return false }
        for start in 0...(tokens.count - name.count) where Array(tokens[start..<(start + name.count)]) == name {
            return true
        }
        return false
    }
}

// MARK: - Regra 3: número

public enum NumberUnit: Sendable, Equatable {
    case money
    case kilograms
    case pounds
    case kilometers
    case miles
    /// "12 livros": a palavra como a pessoa escreveu.
    case items(String)

    var isMoney: Bool { self == .money }

    func label(_ language: AILanguage) -> String {
        switch self {
        case .money: language == .ptBR ? "R$" : "$"
        case .kilograms: "kg"
        case .pounds: "lb"
        case .kilometers: "km"
        case .miles: "mi"
        case .items(let word): word
        }
    }
}

public struct FoundNumber: Sendable, Equatable {
    public var value: Double
    public var unit: NumberUnit
}

public enum NumberFinder {
    /// Acha um número do tipo da receita. Tipo errado ou número absurdo: `nil` (vale a versão sem número).
    public static func find(_ kind: LibraryNumberKind, in text: String, days: Int) -> FoundNumber? {
        let folded = TextMatch.fold(text)
        switch kind {
        case .none: return nil
        case .money: return money(folded)
        case .weight:
            guard let found = first(folded, [(#"(\d[\d.,]*)\s*(kg|kgs|quilos?|kilos?|quilogramas?)\b"#, .kilograms),
                                             (#"(\d[\d.,]*)\s*(lbs?|pounds?)\b"#, .pounds)]) else { return nil }
            let kg = found.unit == .pounds ? found.value / 2.2046 : found.value
            return kg <= (days <= 120 ? 30 : 50) ? found : nil
        case .distance:
            guard let found = first(folded, [(#"(\d[\d.,]*)\s*(km|kms|quilometros?|kilometers?|kilometres?)\b"#, .kilometers),
                                             (#"(\d[\d.,]*)\s*(miles?|milhas?)\b"#, .miles),
                                             (#"\b(\d{1,3})k\b"#, .kilometers)]) else { return nil }
            let km = found.unit == .miles ? found.value * 1.609 : found.value
            return km <= 100 ? found : nil
        case .count: return count(folded, original: text)
        }
    }

    static func money(_ t: String) -> FoundNumber? {
        let patterns = [
            #"r\$\s*(\d[\d.,]*)\s*(mil|k|milhao|milhoes|mi)?\b"#,
            #"(?:us)?\$\s*(\d[\d.,]*)\s*(k|mil|million|thousand)?\b"#,
            #"(\d[\d.,]*)\s*(mil|k|thousand|milhao|milhoes|million)?\s*(?:de\s+)?(reais|real|dolares|dolar|dollars?|bucks|euros?)\b"#,
            #"(\d[\d.,]*)\s*(mil|k|thousand|milhao|milhoes|million)\b"#,
        ]
        for pattern in patterns {
            guard let m = match(pattern, t), let value = parse(m[1]) else { continue }
            let multiplier: Double = switch m.count > 2 ? m[2] : "" {
            case "mil", "k", "thousand": 1_000
            case "milhao", "milhoes", "million", "mi": 1_000_000
            default: 1
            }
            let total = value * multiplier
            if total > 0 { return FoundNumber(value: total, unit: .money) }
        }
        return nil
    }

    /// "12 livros": número seguido de uma palavra que não é tempo, unidade nem mês. Até 365.
    static func count(_ t: String, original: String) -> FoundNumber? {
        let skip: Set<String> = ["dia", "dias", "semana", "semanas", "mes", "meses", "ano", "anos", "vez", "vezes",
                                 "day", "days", "week", "weeks", "month", "months", "year", "years", "time", "times",
                                 "hora", "horas", "hour", "hours", "minuto", "minutos", "minute", "minutes",
                                 "kg", "km", "mil", "reais", "real", "por", "de", "per", "a", "e", "and", "ou", "or", "em", "in"]
        let regex = try! NSRegularExpression(pattern: #"\b(\d{1,4})\s+([a-z]{2,})"#)
        let range = NSRange(t.startIndex..., in: t)
        for m in regex.matches(in: t, range: range) {
            guard let n = Range(m.range(at: 1), in: t).flatMap({ Double(t[$0]) }),
                  let w = Range(m.range(at: 2), in: t).map({ String(t[$0]) }) else { continue }
            if skip.contains(w) || DeadlineFinder.monthIndex(w) != nil { continue }
            guard n > 0, n <= 365 else { continue }
            // A palavra como a pessoa escreveu (com acento).
            let word = original.split { !$0.isLetter }.map(String.init).first { TextMatch.fold($0) == w } ?? w
            return FoundNumber(value: n, unit: .items(word.lowercased()))
        }
        return nil
    }

    private static func first(_ t: String, _ list: [(String, NumberUnit)]) -> FoundNumber? {
        for (pattern, unit) in list {
            if let m = match(pattern, t), let value = parse(m[1]), value > 0 { return FoundNumber(value: value, unit: unit) }
        }
        return nil
    }

    /// Grupos do primeiro casamento (o 0 é o texto todo; grupo ausente vira "").
    static func match(_ pattern: String, _ t: String) -> [String]? {
        let regex = try! NSRegularExpression(pattern: pattern)
        guard let m = regex.firstMatch(in: t, range: NSRange(t.startIndex..., in: t)) else { return nil }
        return (0..<m.numberOfRanges).map { i in Range(m.range(at: i), in: t).map { String(t[$0]) } ?? "" }
    }

    /// "9.000" e "5,000" são milhares; "6,5" e "9.5" são decimais; "1.234,50" e "1,234.50" também.
    static func parse(_ raw: String) -> Double? {
        var s = raw.trimmingCharacters(in: CharacterSet(charactersIn: ".,"))
        let dot = s.contains("."), comma = s.contains(",")
        if dot && comma {
            let decimal: Character = s.lastIndex(of: ".")! > s.lastIndex(of: ",")! ? "." : ","
            s = s.filter { $0 != (decimal == "." ? "," : ".") }.replacingOccurrences(of: String(decimal), with: ".")
        } else if dot || comma {
            let sep: Character = dot ? "." : ","
            let parts = s.split(separator: sep)
            let thousands = parts.count > 1 && parts.dropFirst().allSatisfy { $0.count == 3 }
            s = thousands ? parts.joined() : parts.joined(separator: ".")
        }
        return Double(s)
    }
}

// MARK: - Regra 4: prazo

public struct Deadline: Sendable, Equatable {
    public var days: Int
    public var month: MonthKey
}

public enum DeadlineFinder {
    static let months: [[String]] = [
        ["janeiro", "january"], ["fevereiro", "february"], ["marco", "march"], ["abril", "april"],
        ["maio", "may"], ["junho", "june"], ["julho", "july"], ["agosto", "august"],
        ["setembro", "september"], ["outubro", "october"], ["novembro", "november"], ["dezembro", "december"],
    ]

    static func monthIndex(_ token: String) -> Int? {
        months.firstIndex { $0.contains(token) }.map { $0 + 1 }
    }

    /// Mês escrito no sonho ("em outubro de 2027") ganha do prazo escolhido, se couber nele.
    public static func find(tokens: [String], today: DayKey, horizon: AIHorizon) -> Deadline {
        let chosen = Deadline(days: horizon.days, month: today.adding(days: horizon.days).monthKey)
        return written(tokens: tokens, today: today, maxDays: horizon.days) ?? chosen
    }

    /// O mês escrito no sonho, se couber em `maxDays`; senão, `nil`.
    public static func written(tokens: [String], today: DayKey, maxDays: Int) -> Deadline? {
        for (i, token) in tokens.enumerated() {
            guard let month = monthIndex(token) else { continue }
            let following = tokens.dropFirst(i + 1).prefix(3)
            let year = following.compactMap { Int($0) }.first { (2000...2100).contains($0) }
            // "may" em inglês é também um verbo: só vale com o ano.
            if token == "may" && year == nil { continue }
            var y = year ?? today.year
            var end = lastDay(year: y, month: month)
            if year == nil && end <= today { y += 1; end = lastDay(year: y, month: month) }
            let days = today.days(until: end)
            if days > 0 && days <= maxDays { return Deadline(days: days, month: end.monthKey) }
        }
        return nil
    }

    static func lastDay(year: Int, month: Int) -> DayKey {
        let next = month == 12 ? DayKey(year: year + 1, month: 1, day: 1)! : DayKey(year: year, month: month + 1, day: 1)!
        return next.adding(days: -1)
    }
}

// MARK: - Regra 5: lugar

public enum PlaceFinder {
    /// O lugar de nome mais longo encontrado no sonho (palavras inteiras, nos dois idiomas).
    public static func find(tokens: [String], places: [LibraryPlace]) -> LibraryPlace? {
        var best: (LibraryPlace, Int)?
        for place in places {
            for name in place.names.values.flatMap({ $0 }) {
                let parts = TextMatch.tokens(name)
                if parts.count > (best?.1 ?? 0) && TextMatch.containsExactly(parts, in: tokens) { best = (place, parts.count) }
            }
        }
        return best?.0
    }
}

// MARK: - Textos

enum Formatting {
    static func number(_ value: Double, _ language: AILanguage) -> String {
        let whole = value.rounded() == value
        let digits = whole ? 0 : 1
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = digits
        formatter.maximumFractionDigits = whole ? 0 : 2
        formatter.groupingSeparator = language == .ptBR ? "." : ","
        formatter.decimalSeparator = language == .ptBR ? "," : "."
        formatter.usesGroupingSeparator = true
        formatter.groupingSize = 3
        return formatter.string(from: NSNumber(value: value)) ?? String(value)
    }

    /// "R$ 9.000", "$9,000", "6 kg", "12 livros".
    static func amount(_ value: Double, unit: NumberUnit, _ language: AILanguage) -> String {
        switch unit {
        case .money: language == .ptBR ? "R$ \(number(value, language))" : "$\(number(value, language))"
        default: "\(number(value, language)) \(unit.label(language))"
        }
    }

    /// "R$ 900 por mês", "$900 a month".
    static func installment(_ value: Double, unit: NumberUnit, frequency: AIFrequency, _ language: AILanguage) -> String {
        let per: String = switch (frequency, language) {
        case (.daily, .ptBR): "por dia"
        case (.weekly, .ptBR): "por semana"
        case (.monthly, .ptBR): "por mês"
        case (.daily, .en): "a day"
        case (.weekly, .en): "a week"
        case (.monthly, .en): "a month"
        }
        return "\(amount(value, unit: unit, language)) \(per)"
    }

    static let monthNames = LocalizedText(
        ptBR: "janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro",
        en: "January February March April May June July August September October November December")

    /// "outubro de 2027", "October 2027".
    static func month(_ month: MonthKey, _ language: AILanguage) -> String {
        let name = language.pick(monthNames).split(separator: " ")[month.month - 1]
        return language == .ptBR ? "\(name) de \(month.year)" : "\(name) \(month.year)"
    }
}
