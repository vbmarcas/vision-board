import Foundation

/// De onde vem uma foto do mural, pelo id guardado no mural (rodada 5a, decisões 43 e 44).
/// - `pack:<id do manifest>`: foto do pacote embutido no app (`Resources/Imagens/manifest.json`);
/// - `user:<uuid>`: foto que a própria pessoa escolheu no seletor do iPhone;
/// - o resto: gradiente desenhado no app (`DemoContent`), usado onde o pacote ainda não tem foto.
public enum PhotoSource: Equatable, Sendable {
    case pack(String)
    case user(UUID)
    case placeholder

    public static let packPrefix = "pack:"
    public static let userPrefix = "user:"

    public init(photoID: String) {
        if photoID.hasPrefix(Self.packPrefix) {
            self = .pack(String(photoID.dropFirst(Self.packPrefix.count)))
        } else if photoID.hasPrefix(Self.userPrefix), let id = UUID(uuidString: String(photoID.dropFirst(Self.userPrefix.count))) {
            self = .user(id)
        } else {
            self = .placeholder
        }
    }

    public static func packPhotoID(_ manifestID: String) -> String { packPrefix + manifestID }
    public static func userPhotoID(_ id: UUID) -> String { userPrefix + id.uuidString }

    public var isUser: Bool { if case .user = self { true } else { false } }
}

/// Um item do `manifest.json` do pacote de imagens (pedidos/PESQUISADOR.md, P3a).
public struct ImagePackItem: Codable, Sendable, Equatable, Identifiable {
    public var id: String
    public var area: String
    public var subtema: String
    public var arquivo: String
    public var fonte: String?
    public var autor: String?
    public var pagina: String?
    public var licenca: String?
    public var numeroNoPiloto: String?
    /// O lugar reconhecível na foto (rodada 8b): um id de `lugares.json`, `neve` ou `aurora`. `nil`: nenhum.
    public var lugar: String?
    /// Outros subtemas em que a foto também serve (rodada 8b): a estrada é "Liberdade" e também "Carro".
    public var tambem: [String]?
    /// O assunto exato da foto (rodada 10): `corrida`, `natacao`, `cabelo`. Uma foto pode ter mais de um; `nil`: serve ao
    /// subtema inteiro. A meta usa primeiro as do assunto dela (`GoalPhotos`).
    public var assuntos: [String]?

    public init(id: String, area: String, subtema: String, arquivo: String, fonte: String? = nil, autor: String? = nil,
                pagina: String? = nil, licenca: String? = nil, numeroNoPiloto: String? = nil, lugar: String? = nil,
                tambem: [String]? = nil, assuntos: [String]? = nil) {
        self.id = id
        self.area = area
        self.subtema = subtema
        self.arquivo = arquivo
        self.fonte = fonte
        self.autor = autor
        self.pagina = pagina
        self.licenca = licenca
        self.numeroNoPiloto = numeroNoPiloto
        self.lugar = lugar
        self.tambem = tambem
        self.assuntos = assuntos
    }

    /// Id completo do subtema (`health_body.food`). Aceita o subtema curto ou já completo.
    public var subthemeID: String { subtema.contains(".") ? subtema : "\(area).\(subtema)" }

    /// O id da foto como ele fica guardado no mural.
    public var photoID: String { PhotoSource.packPhotoID(id) }

    /// Pinturas de museu (Fé): a licença diz domínio público.
    public var isPublicDomain: Bool {
        let folded = (licenca ?? "").folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
        return folded.contains("dominio publico") || folded.contains("public domain") || folded.contains("cc0")
            || folded.contains("pdm")
    }
}

/// O pacote de imagens embutido. O manifest é a única lista: área nova é só acrescentar fotos e itens.
public struct ImagePack: Sendable, Equatable {
    /// Só os itens válidos (subtema da lista do contrato, área igual à do subtema, id e arquivo sem repetir).
    public private(set) var items: [ImagePackItem]
    private var byPhotoID: [String: ImagePackItem]

    public static let empty = ImagePack(items: [])

    public init(items: [ImagePackItem]) {
        var seenIDs = Set<String>(), seenFiles = Set<String>()
        var valid: [ImagePackItem] = []
        for item in items {
            guard let sub = ImageSubthemes.subtheme(id: item.subthemeID), sub.area.rawValue == item.area,
                  !item.id.isEmpty, !item.arquivo.isEmpty,
                  seenIDs.insert(item.id).inserted, seenFiles.insert(item.arquivo).inserted
            else { continue }
            valid.append(item)
        }
        self.items = valid
        self.byPhotoID = Dictionary(uniqueKeysWithValues: valid.map { ($0.photoID, $0) })
    }

