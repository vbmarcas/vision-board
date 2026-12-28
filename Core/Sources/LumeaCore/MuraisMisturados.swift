import Foundation

/// Rodada 7a, item 53 (decisão 48): gerar murais de uma ou várias áreas.
///
/// A folha "Gerar murais" escolhe 1 ou mais áreas (decisão 50; ou "Meu ano": todas as áreas com meta em andamento), quantos
/// (1, 3 ou 5, ou "Usar todas as minhas fotos", até 12) e o formato (automático, 4, 6 ou 9).
///
/// Regras (a 47 continua valendo para todo o resto):
/// - O mural só usa fotos das áreas escolhidas. Nunca área de fora, nunca "Sem área".
/// - As fotos se dividem entre as áreas do mural de forma equilibrada.
/// - A frase é de uma das áreas, alternando entre os murais. Essa área fica em 1º em `Board.areas`.
/// - As fotos dela que ainda não estão em nenhum mural vêm primeiro; depois as outras dela; o pacote só
///   completa o que faltar (no modo "Fotos do Lumea e as minhas"). Nenhuma foto dela repete entre os murais
///   novos antes de todas terem entrado.
/// - "Usar todas as minhas fotos": quantos murais forem precisos para usar todas as fotos dela das áreas,
///   até 12 (12 murais de 9 = 108 fotos; o que passar disso entra na próxima geração, que começa pelas que
///   ficaram de fora). Cada mural fica com as áreas que ainda têm foto dela para entrar.
/// - Nunca dois murais com as mesmas fotos (rodada 10): com poucas fotos dela, saem menos murais do que ela pediu.
/// - Muitas áreas ("Meu ano" com 6 metas): num mural só, cabem todas (até 9, uma por foto); em vários, cada um fica com até 4,
///   em rodízio, para todas aparecerem e cada mural continuar com cara de um tema.
public enum BoardGeneration {
    /// O máximo de murais de uma vez.
    public static let maxBoards = 12
    /// Com vários murais, até quantas áreas em cada um.
    public static let areasPerBoard = 4
    /// Os formatos do automático, em rodízio, para variar.
    public static let automaticLayouts: [BoardLayout] = [.six, .four, .nine]

    public enum Count: Sendable, Equatable {
        /// Tantos murais (1, 3 ou 5 na folha).
        case boards(Int)
        /// "Usar todas as minhas fotos" (até 12 murais).
        case allMyPhotos

        /// O padrão.
        public static let three = Count.boards(3)
        /// As opções da folha.
        public static let options = [1, 3, 5]
    }

    public enum LayoutChoice: Sendable, Hashable {
        /// Automático (padrão).
        case automatic
        case fixed(BoardLayout)
    }

    public struct Request: Sendable {
        public var areas: [LifeArea]
        public var count: Count
        public var layout: LayoutChoice
        public var goals: [Goal]
        /// O catálogo do motor já com as fotos dela pela escolha "Fotos dos murais" (`withUserPhotos(_:choice:)`).
        public var source: SubthemeCatalog
        /// Os murais que já existem (para saber quais fotos dela ainda não estão em mural).
        public var existingBoards: [Board]
        public var today: DayKey
        /// As frases de cada área, em ordem de preferência.
        public var affirmations: [LifeArea: [String]]
        public var seed: UInt64
        /// Item 64 (o primeiro mural do onboarding): o 1º mural é de 9 e se enche em ordem: as fotos dela da 1ª
        /// área, depois as da 2ª e da 3ª, e só então o pacote (na mesma ordem de áreas).
        public var firstBoardInOrder: Bool

        public init(areas: [LifeArea], count: Count = .three, layout: LayoutChoice = .automatic, goals: [Goal],
                    source: SubthemeCatalog, existingBoards: [Board], today: DayKey,
                    affirmations: [LifeArea: [String]] = [:], seed: UInt64, firstBoardInOrder: Bool = false) {
            self.firstBoardInOrder = firstBoardInOrder
            self.areas = areas
            self.count = count
            self.layout = layout
            self.goals = goals
            self.source = source
            self.existingBoards = existingBoards
            self.today = today
            self.affirmations = affirmations
            self.seed = seed
        }
    }

