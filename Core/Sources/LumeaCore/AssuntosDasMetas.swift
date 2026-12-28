import Foundation

// A tabela dos assuntos (rodada 8b, decisão 54; assuntos exatos na rodada 10, decisão 56): as palavras da meta → as fotos dela.
//
// - Vale o primeiro assunto que a meta citar, na ordem das listas: o mais específico vem antes.
// - `Pick("health_body.movement", 3, "corrida")`: só as fotos marcadas com "corrida" (`assuntos` do manifest). O subtema na
//   frente diz quais fotos DELA combinam com a meta.
// - Peso 0: reserva. Só entra quando as outras não enchem os murais (3 murais pedem 19 fotos).
// - A ordem das fotos conta: a que serve a dois `Pick` fica com o primeiro.
// - "=casa": só a palavra inteira ("casa" sozinha também pegaria "casal").
// `FotosDaMetaTests` confere as metas comuns com o pacote de verdade.

extension GoalPhotos {
    private typealias S = Subject

    /// Todas as áreas, menos estas.
    private static func all(except: Set<LifeArea>) -> Set<LifeArea> { Set(LifeArea.allCases).subtracting(except) }

    /// Onde as palavras de autocuidado valem. Fora de Casa ("guarda-roupa" é móvel) e de Finanças (é compra).
    private static let beauty: Set<LifeArea> = [.selfCare, .healthAndBody, .love, .personalGrowth, .leisure]
    /// O curso de maquiagem ou o salão também são beleza.
    private static let beautyWork: Set<LifeArea> = beauty.union([.studies, .career])
    private static let body: Set<LifeArea> = [.healthAndBody, .leisure, .personalGrowth]
    private static let learning: Set<LifeArea> = [.studies, .career, .personalGrowth]
    private static let hobby: Set<LifeArea> = [.leisure, .studies, .personalGrowth, .career, .selfCare]

    static let subjects: [Subject] = trips + courses + home + family + sports + care + hobbies + work + spirit + money

    // MARK: Viagens e natureza

    private static let trips: [Subject] = [
        S([.travel], [Pick("finances.car", 2, "carro"), Pick("travel.mountains", 1), Pick("travel.adventure", 1), Pick("travel.abroad", 1)],
          also: ["acampar", "camera"],
          ["viagem de carro", "viajar de carro", "motorhome", "road trip"]),
        // A dois ou com as crianças: em Viagens, quem vai junto muda as fotos.
        S([.travel], [Pick("love.couple", 2, "a_dois"), Pick("travel.beach", 2), Pick("love.couple", 1), Pick("travel.abroad", 1),
                      Pick("travel.cities", 1)], also: ["camera"],
          ["lua de mel", "romantica", "romantico", "a dois", "namorado", "namorada", "marido", "esposa", "honeymoon",
           "romantic", "husband", "wife", "boyfriend", "girlfriend"]),
        S([.travel, .family, .leisure], [Pick("family.play", 2), Pick("leisure.fun", 1, "parque"), Pick("travel.abroad", 2), Pick("travel.beach", 0)],
          without: ["a_dois"],
          ["disney", "parque de diversao", "parque de diversoes", "beto carrero", "theme park"]),
        S([.travel, .family], [Pick("family.play", 2), Pick("travel.beach", 2), Pick("travel.abroad", 1), Pick("travel.adventure", 1)],
          without: ["a_dois"],
          ["viajar com meus filhos", "viajar com os filhos", "viajar em familia", "viajar com a familia", "viagem em familia",
           "viagem com a familia", "family trip", "travel with my kids", "travel with my family"]),
        S([.travel], [Pick("family.play", 2), Pick("travel.beach", 2), Pick("travel.abroad", 1), Pick("travel.adventure", 1)],
          without: ["a_dois"],
          ["filho", "filha", "filhos", "crianca", "criancas", "familia", "kids", "children", "family"]),
        S([.travel], [Pick("travel.abroad", 2), Pick("travel.cities", 2), Pick("travel.beach", 1), Pick("travel.adventure", 1)],
          without: ["a_dois"],
          ["so minha", "sozinha", "sozinho", "comigo mesma", "comigo mesmo", "=solo", "by myself", "on my own"]),
        S([.love], [Pick("love.couple", 2, "a_dois"), Pick("love.couple", 2), Pick("travel.beach", 1), Pick("travel.abroad", 1)],
          also: ["camera"],
          ["viajar", "viagem", "viagens", "lua de mel", "travel", "trip", "honeymoon"]),
        S([.travel], [Pick("travel.adventure", 3), Pick("travel.mountains", 2), Pick("leisure.outdoors", 1, "acampar"),
                      Pick("health_body.movement", 1, "caminhada")], without: ["aurora"],
          ["trilha", "trilhas", "trekking", "cachoeira", "cachoeiras", "ecoturismo", "natureza", "chapada", "jalapao", "patagonia",
           "hiking", "hike", "waterfall", "nature"]),
        S([.travel, .leisure, .family], [Pick("leisure.outdoors", 3, "acampar"), Pick("travel.mountains", 1), Pick("leisure.outdoors", 1)],
          ["acampar", "acampamento", "camping", "go camping"]),
        S([.travel, .leisure], [Pick("travel.beach", 2, "cruzeiro"), Pick("travel.beach", 3), Pick("travel.abroad", 1)],
          also: ["a_dois", "camera"],
          ["cruzeiro", "viajar de navio", "cruise"]),
        S([.travel, .leisure, .healthAndBody], [Pick("travel.beach", 1, "surfe"), Pick("travel.beach", 3), Pick("travel.adventure", 0)],
          ["surfar", "surfe", "surf", "surfing"]),
        S([.leisure, .healthAndBody, .personalGrowth],
          [Pick("leisure.outdoors", 3), Pick("travel.mountains", 1), Pick("health_body.movement", 1, "caminhada"),
           Pick("spirituality.nature", 0)], also: ["acampar", "bicicleta"],
          ["natureza", "ar livre", "trilha", "trilhas", "cachoeira", "cachoeiras", "piquenique", "nature", "outdoors", "hiking",
           "hike", "picnic"]),
    ]

