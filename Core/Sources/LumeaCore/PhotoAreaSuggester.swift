import Foundation

/// Sugestão de área para as fotos da própria pessoa (item 35, decisão 44).
/// O iPhone classifica a foto no aparelho (framework Vision, `VNClassifyImageRequest`, sem internet) e
/// devolve rótulos em inglês com a confiança. Esta tabela liga os rótulos às 10 áreas e aos subtemas.
/// O que não casar fica "Sem área" e a pessoa escolhe na tela de conferência.
public enum PhotoAreaSuggester {
    /// Rótulo do Vision → subtema (`<área>.<subtema>`). Rótulos que o Vision não conhece só não casam.
    public static let table: [String: String] = {
        var map: [String: String] = [:]
        func add(_ subtheme: String, _ labels: String) {
            for label in labels.split(separator: " ") { map[String(label)] = subtheme }
        }
        add("health_body.food", "food fruit vegetable salad berry apple banana citrus_fruit orange strawberry blueberry avocado smoothie juice breakfast meal produce grape watermelon")
        add("health_body.movement", "sport running jogging gym exercise_equipment dumbbell fitness bicycle cycling swimming swimming_pool tennis soccer basketball volleyball surfing skateboard climbing pilates")
        add("health_body.rest", "bed bedroom pillow blanket sleeping hammock")
        add("health_body.energy", "spa massage bathtub sauna")
        add("finances.savings", "money currency coin banknote piggy_bank wallet calculator safe")
        add("finances.investing", "chart graph stock_market")
        add("finances.business", "shop store storefront retail bakery cafe restaurant")
        add("career.workspace", "computer laptop desk office keyboard monitor computer_monitor workspace")
        add("career.stage", "stage microphone podium auditorium")
        // Item 72a (decisão 52): estudo, faculdade e leitura passaram para Estudos.
        add("studies.course", "graduation diploma classroom school university blackboard")
        add("career.team", "meeting conference_room")
        add("love.couple", "couple")
        add("love.romance", "heart bouquet rose valentine")
        add("love.wedding", "wedding bride groom wedding_dress wedding_cake ring")
        add("family.children", "child baby toddler kid children infant")
        add("family.gathering", "family dining_table dinner_party")
        add("family.play", "toy playground teddy_bear swing sandbox")
        add("spirituality.meditation", "meditation candle incense")
        add("spirituality.nature", "forest tree waterfall lake river woodland jungle sunrise sunset")
        add("spirituality.yoga", "yoga yoga_mat")
        add("spirituality.faith", "church cathedral chapel religion cross prayer")
        add("home.own_home", "house home housing cottage villa cabin")
        add("home.decor", "living_room sofa couch interior_room furniture kitchen fireplace chandelier")
        add("home.garden", "garden plant potted_plant flowerpot flower houseplant greenhouse")
        add("home.order", "shelf bookshelf closet wardrobe")
        add("travel.beach", "beach sea ocean shore coast island palm_tree seashell")
        add("travel.mountains", "mountain hill snow alps glacier volcano")
        add("travel.cities", "city cityscape skyscraper street bridge tower monument landmark skyline")
        add("travel.adventure", "airplane aircraft airport suitcase luggage passport map hiking camping tent boat sailboat")
        add("studies.reading", "book library notebook")
        add("personal_growth.discipline", "calendar planner clock")
        add("personal_growth.skills", "pen writing handwriting")
        add("leisure.creativity", "painting art sculpture drawing craft canvas pottery")
        add("leisure.music", "guitar piano musical_instrument concert headphones violin drum music")
        add("leisure.friends", "party celebration friends")
        add("leisure.outdoors", "picnic park campfire")
        // Rodada 6b, item 47: imagens no estilo Pinterest (doces, café, decoração, plantas, frases, carro,
        // beleza, bichos) também caem numa área. A sugestão é só sugestão: a pessoa confere e muda em lote.
        add("health_body.food", "dessert baked_goods cake bread pastry cookie bowl sushi pizza pasta cooking oatmeal yogurt honey lemon cherry peach kiwi mango pineapple tomato nut vegetable_dish granola")
        add("health_body.movement", "sportswear sneaker athlete marathon stretching treadmill")
        add("health_body.energy", "cosmetics makeup lipstick nail_polish perfume skincare lotion towel bath")
        add("finances.savings", "credit_card cash gold jewelry")
        add("finances.freedom", "car automobile sports_car convertible luxury yacht")
        add("career.workspace", "tablet_computer office_supplies stationery")
        add("home.decor", "lamp rug vase mirror chair table window curtain dining_room bathroom interior_design decoration")
        add("home.garden", "succulent cactus leaf bonsai")
        add("travel.cities", "hotel castle palace lighthouse harbor pier")
        add("travel.beach", "resort tropical")
        add("travel.mountains", "desert canyon cliff")
        add("leisure.friends", "wine cocktail champagne")
        add("leisure.creativity", "camera photography dance dancing")
        add("personal_growth.reading", "books reading magazine journal")
        add("love.couple", "hug kiss")
        add("family.play", "dog cat puppy kitten pet")
        add("spirituality.meditation", "moon star night_sky crystal lotus")
        // Rodada 7a, item 54: saíram da tabela os rótulos que mandavam para a área errada (achado da Vanessa):
        // café, chá, xícara e bebida iam para Saúde; texto, documento e papel (as frases) iam para
        // Desenvolvimento. Agora a frase é lida pela camada de texto, e a xícara fica para o SigLIP, para o
        // que ela já ensinou ou, sem certeza, para "Organizar fotos" (com as 3 áreas mais prováveis).
        return map
    }()

