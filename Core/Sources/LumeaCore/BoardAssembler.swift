import Foundation

/// Pedido de montagem de um mural novo (§3 de PRODUTO_OBJETIVO_E_MECANICA.md).
public struct BoardAssemblyRequest: Sendable {
    public var goals: [Goal]
    /// Área do foco do mês. Ocupa cerca de metade das fotos.
    public var focusArea: LifeArea?
    public var layout: BoardLayout
    public var catalog: PhotoCatalog
    public var createdOn: DayKey
    public var affirmation: String?
    /// Fotos que é melhor não repetir (ex.: as dos outros murais da reserva). Só são usadas se faltar foto.
    public var avoidPhotoIDs: Set<String>
    /// Área que precisa aparecer (ex.: a da meta nova), com cerca de 1/4 das fotos.
    public var requiredArea: LifeArea?
    /// Semente do sorteio: mesma semente, mesmo mural.
    public var seed: UInt64

    public init(
        goals: [Goal],
        focusArea: LifeArea?,
        layout: BoardLayout,
        catalog: PhotoCatalog,
        createdOn: DayKey,
        affirmation: String? = nil,
        avoidPhotoIDs: Set<String> = [],
        requiredArea: LifeArea? = nil,
        seed: UInt64
    ) {
        self.goals = goals
        self.focusArea = focusArea
        self.layout = layout
        self.catalog = catalog
        self.createdOn = createdOn
        self.affirmation = affirmation
        self.avoidPhotoIDs = avoidPhotoIDs
        self.requiredArea = requiredArea
        self.seed = seed
    }
}

/// Resultado da montagem.
public struct BoardAssembly: Sendable, Equatable {
    public var board: Board
    public var requestedLayout: BoardLayout
    /// `true` quando o catálogo não tinha fotos para o layout pedido e o mural saiu menor.
    public var usedSmallerLayout: Bool { board.layout != requestedLayout }
}

public enum BoardAssemblyFailure: Error, Sendable, Equatable {
    /// O catálogo das áreas envolvidas tem menos fotos que o menor layout (4).
    case notEnoughPhotos(available: Int, minimum: Int)
}