    // MARK: Cozinha, estudos e profissões

    private static let courses: [Subject] = [
        // Antes de tudo: "abrir uma confeitaria" é o negócio dela.
        S([.career, .finances], [Pick("leisure.cooking", 3), Pick("finances.business", 2, "restaurante"), Pick("health_body.food", 1),
                                 Pick("career.workspace", 0)],
          ["confeitaria", "restaurante", "cafeteria", "padaria", "hamburgueria", "lanchonete", "food truck", "marmitas", "marmitaria",
           "vender bolo", "vender bolos", "vender doces", "vender comida", "bakery", "restaurant", "coffee shop"]),
        S([.career, .finances], [Pick("self_care.hair", 3, "cabelo"), Pick("self_care.hair", 2, "unhas"), Pick("self_care.style", 1, "maquiagem"),
                                 Pick("self_care.skincare", 1), Pick("finances.business", 0)],
          ["salao", "salao de beleza", "barbearia", "esmalteria", "studio de beleza", "hair salon", "nail salon", "barbershop"]),
        S([.career, .finances], [Pick("self_care.style", 3, "moda"), Pick("self_care.style", 1, "acessorios"), Pick("self_care.style", 1, "bolsa"),
                                 Pick("career.workspace", 1), Pick("finances.business", 0)],
          ["loja de roupa", "loja de roupas", "marca de roupa", "marca de roupas", "brecho", "clothing store", "clothing brand"]),
        S([.career], [Pick("career.office", 2), Pick("travel.abroad", 2), Pick("career.workspace", 1)],
          ["trabalhar fora", "trabalhar no exterior", "emprego fora", "emprego no exterior", "carreira internacional", "work abroad"]),
        // Antes do guarda-roupa: "costurar minhas roupas" é costura.
        S(hobby, [Pick("leisure.creativity", 3, "costura"), Pick("leisure.creativity", 2, "croche"), Pick("self_care.style", 1, "moda"),
                  Pick("leisure.creativity", 0, "ceramica")],
          ["costurar", "costura", "costureira", "bordar", "bordado", "sew", "sewing", "embroidery"]),
        // Antes dos idiomas: "culinária japonesa" é cozinha.
        S([.leisure, .healthAndBody, .home, .personalGrowth, .family, .studies],
          [Pick("leisure.cooking", 3), Pick("health_body.food", 1), Pick("family.gathering", 1)],
          ["cozinhar", "cozinhando", "confeitaria", "culinaria", "gastronomia", "fazer bolo", "fazer pao", "fazer massa", "cook",
           "cooking", "baking", "bake"]),
        S(learning, [Pick("studies.languages", 3), Pick("studies.reading", 1)],
          ["idioma", "ingles", "espanhol", "frances", "italiano", "alemao", "japones", "mandarim", "coreano", "libras",
           "fluente", "lingua", "language", "english", "spanish", "french", "italian", "german", "japanese", "korean",
           "fluent", "toefl", "ielts"]),
        S(learning, [Pick("studies.course", 3, "medicina"), Pick("studies.exams", 1), Pick("studies.reading", 1)],
          ["medicina", "=medica", "=medico", "residencia medica", "enfermagem", "enfermeira", "enfermeiro", "veterinaria",
           "odontologia", "dentista", "fisioterapia", "fisioterapeuta", "biomedicina", "med school", "medical school", "doctor",
           "nurse", "nursing", "veterinarian"]),
        S(learning, [Pick("studies.exams", 3), Pick("studies.exams", 2, "direito"), Pick("studies.reading", 1)],
          ["oab", "concurso", "juiza", "=juiz", "promotora", "promotor", "delegada", "delegado", "magistratura", "advogada",
           "advogado", "faculdade de direito", "estudar direito", "cursar direito", "bar exam", "law school", "lawyer"]),
        S(learning, [Pick("studies.exams", 3), Pick("studies.reading", 1)],
          ["enem", "vestibular", "prova", "aprovacao", "aprovada", "aprovado", "passar em", "residencia", "certificacao",
           "entrance exam", "exam", "test prep"]),
        S([.career, .studies], [Pick("studies.course", 3, "aula"), Pick("studies.reading", 1), Pick("career.office", 1)],
          ["professora", "professor", "dar aula", "dar aulas", "lecionar", "teacher", "teaching"]),
    ]

