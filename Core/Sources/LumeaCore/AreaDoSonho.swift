import Foundation

// A área do sonho, achada enquanto ela escreve (o "+" de Metas; revisão da rodada 8a, 22/12).
//
// As receitas da biblioteca foram feitas para escolher dentro de uma área. Entre as áreas, a mesma palavra aparece em
// várias ("amigos" em Lazer e em Viagens, "curso" em Carreira e em Estudos). Aqui ficam as regras de desempate:
// - a palavra repetida tem uma área dona (`owners`);
// - há palavras que dizem o jeito, não o assunto ("juntar", "aprender a"): só decidem quando não há mais nada (`hints`);
// - em Viagens, com quem ela vai não conta; em Finanças, "celular" só conta com "comprar" (`notSubject`, `boughtObjects`);
// - "viajar" e o nome de um lugar puxam para Viagens.
// `AreaDoSonhoTests` mede o acerto em 287 sonhos. Mexeu aqui ou nas palavras da biblioteca: rode o teste.

struct KeywordIndex: Sendable {
    struct Word: Sendable {
        var parts: [String]
        var needsBuying: Bool
        /// "10k": distância em Saúde, valor em "juntar 10k".
        var isRunDistance: Bool
    }

    /// Por área, na ordem do empate (`tieOrder`): por receita, as expressões que contam.
    let areas: [(area: LifeArea, recipes: [[Word]])]
    let places: [[String]]

    static let bundled = KeywordIndex(library: .bundled)

    /// Quem ganha no empate. É fixa, e não a ordem das telas: "francês" também é nome de praia, e "aprender francês" é Estudos.
    static let tieOrder: [LifeArea] = [
        .healthAndBody, .finances, .career, .studies, .love, .selfCare, .family, .spirituality, .home, .travel, .personalGrowth, .leisure,
    ]

    // MARK: As regras

    /// A área dona de cada palavra que está em mais de uma.
    static let owners: [String: LifeArea] = {
        let words: [(LifeArea, [String])] = [
            (.studies, ["certificacao", "certificado", "capacitacao", "treinamento", "especializacao", "concurso", "diploma",
                        "doutorado", "mestrado", "enem", "faculdade", "formatura", "graduacao", "universidade", "vestibular",
                        "tcc", "oab", "residencia", "pos", "pos graduacao", "posgraduacao", "idioma", "ingles", "espanhol",
                        "frances", "italiano", "bar exam", "bootcamp", "certificate", "certification", "college", "degree",
                        "english", "entrance exam", "exam", "french", "italian", "language", "phd", "spanish", "thesis",
                        "training", "university", "study"]),
            (.leisure, ["jogos", "games", "game night", "acampar", "bicicleta", "camping", "cozinhar", "desenhar", "danca", "fotografar", "fotografia",
                        "gastronomia", "piano", "violao", "pintar", "pintura", "show", "surf", "trilha", "passeio", "natureza",
                        "instrumento", "nature", "cook", "cooking", "dance", "draw", "guitar", "hike", "paint", "painting",
                        "photography"]),
            (.healthAndBody, ["esporte", "ciclismo", "nadar", "pedalar", "energia", "exame", "swim", "sport", "cycling", "food"]),
            (.family, ["aniversario", "avos", "filhos", "brincar", "amigos", "amigas", "amizade", "birthday", "grandparents", "holiday",
                       "friends", "friendship"]),
            (.love, ["bodas", "casal", "namorad", "romance", "couple", "partner", "romantic"]),
            // Decisão 56: cuidar de si é uma área; antes, estas palavras ficavam entre Amor e Saúde.
            (.selfCare, ["autocuidado", "cuidar de mim", "cuidar mais de mim", "me cuidar", "amor proprio", "autoestima", "beleza", "pele",
                         "cabelo", "unha", "maquiagem", "massagem", "spa", "self care", "selfcare", "self love", "selflove",
                         "self esteem", "selfesteem", "take care of myself", "skin", "skincare", "hair", "nails", "beauty", "makeup",
                         "massage", "tempo para mim", "time for myself", "dia de spa"]),
            (.personalGrowth, ["acordar cedo", "confianca", "autoconfianca", "autoconhecimento", "diario", "journaling", "evoluir",
                               "foco", "me conhecer", "mente", "terapia", "rotina da manha", "recomecar", "confidence", "focus",
                               "journal", "know myself", "therapy", "morning routine", "routine", "wake up early"]),
            (.home, ["imovel", "first home", "desapego", "organizacao", "organize", "down payment", "relocate", "chores"]),
            (.career, ["home office", "programar", "habilidade", "falar em publico", "skill", "public speaking", "balance", "burnout"]),
            (.spirituality, ["emocoes", "emotions", "proposito", "respirar", "ritual", "presente", "presenca", "perdao", "perdoar", "purpose", "forgive"]),
            (.travel, ["cachoeira", "lua de mel", "intercambio", "waterfall", "honeymoon", "ocean", "visit", "exchange"]),
            (.finances, ["orcamento", "budget", "afford"]),
        ]
        var result: [String: LifeArea] = [:]
        for (area, list) in words { for word in list { result[word] = area } }
        return result
    }()

