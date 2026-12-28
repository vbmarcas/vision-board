import XCTest
@testable import LumeaCore

/// Pasta `conteudo/biblioteca` do repositório (o teste lê os arquivos de verdade, não a cópia do app).
enum LibraryFolder {
    static var url: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("conteudo").appendingPathComponent("biblioteca")
    }

    static func files(excluding: Set<String> = ["sonhos_teste"]) throws -> [String: Data] {
        let names = try FileManager.default.contentsOfDirectory(atPath: url.path)
            .filter { $0.hasSuffix(".json") }.map { String($0.dropLast(5)) }.filter { !excluding.contains($0) }
        var files: [String: Data] = [:]
        for name in names { files[name] = try Data(contentsOf: url.appendingPathComponent(name + ".json")) }
        return files
    }

    static var library: PersonalizationLibrary {
        get throws { try PersonalizationLibrary.strict(files: files()) }
    }
}

/// Item 21: o validador da biblioteca. O Redator roda este mesmo teste (`swift.ps1 test`).
final class LibraryFilesTests: XCTestCase {
    func testCopiaNoAppEstaIgualAosArquivos() throws {
        let disk = try LibraryFolder.files()
        XCTAssertEqual(Set(disk.keys), Set(BibliotecaGerada.arquivos.keys),
                       "rode: python Core/scripts/gerar_biblioteca.py")
        for (name, data) in disk {
            guard let copy = BibliotecaGerada.arquivos[name] else { continue }
            let a = try JSONSerialization.jsonObject(with: data) as? NSObject
            let b = try JSONSerialization.jsonObject(with: Data(copy.utf8)) as? NSObject
            XCTAssertEqual(a, b, "\(name).json mudou: rode python Core/scripts/gerar_biblioteca.py")
        }
    }

    func testValidadorDaBiblioteca() throws {
        let library: PersonalizationLibrary
        do {
            library = try LibraryFolder.library
        } catch {
            return XCTFail("Forma do JSON: \(error)")
        }
        var problems: [String] = []
        for area in LifeArea.allCases {
            guard let file = library.areas[area] else {
                problems.append("\(area.rawValue).json: falta o arquivo")
                continue
            }
            // Família tem mais 2, de amigos e de bichos (rodada 10).
            let expected = area == .family ? 10 : 8
            if file.recipes.count != expected {
                problems.append("\(area.rawValue): \(file.recipes.count) receitas (são \(expected))")
            }
            var ids = Set<String>()
            for recipe in [file.generic] + file.recipes {
                if !ids.insert(recipe.id).inserted { problems.append("\(recipe.id): id repetido") }
                problems += Self.check(recipe, area: area, isGeneric: recipe.id == file.generic.id)
            }
        }
        var placeIDs = Set<String>()
        for place in library.places {
            if !placeIDs.insert(place.id).inserted { problems.append("lugares: id repetido \(place.id)") }
            for language in AILanguage.allCases where place.names[language, default: []].isEmpty {
                problems.append("lugares \(place.id): sem nomes em \(language.rawValue)")
            }
            for text in [place.place, place.fromPlace, place.toPlace] { problems += Self.checkText(text, "lugares \(place.id)") }
        }
        for (area, list) in library.generalAffirmations {
            if list.count != 30 { problems.append("afirmacoes \(area.rawValue): \(list.count) (são 30)") }
            for text in list { problems += Self.checkText(text, "afirmacoes \(area.rawValue)", allowGaps: false) }
        }
        if let review = library.review {
            for band in ReviewLibrary.Band.allCases where (review.phrases[band] ?? []).isEmpty {
                problems.append("revisao: faixa \(band.rawValue) sem frases")
            }
            for (band, list) in review.phrases {
                for text in list {
                    problems += Self.checkText(text, "revisao \(band.rawValue)", known: ["habito", "vezes"])
                    if !Set(Fill.gaps(in: text.ptBR)).isSubset(of: ["habito", "vezes"]) {
                        problems.append("revisao \(band.rawValue): lacuna fora de {habito} e {vezes}")
                    }
                }
            }
            if Set(review.motives.map(\.id)) != ReviewLibrary.motiveIDs { problems.append("revisao: motivos diferentes da lista") }
            for motive in review.motives {
                if !(3...5).contains(motive.suggestions.count) {
                    problems.append("revisao \(motive.id): \(motive.suggestions.count) sugestões (de 3 a 5)")
                }
                for word in motive.words.values.flatMap({ $0 }) where !Self.isNormalized(word) {
                    problems.append("revisao \(motive.id): palavra fora do padrão: \(word)")
                }
                for text in motive.suggestions {
                    problems += Self.checkText(text, "revisao \(motive.id)", known: ["habito"])
                    if !Set(Fill.gaps(in: text.ptBR)).isSubset(of: ["habito"]) {
                        problems.append("revisao \(motive.id): lacuna fora de {habito}")
                    }
                }
            }
        } else {
            problems.append("revisao.json: falta o arquivo")
        }
        if let titles = library.boardTitles {
            for kind in BoardTitleLibrary.Kind.allCases where (titles.titles[kind] ?? []).isEmpty {
                problems.append("murais: sem títulos \(kind.rawValue)")
            }
            for (kind, list) in titles.titles {
                for text in list {
                    problems += Self.checkText(text, "murais \(kind.rawValue)", known: ["apelido1", "apelido2", "area", "mes"])
                    if !Set(Fill.gaps(in: text.ptBR)).isSubset(of: ["apelido1", "apelido2", "area", "mes"]) {
                        problems.append("murais \(kind.rawValue): lacuna desconhecida")
                    }
                }
            }
            for area in LifeArea.allCases where titles.areaNames[area] == nil { problems.append("murais: sem nome da área \(area.rawValue)") }
        } else {
            problems.append("murais.json: falta o arquivo")
        }
        XCTAssertTrue(problems.isEmpty, "\n" + problems.joined(separator: "\n"))
    }