    public struct Outcome: Sendable, Equatable {
        public var boards: [Board]
        /// As áreas pedidas que ficaram sem foto (com "Só as minhas fotos"): nenhum mural usa essas áreas.
        public var areasWithoutPhotos: [LifeArea]
        /// Item 71: nenhum mural saiu porque as áreas têm menos de 4 fotos; quantas faltam para o menor (0: não faltou).
        public var missingPhotos: Int
        /// Quantos ficaram de fora porque sairiam com as mesmas fotos de outro.
        public var repeated: Int

        public init(boards: [Board], areasWithoutPhotos: [LifeArea], missingPhotos: Int = 0, repeated: Int = 0) {
            self.boards = boards
            self.areasWithoutPhotos = areasWithoutPhotos
            self.missingPhotos = missingPhotos
            self.repeated = repeated
        }
    }

    /// "Meu ano": as áreas que têm meta em andamento (nem concluída, nem pausada), na ordem das metas.
    /// `extra`: as áreas que ela escolheu no onboarding e ainda não têm meta (rodada 7b, tela 11). Vêm depois.
    public static func myYearAreas(_ goals: [Goal], extra: [LifeArea] = []) -> [LifeArea] {
        var result: [LifeArea] = []
        for goal in GoalRanking.ordered(Entitlements.ownGoals(goals).filter(GoalAgenda.isActive)) where !result.contains(goal.area) {
            result.append(goal.area)
        }
        for area in extra where !result.contains(area) { result.append(area) }
        return result
    }

    /// As áreas de cada mural: todas, quando cabem; senão, em rodízio, começando onde o mural anterior parou.
    public static func areaGroups(_ areas: [LifeArea], layouts: [BoardLayout]) -> [[LifeArea]] {
        guard !areas.isEmpty else { return [] }
        var next = 0
        return layouts.map { layout in
            let limit = min(layout.photoCount, layouts.count == 1 ? Board.maxAreas : areasPerBoard)
            guard areas.count > limit else { return areas }
            defer { next += limit }
            return (0..<limit).map { areas[(next + $0) % areas.count] }
        }
    }

    /// Cabem todas as áreas escolhidas em cada mural? A folha avisa quando não cabem.
    public static func fitsAllAreas(_ count: Int, boards: Int, layout: LayoutChoice) -> Bool {
        let photos: Int = { if case .fixed(let l) = layout { return l.photoCount } else { return Board.maxAreas } }()
        return count <= min(photos, boards == 1 ? Board.maxAreas : areasPerBoard)
    }

