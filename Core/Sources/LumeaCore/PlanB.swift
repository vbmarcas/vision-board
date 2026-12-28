import Foundation

// Plano B: o que o app monta sozinho, sem IA (docs/IA_CONTRATO.md, "Plano B").
// Vale quando não há consentimento, não há servidor, ou a IA falha. A pessoa nunca fica travada.

/// Biblioteca fixa de afirmações. PROVISÓRIA: 5 por área; o Redator escreve as 30 de cada área.
/// Regras (decisões 26 e 29): 1ª pessoa, presente, sem promessa mágica, sem religião, sem gênero.
public enum AffirmationLibrary {
    public static let isProvisional = true

    public static func affirmations(for area: LifeArea) -> [LocalizedText] {
        table[area] ?? []
    }

    public static func affirmations(for area: LifeArea, language: AILanguage) -> [String] {
        affirmations(for: area).map(language.pick)
    }

    private static func t(_ pt: String, _ en: String) -> LocalizedText { LocalizedText(ptBR: pt, en: en) }

    private static let table: [LifeArea: [LocalizedText]] = [
        .healthAndBody: [
            t("Meu corpo fica mais forte a cada dia.", "My body grows stronger every day."),
            t("Eu escolho alimentos que me fazem bem.", "I choose food that nourishes me."),
            t("Eu me movimento com alegria.", "I move with joy."),
            t("Eu descanso quando meu corpo pede.", "I rest when my body asks for it."),
            t("Cada cuidado comigo conta.", "Every bit of self-care counts."),
        ],
        .finances: [
            t("Eu cuido do meu dinheiro com atenção e calma.", "I look after my money with care and calm."),
            t("Cada valor guardado me aproxima dos meus planos.", "Every amount I save brings my plans closer."),
            t("Eu faço escolhas conscientes com o que ganho.", "I make mindful choices with what I earn."),
            t("Eu mereço viver com tranquilidade financeira.", "I deserve to feel at ease with money."),
            t("Eu aprendo um pouco mais sobre dinheiro a cada mês.", "I learn a little more about money every month."),
        ],
        .career: [
            t("Eu faço meu trabalho com presença e cuidado.", "I do my work with presence and care."),
            t("Eu reconheço o valor do que eu entrego.", "I recognize the value of what I deliver."),
            t("Cada dia de estudo amplia meus caminhos.", "Every day of learning opens new paths for me."),
            t("Eu me comunico com clareza e confiança.", "I speak with clarity and confidence."),
            t("Eu dou um passo de cada vez na minha carreira.", "I take my career one step at a time."),
        ],
        .love: [
            t("Eu me trato com o mesmo carinho que ofereço a quem amo.", "I treat myself with the same kindness I offer the people I love."),
            t("Eu escolho relações que me fazem bem.", "I choose relationships that are good for me."),
            t("Meu coração tem espaço para receber amor.", "My heart has room to receive love."),
            t("Eu cultivo o amor nos pequenos gestos.", "I nurture love in small gestures."),
            t("Eu falo com sinceridade e afeto.", "I speak with honesty and warmth."),
        ],
        .selfCare: [
            t("Eu cuido de mim com carinho.", "I take care of myself with kindness."),
            t("Eu mereço um tempo só meu.", "I deserve time that is just mine."),
            t("Eu gosto de quem eu vejo no espelho.", "I like who I see in the mirror."),
            t("Meu jeito de me vestir fala de mim.", "The way I dress speaks of who I am."),
            t("Pequenos cuidados mudam o meu dia.", "Small acts of care change my day."),
        ],
        .family: [
            t("Eu estou presente nos momentos com a minha família.", "I am present in my moments with my family."),
            t("Minha casa tem espaço para conversa e riso.", "My home has room for talk and laughter."),
            t("Eu cuido de quem eu amo e também de mim.", "I care for the people I love, and for myself too."),
            t("Eu crio memórias boas com quem importa.", "I create good memories with the people who matter."),
            t("Eu escuto com paciência e falo com carinho.", "I listen with patience and speak with kindness."),
        ],
        .spirituality: [
            t("Eu encontro silêncio dentro de mim.", "I find stillness within me."),
            t("Eu agradeço pelo que já tenho.", "I am grateful for what I already have."),
            t("Eu me conecto com o que dá sentido à minha vida.", "I connect with what gives my life meaning."),
            t("Cada respiração me traz de volta ao presente.", "Each breath brings me back to the present."),
            t("Eu confio no meu caminho, um dia de cada vez.", "I trust my path, one day at a time."),
        ],
        .home: [
            t("Minha casa é um lugar de paz.", "My home is a place of peace."),
            t("Eu organizo meu espaço com calma.", "I organize my space calmly."),
            t("Eu cuido do lugar onde eu vivo.", "I take care of the place where I live."),
            t("Cada canto da minha casa tem a minha cara.", "Every corner of my home reflects who I am."),
            t("Eu dou passos firmes rumo à casa que eu quero.", "I take steady steps toward the home I want."),
        ],
        .travel: [
            t("Eu planejo minhas viagens com alegria.", "I plan my trips with joy."),
            t("Cada passo de hoje me aproxima do lugar que eu quero conhecer.", "Every step today brings me closer to the place I want to see."),
            t("Eu me abro para novas paisagens e culturas.", "I open myself to new places and cultures."),
            t("Eu guardo com carinho para a minha próxima viagem.", "I save with care for my next trip."),
            t("O mundo é grande e eu tenho curiosidade por ele.", "The world is wide, and I am curious about it."),
        ],
        .studies: [
            // As do Redator (afirmacoes.json, Estudos).
            t("Eu estudo com calma e constância.", "I study with calm and consistency."),
            t("Eu aprendo no meu ritmo.", "I learn at my own pace."),
            t("Cada passo de estudo conta.", "Every step of study counts."),
            t("Eu confio na minha capacidade de aprender.", "I trust my ability to learn."),
            t("Errar faz parte de aprender.", "Making mistakes is part of learning."),
        ],
        .personalGrowth: [
            t("Eu aprendo algo novo a cada dia.", "I learn something new every day."),
            t("Eu cumpro as promessas que faço a mim.", "I keep the promises I make to myself."),
            t("Eu respeito o meu ritmo e sigo em frente.", "I honor my pace and keep moving forward."),
            t("Eu confio na minha capacidade de mudar.", "I trust my ability to change."),
            t("Pequenos hábitos constroem quem eu sou.", "Small habits shape who I am."),
        ],
        .leisure: [
            t("Eu tenho tempo para o que me dá alegria.", "I make time for what brings me joy."),
            t("Eu me permito descansar e brincar.", "I allow myself to rest and play."),
            t("Eu celebro os bons momentos com amigos.", "I celebrate good moments with friends."),
            t("Eu deixo a criatividade fluir.", "I let my creativity flow."),
            t("O ar livre renova a minha energia.", "Being outdoors renews my energy."),
        ],
    ]
}

