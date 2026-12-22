import Foundation

// Biblioteca de personalização (decisão 36, docs/PERSONALIZACAO.md).
//
// O conteúdo é do Redator, em `conteudo/biblioteca/*.json`. O app leva uma cópia dentro do código
// (`BibliotecaGerada.swift`, gerada por `Core/scripts/gerar_biblioteca.py`), porque assim funciona igual no
// Windows, no Linux do GitHub e no iPhone, sem depender de recurso de pacote. Um teste confere que a cópia
// está igual aos arquivos (`LibraryFilesTests`).

/// Tipo do número que a receita procura no sonho.
public enum LibraryNumberKind: String, Codable, Sendable, CaseIterable {
    case money = "dinheiro"
    case weight = "peso"
    case distance = "distancia"
    case count = "contagem"
    case none = "nenhum"
}

/// Uma receita: o que o motor escolhe e preenche para um tipo de sonho.
public struct LibraryRecipe: Sendable, Equatable {
    public struct Habit: Sendable, Equatable {
        public var title: LocalizedText
        public var frequency: AIFrequency
        public var timesPerPeriod: Int
        public var needsNumber: Bool
        public var needsPlace: Bool
    }

    public struct Task: Sendable, Equatable {
        public var title: LocalizedText
        public var days: Int
    }

    public struct Milestone: Sendable, Equatable {
        public var title: LocalizedText
        /// De 0 a 1: o marco cai nessa fração do prazo.
        public var fraction: Double
    }

    public struct Subtheme: Sendable, Equatable {
        public var id: String
        public var weight: Int
    }

    public var id: String
    /// Palavras por idioma, como estão no arquivo (o motor normaliza na hora de comparar).
    public var words: [AILanguage: [String]]
    public var subthemes: [Subtheme]
    public var numberKind: LibraryNumberKind
    public var nickname: LocalizedText?
    /// Versões da meta, na ordem em que o motor tenta: `metaLugar`, `meta`, `metaSemNumero`, `metaSemLugar`.
    public var goalVersions: [LocalizedText]
    public var habits: [Habit]
    public var tasks: [Task]
    public var milestones: [Milestone]
    public var affirmations: [LocalizedText]

    /// Todas as palavras, dos dois idiomas (o sonho pode vir misturado).
    public var allWords: [String] {
        var seen = Set<String>()
        return (words[.ptBR, default: []] + words[.en, default: []]).filter { seen.insert($0).inserted }
    }
}

/// As receitas de uma área: 8, mais a genérica (usada quando nenhuma combina).
public struct LibraryArea: Sendable, Equatable {
    public var area: LifeArea
    public var generic: LibraryRecipe
    public var recipes: [LibraryRecipe]
    /// Rodada 8a: o "Seu plano" da área (`plano` no arquivo). `nil`: valem as receitas (`AreaPlanContent.fromRecipes`).
    public var plan: AreaPlanContent? = nil
}

/// Um destino de `lugares.json`.
public struct LibraryPlace: Sendable, Equatable {
    public var id: String
    public var names: [AILanguage: [String]]
    /// "Japão"
    public var place: LocalizedText
    /// "do Japão"
    public var fromPlace: LocalizedText
    /// "para o Japão"
    public var toPlace: LocalizedText
}

/// A biblioteca inteira, já lida.
public struct PersonalizationLibrary: Sendable, Equatable {
    public var areas: [LifeArea: LibraryArea]
    public var places: [LibraryPlace]
    /// `afirmacoes.json`: afirmações gerais por área (completam as da receita).
    public var generalAffirmations: [LifeArea: [LocalizedText]]
    /// `revisao.json`: frases por faixa e sugestões por motivo. Sem ele, a revisão não sugere nada.
    public var review: ReviewLibrary?
    /// `murais.json`: modelos de título. Sem ele, valem os títulos antigos ("Meu ano", nome da área).
    public var boardTitles: BoardTitleLibrary?

    public init(areas: [LifeArea: LibraryArea], places: [LibraryPlace] = [],
                generalAffirmations: [LifeArea: [LocalizedText]] = [:], review: ReviewLibrary? = nil,
                boardTitles: BoardTitleLibrary? = nil) {
        self.areas = areas
        self.places = places
        self.generalAffirmations = generalAffirmations
        self.review = review
        self.boardTitles = boardTitles
    }

    /// A área, ou a genérica de emergência (receitas antigas do plano B) se o arquivo dela faltar.
    public func area(_ area: LifeArea) -> LibraryArea {
        areas[area] ?? LibraryFallback.area(area)
    }