    func testTodasAsAreasTemArquivo() throws {
        let files = try LibraryFolder.files()
        for area in LifeArea.allCases { XCTAssertNotNil(files[area.rawValue], "\(area.rawValue).json") }
    }

    /// Minúsculas, sem acento, sem espaço sobrando. Apóstrofo do inglês ("didn't") vale: a busca separa igual.
    static func isNormalized(_ word: String) -> Bool {
        TextMatch.fold(word) == word && word.trimmingCharacters(in: .whitespaces) == word && !word.contains("  ")
            && !TextMatch.tokens(word).isEmpty
    }

    static func checkText(_ text: LocalizedText, _ where_: String, allowGaps: Bool = true,
                          known: Set<String> = Fill.known) -> [String] {
        var problems: [String] = []
        for (language, value) in [("pt-BR", text.ptBR), ("en", text.en)] {
            if value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { problems.append("\(where_): texto vazio em \(language)") }
            let gaps = Fill.gaps(in: value)
            for gap in gaps where !known.contains(gap) { problems.append("\(where_): lacuna desconhecida {\(gap)} em \(language)") }
            if !allowGaps && !gaps.isEmpty { problems.append("\(where_): lacuna onde não cabe, em \(language)") }
            if value.filter({ $0 == "{" }).count != value.filter({ $0 == "}" }).count {
                problems.append("\(where_): chave { } sem par em \(language)")
            }
        }
        // As duas línguas pedem os mesmos dados.
        if Set(Fill.gaps(in: text.ptBR)) != Set(Fill.gaps(in: text.en)) {
            problems.append("\(where_): lacunas diferentes entre pt-BR e en")
        }
        return problems
    }

    static func check(_ recipe: LibraryRecipe, area: LifeArea, isGeneric: Bool) -> [String] {
        let id = recipe.id
        var problems: [String] = []
        if !id.hasPrefix(area.rawValue + ".") { problems.append("\(id): id sem o nome da área") }
        if !isGeneric {
            for language in AILanguage.allCases where recipe.words[language, default: []].isEmpty {
                problems.append("\(id): sem palavras em \(language.rawValue)")
            }
        }
        for word in recipe.allWords where !Self.isNormalized(word) {
            problems.append("\(id): palavra fora do padrão (minúsculas, sem acento, sem pontuação): \(word)")
        }
        if !(2...6).contains(recipe.subthemes.count) { problems.append("\(id): \(recipe.subthemes.count) subtemas (de 2 a 6)") }
        let faithWords = ImageSubthemes.mentionsFaith(recipe.allWords.joined(separator: " "))
        for sub in recipe.subthemes {
            guard let known = ImageSubthemes.subtheme(id: sub.id) else {
                problems.append("\(id): subtema fora da lista: \(sub.id)")
                continue
            }
            if !(1...3).contains(sub.weight) { problems.append("\(id): peso \(sub.weight) em \(sub.id) (de 1 a 3)") }
            if known.needsFaithMention && !faithWords { problems.append("\(id): spirituality.faith sem palavra de fé") }
        }
        if !(2...3).contains(recipe.habits.count) { problems.append("\(id): \(recipe.habits.count) hábitos (de 2 a 3)") }
        if !(1...2).contains(recipe.tasks.count) { problems.append("\(id): \(recipe.tasks.count) tarefas (de 1 a 2)") }
        if !(2...4).contains(recipe.milestones.count) { problems.append("\(id): \(recipe.milestones.count) marcos (de 2 a 4)") }
        if !(5...8).contains(recipe.affirmations.count) { problems.append("\(id): \(recipe.affirmations.count) afirmações (de 5 a 8)") }
        if let nickname = recipe.nickname {
            for value in [nickname.ptBR, nickname.en] where !GoalNickname.isValid(value) {
                problems.append("\(id): apelido fora da regra (até 2 palavras e 16 letras): \(value)")
            }
        } else {
            problems.append("\(id): sem apelido")
        }
        if recipe.goalVersions.isEmpty { problems.append("\(id): sem texto da meta") }
        let safe = recipe.goalVersions.contains { Set(Fill.gaps(in: $0.ptBR)).isSubset(of: ["mes", "apelido"]) }
        if !safe { problems.append("\(id): nenhuma versão da meta usa só {mes} e {apelido}") }
        let numberGaps: Set<String> = ["valor", "numero", "unidade", "parcela"]
        var texts: [(LocalizedText, String)] = recipe.goalVersions.map { ($0, "meta") }
        texts += recipe.habits.map { ($0.title, "hábito") } + recipe.tasks.map { ($0.title, "tarefa") }
        texts += recipe.milestones.map { ($0.title, "marco") } + recipe.affirmations.map { ($0, "afirmação") }
        for (text, kind) in texts {
            problems += checkText(text, "\(id) \(kind)")
            if recipe.numberKind == .none && !Set(Fill.gaps(in: text.ptBR)).isDisjoint(with: numberGaps) {
                problems.append("\(id) \(kind): lacuna de número numa receita sem número")
            }
        }
        for habit in recipe.habits where habit.timesPerPeriod < 1 { problems.append("\(id): vezesPorPeriodo abaixo de 1") }
        for task in recipe.tasks where task.days < 0 { problems.append("\(id): prazoDias negativo") }
        for m in recipe.milestones where !(0...1).contains(m.fraction) { problems.append("\(id): fracaoDoPrazo fora de 0 a 1") }
        return problems
    }
}

