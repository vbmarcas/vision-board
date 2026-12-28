import Foundation

/// Dados de demonstração das fotos das telas (rodada 3) e do modo demo do app.
/// As "fotos" são ids de gradientes desenhados no próprio app (nunca fotos baixadas).
/// Id de foto demo: `<gradiente>-<número>`, ex.: `sea-3`. O app desenha pelo prefixo.
public enum DemoContent {
    /// Dia fixo das fotos: quinta, 11/12/2026 (o mesmo dos esboços).
    public static let today = DayKey(year: 2026, month: 12, day: 11)!

    /// Os 12 gradientes dos esboços (docs/esbocos/gerador_esbocos.py).
    public static let gradientKeys = ["forest", "mist", "sand", "olive", "lake", "sea", "linen", "stone", "sage", "rose", "sky", "dawn"]

    /// Prefixo de gradiente de um id demo ("sea-3" → "sea"). `nil` se não for demo.
    public static func gradientKey(of photoID: String) -> String? {
        let key = photoID.split(separator: "-").first.map(String.init) ?? ""
        return gradientKeys.contains(key) ? key : nil
    }

    /// 4 fotos por subtema, com gradientes em rodízio estável.
    public static let subthemeCatalog: SubthemeCatalog = {
        var map: [String: [String]] = [:]
        for (i, sub) in ImageSubthemes.all.enumerated() {
            map[sub.id] = (0..<4).map { j in
                let key = gradientKeys[(i * 5 + j * 7) % gradientKeys.count]
                return "\(key)-\(i * 4 + j + 1)"
            }
        }
        return SubthemeCatalog(map)
    }()

    // MARK: - Ids fixos (para os testes e para abrir telas pelo argumento de abertura)

    public static let japanGoalID = UUID(uuidString: "00000000-0000-4000-8000-00000000A001")!
    public static let trainGoalID = UUID(uuidString: "00000000-0000-4000-8000-00000000A002")!
    public static let meditateGoalID = UUID(uuidString: "00000000-0000-4000-8000-00000000A003")!
    public static let runGoalID = UUID(uuidString: "00000000-0000-4000-8000-00000000A004")!
    public static let boardIDs = (1...4).map { UUID(uuidString: "00000000-0000-4000-8000-00000000B00\($0)")! }

    /// Os ids fixos das metas e murais de exemplo começam assim; um id de verdade (`UUID()`) nunca.
    public static func isExampleID(_ id: UUID) -> Bool {
        id.uuidString.hasPrefix("00000000-0000-4000-8000-0000000")
    }

    private static func t(_ pt: String, _ en: String, _ language: AILanguage) -> String { language == .ptBR ? pt : en }

