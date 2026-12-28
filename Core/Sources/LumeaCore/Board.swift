import Foundation

/// Modelo de layout do mural: 4, 6 ou 9 fotos.
public enum BoardLayout: Int, Codable, Sendable, CaseIterable, Comparable {
    case four = 4
    case six = 6
    case nine = 9

    public var photoCount: Int { rawValue }

    public static func < (lhs: BoardLayout, rhs: BoardLayout) -> Bool { lhs.rawValue < rhs.rawValue }
}

/// Referência a uma foto: só o identificador e a área. A foto em si não entra no pacote.
public struct PhotoRef: Codable, Sendable, Hashable {
    public var id: String
    public var area: LifeArea

    public init(id: String, area: LifeArea) {
        self.id = id
        self.area = area
    }
}

/// Catálogo de fotos por área (identificadores). Vem do pacote embutido e das coleções curadas.
public struct PhotoCatalog: Sendable, Equatable {
    public var photosByArea: [LifeArea: [String]]
    /// "Só as minhas fotos" (rodada 6b): com poucas fotos, o mural repete as que há em vez de sair menor
    /// ou de não sair.
    public var repeatsToFill: Bool

    public init(_ photosByArea: [LifeArea: [String]], repeatsToFill: Bool = false) {
        self.photosByArea = photosByArea
        self.repeatsToFill = repeatsToFill
    }

    /// Fotos da área, sem repetição e em ordem estável.
    public func photos(in area: LifeArea) -> [PhotoRef] {
        var seen = Set<String>()
        return (photosByArea[area] ?? []).filter { seen.insert($0).inserted }.map { PhotoRef(id: $0, area: area) }
    }

    public var totalCount: Int { LifeArea.allCases.reduce(0) { $0 + photos(in: $1).count } }
}

/// Um mural.
public struct Board: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    public var layout: BoardLayout
    /// Fotos na ordem dos quadros do layout.
    public var photos: [PhotoRef]
    /// Metas incluídas no mural.
    public var goalIDs: [UUID]
    public var affirmation: String?
    public var createdOn: DayKey
    /// Fixado: a pessoa quer manter este mural como está (regras automáticas não mexem nele).
    public var isPinned: Bool
    /// Escondido: fora da reserva do mural do dia.
    public var isHidden: Bool
    /// Nome do mural ("Japão e corpo forte"). Opcional: murais antigos não têm.
    public var title: String?
    /// As áreas do mural (rodada 7a, item 53, decisão 48): 1 ou mais. Todas as fotos são dessas áreas; nunca de
    /// outra, nunca "Sem área". Vazia em murais antigos, que o app conserta uma vez ao abrir (`AreaBoards.repair`).
    /// Murais da 6b guardavam uma só (`area`) e passam a ter `[area]` (`init(from:)`).
    public var areas: [LifeArea]

    /// A área principal (a 1ª). Pôr uma área que o mural já tem não muda nada (o misturado continua
    /// misturado); outra área faz o mural ser só dela; `nil` tira as áreas.
    public var area: LifeArea? {
        get { areas.first }
        set {
            guard let newValue else { areas = []; return }
            if !areas.contains(newValue) { areas = [newValue] }
        }
    }

    /// Misturado: mais de uma área (filtro "Misturados" da aba Murais).
    public var isMixed: Bool { areas.count > 1 }

    /// Favorito (rodada 7a, item 52): é o mesmo "fixar" de antes. O coração e o alfinete são a mesma coisa:
    /// as regras automáticas não mexem no mural.
    public var isFavorite: Bool {
        get { isPinned }
        set { isPinned = newValue }
    }

    /// O máximo de áreas num mural misturado: uma por foto do maior formato (rodada 10; antes, 3).
    public static let maxAreas = BoardLayout.nine.photoCount

    public init(
        id: UUID = UUID(),
        layout: BoardLayout,
        photos: [PhotoRef],
        goalIDs: [UUID],
        affirmation: String? = nil,
        createdOn: DayKey,
        isPinned: Bool = false,
        isHidden: Bool = false,
        title: String? = nil,
        area: LifeArea? = nil,
        areas: [LifeArea] = []
    ) {
        self.id = id
        self.layout = layout
        self.photos = photos
        self.goalIDs = goalIDs
        self.affirmation = affirmation
        self.createdOn = createdOn
        self.isPinned = isPinned
        self.isHidden = isHidden
        self.title = title
        self.areas = Board.cleanAreas(areas.isEmpty ? (area.map { [$0] } ?? []) : areas)
    }

    /// Sem repetir e até o máximo, na ordem dada.
    public static func cleanAreas(_ areas: [LifeArea]) -> [LifeArea] {
        var seen = Set<LifeArea>()
        return Array(areas.filter { seen.insert($0).inserted }.prefix(maxAreas))
    }

    private enum CodingKeys: String, CodingKey {
        case id, layout, photos, goalIDs, affirmation, createdOn, isPinned, isHidden, title, areas
        /// O nome antigo (rodada 6b): uma área só.
        case area
    }

    /// Migração (rodada 7a): mural com `area` vira `areas: [area]`; mural sem nenhuma fica com `[]`.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let old = try c.decodeIfPresent(LifeArea.self, forKey: .area)
        let areas = try c.decodeIfPresent([LifeArea].self, forKey: .areas)
        self.init(id: try c.decode(UUID.self, forKey: .id),
                  layout: try c.decode(BoardLayout.self, forKey: .layout),
                  photos: try c.decode([PhotoRef].self, forKey: .photos),
                  goalIDs: try c.decodeIfPresent([UUID].self, forKey: .goalIDs) ?? [],
                  affirmation: try c.decodeIfPresent(String.self, forKey: .affirmation),
                  createdOn: try c.decode(DayKey.self, forKey: .createdOn),
                  isPinned: try c.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false,
                  isHidden: try c.decodeIfPresent(Bool.self, forKey: .isHidden) ?? false,
                  title: try c.decodeIfPresent(String.self, forKey: .title),
                  areas: areas ?? old.map { [$0] } ?? [])
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(layout, forKey: .layout)
        try c.encode(photos, forKey: .photos)
        try c.encode(goalIDs, forKey: .goalIDs)
        try c.encodeIfPresent(affirmation, forKey: .affirmation)
        try c.encode(createdOn, forKey: .createdOn)
        try c.encode(isPinned, forKey: .isPinned)
        try c.encode(isHidden, forKey: .isHidden)
        try c.encodeIfPresent(title, forKey: .title)
        try c.encode(areas, forKey: .areas)
        // A principal também com o nome antigo: um widget ainda na versão anterior continua lendo.
        try c.encodeIfPresent(areas.first, forKey: .area)
    }

    /// A "composição" do mural: layout, fotos (sem importar a ordem) e afirmação.
    /// Dois murais com a mesma composição contam como o mesmo para a regra de não repetir.
    public var compositionKey: String {
        let photoPart = photos.map(\.id).sorted().joined(separator: ",")
        return "\(layout.rawValue)|\(photoPart)|\(affirmation ?? "")"
    }

    /// Quantas fotos de cada área o mural tem.
    public var photoCountByArea: [LifeArea: Int] {
        var result: [LifeArea: Int] = [:]
        for photo in photos { result[photo.area, default: 0] += 1 }
        return result
    }
}
