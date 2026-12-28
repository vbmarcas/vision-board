import Foundation

/// Rodada 6b, item 47: o mural precisa combinar com a meta.
///
/// A causa do bug ("Cada dia de estudo amplia meus caminhos" com fotos de comida): o plano B e o "Gerar 3
/// murais" davam ao mural a frase de UMA área, mas montavam as fotos com metade do foco do mês e o resto das
/// outras metas (`BoardAssembler` com todas as metas). Somado a isso, as fotos dela estavam todas "Sem área"
/// e não entravam em nenhum mural: sobravam só as do pacote, de outras áreas.
///
/// A regra nova:
/// 1. Um mural é de uma área só, e só usa fotos dessa área. Dentro dela, prefere os subtemas da meta
///    (a receita da biblioteca que casa com o texto da meta).
/// 2. Fotos "Sem área" nunca entram em mural.
/// 3. "Fotos do Lumea e as minhas": as dela da área primeiro, depois o pacote da mesma área e subtema.
/// 4. "Só as minhas fotos": só as dela da área; com poucas, o mural sai menor (item 71: nunca repete);
///    com menos de 4, o mural não é criado.
/// 5. A Fé continua com a regra dela (só quando alguma meta fala de fé).
/// 6. Rodada 8b (decisão 54): as fotos do pacote são as do assunto da meta (`GoalPhotos`), mesmo guardadas em outra
///    área do pacote (a meta "passar no concurso" em Carreira usa as fotos de prova, que são de Estudos). O resto da
///    área só completa quando elas não enchem o mural.
public enum AreaBoards {
    /// A versão do conserto que o app roda uma vez ao abrir (`AppSettings.areaFixVersion`).
    /// 1: cada mural com fotos da sua área (`repair`). 2: fotos do assunto das metas (`refit`, rodada 8b).
    /// 3: fotos do assunto exato (`refit` de novo, rodada 10): a maratona sem piscina.
    public static let fixVersion = 3

    /// Os subtemas das metas da área, do mais forte para o mais fraco (o assunto ou a receita do texto da meta).
    public static func subthemes(area: LifeArea, goals: [Goal], library: PersonalizationLibrary = .bundled) -> [String] {
        var result: [String] = []
        for goal in GoalRanking.ordered(goals.filter { $0.area == area }) {
            for pick in GoalPhotos.picks(for: goal, library: library).sorted(by: { $0.weight > $1.weight })
            where pick.weight > 0 && !result.contains(pick.id) {
                result.append(pick.id)
            }
        }
        return result
    }

    /// O catálogo de um mural da área. As fotos dela da área primeiro, as do assunto da meta na frente; depois as do
    /// pacote do assunto, na ordem em que entram; e o resto da área, só se elas não enchem o maior mural.
    /// `withRest`: sempre com o resto no fim (a lista de "Trocar foto" mostra tudo da área).
    public static func catalog(area: LifeArea, goals: [Goal], source: SubthemeCatalog,
                               library: PersonalizationLibrary = .bundled, withRest: Bool = false) -> PhotoCatalog {
        let fit = packPhotos(area: area, goals: goals, source: source, library: library)
        var pack = GoalPhotos.sequence(fit.groups, slots: BoardLayout.nine.photoCount)
        if withRest || pack.count < BoardLayout.nine.photoCount { pack += fit.rest }
        if withRest || pack.count < BoardLayout.nine.photoCount { pack += fit.apart }
        let mine = matchingFirst(source.userPhotosByArea[area] ?? [], area: area, goals: goals, source: source, library: library)
        let photos = mine + pack
        return PhotoCatalog(photos.isEmpty ? [:] : [area: photos], repeatsToFill: source.repeatsToFill)
    }

