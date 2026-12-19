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
    /// O mural do dia, com o convite para a visualização da área principal dele.
    case dailyBoard(boardID: UUID, area: LifeArea)
    /// Sem mural (reserva vazia): convite geral para uma visualização.
    case generalInvite
    /// Dia 1 do mês: "Qual o foco deste mês?".
    case monthlyFocusQuestion
    /// Dia 5 do teste grátis: o teste acaba em 2 dias (`TrialReminder`, rodada 4e).
    case trialEnding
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
            // Texto do Redator (R19): sem pergunta e sem visualização.
            : LocalizedText(
                ptBR: "Seu mural de \(area.name.ptBR) tem uma imagem nova. Veja e escolha o seu passo de hoje.",
                en: "Your \(area.name.en) board has a new image. Take a look and pick today's step.")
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
    // PROVISÓRIO
    public static let monthlyFocusBody = LocalizedText(
        ptBR: "Escolha a área da vida que vai ganhar mais espaço nos seus murais.",
        en: "Choose the life area that gets more space on your boards."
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
/// - O mural de cada notificação é o mesmo do app: vem do `DailyBoardEngine` (hoje, do registro
///   guardado; dias seguintes, da prévia).
/// - No dia 1 do mês, a primeira notificação do dia vira "Qual o foco deste mês?".
/// - Horários de hoje que já passaram ficam de fora.
/// - Máximo: 3 por dia × 7 dias = 21, abaixo do limite de 64 pendentes do iPhone.
public enum NotificationPlanner {
    public static let daysAhead = 7

    public static func plan(
        today: DayKey, now: TimeOfDay, settings: NotificationSettings,
        pool: [Board], goals: [Goal], log: DailyBoardLog
    ) -> [PlannedNotification] {
        let times = settings.effectiveTimes
        guard !times.isEmpty else { return [] }
        let boards = DailyBoardEngine.preview(from: today, through: today.adding(days: daysAhead - 1),
                                              pool: pool, goals: goals, log: log)
        var result: [PlannedNotification] = []
        for (day, dailyResult) in boards {
            let dayTimes = times.filter { day != today || $0 > now }
            for (index, time) in dayTimes.enumerated() {
                let id = "lumea.daily.\(day).\(String(format: "%02d%02d", time.hour, time.minute))"
                if day.day == 1 && index == 0 {
                    result.append(PlannedNotification(
                        id: id, day: day, time: time, content: .monthlyFocusQuestion, visualizationTopic: nil,
                        title: NotificationTexts.monthlyFocusTitle, body: NotificationTexts.monthlyFocusBody))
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
