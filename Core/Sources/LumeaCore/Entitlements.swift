import Foundation

/// O que a loja disse sobre a assinatura da pessoa.
public enum SubscriptionStatus: String, Codable, Sendable, Equatable {
    /// Nunca assinou ou a assinatura acabou.
    case free
    /// Período grátis de 7 dias: conta como pago.
    case trial
    /// Assinatura ativa.
    case paid
}

/// O plano que vale para as regras: grátis ou pago.
public enum Plan: String, Codable, Sendable, Equatable {
    case free
    case paid

    /// O plano a partir do que a loja informou agora e do último status guardado.
    ///
    /// - Sem informação agora (ex.: sem internet ao abrir): vale o último status conhecido.
    /// - Nunca houve status: grátis.
    /// - Período grátis conta como pago.
    public static func resolve(current: SubscriptionStatus?, lastKnown: SubscriptionStatus?) -> Plan {
        switch current ?? lastKnown ?? .free {
        case .free: .free
        case .trial, .paid: .paid
        }
    }
}

/// Recursos que dependem do plano.
public enum Feature: String, Codable, Sendable, CaseIterable {
    case widgets
    case photoShuffle
    /// Murais prontos montados a partir das metas (inclui "Gerar 3 murais" e a renovação).
    case readyMadeBoards
    case guidedReviews

    public var isFree: Bool {
        switch self {
        case .widgets, .photoShuffle: true
        case .readyMadeBoards, .guidedReviews: false
        }
    }
}

/// Uma visualização oferecida na aba Ouvir, na ordem do catálogo.
public struct VisualizationOffer: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    public var topic: VisualizationTopic

    public init(id: String, topic: VisualizationTopic) {
        self.id = id
        self.topic = topic
    }
}

/// Limites do plano grátis (decisão 29). Regra pura: não guarda nada e não apaga nada.
///
/// Assinatura que acaba (pago → grátis), leitura do Gerente PROVISÓRIA:
/// - nada é apagado; todas as metas continuam visíveis e editáveis;
/// - criar meta nova fica bloqueado enquanto houver 3 ou mais;
/// - só 1 mural continua na troca do dia (o fixado ou, sem fixado, o mais recente);
///   os outros ficam guardados e voltam ao assinar de novo.
public enum Entitlements {
    public static let freeBoardLimit = 1
    public static let freeGoalLimit = 3
    public static let freeVisualizationsPerTopic = 2

    public static func canUse(_ feature: Feature, plan: Plan) -> Bool {
        plan == .paid || feature.isFree
    }

    /// Pode criar mais um mural? No grátis, só se ainda não existe nenhum (guardados contam): aí sai 1.
    public static func canCreateBoard(plan: Plan, boards: [Board]) -> Bool {
        plan == .paid || boards.count < freeBoardLimit
    }

    /// Pode criar mais uma meta? No grátis, só abaixo de 3.
    public static func canCreateGoal(plan: Plan, goals: [Goal]) -> Bool {
        plan == .paid || ownGoals(goals).count < freeGoalLimit
    }

    /// As metas que contam para o limite: só as ativas dela. As de exemplo (ids fixos do `DemoContent`,
    /// rodada 6b, item 49) e as concluídas (`GoalAgenda.isConcluded`, decisão 47) nunca contam. As pausadas contam: ela pode
    /// voltar a elas a qualquer hora.
    public static func ownGoals(_ goals: [Goal]) -> [Goal] {
        goals.filter { !DemoContent.isExampleID($0.id) && !GoalAgenda.isConcluded($0) }
    }

    /// Ver e editar meta que já existe é sempre permitido, em qualquer plano.
    public static func canEditGoal(plan: Plan) -> Bool { true }

    /// A visualização está liberada? No grátis, só as 2 primeiras do catálogo de cada área
    /// (cada tema geral conta como uma área). Visualização fora do catálogo fica bloqueada no grátis.
    public static func isUnlocked(_ offerID: String, plan: Plan, catalog: [VisualizationOffer]) -> Bool {
        if plan == .paid { return true }
        guard let offer = catalog.first(where: { $0.id == offerID }) else { return false }
        let firstOfTopic = catalog.filter { $0.topic == offer.topic }.prefix(freeVisualizationsPerTopic)
        return firstOfTopic.contains { $0.id == offerID }
    }

    /// Os murais que entram na troca do dia. Pago: todos. Grátis: 1 só (o fixado mais recente
    /// ou, sem fixado, o mais recente), fora os escondidos. Os outros continuam guardados.
    /// `onlyFavorites` (rodada 7a, item 52, "Trocar só entre os favoritos" em Você → Tela de bloqueio): só os
    /// favoritos trocam; sem nenhum favorito, valem todos (a tela de bloqueio nunca fica sem mural por isso).
    public static func boardsInDailyRotation(plan: Plan, boards: [Board], choice: BoardPhotoChoice = .mixed,
                                             onlyFavorites: Bool = false) -> [Board] {
        // "Só as minhas fotos" (rodada 6b): mural com foto do pacote ou gradiente fica fora da troca. Se nenhum é só dela (ela
        // apagou fotos, por exemplo), valem os que existem: Hoje, o widget e o álbum da tela de bloqueio nunca ficam vazios.
        let own = boards.filter { AreaBoards.eligible($0, choice: choice) }
        var boards = own.contains { !$0.isHidden } ? own : boards
        if onlyFavorites, boards.contains(where: { $0.isFavorite && !$0.isHidden }) {
            boards = boards.filter(\.isFavorite)
        }
        if plan == .paid { return boards }
        let visible = boards.filter { !$0.isHidden }
        let pinned = visible.filter(\.isPinned)
        let base = pinned.isEmpty ? visible : pinned
        let newest = base.max { a, b in
            if a.createdOn != b.createdOn { return a.createdOn < b.createdOn }
            return a.id.uuidString < b.id.uuidString
        }
        return newest.map { [$0] } ?? []
    }
}

/// O selo "Economize N%" do plano anual (rodada 7b, tela 14): o anual contra 12 mensais, com os preços da loja.
/// Arredonda para baixo, para nunca prometer mais do que a pessoa economiza. Sem economia, sem selo.
public enum SubscriptionSavings {
    public static func percent(annual: Decimal, monthly: Decimal) -> Int? {
        guard annual > 0, monthly > 0 else { return nil }
        let yearOfMonthly = NSDecimalNumber(decimal: monthly * 12).doubleValue
        let saved = 1 - NSDecimalNumber(decimal: annual).doubleValue / yearOfMonthly
        let percent = Int((saved * 100 + 1e-9).rounded(.down))
        return percent > 0 ? percent : nil
    }
}
