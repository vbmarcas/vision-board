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
    /// A área do mural (rodada 6b, item 47): todas as fotos são dela. `nil` em murais antigos, que o app
    /// conserta uma vez ao abrir (`AreaBoards.repair`).
    public var area: LifeArea?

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
        area: LifeArea? = nil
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
        self.area = area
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