    /// As fotos do pacote para a área: os grupos do assunto das metas dela e o resto da área (sem os lugares que não
    /// são os das metas). Sem meta na área, tudo é resto.
    /// `apart`: as da área que são de outro assunto exato (a piscina, para quem corre). Só quando não sobra mais nenhuma.
    static func packPhotos(area: LifeArea, goals: [Goal], source: SubthemeCatalog, library: PersonalizationLibrary = .bundled)
        -> (groups: [GoalPhotoGroup], rest: [String], apart: [String]) {
        let faith = source.allowsFaith(for: goals)
        let areaGoals = goals.filter { $0.area == area }
        let groups = GoalPhotos.groups(for: areaGoals, source: source, faith: faith, library: library)
        let places = areaGoals.map { PhotoPlaces.places(of: $0, library: library) }
        var seen = Set(groups.flatMap(\.photos))
        let rest = ImageSubthemes.of(area, includingFaith: faith)
            .flatMap { source.photosBySubtheme[$0.id] ?? [] }
            .filter { id in
                (places.isEmpty || places.contains { PhotoPlaces.allows(id, goalPlaces: $0, places: source.places, area: area) })
                    && seen.insert(id).inserted
            }
        let choices = areaGoals.map { GoalPhotos.choice(for: $0, library: library) }
        func fits(_ id: String) -> Bool {
            let topics = source.topicsByPhoto[id] ?? []
            return choices.isEmpty ? topics.isDisjoint(with: GoalPhotos.narrowTopics)
                : choices.contains { $0.fits(topics) && !$0.excludes(place: source.places[id]) }
        }
        return (groups, rest.filter(fits), rest.filter { !fits($0) })
    }

    /// As fotos dela com as do assunto da meta na frente (o subtema que o motor achou); a ordem de cada parte não muda.
    static func matchingFirst(_ ids: [String], area: LifeArea, goals: [Goal], source: SubthemeCatalog,
                              library: PersonalizationLibrary = .bundled) -> [String] {
        guard !source.userPhotoSubthemes.isEmpty else { return ids }
        let wanted = Set(subthemes(area: area, goals: goals, library: library))
        func fits(_ id: String) -> Bool { source.userPhotoSubthemes[id].map(wanted.contains) ?? false }
        return ids.filter(fits) + ids.filter { !fits($0) }
    }

    /// Versão 2 do conserto (rodada 8b): a foto do pacote que não tem a ver com as metas do mural (aquarela no mural
    /// de inglês) dá lugar a uma do assunto. Não mexe nos favoritos, nas fotos dela, nem em mural de área sem meta.
    public static func refit(_ boards: [Board], goals: [Goal], source: SubthemeCatalog,
                             library: PersonalizationLibrary = .bundled) -> [Board] {
        var used = Set(boards.flatMap { $0.photos.map(\.id) })
        return boards.map { board in
            guard !board.isFavorite else { return board }
            let own = goals.filter { board.goalIDs.contains($0.id) }
            var fits: [LifeArea: [String]] = [:]
            var board = board
            for index in board.photos.indices {
                let ref = board.photos[index]
                guard case .pack = PhotoSource(photoID: ref.id) else { continue }
                if fits[ref.area] == nil {
                    let areaGoals = (own.isEmpty ? goals : own).filter { $0.area == ref.area }
                    fits[ref.area] = areaGoals.isEmpty ? [] :
                        catalog(area: ref.area, goals: areaGoals, source: source, library: library).photos(in: ref.area)
                            .map(\.id).filter { !PhotoSource(photoID: $0).isUser }
                }
                let fit = fits[ref.area] ?? []
                guard !fit.isEmpty, !fit.contains(ref.id) else { continue }
                let inBoard = Set(board.photos.map(\.id))
                let pool = fit.filter { !inBoard.contains($0) }
                guard let pick = pool.first(where: { !used.contains($0) }) ?? pool.first else { continue }
                used.insert(pick)
                board.photos[index] = PhotoRef(id: pick, area: ref.area)
            }
            return board
        }
    }

    /// O aviso sob o mural, pelo que está nele (rodada 10): as fotos dela de uma das áreas já entraram todas, e as do pacote
    /// completaram. Num mural só com fotos dela, ou numa área em que ela não tem foto, não há o que avisar.
    public static func notice(for board: Board, userPhotos: [UserPhoto]) -> BoardPhotoNotice? {
        let inBoard = Set(board.photos.map(\.id))
        let short = BoardLibrary.areas(of: board).first { area in
            let mine = userPhotos.filter { $0.belongs(to: area) }
            return !mine.isEmpty && mine.allSatisfy { inBoard.contains($0.photoID) }
                && board.photos.contains { $0.area == area && !PhotoSource(photoID: $0.id).isUser }
        }
        return short.map { .filledWithPack($0) }
    }