    // MARK: Casa, carro e bichos

    private static let home: [Subject] = [
        S([.home, .finances], [Pick("home.decor", 3), Pick("home.own_home", 1), Pick("home.order", 0)],
          ["sofa", "moveis", "couch", "furniture"]),
        // Fora de Carreira ("dirigir uma equipe") e de Viagens ("viagem de carro").
        S(all(except: [.travel, .career]), [Pick("finances.car", 3, "moto"), Pick("finances.freedom", 1), Pick("travel.mountains", 0)],
          also: ["carro"],
          ["moto", "motocicleta", "carteira a", "motorcycle", "motorbike"]),
        S(all(except: [.travel, .career]), [Pick("finances.car", 3, "carro"), Pick("travel.mountains", 0), Pick("finances.freedom", 0)],
          ["carro", "motorista", "cnh", "dirigir", "autoescola", "auto escola", "car", "driver license", "drivers license",
           "driver s license", "learn to drive"]),
        S([.home, .finances], [Pick("home.renovation", 3, "cozinha"), Pick("home.renovation", 1), Pick("home.decor", 1),
                               Pick("home.own_home", 0)],
          ["=cozinha", "geladeira", "fogao", "eletrodomestico", "eletrodomesticos", "kitchen", "fridge", "stove"]),
        S([.home, .finances], [Pick("home.own_home", 3), Pick("home.renovation", 2), Pick("home.decor", 1)],
          ["construir minha casa", "construir a casa", "construir a minha casa", "construir uma casa", "construir casa", "obra da casa",
           "build my house", "build a house"]),
        S([.home], [Pick("home.garden", 3, "plantas"), Pick("home.garden", 2), Pick("home.decor", 0), Pick("home.own_home", 0)],
          ["horta", "tempero", "temperos", "planta", "plantas", "vasos", "suculentas", "samambaia", "orquidea", "varanda",
           "plants", "herbs", "vegetable garden", "balcony"]),
        S([.home, .leisure], [Pick("home.garden", 3), Pick("home.garden", 2, "plantas"), Pick("home.decor", 0), Pick("home.own_home", 0)],
          ["jardim", "jardinagem", "quintal", "garden", "gardening", "backyard"]),
        S([.home, .family], [Pick("family.baby", 2), Pick("home.decor", 2), Pick("home.order", 0)],
          ["quarto do bebe", "quarto da bebe", "quarto de bebe", "quarto da minha filha", "quarto do meu filho", "nursery"]),
        S([.home], [Pick("home.decor", 2, "quarto"), Pick("home.decor", 2), Pick("home.order", 1), Pick("home.own_home", 0)],
          ["quarto", "bedroom"]),
        S([.home, .finances], [Pick("home.own_home", 2), Pick("travel.beach", 2), Pick("home.decor", 1)],
          ["casa na praia", "casa de praia", "morar na praia", "morar perto do mar", "apartamento na praia", "beach house",
           "live by the beach"]),
        S([.home, .finances], [Pick("home.own_home", 2), Pick("home.garden", 2), Pick("home.garden", 1, "plantas"), Pick("leisure.outdoors", 1),
                               Pick("travel.mountains", 1)],
          ["sitio", "chacara", "fazenda", "rancho", "casa no campo", "casa de campo", "farm", "countryside"]),
    ]

    // MARK: Família, amor e amigos

