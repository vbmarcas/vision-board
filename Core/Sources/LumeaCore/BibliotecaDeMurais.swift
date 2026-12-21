import Foundation

/// Um filtro da aba Murais (rodada 7a, item 52): Todos · Favoritos · Misturados · uma ficha por área.
public enum BoardFilter: Hashable, Sendable {
    case all
    case favorites
    case mixed
    case area(LifeArea)

    /// Para guardar o último filtro (texto curto e estável).
    public var key: String {
        switch self {
        case .all: "todos"
        case .favorites: "favoritos"
        case .mixed: "misturados"
        case .area(let area): "area." + area.rawValue
        }
    }

    public init?(key: String) {
        switch key {
        case "todos": self = .all
        case "favoritos": self = .favorites
        case "misturados": self = .mixed
        default:
            guard key.hasPrefix("area."), let area = LifeArea(rawValue: String(key.dropFirst(5))) else { return nil }
            self = .area(area)
        }
    }
}

/// Uma ficha de filtro com a contagem.
public struct BoardFilterChip: Sendable, Equatable, Identifiable {
    public var filter: BoardFilter
    public var count: Int
    public var id: String { filter.key }
}

/// A biblioteca de murais (rodada 7a, itens 51, 52 e 57).
///
/// - Ordem: o mural de hoje primeiro (só em "Todos"); depois os favoritos; depois os mais novos (`createdOn`
///   decrescente; no mesmo dia, o que entrou por último primeiro).
/// - Favorito é o mesmo "fixar" de antes (`Board.isFavorite` = `isPinned`).
/// - Ficha da área: os murais que têm essa área, inclusive os misturados (um mural de Viagens e Carreira aparece
///   nas duas fichas e em "Misturados").
/// - Os bloqueados do grátis aparecem, com cadeado; nada some sem aviso.
public enum BoardLibrary {
    /// Favoritos primeiro, depois os mais novos. `boards` na ordem em que foram guardados.
    public static func ordered(_ boards: [Board]) -> [Board] {
        let position = Dictionary(boards.enumerated().map { ($1.id, $0) }, uniquingKeysWith: { a, _ in a })
        return boards.sorted { a, b in
            if a.isFavorite != b.isFavorite { return a.isFavorite }
            if a.createdOn != b.createdOn { return a.createdOn > b.createdOn }
            return (position[a.id] ?? 0) > (position[b.id] ?? 0)
        }
    }

    /// Os murais do filtro, na ordem da biblioteca. Em "Todos", o mural de hoje vem primeiro.
    public static func boards(_ boards: [Board], filter: BoardFilter, todayID: UUID?) -> [Board] {
        var list = ordered(boards).filter { matches($0, filter) }
        if filter == .all, let todayID, let i = list.firstIndex(where: { $0.id == todayID }) {
            let today = list.remove(at: i)
            list.insert(today, at: 0)
        }
        return list
    }

    public static func matches(_ board: Board, _ filter: BoardFilter) -> Bool {
        switch filter {
        case .all: true
        case .favorites: board.isFavorite
        case .mixed: board.isMixed
        case .area(let area): areas(of: board).contains(area)
        }
    }

    /// As áreas do mural (a deduzida, em mural antigo sem área).
    public static func areas(of board: Board) -> [LifeArea] {
        if !board.areas.isEmpty { return board.areas }
        return BoardEditing.area(of: board).map { [$0] } ?? []
    }

    /// As fichas: Todos, Favoritos e Misturados sempre; depois uma por área que tem mural, na ordem das 10.
    public static func chips(_ boards: [Board]) -> [BoardFilterChip] {
        var chips = [BoardFilterChip(filter: .all, count: boards.count),
                     BoardFilterChip(filter: .favorites, count: boards.filter(\.isFavorite).count),
                     BoardFilterChip(filter: .mixed, count: boards.filter(\.isMixed).count)]
        for area in LifeArea.allCases {
            let count = boards.filter { areas(of: $0).contains(area) }.count
            if count > 0 { chips.append(BoardFilterChip(filter: .area(area), count: count)) }
        }
        return chips
    }

    /// Um filtro que não tem mais ficha (a área ficou sem mural) volta para "Todos".
    public static func valid(_ filter: BoardFilter, in boards: [Board]) -> BoardFilter {
        chips(boards).contains { $0.filter == filter } ? filter : .all
    }

    /// No grátis, o mural fora da troca do dia fica com cadeado (tocar abre a folha do limite).
    public static func isLocked(_ board: Board, plan: Plan, rotation: [Board]) -> Bool {
        plan == .free && !rotation.contains { $0.id == board.id }
    }

    /// "Murais desta meta" (item 57): os que têm a meta ou a área dela, na ordem da biblioteca.
    public static func boards(for goal: Goal, in boards: [Board]) -> [Board] {
        ordered(boards).filter { $0.goalIDs.contains(goal.id) || areas(of: $0).contains(goal.area) }
    }
}