    /// A biblioteca que vai no app. Arquivo com erro de forma é pulado (vale o de emergência da área);
    /// o validador (`LibraryFilesTests`) é quem acusa o erro.
    public static let bundled: PersonalizationLibrary = {
        var files: [String: Data] = [:]
        for (name, text) in BibliotecaGerada.arquivos { files[name] = Data(text.utf8) }
        return lenient(files: files)
    }()

    /// Lê os arquivos pelo nome (sem `.json`), pulando os que não abrem.
    public static func lenient(files: [String: Data]) -> PersonalizationLibrary {
        var library = PersonalizationLibrary(areas: [:])
        for (name, data) in files {
            try? library.read(name: name, data: data)
        }
        return library
    }

    /// Lê os arquivos pelo nome, parando no primeiro erro (o validador usa este).
    public static func strict(files: [String: Data]) throws -> PersonalizationLibrary {
        var library = PersonalizationLibrary(areas: [:])
        for name in files.keys.sorted() {
            do {
                try library.read(name: name, data: files[name]!)
            } catch {
                throw LibraryError.file(name, String(describing: error))
            }
        }
        return library
    }

    private mutating func read(name: String, data: Data) throws {
        let decoder = JSONDecoder()
        if let area = LifeArea(rawValue: name) {
            let raw = try decoder.decode(RawArea.self, from: data)
            guard raw.area == area.rawValue else { throw LibraryError.file(name, "campo area diferente do nome do arquivo") }
            areas[area] = LibraryArea(area: area, generic: raw.generica.recipe, recipes: raw.receitas.map(\.recipe),
                                      plan: try raw.plano?.content(area: area))
        } else if name == "lugares" {
            places = try decoder.decode([RawPlace].self, from: data).map(\.place)
        } else if name == "afirmacoes" {
            let raw = try decoder.decode([String: [LibText]].self, from: data)
            for (key, list) in raw {
                guard let area = LifeArea(rawValue: key) else { throw LibraryError.file(name, "área desconhecida: \(key)") }
                generalAffirmations[area] = list.map(\.text)
            }
        } else if name == "revisao" {
            review = try decoder.decode(RawReview.self, from: data).library()
        } else if name == "murais" {
            boardTitles = try decoder.decode(RawBoardTitles.self, from: data).library()
        }
        // sonhos_teste.json é só do teste.
    }
}

public enum LibraryError: Error, Equatable, CustomStringConvertible {
    case file(String, String)
    public var description: String {
        switch self {
        case .file(let name, let message): "\(name).json: \(message)"
        }
    }
}

// MARK: - Formato dos arquivos

/// `{ "pt-BR": "...", "en": "..." }`
struct LibText: Decodable {
    let ptBR: String
    let en: String
    enum CodingKeys: String, CodingKey { case ptBR = "pt-BR", en }
    var text: LocalizedText { LocalizedText(ptBR: ptBR, en: en) }
}

/// `{ "pt-BR": [...], "en": [...] }`
struct LibWords: Decodable {
    let ptBR: [String]
    let en: [String]
    enum CodingKeys: String, CodingKey { case ptBR = "pt-BR", en }
    var byLanguage: [AILanguage: [String]] { [.ptBR: ptBR, .en: en] }
}

struct RawArea: Decodable {
    let area: String
    let generica: RawRecipe
    let receitas: [RawRecipe]
    let plano: RawPlan?
}

/// `plano` de um arquivo de área (rodada 8a): as 3 opções de "onde" e os focos com os passos.
struct RawPlan: Decodable {
    struct Option: Decodable { let id: String; let texto: LibText }
    struct Step: Decodable {
        let tipo: String
        let frequencia: AIFrequency?
        let vezesPorPeriodo: Int?
        let vezesPorNivel: [Int]?
        let prazoDias: Int?
        let titulo: LibText
    }
    struct Focus: Decodable { let subtema: String; let chip: LibText; let passos: [Step] }
    let onde: [Option]
    let focos: [Focus]