    private static let family: [Subject] = [
        S([.family, .home, .leisure, .personalGrowth], [Pick("family.dogs", 3), Pick("home.decor", 0), Pick("leisure.outdoors", 0)],
          ["cachorro", "cachorra", "cachorrinho", "cao", "dog", "puppy"]),
        S([.family, .home, .leisure, .personalGrowth], [Pick("family.cats", 3), Pick("home.decor", 0), Pick("home.own_home", 0)],
          ["gato", "gata", "gatinho", "gatinha", "cat", "kitten"]),
        S([.family, .home, .leisure, .personalGrowth], [Pick("family.dogs", 2), Pick("family.cats", 2), Pick("home.decor", 0)],
          ["filhote", "pet", "bichinho", "bicho de estimacao", "animal de estimacao"]),
        S([.family, .leisure, .personalGrowth], [Pick("leisure.fun", 3, "festa"), Pick("family.friends", 1), Pick("family.gathering", 1)],
          ["festa", "aniversario", "15 anos", "birthday", "party"]),
        S([.family, .love], [Pick("family.children", 3), Pick("family.play", 2), Pick("family.baby", 1)],
          ["adotar uma crianca", "adotar um filho", "adotar uma filha", "adocao", "adopt a child", "adoption"]),
        S([.family, .love, .healthAndBody], [Pick("family.baby", 3), Pick("family.children", 1), Pick("family.play", 1)],
          ["engravidar", "gravidez", "gravida", "gestacao", "bebe", "ter um filho", "ter uma filha", "ter filhos", "ser mae",
           "gemeos", "maternidade", "tentante", "fertilizacao", "baby", "pregnan", "newborn", "twins", "become a mom",
           "have a child"]),
        // Amigos passaram para Família e amigos; a meta guardada em Lazer continua com as fotos deles.
        S([.leisure, .personalGrowth, .love, .healthAndBody], [Pick("family.friends", 3), Pick("leisure.fun", 1)],
          ["amigos", "amigas", "amizade", "amizades", "friends", "friendship"]),
        S([.family], [Pick("family.play", 3), Pick("family.children", 2), Pick("family.gathering", 0), Pick("family.baby", 0)],
          ["meus filhos", "minhas filhas", "meu filho", "minha filha", "mae mais presente", "mae melhor", "pai mais presente",
           "my kids", "my children", "my son", "my daughter"]),
        S([.family], [Pick("family.care", 3), Pick("family.gathering", 2), Pick("spirituality.gratitude", 0)],
          ["meus pais", "minha mae", "meu pai", "meus avos", "minha avo", "meu avo", "my parents", "my mom", "my mother", "my dad",
           "my father", "grandparents", "my grandma", "my grandpa"]),
        // Quem superou um término não quer casal nem casamento no mural.
        S([.love], [Pick("self_care.selflove", 3), Pick("personal_growth.confidence", 2), Pick("self_care.ritual", 0), Pick("spirituality.calm", 0)],
          ["superar", "termino", "divorcio", "separacao", "meu ex", "seguir em frente", "get over", "breakup", "break up", "divorce",
           "move on", "heal my heart"]),
        S([.love], [Pick("love.couple", 3), Pick("love.romance", 2), Pick("love.couple", 1, "a_dois"), Pick("travel.beach", 0)],
          ["a dois", "jantar romantico", "jantares romanticos", "namorado", "namorada", "marido", "esposa", "date night", "husband",
           "wife", "boyfriend", "girlfriend", "melhorar meu casamento", "salvar meu casamento", "fortalecer meu casamento", "cuidar do meu casamento",
           "casamento feliz", "improve my marriage", "save my marriage", "happy marriage"]),
    ]

    // MARK: Corpo e esporte

