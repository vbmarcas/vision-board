import Foundation

/// Um filtro da aba Murais (rodada 7a, item 52; rodada 10): Todos · Favoritos · Área (Misturados e as áreas da vida).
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

/// A biblioteca de murais (rodada 7a, itens 51, 52 e 57; rodada 10).
///
/// - Ordem: os mais novos primeiro (`createdOn` decrescente; no mesmo dia, o que entrou por último primeiro). O que ela acabou
///   de gerar aparece sempre no alto. Os favoritos têm o filtro deles.
/// - Favorito é o mesmo "fixar" de antes (`Board.isFavorite` = `isPinned`).
/// - Filtro da área: os murais que têm essa área, inclusive os misturados (um mural de Viagens e Carreira aparece nas duas
///   áreas e em "Misturados").
/// - Os bloqueados do grátis aparecem, com cadeado; nada some sem aviso.
public enum BoardLibrary {
    /// Os mais novos primeiro. `boards` na ordem em que foram guardados.
    public static func ordered(_ boards: [Board]) -> [Board] {
        let position = Dictionary(boards.enumerated().map { ($1.id, $0) }, uniquingKeysWith: { a, _ in a })
        return boards.sorted { a, b in
            if a.createdOn != b.createdOn { return a.createdOn > b.createdOn }
            return (position[a.id] ?? 0) > (position[b.id] ?? 0)
        }
    }

    /// Os murais do filtro, na ordem da biblioteca.
    public static func boards(_ boards: [Board], filter: BoardFilter) -> [Board] {
        ordered(boards).filter { matches($0, filter) }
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

    /// No grátis, o mural fora da troca do dia fica com cadeado (tocar abre a folha do limite).
    public static func isLocked(_ board: Board, plan: Plan, rotation: [Board]) -> Bool {
        plan == .free && !rotation.contains { $0.id == board.id }
    }

    /// A foto do alto da meta: a 1ª da área dela no mural mais novo que tem uma (num mural misturado, a 1ª pode ser de outra área).
    /// Sem nenhuma da área, a 1ª do mural mais novo da meta. `nil`: a meta não tem mural.
    public static func coverPhoto(of goal: Goal, in boards: [Board]) -> String? {
        let own = ordered(boards).filter { $0.goalIDs.contains(goal.id) }
        let fromArea = own.lazy.compactMap { board in board.photos.first { $0.area == goal.area } }.first
        return (fromArea ?? own.first?.photos.first)?.id
    }

    /// "Murais desta meta" (item 57): os que têm a meta ou a área dela, na ordem da biblioteca.
    public static func boards(for goal: Goal, in boards: [Board]) -> [Board] {
        ordered(boards).filter { $0.goalIDs.contains(goal.id) || areas(of: $0).contains(goal.area) }
    }
}