    func content(area: LifeArea) throws -> AreaPlanContent {
        let focuses = try focos.map { focus in
            let steps = try focus.passos.enumerated().map { index, step -> PlanSuggestion in
                let id = "\(focus.subtema)#\(index)"
                switch step.tipo {
                case "habito":
                    guard let frequency = step.frequencia else { throw LibraryError.file(area.rawValue, "passo sem frequencia: \(id)") }
                    return PlanSuggestion(id: id, subtheme: focus.subtema, title: step.titulo.text,
                                          kind: .habit(frequency.recurrence, times: max(1, step.vezesPorPeriodo ?? 1),
                                                       byLevel: step.vezesPorNivel ?? []))
                case "tarefa":
                    return PlanSuggestion(id: id, subtheme: focus.subtema, title: step.titulo.text,
                                          kind: .task(days: max(0, step.prazoDias ?? 0)))
                default:
                    throw LibraryError.file(area.rawValue, "tipo de passo desconhecido: \(step.tipo)")
                }
            }
            return PlanFocus(subtheme: focus.subtema, chip: focus.chip.text, steps: steps)
        }
        return AreaPlanContent(area: area, levels: onde.map { PlanLevel(id: $0.id, text: $0.texto.text) }, focuses: focuses)
    }
}

struct RawRecipe: Decodable {
    struct Sub: Decodable { let id: String; let peso: Int }
    struct Habit: Decodable {
        let titulo: LibText
        let frequencia: AIFrequency
        let vezesPorPeriodo: Int
        let precisaNumero: Bool?
        let precisaLugar: Bool?
    }
    struct Task: Decodable { let titulo: LibText; let prazoDias: Int }
    struct Milestone: Decodable { let titulo: LibText; let fracaoDoPrazo: Double }

    let id: String
    let palavras: LibWords?
    let subtemas: [Sub]
    let tipoNumero: LibraryNumberKind
    let apelido: LibText?
    let metaLugar: LibText?
    let meta: LibText?
    let metaSemNumero: LibText?
    let metaSemLugar: LibText?
    let habitos: [Habit]
    let tarefas: [Task]
    let marcos: [Milestone]
    let afirmacoes: [LibText]

    var recipe: LibraryRecipe {
        LibraryRecipe(
            id: id,
            words: palavras?.byLanguage ?? [:],
            subthemes: subtemas.map { .init(id: $0.id, weight: $0.peso) },
            numberKind: tipoNumero,
            nickname: apelido?.text,
            goalVersions: [metaLugar, meta, metaSemNumero, metaSemLugar].compactMap { $0?.text },
            habits: habitos.map {
                .init(title: $0.titulo.text, frequency: $0.frequencia, timesPerPeriod: $0.vezesPorPeriodo,
                      needsNumber: $0.precisaNumero ?? false, needsPlace: $0.precisaLugar ?? false)
            },
            tasks: tarefas.map { .init(title: $0.titulo.text, days: $0.prazoDias) },
            milestones: marcos.map { .init(title: $0.titulo.text, fraction: $0.fracaoDoPrazo) },
            affirmations: afirmacoes.map(\.text))
    }
}

struct RawPlace: Decodable {
    let id: String
    let nomes: LibWords
    let lugar: LibText
    let doLugar: LibText
    let paraLugar: LibText

    var place: LibraryPlace {
        LibraryPlace(id: id, names: nomes.byLanguage, place: lugar.text, fromPlace: doLugar.text, toPlace: paraLugar.text)
    }
}

// MARK: - Emergência

/// Conteúdo inicial: as receitas provisórias do plano B antigo (`PlanTemplates`), no formato novo,
/// uma genérica por área. Só vale quando o arquivo da área falta ou não abre.
public enum LibraryFallback {
    public static func area(_ area: LifeArea) -> LibraryArea {
        let template = PlanTemplates.table[area]!
        let subthemes = ImageSubthemes.of(area).prefix(3).enumerated().map {
            LibraryRecipe.Subtheme(id: $0.element.id, weight: $0.offset == 0 ? 2 : 1)
        }
        let generic = LibraryRecipe(
            id: "\(area.rawValue).generica",
            words: [:],
            subthemes: Array(subthemes),
            numberKind: .none,
            nickname: area.shortName,
            goalVersions: [LocalizedText(ptBR: "Dar vida ao meu sonho de {apelido} até {mes}",
                                         en: "Bring my {apelido} dream to life by {mes}")],
            habits: template.habits.map {
                .init(title: $0.0, frequency: AIFrequency($0.1), timesPerPeriod: $0.2, needsNumber: false, needsPlace: false)
            },
            tasks: [.init(title: template.task.0, days: template.task.1)],
            milestones: [.init(title: PlanTemplates.firstMonth, fraction: 0.25),
                         .init(title: PlanTemplates.halfway, fraction: 0.5)],
            affirmations: AffirmationLibrary.affirmations(for: area))
        return LibraryArea(area: area, generic: generic, recipes: [])
    }
}
