import Foundation

/// Hora do dia (hora e minuto), sem fuso: o iPhone agenda no fuso dele.
public struct TimeOfDay: Codable, Sendable, Hashable, Comparable, CustomStringConvertible {
    public let hour: Int
    public let minute: Int

    public init?(hour: Int, minute: Int) {
        guard (0...23).contains(hour), (0...59).contains(minute) else { return nil }
        self.hour = hour
        self.minute = minute
    }

    public var minutesSinceMidnight: Int { hour * 60 + minute }

    /// Horário de silêncio: das 22h às 7h (22:00 já é silêncio; 07:00 não é).
    public var isInQuietHours: Bool { hour >= 22 || hour < 7 }

    public static func < (lhs: TimeOfDay, rhs: TimeOfDay) -> Bool { lhs.minutesSinceMidnight < rhs.minutesSinceMidnight }

    public var description: String { String(format: "%02d:%02d", hour, minute) }
}

/// Escolhas da pessoa para as notificações (decisão 29: 1 por dia de manhã; ajustável de 0 a 3).
public struct NotificationSettings: Codable, Sendable, Equatable {
    public static let maxPerDay = 3
    public static let defaultTime = TimeOfDay(hour: 8, minute: 0)!
    public static let `default` = NotificationSettings(times: [defaultTime])

    /// Horários escolhidos (0 a 3).
    public var times: [TimeOfDay]
    /// `true` quando a pessoa escolheu receber também entre 22h e 7h.
    public var allowQuietHours: Bool

    public init(times: [TimeOfDay], allowQuietHours: Bool = false) {
        self.times = times
        self.allowQuietHours = allowQuietHours
    }

    /// Horários que valem: sem repetidos, em ordem, sem os do silêncio (salvo escolha dela),
    /// no máximo 3 (os mais cedo).
    public var effectiveTimes: [TimeOfDay] {
        let allowed = Set(times).filter { allowQuietHours || !$0.isInQuietHours }
        return Array(allowed.sorted().prefix(NotificationSettings.maxPerDay))
    }
}

/// O que a notificação leva.
public enum NotificationContent: Sendable, Equatable {
    /// Os passos do dia (rodada 10): o da vez e quantos mais há.
    case dailySteps(title: String, others: Int)
    /// Sem passo por fazer no dia: o mural do dia.
    case dailyBoard(boardID: UUID, area: LifeArea)
    /// Sem mural (reserva vazia): convite geral para uma visualização.
    case generalInvite
    /// Dia 1 do mês: "Qual o foco deste mês?".
    case monthlyFocusQuestion
    /// Dia 5 do teste grátis: o teste acaba em 2 dias (`TrialReminder`, rodada 4e).
    case trialEnding
    /// O dia da revisão da semana (`ReviewReminder`, rodada 10).
    case weeklyReview
}

public struct PlannedNotification: Sendable, Equatable {
    /// Identificador estável por dia e horário: reagendar troca, nunca duplica.
    public var id: String
    public var day: DayKey
    public var time: TimeOfDay
    public var content: NotificationContent
    /// Visualização que o toque abre (`nil`: abre a aba Ouvir ou a escolha do foco).
    public var visualizationTopic: VisualizationTopic?
    public var title: LocalizedText
    public var body: LocalizedText
}

/// Textos das notificações. **PROVISÓRIO**: o Redator revisa depois.
/// Linguagem neutra e espiritualista, sem religião (decisão 26).
public enum NotificationTexts {
    public static let isProvisional = true

    // PROVISÓRIO. Rodada 10: o lembrete diz o passo (era o que a tela dos lembretes prometia). Com a pré-visualização desligada nos
    // Ajustes, o iPhone esconde o texto.
    public static func dailyStepsTitle(others: Int) -> LocalizedText {
        others == 0 ? LocalizedText(ptBR: "Seu passo de hoje", en: "Today's step")
                    : LocalizedText(ptBR: "Seus passos de hoje", en: "Today's steps")
    }

    // PROVISÓRIO
    public static func dailyStepsBody(_ title: String, others: Int) -> LocalizedText {
        others == 0 ? LocalizedText(ptBR: title, en: title)
                    : LocalizedText(ptBR: "\(title) e mais \(others)", en: "\(title) and \(others) more")
    }

    // PROVISÓRIO
    public static func dailyBoardTitle() -> LocalizedText {
        LocalizedText(ptBR: "Seu mural de hoje", en: "Today's board")
    }

