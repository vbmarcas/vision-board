import Foundation

// As fotos do pacote pelo assunto da meta (rodada 8b, decisão 54).
//
// O caso que trouxe a regra: a meta "aprender inglês" com fotos de aquarela. "Idiomas" não tinha foto e pegava
// emprestado de "Novas habilidades", que era só aquarela. As regras agora:
// 1. O assunto sai das palavras da meta (`subjects`), em qualquer área: "passar no concurso" guardada em Carreira
//    também ganha fotos de prova. Sem assunto conhecido, vale a receita da biblioteca.
// 2. As fotos entram pelo peso e espalhadas (3 de idioma para 1 de leitura), para todo mural ter o assunto principal.
// 3. O resto da área só entra quando as fotos do assunto não enchem o mural.
// 4. A foto de um lugar reconhecível (Paris) nunca entra na meta de outro lugar (Japão). Em meta de idioma, entram as
//    de onde ele é falado: "aprender francês" ganha Paris.
// `FotosDaMetaTests` confere as metas comuns com o pacote de verdade.

/// Um grupo de fotos do pacote para uma meta, com o peso dele no mural.
public struct GoalPhotoGroup: Sendable, Equatable {
    /// O subtema, ou `lugar:<id>` nas fotos do lugar da meta.
    public var key: String
    public var weight: Int
    public var photos: [String]
}

public enum GoalPhotos {
    /// Um subtema com o peso dele.
    public struct Pick: Sendable, Equatable {
        public var id: String
        public var weight: Int

        public init(_ id: String, _ weight: Int) {
            self.id = id
            self.weight = weight
        }
    }

    /// Palavras que dizem o assunto da meta, e as fotos dele.
    struct Subject: Sendable {
        /// As áreas em que o assunto vale (nas outras, a mesma palavra quer dizer outra coisa).
        var areas: Set<LifeArea>
        var picks: [Pick]
        var words: [[String]]

        init(_ areas: Set<LifeArea>, _ picks: [Pick], _ words: [String]) {
            self.areas = areas
            self.picks = picks
            self.words = words.map { TextMatch.tokens($0) }
        }
    }

