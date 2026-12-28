import Foundation

/// Subtema de imagem: a lista fechada do contrato da IA (docs/IA_CONTRATO.md, PROVISÓRIA).
/// O id completo é `<área>.<subtema>`, ex.: `health_body.movement`.
public struct ImageSubtheme: Sendable, Equatable, Hashable, Identifiable {
    public var id: String
    public var area: LifeArea
    public var name: LocalizedText
    /// `true` só para `spirituality.faith`: sai apenas quando o texto da pessoa fala de fé.
    public var needsFaithMention: Bool

    public init(id: String, area: LifeArea, name: LocalizedText, needsFaithMention: Bool = false) {
        self.id = id
        self.area = area
        self.name = name
        self.needsFaithMention = needsFaithMention
    }
}

public enum ImageSubthemes {
    public static let all: [ImageSubtheme] = [
        s(.healthAndBody, "food", "Alimentação saudável", "Healthy eating"),
        s(.healthAndBody, "movement", "Atividade física", "Movement"),
        s(.healthAndBody, "rest", "Descanso e sono", "Rest and sleep"),
        s(.healthAndBody, "energy", "Bem-estar e energia", "Well-being and energy"),
        // Rodada 8b (decisão 54): os assuntos das metas comuns que ainda não tinham foto própria.
        s(.healthAndBody, "gym", "Academia e treino", "Gym and training"),
        // Decisão 56: a área Autocuidado e beleza. As fotos vieram de Saúde e de Amor, mais as da rodada 10.
        s(.selfCare, "skincare", "Pele", "Skin"),
        s(.selfCare, "hair", "Cabelo e unhas", "Hair and nails"),
        s(.selfCare, "style", "Roupa e estilo", "Clothes and style"),
        s(.selfCare, "ritual", "Momento só meu", "Me time"),
        s(.selfCare, "selflove", "Amor-próprio", "Self-love"),
        s(.finances, "savings", "Reserva e organização", "Savings and order"),
        s(.finances, "investing", "Investimentos", "Investing"),
        s(.finances, "freedom", "Liberdade", "Freedom"),
        s(.finances, "business", "Negócio próprio", "Own business"),
        s(.finances, "car", "Carro e moto", "Car and motorcycle"),
        s(.finances, "purchases", "Conquistas", "Milestones"),
        s(.career, "workspace", "Espaço de trabalho", "Workspace"),
        s(.career, "stage", "Palco e reconhecimento", "Stage and recognition"),
        s(.career, "study", "Estudo e diploma", "Study and degree"),
        s(.career, "team", "Equipe e liderança", "Team and leadership"),
        s(.career, "office", "Escritório e reuniões", "Office and meetings"),
        s(.career, "tech", "Tecnologia", "Technology"),
        // Item 72a: os nomes do Redator (decisão 52). Idiomas e provas ganharam fotos próprias na rodada 8b.
        s(.studies, "languages", "Idiomas", "Languages"),
        s(.studies, "reading", "Leitura", "Reading"),
        s(.studies, "course", "Curso e faculdade", "Course and college"),
        s(.studies, "exams", "Provas e concursos", "Exams"),
        s(.love, "couple", "Casal", "Couple"),
        s(.love, "romance", "Encontros", "Dates"),
        s(.love, "wedding", "Casamento", "Wedding"),
        s(.family, "children", "Filhos", "Children"),
        s(.family, "gathering", "Família reunida", "Family together"),
        s(.family, "play", "Brincar", "Play"),
        s(.family, "care", "Cuidar de quem amamos", "Caring for loved ones"),
        s(.family, "baby", "Bebê e gravidez", "Baby and pregnancy"),
        s(.family, "dogs", "Cachorro", "Dogs"),
        s(.family, "cats", "Gato", "Cats"),
        s(.family, "friends", "Amigos", "Friends"),
        s(.spirituality, "meditation", "Meditação", "Meditation"),
        s(.spirituality, "nature", "Natureza e silêncio", "Nature and silence"),
        s(.spirituality, "gratitude", "Gratidão", "Gratitude"),
        s(.spirituality, "yoga", "Yoga", "Yoga"),
        s(.spirituality, "calm", "Paz e emoções", "Peace and emotions"),
        s(.spirituality, "purpose", "Propósito e ajudar", "Purpose and giving"),
        ImageSubtheme(id: "spirituality.faith", area: .spirituality,
                      name: LocalizedText(ptBR: "Fé", en: "Faith"), needsFaithMention: true),
        s(.home, "own_home", "Casa própria", "Own home"),
        s(.home, "decor", "Decoração", "Decor"),
        s(.home, "garden", "Jardim", "Garden"),
        s(.home, "order", "Organização", "Tidy home"),
        s(.home, "renovation", "Reforma e mudança", "Renovation and moving"),
        s(.travel, "beach", "Praia", "Beach"),
        s(.travel, "mountains", "Montanha", "Mountains"),
        s(.travel, "cities", "Cidades", "Cities"),
        s(.travel, "adventure", "Aventura", "Adventure"),
        s(.travel, "abroad", "Passaporte, mala e avião", "Passport, suitcase and plane"),
        s(.personalGrowth, "reading", "Leitura", "Reading"),
        s(.personalGrowth, "discipline", "Rotina e disciplina", "Routine and discipline"),
        s(.personalGrowth, "skills", "Novas habilidades", "New skills"),
        s(.personalGrowth, "confidence", "Confiança", "Confidence"),
        s(.leisure, "creativity", "Arte e criatividade", "Art and creativity"),
        s(.leisure, "music", "Música", "Music"),
        s(.leisure, "outdoors", "Ar livre", "Outdoors"),
        s(.leisure, "cooking", "Cozinhar", "Cooking"),
        s(.leisure, "dance", "Dança", "Dance"),
        s(.leisure, "photography", "Fotografia", "Photography"),
        s(.leisure, "fun", "Shows, festas e diversão", "Shows, parties and fun"),
    ]