    public static func generate(_ request: Request) -> Outcome {
        var areas: [LifeArea] = []
        for area in request.areas where !areas.contains(area) { areas.append(area) }
        var random = SeededRandom(seed: request.seed)

        // Fotos de cada área: as dela (as fora de mural primeiro, sorteadas, as do assunto da meta na frente) e as do pacote.
        let inBoards = Set(request.existingBoards.flatMap { $0.photos.map(\.id) })
        var mineFresh: [LifeArea: [String]] = [:]
        var mineUsed: [LifeArea: [String]] = [:]
        var fits: [LifeArea: (groups: [GoalPhotoGroup], rest: [String], apart: [String])] = [:]
        for area in areas {
            var seen = Set<String>()
            let mine = (request.source.userPhotosByArea[area] ?? []).filter { seen.insert($0).inserted }
            func ordered(_ ids: [String]) -> [String] {
                AreaBoards.matchingFirst(random.shuffled(ids), area: area, goals: request.goals, source: request.source)
            }
            mineFresh[area] = ordered(mine.filter { !inBoards.contains($0) })
            mineUsed[area] = ordered(mine.filter { inBoards.contains($0) })
            fits[area] = AreaBoards.packPhotos(area: area, goals: request.goals, source: request.source)
        }
        func hasPack(_ area: LifeArea) -> Bool {
            fits[area].map { !$0.groups.isEmpty || !$0.rest.isEmpty || !$0.apart.isEmpty } ?? false
        }
        let usable = areas.filter { !(mineFresh[$0] ?? []).isEmpty || !(mineUsed[$0] ?? []).isEmpty || hasPack($0) }
        let without = areas.filter { !usable.contains($0) }
        guard !usable.isEmpty else { return Outcome(boards: [], areasWithoutPhotos: without) }

        /// "Usar todas" começa pelas fotos dela que ainda não estão em mural; com todas em mural, vale todas.
        let hasFresh = usable.contains { !(mineFresh[$0] ?? []).isEmpty }

        // Quantos murais e de que formato.
        let layouts = plannedLayouts(request, areas: usable, mineFresh: mineFresh, mineUsed: mineUsed)
        let groups = areaGroups(usable, layouts: layouts)

        // O pacote (rodada 8b): só as do assunto das metas, espalhadas pelo peso entre os murais novos; as que ainda não
        // estão em mural primeiro. O resto da área (`rest`) fica para quando elas não enchem o mural.
        var pack: [LifeArea: [String]] = [:]
        var rest: [LifeArea: [String]] = [:]
        let slotsPerArea = (layouts.reduce(0) { $0 + $1.photoCount } + usable.count - 1) / usable.count
        for area in usable {
            guard let fit = fits[area] else { continue }
            func sorted(_ keep: (String) -> Bool) -> [String] {
                GoalPhotos.sequence(fit.groups.map { group in
                    GoalPhotoGroup(key: group.key, weight: group.weight, photos: random.shuffled(group.photos.filter(keep)))
                }, slots: slotsPerArea)
            }
            let others = [fit.rest, fit.apart].flatMap { list in
                random.shuffled(list.filter { !inBoards.contains($0) }) + random.shuffled(list.filter { inBoards.contains($0) })
            }
            if fit.groups.isEmpty {
                pack[area] = others
            } else {
                pack[area] = sorted { !inBoards.contains($0) } + sorted { inBoards.contains($0) }
                rest[area] = others
            }
        }

        var usedNow: [String: Int] = [:]          // fotos dela já postas nos murais novos
        var packNow = Set<String>()                // fotos do pacote já postas nos murais novos
        var phraseIndex: [LifeArea: Int] = [:]
        var boards: [Board] = []
        var shortBy = 0
        var repeated = 0
        var photoSets = Set(request.existingBoards.map { Set($0.photos.map(\.id)) })
        for (i, layout) in layouts.enumerated() {
            /// As fotos dela da área que ainda não entraram em nenhum mural novo ("Usar todas").
            func left(_ area: LifeArea) -> Int {
                let fresh = (mineFresh[area] ?? []).filter { usedNow[$0] == nil }.count
                return hasFresh ? fresh : (mineUsed[area] ?? []).filter { usedNow[$0] == nil }.count
            }
            let useAll = request.count == .allMyPhotos
            var group = useAll ? areasWithPhotosLeft(usable, slots: layout.photoCount, left: left) ?? groups[i] : groups[i]
            // A frase alterna entre as áreas: a do mural i fica em 1º.
            let phraseArea = group[i % group.count]
            group = [phraseArea] + group.filter { $0 != phraseArea }
            // Número certo de murais: por igual. "Usar todas": pelo que cada área ainda tem de fotos dela, para nenhuma sobrar.
            let slots = useAll ? share(layout.photoCount, left: group.map(left)) : share(layout.photoCount, among: group, start: i)
            var chosen: [[PhotoRef]] = Array(repeating: [], count: group.count)
            var inThis = Set<String>()
            func mark(_ ref: PhotoRef) {
                inThis.insert(ref.id)
                if PhotoSource(photoID: ref.id).isUser { usedNow[ref.id, default: 0] += 1 } else { packNow.insert(ref.id) }
            }
            func pick(_ a: Int) -> PhotoRef? {
                let area = group[a]
                let lists: [[String]] = [
                    (mineFresh[area] ?? []).filter { usedNow[$0] == nil },
                    (mineUsed[area] ?? []).filter { usedNow[$0] == nil },
                    (pack[area] ?? []).filter { !packNow.contains($0) },
                    ((mineFresh[area] ?? []) + (mineUsed[area] ?? [])).sorted { (usedNow[$0] ?? 0) < (usedNow[$1] ?? 0) },
                    pack[area] ?? [],
                    (rest[area] ?? []).filter { !packNow.contains($0) },
                    rest[area] ?? [],
                ]
                for list in lists {
                    if let id = list.first(where: { !inThis.contains($0) }) { return PhotoRef(id: id, area: area) }
                }
                return nil
            }
            let inOrder = i == 0 && request.firstBoardInOrder
            if inOrder {
                // Item 64: as fotos dela, área por área na ordem; depois o pacote, na mesma ordem.
                let order = groups[0]
                var flat: [PhotoRef] = []
                let sources: [(LifeArea) -> [String]] = [{ mineFresh[$0] ?? [] }, { mineUsed[$0] ?? [] }, { pack[$0] ?? [] },
                                                         { rest[$0] ?? [] }]
                for source in sources {
                    for area in order {
                        for id in source(area) where flat.count < layout.photoCount && !inThis.contains(id) {
                            let ref = PhotoRef(id: id, area: area)
                            flat.append(ref)
                            mark(ref)
                        }
                    }
                }
                chosen = [flat] + Array(repeating: [], count: max(0, group.count - 1))
            }
            // Cada área enche a sua parte; o que faltar vai para as outras áreas do mural.
            var missing = 0
            for (a, count) in slots.enumerated() where !inOrder {
                for _ in 0..<count {
                    guard let ref = pick(a) else { missing += 1; continue }
                    chosen[a].append(ref)
                    mark(ref)
                }
            }
            var a = 0, tries = 0
            while !inOrder && missing > 0 && tries < group.count {
                if let ref = pick(a % group.count) {
                    chosen[a % group.count].append(ref)
                    mark(ref)
                    missing -= 1
                    tries = 0
                } else {
                    tries += 1
                }
                a += 1
            }
            // As áreas se alternam nos quadros.
            var photos: [PhotoRef] = []
            var round = 0
            while photos.count < chosen.reduce(0, { $0 + $1.count }) {
                for list in chosen where round < list.count { photos.append(list[round]) }
                round += 1
            }
            var finalLayout = layout
            if photos.count < layout.photoCount {
                // Item 71 (decisão 51): nunca repete. Com poucas fotos, o formato menor que cabe (9, 6, 4); com
                // menos de 4, o mural não é criado (a tela diz quantas faltam: `Outcome.missingPhotos`).
                if let smaller = BoardLayout.allCases.sorted(by: >).first(where: { $0.photoCount <= photos.count }) {
                    finalLayout = smaller
                    // As que sobraram voltam para a fila do próximo mural.
                    for ref in photos.dropFirst(smaller.photoCount) {
                        if PhotoSource(photoID: ref.id).isUser {
                            let times = (usedNow[ref.id] ?? 1) - 1
                            usedNow[ref.id] = times > 0 ? times : nil
                        } else {
                            packNow.remove(ref.id)
                        }
                    }
                    photos = Array(photos.prefix(smaller.photoCount))
                } else {
                    shortBy = max(shortBy, BoardLayout.four.photoCount - photos.count)
                    continue
                }
            }
            // Com poucas fotos dela, este sairia igual a outro mural: um a menos é melhor que um repetido.
            guard photoSets.insert(Set(photos.map(\.id))).inserted else {
                repeated += 1
                continue
            }
            let usedAreas = group.filter { area in photos.contains { $0.area == area } }
            let goalIDs = GoalRanking.ordered(request.goals.filter { usedAreas.contains($0.area) }).map(\.id)
            let phrases = request.affirmations[phraseArea] ?? []
            let k = phraseIndex[phraseArea, default: 0]
            phraseIndex[phraseArea] = k + 1
            let id = uuid(seed: StableHash.fnv1a("lumea.gerar.\(request.seed).\(i)"))
            boards.append(Board(id: id, layout: finalLayout, photos: photos, goalIDs: goalIDs,
                                affirmation: phrases.isEmpty ? nil : phrases[k % phrases.count],
                                createdOn: request.today, areas: usedAreas.isEmpty ? [phraseArea] : usedAreas))
        }
        return Outcome(boards: boards, areasWithoutPhotos: without, missingPhotos: boards.isEmpty ? shortBy : 0, repeated: repeated)
    }