    /// Na ordem: vale o primeiro que a meta citar.
    static let subjects: [Subject] = [
        Subject([.travel], [Pick("finances.car", 2), Pick("travel.mountains", 1), Pick("travel.adventure", 1), Pick("travel.abroad", 1)],
                ["viagem de carro", "viajar de carro", "motorhome", "road trip"]),
        // A dois ou com as crianças: em Viagens, quem vai junto muda as fotos.
        Subject([.travel], [Pick("travel.beach", 2), Pick("love.couple", 2), Pick("travel.abroad", 1), Pick("travel.cities", 1)],
                ["lua de mel", "romantica", "romantico", "a dois", "namorado", "namorada", "marido", "esposa", "honeymoon",
                 "romantic", "husband", "wife", "boyfriend", "girlfriend"]),
        Subject([.travel], [Pick("family.play", 2), Pick("travel.beach", 2), Pick("travel.abroad", 1), Pick("travel.adventure", 1)],
                ["filho", "filha", "filhos", "crianca", "criancas", "familia", "kids", "children", "family"]),
        // Antes dos idiomas: "culinária japonesa" é cozinha.
        Subject([.leisure, .healthAndBody, .home, .personalGrowth, .family, .studies],
                [Pick("leisure.cooking", 3), Pick("health_body.food", 1), Pick("family.gathering", 1)],
                ["cozinhar", "cozinhando", "confeitaria", "culinaria", "gastronomia", "fazer bolo", "fazer pao", "fazer massa", "cook", "cooking",
                 "baking", "bake"]),
        Subject([.studies, .career, .personalGrowth], [Pick("studies.languages", 3), Pick("studies.reading", 1)],
                ["idioma", "ingles", "espanhol", "frances", "italiano", "alemao", "japones", "mandarim", "coreano", "libras",
                 "fluente", "lingua", "language", "english", "spanish", "french", "italian", "german", "japanese", "korean",
                 "fluent", "toefl", "ielts"]),
        Subject([.studies, .career, .personalGrowth], [Pick("studies.exams", 3), Pick("studies.reading", 1)],
                ["concurso", "oab", "enem", "vestibular", "prova", "aprovacao", "aprovada", "aprovado", "passar em", "residencia",
                 "certificacao", "bar exam", "entrance exam", "exam", "test prep"]),
        // Fora de Carreira ("dirigir uma equipe") e de Viagens ("viagem de carro").
        Subject(Set(LifeArea.allCases).subtracting([.travel, .career]), [Pick("finances.car", 3)],
                ["carro", "moto", "motorista", "cnh", "dirigir", "autoescola", "auto escola", "car", "motorcycle",
                 "driver license", "drivers license", "driver s license", "learn to drive"]),
        Subject([.family, .home, .leisure, .personalGrowth], [Pick("family.dogs", 3), Pick("home.decor", 1)],
                ["cachorro", "cachorra", "cachorrinho", "cao", "dog", "puppy"]),
        Subject([.family, .home, .leisure, .personalGrowth], [Pick("family.cats", 3), Pick("home.decor", 1)],
                ["gato", "gata", "gatinho", "gatinha", "cat", "kitten"]),
        Subject([.family, .home, .leisure, .personalGrowth],
                [Pick("family.dogs", 2), Pick("family.cats", 2), Pick("home.decor", 1)],
                ["filhote", "pet", "bicho de estimacao", "animal de estimacao"]),
        Subject([.family, .love, .healthAndBody], [Pick("family.baby", 3), Pick("family.care", 1), Pick("family.children", 1)],
                ["engravidar", "gravidez", "gravida", "gestacao", "bebe", "ter um filho", "ter uma filha", "ter filhos", "ser mae",
                 "gemeos", "maternidade", "tentante", "fertilizacao", "baby", "pregnan", "newborn", "twins", "become a mom",
                 "have a child"]),
        Subject([.healthAndBody, .personalGrowth, .leisure],
                [Pick("spirituality.yoga", 3), Pick("spirituality.meditation", 1), Pick("health_body.rest", 1)],
                ["yoga", "ioga", "pilates", "alongamento", "flexibilidade", "stretch"]),
        Subject([.healthAndBody, .personalGrowth, .leisure],
                [Pick("health_body.gym", 3), Pick("health_body.movement", 1), Pick("health_body.food", 1)],
                ["academia", "musculacao", "treinar", "treino", "malhar", "crossfit", "ganhar massa", "massa muscular", "hipertrofia", "personal trainer",
                 "gym", "workout", "lift weights", "muscle", "strength"]),
        Subject([.healthAndBody, .leisure, .personalGrowth],
                [Pick("health_body.movement", 3), Pick("health_body.gym", 1), Pick("leisure.outdoors", 1)],
                ["tenis", "futebol", "volei", "basquete", "natacao", "nadar", "pedalar", "bicicleta", "bike", "corrida", "correr",
                 "maratona", "triathlon", "tennis", "soccer", "swim", "cycling", "running", "marathon"]),
        Subject([.healthAndBody, .love, .personalGrowth, .leisure],
                [Pick("health_body.selfcare", 3), Pick("love.selflove", 2), Pick("health_body.rest", 1)],
                ["pele", "skincare", "skin care", "cabelo", "unha", "beleza", "autocuidado", "cuidar de mim", "cuidar mais de mim",
                 "me cuidar", "spa", "massagem", "maquiagem", "skin", "hair", "nails", "beauty", "self care", "selfcare"]),
        Subject([.career, .studies, .personalGrowth, .finances],
                [Pick("career.tech", 3), Pick("career.workspace", 1), Pick("career.office", 1)],
                ["programar", "programacao", "programador", "programadora", "desenvolvedor", "desenvolvedora", "software",
                 "tecnologia", "ciencia de dados", "inteligencia artificial", "code", "coding", "programming", "developer", "tech",
                 "data science"]),
        Subject([.career, .personalGrowth, .leisure],
                [Pick("career.stage", 3), Pick("career.office", 1), Pick("personal_growth.confidence", 1)],
                ["falar em publico", "palestra", "palestrante", "palco", "public speaking", "speaker", "keynote"]),
        Subject([.career, .finances], [Pick("leisure.photography", 2), Pick("career.workspace", 2), Pick("career.tech", 1)],
                ["instagram", "youtube", "tiktok", "podcast", "influenciadora", "influencer", "criar conteudo", "criadora de conteudo",
                 "content creator"]),
        Subject([.leisure, .healthAndBody, .personalGrowth, .studies],
                [Pick("leisure.dance", 3), Pick("leisure.music", 1), Pick("leisure.friends", 1)],
                ["dancar", "danca", "bale", "ballet", "zumba", "samba", "salsa", "dance", "dancing"]),
        Subject([.leisure, .studies, .career, .personalGrowth],
                [Pick("leisure.photography", 3), Pick("leisure.creativity", 1), Pick("leisure.outdoors", 1)],
                ["fotografar", "fotografia", "camera", "photography", "photographer"]),
        Subject([.studies, .personalGrowth, .career, .leisure],
                [Pick("leisure.music", 3), Pick("career.stage", 1)],
                ["violao", "piano", "guitarra", "violino", "teclado", "tocar bateria", "cantar", "aula de canto", "aulas de canto",
                 "guitar", "violin", "singing", "play the"]),
        Subject([.healthAndBody, .personalGrowth],
                [Pick("spirituality.meditation", 3), Pick("spirituality.nature", 1), Pick("spirituality.yoga", 1)],
                ["meditar", "meditacao", "ansiedade", "calma", "mindfulness", "meditate", "meditation", "anxiety"]),
        Subject([.personalGrowth, .career, .leisure, .studies],
                [Pick("personal_growth.discipline", 2), Pick("career.workspace", 2), Pick("studies.reading", 1)],
                ["escrever um livro", "escrever meu livro", "publicar um livro", "publicar meu livro", "write a book", "write my book"]),
        Subject([.healthAndBody], [Pick("health_body.energy", 2), Pick("health_body.food", 2)],
                ["agua", "hidratar", "water", "hydrat"]),
        // "fe" só vale como palavra inteira; na receita, que compara pelo começo, ela pegaria "feliz" e "férias".
        Subject([.spirituality], [Pick("spirituality.faith", 3), Pick("spirituality.gratitude", 1)],
                ["fe", "faith", "deus", "jesus", "orar", "rezar", "oracao", "igreja", "biblia", "god", "pray", "church", "bible"]),
        Subject([.love], [Pick("love.couple", 3), Pick("love.romance", 2)],
                ["melhorar meu casamento", "salvar meu casamento", "fortalecer meu casamento", "cuidar do meu casamento",
                 "casamento feliz", "improve my marriage", "save my marriage", "happy marriage"]),
        Subject([.personalGrowth, .love], [Pick("personal_growth.confidence", 3), Pick("love.selflove", 1)],
                ["dizer nao", "timidez", "vergonha", "say no", "shyness"]),
        // Guardar dinheiro para outra coisa: o mural é da coisa.
        Subject([.finances], [Pick("love.wedding", 3), Pick("love.couple", 1), Pick("love.romance", 1)],
                ["casamento", "casar", "noivar", "wedding", "get married"]),
        Subject([.finances], [Pick("home.own_home", 3), Pick("home.decor", 2), Pick("finances.savings", 1)],
                ["casa", "apartamento", "apto", "imovel", "terreno", "aluguel", "house", "apartment", "down payment"]),
        Subject([.finances], [Pick("home.decor", 3), Pick("home.own_home", 1)],
                ["sofa", "moveis", "geladeira", "fogao", "couch", "furniture"]),
        Subject([.finances], [Pick("career.workspace", 3), Pick("finances.savings", 1)],
                ["celular", "notebook", "computador", "iphone", "laptop", "computer", "phone"]),
        Subject([.finances], [Pick("travel.abroad", 2), Pick("travel.cities", 1), Pick("travel.beach", 1), Pick("travel.adventure", 1)],
                ["viajar", "viagem", "intercambio", "travel", "trip", "vacation"]),
        Subject([.finances], [Pick("studies.course", 3), Pick("studies.reading", 1)],
                ["faculdade", "estudos", "curso", "pos graduacao", "college", "tuition", "student loan"]),
    ]