    /// Lê o manifest: uma lista de itens, ou um objeto com a lista em `itens`, `fotos` ou `items`.
    /// Manifest ausente ou ilegível vira pacote vazio (os murais seguem com os gradientes, sem erro).
    public static func decode(_ data: Data) -> ImagePack {
        let decoder = JSONDecoder()
        // Item 72a: as fotos que mudaram de área (PackRetag) já entram com a área nova.
        if let list = try? decoder.decode([ImagePackItem].self, from: data) { return ImagePack(items: PackRetag.apply(list)) }
        struct Wrapped: Decodable {
            var itens: [ImagePackItem]?
            var fotos: [ImagePackItem]?
            var items: [ImagePackItem]?
        }
        if let wrapped = try? decoder.decode(Wrapped.self, from: data) {
            return ImagePack(items: PackRetag.apply(wrapped.itens ?? wrapped.fotos ?? wrapped.items ?? []))
        }
        return .empty
    }

    public var isEmpty: Bool { items.isEmpty }

    public func item(photoID: String) -> ImagePackItem? { byPhotoID[photoID] }

    /// Ids das fotos do subtema, na ordem do manifest; depois, as de outros subtemas que também servem (`tambem`).
    public func photoIDs(subtheme: String) -> [String] {
        items.filter { $0.subthemeID == subtheme }.map(\.photoID)
            + items.filter { $0.subthemeID != subtheme && ($0.tambem ?? []).contains(subtheme) }.map(\.photoID)
    }

    /// O catálogo por subtema que o motor usa: as fotos do pacote onde houver; onde não houver,
    /// as do `fallback` (os gradientes de hoje).
    public func catalog(fallback: SubthemeCatalog) -> SubthemeCatalog {
        var map: [String: [String]] = [:]
        for sub in ImageSubthemes.all {
            let pack = photoIDs(subtheme: sub.id)
            // Item 72a: subtema sem foto própria, mas com fotos emprestadas no pacote, fica vazio aqui; o
            // empréstimo entra no catálogo (`ImageSubthemes.withStandIns`) no lugar do gradiente.
            let borrows = (ImageSubthemes.standIns[sub.id] ?? []).contains { !photoIDs(subtheme: $0).isEmpty }
            map[sub.id] = !pack.isEmpty ? pack : borrows ? [] : (fallback.photosBySubtheme[sub.id] ?? [])
        }
        let places = Dictionary(items.compactMap { item in item.lugar.map { (item.photoID, $0) } }, uniquingKeysWith: { a, _ in a })
        var topics: [String: [String]] = [:]
        for item in items { for topic in item.assuntos ?? [] { topics[topic, default: []].append(item.photoID) } }
        return SubthemeCatalog(map, userPhotosByArea: fallback.userPhotosByArea, places: places, photosByTopic: topics)
    }

    /// A lista dos créditos: na ordem das áreas, dos subtemas e do manifest.
    public var credits: [ImagePackItem] {
        let areaOrder = Dictionary(uniqueKeysWithValues: LifeArea.allCases.enumerated().map { ($1.rawValue, $0) })
        let subOrder = Dictionary(uniqueKeysWithValues: ImageSubthemes.all.enumerated().map { ($1.id, $0) })
        return items.enumerated().sorted { a, b in
            let ka = (areaOrder[a.element.area] ?? 99, subOrder[a.element.subthemeID] ?? 999, a.offset)
            let kb = (areaOrder[b.element.area] ?? 99, subOrder[b.element.subthemeID] ?? 999, b.offset)
            return ka < kb
        }.map(\.element)
    }

    /// Os créditos por área (a tela "Créditos das imagens"): só as áreas que têm foto, na ordem das áreas.
    public var creditSections: [ImageCreditSection] {
        let all = credits
        return LifeArea.allCases.compactMap { area in
            let items = all.filter { $0.area == area.rawValue }
            return items.isEmpty ? nil : ImageCreditSection(area: area, items: items)
        }
    }