/// Plano por modelo de cada área. PROVISÓRIO até o Redator revisar.
public enum PlanTemplates {
    public static let isProvisional = true

    struct Template {
        var habits: [(LocalizedText, RecurrenceFrequency, Int)]
        var task: (LocalizedText, Int)
    }

    private static func t(_ pt: String, _ en: String) -> LocalizedText { LocalizedText(ptBR: pt, en: en) }

    static let table: [LifeArea: Template] = [
        .healthAndBody: Template(habits: [(t("Caminhar 30 minutos", "Walk for 30 minutes"), .weekly, 3),
                                          (t("Beber água ao acordar", "Drink water when you wake up"), .daily, 1)],
                                 task: (t("Marcar um check-up", "Book a check-up"), 14)),
        .finances: Template(habits: [(t("Anotar os gastos do dia", "Write down today's spending"), .daily, 1),
                                     (t("Guardar uma parte do que entrar", "Set aside part of what comes in"), .monthly, 1)],
                            task: (t("Listar as contas fixas", "List your fixed bills"), 7)),
        .career: Template(habits: [(t("Estudar 30 minutos", "Study for 30 minutes"), .weekly, 3),
                                   (t("Revisar as prioridades da semana", "Review the week's priorities"), .weekly, 1)],
                          task: (t("Atualizar o currículo", "Update your résumé"), 14)),
        .love: Template(habits: [(t("Fazer algo só por mim", "Do something just for me"), .weekly, 1),
                                 (t("Mandar uma mensagem de carinho", "Send a kind message"), .weekly, 2)],
                        task: (t("Planejar um encontro especial", "Plan a special date"), 21)),
        .selfCare: Template(habits: [(t("Cuidar da pele de manhã e à noite", "Care for my skin morning and night"), .daily, 1),
                                     (t("Reservar 30 minutos só para mim", "Set aside 30 minutes just for me"), .weekly, 2)],
                            task: (t("Separar o que uso e gosto de verdade", "Pick out what I use and truly like"), 7)),
        .family: Template(habits: [(t("Refeição em família sem celular", "Phone-free family meal"), .weekly, 2),
                                   (t("Ligar para alguém da família", "Call a family member"), .weekly, 1)],
                          task: (t("Marcar um passeio em família", "Plan a family outing"), 14)),
        .spirituality: Template(habits: [(t("Meditar 10 minutos", "Meditate for 10 minutes"), .daily, 1),
                                         (t("Anotar 3 gratidões", "Write down 3 things you're grateful for"), .daily, 1)],
                                task: (t("Escolher um canto tranquilo em casa", "Choose a quiet spot at home"), 7)),
        .home: Template(habits: [(t("Organizar um canto da casa", "Tidy one corner of your home"), .weekly, 1),
                                 (t("Guardar para a casa", "Save for your home"), .monthly, 1)],
                        task: (t("Listar o que a casa precisa", "List what your home needs"), 7)),
        .travel: Template(habits: [(t("Guardar para a viagem", "Save for the trip"), .monthly, 1),
                                   (t("Pesquisar o destino", "Research your destination"), .weekly, 1)],
                          task: (t("Conferir os documentos da viagem", "Check your travel documents"), 30)),
        .studies: Template(habits: [(t("Estudar 30 minutos", "Study for 30 minutes"), .weekly, 3),
                                    (t("Revisar o que aprendi na semana", "Review what I learned this week"), .weekly, 1)],
                           task: (t("Montar um calendário de estudos", "Build a study calendar"), 7)),
        .personalGrowth: Template(habits: [(t("Ler 15 minutos", "Read for 15 minutes"), .daily, 1),
                                           (t("Revisar o dia antes de dormir", "Reflect on your day before bed"), .daily, 1)],
                                  task: (t("Escolher um curso ou um livro", "Choose a course or a book"), 7)),
        .leisure: Template(habits: [(t("Um tempo para o que eu gosto", "Time for what you enjoy"), .weekly, 2),
                                    (t("Sair ao ar livre", "Get outdoors"), .weekly, 1)],
                           task: (t("Marcar um encontro com amigos", "Plan a meetup with friends"), 14)),
    ]