    /// As paisagens sem lugar do pacote.
    static let scenery: Set<String> = ["travel.beach", "travel.mountains", "travel.adventure"]

    // MARK: O assunto da meta

    /// Os subtemas das fotos da meta, do principal ao complemento.
    public static func picks(for goal: Goal, library: PersonalizationLibrary = .bundled) -> [Pick] {
        let words = DreamWords(goal.text)
        if let subject = subjects.first(where: { subject in
            subject.areas.contains(goal.area) && subject.words.contains { words.contains($0) }
        }) {
            return subject.picks
        }
        let recipe = Personalization.chooseRecipe(tokens: words.tokens, in: library.area(goal.area)).recipe
        return recipe.subthemes.map { Pick($0.id, $0.weight) }
    }

    /// As fotos do pacote para as metas (as de uma área, na ordem da prioridade), em grupos com peso.
    /// Foto que já está num grupo não se repete no seguinte.
    public static func groups(for goals: [Goal], source: SubthemeCatalog, faith: Bool,
                              library: PersonalizationLibrary = .bundled) -> [GoalPhotoGroup] {
        var groups: [GoalPhotoGroup] = []
        var used = Set<String>()
        for goal in GoalRanking.ordered(goals) {
            let places = PhotoPlaces.places(of: goal, library: library)
            var picks = picks(for: goal, library: library)
            if !places.isEmpty {
                let photos = source.photos(of: places).filter { used.insert($0).inserted }
                // Na viagem, o destino é o assunto; no idioma, ele acompanha.
                let weight = PhotoPlaces.areas.contains(goal.area) ? 3 : 2
                if !photos.isEmpty {
                    groups.append(GoalPhotoGroup(key: "lugar:" + places.joined(separator: "+"), weight: weight, photos: photos))
                }
                // Com fotos do destino, a paisagem que só completava sai: praia qualquer não é o Japão.
                if photos.count >= BoardLayout.four.photoCount { picks.removeAll { $0.weight == 1 && scenery.contains($0.id) } }
            }
            for pick in picks {
                guard let subtheme = ImageSubthemes.subtheme(id: pick.id), faith || !subtheme.needsFaithMention else { continue }
                let photos = (source.photosBySubtheme[pick.id] ?? [])
                    .filter { PhotoPlaces.allows($0, goalPlaces: places, places: source.places) && used.insert($0).inserted }
                if !photos.isEmpty { groups.append(GoalPhotoGroup(key: pick.id, weight: pick.weight, photos: photos)) }
            }
        }
        return groups
    }