    /// A área de um mural antigo (sem `area`): pela frase (bibliotecas de frases das áreas), pelo nome do
    /// mural e, por último, pela área com mais fotos.
    public static func inferArea(of board: Board, library: PersonalizationLibrary = .bundled) -> LifeArea? {
        if let area = board.area { return area }
        if let text = board.affirmation {
            for area in LifeArea.allCases where affirmationTexts(area, library: library).contains(text) { return area }
        }
        if let title = board.title,
           let area = LifeArea.allCases.first(where: { area in
               ([area.name] + area.formerNames).contains { $0.ptBR == title || $0.en == title }
           }) {
            return area
        }
        var count: [LifeArea: Int] = [:]
        for photo in board.photos { count[photo.area, default: 0] += 1 }
        return LifeArea.allCases.max { (count[$0] ?? 0) < (count[$1] ?? 0) }.flatMap { (count[$0] ?? 0) > 0 ? $0 : nil }
    }

    private static func affirmationTexts(_ area: LifeArea, library: PersonalizationLibrary) -> Set<String> {
        var texts: [LocalizedText] = AffirmationLibrary.affirmations(for: area)
        texts += library.generalAffirmations[area] ?? []
        let lib = library.area(area)
        texts += lib.generic.affirmations + lib.recipes.flatMap(\.affirmations)
        return Set(texts.flatMap { [$0.ptBR, $0.en] })
    }

    /// Conserta os murais que ficaram errados (uma vez, ao abrir o app depois da atualização): cada mural
    /// ganha a sua área, e cada foto de outra área vira uma foto da área do mural. Vale também para os
    /// fixados (as fotos erradas eram um defeito, não escolha da pessoa). Sem foto para trocar, fica como está.
    /// As metas do mural passam a ser as da área.
    public static func repair(_ boards: [Board], goals: [Goal], catalogFor: (LifeArea) -> PhotoCatalog,
                              library: PersonalizationLibrary = .bundled) -> [Board] {
        boards.map { board in
            guard let area = inferArea(of: board, library: library) else { return board }
            var board = board
            board.area = area
            let options = catalogFor(area).photos(in: area).map(\.id)
            // Mural misturado (rodada 7a): as fotos das áreas dele ficam.
            for index in board.photos.indices where !board.areas.contains(board.photos[index].area) {
                let inBoard = Set(board.photos.map(\.id))
                let fresh = options.filter { !inBoard.contains($0) }
                let pool = fresh.isEmpty ? options : fresh
                guard !pool.isEmpty else { continue }
                let pick = pool[Int(StableHash.fnv1a("\(board.id.uuidString)|\(index)|area") % UInt64(pool.count))]
                board.photos[index] = PhotoRef(id: pick, area: area)
            }
            let ids = goals.filter { board.areas.contains($0.area) }.map(\.id)
            if !ids.isEmpty { board.goalIDs = GoalRanking.ordered(goals.filter { ids.contains($0.id) }).map(\.id) }
            return board
        }
    }

    /// O mural pode entrar na troca do dia? Com "Só as minhas fotos", só o que tem apenas fotos dela.
    public static func eligible(_ board: Board, choice: BoardPhotoChoice) -> Bool {
        choice == .mixed || board.photos.allSatisfy { PhotoSource(photoID: $0.id).isUser }
    }
}

/// O aviso sob o mural ou no resultado do "Gerar murais".
public enum BoardPhotoNotice: Sendable, Equatable {
    /// "Poucas fotos de {área}. Completei com fotos do Lumea."
    case filledWithPack(LifeArea)
    /// "Você ainda não tem fotos de {área}. Importe um álbum para montar este mural." (o mural não é criado)
    case noPhotos(LifeArea)
}

/// Editar um mural (rodada 6b, item 48; rodada 7a, item 56): trocar uma foto, a frase, o título, o formato,
/// a ordem das fotos, todas as fotos, e excluir.
/// As fotos que podem entrar seguem a regra das decisões 47 e 48: só das áreas do mural, pelo catálogo da
/// escolha dela ("Só as minhas fotos" não tem as do pacote). "Sem área" nunca.
public enum BoardEditing {
    /// A área principal do mural (a salva ou, em mural antigo, a deduzida).
    public static func area(of board: Board, library: PersonalizationLibrary = .bundled) -> LifeArea? {
        board.area ?? AreaBoards.inferArea(of: board, library: library)
    }