/// Item 21: uma prova para cada receita, com um sonho em PT-BR e outro em EN. É a prova mais demorada do Core: uma classe por
/// idioma, para as duas rodarem ao mesmo tempo (ferramentas/testes_core.sh).
final class RecipeEnglishTests: XCTestCase {
    func testCadaReceitaTemUmSonhoQueAEscolhe() throws { try RecipeTests.checkEveryRecipe(in: [.en]) }
}

final class RecipeTests: XCTestCase {
    let today = DayKey(year: 2026, month: 12, day: 11)!

    func testCadaReceitaTemUmSonhoQueAEscolhe() throws {
        XCTAssertEqual(Set(AILanguage.allCases), [.ptBR, .en], "idioma novo: falta a prova dele")
        try Self.checkEveryRecipe(in: [.ptBR])
    }

    static func checkEveryRecipe(in languages: [AILanguage]) throws {
        let today = DayKey(year: 2026, month: 12, day: 11)!
        let library = try LibraryFolder.library
        var holes: [String] = []
        for area in LifeArea.allCases {
            let file = library.area(area)
            for recipe in file.recipes {
                for language in languages {
                    let prefix = language == .ptBR ? "quero muito" : "i really want to"
                    // Um sonho com uma palavra da receita que só ela pega na área.
                    let dream = recipe.words[language, default: []].lazy.map { "\(prefix) \($0)" }.first { dream in
                        Personalization.chooseRecipe(tokens: TextMatch.tokens(dream), in: file).recipe.id == recipe.id
                    }
                    guard let dream else {
                        holes.append("\(recipe.id) \(language.rawValue): nenhuma palavra escolhe esta receita sozinha")
                        continue
                    }
                    for horizon in AIHorizon.allCases {
                        let plan = Personalization.plan(dream: dream, area: area, horizon: horizon, language: language,
                                                        today: today, library: library)
                        XCTAssertEqual(plan.recipeID, recipe.id, dream)
                        XCTAssertTrue(plan.response.isValid, "\(recipe.id) \(language.rawValue) \(horizon): \(plan.response)")
                        XCTAssertTrue(GoalNickname.isValid(plan.response.goal.nickname ?? ""), "\(recipe.id): apelido")
                        XCTAssertFalse(plan.response.goal.text.contains("{"), "\(recipe.id): lacuna sobrou na meta")
                        for text in plan.response.habits.map(\.title) + plan.response.affirmations {
                            XCTAssertFalse(text.contains("{"), "\(recipe.id): lacuna sobrou em \(text)")
                        }
                    }
                }
            }
        }
        XCTAssertTrue(holes.isEmpty, "\n" + holes.joined(separator: "\n"))
    }

    func testSemPalavraNenhumaUsaAGenerica() throws {
        let library = try LibraryFolder.library
        for area in LifeArea.allCases {
            let plan = Personalization.plan(dream: "xyz", area: area, horizon: .year, language: .ptBR, today: today,
                                            library: library)
            XCTAssertEqual(plan.recipeID, library.area(area).generic.id)
            XCTAssertTrue(plan.response.isValid, "\(area)")
        }
    }

