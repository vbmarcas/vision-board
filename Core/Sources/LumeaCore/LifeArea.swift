import Foundation

/// As 11 áreas da vida (decisão 29; Estudos entrou no item 72a, decisão 52).
///
/// O `rawValue` é **identidade**: fica salvo nos dados da pessoa e no catálogo de fotos.
/// Nunca renomear um `rawValue`; para mudar o que a pessoa lê, mude só `name`.
public enum LifeArea: String, CaseIterable, Codable, Sendable, Hashable, Comparable {
    case healthAndBody = "health_body"
    case finances = "finances"
    case career = "career"
    /// Item 72a (decisão 52): idiomas, leitura, cursos, faculdade, provas e concursos. Logo depois de Carreira.
    case studies = "studies"
    case love = "love"
    case family = "family"
    case spirituality = "spirituality"
    case home = "home"
    case travel = "travel"
    case personalGrowth = "personal_growth"
    case leisure = "leisure"

    /// Nome que a pessoa lê, em PT-BR e EN.
    public var name: LocalizedText {
        switch self {
        case .healthAndBody: LocalizedText(ptBR: "Saúde e corpo", en: "Health and body")
        case .finances: LocalizedText(ptBR: "Finanças", en: "Finances")
        case .career: LocalizedText(ptBR: "Carreira", en: "Career")
        case .studies: LocalizedText(ptBR: "Estudos", en: "Studies")
        case .love: LocalizedText(ptBR: "Amor", en: "Love")
        case .family: LocalizedText(ptBR: "Família", en: "Family")
        case .spirituality: LocalizedText(ptBR: "Espiritualidade", en: "Spirituality")
        case .home: LocalizedText(ptBR: "Casa", en: "Home")
        case .travel: LocalizedText(ptBR: "Viagens", en: "Travel")
        case .personalGrowth: LocalizedText(ptBR: "Desenvolvimento pessoal", en: "Personal growth")
        case .leisure: LocalizedText(ptBR: "Lazer", en: "Leisure")
        }
    }

    /// Nome curto (1 palavra), usado como apelido da meta quando não há outro (decisão 34).
    public var shortName: LocalizedText {
        switch self {
        case .healthAndBody: LocalizedText(ptBR: "Corpo", en: "Body")
        case .finances: LocalizedText(ptBR: "Finanças", en: "Money")
        case .career: LocalizedText(ptBR: "Carreira", en: "Career")
        case .studies: LocalizedText(ptBR: "Estudos", en: "Studies")
        case .love: LocalizedText(ptBR: "Amor", en: "Love")
        case .family: LocalizedText(ptBR: "Família", en: "Family")
        case .spirituality: LocalizedText(ptBR: "Espírito", en: "Spirit")
        case .home: LocalizedText(ptBR: "Casa", en: "Home")
        case .travel: LocalizedText(ptBR: "Viagens", en: "Travel")
        case .personalGrowth: LocalizedText(ptBR: "Crescimento", en: "Growth")
        case .leisure: LocalizedText(ptBR: "Lazer", en: "Leisure")
        }
    }

    /// Ordem fixa da lista da decisão 29 (usada para desempates estáveis).
    public var order: Int { LifeArea.allCases.firstIndex(of: self)! }

    public static func < (lhs: LifeArea, rhs: LifeArea) -> Bool { lhs.order < rhs.order }

    /// Áreas que entraram depois do arquivo de vetores do SigLIP (`areas_siglip.json`). Sem vetor, a área usa só
    /// as palavras, o texto da foto e a Vision; o arquivo sem ela continua valendo para as outras.
    public static let withoutVectorYet: Set<LifeArea> = [.studies]
}