    // MARK: A ordem

    /// A ordem em que as fotos entram nos murais: cada grupo na proporção do peso, espalhado por igual nos
    /// primeiros `slots` quadros; o que sobrar vem depois. Assim o 1º mural não gasta todas as do assunto principal.
    public static func sequence(_ groups: [GoalPhotoGroup], slots: Int) -> [String] {
        let groups = groups.filter { !$0.photos.isEmpty }
        guard !groups.isEmpty else { return [] }
        let counts = shares(groups, slots: slots)
        let total = counts.reduce(0, +)
        var taken = Array(repeating: 0, count: groups.count)
        var result: [String] = []
        for step in 0..<total {
            // O grupo mais atrasado em relação à parte dele; no empate, o primeiro.
            var best = -1
            var bestLag = -Double.infinity
            for i in groups.indices where taken[i] < counts[i] {
                let lag = Double(counts[i]) * Double(step + 1) / Double(total) - Double(taken[i])
                if lag > bestLag + 0.000_001 { best = i; bestLag = lag }
            }
            guard best >= 0 else { break }
            result.append(groups[best].photos[taken[best]])
            taken[best] += 1
        }
        for i in groups.indices { result += groups[i].photos.dropFirst(taken[i]) }
        return result
    }

    /// Quantos dos `slots` quadros são de cada grupo: pelo peso, sem passar do que ele tem. O que sobra vai para os outros.
    static func shares(_ groups: [GoalPhotoGroup], slots: Int) -> [Int] {
        var counts = Array(repeating: 0, count: groups.count)
        var left = min(max(0, slots), groups.reduce(0) { $0 + $1.photos.count })
        while left > 0 {
            let open = groups.indices.filter { counts[$0] < groups[$0].photos.count }
            guard !open.isEmpty else { break }
            let extra = BoardGeneration.share(left, weights: open.map { Double(max(1, groups[$0].weight)) })
            var given = 0
            for (k, i) in open.enumerated() {
                let more = min(extra[k], groups[i].photos.count - counts[i])
                counts[i] += more
                given += more
            }
            guard given > 0 else { break }
            left -= given
        }
        return counts
    }
}