    func testSemArquivoDaAreaUsaOConteudoInicial() {
        let empty = PersonalizationLibrary(areas: [:])
        for area in LifeArea.allCases {
            for language in AILanguage.allCases {
                let plan = Personalization.plan(dream: "Quero mudar de vida", area: area, horizon: .ninetyDays,
                                                language: language, today: today, library: empty)
                XCTAssertTrue(plan.response.isValid, "\(area) \(language)")
                XCTAssertEqual(plan.response.goal.nickname, language.pick(area.shortName))
            }
        }
    }

    func testBibliotecaDoAppAbreTodasAsAreas() {
        for area in LifeArea.allCases {
            XCTAssertNotNil(PersonalizationLibrary.bundled.areas[area], "\(area.rawValue) na cópia do app")
        }
        XCTAssertFalse(PersonalizationLibrary.bundled.places.isEmpty)
    }
}

/// Item 21: regras 1 a 8 de docs/PERSONALIZACAO.md.
final class PersonalizationRulesTests: XCTestCase {
    let today = DayKey(year: 2026, month: 12, day: 11)!

    // Regra 1
    func testNormalizarEComecoDePalavra() {
        XCTAssertEqual(TextMatch.tokens("Quero ECONOMIZAR, já!"), ["quero", "economizar", "ja"])
        XCTAssertTrue(TextMatch.contains("econom", in: TextMatch.tokens("Economia em dia")))
        XCTAssertTrue(TextMatch.contains("renda extra", in: TextMatch.tokens("ter uma renda extrazinha")))
        XCTAssertFalse(TextMatch.contains("renda extra", in: TextMatch.tokens("renda boa e extra")), "na ordem, juntas")
        XCTAssertFalse(TextMatch.contains("nome sujo", in: TextMatch.tokens("nomes sujos")), "começo só na última")
    }

    // Regra 2
    func testReceitaComMaisPalavrasGanhaEEmpateFicaComAOrdem() {
        func recipe(_ id: String, _ words: [String]) -> LibraryRecipe {
            var r = LibraryFallback.area(.finances).generic
            r.id = id
            r.words = [.ptBR: words, .en: []]
            return r
        }
        let area = LibraryArea(area: .finances, generic: LibraryFallback.area(.finances).generic,
                               recipes: [recipe("finances.a", ["guardar"]), recipe("finances.b", ["guardar"]),
                                         recipe("finances.c", ["guardar", "reserva"])])
        XCTAssertEqual(Personalization.chooseRecipe(tokens: TextMatch.tokens("guardar para a reserva"), in: area).recipe.id, "finances.c")
        XCTAssertEqual(Personalization.chooseRecipe(tokens: TextMatch.tokens("guardar"), in: area).recipe.id, "finances.a")
        XCTAssertEqual(Personalization.chooseRecipe(tokens: TextMatch.tokens("nada"), in: area).recipe.id, "finances.generica")
    }

    func testOutraAreaComDuasPalavrasAMaisViraSugestao() throws {
        let library = try LibraryFolder.library
        let plan = Personalization.plan(dream: "quitar dividas, sair do vermelho, limpar o nome e pagar os cartoes",
                                        area: .love, horizon: .year, language: .ptBR, today: today, library: library)
        XCTAssertEqual(plan.suggestedArea, .finances, "só um aviso")
        XCTAssertEqual(plan.recipeID.split(separator: ".").first, "love", "o motor nunca troca a área sozinho")
    }

    // Regra 3
    func testDinheiro() {
        func money(_ text: String) -> Double? { NumberFinder.find(.money, in: text, days: 365)?.value }
        XCTAssertEqual(money("Juntar R$ 9.000 para a viagem"), 9_000)
        XCTAssertEqual(money("juntar 9 mil"), 9_000)
        XCTAssertEqual(money("uns 9k guardados"), 9_000)
        XCTAssertEqual(money("9000 reais"), 9_000)
        XCTAssertEqual(money("save $5,000"), 5_000)
        XCTAssertEqual(money("R$ 1.234,50"), 1_234.5)
        XCTAssertEqual(money("R$ 2 mil"), 2_000)
        XCTAssertNil(money("perder 6 kg"), "tipo errado é ignorado")
        XCTAssertNil(money("ler 12 livros"))
    }