    static let firstMonth = LocalizedText(ptBR: "Primeiro mês cumprido", en: "First month done")
    static let halfway = LocalizedText(ptBR: "Metade do caminho", en: "Halfway there")

    /// Texto gentil quando a IA recusa sem texto.
    public static let defaultRefusal = LocalizedText(
        ptBR: "Não conseguimos montar um plano para essa meta. Que tal escrever de outro jeito?",
        en: "We couldn't build a plan for this goal. How about writing it another way?"
    )

    /// Plano no mesmo formato da resposta da IA, para a tela tratar os dois do mesmo jeito.
    /// A meta é o próprio texto da pessoa (até 120 letras).
    public static func plan(dream: String, area: LifeArea, horizon: AIHorizon, language: AILanguage) -> AIPlanResponse {
        let template = table[area]!
        var text = dream.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.count > 120 { text = String(text.prefix(119)) + "…" }
        let days = horizon.days
        return AIPlanResponse(
            goal: .init(text: text, number: nil, unit: nil, days: days, nickname: language.pick(area.shortName)),
            habits: template.habits.map { .init(title: language.pick($0.0), frequency: AIFrequency($0.1), timesPerPeriod: $0.2) },
            tasks: [.init(title: language.pick(template.task.0), days: template.task.1)],
            milestones: [.init(title: language.pick(firstMonth), afterDays: 30),
                         .init(title: language.pick(halfway), afterDays: days / 2)],
            affirmations: Array(AffirmationLibrary.affirmations(for: area, language: language).prefix(3))
        )
    }
}

/// Transforma a resposta (da IA ou do plano B) numa meta com plano de ação.
public enum PlanMapper {
    public static func goal(from response: AIPlanResponse, area: LifeArea, dreamID: UUID?, today: DayKey,
                            priorityRank: Int, id: UUID = UUID()) -> Goal {
        let habits = response.habits.map { h in
            // Hábito com valor na unidade da meta ("Guardar R$ 900 por mês" numa meta de R$ 9.000):
            // o total da meta vira o alvo, e a tela mostra "R$ 3.500 de R$ 9.000".
            let target = h.value != nil && h.unit != nil && h.unit == response.goal.unit ? response.goal.number : nil
            return RecurringAction(title: h.title, frequency: h.frequency.recurrence, timesPerPeriod: h.timesPerPeriod,
                                   amountPerOccurrence: h.value, targetTotal: target)
        }
        let tasks = response.tasks.map { OneTimeAction(title: $0.title, date: today.adding(days: $0.days)) }
        let milestones = response.milestones.map { Milestone(title: $0.title, date: today.adding(days: $0.afterDays)) }
        return Goal(id: id, dreamID: dreamID, area: area, text: response.goal.text, priorityRank: priorityRank,
                    targetDate: today.adding(days: response.goal.days),
                    plan: ActionPlan(oneTimeActions: tasks, recurringActions: habits, milestones: milestones),
                    nickname: GoalNickname.clean(response.goal.nickname), createdOn: today)
    }
}

