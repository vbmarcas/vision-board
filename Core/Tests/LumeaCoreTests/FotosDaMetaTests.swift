import XCTest
@testable import LumeaCore

/// Rodada 8b (decisão 54): o mural segue o assunto da meta, com as fotos de verdade do pacote.
/// O caso que trouxe a regra: a meta "aprender inglês" com fotos de aquarela.
final class FotosDaMetaTests: XCTestCase {
    private let today = DayKey(year: 2026, month: 12, day: 23)!

    private static let pack: ImagePack = {
        let data = (try? Data(contentsOf: PacoteRealTests.pasta.appendingPathComponent("manifest.json"))) ?? Data()
        return ImagePack.decode(data)
    }()
    private static let source = pack.catalog(fallback: SubthemeCatalog([:]))

    private func goal(_ text: String, _ area: LifeArea, rank: Int = 1) -> Goal { Goal(area: area, text: text, priorityRank: rank) }

    private func boards(_ goals: [Goal], areas: [LifeArea]? = nil, seed: UInt64 = 1, source: SubthemeCatalog? = nil,
                        existing: [Board] = []) -> [Board] {
        BoardGeneration.generate(BoardGeneration.Request(
            areas: areas ?? [goals[0].area], goals: goals, source: source ?? Self.source, existingBoards: existing,
            today: today, seed: seed)).boards
    }

    private func subtheme(_ photo: PhotoRef) -> String { Self.pack.item(photoID: photo.id)?.subthemeID ?? "?" }
    /// O subtema da foto e os outros em que ela também serve.
    private func subthemes(_ photo: PhotoRef) -> Set<String> {
        guard let item = Self.pack.item(photoID: photo.id) else { return [] }
        return Set([item.subthemeID] + (item.tambem ?? []))
    }
    private func place(_ photo: PhotoRef) -> String? { Self.pack.item(photoID: photo.id)?.lugar }

    // MARK: As metas comuns

    /// A meta, a área, o assunto principal e o que mais pode aparecer. Nada fora disso.
    private static let common: [(text: String, area: LifeArea, main: Set<String>, also: Set<String>)] = [
        ("Aprender inglês", .studies, ["studies.languages", "travel.cities"], ["studies.reading"]),
        ("Aprender um idioma novo", .studies, ["studies.languages"], ["studies.reading"]),
        ("Passar no concurso", .studies, ["studies.exams"], ["studies.reading"]),
        ("Passar na OAB", .studies, ["studies.exams"], ["studies.reading"]),
        ("Passar no ENEM", .studies, ["studies.exams"], ["studies.reading"]),
        ("Terminar a faculdade", .studies, ["studies.course"], ["studies.exams", "studies.reading"]),
        ("Ler 12 livros", .studies, ["studies.reading"], ["personal_growth.discipline"]),
        ("Ser promovida", .career, ["career.office"], ["career.team", "career.workspace"]),
        ("Conseguir um emprego novo", .career, ["career.office"], ["career.team", "career.workspace"]),
        ("Aprender a programar", .career, ["career.tech"], ["career.office", "career.workspace"]),
        ("Comprar um carro", .finances, ["finances.car"], []),
        ("Quitar minhas dívidas", .finances, ["finances.freedom"], ["finances.savings"]),
        ("Abrir meu negócio", .finances, ["finances.business"], ["career.workspace", "career.office"]),
        ("Ir à academia 3 vezes por semana", .healthAndBody, ["health_body.gym"], ["health_body.movement", "health_body.food"]),
        ("Correr 5 km", .healthAndBody, ["health_body.movement"], ["health_body.gym", "leisure.outdoors", "health_body.energy"]),
        ("Cuidar da pele", .healthAndBody, ["health_body.selfcare", "love.selflove"], ["health_body.rest"]),
        ("Engravidar", .family, ["family.baby"], ["family.children", "family.care"]),
        ("Ter um cachorro", .family, ["family.dogs"], ["home.decor"]),
        ("Adotar um gato", .family, ["family.cats"], ["home.decor"]),
        ("Ter um pet", .family, ["family.dogs", "family.cats"], ["home.decor"]),
        ("Reformar a cozinha", .home, ["home.renovation"], ["home.decor"]),
        ("Mudar de casa", .home, ["home.renovation", "home.own_home"], ["home.decor"]),
        ("Aprender a cozinhar", .leisure, ["leisure.cooking"], ["health_body.food", "family.gathering"]),
        ("Fazer aula de dança", .leisure, ["leisure.dance"], ["leisure.music", "leisure.friends"]),
        ("Aprender fotografia", .leisure, ["leisure.photography"], ["leisure.creativity", "leisure.outdoors"]),
        ("Pintar quadros", .leisure, ["leisure.creativity"], ["personal_growth.skills"]),
        ("Tirar o passaporte", .travel, ["travel.abroad"], ["travel.cities"]),
        ("Tirar carteira de motorista", .personalGrowth, ["finances.car"], []),
        ("Tocar violão", .leisure, ["leisure.music"], ["career.stage"]),
        ("Fazer yoga", .healthAndBody, ["spirituality.yoga"], ["spirituality.meditation", "health_body.rest"]),
        ("Escrever um livro", .personalGrowth, ["personal_growth.discipline", "career.workspace"], ["studies.reading"]),
        ("Beber mais água", .healthAndBody, ["health_body.energy", "health_body.food"], []),
        ("Melhorar meu casamento", .love, ["love.couple"], ["love.romance"]),
        ("Casar", .love, ["love.wedding"], ["love.couple", "love.romance"]),
        ("Fazer uma viagem de carro", .travel, ["finances.car"], ["travel.mountains", "travel.adventure", "travel.abroad"]),
        ("Comprar um sofá novo", .finances, ["home.decor"], ["home.own_home"]),
        ("Ter mais disciplina", .personalGrowth, ["personal_growth.discipline"], ["personal_growth.confidence", "health_body.energy"]),
    ]