    func testPesoDistanciaEContagem() {
        XCTAssertEqual(NumberFinder.find(.weight, in: "perder 6 kg", days: 90), FoundNumber(value: 6, unit: .kilograms))
        XCTAssertEqual(NumberFinder.find(.weight, in: "perder 6 quilos", days: 90)?.value, 6)
        XCTAssertNil(NumberFinder.find(.weight, in: "perder 40 kg", days: 90), "acima de 30 kg em 90 dias")
        XCTAssertEqual(NumberFinder.find(.weight, in: "perder 40 kg", days: 365)?.value, 40)
        XCTAssertNil(NumberFinder.find(.weight, in: "perder 60 kg", days: 365), "acima de 50 kg em 1 ano")
        XCTAssertEqual(NumberFinder.find(.distance, in: "correr 10 km", days: 90), FoundNumber(value: 10, unit: .kilometers))
        XCTAssertEqual(NumberFinder.find(.distance, in: "run a 5k", days: 90)?.value, 5)
        XCTAssertNil(NumberFinder.find(.distance, in: "correr 200 km", days: 365), "acima de 100 km")
        XCTAssertEqual(NumberFinder.find(.count, in: "Ler 12 livros este ano", days: 365), FoundNumber(value: 12, unit: .items("livros")))
        XCTAssertNil(NumberFinder.find(.count, in: "ler 500 livros", days: 365), "acima de 365")
        XCTAssertNil(NumberFinder.find(.count, in: "meditar 10 minutos por dia", days: 365), "tempo não é contagem")
        XCTAssertNil(NumberFinder.find(.weight, in: "juntar R$ 9.000", days: 90))
    }

    // Regra 4
    func testMesEscritoGanhaDoPrazoSeCouber() {
        let october = DeadlineFinder.find(tokens: TextMatch.tokens("viajar em outubro de 2027"), today: today, horizon: .year)
        XCTAssertEqual(october.month, MonthKey(year: 2027, month: 10))
        XCTAssertEqual(october.days, today.days(until: DayKey(year: 2027, month: 10, day: 31)!))
        let tooFar = DeadlineFinder.find(tokens: TextMatch.tokens("viajar em outubro de 2027"), today: today, horizon: .ninetyDays)
        XCTAssertEqual(tooFar.days, 90, "não cabe em 90 dias: vale o prazo escolhido")
        let march = DeadlineFinder.find(tokens: TextMatch.tokens("até março"), today: today, horizon: .year)
        XCTAssertEqual(march.month, MonthKey(year: 2027, month: 3), "sem ano: o próximo março")
        let may = DeadlineFinder.find(tokens: TextMatch.tokens("I may run"), today: today, horizon: .year)
        XCTAssertEqual(may.days, 365, "\"may\" sem ano é verbo")
        XCTAssertEqual(DeadlineFinder.find(tokens: TextMatch.tokens("by May 2027"), today: today, horizon: .year).month,
                       MonthKey(year: 2027, month: 5))
        XCTAssertEqual(Formatting.month(MonthKey(year: 2027, month: 10)!, .ptBR), "outubro de 2027")
        XCTAssertEqual(Formatting.month(MonthKey(year: 2027, month: 10)!, .en), "October 2027")
    }

    // Regra 5
    func testLugarViraApelido() throws {
        let library = try LibraryFolder.library
        let plan = Personalization.plan(dream: "Quero conhecer o Japão em outubro de 2027", area: .travel, horizon: .year,
                                        language: .ptBR, today: today, library: library)
        XCTAssertEqual(plan.response.goal.nickname, "Japão")
        XCTAssertTrue(plan.response.goal.text.contains("Japão"), plan.response.goal.text)
        XCTAssertTrue(plan.response.goal.text.contains("outubro de 2027"), plan.response.goal.text)
        let en = Personalization.plan(dream: "Trip to Japan", area: .travel, horizon: .year, language: .en, today: today,
                                      library: library)
        XCTAssertEqual(en.response.goal.nickname, "Japan")
        XCTAssertEqual(PlaceFinder.find(tokens: TextMatch.tokens("morar na coreia do sul"), places: library.places)?.id,
                       "coreia-do-sul", "o nome mais longo ganha")
        let finances = Personalization.plan(dream: "juntar dinheiro para ir ao japao", area: .finances, horizon: .year,
                                            language: .ptBR, today: today, library: library)
        XCTAssertEqual(finances.response.goal.nickname, "Japão", "o lugar vale em qualquer área")
    }

    func testSemLugarOApelidoEDaReceitaOuDaArea() throws {
        let library = try LibraryFolder.library
        let plan = Personalization.plan(dream: "montar minha reserva de emergencia", area: .finances, horizon: .year,
                                        language: .ptBR, today: today, library: library)
        let recipe = library.area(.finances).recipes.first { $0.id == plan.recipeID }
        XCTAssertEqual(plan.response.goal.nickname, recipe?.nickname?.ptBR)
        let long = LibraryPlace(id: "x", names: [.ptBR: ["ilhas distantes"]], place: LocalizedText(ptBR: "Ilhas Muito Distantes", en: "x"),
                                fromPlace: LocalizedText(ptBR: "x", en: "x"), toPlace: LocalizedText(ptBR: "x", en: "x"))
        var generic = LibraryFallback.area(.leisure).generic
        generic.nickname = nil
        XCTAssertEqual(Personalization.nickname(place: long, recipe: generic, area: .leisure, language: .ptBR), "Lazer",
                       "lugar com 3 palavras não cabe: vale o nome curto da área")
    }

