import Foundation

/// Por que não há mural do dia. O app mostra o estado vazio certo; nunca trava.
public enum NoBoardReason: String, Codable, Sendable, Equatable {
    /// A reserva não tem nenhum mural.
    case emptyPool
    /// Todos os murais estão escondidos.
    case allHidden
    /// Os murais ativos foram todos criados depois deste dia.
    case noBoardOnThisDate
}

/// Resultado do mural do dia.
public enum DailyBoardResult: Sendable, Equatable {
    case board(Board)
    case none(NoBoardReason)

    public var board: Board? {
        if case .board(let b) = self { return b }
        return nil
    }
}

/// A escolha guardada de um dia.
public struct DailyPick: Codable, Sendable, Equatable {
    public var day: DayKey
    public var boardID: UUID
    /// Guardada junto para a regra de não repetir valer mesmo depois de o mural ser apagado.
    public var compositionKey: String

    public init(day: DayKey, boardID: UUID, compositionKey: String) {
        self.day = day
        self.boardID = boardID
        self.compositionKey = compositionKey
    }
}

/// Registro das escolhas do mural do dia (data → mural). App e widget leem e gravam o mesmo
/// registro (no iPhone, num App Group). Uma escolha por dia.
public struct DailyBoardLog: Codable, Sendable, Equatable {
    public private(set) var picks: [DailyPick]

    public init(picks: [DailyPick] = []) {
        self.picks = []
        for pick in picks { record(pick) }
    }

    public func pick(on day: DayKey) -> DailyPick? { picks.first { $0.day == day } }

    /// Grava a escolha do dia, trocando a que houver.
    public mutating func record(_ pick: DailyPick) {
        picks.removeAll { $0.day == pick.day }
        picks.append(pick)
        picks.sort { $0.day < $1.day }
    }

    /// Apaga escolhas anteriores a `day` (para o registro não crescer sem fim).
    public mutating func prune(before day: DayKey) {
        picks.removeAll { $0.day < day }
    }
}

/// O mural de um dia e o registro atualizado, que o app grava.
public struct DailyBoardResolution: Sendable, Equatable {
    public var result: DailyBoardResult
    public var log: DailyBoardLog
    /// `true` se o registro mudou e precisa ser gravado.
    public var logChanged: Bool
}

/// Por que é hora de gerar murais novos.
public enum RenewalReason: Sendable, Equatable, Hashable {
    /// Reserva vazia (ou só com murais escondidos).
    case emptyPool
    /// 14 dias ou mais desde a última geração.
    case daysSinceLastGeneration(Int)
    /// Menos de 3 murais ativos que ainda não foram o mural do dia desde a última geração.
    case fewUnseenBoards(Int)
}

public struct RenewalStatus: Sendable, Equatable {
    public var reasons: [RenewalReason]
    public var needsRenewal: Bool { !reasons.isEmpty }
}

/// Escolhe o mural do dia (§3 de PRODUTO_OBJETIVO_E_MECANICA.md e respostas do Gerente de 11/12/2026).
///
/// Regras:
/// - **Reserva:** os murais não escondidos, criados até aquele dia.
/// - **Peso:** cada mural pesa o mesmo que a meta mais importante dele (ranking denso de `GoalRanking`).
///   Mural sem meta viva pesa 1. Fixado não pesa mais.
/// - **Sem repetição em 7 dias:** a composição do dia é diferente das guardadas nos 6 dias anteriores.
///   Se não há composições bastantes, sai a que está há mais tempo sem aparecer e, havendo mais de
///   uma composição, nunca a de ontem.
/// - **Fixo no dia:** a escolha de hoje fica guardada no `DailyBoardLog`. Apagar, esconder ou
///   reordenar só muda amanhã. Se o mural de hoje foi apagado ou escondido, escolhe outro na hora.
/// - **Determinístico:** a escolha nova depende só da reserva, das metas, do registro e do dia
///   (semente fixa do dia). App e widget, com os mesmos dados, chegam ao mesmo mural; a ordem da
///   lista de murais não importa.
/// - **Dias sem registro** (app e widget fechados): ao resolver um dia, os 6 dias anteriores sem
///   escolha são preenchidos antes, para a regra dos 7 dias continuar valendo.
public enum DailyBoardEngine {
    public static let noRepeatDays = 7
    public static let renewalIntervalDays = 14
    /// PROVISÓRIO (leitura do Gerente, 11/12/2026): evita aviso logo no começo.
    public static let minimumUnseenBoards = 3