    private static let sports: [Subject] = [
        S(body, [Pick("health_body.movement", 3, "corrida"), Pick("health_body.energy", 1), Pick("health_body.gym", 1),
                 Pick("health_body.movement", 0, "caminhada")],
          ["corrida", "=correr", "maratona", "5 km", "10 km", "21 km", "5k", "10k", "running", "=run", "marathon"]),
        S(body, [Pick("health_body.movement", 3, "natacao"), Pick("health_body.energy", 1), Pick("health_body.gym", 1),
                 Pick("health_body.movement", 0, "corrida")],
          ["natacao", "nadar", "swim", "swimming"]),
        S(body, [Pick("health_body.movement", 3, "bicicleta"), Pick("leisure.outdoors", 1), Pick("health_body.energy", 1),
                 Pick("health_body.movement", 0, "caminhada"), Pick("spirituality.nature", 0)],
          ["pedalar", "bicicleta", "bike", "ciclismo", "bicycle", "cycling"]),
        S(body, [Pick("health_body.movement", 3, "tenis"), Pick("health_body.energy", 1), Pick("health_body.gym", 1),
                 Pick("health_body.movement", 0, "corrida")],
          ["tenis", "beach tennis", "padel", "tennis"]),
        S(body, [Pick("health_body.movement", 3, "futebol"), Pick("health_body.energy", 1), Pick("health_body.gym", 1),
                 Pick("health_body.movement", 0, "corrida")],
          ["futebol", "jogar bola", "futsal", "soccer", "football"]),
        S(body, [Pick("health_body.movement", 3, "volei"), Pick("health_body.energy", 1), Pick("health_body.gym", 1),
                 Pick("health_body.movement", 0, "corrida")],
          ["volei", "voleibol", "futevolei", "volleyball"]),
        S(body, [Pick("health_body.movement", 3, "basquete"), Pick("health_body.energy", 1), Pick("health_body.gym", 1),
                 Pick("health_body.movement", 0, "corrida")],
          ["basquete", "basketball"]),
        S(body, [Pick("health_body.gym", 3, "luta"), Pick("health_body.gym", 2), Pick("health_body.energy", 1),
                 Pick("health_body.movement", 0, "corrida")],
          ["boxe", "muay thai", "jiu jitsu", "judo", "karate", "kickboxing", "capoeira", "artes marciais", "aula de luta",
           "aulas de luta", "boxing", "martial arts"]),
        S(body, [Pick("health_body.movement", 3, "caminhada"), Pick("health_body.movement", 1, "corrida"), Pick("leisure.outdoors", 1),
                 Pick("spirituality.nature", 0)],
          ["caminhar", "caminhada", "caminhadas", "mil passos", "walk", "walking"]),
        S([.healthAndBody, .personalGrowth, .leisure],
          [Pick("spirituality.yoga", 3), Pick("spirituality.meditation", 1), Pick("health_body.rest", 1)],
          ["yoga", "ioga", "pilates", "alongamento", "flexibilidade", "stretch"]),
        S([.leisure, .healthAndBody, .personalGrowth, .studies, .love],
          [Pick("leisure.dance", 3), Pick("leisure.music", 0), Pick("career.stage", 0)],
          ["dancar", "danca", "bale", "ballet", "zumba", "samba", "salsa", "dance", "dancing"]),
        S([.healthAndBody, .personalGrowth, .leisure],
          [Pick("health_body.gym", 3), Pick("health_body.movement", 1, "corrida"), Pick("health_body.food", 1)], also: ["luta"],
          ["academia", "musculacao", "treinar", "treino", "malhar", "crossfit", "ganhar massa", "massa muscular", "hipertrofia",
           "personal trainer", "gym", "workout", "lift weights", "muscle", "strength"]),
        S([.healthAndBody, .personalGrowth],
          [Pick("health_body.energy", 1, "agua"), Pick("health_body.energy", 3), Pick("health_body.movement", 1, "caminhada"),
           Pick("health_body.movement", 1, "corrida"), Pick("spirituality.calm", 1)],
          ["parar de fumar", "largar o cigarro", "cigarro", "parar de beber", "beber menos", "alcool", "quit smoking", "stop smoking",
           "quit drinking", "drink less"]),
        S([.healthAndBody], [Pick("health_body.energy", 1, "agua"), Pick("health_body.energy", 3), Pick("health_body.movement", 1, "corrida"),
                             Pick("health_body.food", 1), Pick("health_body.movement", 1, "caminhada")],
          ["energia", "disposicao", "energy"]),
        S([.healthAndBody, .personalGrowth, .selfCare],
          [Pick("health_body.rest", 3), Pick("health_body.rest", 1, "quarto"), Pick("self_care.ritual", 1), Pick("spirituality.calm", 1)],
          ["dormir", "sono", "insonia", "sleep", "insomnia"]),
        S([.healthAndBody], [Pick("health_body.energy", 3, "agua"), Pick("health_body.food", 1), Pick("leisure.cooking", 0)],
          ["agua", "hidratar", "water", "hydrat"]),
        S([.healthAndBody], [Pick("health_body.food", 3), Pick("leisure.cooking", 2), Pick("health_body.energy", 1, "agua")],
          ["comer bem", "comer melhor", "comer saudavel", "comida saudavel", "alimentacao", "me alimentar", "dieta", "nutricao",
           "nutricionista", "eat healthy", "eat healthier", "eat better", "eat well", "healthy food", "healthy eating", "diet"]),
        S([.healthAndBody, .selfCare], [Pick("self_care.skincare", 3, "dentes"), Pick("self_care.skincare", 2), Pick("self_care.ritual", 0)],
          ["dente", "dentes", "sorriso", "aparelho nos dentes", "teeth", "smile", "braces"]),
        S([.healthAndBody], [Pick("health_body.energy", 2, "medicina"), Pick("health_body.energy", 1), Pick("health_body.food", 1),
                             Pick("health_body.movement", 1, "caminhada")], also: ["agua"],
          ["check up", "checkup", "consulta", "consultas", "exames", "=medico", "=medica", "=medicos", "doctor", "medical exams"]),
    ]

    // MARK: Autocuidado e beleza (decisão 56)

