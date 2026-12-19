import Foundation

/// O álbum do iPhone ligado ao app (rodada 6, decisão 46). Só o id e o nome: as fotos ficam no iPhone,
/// e o app guarda as cópias dele (UserPhoto).
public struct LinkedAlbum: Codable, Sendable, Equatable {
    /// `localIdentifier` do álbum no app Fotos.
    public var id: String
    public var title: String
    /// Quantas fotos o álbum tinha na última leitura (para a linha "Álbum ligado: Vision Board · 42 fotos").
    public var photoCount: Int

    public init(id: String, title: String, photoCount: Int) {
        self.id = id
        self.title = title
        self.photoCount = photoCount
    }
}

/// Uma foto de um álbum do iPhone, como o app a vê antes de copiar.
public struct AlbumAsset: Sendable, Equatable {
    public var id: String
    public var created: Date?

    public init(id: String, created: Date?) {
        self.id = id
        self.created = created
    }
}

/// O que importar de um álbum (rodada 6, item 41). A parte que não depende do iPhone, com testes.
public enum AlbumImport {
    /// Teto por álbum: acima disso, o app avisa e fica com as mais recentes.
    public static let maxPerAlbum = 300

    public struct Plan: Sendable, Equatable {
        /// Ids das fotos a copiar agora, da mais recente para a mais antiga.
        public var toImport: [String]
        /// Fotos do álbum que já estão no app.
        public var alreadyImported: Int
        /// Fotos que passaram do teto (as mais antigas): ficam de fora.
        public var overCap: Int
        /// Fotos que o app tem deste álbum e que saíram dele. **Não são apagadas** sem a pessoa pedir.
        public var removedFromAlbum: [UUID]
    }

    /// O álbum contra o que já foi importado: só as fotos novas, sem repetir, até o teto.
    /// - Ordem: a mais recente primeiro (sem data, no fim), e a ordem do álbum no empate.
    /// - O teto conta o álbum todo: ficam as `maxPerAlbum` mais recentes, já importadas ou não.
    public static func plan(album: [AlbumAsset], imported: [UserPhoto], cap: Int = maxPerAlbum) -> Plan {
        var seen = Set<String>()
        let unique = album.filter { seen.insert($0.id).inserted }
        let newestFirst = unique.enumerated().sorted { a, b in
            switch (a.element.created, b.element.created) {
            case let (x?, y?) where x != y: return x > y
            case (_?, nil): return true
            case (nil, _?): return false
            default: return a.offset < b.offset
            }
        }.map(\.element)
        let kept = Array(newestFirst.prefix(max(0, cap)))
        let known = Set(imported.compactMap(\.assetID))
        let inAlbum = Set(unique.map(\.id))
        return Plan(
            toImport: kept.map(\.id).filter { !known.contains($0) },
            alreadyImported: kept.filter { known.contains($0.id) }.count,
            overCap: max(0, unique.count - kept.count),
            removedFromAlbum: imported.filter { $0.assetID.map { !inAlbum.contains($0) } ?? false }.map(\.id))
    }
}

/// Evita a mesma foto duas vezes: pelo id no álbum ou pela marca do arquivo (`sourceHash`).
public struct PhotoDeduplicator: Sendable {
    private var assetIDs: Set<String>
    private var hashes: Set<String>

    public init(existing: [UserPhoto]) {
        assetIDs = Set(existing.compactMap(\.assetID))
        hashes = Set(existing.compactMap(\.sourceHash))
    }

    /// `true` se a foto é nova (e passa a contar como vista).
    public mutating func accept(assetID: String?, hash: String?) -> Bool {
        if let assetID, assetIDs.contains(assetID) { return false }
        if let hash, hashes.contains(hash) { return false }
        if let assetID { assetIDs.insert(assetID) }
        if let hash { hashes.insert(hash) }
        return true
    }
}

/// Algo com uma área só (foto da pessoa ou foto na conferência): a mudança em lote vale para os dois.
public protocol AreaAssignable: Identifiable where ID == UUID {
    var area: LifeArea? { get set }
}

extension UserPhoto: AreaAssignable {}

extension Array where Element: AreaAssignable {
    /// Muda a área de várias fotos de uma vez (cada foto tem uma área só, ou nenhuma).
    public func settingArea(_ area: LifeArea?, for ids: Set<UUID>) -> [Element] {
        map { item in
            guard ids.contains(item.id) else { return item }
            var item = item
            item.area = area
            return item
        }
    }

    /// A conferência mostra primeiro as "Sem área", para a pessoa resolver; o resto fica na ordem.
    public var noAreaFirst: [Element] {
        filter { $0.area == nil } + filter { $0.area != nil }
    }
}