    /// O mural do dia, usando e atualizando o registro. O app grava `log` quando `logChanged`.
    public static func resolve(on day: DayKey, pool: [Board], goals: [Goal], log: DailyBoardLog)
        -> DailyBoardResolution
    {
        if pool.isEmpty { return DailyBoardResolution(result: .none(.emptyPool), log: log, logChanged: false) }
        let active = pool.filter { !$0.isHidden }.sorted { $0.id.uuidString < $1.id.uuidString }
        if active.isEmpty { return DailyBoardResolution(result: .none(.allHidden), log: log, logChanged: false) }
        let candidatesToday = active.filter { $0.createdOn <= day }
        if candidatesToday.isEmpty {
            return DailyBoardResolution(result: .none(.noBoardOnThisDate), log: log, logChanged: false)
        }

        // Já escolhido hoje e ainda ativo: fica.
        if let saved = log.pick(on: day), let board = candidatesToday.first(where: { $0.id == saved.boardID }) {
            return DailyBoardResolution(result: .board(board), log: log, logChanged: false)
        }

        var newLog = log
        // Preenche os dias da janela que ficaram sem escolha.
        for offset in stride(from: noRepeatDays - 1, through: 1, by: -1) {
            let past = day.adding(days: -offset)
            guard newLog.pick(on: past) == nil else { continue }
            let candidates = active.filter { $0.createdOn <= past }
            guard !candidates.isEmpty else { continue }
            let board = choose(on: past, candidates: candidates, goals: goals, log: newLog)
            newLog.record(DailyPick(day: past, boardID: board.id, compositionKey: board.compositionKey))
        }
        let board = choose(on: day, candidates: candidatesToday, goals: goals, log: newLog)
        newLog.record(DailyPick(day: day, boardID: board.id, compositionKey: board.compositionKey))
        return DailyBoardResolution(result: .board(board), log: newLog, logChanged: true)
    }

    /// Prévia de vários dias (ex.: a linha do tempo do widget), sem gravar nada.
    /// Os dias futuros só ficam fixos quando chegam e são resolvidos de verdade.
    public static func preview(from start: DayKey, through end: DayKey, pool: [Board], goals: [Goal],
                               log: DailyBoardLog) -> [(day: DayKey, result: DailyBoardResult)]
    {
        precondition(start <= end, "Intervalo invertido")
        var temp = log
        return (0...start.days(until: end)).map { offset in
            let d = start.adding(days: offset)
            let r = resolve(on: d, pool: pool, goals: goals, log: temp)
            temp = r.log
            return (d, r.result)
        }
    }

    /// Se é hora de gerar murais novos (respostas do Gerente, 11/12/2026).
    ///
    /// - `lastGeneration`: dia da última geração. `nil` usa o dia de criação do mural mais novo.
    /// - "Não vistos" são os murais ativos que não foram o mural do dia desde `lastGeneration`.
    public static func renewalStatus(on day: DayKey, pool: [Board], log: DailyBoardLog,
                                     lastGeneration: DayKey?) -> RenewalStatus
    {
        let active = pool.filter { !$0.isHidden && $0.createdOn <= day }
        guard !active.isEmpty else { return RenewalStatus(reasons: [.emptyPool]) }

        var reasons: [RenewalReason] = []
        let last = lastGeneration ?? active.map(\.createdOn).max()!
        let elapsed = last.days(until: day)
        if elapsed >= renewalIntervalDays {
            reasons.append(.daysSinceLastGeneration(elapsed))
        }
        let shown = Set(log.picks.filter { $0.day >= last && $0.day <= day }.map(\.boardID))
        let unseen = active.filter { !shown.contains($0.id) }.count
        if unseen < minimumUnseenBoards {
            reasons.append(.fewUnseenBoards(unseen))
        }
        return RenewalStatus(reasons: reasons)
    }

    // MARK: - Sorteio de um dia

    private static func choose(on day: DayKey, candidates: [Board], goals: [Goal], log: DailyBoardLog) -> Board {
        let goalWeights = GoalRanking.weights(goals)
        func weight(_ board: Board) -> Double {
            board.goalIDs.compactMap { goalWeights[$0] }.max() ?? 1
        }

        let windowStart = day.adding(days: -(noRepeatDays - 1))
        let recentPicks = log.picks.filter { $0.day >= windowStart && $0.day < day }
        let recent = Set(recentPicks.map(\.compositionKey))

        var pool = candidates.filter { !recent.contains($0.compositionKey) }
        if pool.isEmpty {
            // Poucas composições: a que está há mais tempo sem aparecer, nunca a de ontem.
            var lastShown: [String: Int] = [:]
            for pick in log.picks where pick.day < day {
                lastShown[pick.compositionKey] = max(lastShown[pick.compositionKey] ?? Int.min, pick.day.dayNumber)
            }
            let yesterday = log.pick(on: day.adding(days: -1))?.compositionKey
            let notYesterday = candidates.filter { $0.compositionKey != yesterday }
            let base = notYesterday.isEmpty ? candidates : notYesterday
            let oldest = base.map { lastShown[$0.compositionKey] ?? Int.min }.min()!
            pool = base.filter { (lastShown[$0.compositionKey] ?? Int.min) == oldest }
        }
        var rng = SeededRandom(seed: StableHash.fnv1a("lumea.dia.\(day.dayNumber)"))
        return pool[rng.weightedIndex(pool.map(weight))!]
    }
}