    /// As áreas do mural (1 a 3; a deduzida em mural antigo).
    public static func areas(of board: Board, library: PersonalizationLibrary = .bundled) -> [LifeArea] {
        if !board.areas.isEmpty { return board.areas }
        return area(of: board, library: library).map { [$0] } ?? []
    }

    /// As fotos que podem ir para o quadro `index`: das áreas do mural (a do quadro primeiro), fora as que já
    /// estão nele. Item 71: nunca uma que já está no mural, nem com "Só as minhas".
    public static func choices(for board: Board, at index: Int, catalog: PhotoCatalog) -> [String] {
        guard board.photos.indices.contains(index) else { return [] }
        let all = orderedChoices(board, slotArea: board.photos[index].area, catalog: catalog)
        let inBoard = Set(board.photos.map(\.id))
        let fresh = all.filter { !inBoard.contains($0.id) }.map(\.id)
        return fresh
    }

    /// As fotos das áreas do mural, a área `slotArea` primeiro, sem repetir.
    private static func orderedChoices(_ board: Board, slotArea: LifeArea?, catalog: PhotoCatalog) -> [PhotoRef] {
        var areas = areas(of: board)
        if let slotArea, let i = areas.firstIndex(of: slotArea) { areas.remove(at: i); areas.insert(slotArea, at: 0) }
        var seen = Set<String>()
        return areas.flatMap { catalog.photos(in: $0) }.filter { seen.insert($0.id).inserted }
    }

    /// Troca a foto do quadro; uma foto que não pode entrar (outra área, fora do catálogo) não muda nada.
    public static func replacingPhoto(_ board: Board, at index: Int, with photoID: String, catalog: PhotoCatalog) -> Board {
        guard choices(for: board, at: index, catalog: catalog).contains(photoID),
              let ref = orderedChoices(board, slotArea: board.photos[index].area, catalog: catalog).first(where: { $0.id == photoID })
        else { return board }
        var board = board
        if board.areas.isEmpty { board.areas = areas(of: board) }
        board.photos[index] = ref
        return board
    }

    /// A frase do mural, sem espaços nas pontas; vazia tira a frase.
    public static func settingAffirmation(_ board: Board, _ text: String) -> Board {
        var board = board
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        board.affirmation = clean.isEmpty ? nil : clean
        return board
    }

    /// O título do mural (item 56), sem espaços nas pontas; vazio tira o título.
    public static func settingTitle(_ board: Board, _ text: String) -> Board {
        var board = board
        let clean = text.trimmingCharacters(in: .whitespacesAndNewlines)
        board.title = clean.isEmpty ? nil : String(clean.prefix(60))
        return board
    }

    /// "Trocar de lugar" (item 56): as fotos dos quadros `a` e `b` trocam de lugar.
    public static func swapping(_ board: Board, _ a: Int, _ b: Int) -> Board {
        guard a != b, board.photos.indices.contains(a), board.photos.indices.contains(b) else { return board }
        var board = board
        board.photos.swapAt(a, b)
        return board
    }

    /// Trocar o formato (item 56): 4, 6 ou 9. Menor: ficam as primeiras fotos. Maior: entram fotos das áreas do
    /// mural, a área com menos fotos primeiro (o mural continua equilibrado). `nil` quando não há fotos para o
    /// formato maior (item 71: nunca repete).
    public static func changingLayout(_ board: Board, to layout: BoardLayout, catalog: PhotoCatalog, seed: UInt64) -> Board? {
        guard layout != board.layout else { return board }
        var board = board
        if board.areas.isEmpty { board.areas = areas(of: board) }
        let n = layout.photoCount
        if n < board.photos.count {
            board.photos = Array(board.photos.prefix(n))
            board.layout = layout
            return board
        }
        var random = SeededRandom(seed: seed)
        var pools: [LifeArea: [PhotoRef]] = [:]
        let inBoard = Set(board.photos.map(\.id))
        for area in board.areas {
            let photos = catalog.photos(in: area)
            let mine = photos.filter { PhotoSource(photoID: $0.id).isUser && !inBoard.contains($0.id) }
            let pack = photos.filter { !PhotoSource(photoID: $0.id).isUser && !inBoard.contains($0.id) }
            pools[area] = random.shuffled(mine) + random.shuffled(pack)
        }
        var used = inBoard
        while board.photos.count < n {
            let counts = Dictionary(grouping: board.photos, by: \.area).mapValues(\.count)
            let candidates = board.areas.filter { !(pools[$0] ?? []).isEmpty }
                .sorted { (counts[$0] ?? 0) < (counts[$1] ?? 0) }
            guard let area = candidates.first, var pool = pools[area] else { break }
            let ref = pool.removeFirst()
            pools[area] = pool
            guard used.insert(ref.id).inserted else { continue }
            board.photos.append(ref)
        }
        if board.photos.count < n { return nil }
        board.layout = layout
        return board
    }