    /// Dizem o jeito, não o assunto: "juntar R$ 30 mil para o casamento" é Amor, "aprender piano" é Lazer.
    static let hints: [String: LifeArea] = {
        let words: [(LifeArea, [String])] = [
            (.finances, ["juntar dinheiro", "guard", "guardar", "economi", "economizar", "poupar", "poupanca", "caixinha", "grana",
                         "save", "saving", "savings", "put aside", "set aside"]),
            (.studies, ["aprender", "aprender a", "aula", "aulas", "curso", "cursos", "fazer um curso", "learn", "learn to",
                        "learning", "class", "course"]),
            (.healthAndBody, ["saudavel", "healthy"]),
            (.love, ["encontrar"]),
            (.family, ["play"]),
        ]
        var result: [String: LifeArea] = [:]
        for (area, list) in words { for word in list { result[word] = area } }
        return result
    }()

    /// "Juntar" também é juntar gente: sozinho, só vale para Finanças com um valor no sonho.
    static let gather = "juntar"

    /// Não dizem a área em lugar nenhum.
    static let ignored: Set<String> = ["por mes", "a month", "per month", "grow"]

    /// Não contam nesta área: em Viagens, com quem ela vai; em Finanças, o "organizar" que serve para tudo.
    static let notSubject: [LifeArea: Set<String>] = [
        .travel: ["familia", "grupo", "mae", "romantica", "criancas", "marido", "esposa", "family", "group", "anniversary",
                  "parents", "kids", "children", "husband", "wife"],
        .finances: ["organiz"],
    ]

    /// Em Finanças, só contam com um verbo de comprar ("usar menos o celular" não é compra).
    static let boughtObjects: Set<String> = ["celular", "computador", "notebook", "equipamento", "laptop", "computer"]
    static let buyingWords = ["comprar", "trocar", "financiar", "buy", "afford"]

    /// Contam para achar a área, mas não ajudam a escolher dentro dela (por isso não estão na biblioteca).
    static let extras: [LifeArea: [String]] = [
        .family: ["familia", "family", "cachorro", "cachorra", "gato", "gata", "pet", "dog", "cat", "puppy"],
        .spirituality: ["mais fe"],
    ]

    /// Só a palavra inteira (ou o plural): "bebe" não é "beber", "moto" não é "motorista", "skin" não é "skinny", "massa" não é
    /// "massagem". As de até 3 letras também.
    static let wholeWords: Set<String> = ["bebe", "baby", "moto", "skin", "massa"]

    static let travelWords = ["viaj", "viagem", "viagens", "travel", "trip", "mochil"]

    // MARK: Montar

    init(library: PersonalizationLibrary) {
        areas = Self.tieOrder.map { area in
            let areaLibrary = library.area(area)
            var lists: [[String]] = ([areaLibrary.generic] + areaLibrary.recipes).map(\.allWords)
            lists += (Self.extras[area] ?? []).map { [$0] }
            return (area, lists.map { list in list.compactMap { Self.word($0, in: area) } })
        }
        var names = Set<[String]>()
        for place in library.places {
            for name in place.names.values.flatMap({ $0 }) { names.insert(TextMatch.tokens(name)) }
        }
        places = names.filter { !$0.isEmpty }
    }