    // Regras 6 e 8
    func testParcelaCabeNoPrazo() throws {
        let library = try LibraryFolder.library
        let plan = Personalization.plan(dream: "Juntar R$ 9.000 para a reserva até outubro de 2027", area: .finances,
                                        horizon: .year, language: .ptBR, today: today, library: library)
        XCTAssertEqual(plan.response.goal.number, 9_000)
        XCTAssertEqual(plan.response.goal.days, 324)
        let installments = plan.response.habits.filter { $0.value != nil }
        XCTAssertFalse(installments.isEmpty, "\(plan.recipeID): hábito com a parcela")
        for habit in installments {
            let periods = Installment.periods(habit.frequency, days: plan.response.goal.days)
            let value = try XCTUnwrap(habit.value)
            XCTAssertLessThanOrEqual(Int((9_000 / value).rounded(.up)), periods,
                                     "\(habit.title): a parcela termina dentro do prazo")
            XCTAssertGreaterThanOrEqual(value * Double(periods), 9_000)
        }
        let monthly = installments.first { $0.frequency == .monthly }
        if let monthly { XCTAssertTrue(monthly.title.contains("R$ 900 por mês"), monthly.title) }
        let goal = PlanMapper.goal(from: plan.response, area: .finances, dreamID: nil, today: today, priorityRank: 1)
        XCTAssertEqual(goal.plan.recurringActions.first { $0.amountPerOccurrence != nil }?.targetTotal, 9_000,
                       "a tela mostra R$ 0 de R$ 9.000")
    }

    func testMetaDoJapaoDaDemonstracaoCabeNoPrazo() throws {
        // Começou em maio de 2026: 7 depósitos de R$ 500 (maio a novembro) + 11 que faltam (dezembro a outubro de 2027) = 18.
        let japan = try XCTUnwrap(DemoContent.snapshot(language: .ptBR).goals.first { $0.nickname == "Japão" })
        let saving = try XCTUnwrap(japan.plan.recurringActions.first { $0.targetTotal != nil })
        let deadline = try XCTUnwrap(japan.targetDate)
        XCTAssertEqual(Installment.periodsLeft(saving, deadline: deadline, today: DemoContent.today), 11)
        XCTAssertTrue(Installment.fits(saving, deadline: deadline, today: DemoContent.today), "faltam R$ 5.500: 11 × R$ 500")
        XCTAssertFalse(Installment.fits(saving, deadline: DayKey(year: 2027, month: 6, day: 30)!, today: DemoContent.today),
                       "com prazo em junho de 2027, R$ 500 por mês não fecha")
    }

    func testPlanoNovoNuncaTemMaisParcelasQueMesesAteOPrazo() throws {
        let library = try LibraryFolder.library
        for (dream, horizon) in [("Juntar R$ 9.000 até outubro de 2027", AIHorizon.year), ("Guardar 9 mil", .year),
                                 ("Juntar R$ 9.000", .ninetyDays), ("Guardar R$ 50.000 para a reserva", .ninetyDays)] {
            let plan = Personalization.plan(dream: dream, area: .finances, horizon: horizon, language: .ptBR, today: today,
                                            library: library)
            let goal = PlanMapper.goal(from: plan.response, area: .finances, dreamID: nil, today: today, priorityRank: 1)
            let deadline = try XCTUnwrap(goal.targetDate)
            for habit in goal.plan.recurringActions where habit.targetTotal != nil {
                XCTAssertTrue(Installment.fits(habit, deadline: deadline, today: today), "\(dream): \(habit.title)")
            }
        }
        let tooLong = RecurringAction(title: "Guardar R$ 500", frequency: .monthly, amountPerOccurrence: 500, targetTotal: 9_000)
        XCTAssertFalse(Installment.fits(tooLong, deadline: DayKey(year: 2027, month: 10, day: 31)!, today: today),
                       "18 parcelas não cabem em 11 meses")
    }

    func testParcelaDe10MesesNaoViraDe18() {
        XCTAssertEqual(Installment.periods(.monthly, days: 304), 10)
        XCTAssertEqual(Installment.amount(total: 5_000, frequency: .monthly, days: 304, wholeUnits: true), 500)
        XCTAssertEqual(Installment.amount(total: 9_000, frequency: .monthly, days: 545, wholeUnits: true), 500,
                       "18 meses só com prazo de 18 meses")
        XCTAssertEqual(Installment.amount(total: 1_000, frequency: .weekly, days: 90, wholeUnits: true), 84, "12 semanas, para cima")
    }