    /// Troca os gradientes dos murais já guardados pelas fotos do pacote (mesmo subtema; senão, mesma área).
    /// Sempre a mesma troca para o mesmo mural, sem foto repetida no mural. Foto da pessoa e foto do
    /// pacote não mudam. Onde o pacote ainda não tem foto, o gradiente fica.
    public func replacingPlaceholders(in boards: [Board], catalog: SubthemeCatalog = DemoContent.subthemeCatalog) -> [Board] {
        guard !isEmpty else { return boards }
        var subthemeOfPlaceholder: [String: String] = [:]
        for (sub, ids) in catalog.photosBySubtheme { for id in ids { subthemeOfPlaceholder[id] = sub } }
        return boards.map { board in
            var board = board
            var inBoard = Set(board.photos.map(\.id))
            for index in board.photos.indices {
                let photo = board.photos[index]
                guard case .placeholder = PhotoSource(photoID: photo.id) else { continue }
                var candidates = subthemeOfPlaceholder[photo.id].map { photoIDs(subtheme: $0) } ?? []
                candidates.removeAll { inBoard.contains($0) }
                if candidates.isEmpty {
                    // Mesma área, sem Fé (a regra da Fé vale para o mural todo).
                    candidates = items.filter { $0.area == photo.area.rawValue && $0.subthemeID != "spirituality.faith" }
                        .map(\.photoID).filter { !inBoard.contains($0) }
                }
                guard !candidates.isEmpty else { continue }
                let pick = candidates[Int(StableHash.fnv1a("\(board.id.uuidString)|\(index)|\(photo.id)") % UInt64(candidates.count))]
                inBoard.insert(pick)
                board.photos[index] = PhotoRef(id: pick, area: photo.area)
            }
            return board
        }
    }
}

/// Os créditos de uma área, na ordem do manifest.
public struct ImageCreditSection: Sendable, Equatable, Identifiable {
    public var area: LifeArea
    public var items: [ImagePackItem]
    public var id: String { area.rawValue }
}

/// Uma foto da própria pessoa (item 35). A imagem fica num arquivo do app; aqui só o id e a área.
public struct UserPhoto: Codable, Sendable, Equatable, Identifiable {
    public var id: UUID
    /// `nil` = "Sem área": não entra em mural automático.
    public var area: LifeArea?
    public var addedOn: DayKey
    /// Marca do arquivo original escolhido, para avisar quando a mesma foto é escolhida de novo.
    public var sourceHash: String?
    /// O id da foto no álbum do iPhone, quando veio de um álbum importado (rodada 6).
    public var assetID: String?
    /// Rodada 7a, item 54: a 2ª área, quando duas ficaram perto (casal viajando: Amor e Viagens). A foto
    /// entra também nos murais dela, depois das fotos que são só dessa área.
    public var secondaryArea: LifeArea?
    /// O subtema mais provável (`career.study`), quando o motor soube dizer.
    public var subthemeID: String?
    /// As 3 áreas mais prováveis, para "Organizar fotos" (item 55) quando o motor ficou sem certeza.
    public var likelyAreas: [LifeArea]?
    /// Quem deu a área: `.manual` é escolha dela e nunca muda sozinha; `nil` em fotos de antes da rodada 7a.
    public var areaSource: PhotoAreaLayer?

    public init(id: UUID = UUID(), area: LifeArea?, addedOn: DayKey, sourceHash: String? = nil, assetID: String? = nil,
                secondaryArea: LifeArea? = nil, subthemeID: String? = nil, likelyAreas: [LifeArea]? = nil,
                areaSource: PhotoAreaLayer? = nil) {
        self.id = id
        self.area = area
        self.addedOn = addedOn
        self.sourceHash = sourceHash
        self.assetID = assetID
        self.secondaryArea = secondaryArea
        self.subthemeID = subthemeID
        self.likelyAreas = likelyAreas
        self.areaSource = areaSource
    }

    public var photoID: String { PhotoSource.userPhotoID(id) }

    /// A área foi escolhida por ela (no "Organizar fotos", na conferência ou em "Mudar área").
    public var isChosenByHand: Bool { areaSource == .manual }

    /// A foto pode entrar num mural da área: a principal ou a 2ª. "Sem área" nunca.
    public func belongs(to area: LifeArea) -> Bool {
        guard let main = self.area else { return false }
        return main == area || secondaryArea == area
    }

    /// Aplica o que o motor decidiu (item 54). Área escolhida por ela não muda.
    public mutating func apply(_ result: PhotoClassification) {
        guard !isChosenByHand else { return }
        area = result.area
        secondaryArea = result.area == nil ? nil : result.secondaryArea
        subthemeID = result.subthemeID
        likelyAreas = result.likelyAreas.isEmpty ? nil : result.likelyAreas
        areaSource = result.layer
    }