    func testMetaComumSoTrazFotosDoAssunto() {
        var problems: [String] = []
        for item in Self.common {
            let allowed = item.main.union(item.also)
            for seed in 0..<8 as Range<UInt64> {
                let made = boards([goal(item.text, item.area)], seed: seed)
                XCTAssertEqual(made.count, 3, item.text)
                for (i, board) in made.enumerated() {
                    let subs = board.photos.map(subthemes)
                    let odd = subs.filter { $0.isDisjoint(with: allowed) }.flatMap { $0 }
                    if !odd.isEmpty { problems.append("\(item.text), mural \(i + 1): \(odd.sorted())") }
                    if subs.allSatisfy({ $0.isDisjoint(with: item.main) }) { problems.append("\(item.text), mural \(i + 1): sem o assunto principal") }
                    XCTAssertEqual(Set(board.photos.map(\.id)).count, board.photos.count, "\(item.text): foto repetida no mural")
                    XCTAssertTrue(board.photos.allSatisfy { $0.area == item.area }, item.text)
                }
            }
        }
        XCTAssertEqual(Array(Set(problems)).sorted(), [])
    }

    /// O assunto principal aparece bem em todos os murais, não só no primeiro.
    func testOAssuntoPrincipalSeEspalhaPelosMurais() {
        for (text, area, main) in [("Aprender inglês", LifeArea.studies, Set(["studies.languages", "travel.cities"])),
                                   ("Passar no concurso", .studies, ["studies.exams"]),
                                   ("Comprar um carro", .finances, ["finances.car"])] {
            for seed in 0..<8 as Range<UInt64> {
                for board in boards([goal(text, area)], seed: seed) {
                    let count = board.photos.filter { !main.isDisjoint(with: subthemes($0)) }.count
                    XCTAssertGreaterThanOrEqual(count * 5, board.photos.count * 2, "\(text): só \(count) de \(board.photos.count)")
                }
            }
        }
    }

    /// Nos 266 sonhos do teste da área: quantas fotos do assunto cada meta tem. Com menos de 9, o mural grande se completa
    /// com outras da área, que podem não combinar.
    func testTodoSonhoComumTemFotosDoAssunto() {
        var few: [String] = []
        for (dream, _) in AreaDoSonhoTests.dreams {
            guard let area = PlanEngine.detectArea(dream: dream) else { continue }
            let fit = AreaBoards.packPhotos(area: area, goals: [goal(dream, area)], source: Self.source)
            let count = fit.groups.reduce(0) { $0 + $1.photos.count }
            if count < BoardLayout.nine.photoCount { few.append("\(dream) (\(area.rawValue)): \(count)") }
        }
        XCTAssertEqual(few, [], "metas com menos de 9 fotos do assunto")
    }