    /// As áreas do próximo mural de "Usar todas": as que têm mais foto dela para entrar, até encherem o mural, e as que têm menos
    /// entram junto (até 4), para não ficarem para trás. `nil`: nenhuma área tem mais foto dela por entrar.
    static func areasWithPhotosLeft(_ areas: [LifeArea], slots: Int, left: (LifeArea) -> Int) -> [LifeArea]? {
        let queue = areas.map { (area: $0, count: left($0)) }.filter { $0.count > 0 }
        let sorted = queue.enumerated().sorted { a, b in
            a.element.count != b.element.count ? a.element.count > b.element.count : a.offset < b.offset
        }.map(\.element)
        guard !sorted.isEmpty else { return nil }
        var chosen: [LifeArea] = []
        var photos = 0
        for item in sorted where photos < slots && chosen.count < min(slots, Board.maxAreas) {
            chosen.append(item.area)
            photos += item.count
        }
        for item in sorted.reversed() where chosen.count < min(slots, areasPerBoard) && !chosen.contains(item.area) {
            chosen.append(item.area)
        }
        return areas.filter { chosen.contains($0) }
    }

    /// Os formatos dos murais.
    /// - 1, 3 ou 5: automático (6, 4, 9, em rodízio) ou o escolhido. Um mural só com mais de 3 áreas: o de 9, para cada uma
    ///   ter lugar.
    /// - "Usar todas": murais de 9 (ou do formato escolhido) até caberem as fotos dela que ainda não estão em
    ///   mural (todas, se já estiverem todas em mural); o último no menor formato que as comporta. Até 12.
    static func plannedLayouts(_ request: Request, areas: [LifeArea], mineFresh: [LifeArea: [String]],
                               mineUsed: [LifeArea: [String]]) -> [BoardLayout] {
        let fixed: BoardLayout? = { if case .fixed(let l) = request.layout { return l } else { return nil } }()
        switch request.count {
        case .boards(let count):
            let boards = min(maxBoards, max(1, count))
            // O primeiro mural do onboarding é o maior (item 64).
            let bigFirst = request.firstBoardInOrder || (boards == 1 && areas.count > 3)
            let automatic: [BoardLayout] = bigFirst ? [.nine, .six, .four] : automaticLayouts
            return (0..<boards).map { fixed ?? automatic[$0 % automatic.count] }
        case .allMyPhotos:
            // A mesma foto pode valer em 2 áreas (2ª área): conta uma vez.
            let fresh = Set(areas.flatMap { mineFresh[$0] ?? [] })
            let all = fresh.union(areas.flatMap { mineUsed[$0] ?? [] })
            let total = fresh.isEmpty ? all.count : fresh.count
            guard total > 0 else { return (0..<3).map { fixed ?? automaticLayouts[$0] } }
            // Só as dela: a soma dos formatos é o número de fotos, para nenhuma ficar de fora. Com o pacote, ele completa.
            if request.source.repeatsToFill, fixed == nil || total < fixed!.photoCount { return exactLayouts(total) }
            let size = (fixed ?? .nine).photoCount
            let count = min(maxBoards, (total + size - 1) / size)
            var layouts = Array(repeating: fixed ?? .nine, count: count)
            if fixed == nil, total <= count * size {
                let rest = total - (count - 1) * size
                if let last = BoardLayout.allCases.sorted().first(where: { $0.photoCount >= rest }) {
                    layouts[count - 1] = last
                }
            }
            return layouts
        }
    }

