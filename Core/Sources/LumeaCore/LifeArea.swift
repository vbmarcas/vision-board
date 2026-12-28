import Foundation

/// As 12 áreas da vida (decisão 29; Estudos entrou na decisão 52; Autocuidado e beleza, na 56).
///
/// O `rawValue` é **identidade**: fica salvo nos dados da pessoa e no catálogo de fotos.
/// Nunca renomear um `rawValue`; para mudar o que a pessoa lê, mude só `name`.
///
/// A ordem é a das telas: primeiro as que mais aparecem nos vision boards.
public enum LifeArea: String, CaseIterable, Codable, Sendable, Hashable, Comparable {
    case healthAndBody = "health_body"
    /// Também conquistas: carro, negócio próprio e o que ela quer comprar.
    case finances = "finances"
    case career = "career"
    case love = "love"
    /// Toda paisagem com horizonte: mar, rio, cachoeira, montanha e cidade.
    case travel = "travel"
    /// Decisão 56: pele, cabelo e unhas, roupa e estilo, banho e spa, amor-próprio.
    case selfCare = "self_care"
    /// Também amigos e bichos.
    case family = "family"
    case home = "home"
    /// Decisão 52: idiomas, leitura, cursos, faculdade, provas e concursos.
    case studies = "studies"
    case spirituality = "spirituality"
    case personalGrowth = "personal_growth"
    case leisure = "leisure"

    /// Nome que a pessoa lê, em PT-BR e EN.
    public var name: LocalizedText {
        switch self {
        case .healthAndBody: LocalizedText(ptBR: "Saúde e corpo", en: "Health and body")
        case .finances: LocalizedText(ptBR: "Finanças e conquistas", en: "Money and milestones")
        case .career: LocalizedText(ptBR: "Carreira", en: "Career")
        case .love: LocalizedText(ptBR: "Amor", en: "Love")
        case .travel: LocalizedText(ptBR: "Viagens", en: "Travel")
        case .selfCare: LocalizedText(ptBR: "Autocuidado e beleza", en: "Self-care and beauty")
        case .family: LocalizedText(ptBR: "Família e amigos", en: "Family and friends")
        case .home: LocalizedText(ptBR: "Casa", en: "Home")
        case .studies: LocalizedText(ptBR: "Estudos", en: "Studies")
        case .spirituality: LocalizedText(ptBR: "Espiritualidade", en: "Spirituality")
        case .personalGrowth: LocalizedText(ptBR: "Desenvolvimento pessoal", en: "Personal growth")
        case .leisure: LocalizedText(ptBR: "Lazer e hobbies", en: "Leisure and hobbies")
        }
    }

    /// Nome curto (1 palavra), usado como apelido da meta quando não há outro (decisão 34) e onde o nome inteiro não cabe.
    public var shortName: LocalizedText {
        switch self {
        case .healthAndBody: LocalizedText(ptBR: "Corpo", en: "Body")
        case .finances: LocalizedText(ptBR: "Finanças", en: "Money")
        case .career: LocalizedText(ptBR: "Carreira", en: "Career")
        case .love: LocalizedText(ptBR: "Amor", en: "Love")
        case .travel: LocalizedText(ptBR: "Viagens", en: "Travel")
        case .selfCare: LocalizedText(ptBR: "Autocuidado", en: "Self-care")
        case .family: LocalizedText(ptBR: "Família", en: "Family")
        case .home: LocalizedText(ptBR: "Casa", en: "Home")
        case .studies: LocalizedText(ptBR: "Estudos", en: "Studies")
        case .spirituality: LocalizedText(ptBR: "Espírito", en: "Spirit")
        case .personalGrowth: LocalizedText(ptBR: "Crescimento", en: "Growth")
        case .leisure: LocalizedText(ptBR: "Lazer", en: "Leisure")
        }
    }

    /// Os nomes que a área já teve (decisão 56): um mural guardado com o título "Finanças" continua sendo de Finanças.
    public var formerNames: [LocalizedText] {
        switch self {
        case .finances: [LocalizedText(ptBR: "Finanças", en: "Finances")]
        case .family: [LocalizedText(ptBR: "Família", en: "Family")]
        case .leisure: [LocalizedText(ptBR: "Lazer", en: "Leisure")]
        default: []
        }
    }

    /// Ordem fixa da lista (usada para desempates estáveis).
    public var order: Int { LifeArea.allCases.firstIndex(of: self)! }

    public static func < (lhs: LifeArea, rhs: LifeArea) -> Bool { lhs.order < rhs.order }

    /// Áreas que entraram depois do arquivo de vetores do SigLIP (`areas_siglip.json`). Sem vetor, a área usa só
    /// as palavras, o texto da foto e a Vision; o arquivo sem ela continua valendo para as outras. Hoje, nenhuma.
    public static let withoutVectorYet: Set<LifeArea> = []
}