    /// A mesma meta guardada em outra área continua com as fotos dela.
    func testOAssuntoValeEmOutraArea() {
        for (text, area, main) in [("Passar no concurso público", LifeArea.career, "studies.exams"),
                                   ("Aprender inglês", .personalGrowth, "studies.languages"),
                                   ("Aprender inglês", .career, "studies.languages"),
                                   ("Aprender a cozinhar", .healthAndBody, "leisure.cooking"),
                                   ("Juntar para a casa própria", .finances, "home.own_home"),
                                   ("Juntar para o casamento", .finances, "love.wedding")] {
            let made = boards([goal(text, area)], areas: [area])
            XCTAssertEqual(made.count, 3)
            XCTAssertTrue(made.allSatisfy { $0.photos.contains { subtheme($0) == main } }, "\(text) em \(area.rawValue)")
            XCTAssertFalse(made.flatMap(\.photos).contains { subtheme($0) == "leisure.creativity" }, "nada de pintura")
        }
    }

    /// "Gerar 3 murais" de uma meta usa só ela; a folha da área mistura as metas da área.
    func testDuasMetasNaMesmaArea() {
        let english = goal("Aprender inglês", .studies), exam = goal("Passar no concurso", .studies, rank: 2)
        let both = Set(boards([english, exam], areas: [.studies]).flatMap(\.photos).map(subtheme))
        XCTAssertTrue(both.isSuperset(of: ["studies.languages", "studies.exams"]))
        let one = Set(boards([english], areas: [.studies]).flatMap(\.photos).map(subtheme))
        XCTAssertFalse(one.contains("studies.exams"))
    }

    // MARK: Lugares

    func testViagemSoTrazOLugarDaMeta() {
        let cases: [(String, Set<String>)] = [
            ("Viajar para o Japão", ["japao"]), ("Conhecer Paris", ["paris"]),
            ("Visit Italy", ["italia", "roma", "veneza", "amalfi", "toscana"]),
            ("Passar o réveillon em Nova York", ["nova-york"]), ("Conhecer Lisboa", ["lisboa", "porto", "portugal"]),
            ("Viajar para a Grécia", ["grecia", "santorini"]), ("Conhecer as Cataratas do Iguaçu", ["foz-do-iguacu"]),
            ("Conhecer a Espanha", ["espanha", "barcelona", "madri"]), ("Conhecer o Rio de Janeiro", ["rio-de-janeiro"]),
            ("Conhecer Salvador", ["salvador", "nordeste"]),
            ("Viajar pelo Brasil", ["rio-de-janeiro", "foz-do-iguacu", "lencois-maranhenses", "nordeste", "maceio", "salvador"]),
        ]
        for (text, expected) in cases {
            for seed in 0..<6 as Range<UInt64> {
                let made = boards([goal(text, .travel)], seed: seed)
                let places = made.flatMap(\.photos).compactMap(place).filter { $0 != "neve" && $0 != "aurora" }
                XCTAssertFalse(places.isEmpty, "\(text): sem foto do lugar")
                XCTAssertTrue(Set(places).isSubset(of: expected), "\(text): \(Set(places).subtracting(expected))")
            }
        }
        // Lugar sem foto no pacote: nenhuma de outro lugar.
        for text in ["Ir para a Disney", "Viajar para o Egito", "Viajar para Porto Seguro"] {
            let places = boards([goal(text, .travel)]).flatMap(\.photos).compactMap(place)
            XCTAssertEqual(Set(places).subtracting(["nordeste", "neve", "aurora"]), [], text)
        }
        // Com fotos do destino, nada de praia ou montanha qualquer.
        for seed in 0..<6 as Range<UInt64> {
            let subs = Set(boards([goal("Viajar para o Japão", .travel)], seed: seed).flatMap(\.photos).map(subtheme))
            XCTAssertTrue(subs.isSubset(of: ["travel.cities", "travel.abroad"]), "\(subs)")
        }
        // Sem destino, os lugares do mundo entram.
        XCTAssertFalse(boards([goal("Viajar mais", .travel)]).flatMap(\.photos).compactMap(place).isEmpty)
    }

    func testNeveEAurora() {
        XCTAssertTrue(boards([goal("Ver a neve", .travel)]).allSatisfy { $0.photos.contains { place($0) == "neve" } })
        for seed in 0..<4 as Range<UInt64> {
            XCTAssertTrue(boards([goal("Ver a aurora boreal", .travel)], seed: seed).flatMap(\.photos).contains { place($0) == "aurora" })
        }
    }

    /// Quem quer morar fora do Brasil não quer fotos do Brasil.
    func testForaDoBrasilNaoTrazOBrasil() {
        XCTAssertEqual(PhotoPlaces.places(of: goal("Morar fora do Brasil", .travel)), [])
        XCTAssertEqual(PhotoPlaces.places(of: goal("Viajar pelo Brasil", .travel)), ["brasil"])
        XCTAssertEqual(PhotoPlaces.places(of: goal("Ver a neve no Chile", .travel)), ["neve", "chile"])
        XCTAssertEqual(PhotoPlaces.places(of: goal("Ter um jardim bonito", .home)), [], "Bonito, a cidade, só em viagem")
    }

