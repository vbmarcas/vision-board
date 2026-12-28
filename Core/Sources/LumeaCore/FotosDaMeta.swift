import Foundation

// As fotos do pacote pelo assunto da meta (rodada 8b, decisão 54).
//
// O caso que trouxe a regra: a meta "aprender inglês" com fotos de aquarela. "Idiomas" não tinha foto e pegava
// emprestado de "Novas habilidades", que era só aquarela. As regras agora:
// 1. O assunto sai das palavras da meta (`subjects`), em qualquer área: "passar no concurso" guardada em Carreira
//    também ganha fotos de prova. Sem assunto conhecido, vale a receita da biblioteca.
// 2. As fotos entram pelo peso e espalhadas (3 de idioma para 1 de leitura), para todo mural ter o assunto principal.
// 3. O resto da área só entra quando as fotos do assunto não enchem o mural.
// 4. Rodada 10: um subtema junta coisas diferentes ("Movimento" tem corrida e piscina). A foto pode ter um assunto exato
//    (`ImagePackItem.assuntos`), e a meta que cita esse assunto usa primeiro as dele e nenhuma de outro: "correr uma
//    maratona" sem piscina nem bola de tênis. A tabela está em AssuntosDasMetas.swift.
// 5. A foto de um lugar reconhecível (Paris) nunca entra na meta de outro lugar (Japão). Em meta de idioma, entram as
//    de onde ele é falado: "aprender francês" ganha Paris.
// `FotosDaMetaTests` confere as metas comuns com o pacote de verdade.

/// Um grupo de fotos do pacote para uma meta, com o peso dele no mural.
public struct GoalPhotoGroup: Sendable, Equatable {
    /// O subtema, `assunto:<assunto>` nas fotos de um assunto exato, ou `lugar:<id>` nas do lugar da meta.
    public var key: String
    public var weight: Int
    public var photos: [String]
}

public enum GoalPhotos {
    /// Um subtema com o peso dele.
    public struct Pick: Sendable, Equatable {
        /// O subtema: diz também quais fotos dela combinam com a meta.
        public var id: String
        /// 0: só entra quando as outras não enchem o mural.
        public var weight: Int
        /// Do pacote, só as fotos com este assunto exato, de qualquer subtema. `nil`: as do subtema.
        public var topic: String?

        public init(_ id: String, _ weight: Int, _ topic: String? = nil) {
            self.id = id
            self.weight = weight
            self.topic = topic
        }
    }

    /// Palavras que dizem o assunto da meta, e as fotos dele.
    struct Subject: Sendable {
        /// Uma palavra ou expressão. Vale o começo da última palavra ("corrida" pega "corridas"); com "=" na frente, só a
        /// palavra inteira ("=casa" não pega "casal").
        struct Word: Sendable {
            var parts: [String]
            var isExact: Bool
        }

        /// As áreas em que o assunto vale (nas outras, a mesma palavra quer dizer outra coisa).
        var areas: Set<LifeArea>
        var picks: [Pick]
        var words: [Word]
        /// Outros assuntos exatos que combinam com este (a barraca, em "mais natureza").
        var also: Set<String>
        /// Assuntos e cenas que não entram, mesmo num subtema da meta (o casal, na viagem de quem vai sozinha; a aurora,
        /// na trilha).
        var without: Set<String>

        init(_ areas: Set<LifeArea>, _ picks: [Pick], also: Set<String> = [], without: Set<String> = [], _ words: [String]) {
            self.areas = areas
            self.picks = picks
            self.also = also
            self.without = without
            self.words = words.map { Word(parts: TextMatch.tokens($0), isExact: $0.hasPrefix("=")) }
        }

        func isMentioned(in words: DreamWords) -> Bool {
            self.words.contains { $0.isExact ? words.containsExactly($0.parts) : words.contains($0.parts) }
        }
    }

    /// As fotos que uma meta pede: os subtemas e os assuntos exatos que combinam com ela.
    struct Choice: Sendable {
        var picks: [Pick]
        /// Os assuntos exatos que ela cita. Vazio: não citou nenhum.
        var topics: Set<String> = []
        var without: Set<String> = []

        /// A foto deste lugar ou cena fica de fora?
        func excludes(place: String?) -> Bool { place.map(without.contains) ?? false }

        /// A foto com estes assuntos exatos combina com a meta? Sem assunto exato, sempre.
        func fits(_ photoTopics: Set<String>) -> Bool {
            if photoTopics.isEmpty { return true }
            guard photoTopics.isDisjoint(with: without) else { return false }
            return topics.isEmpty ? photoTopics.isDisjoint(with: GoalPhotos.narrowTopics) : !photoTopics.isDisjoint(with: topics)
        }
    }

    /// Assuntos que só fazem sentido para quem falou deles: a balança da Justiça não serve a toda prova.
    static let narrowTopics: Set<String> = ["direito", "medicina", "moto", "dentes"]

    /// As paisagens sem lugar do pacote.
    static let scenery: Set<String> = ["travel.beach", "travel.mountains", "travel.adventure"]

    // MARK: O assunto da meta

    /// O primeiro assunto que o sonho cita nesta área.
    static func subject(of words: DreamWords, in area: LifeArea) -> Subject? {
        subjects.first { $0.areas.contains(area) && $0.isMentioned(in: words) }
    }

