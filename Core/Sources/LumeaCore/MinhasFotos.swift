import Foundation

/// De onde vêm as fotos dos murais (rodada 6b, item 44). Textos do Redator em
/// docs/copy/AJUSTES_FOTOS_E_MURAIS.md.
public enum BoardPhotoChoice: String, Codable, Sendable, CaseIterable {
    /// "Fotos do Lumea e as minhas": as da pessoa primeiro na área delas, as do pacote completam (padrão).
    case mixed
    /// "Só as minhas fotos": nunca as do pacote.
    case onlyMine

    /// Item 71: a pergunta "Nos seus murais", feita quando ela escolhe fotos, já vem marcada pelo que ela tem:
    /// com 9 fotos ou mais dela, "Só as minhas"; com menos, "As minhas e as do Lumea".
    public static let enoughForOnlyMine = 9
    public static func suggested(ownPhotos: Int) -> BoardPhotoChoice {
        ownPhotos >= enoughForOnlyMine ? .onlyMine : .mixed
    }
}

/// A regra de "Só as minhas fotos" (item 44, com a mudança do item 47):
/// 1. Cada área usa só as fotos da pessoa dessa área. Nunca foto de outra área, nunca do pacote,
///    nunca gradiente.
/// 2. Área sem foto dela: o mural dessa área não é criado (o aviso com "Importar um álbum" fica no lugar).
/// 3. Item 71 (decisão 51): nunca repete foto. Com poucas fotos, o mural sai menor (9, 6, 4); com menos de 4
///    para as áreas dele, não é criado e a tela diz quantas faltam. (`repeatsToFill` ficou com o nome antigo e
///    hoje só quer dizer "Só as minhas fotos": nada mais repete.)
/// As fotos "Sem área" nunca entram em mural.
public enum MyPhotosOnly {
    /// O menor mural tem 4 fotos (BoardLayout.four). Abaixo disso, o aviso "Poucas fotos por enquanto".
    public static var fewPhotosThreshold: Int { BoardLayout.four.photoCount }

    /// As fotos da pessoa que podem ir para um mural (as que têm área).
    public static func usable(_ photos: [UserPhoto]) -> [UserPhoto] { photos.filter { $0.area != nil } }

    /// A opção só liga com fotos para o menor mural (4, com área): com menos, nenhum mural sairia só com as dela.
    public static func canTurnOn(_ photos: [UserPhoto]) -> Bool { usable(photos).count >= fewPhotosThreshold }

    /// Por que "Só as minhas" não liga agora.
    public enum Blocker: Equatable, Sendable {
        /// Ela ainda não trouxe nenhuma.
        case noPhotos
        /// Trouxe, mas estão sem área.
        case withoutArea
        /// Tem algumas com área; faltam estas para o menor mural.
        case few(missing: Int)
    }

    /// `nil`: pode ligar.
    public static func blocker(_ photos: [UserPhoto]) -> Blocker? {
        if canTurnOn(photos) { return nil }
        if photos.isEmpty { return .noPhotos }
        let count = usable(photos).count
        return count == 0 ? .withoutArea : .few(missing: fewPhotosThreshold - count)
    }

    /// Mostra "Poucas fotos por enquanto": a opção ligada e menos fotos que o menor mural.
    public static func fewPhotos(_ photos: [UserPhoto]) -> Bool {
        let count = usable(photos).count
        return count > 0 && count < fewPhotosThreshold
    }

    /// As fotos de cada área, só as da própria área. A área sem foto dela fica de fora.
    /// Rodada 7a: a foto com 2ª área (item 54) também vale nela, depois das que são só dela.
    public static func photosByArea(_ photos: [UserPhoto]) -> [LifeArea: [String]] {
        usable(photos).photoIDsByArea()
    }

    /// Remonta os murais que já existem (não fixados): cada quadro com foto do pacote ganha uma foto da
    /// pessoa da mesma área que ainda não esteja no mural. Quadro que já é dela não muda.
    /// Item 71: sem foto nova dela para o quadro, ele sai e o mural fica num formato menor (9, 6, 4) só com as
    /// dela; com menos de 4 dela, o mural fica como está e sai da troca do dia (`AreaBoards.eligible`).
    /// Sempre a mesma troca para o mesmo mural.
    public static func remount(_ boards: [Board], catalog: PhotoCatalog) -> [Board] {
        let hasUserPhotos = LifeArea.allCases.contains { area in
            catalog.photos(in: area).contains { PhotoSource(photoID: $0.id).isUser }
        }
        return boards.map { board in
            guard !board.isPinned else { return board }
            let original = board
            var board = board
            var emptied: [Int] = []
            for index in board.photos.indices {
                let photo = board.photos[index]
                switch PhotoSource(photoID: photo.id) {
                case .user: continue
                case .placeholder where !hasUserPhotos: continue // gradiente fica gradiente
                default: break
                }
                let inBoard = Set(board.photos.map(\.id))
                let pool = catalog.photos(in: photo.area).map(\.id).filter { !inBoard.contains($0) }
                guard !pool.isEmpty else { emptied.append(index); continue }
                let pick = pool[Int(StableHash.fnv1a("\(board.id.uuidString)|\(index)|so-minhas") % UInt64(pool.count))]
                board.photos[index] = PhotoRef(id: pick, area: photo.area)
            }
            guard !emptied.isEmpty, hasUserPhotos else { return board }
            let kept = board.photos.enumerated().filter { !emptied.contains($0.offset) }.map(\.element)
                .filter { PhotoSource(photoID: $0.id).isUser }
            guard let smaller = BoardLayout.allCases.sorted(by: >).first(where: { $0.photoCount <= kept.count }) else {
                return original
            }
            board.layout = smaller
            board.photos = Array(kept.prefix(smaller.photoCount))
            return board
        }
    }
}

extension SubthemeCatalog {
    /// O catálogo do motor pela escolha da pessoa. Com "Só as minhas fotos", só as fotos dela, cada uma
    /// na sua área; as do pacote e os gradientes nunca entram.
    public func withUserPhotos(_ photos: [UserPhoto], choice: BoardPhotoChoice) -> SubthemeCatalog {
        guard choice == .onlyMine else { return withUserPhotos(photos) }
        return SubthemeCatalog([:], userPhotosByArea: MyPhotosOnly.photosByArea(photos), repeatsToFill: true,
                               faithChoice: faithChoice, userPhotoSubthemes: photos.subthemesByPhotoID())
    }
}