    /// "Ter mais fé" traz as imagens de fé; com "Só paz, natureza e gratidão" (tela 2b), nenhuma.
    func testFeComARespostaDela() {
        let faith = goal("Ter mais fé", .spirituality)
        XCTAssertTrue(boards([faith]).flatMap(\.photos).contains { subtheme($0) == "spirituality.faith" })
        var calm = Self.source
        calm.faithChoice = false
        let without = boards([faith], source: calm)
        XCTAssertEqual(without.count, 3)
        XCTAssertFalse(without.flatMap(\.photos).contains { subtheme($0) == "spirituality.faith" })
    }

    /// O idioma leva para onde ele é falado, e nunca para outro país.
    func testIdiomaTrazOsLugaresDele() {
        func places(_ text: String) -> Set<String> {
            Set((0..<4 as Range<UInt64>).flatMap { boards([goal(text, .studies)], seed: $0) }.flatMap(\.photos).compactMap(place))
        }
        XCTAssertEqual(places("Aprender francês"), ["paris"])
        XCTAssertEqual(places("Aprender inglês"), ["londres", "nova-york"])
        XCTAssertEqual(places("Aprender italiano"), ["italia", "roma", "veneza", "amalfi", "toscana"])
        XCTAssertEqual(places("Aprender espanhol"), ["espanha", "barcelona", "madri"])
        XCTAssertEqual(places("Aprender alemão"), [], "sem foto da Alemanha: nada de Londres")
    }

    func testRegraDosLugares() {
        XCTAssertTrue(PhotoPlaces.matches(photo: "roma", goal: "italia"))
        XCTAssertTrue(PhotoPlaces.matches(photo: "veneza", goal: "roma"), "mesmo país")
        XCTAssertFalse(PhotoPlaces.matches(photo: "paris", goal: "japao"))
        XCTAssertFalse(PhotoPlaces.matches(photo: "nova-york", goal: "miami"), "país grande: só a própria cidade")
        XCTAssertTrue(PhotoPlaces.matches(photo: "nova-york", goal: "estados-unidos"))
        XCTAssertFalse(PhotoPlaces.matches(photo: "rio-de-janeiro", goal: "gramado"))
        XCTAssertTrue(PhotoPlaces.matches(photo: "lencois-maranhenses", goal: "nordeste"))
        XCTAssertTrue(PhotoPlaces.matches(photo: "nordeste", goal: "jericoacoara"))
        XCTAssertTrue(PhotoPlaces.matches(photo: "nordeste", goal: "brasil"))
        // Todo lugar do pacote existe na biblioteca (ou é neve e aurora).
        let known = Set(PersonalizationLibrary.bundled.places.map(\.id)).union(PhotoPlaces.scenes.keys)
        XCTAssertEqual(Set(Self.pack.items.compactMap(\.lugar)).subtracting(known), [])
        XCTAssertEqual(Set(PhotoPlaces.parents.keys).union(PhotoPlaces.parents.values).subtracting(known), [])
        XCTAssertEqual(Set(PhotoPlaces.languages.flatMap(\.places)).subtracting(known), [])
    }

    // MARK: A tabela

    func testTodoAssuntoApontaParaSubtemaQueExisteETemFoto() {
        for subject in GoalPhotos.subjects {
            XCTAssertFalse(subject.words.isEmpty)
            for pick in subject.picks {
                XCTAssertNotNil(ImageSubthemes.subtheme(id: pick.id), pick.id)
                XCTAssertFalse((Self.source.photosBySubtheme[pick.id] ?? []).isEmpty, "\(pick.id) sem foto")
                XCTAssertTrue((1...3).contains(pick.weight))
            }
        }
    }

    /// A estrada serve a "Liberdade" e a "Carro"; no subtema dela vem primeiro.
    func testUmaFotoPodeServirADoisAssuntos() {
        let road = ImagePackItem(id: "finances.freedom-01", area: "finances", subtema: "freedom", arquivo: "a.jpg", tambem: ["finances.car"])
        let car = ImagePackItem(id: "finances.car-01", area: "finances", subtema: "car", arquivo: "b.jpg")
        let pack = ImagePack(items: [road, car])
        XCTAssertEqual(pack.photoIDs(subtheme: "finances.freedom"), ["pack:finances.freedom-01"])
        XCTAssertEqual(pack.photoIDs(subtheme: "finances.car"), ["pack:finances.car-01", "pack:finances.freedom-01"])
        for item in Self.pack.items { for sub in item.tambem ?? [] { XCTAssertNotNil(ImageSubthemes.subtheme(id: sub), "\(item.id): \(sub)") } }
    }

