import Foundation

/// As três respostas da folha "Gerar murais com esta meta?" (§4 de PRODUTO_OBJETIVO_E_MECANICA.md).
public enum NewGoalBoardsChoice: String, Codable, Sendable, CaseIterable {
    /// Gerar 3 murais novos com a meta nova junto com as atuais.
    case generateThree
    /// Trocar parte das fotos dos murais não fixados por fotos da área da meta nova.
    case includeInCurrent
    /// Nada muda.
    case notNow
}

/// O que aconteceu, para a tela confirmar à pessoa.
public struct NewGoalBoardsOutcome: Sendable, Equatable {
    /// A reserva inteira depois da regra (murais antigos, alterados e novos).
    public var boards: [Board]
    /// Murais novos (opção "Gerar 3 murais").
    public var addedBoardIDs: [UUID]
    /// Murais que ganharam fotos da meta nova (opção "Incluir nos murais atuais").
    public var changedBoardIDs: [UUID]
    /// Por que algo esperado não aconteceu (ex.: sem fotos da área da meta nova).
    public var issues: [NewGoalBoardsIssue]

    /// Rodada 7a: o app monta o resultado do "Gerar 3 murais" pelo gerador novo (BoardGeneration).
    public init(boards: [Board], addedBoardIDs: [UUID], changedBoardIDs: [UUID], issues: [NewGoalBoardsIssue]) {
        self.boards = boards
        self.addedBoardIDs = addedBoardIDs
        self.changedBoardIDs = changedBoardIDs
        self.issues = issues
    }
}

public enum NewGoalBoardsIssue: Sendable, Equatable {
    /// O catálogo não tem foto da área da meta nova: os murais saíram sem ela ou não mudaram.
    case noPhotosForArea(LifeArea)
    /// Um dos 3 murais não pôde ser montado.
    case assemblyFailed(BoardAssemblyFailure)
    /// Nenhum mural podia ser alterado (todos fixados ou escondidos).
    case noEditableBoards
}

/// A regra por trás da folha "Gerar murais com esta meta?".
public enum NewGoalBoardsPlanner {
    /// Layouts dos 3 murais novos, um de cada para variar.
    public static let generatedLayouts: [BoardLayout] = [.six, .four, .nine]

    /// Quantas fotos da meta nova entram num mural de `n` fotos: 1/4 arredondado para cima
    /// (1 de 4, 2 de 6, 3 de 9). É a mesma conta do `BoardAssembler` para `requiredArea`.
    public static func newGoalSlots(for layout: BoardLayout) -> Int { (layout.photoCount + 3) / 4 }

    /// Aplica a escolha.
    ///
    /// - `existingGoals` não inclui `newGoal`.
    /// - `affirmations`: frases para os murais novos (vêm da IA ou da biblioteca), usadas em ordem.
    public static func apply(
        _ choice: NewGoalBoardsChoice,
        newGoal: Goal,
        existingGoals: [Goal],
        boards: [Board],
        focusArea: LifeArea?,
        catalog: PhotoCatalog,
        today: DayKey,
        affirmations: [String] = [],
        variant: Int = 0
    ) -> NewGoalBoardsOutcome {
        switch choice {
        case .notNow:
            return NewGoalBoardsOutcome(boards: boards, addedBoardIDs: [], changedBoardIDs: [], issues: [])
        case .generateThree:
            return generateThree(newGoal: newGoal, existingGoals: existingGoals, boards: boards,
                                 focusArea: focusArea, catalog: catalog, today: today, affirmations: affirmations,
                                 variant: variant)
        case .includeInCurrent:
            return includeInCurrent(newGoal: newGoal, existingGoals: existingGoals, boards: boards,
                                    focusArea: focusArea, catalog: catalog)
        }
    }

    // MARK: - Gerar 3 murais

    private static func generateThree(
        newGoal: Goal, existingGoals: [Goal], boards: [Board], focusArea: LifeArea?,
        catalog: PhotoCatalog, today: DayKey, affirmations: [String], variant: Int
    ) -> NewGoalBoardsOutcome {
        var result = boards
        var added: [UUID] = []
        var issues: [NewGoalBoardsIssue] = []
        if catalog.photos(in: newGoal.area).isEmpty {
            issues.append(.noPhotosForArea(newGoal.area))
        }
        var avoid = Set(boards.flatMap { $0.photos.map(\.id) })
        // Rodada 6b, item 47: os 3 murais são da área da meta nova e só usam fotos dela (antes, metade vinha
        // do foco do mês e o resto das outras metas, com a frase da meta nova).
        let area = newGoal.area
        let goals = (existingGoals + [newGoal]).filter { $0.area == area }
        let areaCatalog = PhotoCatalog(catalog.photos(in: area).isEmpty ? [:] : [area: catalog.photos(in: area).map(\.id)],
                                       repeatsToFill: catalog.repeatsToFill)
        for (i, layout) in generatedLayouts.enumerated() {
            // `variant` (rodada 6b, "Gerar outros"): outra rodada no mesmo dia dá outros murais, com outros ids.
            let salt = variant == 0 ? "" : ".v\(variant)"
            let seed = StableHash.fnv1a("lumea.novameta.\(newGoal.id.uuidString).\(today.dayNumber).\(i)\(salt)")
            let request = BoardAssemblyRequest(
                goals: goals, focusArea: area, layout: layout, catalog: areaCatalog, createdOn: today,
                affirmation: affirmations.isEmpty ? nil : affirmations[i % affirmations.count],
                avoidPhotoIDs: avoid, seed: seed
            )
            switch BoardAssembler.assemble(request) {
            case .success(let assembly):
                var board = assembly.board
                board.area = area
                result.append(board)
                added.append(board.id)
                avoid.formUnion(assembly.board.photos.map(\.id))
            case .failure(let failure):
                issues.append(.assemblyFailed(failure))
            }
        }
        return NewGoalBoardsOutcome(boards: result, addedBoardIDs: added, changedBoardIDs: [], issues: issues)
    }