// MARK: - Lugares

/// As fotos de um lugar reconhecível (campo `lugar` do manifest: um id de `lugares.json`, ou `neve` e `aurora`).
public enum PhotoPlaces {
    /// Não são um lugar no mapa: servem a qualquer destino e vêm primeiro quando a meta fala delas.
    static let scenes: [String: [[String]]] = [
        "neve": ["neve", "nevar", "esquiar", "esqui", "snow", "ski", "skiing"].map { [$0] },
        "aurora": [["aurora", "boreal"], ["northern", "lights"], ["auroras"]],
    ]

    /// Onde fica cada lugar: a cidade no país, e o Nordeste no meio do caminho.
    static let parents: [String: String] = {
        let inside: [(String, [String])] = [
            ("japao", ["toquio"]),
            ("italia", ["roma", "veneza", "florenca", "toscana", "milao", "sicilia", "napoles", "amalfi"]),
            ("franca", ["paris", "provenca"]),
            ("inglaterra", ["londres"]),
            ("portugal", ["lisboa", "porto"]),
            ("grecia", ["santorini", "atenas"]),
            ("espanha", ["barcelona", "madri"]),
            ("alemanha", ["berlim"]),
            ("coreia-do-sul", ["seul"]),
            ("estados-unidos", ["nova-york", "washington", "chicago", "boston", "seattle", "los-angeles", "las-vegas", "miami",
                                "orlando", "sao-francisco", "havai", "alasca"]),
            ("nordeste", ["salvador", "bahia", "noronha", "jericoacoara", "maceio", "porto-de-galinhas", "porto-seguro",
                          "recife", "fortaleza", "lencois-maranhenses"]),
            ("brasil", ["nordeste", "rio-de-janeiro", "foz-do-iguacu", "sao-paulo", "gramado", "florianopolis", "chapada",
                        "amazonia", "pantanal", "bonito", "curitiba", "belo-horizonte", "brasilia", "paraty", "buzios",
                        "ilhabela", "campos-do-jordao", "ouro-preto"]),
        ]
        var result: [String: String] = [:]
        for (parent, places) in inside { for place in places { result[place] = parent } }
        return result
    }()

    /// Lugares grandes: a foto de um ponto não serve para outro (Nova York para quem vai a Miami, os Lençóis para Porto
    /// Seguro).
    static let large: Set<String> = ["estados-unidos", "brasil", "nordeste"]