    func testSequenciaPeloPesoEEspalhada() {
        let main = GoalPhotoGroup(key: "a", weight: 3, photos: (1...12).map { "a\($0)" })
        let other = GoalPhotoGroup(key: "b", weight: 1, photos: (1...8).map { "b\($0)" })
        XCTAssertEqual(GoalPhotos.shares([main, other], slots: 19), [12, 7], "o que o principal não tem vai para o outro")
        XCTAssertEqual(GoalPhotos.shares([main, other], slots: 4), [3, 1])
        XCTAssertEqual(GoalPhotos.shares([main, other], slots: 99), [12, 8])
        let order = GoalPhotos.sequence([main, other], slots: 19)
        XCTAssertEqual(order.count, 20)
        XCTAssertEqual(Set(order).count, 20, "nenhuma se repete, nenhuma some")
        XCTAssertGreaterThanOrEqual(order.prefix(6).filter { $0.hasPrefix("a") }.count, 3)
        XCTAssertGreaterThanOrEqual(order.dropFirst(10).prefix(9).filter { $0.hasPrefix("a") }.count, 4, "sobra do principal para o último")
        XCTAssertEqual(GoalPhotos.sequence([], slots: 9), [])
    }

    // MARK: As fotos dela e os murais que já existem

    func testAsFotosDelaDoAssuntoVemPrimeiro() {
        func mine(_ n: Int, _ sub: String?) -> UserPhoto {
            UserPhoto(id: fixedID(700 + n), area: .studies, addedOn: today, subthemeID: sub)
        }
        let photos = (1...6).map { mine($0, "studies.course") } + (7...10).map { mine($0, "studies.languages") }
        let source = Self.source.withUserPhotos(photos, choice: .mixed)
        let first = boards([goal("Aprender inglês", .studies)], source: source)[0]
        let languages = Set(photos.suffix(4).map(\.photoID))
        XCTAssertTrue(languages.isSubset(of: Set(first.photos.map(\.id))), "as 4 de idioma entram antes das outras dela")
    }

    /// O mural de inglês que já está no app, com aquarelas, se conserta ao abrir.
    func testConsertaOMuralQueJaExiste() {
        let english = Goal(id: fixedID(801), area: .studies, text: "Aprender inglês", priorityRank: 1)
        let mine = PhotoSource.userPhotoID(fixedID(802))
        func board(_ n: Int, favorite: Bool) -> Board {
            Board(id: fixedID(n), layout: .four,
                  photos: ["pack:personal_growth.skills-01", "pack:studies.languages-01", "pack:personal_growth.skills-02", mine]
                    .map { PhotoRef(id: $0, area: .studies) },
                  goalIDs: [english.id], createdOn: today, isPinned: favorite, areas: [.studies])
        }
        let old = [board(803, favorite: false), board(804, favorite: true)]
        let fixed = AreaBoards.refit(old, goals: [english], source: Self.source)
        XCTAssertFalse(fixed[0].photos.contains { $0.id.contains("skills") }, "as aquarelas saíram")
        XCTAssertEqual(fixed[0].photos[1], old[0].photos[1], "a que já combinava fica")
        XCTAssertEqual(fixed[0].photos[3], old[0].photos[3], "a foto dela fica")
        XCTAssertEqual(Set(fixed[0].photos.map(\.id)).count, 4)
        XCTAssertEqual(fixed[1], old[1], "o favorito não muda")
        XCTAssertEqual(AreaBoards.refit(fixed, goals: [english], source: Self.source), fixed, "de novo, não muda nada")
        XCTAssertEqual(AreaBoards.refit(old, goals: [], source: Self.source), old, "sem meta na área, não mexe")
    }

    /// Trocar uma foto mostra tudo da área, com as do assunto na frente.
    func testTrocarFotoMostraAAreaInteira() {
        let goals = [goal("Aprender inglês", .studies)]
        let short = AreaBoards.catalog(area: .studies, goals: goals, source: Self.source).photos(in: .studies)
        let full = AreaBoards.catalog(area: .studies, goals: goals, source: Self.source, withRest: true).photos(in: .studies)
        XCTAssertEqual(Array(full.prefix(short.count)), short)
        XCTAssertGreaterThan(full.count, short.count)
        XCTAssertTrue(full.contains { subtheme($0) == "studies.exams" })
    }
}
