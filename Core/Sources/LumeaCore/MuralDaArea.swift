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
/// 4. "Só as minhas fotos": só as dela da área; com poucas, repete; com zero, o mural não é criado.
/// 5. A Fé continua com a regra dela (só quando alguma meta fala de fé).
public enum AreaBoards {
    /// A versão do conserto que o app roda uma vez ao abrir (`AppSettings.areaFixVersion`).
    public static let fixVersion = 1

    /// Os subtemas das metas da área, do mais forte para o mais fraco (receita pelo texto da meta).
    public static func subthemes(area: LifeArea, goals: [Goal], library: PersonalizationLibrary = .bundled) -> [String] {
        var result: [String] = []
        for goal in GoalRanking.ordered(goals.filter { $0.area == area }) {
            let recipe = Personalization.chooseRecipe(tokens: TextMatch.tokens(goal.text), in: library.area(area)).recipe
            for sub in recipe.subthemes.sorted(by: { $0.weight > $1.weight }) where !result.contains(sub.id) {
                result.append(sub.id)
            }
        }
        return result
    }

    /// O catálogo de um mural da área: só a área. As fotos dela primeiro; depois as do pacote dos subtemas
    /// da meta e, se não encherem o maior mural, as do resto da área.
    public static func catalog(area: LifeArea, goals: [Goal], source: SubthemeCatalog,
                               library: PersonalizationLibrary = .bundled) -> PhotoCatalog {
        let allowed = ImageSubthemes.of(area, includingFaith: SubthemeCatalog.faithAllowed(for: goals)).map(\.id)
        let preferred = subthemes(area: area, goals: goals, library: library).filter(allowed.contains)
        var pack = preferred.flatMap { source.photosBySubtheme[$0] ?? [] }
        if Set(pack).count < BoardLayout.nine.photoCount {
            pack += allowed.filter { !preferred.contains($0) }.flatMap { source.photosBySubtheme[$0] ?? [] }
        }
        let mine = source.userPhotosByArea[area] ?? []
        let photos = mine + pack
        return PhotoCatalog(photos.isEmpty ? [:] : [area: photos], repeatsToFill: source.repeatsToFill)
    }

    /// O aviso do mural da área (textos do Redator, seção 3 do AJUSTES_FOTOS_E_MURAIS.md).
    public static func notice(area: LifeArea, layout: BoardLayout, choice: BoardPhotoChoice,
                              userPhotos: [UserPhoto]) -> BoardPhotoNotice? {
        let mine = userPhotos.filter { $0.area == area }.count
        switch choice {
        case .mixed:
            return mine > 0 && mine < layout.photoCount ? .filledWithPack(area) : nil
        case .onlyMine:
            if mine == 0 { return .noPhotos(area) }
            return mine < layout.photoCount ? .repeatsMine(area) : nil
        }
    }

    /// A área de um mural antigo (sem `area`): pela frase (bibliotecas de frases das áreas), pelo nome do
    /// mural e, por último, pela área com mais fotos.
    public static func inferArea(of board: Board, library: PersonalizationLibrary = .bundled) -> LifeArea? {
        if let area = board.area { return area }
        if let text = board.affirmation {
            for area in LifeArea.allCases where affirmationTexts(area, library: library).contains(text) { return area }
        }
        if let title = board.title,
           let area = LifeArea.allCases.first(where: { $0.name.ptBR == title || $0.name.en == title }) {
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
            for index in board.photos.indices where board.photos[index].area != area {
                let inBoard = Set(board.photos.map(\.id))
                let fresh = options.filter { !inBoard.contains($0) }
                let pool = fresh.isEmpty ? options : fresh
                guard !pool.isEmpty else { continue }
                let pick = pool[Int(StableHash.fnv1a("\(board.id.uuidString)|\(index)|area") % UInt64(pool.count))]
                board.photos[index] = PhotoRef(id: pick, area: area)
            }
            let ids = goals.filter { $0.area == area }.map(\.id)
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
    /// "Poucas fotos de {área}. O mural repete as que você tem."
    case repeatsMine(LifeArea)
    /// "Você ainda não tem fotos de {área}. Importe um álbum para montar este mural." (o mural não é criado)
    case noPhotos(LifeArea)
}