    /// Os formatos que somam `total` fotos, com o menor número de murais (até 12). Sem soma exata (5, 7 e 11), a que passa menos: o
    /// último mural completa com fotos que já estão nos outros. Nenhum formato é maior que `total`: o mesmo mural não repete foto (com
    /// 5, são dois de 4, e não um de 6 que encolheria para 4 e deixaria uma de fora).
    static func exactLayouts(_ total: Int) -> [BoardLayout] {
        guard total < maxBoards * BoardLayout.nine.photoCount else { return Array(repeating: .nine, count: maxBoards) }
        guard total > BoardLayout.four.photoCount else { return [.four] }
        var best: (over: Int, boards: Int, layouts: [BoardLayout])?
        for nines in 0...maxBoards {
            for sixes in 0...(maxBoards - nines) {
                for fours in 0...(maxBoards - nines - sixes) where nines + sixes + fours > 0 {
                    let over = nines * 9 + sixes * 6 + fours * 4 - total
                    let boards = nines + sixes + fours
                    guard over >= 0, nines == 0 || total >= 9, sixes == 0 || total >= 6 else { continue }
                    if let best, (best.over, best.boards) <= (over, boards) { continue }
                    best = (over, boards, Array(repeating: .nine, count: nines) + Array(repeating: .six, count: sixes)
                        + Array(repeating: .four, count: fours))
                }
            }
        }
        return best?.layouts ?? [.four]
    }

