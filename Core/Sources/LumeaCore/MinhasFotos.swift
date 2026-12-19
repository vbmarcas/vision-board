import Foundation

/// De onde vêm as fotos dos murais (rodada 6b, item 44). Textos do Redator em
/// docs/copy/AJUSTES_FOTOS_E_MURAIS.md.
public enum BoardPhotoChoice: String, Codable, Sendable, CaseIterable {
    /// "Fotos do Lumea e as minhas": as da pessoa primeiro na área delas, as do pacote completam (padrão).
    case mixed
    /// "Só as minhas fotos": nunca as do pacote.
    case onlyMine
}

/// A regra de "Só as minhas fotos":
/// 1. Cada área usa as fotos da pessoa dessa área.
/// 2. Área sem foto da pessoa usa as fotos dela das outras áreas.
/// 3. Sem nenhuma foto da pessoa com área, os gradientes. Nunca as fotos do pacote.
/// 4. Com poucas fotos, o mural repete as que há (`repeatsToFill`), sem sair menor e sem falhar.
/// As fotos "Sem área" não entram em mural automático, como na 5a.
public enum MyPhotosOnly {
    /// O menor mural tem 4 fotos (BoardLayout.four). Abaixo disso, o aviso "Poucas fotos por enquanto".
    public static var fewPhotosThreshold: Int { BoardLayout.four.photoCount }

    /// As fotos da pessoa que podem ir para um mural (as que têm área).
    public static func usable(_ photos: [UserPhoto]) -> [UserPhoto] { photos.filter { $0.area != nil } }

    /// A opção só liga com ao menos uma foto importada com área.
    public static func canTurnOn(_ photos: [UserPhoto]) -> Bool { !usable(photos).isEmpty }

    /// Mostra "Poucas fotos por enquanto": a opção ligada e menos fotos que o menor mural.
    public static func fewPhotos(_ photos: [UserPhoto]) -> Bool {
        let count = usable(photos).count
        return count > 0 && count < fewPhotosThreshold
    }

    /// As fotos de cada área pela regra (itens 1 e 2). Vazio quando a pessoa não tem foto com área.
    public static func photosByArea(_ photos: [UserPhoto]) -> [LifeArea: [String]] {
        let mine = usable(photos)
        guard !mine.isEmpty else { return [:] }
        let all = mine.map(\.photoID)
        var result: [LifeArea: [String]] = [:]
        for area in LifeArea.allCases {
            let own = mine.filter { $0.area == area }.map(\.photoID)
            result[area] = own.isEmpty ? all : own
        }
        return result
    }

    /// Remonta os murais que já existem (não fixados): cada quadro com foto do pacote ganha uma foto da
    /// pessoa pela regra; sem foto da pessoa, um gradiente da área. Quadro que já é dela não muda.
    /// Sempre a mesma troca para o mesmo mural.
    public static func remount(_ boards: [Board], catalog: PhotoCatalog) -> [Board] {
        let hasUserPhotos = LifeArea.allCases.contains { area in
            catalog.photos(in: area).contains { PhotoSource(photoID: $0.id).isUser }
        }
        return boards.map { board in
            guard !board.isPinned else { return board }
            var board = board
            for index in board.photos.indices {
                let photo = board.photos[index]
                switch PhotoSource(photoID: photo.id) {
                case .user: continue
                case .placeholder where !hasUserPhotos: continue // gradiente fica gradiente
                default: break
                }
                let options = catalog.photos(in: photo.area).map(\.id)
                guard !options.isEmpty else { continue }
                let inBoard = Set(board.photos.map(\.id))
                let fresh = options.filter { !inBoard.contains($0) }
                let pool = fresh.isEmpty ? options : fresh
                let pick = pool[Int(StableHash.fnv1a("\(board.id.uuidString)|\(index)|so-minhas") % UInt64(pool.count))]
                board.photos[index] = PhotoRef(id: pick, area: photo.area)
            }
            return board
        }
    }
}

extension SubthemeCatalog {
    /// O catálogo do motor pela escolha da pessoa. Com "Só as minhas fotos", só as fotos dela pela regra
    /// de `MyPhotosOnly` ou, sem nenhuma, os gradientes (`gradients`); as do pacote nunca entram.
    public func withUserPhotos(_ photos: [UserPhoto], choice: BoardPhotoChoice,
                               gradients: SubthemeCatalog = DemoContent.subthemeCatalog) -> SubthemeCatalog {
        guard choice == .onlyMine else { return withUserPhotos(photos) }
        let mine = MyPhotosOnly.photosByArea(photos)
        guard !mine.isEmpty else {
            var plain = gradients
            plain.userPhotosByArea = [:]
            return plain
        }
        return SubthemeCatalog([:], userPhotosByArea: mine, repeatsToFill: true)
    }
}