    /// As mesmas palavras valem para quem guardou a meta em Saúde, Amor ou Lazer.
    private static let care: [Subject] = [
        S(beautyWork, [Pick("self_care.skincare", 3), Pick("self_care.ritual", 1), Pick("self_care.selflove", 0)],
          ["pele", "skincare", "skin care", "protetor solar", "skin", "sunscreen", "estetica", "esteticista"]),
        S(beautyWork, [Pick("self_care.hair", 3, "cabelo"), Pick("self_care.ritual", 1), Pick("self_care.skincare", 0)],
          ["cabelo", "cabelos", "cachos", "capilar", "cabeleireira", "cabeleireiro", "hair", "curls", "hairdresser"]),
        S(beautyWork, [Pick("self_care.hair", 3, "unhas"), Pick("self_care.skincare", 1), Pick("self_care.ritual", 1)],
          ["unha", "unhas", "manicure", "nail", "nails"]),
        S(beautyWork, [Pick("self_care.style", 3, "maquiagem"), Pick("self_care.skincare", 1), Pick("self_care.ritual", 0),
                       Pick("self_care.hair", 0, "cabelo")], also: ["perfume"],
          ["maquia", "automaquiagem", "makeup"]),
        S(beauty, [Pick("self_care.style", 1, "perfume"), Pick("self_care.style", 2, "moda"), Pick("self_care.style", 1, "maquiagem"),
                   Pick("self_care.style", 0, "acessorios"), Pick("self_care.ritual", 0)],
          ["perfume", "perfumes", "fragrance"]),
        S(beauty, [Pick("self_care.style", 3, "moda"), Pick("self_care.style", 1, "acessorios"), Pick("self_care.style", 1, "bolsa"),
                   Pick("self_care.style", 0, "maquiagem"), Pick("self_care.hair", 0, "cabelo")],
          also: ["perfume"],
          ["guarda roupa", "meu estilo", "roupas", "me vestir", "wardrobe", "my style", "clothes"]),
        S(beauty, [Pick("self_care.ritual", 3), Pick("self_care.skincare", 1)],
          ["=spa", "massagem", "banho de banheira", "massage", "bubble bath"]),
        S(beauty, [Pick("self_care.selflove", 3), Pick("self_care.ritual", 1), Pick("personal_growth.confidence", 1)],
          ["amor proprio", "autoestima", "me amar", "me aceitar", "me valorizar", "self love", "self esteem", "love myself",
           "accept myself"]),
        S(beauty, [Pick("self_care.ritual", 2), Pick("self_care.selflove", 2), Pick("self_care.skincare", 1), Pick("self_care.hair", 1)],
          ["autocuidado", "beleza", "cuidar de mim", "cuidar mais de mim", "me cuidar", "tempo para mim", "tempo so meu",
           "self care", "selfcare", "beauty", "take care of myself", "time for myself", "me time"]),
    ]

    // MARK: Lazer e hobbies

    private static let hobbies: [Subject] = [
        S([.leisure, .personalGrowth, .love], [Pick("leisure.fun", 3, "show"), Pick("leisure.fun", 1, "festa"), Pick("family.friends", 1)],
          ["show", "festival", "concerto", "concert", "concerts"]),
        S([.leisure, .personalGrowth, .love, .family], [Pick("leisure.fun", 3, "cinema"), Pick("family.friends", 1), Pick("leisure.fun", 0, "festa")],
          ["cinema", "filme", "filmes", "movie", "movies"]),
        S(hobby, [Pick("leisure.creativity", 3, "pintura"), Pick("leisure.creativity", 0, "ceramica"), Pick("leisure.creativity", 0, "croche")],
          ["pintar", "pintura", "aquarela", "desenhar", "desenho", "paint", "painting", "draw", "drawing", "watercolor"]),
        S(hobby, [Pick("leisure.creativity", 3, "ceramica"), Pick("leisure.creativity", 0, "pintura"), Pick("leisure.creativity", 0, "croche")],
          ["ceramica", "argila", "olaria", "pottery", "ceramics"]),
        S(hobby, [Pick("leisure.creativity", 3, "croche"), Pick("leisure.creativity", 2, "costura"), Pick("leisure.creativity", 0, "ceramica"),
                  Pick("leisure.creativity", 0, "pintura")],
          ["croche", "trico", "tricotar", "crochet", "knit", "knitting"]),
        S(hobby, [Pick("personal_growth.skills", 3, "xadrez"), Pick("personal_growth.discipline", 1), Pick("studies.reading", 1)],
          ["xadrez", "chess"]),
        S(hobby, [Pick("leisure.photography", 3, "camera"), Pick("leisure.outdoors", 1), Pick("travel.mountains", 1), Pick("travel.abroad", 0)],
          ["fotografar", "fotografia", "fotografa", "fotografo", "camera", "photography", "photographer"]),
        S(hobby, [Pick("leisure.music", 3, "violao"), Pick("leisure.music", 1), Pick("leisure.music", 0, "piano"),
                  Pick("leisure.music", 0, "violino"), Pick("career.stage", 0, "show")],
          ["violao", "guitarra", "ukulele", "cavaquinho", "guitar"]),
        S(hobby, [Pick("leisure.music", 3, "piano"), Pick("leisure.music", 1), Pick("leisure.music", 0, "violino"),
                  Pick("leisure.music", 0, "violao"), Pick("career.stage", 0, "show")],
          ["piano", "teclado", "keyboard"]),
        S(hobby, [Pick("leisure.music", 3, "violino"), Pick("leisure.music", 1), Pick("leisure.music", 0, "piano"),
                  Pick("leisure.music", 0, "violao"), Pick("career.stage", 0, "show")],
          ["violino", "violoncelo", "violin", "cello"]),
        S(hobby, [Pick("leisure.music", 2, "show"), Pick("leisure.music", 1), Pick("leisure.music", 1, "violao"), Pick("leisure.music", 1, "piano"),
                  Pick("leisure.music", 0, "violino")],
          ["cantar", "cantora", "cantor", "aula de canto", "aulas de canto", "tocar bateria", "tocar um instrumento",
           "aprender um instrumento", "singing", "=sing", "singer", "play the", "play an instrument"]),
    ]

    // MARK: Trabalho e ideias