    /// "Trocar frase": as frases da biblioteca das áreas do mural (as das receitas das metas primeiro), sem a atual.
    public static func phraseSuggestions(for board: Board, goals: [Goal], language: AILanguage,
                                         library: PersonalizationLibrary = .bundled) -> [String] {
        var texts: [LocalizedText] = []
        for area in areas(of: board, library: library) {
            let lib = library.area(area)
            for goal in GoalRanking.ordered(goals.filter { $0.area == area }) {
                texts += Personalization.chooseRecipe(tokens: TextMatch.tokens(goal.text), in: lib).recipe.affirmations
            }
            texts += library.generalAffirmations[area] ?? []
            texts += AffirmationLibrary.affirmations(for: area)
        }
        var result: [String] = []
        for text in texts.map(language.pick) where text != board.affirmation && !result.contains(text) {
            result.append(text)
        }
        return result
    }

    /// "Trocar todas as fotos": outras fotos das áreas do mural, divididas entre elas, as que não estavam no
    /// mural primeiro (e as dela antes das do pacote). `nil` quando as áreas não têm fotos para encher o mural.
    public static func remountingAll(_ board: Board, catalog: PhotoCatalog, seed: UInt64) -> Board? {
        let areas = areas(of: board)
        guard !areas.isEmpty else { return nil }
        let n = board.layout.photoCount
        let current = Set(board.photos.map(\.id))
        var random = SeededRandom(seed: seed)
        var pools: [[PhotoRef]] = areas.map { area in
            let photos = catalog.photos(in: area)
            let mineFresh = photos.filter { PhotoSource(photoID: $0.id).isUser && !current.contains($0.id) }
            let packFresh = photos.filter { !PhotoSource(photoID: $0.id).isUser && !current.contains($0.id) }
            let old = photos.filter { current.contains($0.id) }
            return random.shuffled(mineFresh) + random.shuffled(packFresh) + random.shuffled(old)
        }
        let shares = BoardGeneration.share(n, among: areas)
        var chosen: [[PhotoRef]] = Array(repeating: [], count: areas.count)
        var used = Set<String>()
        func take(_ a: Int) -> Bool {
            while !pools[a].isEmpty {
                let ref = pools[a].removeFirst()
                if used.insert(ref.id).inserted { chosen[a].append(ref); return true }
            }
            return false
        }
        var missing = 0
        for (a, count) in shares.enumerated() { for _ in 0..<count where !take(a) { missing += 1 } }
        var a = 0, tries = 0
        while missing > 0 && tries < areas.count {
            if take(a % areas.count) { missing -= 1; tries = 0 } else { tries += 1 }
            a += 1
        }
        var picks: [PhotoRef] = []
        var round = 0
        let total = chosen.reduce(0) { $0 + $1.count }
        while picks.count < total {
            for list in chosen where round < list.count { picks.append(list[round]) }
            round += 1
        }
        guard picks.count == n else { return nil } // item 71: nunca repete para encher
        var board = board
        board.areas = areas
        board.photos = picks
        return board
    }

    /// "Excluir este mural". Pode ser o único: aí a tela de bloqueio para de trocar até ela gerar outro.
    /// As fotos dela não saem do app.
    public static func deleting(_ id: UUID, from boards: [Board]) -> [Board] {
        boards.filter { $0.id != id }
    }

    /// O coração (item 52): favorito é o mesmo "fixar" de antes.
    public static func togglingFavorite(_ board: Board) -> Board {
        var board = board
        board.isFavorite.toggle()
        return board
    }
}