    /// Estado de demonstração igual aos esboços: 3 metas, foco de dezembro em Finanças e 4 murais.
    public static func snapshot(language: AILanguage, onboardingDone: Bool = true) -> AppSnapshot {
        let d = today
        func day(_ y: Int, _ m: Int, _ dd: Int) -> DayKey { DayKey(year: y, month: m, day: dd)! }

        // Guardar 500 por mês: 7 meses marcados (3.500 de 9.000).
        let saved = (0..<7).map { day(2026, 5 + $0, 5) }
        let japan = Goal(
            id: japanGoalID, area: .finances,
            text: t("Viajar para o Japão, com a viagem já paga", "Travel to Japan, with the trip fully paid", language),
            priorityRank: 1, targetDate: day(2027, 10, 31),
            plan: ActionPlan(
                oneTimeActions: [
                    OneTimeAction(title: t("Tirar o passaporte", "Get a passport", language), date: day(2026, 12, 2), isDone: true),
                    OneTimeAction(title: t("Pesquisar passagens", "Research flights", language), date: day(2027, 5, 31)),
                    OneTimeAction(title: t("Montar o roteiro", "Plan the itinerary", language)),
                ],
                recurringActions: [
                    RecurringAction(title: t("Guardar R$ 500", "Save $500", language), frequency: .monthly,
                                    amountPerOccurrence: 500, targetTotal: 9000, completions: saved),
                ],
                milestones: [Milestone(title: t("Metade da viagem guardada", "Half the trip saved", language), date: day(2027, 4, 30))]
            ),
            nickname: t("Japão", "Japan", language)
        )
        // Treinar 3x por semana: 2 nesta semana (terça 9 e hoje, quinta 11).
        let train = Goal(
            id: trainGoalID, area: .healthAndBody,
            text: t("Treinar 3x por semana", "Work out 3 times a week", language),
            priorityRank: 2, targetDate: day(2027, 3, 11),
            plan: ActionPlan(recurringActions: [
                RecurringAction(title: t("Treinar 30 min", "Work out for 30 min", language), frequency: .weekly,
                                timesPerPeriod: 3, completions: [day(2026, 12, 9), day(2026, 12, 11)]),
            ]),
            nickname: t("Corpo", "Body", language)
        )
        // Meditar todo dia: 5 dias seguidos até ontem.
        let meditate = Goal(
            id: meditateGoalID, area: .spirituality,
            text: t("Meditar 10 min por dia", "Meditate 10 min a day", language),
            priorityRank: 3, targetDate: day(2027, 3, 11),
            plan: ActionPlan(recurringActions: [
                RecurringAction(title: t("Meditar 10 min", "Meditate for 10 min", language), frequency: .daily,
                                completions: (1...5).map { d.adding(days: -$0) }),
            ]),
            nickname: t("Meditação", "Meditation", language)
        )
        let goals = [japan, train, meditate]

        let affirmation = t("Cada passo que eu dou me aproxima do Japão.", "Every step I take brings me closer to Japan.", language)
        func photos(_ keys: [String], _ areas: [LifeArea], _ n: Int) -> [PhotoRef] {
            keys.enumerated().map { PhotoRef(id: "\($0.element)-b\(n)\($0.offset)", area: areas[$0.offset % areas.count]) }
        }
        let boards = [
            Board(id: boardIDs[0], layout: .six,
                  photos: photos(["sea", "sand", "sage", "forest", "linen", "mist"], [.finances, .travel, .healthAndBody], 1),
                  goalIDs: [japanGoalID, trainGoalID], affirmation: affirmation, createdOn: d, isPinned: true,
                  title: t("Japão e corpo forte", "Japan and a strong body", language)),
            Board(id: boardIDs[1], layout: .four,
                  photos: photos(["olive", "rose", "sky", "stone"], [.spirituality, .healthAndBody], 2),
                  goalIDs: [meditateGoalID, trainGoalID],
                  affirmation: t("Eu encontro silêncio dentro de mim.", "I find stillness within me.", language),
                  createdOn: d.adding(days: -2), title: t("Paz e rotina", "Peace and routine", language)),
            Board(id: boardIDs[2], layout: .nine,
                  photos: photos(["lake", "dawn", "sage", "sand", "mist", "forest", "linen", "rose", "olive"],
                                 [.finances, .finances, .healthAndBody, .spirituality], 3),
                  goalIDs: [japanGoalID, trainGoalID, meditateGoalID],
                  affirmation: t("Eu realizo meus planos com calma e alegria.", "I fulfill my plans with calm and joy.", language),
                  createdOn: d.adding(days: -5), title: t("Dezembro", "December", language)),
            Board(id: boardIDs[3], layout: .six,
                  photos: photos(["sage", "forest", "olive", "sky", "dawn", "stone"], [.healthAndBody], 4),
                  goalIDs: [trainGoalID],
                  affirmation: t("Cada passo me deixa mais forte.", "Every step makes me stronger.", language),
                  createdOn: d, title: t("Correr 5 km", "Run 5 km", language)),
        ]

        var focus = FocusSchedule()
        focus.setFocus(.finances, for: d.monthKey)
        var log = DailyBoardLog()
        log.record(DailyPick(day: d, boardID: boardIDs[0], compositionKey: boards[0].compositionKey))
        let settings = AppSettings(aiConsent: true, installationID: UUID(uuidString: "00000000-0000-4000-8000-0000000000C1")!,
                                   onboardingDone: onboardingDone,
                                   notifications: NotificationSettings(times: [TimeOfDay(hour: 7, minute: 30)!]),
                                   lastKnownSubscription: .trial)
        return AppSnapshot(dreams: [], goals: goals, boards: boards, log: log, focus: focus, settings: settings,
                           lastGeneration: d.adding(days: -5))
    }

    // MARK: - Mural do dia de cada área (rodada 5b, fotos 30-mural-<área>)

    /// Uma meta de exemplo por área, para as fotos do mural do dia de cada área.
    public static func areaGoal(_ area: LifeArea, language: AILanguage) -> Goal {
        let texts: [LifeArea: (String, String)] = [
            .healthAndBody: ("Correr 5 km", "Run 5 km"),
            .finances: ("Guardar dinheiro todo mês", "Save money every month"),
            .career: ("Crescer no meu trabalho", "Grow in my work"),
            .love: ("Viver um amor leve", "Live a light-hearted love"),
            .selfCare: ("Cuidar mais de mim", "Take better care of myself"),
            .family: ("Ter mais tempo com a família", "Spend more time with my family"),
            .spirituality: ("Meditar todo dia", "Meditate every day"),
            .home: ("Deixar minha casa aconchegante", "Make my home cozy"),
            .travel: ("Conhecer o Japão", "Visit Japan"),
            .studies: ("Aprender inglês", "Learn English"),
            .personalGrowth: ("Ter mais disciplina", "Be more disciplined"),
            .leisure: ("Voltar a tocar violão", "Play the guitar again"),
        ]
        let text = texts[area] ?? ("", "")
        let index = LifeArea.allCases.firstIndex(of: area) ?? 0
        return Goal(id: UUID(uuidString: String(format: "00000000-0000-4000-8000-0000000AA%03d", index))!, area: area,
                    text: t(text.0, text.1, language), priorityRank: 1)
    }