    /// Ela escolheu a área: vale para sempre (o motor não mexe mais), e a foto ensina o motor (item 54.3).
    public mutating func chooseByHand(_ area: LifeArea?) {
        self.area = area
        if secondaryArea == area { secondaryArea = nil }
        if area == nil { secondaryArea = nil }
        if let sub = subthemeID, ImageSubthemes.subtheme(id: sub)?.area != area { subthemeID = nil }
        areaSource = .manual
    }
}

extension Array where Element == UserPhoto {
    /// Os ids das fotos dela por área: primeiro as que são da área, depois as que têm a área como 2ª.
    public func photoIDsByArea() -> [LifeArea: [String]] {
        var result: [LifeArea: [String]] = [:]
        let photos = distinctImages
        for photo in photos { if let area = photo.area { result[area, default: []].append(photo.photoID) } }
        for photo in photos where photo.area != nil {
            if let second = photo.secondaryArea, second != photo.area { result[second, default: []].append(photo.photoID) }
        }
        return result
    }
}

extension Array where Element == UserPhoto {
    /// O subtema de cada foto dela, quando o motor soube dizer.
    public func subthemesByPhotoID() -> [String: String] {
        Dictionary(compactMap { photo in photo.subthemeID.map { (photo.photoID, $0) } }, uniquingKeysWith: { a, _ in a })
    }
}

extension Array where Element == UserPhoto {
    /// Uma por imagem (item 71): a mesma imagem trazida 2 vezes, com ids diferentes (o mesmo `sourceHash`), conta
    /// uma vez só, a primeira. Assim ela nunca aparece 2 vezes no mesmo mural.
    public var distinctImages: [UserPhoto] {
        var seen = Set<String>()
        return filter { photo in
            guard let hash = photo.sourceHash, !hash.isEmpty else { return true }
            return seen.insert(hash).inserted
        }
    }
}

extension SubthemeCatalog {
    /// O mesmo catálogo com as fotos da pessoa por área (as "Sem área" ficam de fora).
    public func withUserPhotos(_ photos: [UserPhoto]) -> SubthemeCatalog {
        SubthemeCatalog(photosBySubtheme, userPhotosByArea: photos.photoIDsByArea(), faithChoice: faithChoice, places: places,
                        userPhotoSubthemes: photos.subthemesByPhotoID(), photosByTopic: photosByTopic)
    }
}

/// As fotos da pessoa nos murais que já existem (item 35): "Usar nos murais" põe as fotos novas na hora,
/// e tirar uma foto do app troca o quadro dela por outra foto da mesma área.
public enum UserPhotoBoards {
    /// Põe cada foto nova da pessoa nos murais não fixados da área dela, no lugar de uma foto que não é dela.
    /// Mural fixado não muda (é escolha da pessoa). Foto "Sem área" não entra. Sempre a mesma troca.
    public static func place(_ photos: [UserPhoto], in boards: [Board]) -> [Board] {
        boards.map { board in
            guard !board.isPinned else { return board }
            var board = board
            for photo in photos {
                guard let area = photo.area, !board.photos.contains(where: { $0.id == photo.photoID }) else { continue }
                let slots = board.photos.indices.filter {
                    board.photos[$0].area == area && !PhotoSource(photoID: board.photos[$0].id).isUser
                }
                guard !slots.isEmpty else { continue }
                let slot = slots[Int(StableHash.fnv1a("\(board.id.uuidString)|\(photo.photoID)") % UInt64(slots.count))]
                board.photos[slot] = PhotoRef(id: photo.photoID, area: area)
            }
            return board
        }
    }

    /// Tira a foto de todos os murais (inclusive os fixados: a imagem deixou de existir). O quadro recebe
    /// outra foto da mesma área do catálogo, que ainda não esteja no mural.
    public static func remove(_ photoID: String, from boards: [Board], catalog: PhotoCatalog) -> [Board] {
        boards.map { board in
            var board = board
            for index in board.photos.indices where board.photos[index].id == photoID {
                let area = board.photos[index].area
                let inBoard = Set(board.photos.map(\.id))
                let candidates = catalog.photos(in: area).map(\.id).filter { !inBoard.contains($0) && $0 != photoID }
                // Item 71 (decisão 51): nunca repete uma foto do mural. Sem outra foto, o quadro fica como está.
                guard !candidates.isEmpty else { continue }
                let pick = candidates[Int(StableHash.fnv1a("\(board.id.uuidString)|\(index)|\(photoID)") % UInt64(candidates.count))]
                board.photos[index] = PhotoRef(id: pick, area: area)
            }
            return board
        }
    }
}