    /// O rótulo como a tabela guarda: minúsculo, com "_" no lugar de espaço e hífen.
    public static func normalize(_ identifier: String) -> String {
        identifier.lowercased().replacingOccurrences(of: " ", with: "_").replacingOccurrences(of: "-", with: "_")
    }

    /// Confiança mínima de um rótulo para contar. Rodada 6b, item 47: era 0,1 e a área precisava de 0,3;
    /// as imagens do álbum dela ficavam todas "Sem área". Como é só sugestão, o limite ficou mais baixo.
    public static let minimumLabelConfidence: Float = 0.05
    /// Soma mínima de confiança da área vencedora; abaixo disso, "Sem área ainda".
    public static let minimumAreaScore: Float = 0.15

    public struct Suggestion: Sendable, Equatable {
        public var area: LifeArea
        public var subthemeID: String
    }

    /// A área (e o subtema mais forte dela) pelos rótulos do Vision; `nil` = "Sem área".
    /// Soma a confiança dos rótulos de cada área; empate fica com a área que vem antes na lista das 10.
    public static func suggest(_ labels: [(identifier: String, confidence: Float)]) -> Suggestion? {
        var areaScore: [LifeArea: Float] = [:]
        var subthemeScore: [String: Float] = [:]
        for label in labels where label.confidence >= minimumLabelConfidence {
            guard let subID = table[normalize(label.identifier)], let sub = ImageSubthemes.subtheme(id: subID) else { continue }
            areaScore[sub.area, default: 0] += label.confidence
            subthemeScore[subID, default: 0] += label.confidence
        }
        guard let best = LifeArea.allCases.max(by: { a, b in
            let sa = areaScore[a] ?? 0, sb = areaScore[b] ?? 0
            // `max(by:)` fica com o último entre iguais: inverte o desempate para ficar a 1ª área.
            return sa != sb ? sa < sb : LifeArea.allCases.firstIndex(of: a)! > LifeArea.allCases.firstIndex(of: b)!
        }), let score = areaScore[best], score >= minimumAreaScore else { return nil }
        let subs = ImageSubthemes.all.filter { $0.area == best }
        let topSub = subs.max { (subthemeScore[$0.id] ?? 0) < (subthemeScore[$1.id] ?? 0) }!
        return Suggestion(area: best, subthemeID: topSub.id)
    }
}