    private static func s(_ area: LifeArea, _ id: String, _ pt: String, _ en: String) -> ImageSubtheme {
        ImageSubtheme(id: "\(area.rawValue).\(id)", area: area, name: LocalizedText(ptBR: pt, en: en))
    }

    private static let byID: [String: ImageSubtheme] = Dictionary(uniqueKeysWithValues: all.map { ($0.id, $0) })

    public static func subtheme(id: String) -> ImageSubtheme? { byID[id] }

    /// Item 72a: subtema sem foto própria usa as de outro subtema parecido, para nenhum mural cair no gradiente.
    /// - Carreira · estudo e Desenvolvimento pessoal · leitura: as fotos foram para Estudos (retag); usam as de lá.
    /// - Estudos: só para um manifest antigo. Nunca "Novas habilidades": eram aquarelas num mural de inglês (rodada 8b).
    /// O empréstimo só vale para o subtema vazio e some sozinho quando ele ganha fotos.
    public static let standIns: [String: [String]] = [
        "studies.languages": ["studies.reading"],
        "studies.exams": ["studies.course", "studies.reading"],
        "studies.reading": ["personal_growth.reading"],
        "studies.course": ["career.study"],
        "career.study": ["studies.course"],
        "personal_growth.reading": ["studies.reading"],
    ]

    /// As fotos do pacote por subtema, com as emprestadas onde o subtema ainda não tem nenhuma.
    public static func withStandIns(_ photos: [String: [String]]) -> [String: [String]] {
        var result = photos
        for (id, sources) in standIns where (photos[id] ?? []).isEmpty {
            var seen = Set<String>()
            let borrowed = sources.flatMap { photos[$0] ?? [] }.filter { seen.insert($0).inserted }
            if !borrowed.isEmpty { result[id] = borrowed }
        }
        return result
    }

    /// Subtemas da área, na ordem do contrato. Sem `faith`, a não ser que a pessoa fale de fé.
    public static func of(_ area: LifeArea, includingFaith: Bool = false) -> [ImageSubtheme] {
        all.filter { $0.area == area && (includingFaith || !$0.needsFaithMention) }
    }

    /// O texto fala de fé, oração ou religião? (regra do subtema `spirituality.faith`)
    public static func mentionsFaith(_ text: String) -> Bool {
        let t = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        let words = ["fe", "oracao", "orar", "rezar", "reza", "religiao", "religios", "igreja", "biblia",
                     "deus", "jesus", "faith", "pray", "praying", "prayer", "religion", "church", "bible", "god"]
        let tokens = t.split { !$0.isLetter }.map(String.init)
        return tokens.contains { token in words.contains { token == $0 || ($0.count > 4 && token.hasPrefix($0)) } }
    }
}