/// Murais montados no app: a partir da resposta da IA (subtemas) ou pelo plano B.
public enum BoardsMapper {
    /// Murais da resposta da IA. Mural que não consegue fotos é pulado.
    public static func boards(from response: AIBoardsResponse, goals: [Goal], goalIDs: [String: UUID],
                              focus: LifeArea?, catalog: SubthemeCatalog, today: DayKey, seed: UInt64) -> [Board] {
        var result: [Board] = []
        var used = Set<String>()
        for (index, item) in response.boards.enumerated() {
            guard let layout = item.boardLayout else { continue }
            let ids = Set(item.goalIDs.compactMap { goalIDs[$0] })
            let boardGoals = goals.filter { ids.contains($0.id) }
            let picks = item.subthemes.map { (id: $0.id, weight: $0.weight, words: $0.words) }
            // O catálogo já é a escolha da IA (os subtemas): o montador usa todo ele, sem filtrar pela
            // área das metas. As metas do mural são as que a IA ligou a ele.
            let request = BoardAssemblyRequest(
                goals: [], focusArea: nil, layout: layout, catalog: catalog.catalog(for: picks),
                createdOn: today, affirmation: item.affirmations.first, avoidPhotoIDs: used,
                seed: seed &+ UInt64(index))
            guard case .success(let assembly) = BoardAssembler.assemble(request) else { continue }
            var board = assembly.board
            board.goalIDs = boardGoals.map(\.id)
            board.title = item.title
            used.formUnion(board.photos.map(\.id))
            result.append(board)
        }
        return result
    }

    /// Plano B: `quantity` murais pelo montador, com as afirmações da biblioteca.
    /// Layouts na ordem 6, 4, 9; o 1º se chama "Meu ano", os outros levam o nome da área principal.
    public static func planB(goals: [Goal], focus: LifeArea?, quantity: Int, catalog: SubthemeCatalog,
                             today: DayKey, seed: UInt64, language: AILanguage,
                             library: PersonalizationLibrary = .bundled) -> [Board] {
        let layouts: [BoardLayout] = [.six, .four, .nine]
        let ordered = GoalRanking.ordered(goals)
        var areas: [LifeArea] = []
        for area in [focus].compactMap({ $0 }) + ordered.map(\.area) where !areas.contains(area) { areas.append(area) }
        var result: [Board] = []
        var used = Set<String>()
        for i in 0..<max(0, min(3, quantity)) {
            let main = areas.isEmpty ? nil : areas[i % areas.count]
            // Afirmações gerais da biblioteca (afirmacoes.json); sem elas, as antigas do plano B.
            let general = main.flatMap { library.generalAffirmations[$0] }?.map(language.pick) ?? []
            let texts = general.isEmpty ? (main.map { AffirmationLibrary.affirmations(for: $0, language: language) } ?? []) : general
            var random = SeededRandom(seed: seed &+ UInt64(100 + i))
            let affirmation = texts.isEmpty ? nil : texts[random.weightedIndex(texts.map { _ in 1.0 }) ?? 0]
            // Rodada 6b, item 47: o mural é da área da frase e só usa fotos dela (antes, metade das fotos
            // vinha do foco do mês e o resto das outras metas, e a frase de estudo saía com comida).
            let areaGoals = goals.filter { $0.area == main }
            let request = BoardAssemblyRequest(
                goals: areaGoals, focusArea: main, layout: layouts[i % layouts.count],
                catalog: main.map { AreaBoards.catalog(area: $0, goals: goals, source: catalog, library: library) }
                    ?? catalog.fullCatalog(includingFaith: catalog.allowsFaith(for: goals)),
                createdOn: today, affirmation: affirmation, avoidPhotoIDs: used, seed: seed &+ UInt64(i))
            guard case .success(let assembly) = BoardAssembler.assemble(request) else { continue }
            var board = assembly.board
            board.area = main
            let boardGoals = goals.filter { board.goalIDs.contains($0.id) }
            board.title = Personalization.boardTitle(index: i, goals: boardGoals, focus: focus, today: today,
                                                     language: language, seed: seed, library: library)
                ?? (i == 0 ? language.pick(LocalizedText(ptBR: "Meu ano", en: "My year")) : main.map { language.pick($0.name) })
            used.formUnion(board.photos.map(\.id))
            result.append(board)
        }
        return result
    }
}