    private static let work: [Subject] = [
        S([.career, .studies, .personalGrowth, .finances],
          [Pick("career.tech", 3), Pick("career.workspace", 1), Pick("career.office", 1)],
          ["programar", "programacao", "programador", "programadora", "desenvolvedor", "desenvolvedora", "software",
           "tecnologia", "ciencia de dados", "inteligencia artificial", "code", "coding", "programming", "developer", "tech",
           "data science"]),
        S([.career, .personalGrowth, .leisure],
          [Pick("career.stage", 3, "palco"), Pick("career.office", 1), Pick("personal_growth.confidence", 1)],
          ["em publico", "oratoria", "palestra", "palestrante", "palco", "apresentacoes", "apresentar melhor", "public speaking",
           "speaker", "keynote"]),
        S([.career, .finances, .personalGrowth],
          [Pick("leisure.photography", 2, "camera"), Pick("finances.purchases", 2, "celular"), Pick("career.workspace", 2, "notebook"),
           Pick("career.workspace", 1)],
          ["instagram", "youtube", "tiktok", "podcast", "influenciadora", "influencer", "criar conteudo", "criadora de conteudo",
           "content creator"]),
        S([.personalGrowth, .career, .leisure, .studies],
          [Pick("personal_growth.discipline", 3, "escrita"), Pick("career.workspace", 2), Pick("studies.reading", 1)], also: ["notebook"],
          ["escrever um livro", "escrever meu livro", "publicar um livro", "publicar meu livro", "escritora", "escritor",
           "write a book", "write my book", "writer"]),
        S([.personalGrowth, .spirituality], [Pick("personal_growth.discipline", 3, "escrita"), Pick("personal_growth.discipline", 1),
                                             Pick("spirituality.calm", 1), Pick("spirituality.gratitude", 0)],
          ["diario", "journaling", "journal"]),
        S([.personalGrowth, .love], [Pick("personal_growth.confidence", 3), Pick("self_care.selflove", 1), Pick("personal_growth.discipline", 0)],
          ["dizer nao", "timidez", "vergonha", "say no", "shyness"]),
    ]

    // MARK: Espírito e calma

    private static let spirit: [Subject] = [
        S([.healthAndBody, .personalGrowth],
          [Pick("spirituality.meditation", 3), Pick("spirituality.calm", 1), Pick("spirituality.yoga", 1)],
          ["meditar", "meditacao", "mindfulness", "meditate", "meditation"]),
        S([.healthAndBody, .personalGrowth, .love, .selfCare],
          [Pick("spirituality.calm", 3), Pick("spirituality.meditation", 1), Pick("spirituality.nature", 1)],
          ["ansiedade", "calma", "terapia", "emocoes", "emocional", "saude mental", "estresse", "paciencia", "paciente", "raiva",
           "anxiety", "therapy", "emotions", "mental health", "stress", "patience", "patient", "anger"]),
        S(all(except: [.travel, .finances]), [Pick("spirituality.purpose", 3), Pick("spirituality.gratitude", 1)],
          ["voluntariado", "voluntario", "voluntaria", "trabalho voluntario", "ong", "volunteer", "volunteering", "charity"]),
        // "fe" só vale como palavra inteira; na receita, que compara pelo começo, ela pegaria "feliz" e "férias".
        S([.spirituality], [Pick("spirituality.faith", 3), Pick("spirituality.gratitude", 1)],
          ["fe", "faith", "deus", "jesus", "orar", "rezar", "oracao", "igreja", "biblia", "god", "pray", "church", "bible"]),
    ]

    // MARK: Finanças e conquistas