/// Fotos por subtema. É o que a curadoria entrega; o app escolhe as fotos por aqui.
public struct SubthemeCatalog: Sendable, Equatable {
    /// id do subtema → ids das fotos, em ordem estável.
    public var photosBySubtheme: [String: [String]]
    /// Fotos da própria pessoa por área (rodada 5a). Entram antes das do pacote nas áreas delas.
    public var userPhotosByArea: [LifeArea: [String]]
    /// "Só as minhas fotos" (rodada 6b): os catálogos montados daqui repetem fotos para completar o mural.
    public var repeatsToFill: Bool
    /// A resposta dela sobre imagens de fé (onboarding, tela 2b). `nil`: decide pelo texto das metas.
    public var faithChoice: Bool?
    /// id da foto do pacote → lugar reconhecível nela (`PhotoPlaces`, rodada 8b).
    public var places: [String: String]
    /// id da foto dela → o subtema que o motor achou: as que combinam com a meta vêm primeiro (rodada 8b).
    public var userPhotoSubthemes: [String: String]
    /// assunto exato → fotos do pacote dele, na ordem do manifest (`ImagePackItem.assuntos`, rodada 10).
    public let photosByTopic: [String: [String]]
    /// id da foto do pacote → os assuntos dela.
    let topicsByPhoto: [String: Set<String>]

    public init(_ photosBySubtheme: [String: [String]], userPhotosByArea: [LifeArea: [String]] = [:],
                repeatsToFill: Bool = false, faithChoice: Bool? = nil, places: [String: String] = [:],
                userPhotoSubthemes: [String: String] = [:], photosByTopic: [String: [String]] = [:]) {
        self.photosBySubtheme = ImageSubthemes.withStandIns(photosBySubtheme)
        self.userPhotosByArea = userPhotosByArea
        self.repeatsToFill = repeatsToFill
        self.faithChoice = faithChoice
        self.places = places
        self.userPhotoSubthemes = userPhotoSubthemes
        self.photosByTopic = photosByTopic
        var topics: [String: Set<String>] = [:]
        for (topic, photos) in photosByTopic { for photo in photos { topics[photo, default: []].insert(topic) } }
        self.topicsByPhoto = topics
    }

    /// Imagens de fé entram? A resposta dela vale mais que o texto das metas (rodada 7b, tela 2b).
    public func allowsFaith(for goals: [Goal]) -> Bool {
        faithChoice ?? SubthemeCatalog.faithAllowed(for: goals)
    }

    /// Catálogo por área com as fotos dos subtemas escolhidos.
    /// Subtema com peso maior entra com mais fotos (peso × `photosPerWeight`).
    /// `words` reordena as fotos do subtema: as que têm uma das palavras no id vêm primeiro.
    public func catalog(for picks: [(id: String, weight: Int, words: [String])], photosPerWeight: Int = 3) -> PhotoCatalog {
        var byArea: [LifeArea: [String]] = [:]
        // As fotos da pessoa vêm primeiro nas áreas dos subtemas escolhidos.
        for area in LifeArea.allCases where picks.contains(where: { ImageSubthemes.subtheme(id: $0.id)?.area == area }) {
            byArea[area, default: []] += userPhotosByArea[area] ?? []
        }
        for pick in picks {
            guard let sub = ImageSubthemes.subtheme(id: pick.id) else { continue }
            let photos = photosBySubtheme[pick.id] ?? []
            let words = pick.words.map { $0.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil) }
            let ordered = photos.enumerated().sorted { a, b in
                let ha = words.contains { !$0.isEmpty && a.element.lowercased().contains($0) }
                let hb = words.contains { !$0.isEmpty && b.element.lowercased().contains($0) }
                return ha != hb ? ha : a.offset < b.offset
            }.map(\.element)
            let weight = min(3, max(1, pick.weight))
            byArea[sub.area, default: []] += ordered.prefix(weight * photosPerWeight)
        }
        return PhotoCatalog(byArea, repeatsToFill: repeatsToFill)
    }

    /// Catálogo por área com todas as fotos (para o montador sem IA), sem as de Fé.
    public var fullCatalog: PhotoCatalog { fullCatalog(includingFaith: false) }

    /// Catálogo por área com todas as fotos: as da pessoa primeiro, depois as dos subtemas.
    /// As de Fé (`spirituality.faith`) só entram com `includingFaith` (a meta fala de fé; regra da decisão 26).
    public func fullCatalog(includingFaith: Bool) -> PhotoCatalog {
        var byArea: [LifeArea: [String]] = userPhotosByArea
        for sub in ImageSubthemes.all where includingFaith || !sub.needsFaithMention {
            byArea[sub.area, default: []] += photosBySubtheme[sub.id] ?? []
        }
        return PhotoCatalog(byArea, repeatsToFill: repeatsToFill)
    }

    /// `true` quando alguma meta fala de fé, oração ou religião.
    public static func faithAllowed(for goals: [Goal]) -> Bool {
        goals.contains { ImageSubthemes.mentionsFaith($0.text) }
    }
}