    /// Divide `n` quadros pelas fotos que cada área ainda tem: pelo menos 1 para cada, e depois sempre para a que tem mais por
    /// entrar. O que passar das fotos dela se divide por igual (o pacote completa).
    static func share(_ n: Int, left: [Int]) -> [Int] {
        guard !left.isEmpty else { return [] }
        var result = Array(repeating: 0, count: left.count)
        var free = n
        for k in left.indices where free > 0 && left[k] > 0 { result[k] = 1; free -= 1 }
        while free > 0, let next = left.indices.filter({ result[$0] < left[$0] }).max(by: { a, b in
            let x = left[a] - result[a], y = left[b] - result[b]
            return x != y ? x < y : a > b
        }) {
            result[next] += 1
            free -= 1
        }
        for k in 0..<max(0, free) { result[k % left.count] += 1 }
        return result
    }

    /// Divide `n` quadros entre as áreas, o mais igual possível; a sobra vai começando pela área `start`.
    public static func share(_ n: Int, among areas: [LifeArea], start: Int = 0) -> [Int] {
        guard !areas.isEmpty else { return [] }
        var result = Array(repeating: n / areas.count, count: areas.count)
        for k in 0..<(n % areas.count) { result[(start + k) % areas.count] += 1 }
        return result
    }

    /// Divide `n` quadros pelo peso de cada área (maiores restos); área com peso 0 fica sem quadro.
    public static func share(_ n: Int, weights: [Double]) -> [Int] {
        let total = weights.reduce(0, +)
        guard total > 0 else { return weights.map { _ in 0 } }
        let exact = weights.map { Double(n) * $0 / total }
        var result = exact.map { Int($0.rounded(.down)) }
        let order = exact.indices.sorted { a, b in
            let ra = exact[a] - Double(result[a]), rb = exact[b] - Double(result[b])
            return ra != rb ? ra > rb : a < b
        }
        for k in order.prefix(n - result.reduce(0, +)) { result[k] += 1 }
        return result
    }

    /// Um UUID estável a partir da semente (mesma geração, mesmos ids; outra geração, outros).
    static func uuid(seed: UInt64) -> UUID {
        var random = SeededRandom(seed: seed)
        let a = random.next(), b = random.next()
        var bytes = [UInt8](repeating: 0, count: 16)
        for k in 0..<8 { bytes[k] = UInt8((a >> (8 * UInt64(k))) & 0xFF); bytes[8 + k] = UInt8((b >> (8 * UInt64(k))) & 0xFF) }
        bytes[6] = (bytes[6] & 0x0F) | 0x40
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        return UUID(uuid: (bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
                           bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]))
    }
}

extension AreaBoards {
    /// O catálogo de um mural de várias áreas: o de cada área junto (só essas áreas).
    public static func catalog(areas: [LifeArea], goals: [Goal], source: SubthemeCatalog,
                               library: PersonalizationLibrary = .bundled, withRest: Bool = false) -> PhotoCatalog {
        var map: [LifeArea: [String]] = [:]
        for area in areas {
            let one = catalog(area: area, goals: goals, source: source, library: library, withRest: withRest)
            if let ids = one.photosByArea[area], !ids.isEmpty { map[area] = ids }
        }
        return PhotoCatalog(map, repeatsToFill: source.repeatsToFill)
    }

    /// A regra de exclusão (decisão 48): toda foto do mural é de uma das áreas dele, e nenhuma é "Sem área".
    public static func respectsAreas(_ board: Board, userPhotos: [UserPhoto]) -> Bool {
        guard !board.areas.isEmpty else { return true }
        let byID = Dictionary(userPhotos.map { ($0.photoID, $0) }, uniquingKeysWith: { a, _ in a })
        return board.photos.allSatisfy { ref in
            guard board.areas.contains(ref.area) else { return false }
            if PhotoSource(photoID: ref.id).isUser {
                guard let photo = byID[ref.id] else { return true } // foto que saiu do app: o app troca
                return photo.belongs(to: ref.area)
            }
            return true
        }
    }
}