/// Monta um mural novo a partir das metas, do foco do mês, do layout e do catálogo de fotos.
///
/// Regras:
/// - Áreas envolvidas: a do foco do mês e as das metas. Sem metas e sem foco, vale todo o catálogo.
/// - A área do foco fica com metade das fotos (arredondando para cima: 2 de 4, 3 de 6, 5 de 9),
///   mesmo se não houver meta nela: o foco é escolha da pessoa para o mês.
/// - `requiredArea` (meta nova) fica com 1/4 arredondado para cima (1 de 4, 2 de 6, 3 de 9).
/// - O resto vai para as outras áreas das metas, sorteadas pelo peso do ranking, uma de cada
///   antes de repetir área.
/// - Se faltar foto numa área, o quadro vai para outra área envolvida.
/// - Na área, as fotos da própria pessoa (`user:`) vêm primeiro; as do pacote completam.
/// - Se as áreas envolvidas não têm fotos para o layout, o mural sai no maior layout que cabe
///   (9 → 6 → 4). Abaixo de 4 fotos, falha com o motivo.
/// - As metas do mural são as que têm ao menos uma foto da sua área no mural.
public enum BoardAssembler {
    public static func assemble(_ request: BoardAssemblyRequest) -> Result<BoardAssembly, BoardAssemblyFailure> {
        var rng = SeededRandom(seed: request.seed)

        // 1. Áreas envolvidas e fotos disponíveis em cada uma (sorteadas, as "evitadas" por último).
        var involved = Set(request.goals.map(\.area))
        if let focus = request.focusArea { involved.insert(focus) }
        if let required = request.requiredArea { involved.insert(required) }
        if involved.isEmpty { involved = Set(LifeArea.allCases) }

        var available: [LifeArea: [PhotoRef]] = [:]
        for area in involved.sorted() {
            let photos = request.catalog.photos(in: area)
            // As fotos da própria pessoa vêm antes de todas as outras na área dela (rodada 5a), mesmo já
            // usadas em outro mural; as do pacote só completam o que faltar.
            let mine = photos.filter { PhotoSource(photoID: $0.id).isUser }
            let others = photos.filter { !PhotoSource(photoID: $0.id).isUser }
            let fresh = others.filter { !request.avoidPhotoIDs.contains($0.id) }
            let used = others.filter { request.avoidPhotoIDs.contains($0.id) }
            let mineFresh = mine.filter { !request.avoidPhotoIDs.contains($0.id) }
            let mineUsed = mine.filter { request.avoidPhotoIDs.contains($0.id) }
            let ordered = rng.shuffled(mineFresh) + rng.shuffled(mineUsed) + rng.shuffled(fresh) + rng.shuffled(used)
            if !ordered.isEmpty { available[area] = ordered }
        }
        // "Só as minhas fotos" (rodada 6b): com menos fotos que o mural pede, cada área repete as suas até
        // completar o layout pedido (o mural nunca sai menor nem falha por isso).
        if request.catalog.repeatsToFill {
            let n = request.layout.photoCount
            if available.values.reduce(0, { $0 + $1.count }) < n {
                for (area, list) in available where list.count < n {
                    available[area] = (0..<n).map { list[$0 % list.count] }
                }
            }
        }
        let capacity = available.values.reduce(0) { $0 + $1.count }

        // 2. Layout: o pedido ou o maior que cabe no catálogo.
        guard let layout = BoardLayout.allCases.sorted(by: >)
            .first(where: { $0 <= request.layout && $0.photoCount <= capacity })
        else {
            return .failure(.notEnoughPhotos(available: capacity, minimum: BoardLayout.four.photoCount))
        }
        let n = layout.photoCount

        // 3. Quadros por área.
        var chosen: [PhotoRef] = []
        func take(_ area: LifeArea, _ count: Int) {
            guard count > 0, var list = available[area] else { return }
            let k = min(count, list.count)
            chosen += list.prefix(k)
            list.removeFirst(k)
            available[area] = list.isEmpty ? nil : list
        }

        if let focus = request.focusArea {
            take(focus, (n + 1) / 2)
        }
        if let required = request.requiredArea, required != request.focusArea {
            take(required, (n + 3) / 4)
        }

        // Outras áreas das metas, pelo peso do ranking, uma de cada antes de repetir.
        let areaWeights = GoalRanking.areaWeights(request.goals)
        var round: Set<LifeArea> = []
        while chosen.count < n {
            let others = available.keys.filter { $0 != request.focusArea && areaWeights[$0] != nil }.sorted()
            if others.isEmpty { break }
            var candidates = others.filter { !round.contains($0) }
            if candidates.isEmpty {
                round.removeAll()
                candidates = others
            }
            let weights = candidates.map { areaWeights[$0]! }
            let area = candidates[rng.weightedIndex(weights)!]
            round.insert(area)
            take(area, 1)
        }
        // Sobrou quadro: completa com qualquer área envolvida, foco primeiro.
        while chosen.count < n {
            let order = available.keys.sorted { a, b in
                if (a == request.focusArea) != (b == request.focusArea) { return a == request.focusArea }
                return a < b
            }
            guard let area = order.first else { break }
            take(area, n - chosen.count)
        }

        // 4. Mural.
        let photos = rng.shuffled(chosen)
        let areasInBoard = Set(photos.map(\.area))
        let goalIDs = GoalRanking.ordered(request.goals).filter { areasInBoard.contains($0.area) }.map(\.id)
        let id = UUID(seed: request.seed)
        let board = Board(
            id: id, layout: layout, photos: photos, goalIDs: goalIDs,
            affirmation: request.affirmation, createdOn: request.createdOn
        )
        return .success(BoardAssembly(board: board, requestedLayout: request.layout))
    }
}

extension UUID {
    /// UUID determinístico a partir de uma semente (versão 4 nos bits, conteúdo do sorteio).
    /// Garante que o mesmo pedido de montagem dá o mesmo mural, inclusive o id.
    init(seed: UInt64) {
        var rng = SeededRandom(seed: seed ^ 0x4C55_4D45_4142_4F41) // "LUMEABOA"
        let a = rng.next(), b = rng.next()
        var bytes = [UInt8](repeating: 0, count: 16)
        for i in 0..<8 {
            bytes[i] = UInt8(truncatingIfNeeded: a >> (8 * UInt64(i)))
            bytes[8 + i] = UInt8(truncatingIfNeeded: b >> (8 * UInt64(i)))
        }
        bytes[6] = (bytes[6] & 0x0F) | 0x40
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        self.init(uuid: (bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
                         bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]))
    }
}