    /// Guardar dinheiro para uma coisa: o mural é da coisa. As de guardar, investir e quitar vêm no fim.
    private static let money: [Subject] = [
        S([.finances], [Pick("love.wedding", 3), Pick("love.couple", 1), Pick("love.romance", 1), Pick("leisure.fun", 0, "festa")],
          ["casamento", "casar", "noivar", "wedding", "get married"]),
        S([.finances], [Pick("home.own_home", 3), Pick("home.decor", 2), Pick("finances.savings", 1, "contas")], also: ["quarto"],
          ["=casa", "=casas", "apartamento", "apto", "imovel", "terreno", "aluguel", "house", "apartment", "down payment",
           "first home", "own home"]),
        S([.finances], [Pick("finances.purchases", 3, "celular"), Pick("finances.purchases", 2, "notebook"), Pick("career.workspace", 0),
                        Pick("career.tech", 0)],
          ["celular", "iphone", "smartphone", "phone"]),
        S([.finances], [Pick("finances.purchases", 3, "notebook"), Pick("career.workspace", 1), Pick("career.tech", 0), Pick("career.office", 0)],
          ["notebook", "computador", "laptop", "computer", "tablet", "=ipad"]),
        // "uma bolsa", e não "bolsa": "investir na bolsa" é outra coisa.
        S([.finances], [Pick("finances.purchases", 3, "bolsa"), Pick("self_care.style", 2, "moda"), Pick("self_care.style", 1, "acessorios"),
                        Pick("self_care.style", 0, "perfume"), Pick("self_care.style", 0, "maquiagem")],
          ["uma bolsa", "bolsa nova", "bolsa de grife", "handbag", "designer bag", "new bag"]),
        S([.finances], [Pick("finances.purchases", 3, "acessorios"), Pick("self_care.style", 2, "moda"), Pick("finances.purchases", 1, "bolsa"),
                        Pick("self_care.style", 0, "perfume"), Pick("self_care.style", 0, "maquiagem")],
          ["relogio", "joia", "joias", "a watch", "new watch", "jewelry"]),
        S([.finances], [Pick("finances.purchases", 3, "calcado"), Pick("self_care.style", 2, "moda"), Pick("finances.purchases", 1, "acessorios"),
                        Pick("finances.purchases", 1, "bolsa"), Pick("health_body.movement", 0, "corrida")],
          ["tenis", "sapato", "sapatos", "sandalia", "sneakers", "new shoes"]),
        S([.finances], [Pick("finances.purchases", 3, "moda"), Pick("finances.purchases", 1, "bolsa"), Pick("finances.purchases", 1, "acessorios"),
                        Pick("self_care.style", 0, "perfume"), Pick("self_care.style", 0, "maquiagem")],
          ["roupa nova", "roupas novas", "guarda roupa", "new clothes", "wardrobe"]),
        S([.finances], [Pick("finances.purchases", 3, "bicicleta"), Pick("finances.freedom", 1), Pick("health_body.movement", 0, "caminhada"),
                        Pick("travel.mountains", 0)],
          ["bicicleta", "bike", "bicycle"]),
        S([.finances], [Pick("leisure.photography", 3, "camera"), Pick("travel.abroad", 1), Pick("travel.mountains", 0)], ["camera"]),
        S([.finances], [Pick("family.baby", 3), Pick("family.children", 1)],
          ["enxoval", "bebe", "ter um filho", "ter uma filha", "baby"]),
        S([.finances], [Pick("leisure.fun", 3, "festa"), Pick("family.friends", 1), Pick("family.gathering", 1)],
          ["festa", "aniversario", "15 anos", "birthday", "party"]),
        S([.finances], [Pick("leisure.fun", 3, "show"), Pick("leisure.fun", 1, "festa"), Pick("family.friends", 1)],
          ["show", "festival", "ingresso", "ingressos", "concert"]),
        S([.finances], [Pick("travel.abroad", 2), Pick("travel.cities", 1), Pick("travel.beach", 1), Pick("travel.adventure", 1)],
          ["viajar", "viagem", "intercambio", "travel", "trip", "vacation"]),
        S([.finances], [Pick("studies.course", 3), Pick("studies.reading", 1)],
          ["faculdade", "estudos", "curso", "pos graduacao", "college", "tuition", "student loan"]),
        S([.finances], [Pick("finances.business", 3), Pick("career.workspace", 1), Pick("career.office", 1)],
          ["negocio", "empresa", "loja", "empreender", "startup", "cnpj", "minha marca", "business", "company", "startup"]),
        S([.finances], [Pick("finances.freedom", 3), Pick("finances.investing", 1, "grafico"), Pick("finances.investing", 1),
                        Pick("finances.savings", 0, "contas"), Pick("leisure.outdoors", 0)],
          ["viver de renda", "aposentar", "aposentadoria", "independencia financeira", "liberdade financeira", "renda passiva",
           "retire", "retirement", "financial freedom", "financial independence", "passive income"]),
        S([.finances], [Pick("finances.investing", 3, "grafico"), Pick("finances.investing", 2), Pick("finances.savings", 1, "contas"),
                        Pick("finances.freedom", 0), Pick("career.office", 0)],
          ["investir", "investimento", "investimentos", "investidora", "invest", "investing", "investment"]),
        S([.finances], [Pick("finances.savings", 2, "contas"), Pick("finances.freedom", 2), Pick("finances.investing", 0),
                        Pick("personal_growth.discipline", 0)],
          ["divida", "dividas", "sair do vermelho", "limpar meu nome", "limpar o nome", "nome sujo", "emprestimo", "debt",
           "pay off"]),
        S([.finances], [Pick("finances.business", 3), Pick("finances.savings", 1, "contas"), Pick("finances.investing", 1, "grafico"),
                        Pick("career.workspace", 0)],
          ["renda extra", "ganhar mais", "aumentar minha renda", "aumentar a renda", "segunda renda", "extra income",
           "make more money", "earn more"]),
        S([.finances], [Pick("finances.savings", 3, "contas"), Pick("finances.investing", 1, "grafico"), Pick("finances.investing", 1),
                        Pick("finances.freedom", 0), Pick("personal_growth.discipline", 0)],
          ["reserva", "juntar", "guardar", "economizar", "poupar", "poupanca", "orcamento", "planilha", "gasto", "gastos", "gastar",
           "minhas contas", "minhas financas", "organizar as financas", "dinheiro", "save", "savings", "saving", "emergency fund",
           "budget", "spending", "my finances", "money"]),
    ]
}