    // PROVISÓRIO. Sem as visualizações (1.0, decisão 46), sem o convite para ouvir.
    public static func dailyBoardBody(area: LifeArea) -> LocalizedText {
        dailyBoardBody(area: area, visualizations: Recursos.visualizacoes)
    }

    public static func dailyBoardBody(area: LifeArea, visualizations: Bool) -> LocalizedText {
        visualizations
            ? LocalizedText(
                ptBR: "Uma imagem nova do seu mural de \(area.name.ptBR) está na sua tela. Quer viver isso numa visualização?",
                en: "A new image from your \(area.name.en) board is on your screen. Want to live it in a visualization?")
            // Rodada 10: só aparece no dia sem passo por fazer. O mural troca, a imagem não é nova.
            : LocalizedText(
                ptBR: "Hoje é dia do seu mural de \(area.name.ptBR).",
                en: "Today it's your \(area.name.en) board.")
    }

    // PROVISÓRIO
    public static var generalInviteTitle: LocalizedText { generalInviteTitle(visualizations: Recursos.visualizacoes) }

    public static func generalInviteTitle(visualizations: Bool) -> LocalizedText {
        visualizations ? LocalizedText(ptBR: "Seu momento de visualização", en: "Your visualization moment")
                       : LocalizedText(ptBR: "Um minuto para o seu mural", en: "A minute for your board")
    }
    // PROVISÓRIO
    public static var generalInviteBody: LocalizedText { generalInviteBody(visualizations: Recursos.visualizacoes) }

    public static func generalInviteBody(visualizations: Bool) -> LocalizedText {
        visualizations
            ? LocalizedText(ptBR: "Reserve alguns minutos para imaginar a vida que você está criando.",
                            en: "Take a few minutes to picture the life you are creating.")
            : LocalizedText(ptBR: "Veja o seu mural e escolha um passo pequeno para hoje.",
                            en: "Look at your board and pick one small step for today.")
    }

    // PROVISÓRIO (texto do Redator, R13): aviso do fim do teste (dia 5 de 7). Informa, sem pressão: continuar não pede nada.
    public static func trialEndingTitle(daysLeft: Int) -> LocalizedText {
        LocalizedText(ptBR: "Seu teste grátis termina em \(daysLeft) dias", en: "Your free trial ends in \(daysLeft) days")
    }

    // PROVISÓRIO
    public static let trialEndingBody = LocalizedText(
        ptBR: "Se quiser continuar, não precisa fazer nada. Se preferir parar, cancele nos Ajustes do iPhone antes do fim do teste.",
        en: "If you'd like to continue, there's nothing to do. If you'd rather stop, cancel in your iPhone Settings before the trial ends."
    )

    // PROVISÓRIO
    public static let monthlyFocusTitle = LocalizedText(ptBR: "Qual o foco deste mês?", en: "What is your focus this month?")
    // PROVISÓRIO. Rodada 10: o foco é uma meta dela, e os murais da primeira meta saem mais no mural do dia.
    public static let monthlyFocusBody = LocalizedText(
        ptBR: "Escolha a meta que vem primeiro. Ela aparece mais no seu mural do dia.",
        en: "Choose the goal that comes first. It shows up more on your board of the day."
    )

    // PROVISÓRIO
    public static let weeklyReviewTitle = LocalizedText(ptBR: "Como foi a sua semana?", en: "How was your week?")
    // PROVISÓRIO
    public static let weeklyReviewBody = LocalizedText(
        ptBR: "Veja o que você marcou e ajuste o que precisar. Leva \(WeeklyReview.minutes) minutos.",
        en: "See what you checked off and adjust what you need. It takes \(WeeklyReview.minutes) minutes."
    )
}

extension Board {
    /// Área principal do mural: a que tem mais fotos. Empate: a da meta mais importante do mural;
    /// depois, a ordem da lista de áreas.
    public func mainArea(goals: [Goal]) -> LifeArea? {
        let counts = photoCountByArea
        guard let most = counts.values.max() else { return nil }
        let tied = counts.filter { $0.value == most }.map(\.key)
        let weights = GoalRanking.areaWeights(goals.filter { goalIDs.contains($0.id) })
        return tied.min { a, b in
            let wa = weights[a] ?? 0, wb = weights[b] ?? 0
            return wa != wb ? wa > wb : a < b
        }
    }
}