    /// O mural do dia de uma área, pelo mesmo motor do app (plano B), com o catálogo dado.
    public static func areaBoard(_ area: LifeArea, language: AILanguage, catalog: SubthemeCatalog) -> Board? {
        let goal = areaGoal(area, language: language)
        return BoardsMapper.planB(goals: [goal], focus: area, quantity: 1, catalog: catalog, today: today,
                                  seed: StableHash.fnv1a(area.rawValue), language: language).first
    }

    // MARK: - Visualizações (áudio provisório: os arquivos ainda não existem)

    /// Catálogo de blocos de demonstração, em PT-BR e EN, para o Ouvir e o player.
    public static let blockCatalog: BlockCatalog = {
        let rows: [(String, BlockKind, String, DayMoment?, Int)] = [
            ("o1", .opening, "any", nil, 20), ("o2", .opening, "any", .morning, 40),
            ("b1", .breathing, "any", nil, 30), ("b2", .breathing, "any", nil, 75),
            ("r1", .relaxation, "any", nil, 60), ("r2", .relaxation, "any", nil, 120),
            ("s-any", .scene, "any", nil, 60), ("s-any2", .scene, "any", nil, 150),
            ("s-fin1", .scene, "area:finances", nil, 45), ("s-fin2", .scene, "area:finances", nil, 120),
            ("s-fin3", .scene, "area:finances", nil, 210),
            ("s-hb1", .scene, "area:health_body", nil, 45), ("s-hb2", .scene, "area:health_body", nil, 150),
            ("s-sp1", .scene, "area:spirituality", nil, 60), ("s-sp2", .scene, "area:spirituality", nil, 180),
            ("f1", .futureSelf, "any", nil, 90), ("f2", .futureSelf, "any", nil, 150),
            ("a1", .affirmations, "any", nil, 30), ("a2", .affirmations, "any", nil, 75), ("a3", .affirmations, "any", nil, 120),
            ("c1", .mentalContrast, "any", nil, 30), ("c2", .mentalContrast, "any", nil, 60), ("c3", .mentalContrast, "any", nil, 90),
            ("g1", .gratitude, "any", nil, 15), ("g2", .gratitude, "any", nil, 45),
            ("e1", .closing, "any", .morning, 15), ("e2", .closing, "any", nil, 25),
        ]
        var blocks: [AudioBlock] = []
        for lang in ["pt-BR", "en"] {
            for (id, kind, topic, moment, seconds) in rows {
                let t: BlockTopic = topic == "any" ? .any : .specific(VisualizationTopic(text: topic)!)
                blocks.append(AudioBlock(id: "\(lang)-\(id)", kind: kind, topic: t, moment: moment, language: lang,
                                         durationSeconds: seconds, fileID: "demo/\(lang)/\(id).m4a"))
            }
        }
        return BlockCatalog(blocks: blocks)
    }()

    /// Frase que aparece no player durante cada tipo de bloco. PROVISÓRIA (o Redator revisa).
    public static func caption(for kind: BlockKind) -> LocalizedText {
        switch kind {
        case .opening: LocalizedText(ptBR: "Chegue com calma. Este tempo é seu.", en: "Arrive gently. This time is yours.")
        case .breathing: LocalizedText(ptBR: "Respire fundo… e solte devagar.", en: "Breathe in deeply… and let it out slowly.")
        case .relaxation: LocalizedText(ptBR: "Deixe os ombros descansarem.", en: "Let your shoulders rest.")
        case .scene: LocalizedText(ptBR: "Veja a cena como se já estivesse acontecendo.", en: "See the scene as if it were already happening.")
        case .futureSelf: LocalizedText(ptBR: "Encontre quem você está se tornando.", en: "Meet who you are becoming.")
        case .affirmations: LocalizedText(ptBR: "Repita por dentro, no seu ritmo.", en: "Repeat it inside, at your own pace.")
        case .mentalContrast: LocalizedText(ptBR: "Agora imagine o que pode te atrapalhar… e o que você vai fazer quando acontecer.",
                                            en: "Now imagine what could get in your way… and what you'll do when it happens.")
        case .gratitude: LocalizedText(ptBR: "Agradeça por um passo dado hoje.", en: "Give thanks for one step you took today.")
        case .closing: LocalizedText(ptBR: "Volte devagar, levando esta imagem com você.", en: "Come back slowly, taking this image with you.")
        }
    }
}