    /// A palavra da biblioteca, se ela conta nesta área.
    private static func word(_ text: String, in area: LifeArea) -> Word? {
        let parts = TextMatch.tokens(text)
        let key = parts.joined(separator: " ")
        if parts.isEmpty || key == gather || hints[key] != nil || ignored.contains(key) { return nil }
        if let owner = owners[key], owner != area { return nil }
        if notSubject[area]?.contains(key) == true { return nil }
        let isDistance = parts.count == 1 && key.hasSuffix("k") && Int(key.dropLast()) != nil
        return Word(parts: parts, needsBuying: area == .finances && boughtObjects.contains(key), isRunDistance: isDistance)
    }

    // MARK: Achar

    /// A área com mais palavras numa receita só; no empate, a de expressões mais longas; depois, `tieOrder`.
    func detectArea(dream text: String) -> LifeArea? {
        let dream = DreamWords(text)
        guard !dream.tokens.isEmpty else { return nil }
        let hinted = Self.hinted(dream)
        let saves = hinted.contains(.finances)
        let gathers = dream.contains([Self.gather])
        let buys = Self.buyingWords.contains { dream.contains([$0]) }

        var best: (area: LifeArea?, count: Int, length: Int) = (nil, 0, 0)
        for (area, recipes) in areas {
            var top: (count: Int, length: Int) = (0, 0)
            for words in recipes {
                var count = 0
                var length = 0
                for word in words {
                    if word.needsBuying && !buys { continue }
                    if word.isRunDistance && (saves || gathers) { continue }
                    guard dream.contains(word.parts) else { continue }
                    count += 1
                    length += word.parts.count
                }
                if count > top.count || (count == top.count && length > top.length) { top = (count, length) }
            }
            if area == .travel {
                if Self.travelWords.contains(where: { dream.contains([$0]) }) { top.count += 2 }
                if places.contains(where: { dream.containsExactly($0) }) { top.count += 1; top.length += 1 }
            }
            if top.count > best.count || (top.count == best.count && top.count > 0 && top.length > best.length) {
                best = (area, top.count, top.length)
            }
        }
        if let area = best.area { return area }
        if saves { return .finances }
        if gathers && NumberFinder.find(.money, in: text, days: AIHorizon.year.days) != nil { return .finances }
        return [LifeArea.studies, .healthAndBody, .love, .family].first { hinted.contains($0) }
    }

    /// O sonho fala em guardar dinheiro ("juntar", "economizar", "save").
    static func mentionsSaving(_ text: String) -> Bool {
        let dream = DreamWords(text)
        return dream.contains([gather]) || hinted(dream).contains(.finances)
    }

    private static func hinted(_ dream: DreamWords) -> Set<LifeArea> {
        var result = Set<LifeArea>()
        for (word, area) in hints where dream.contains(word.split(separator: " ").map(String.init)) { result.insert(area) }
        return result
    }
}

/// As palavras do sonho, prontas para comparar com a biblioteca a cada tecla.
struct DreamWords {
    let tokens: [String]
    private let whole: Set<String>
    /// Todos os começos de cada palavra ("econom" pega "economia"): a maioria das palavras se resolve numa consulta.
    private let prefixes: Set<String>

    init(_ text: String) {
        tokens = TextMatch.tokens(text)
        whole = Set(tokens)
        var all = Set<String>()
        for token in tokens {
            var prefix = ""
            for character in token { prefix.append(character); all.insert(prefix) }
        }
        prefixes = all
    }

    /// A expressão aparece, nessa ordem. O começo da palavra vale só para a última, e não nas curtas nem nas de `wholeWords`.
    func contains(_ parts: [String]) -> Bool {
        guard let last = parts.last, parts.count <= tokens.count else { return false }
        let exact = last.count <= 3 || KeywordIndex.wholeWords.contains(last)
        let found = exact ? (whole.contains(last) || whole.contains(last + "s")) : prefixes.contains(last)
        guard found else { return false }
        if parts.count == 1 { return true }
        for start in 0...(tokens.count - parts.count) {
            let end = tokens[start + parts.count - 1]
            let ends = exact ? (end == last || end == last + "s") : end.hasPrefix(last)
            if ends && Array(tokens[start..<(start + parts.count - 1)]) == Array(parts.dropLast()) { return true }
        }
        return false
    }

    /// O nome de um lugar, com as palavras inteiras.
    func containsExactly(_ name: [String]) -> Bool {
        guard let first = name.first, whole.contains(first) else { return false }
        return TextMatch.containsExactly(name, in: tokens)
    }
}