    func testSemNumeroVaiAVersaoSemNumeroESaemOsHabitosQuePrecisam() throws {
        let library = try LibraryFolder.library
        let plan = Personalization.plan(dream: "juntar para a reserva", area: .finances, horizon: .year, language: .ptBR,
                                        today: today, library: library)
        XCTAssertNil(plan.response.goal.number)
        XCTAssertTrue(plan.response.habits.allSatisfy { $0.value == nil })
        XCTAssertTrue(plan.response.isValid)
        XCTAssertFalse(plan.response.goal.text.contains("{"))
    }

    func testLacunaSemDadoPulaAFrase() {
        let fill = Fill(values: ["mes": "março de 2027", "apelido": "Corpo"], number: nil, place: nil, days: 90, language: .ptBR)
        XCTAssertNil(fill.render(LocalizedText(ptBR: "Viajar {paraLugar}", en: "x")))
        XCTAssertEqual(fill.render(LocalizedText(ptBR: "Cuidar do {apelido} até {mes}", en: "x")), "Cuidar do Corpo até março de 2027")
    }

    // Regra 7
    func testMesmaEscolhaNoMesmoDia() throws {
        let library = try LibraryFolder.library
        func run(_ day: DayKey) -> [String] {
            Personalization.plan(dream: "Correr 10 km", area: .healthAndBody, horizon: .ninetyDays, language: .ptBR,
                                 today: day, library: library).response.affirmations
        }
        XCTAssertEqual(run(today), run(today))
        XCTAssertTrue((3...5).contains(run(today).count))
    }

    func testFormatosDosValores() {
        XCTAssertEqual(Formatting.amount(9_000, unit: .money, .ptBR), "R$ 9.000")
        XCTAssertEqual(Formatting.amount(9_000, unit: .money, .en), "$9,000")
        XCTAssertEqual(Formatting.amount(6.5, unit: .kilograms, .ptBR), "6,5 kg")
        XCTAssertEqual(Formatting.installment(900, unit: .money, frequency: .monthly, .ptBR), "R$ 900 por mês")
        XCTAssertEqual(Formatting.installment(900, unit: .money, frequency: .monthly, .en), "$900 a month")
    }

    func testPlanoBDoServicoEOMotor() async {
        let service = AIService(client: nil, hasConsent: false,
                                context: AIRequestContext(installationID: UUID(), language: .ptBR))
        let outcome = await service.makePlan(dream: "Juntar R$ 9.000 para a reserva", area: .finances, horizon: .year,
                                             today: today)
        XCTAssertEqual(outcome.value, Personalization.plan(dream: "Juntar R$ 9.000 para a reserva", area: .finances,
                                                           horizon: .year, language: .ptBR, today: today).response)
    }
}

/// Item 21: os sonhos do Redator (`sonhos_teste.json`; 44 com as áreas da rodada 10). O motor acerta a receita em 9 de cada 10.
final class DreamSetTests: XCTestCase {
    struct Case: Decodable {
        let sonho: String
        let area: String
        let idioma: String
        let receitaEsperada: String
    }

    func testOsSonhosDoRedator() throws {
        let url = LibraryFolder.url.appendingPathComponent("sonhos_teste.json")
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw XCTSkip("AVISO: conteudo/biblioteca/sonhos_teste.json ainda não existe (R5 do Redator)")
        }
        let cases = try JSONDecoder().decode([Case].self, from: Data(contentsOf: url))
        let library = try LibraryFolder.library
        let today = DayKey(year: 2026, month: 12, day: 11)!
        var misses: [String] = []
        for c in cases {
            guard let area = LifeArea(rawValue: c.area) else { misses.append("área desconhecida: \(c.area)"); continue }
            let language: AILanguage = c.idioma == "en" ? .en : .ptBR
            let plan = Personalization.plan(dream: c.sonho, area: area, horizon: .year, language: language, today: today,
                                            library: library)
            XCTAssertTrue(plan.response.isValid, c.sonho)
            if plan.recipeID != c.receitaEsperada { misses.append("\(c.sonho) → \(plan.recipeID) (esperado \(c.receitaEsperada))") }
        }
        let hits = cases.count - misses.count
        print("SONHOS: \(hits) de \(cases.count) certos")
        XCTAssertEqual(cases.count, 44, "o conjunto tem 44 sonhos")
        XCTAssertGreaterThanOrEqual(hits, 40, "acertos: \(hits) de \(cases.count)\n" + misses.joined(separator: "\n"))
    }
}

/// Item 21: revisão guiada e títulos dos murais pelo motor.
final class PersonalizationReviewTests: XCTestCase {
    let today = DayKey(year: 2026, month: 12, day: 11)!