    /// Os subtemas das fotos da meta, do principal ao complemento.
    public static func picks(for goal: Goal, library: PersonalizationLibrary = .bundled) -> [Pick] {
        choice(for: goal, library: library).picks
    }

    static func choice(for goal: Goal, library: PersonalizationLibrary = .bundled) -> Choice {
        let words = DreamWords(goal.text)
        if let subject = subject(of: words, in: goal.area) {
            let topics = Set(subject.picks.filter { $0.weight > 0 }.compactMap(\.topic))
            return Choice(picks: subject.picks, topics: topics.isEmpty ? [] : topics.union(subject.also), without: subject.without)
        }
        let recipe = Personalization.chooseRecipe(tokens: words.tokens, in: library.area(goal.area)).recipe
        return Choice(picks: recipe.subthemes.map { Pick($0.id, $0.weight) })
    }

    /// As fotos do pacote para as metas (as de uma área, na ordem da prioridade), em grupos com peso.
    /// Foto que já está num grupo não se repete no seguinte.
    public static func groups(for goals: [Goal], source: SubthemeCatalog, faith: Bool,
                              library: PersonalizationLibrary = .bundled) -> [GoalPhotoGroup] {
        var groups: [GoalPhotoGroup] = []
        var used = Set<String>()
        for goal in GoalRanking.ordered(goals) {
            let places = PhotoPlaces.places(of: goal, library: library)
            let choice = choice(for: goal, library: library)
            var picks = choice.picks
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
                let all = pick.topic.map { source.photosByTopic[$0] ?? [] } ?? source.photosBySubtheme[pick.id] ?? []
                let photos = all.filter {
                    let topics = source.topicsByPhoto[$0] ?? []
                    return !choice.excludes(place: source.places[$0])
                        && PhotoPlaces.allows($0, goalPlaces: places, places: source.places, area: goal.area)
                        && (pick.topic == nil ? choice.fits(topics) : topics.isDisjoint(with: choice.without))
                        && used.insert($0).inserted
                }
                let key = pick.topic.map { "assunto:" + $0 } ?? pick.id
                if !photos.isEmpty { groups.append(GoalPhotoGroup(key: key, weight: pick.weight, photos: photos)) }
            }
        }
        return groups
    }

    // MARK: A ordem

    /// A ordem em que as fotos entram nos murais: cada grupo na proporção do peso, espalhado por igual nos
    /// primeiros `slots` quadros; o que sobrar vem depois. Assim o 1º mural não gasta todas as do assunto principal
    /// (o 1º grupo), que abre a ordem e aparece a passos iguais.
    /// Os grupos de peso 0 são a reserva: só as que faltam para encher os quadros, espalhadas entre as outras.
    public static func sequence(_ groups: [GoalPhotoGroup], slots: Int) -> [String] {
        let main = groups.filter { $0.weight > 0 }
        let reserve = groups.filter { $0.weight <= 0 }.flatMap(\.photos)
        let filling = Array(reserve.prefix(max(0, slots - main.reduce(0) { $0 + $1.photos.count })))
        let extra = filling.isEmpty ? [] : [GoalPhotoGroup(key: "reserva", weight: 1, photos: filling)]
        return spread(main + extra, slots: slots) + reserve.dropFirst(filling.count)
    }

    private static func spread(_ groups: [GoalPhotoGroup], slots: Int) -> [String] {
        let groups = groups.filter { !$0.photos.isEmpty }
        guard !groups.isEmpty else { return [] }
        let counts = shares(groups, slots: slots)
        let total = counts.reduce(0, +)
        // As do assunto principal têm lugar marcado: com 5 fotos de cozinha em 19 quadros, todo mural ganha a sua.
        let marked = Set((0..<counts[0]).map { $0 * total / counts[0] })
        var taken = Array(repeating: 0, count: groups.count)
        var result: [String] = []
        for step in 0..<total {
            // Nos outros quadros, o grupo mais atrasado em relação à parte dele; no empate, o primeiro.
            var best = marked.contains(step) ? 0 : -1
            var bestLag = -Double.infinity
            for i in groups.indices.dropFirst() where best != 0 && taken[i] < counts[i] {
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

    /// Os destinos em que se vê neve ou aurora: a foto delas entra mesmo sem a meta falar.
    static let homes: [String: Set<String>] = [
        "neve": ["suica", "alpes", "austria", "noruega", "suecia", "finlandia", "islandia", "canada", "alasca", "russia",
                 "patagonia", "bariloche"],
        "aurora": ["noruega", "suecia", "finlandia", "islandia", "canada", "alasca"],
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
    /// A neve e a aurora: em quem fala delas, no destino que as tem, ou em Viagens sem destino. Na Chapada e no sítio, não.
    static func allows(_ photoID: String, goalPlaces: [String], places: [String: String], area: LifeArea) -> Bool {
        guard let photoPlace = places[photoID] else { return true }
        let destinations = goalPlaces.filter { scenes[$0] == nil }
        if scenes[photoPlace] != nil {
            return goalPlaces.contains(photoPlace) || (area == .travel && goalPlaces.isEmpty)
                || destinations.contains { homes[photoPlace]?.contains($0) == true }
        }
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