    private static func ancestors(_ place: String) -> [String] {
        var result: [String] = []
        var current = place
        while let parent = parents[current] { result.append(parent); current = parent }
        return result
    }

    /// Só estas áreas falam de destino; nas outras, "bonito" ou "porto" é só uma palavra.
    static let areas: Set<LifeArea> = [.travel, .finances, .love, .family, .leisure]

    /// Onde se fala o idioma da meta.
    static let languages: [(words: [String], places: [String])] = [
        (["ingles", "english", "toefl", "ielts"], ["inglaterra", "estados-unidos"]),
        (["frances", "french"], ["franca"]),
        (["italiano", "italian"], ["italia"]),
        (["japones", "japanese"], ["japao"]),
        (["espanhol", "spanish"], ["espanha"]),
        (["alemao", "german"], ["alemanha"]),
        (["coreano", "korean"], ["coreia-do-sul"]),
        (["mandarim", "chines", "mandarin", "chinese"], ["china"]),
    ]

    /// Os lugares da meta: o destino da viagem (ou `neve` e `aurora`), ou onde se fala o idioma que ela quer aprender.
    static func places(of goal: Goal, library: PersonalizationLibrary = .bundled) -> [String] {
        let words = DreamWords(goal.text)
        if [LifeArea.studies, .career, .personalGrowth].contains(goal.area) {
            return languages.filter { language in language.words.contains { words.contains([$0]) } }.flatMap(\.places)
        }
        guard areas.contains(goal.area) else { return [] }
        guard goal.area == .travel || KeywordIndex.travelWords.contains(where: { words.contains([$0]) })
            || words.contains(["lua", "de", "mel"]) || words.contains(["honeymoon"]) else { return [] }
        let seen = scenes.keys.sorted().filter { scene in (scenes[scene] ?? []).contains { words.contains($0) } }
        guard let place = PlaceFinder.find(tokens: words.tokens, places: library.places),
              !leaving.contains(where: { words.contains($0) }) else { return seen }
        return seen + [place.id]
    }

    /// "Morar fora do Brasil": o Brasil é de onde ela sai.
    static let leaving: [[String]] = [["fora", "do", "brasil"], ["sair", "do", "brasil"], ["fora", "do", "pais"],
                                      ["outside", "brazil"], ["leave", "brazil"]]

    /// A foto do lugar `photo` serve para a meta do lugar `goal`?
    static func matches(photo: String, goal: String) -> Bool {
        // O próprio lugar; a meta é maior (Roma serve a "Itália"); ou a foto é da região da meta (o Nordeste, a "Jericoacoara").
        if photo == goal || ancestors(photo).contains(goal) { return true }
        if ancestors(goal).contains(photo) { return true }
        // Vizinhas no mesmo país pequeno: Veneza serve a quem vai a Roma.
        guard let parent = parents[photo], parent == parents[goal] else { return false }
        return !large.contains(parent)
    }

    /// A foto pode entrar na meta? Sem lugar, sempre. Com lugar, só em meta sem lugar ou no lugar certo.
    static func allows(_ photoID: String, goalPlaces: [String], places: [String: String]) -> Bool {
        guard let photoPlace = places[photoID], scenes[photoPlace] == nil else { return true }
        let destinations = goalPlaces.filter { scenes[$0] == nil }
        return destinations.isEmpty || destinations.contains { matches(photo: photoPlace, goal: $0) }
    }
}

extension SubthemeCatalog {
    /// As fotos do pacote que servem para os lugares: as do próprio lugar primeiro, depois as do país.
    func photos(of goalPlaces: [String]) -> [String] {
        let fit = places.filter { photo in goalPlaces.contains { PhotoPlaces.matches(photo: photo.value, goal: $0) } }
        return fit.keys.sorted { a, b in
            let exactA = goalPlaces.contains(fit[a] ?? ""), exactB = goalPlaces.contains(fit[b] ?? "")
            return exactA != exactB ? exactA : a < b
        }
    }
}