    private func goal(walks: Int, times: Int = 3, steadyWeeks: Bool = false) -> Goal {
        var walk = RecurringAction(title: "Caminhar 30 minutos", frequency: .weekly, timesPerPeriod: times)
        let start = DayKey(year: 2026, month: 12, day: 7)!  // segunda da semana de hoje
        for i in 0..<walks { _ = walk.markDone(on: start.adding(days: i)) }
        if steadyWeeks {
            for week in 1...3 {
                for i in 0..<times { _ = walk.markDone(on: start.adding(days: -7 * week + i)) }
            }
        }
        return Goal(area: .healthAndBody, text: "Correr", priorityRank: 1,
                    plan: ActionPlan(recurringActions: [walk]), nickname: "Corpo")
    }

    private let stuck = AIReviewRequest.Answers(wentWell: "", gotStuck: "semana corrida, sem tempo nenhum", change: "")

    func testFracoSugereUmaVezAMenos() throws {
        let library = try LibraryFolder.library
        let review = try XCTUnwrap(Personalization.review(goal: goal(walks: 0), answers: stuck, today: today, language: .ptBR,
                                                          library: library))
        XCTAssertEqual(review.adjustments, [.init(habit: "Caminhar 30 minutos", timesPerPeriod: 2)])
        XCTAssertTrue(review.isValid)
        XCTAssertFalse(review.suggestion.contains("{"), review.suggestion)
        XCTAssertTrue(review.suggestion.lowercased().contains("caminhar 30 minutos"), review.suggestion)
    }

    func testMedioMantem() throws {
        let library = try LibraryFolder.library
        let review = try XCTUnwrap(Personalization.review(goal: goal(walks: 2), answers: stuck, today: today, language: .en,
                                                          library: library))
        XCTAssertTrue(review.adjustments.isEmpty)
    }

    func testForteSobeSoDepoisDeTresSemanas() throws {
        let library = try LibraryFolder.library
        let first = try XCTUnwrap(Personalization.review(goal: goal(walks: 3), answers: stuck, today: today, language: .ptBR,
                                                         library: library))
        XCTAssertTrue(first.adjustments.isEmpty, "forte na 1ª semana: só elogia")
        let steady = try XCTUnwrap(Personalization.review(goal: goal(walks: 3, steadyWeeks: true), answers: stuck, today: today,
                                                          language: .ptBR, library: library))
        XCTAssertEqual(steady.adjustments, [.init(habit: "Caminhar 30 minutos", timesPerPeriod: 4)])
    }

    func testMotivoLidoPorPalavras() throws {
        let library = try LibraryFolder.library
        let review = try XCTUnwrap(library.review)
        XCTAssertEqual(Personalization.motive(of: "andei sem tempo, agenda lotada", in: review)?.id, "tempo")
        XCTAssertEqual(Personalization.motive(of: "I was so tired", in: review)?.id, "cansaco")
        XCTAssertEqual(Personalization.motive(of: "nada a declarar", in: review)?.id, "outro")
    }

    func testSemRevisaoJsonNaoSugere() {
        XCTAssertNil(Personalization.review(goal: goal(walks: 0), answers: stuck, today: today, language: .ptBR,
                                            library: PersonalizationLibrary(areas: [:])))
    }

    func testTitulosDosMurais() throws {
        let library = try LibraryFolder.library
        let goals = DemoContent.snapshot(language: .ptBR, onboardingDone: true).goals
        let first = try XCTUnwrap(Personalization.boardTitle(index: 0, goals: goals, focus: .finances, today: today,
                                                             language: .ptBR, seed: 1, library: library))
        XCTAssertFalse(first.contains("{"), first)
        let second = try XCTUnwrap(Personalization.boardTitle(index: 1, goals: goals, focus: .finances, today: today,
                                                              language: .ptBR, seed: 1, library: library))
        XCTAssertTrue(second.contains("Finanças"), "2º mural: o foco do mês — \(second)")
        let third = try XCTUnwrap(Personalization.boardTitle(index: 2, goals: Array(goals.prefix(1)), focus: nil, today: today,
                                                             language: .en, seed: 1, library: library))
        XCTAssertFalse(third.contains("{"), third)
        XCTAssertNil(Personalization.boardTitle(index: 0, goals: goals, focus: nil, today: today, language: .ptBR, seed: 1,
                                                library: PersonalizationLibrary(areas: [:])), "sem murais.json: títulos antigos")
    }

    func testMuraisDoPlanoBUsamABiblioteca() {
        let snapshot = DemoContent.snapshot(language: .ptBR, onboardingDone: true)
        let boards = BoardsMapper.planB(goals: snapshot.goals, focus: .finances, quantity: 3, catalog: DemoContent.subthemeCatalog,
                                        today: today, seed: 7, language: .ptBR)
        XCTAssertEqual(boards.count, 3)
        XCTAssertTrue(boards.allSatisfy { !($0.title ?? "").isEmpty && !($0.title ?? "").contains("{") })
        XCTAssertTrue(boards.allSatisfy { $0.affirmation != nil })
    }
}