/// Calcula as notificações dos próximos 7 dias (decisões 15 e 29). Não agenda nada: isso é do app.
///
/// - Cada lembrete traz um passo por fazer do dia, na ordem de Hoje (com 2 ou 3 por dia, cada um traz o seguinte). Sem passo no
///   dia, o mural.
/// - O mural de cada notificação é o mesmo do app: vem do `DailyBoardEngine` (hoje, do registro
///   guardado; dias seguintes, da prévia).
/// - No dia 1 do mês, a primeira notificação do dia vira "Qual o foco deste mês?", enquanto o mês não tem foco e só com mais de
///   uma meta em andamento (com uma só, não há o que escolher).
/// - Horários de hoje que já passaram ficam de fora.
/// - Máximo: 3 por dia × 7 dias = 21, abaixo do limite de 64 pendentes do iPhone.
public enum NotificationPlanner {
    public static let daysAhead = 7

    public static func plan(
        today: DayKey, now: TimeOfDay, settings: NotificationSettings,
        pool: [Board], goals: [Goal], log: DailyBoardLog, focus: FocusSchedule = FocusSchedule()
    ) -> [PlannedNotification] {
        let times = settings.effectiveTimes
        guard !times.isEmpty else { return [] }
        let hasChoice = goals.filter(GoalAgenda.isActive).count > 1
        let boards = DailyBoardEngine.preview(from: today, through: today.adding(days: daysAhead - 1),
                                              pool: pool, goals: goals, log: log)
        var result: [PlannedNotification] = []
        for (day, dailyResult) in boards {
            let steps = GoalAgenda.today(GoalRanking.ordered(goals), today: day).filter { !$0.isDone }
            for (turn, time) in times.enumerated() where day != today || time > now {
                let id = "lumea.daily.\(day).\(String(format: "%02d%02d", time.hour, time.minute))"
                if day.day == 1, time == times.first, hasChoice, focus.focus(on: day) == nil {
                    result.append(PlannedNotification(
                        id: id, day: day, time: time, content: .monthlyFocusQuestion, visualizationTopic: nil,
                        title: NotificationTexts.monthlyFocusTitle, body: NotificationTexts.monthlyFocusBody))
                } else if !Recursos.visualizacoes, !steps.isEmpty {
                    let step = steps[turn % steps.count], others = steps.count - 1
                    result.append(PlannedNotification(
                        id: id, day: day, time: time, content: .dailySteps(title: step.title, others: others),
                        visualizationTopic: nil,
                        title: NotificationTexts.dailyStepsTitle(others: others),
                        body: NotificationTexts.dailyStepsBody(step.title, others: others)))
                } else if let board = dailyResult.board, let area = board.mainArea(goals: goals) {
                    result.append(PlannedNotification(
                        id: id, day: day, time: time, content: .dailyBoard(boardID: board.id, area: area),
                        visualizationTopic: .area(area),
                        title: NotificationTexts.dailyBoardTitle(), body: NotificationTexts.dailyBoardBody(area: area)))
                } else {
                    result.append(PlannedNotification(
                        id: id, day: day, time: time, content: .generalInvite, visualizationTopic: nil,
                        title: NotificationTexts.generalInviteTitle, body: NotificationTexts.generalInviteBody))
                }
            }
        }
        return result
    }
}

/// O lembrete da revisão da semana (rodada 10): no dia escolhido, às 19h. Um só por semana, além dos lembretes do dia.
/// Não existe sem os lembretes ligados, sem o plano que tem a revisão e sem hábito para rever.
public enum ReviewReminder {
    public static let idPrefix = "lumea.review."
    public static let time = TimeOfDay(hour: 19, minute: 0)!

    public static func plan(today: DayKey, now: TimeOfDay, settings: AppSettings, goals: [Goal],
                            canReview: Bool) -> PlannedNotification? {
        guard canReview, settings.reviewReminder, !settings.notifications.effectiveTimes.isEmpty else { return nil }
        var day = today.adding(days: (WeeklyReview.weekday(settings) - today.weekday + 7) % 7)
        // Já passou da hora, ou ela já reviu esta semana: o da próxima.
        if (day == today && now >= time) || WeeklyReview.isDone(settings, today: day) { day = day.adding(days: 7) }
        // A meta nasceu nesta semana: ainda não há o que rever, então vale o da próxima.
        if WeeklyReview.goals(goals, today: day).isEmpty { day = day.adding(days: 7) }
        guard !WeeklyReview.goals(goals, today: day).isEmpty else { return nil }
        return PlannedNotification(id: "\(idPrefix)\(day)", day: day, time: time, content: .weeklyReview, visualizationTopic: nil,
                                   title: NotificationTexts.weeklyReviewTitle, body: NotificationTexts.weeklyReviewBody)
    }
}