    // MARK: - Incluir nos murais atuais

    /// Em cada mural não fixado e não escondido, troca fotos por fotos da área da meta nova
    /// até ela ter `newGoalSlots` fotos. Sai primeiro a foto da área de menor peso no ranking;
    /// as do foco do mês saem por último. Fotos da meta nova não se repetem no mesmo mural e,
    /// quando dá, variam entre murais.
    private static func includeInCurrent(
        newGoal: Goal, existingGoals: [Goal], boards: [Board], focusArea: LifeArea?, catalog: PhotoCatalog
    ) -> NewGoalBoardsOutcome {
        let newPhotos = catalog.photos(in: newGoal.area)
        let editable = boards.filter { !$0.isPinned && !$0.isHidden }
        guard !editable.isEmpty else {
            return NewGoalBoardsOutcome(boards: boards, addedBoardIDs: [], changedBoardIDs: [],
                                        issues: [.noEditableBoards])
        }
        guard !newPhotos.isEmpty else {
            return NewGoalBoardsOutcome(boards: boards, addedBoardIDs: [], changedBoardIDs: [],
                                        issues: [.noPhotosForArea(newGoal.area)])
        }

        let goals = existingGoals + [newGoal]
        let areaWeights = GoalRanking.areaWeights(existingGoals)
        // Ordem de saída: foco por último; depois menor peso sai primeiro; depois a ordem das áreas.
        func removalRank(_ area: LifeArea) -> (Int, Double, Int) {
            (area == focusArea ? 1 : 0, areaWeights[area] ?? 0, area.order)
        }

        var usage: [String: Int] = [:]   // quantas vezes cada foto da meta nova já foi usada
        var changed: [UUID] = []
        var result = boards
        for index in result.indices where !result[index].isPinned && !result[index].isHidden {
            var board = result[index]
            let target = newGoalSlots(for: board.layout)
            let already = board.photos.filter { $0.area == newGoal.area }.count
            var toAdd = target - already
            if toAdd <= 0 {
                if !board.goalIDs.contains(newGoal.id) {
                    board.goalIDs = orderedGoalIDs(board: board, goals: goals)
                    result[index] = board
                    changed.append(board.id)
                }
                continue
            }
            let inBoard = Set(board.photos.map(\.id))
            var options = newPhotos.filter { !inBoard.contains($0.id) }
            // Menos usadas primeiro; empate pela ordem do catálogo.
            options = options.enumerated().sorted { a, b in
                let ua = usage[a.element.id] ?? 0, ub = usage[b.element.id] ?? 0
                return ua != ub ? ua < ub : a.offset < b.offset
            }.map(\.element)
            toAdd = min(toAdd, options.count)
            guard toAdd > 0 else { continue }

            let slots = board.photos.indices
                .filter { board.photos[$0].area != newGoal.area }
                .sorted { a, b in
                    let ra = removalRank(board.photos[a].area), rb = removalRank(board.photos[b].area)
                    if ra != rb { return ra < rb }
                    return a > b
                }
            for (slot, photo) in zip(slots.prefix(toAdd), options) {
                board.photos[slot] = photo
                usage[photo.id, default: 0] += 1
            }
            board.goalIDs = orderedGoalIDs(board: board, goals: goals)
            result[index] = board
            changed.append(board.id)
        }
        return NewGoalBoardsOutcome(boards: result, addedBoardIDs: [], changedBoardIDs: changed, issues: [])
    }

    /// Metas do mural depois da troca: as que têm foto da sua área no mural, em ordem de prioridade
    /// (mesma regra do `BoardAssembler`). A meta nova entra; meta cuja área saiu do mural sai.
    private static func orderedGoalIDs(board: Board, goals: [Goal]) -> [UUID] {
        let areas = Set(board.photos.map(\.area))
        return GoalRanking.ordered(goals).filter { areas.contains($0.area) }.map(\.id)
    }
}
