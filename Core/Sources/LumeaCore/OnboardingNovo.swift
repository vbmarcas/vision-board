import Foundation

// Rodada 7b (decisão 49, itens 59 e 60): o onboarding novo, com a estrutura do fluxo de referência
// (docs/onboarding/REFERENCIA_FLUXO.md) e nada do texto, da arte ou do nome dele.
// Aqui fica só a máquina do fluxo: a ordem, as condicionais, o voltar que pula, retomar e o que é salvo.
// As telas ficam no app (Screens/Onboarding.swift).

/// As telas, na ordem. 2b (fé), 6b (por que não deu) e 14 (parabéns) só aparecem às vezes.
///
/// Rodada 8b (decisão 54): as perguntas primeiro e as fotos uma vez só, no fim, logo antes de montar os murais. Antes
/// elas vinham no meio (tela 7) e o app pedia de novo logo depois do onboarding. "Mais sonhos" saiu: repetia a
/// pergunta das áreas, que a tela 2 já faz sem teto (decisão 50).
public enum OnboardingScreen: String, Codable, CaseIterable, Sendable {
    /// 1 · Boas-vindas, com "Já tenho conta".
    case welcome
    /// 2 · As áreas em foco (1 ou mais; decisão 50).
    case areas
    /// 2b · Imagens de fé nos murais. Só com Espiritualidade marcada.
    case faith
    /// 3 · O sonho da 1ª área (ficha, texto ou "depois").
    case dream
    /// 4 · O que mais atrapalha hoje.
    case today
    /// 5 · Respiro: some sozinho.
    case breath
    /// 6 · O que ela já tentou.
    case tried
    /// 6b · Por que não deu. Só para quem já tentou alguma coisa.
    case whyNot
    /// 7 · "Seu plano": os passos da meta da área 1. Só quando ela escreveu o sonho.
    case firstStep
    /// 8 · Compromisso: segurar para o sim, tocar para o não.
    case commitment
    /// 9 · De onde vêm as fotos dos murais: as dela ou as do Lumea. O único momento em que se fala de fotos.
    case photos
    /// 9b · Como montar o álbum, a escolha dele e o que entrou. Só com "Usar as minhas fotos".
    case myPhotos
    /// 10 · O primeiro mural se montando: tela cheia, sai sozinha, sem voltar.
    case building
    /// 11 · A tela de bloqueio desenhada, com as setas uma por vez.
    case demo
    /// 12 · O resumo do que ela respondeu.
    case result
    /// 13 · A oferta, com fechar e "Continuar grátis". Quem assina não vê.
    case offer
    /// 14 · Parabéns: só depois de uma compra.
    case congrats
    /// 15 · O que vem a seguir: lembrete e tela de bloqueio.
    case nextSteps
}

/// 4 · O que mais atrapalha.
public enum OnboardingObstacle: String, Codable, CaseIterable, Sendable {
    case time, forget, motivation, whereToStart, other
}

/// 6 · O que ela já tentou, na ordem da tela (item 66). "Nada ainda" não vai junto com as outras.
/// O antigo "Pinterest" saiu da lista: uma resposta antiga com ele é lida como "Apps de metas".
public enum OnboardingTried: String, Codable, CaseIterable, Sendable {
    case lists, goalApps, planner, journal, paperBoard, reminders, nothing

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        if raw == "pinterest" { self = .goalApps; return }
        guard let value = Self(rawValue: raw) else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: raw))
        }
        self = value
    }
}

/// 3 · As ideias do sonho ligam e desligam (item 63): as ligadas entram no texto separadas por ", ",
/// sem apagar o que ela escreveu; tocar de novo tira a ideia do texto.
public enum DreamIdeaText {
    /// O chip fica marcado quando o texto contém a ideia (sem diferença de maiúscula).
    public static func contains(_ idea: String, in text: String) -> Bool {
        let idea = idea.trimmingCharacters(in: .whitespaces)
        return !idea.isEmpty && text.range(of: idea, options: .caseInsensitive) != nil
    }

    /// Liga ou desliga a ideia no texto.
    public static func toggle(_ idea: String, in text: String) -> String {
        let idea = idea.trimmingCharacters(in: .whitespaces)
        guard !idea.isEmpty else { return text }
        if let range = text.range(of: idea, options: .caseInsensitive) {
            var before = String(text[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
            var after = String(text[range.upperBound...]).trimmingCharacters(in: .whitespaces)
            // Tira também a vírgula que a separava: a de antes ou, se não houver, a de depois.
            if before.hasSuffix(",") {
                before = String(before.dropLast()).trimmingCharacters(in: .whitespaces)
            } else if after.hasPrefix(",") {
                after = String(after.dropFirst()).trimmingCharacters(in: .whitespaces)
            }
            // A emenda: colada na vírgula que sobrou, ou com um espaço só.
            let joint = before.isEmpty || after.isEmpty || after.hasPrefix(",") || after.hasPrefix(".") ? "" : " "
            let rest = after.hasPrefix(",") && before.isEmpty
                ? String(after.dropFirst()).trimmingCharacters(in: .whitespaces) : after
            return (before + joint + rest).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        var base = text.trimmingCharacters(in: .whitespacesAndNewlines)
        while base.hasSuffix(",") { base = String(base.dropLast()).trimmingCharacters(in: .whitespaces) }
        return base.isEmpty ? idea : base + ", " + idea
    }
}

/// As respostas do onboarding. Cada uma é salva na hora, junto com a tela em que ela está.
public struct OnboardingAnswers: Codable, Equatable, Sendable {
    /// As áreas em foco, na ordem em que ela tocou (a 1ª é a do sonho e a do primeiro mural). Sem teto (decisão 50).
    public var areas: [LifeArea]
    /// Imagens de fé nos murais (decisão 26). `nil`: ainda não respondeu.
    public var faithImages: Bool?
    /// O sonho da 1ª área, como ela escreveu. `nil` ou vazio: "depois".
    public var dream: String?
    public var obstacles: [OnboardingObstacle]
    /// 4 · "Outro", com as palavras dela (opcional). Some quando ela desmarca "Outro".
    public var obstacleOther: String?
    public var tried: [OnboardingTried]
    /// 9 · `true`: "Usar as minhas fotos". `false`: "Usar as fotos do Lumea". `nil`: ainda não respondeu.
    public var ownPhotos: Bool?
    /// As fotos dela escolhidas na tela 9b (já guardadas como `UserPhoto`): as do álbum inteiro ou as uma a uma.
    public var photoIDs: [UUID]
    /// Item 64: o nome do álbum trazido inteiro na tela 9b; `nil` quando ela escolheu uma a uma.
    public var albumTitle: String?
    /// Item 71: "Nos seus murais", quando ela tocou numa opção (sem toque, vale a sugerida pelo número de fotos).
    public var boardPhotos: BoardPhotoChoice?
    /// A meta criada no "montando", para trocar se ela voltar e montar de novo.
    public var goalID: UUID?
    /// Rodada 8a, tela 7 "Seu plano": o que ela marcou. A meta nasce com estes passos no "montando".
    public var plan: PlanChoice?
    /// Os murais criados no "montando".
    public var boardIDs: [UUID]
    /// O "montando" terminou: a meta e os murais existem.
    public var boardsReady: Bool
    /// 8 · `true`: segurou o sim. `false`: tocou no não.
    public var committed: Bool?
    /// Uma compra confirmada pela Apple na oferta.
    public var purchased: Bool
    /// "Já tenho conta" nas boas-vindas achou a assinatura: vai direto para o fim.
    public var restoredAtWelcome: Bool
    /// 15 · Os dois passos de "O que vem a seguir" (feitos, aceitando ou não o aviso do iPhone).
    public var reminderStepDone: Bool
    public var lockStepDone: Bool

    public init(areas: [LifeArea] = [], faithImages: Bool? = nil, dream: String? = nil,
                obstacles: [OnboardingObstacle] = [], obstacleOther: String? = nil, tried: [OnboardingTried] = [],
                ownPhotos: Bool? = nil, photoIDs: [UUID] = [], albumTitle: String? = nil, boardPhotos: BoardPhotoChoice? = nil,
                goalID: UUID? = nil, plan: PlanChoice? = nil, boardIDs: [UUID] = [], boardsReady: Bool = false,
                committed: Bool? = nil, purchased: Bool = false, restoredAtWelcome: Bool = false,
                reminderStepDone: Bool = false, lockStepDone: Bool = false) {
        self.areas = areas
        self.faithImages = faithImages
        self.dream = dream
        self.obstacles = obstacles
        self.obstacleOther = obstacleOther
        self.tried = tried
        self.ownPhotos = ownPhotos
        self.photoIDs = photoIDs
        self.albumTitle = albumTitle
        self.boardPhotos = boardPhotos
        self.goalID = goalID
        self.plan = plan
        self.boardIDs = boardIDs
        self.boardsReady = boardsReady
        self.committed = committed
        self.purchased = purchased
        self.restoredAtWelcome = restoredAtWelcome
        self.reminderStepDone = reminderStepDone
        self.lockStepDone = lockStepDone
    }

    private enum CodingKeys: String, CodingKey {
        case areas, faithImages, dream, obstacles, obstacleOther, tried, ownPhotos, photoIDs, albumTitle, boardPhotos, goalID, plan, boardIDs, boardsReady
        case committed, purchased, restoredAtWelcome, reminderStepDone, lockStepDone
    }

    /// Campo ausente ou estranho usa o padrão: nunca perde o resto das respostas.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            areas: (try? c.decodeIfPresent([LifeArea].self, forKey: .areas)) ?? [],
            faithImages: try? c.decodeIfPresent(Bool.self, forKey: .faithImages),
            dream: try? c.decodeIfPresent(String.self, forKey: .dream),
            obstacles: (try? c.decodeIfPresent([OnboardingObstacle].self, forKey: .obstacles)) ?? [],
            obstacleOther: try? c.decodeIfPresent(String.self, forKey: .obstacleOther),
            tried: Self.unique((try? c.decodeIfPresent([OnboardingTried].self, forKey: .tried)) ?? []),
            ownPhotos: try? c.decodeIfPresent(Bool.self, forKey: .ownPhotos),
            photoIDs: (try? c.decodeIfPresent([UUID].self, forKey: .photoIDs)) ?? [],
            albumTitle: try? c.decodeIfPresent(String.self, forKey: .albumTitle),
            boardPhotos: try? c.decodeIfPresent(BoardPhotoChoice.self, forKey: .boardPhotos),
            goalID: try? c.decodeIfPresent(UUID.self, forKey: .goalID),
            plan: try? c.decodeIfPresent(PlanChoice.self, forKey: .plan),
            boardIDs: (try? c.decodeIfPresent([UUID].self, forKey: .boardIDs)) ?? [],
            boardsReady: (try? c.decodeIfPresent(Bool.self, forKey: .boardsReady)) ?? false,
            committed: try? c.decodeIfPresent(Bool.self, forKey: .committed),
            purchased: (try? c.decodeIfPresent(Bool.self, forKey: .purchased)) ?? false,
            restoredAtWelcome: (try? c.decodeIfPresent(Bool.self, forKey: .restoredAtWelcome)) ?? false,
            reminderStepDone: (try? c.decodeIfPresent(Bool.self, forKey: .reminderStepDone)) ?? false,
            lockStepDone: (try? c.decodeIfPresent(Bool.self, forKey: .lockStepDone)) ?? false
        )
    }

    /// Sem repetir (um "pinterest" antigo e um "goalApps" viram um só).
    private static func unique(_ list: [OnboardingTried]) -> [OnboardingTried] {
        var result: [OnboardingTried] = []
        for item in list where !result.contains(item) { result.append(item) }
        return result
    }

    // MARK: Respostas

    /// O sonho sem espaços nas pontas; `nil` quando ela deixou para depois.
    public var dreamText: String? {
        let text = (dream ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return text.isEmpty ? nil : text
    }

    /// A área do sonho e da meta: a 1ª que ela tocou.
    public var mainArea: LifeArea? { areas.first }

    /// Liga ou desliga uma área (quantas ela quiser). Sem Espiritualidade, a resposta da fé deixa de valer.
    public mutating func toggleArea(_ area: LifeArea) {
        if let i = areas.firstIndex(of: area) {
            areas.remove(at: i)
        } else {
            areas.append(area)
        }
        if !areas.contains(.spirituality) { faithImages = nil }
    }

    public mutating func toggleObstacle(_ obstacle: OnboardingObstacle) {
        if let i = obstacles.firstIndex(of: obstacle) { obstacles.remove(at: i) } else { obstacles.append(obstacle) }
        if !obstacles.contains(.other) { obstacleOther = nil }
    }

    /// 6b · Mostra só o texto da primeira resposta marcada, na ordem das fichas (ONBOARDING_NOVO.md).
    public var whyNotAnswer: OnboardingTried? {
        OnboardingTried.allCases.first { $0 != .nothing && tried.contains($0) }
    }

    /// "Nada ainda" tira as outras; qualquer outra tira o "Nada ainda".
    public mutating func toggleTried(_ item: OnboardingTried) {
        if let i = tried.firstIndex(of: item) {
            tried.remove(at: i)
        } else if item == .nothing {
            tried = [.nothing]
        } else {
            tried.removeAll { $0 == .nothing }
            tried.append(item)
        }
    }

    /// 6b aparece para quem marcou algo diferente de "Nada ainda".
    public var showsWhyNot: Bool { tried.contains { $0 != .nothing } }

    /// As áreas do ano além da 1ª, que já tem a meta.
    public var yearAreas: [LifeArea] { Array(areas.dropFirst()) }
}

/// As regras do fluxo (item 60). Funções puras: o app só pergunta.
public enum OnboardingPath {
    /// Quanto as telas que saem sozinhas ficam na tela.
    public static let breathSeconds = 2.5
    public static let buildingSeconds = 3.0

    /// A tela entra no caminho desta pessoa?
    public static func includes(_ screen: OnboardingScreen, _ answers: OnboardingAnswers, isSubscriber: Bool) -> Bool {
        switch screen {
        case .faith: answers.areas.contains(.spirituality)
        case .whyNot: answers.showsWhyNot
        case .firstStep: answers.dreamText != nil
        case .myPhotos: answers.ownPhotos == true
        case .offer: !isSubscriber
        case .congrats: answers.purchased
        default: true
        }
    }

    /// O caminho inteiro, como está agora.
    public static func screens(_ answers: OnboardingAnswers, isSubscriber: Bool) -> [OnboardingScreen] {
        OnboardingScreen.allCases.filter { includes($0, answers, isSubscriber: isSubscriber) }
    }

    /// A tela seguinte; `nil` depois da última (o onboarding acabou).
    /// Quem achou a assinatura no "Já tenho conta" vai das boas-vindas direto ao fim.
    public static func next(after screen: OnboardingScreen, _ answers: OnboardingAnswers,
                            isSubscriber: Bool) -> OnboardingScreen? {
        if screen == .welcome && answers.restoredAtWelcome && isSubscriber { return .nextSteps }
        let all = OnboardingScreen.allCases
        guard let i = all.firstIndex(of: screen) else { return nil }
        return all[(i + 1)...].first { includes($0, answers, isSubscriber: isSubscriber) }
    }

    /// Sem voltar: a abertura, o "montando", a oferta e o que vem depois dela.
    public static func canGoBack(_ screen: OnboardingScreen) -> Bool {
        ![.welcome, .building, .offer, .congrats, .nextSteps].contains(screen)
    }

    /// Telas sem botão, que seguem sozinhas.
    public static func advancesAlone(_ screen: OnboardingScreen) -> Bool {
        screen == .breath || screen == .building
    }

    /// A tela de antes, pulando as que saem sozinhas e as condicionais que não apareceram.
    public static func back(from screen: OnboardingScreen, _ answers: OnboardingAnswers,
                            isSubscriber: Bool) -> OnboardingScreen? {
        guard canGoBack(screen) else { return nil }
        let all = OnboardingScreen.allCases
        guard let i = all.firstIndex(of: screen) else { return nil }
        return all[..<i].last { includes($0, answers, isSubscriber: isSubscriber) && !advancesAlone($0) }
    }

    /// Telas de tela cheia: sem barra de progresso.
    public static func isFullScreen(_ screen: OnboardingScreen) -> Bool { screen == .building || screen == .demo }

    /// Da tela 2 à 12: cada tela tem um lugar fixo, então a barra só cresce indo para frente,
    /// mesmo quando uma condicional some.
    public static let progressScreens: [OnboardingScreen] = [
        .areas, .faith, .dream, .today, .breath, .tried, .whyNot, .firstStep, .commitment,
        .photos, .myPhotos, .building, .demo, .result,
    ]

    /// O lugar da tela na barra (1 a `progressTotal`), ou `nil` quando a barra não aparece.
    public static func progressPosition(_ screen: OnboardingScreen) -> Int? {
        guard !isFullScreen(screen), let i = progressScreens.firstIndex(of: screen) else { return nil }
        return i + 1
    }

    public static var progressTotal: Int { progressScreens.count }

    /// O quanto a barra está cheia (0 a 1), ou `nil` sem barra.
    public static func progress(_ screen: OnboardingScreen) -> Double? {
        progressPosition(screen).map { Double($0) / Double(progressTotal) }
    }

    /// O "Continuar" acende? Nas telas de escolha, só com uma resposta.
    public static func canContinue(_ screen: OnboardingScreen, _ answers: OnboardingAnswers) -> Bool {
        switch screen {
        case .areas: !answers.areas.isEmpty
        case .faith: answers.faithImages != nil
        case .today: !answers.obstacles.isEmpty
        case .tried: !answers.tried.isEmpty
        case .photos: answers.ownPhotos != nil
        case .myPhotos: !answers.photoIDs.isEmpty
        default: true
        }
    }
}

/// Onde ela está no onboarding, com as respostas. Fica salvo em `AppSettings.onboarding` a cada toque.
public struct OnboardingProgress: Codable, Equatable, Sendable {
    public var answers: OnboardingAnswers
    /// A tela aberta agora.
    public var current: OnboardingScreen
    /// A última tela concluída (o "Continuar" dela foi tocado).
    public var lastCompleted: OnboardingScreen?
    /// Modo ensaio ("Ver o onboarding de novo (teste)", em Você, só nas versões de teste): o fluxo inteiro
    /// só para olhar. Mostra todas as telas, inclusive a oferta para quem já assina, e nada é gravado
    /// (`AppSettings.save(onboarding:)` e `finish(onboarding:)` não fazem nada). Nunca vai para o arquivo.
    public var rehearsal: Bool

    public init(answers: OnboardingAnswers = OnboardingAnswers(), current: OnboardingScreen = .welcome,
                lastCompleted: OnboardingScreen? = nil, rehearsal: Bool = false) {
        self.answers = answers
        self.current = current
        self.lastCompleted = lastCompleted
        self.rehearsal = rehearsal
    }

    /// O começo do modo ensaio: tela 1, sem respostas.
    public static var rehearsalStart: OnboardingProgress { OnboardingProgress(rehearsal: true) }

    /// No ensaio, o caminho é o de quem não assina, para mostrar a oferta.
    private func subscriber(_ isSubscriber: Bool) -> Bool { isSubscriber && !rehearsal }

    private enum CodingKeys: String, CodingKey { case answers, current, lastCompleted }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        // Quem parou em "Mais sonhos" (saiu na rodada 8b) segue na tela seguinte.
        let saved = (try? c.decodeIfPresent(String.self, forKey: .current)) ?? nil
        let screen = saved == "moreDreams" ? OnboardingScreen.commitment : saved.flatMap { OnboardingScreen(rawValue: $0) }
        self.init(answers: (try? c.decodeIfPresent(OnboardingAnswers.self, forKey: .answers)) ?? OnboardingAnswers(),
                  current: screen ?? .welcome,
                  lastCompleted: try? c.decodeIfPresent(OnboardingScreen.self, forKey: .lastCompleted))
    }

    /// Conclui a tela aberta e vai para a seguinte. Devolve `false` na última (o onboarding acabou).
    @discardableResult
    public mutating func advance(isSubscriber: Bool) -> Bool {
        lastCompleted = current
        guard let next = OnboardingPath.next(after: current, answers, isSubscriber: subscriber(isSubscriber)) else {
            return false
        }
        current = next
        return true
    }

    /// Volta uma tela, pulando as que saem sozinhas e as que não apareceram. `false`: aqui não tem voltar.
    @discardableResult
    public mutating func goBack(isSubscriber: Bool) -> Bool {
        guard let previous = OnboardingPath.back(from: current, answers, isSubscriber: subscriber(isSubscriber)) else {
            return false
        }
        current = previous
        return true
    }

    /// "Já tenho conta" achou a assinatura: direto para "O que vem a seguir".
    public mutating func restoredSubscription() {
        answers.restoredAtWelcome = true
        lastCompleted = .welcome
        current = .nextSteps
    }

    /// Ao reabrir o app: a tela certa, mesmo que o app tenha fechado no meio de uma tela que sai sozinha
    /// ou que as respostas não sustentem mais a tela salva.
    public static func resume(_ saved: OnboardingProgress?, isSubscriber: Bool) -> OnboardingProgress {
        guard var progress = saved else { return OnboardingProgress() }
        let a = progress.answers
        let all = OnboardingScreen.allCases
        func index(_ s: OnboardingScreen) -> Int { all.firstIndex(of: s) ?? 0 }
        var screen = progress.current
        // Sem áreas não há sonho, murais nem resumo.
        if a.areas.isEmpty && index(screen) > index(.areas) && !a.restoredAtWelcome { screen = .areas }
        // Os murais não ficaram prontos: monta de novo.
        else if !a.boardsReady && index(screen) > index(.building) && !a.restoredAtWelcome { screen = .building }
        // O respiro já passou; o parabéns já foi visto.
        else if screen == .breath || screen == .congrats {
            screen = OnboardingPath.next(after: screen, a, isSubscriber: isSubscriber) ?? .nextSteps
        }
        // A tela não vale mais (a oferta para quem já assina, a fé sem Espiritualidade): a seguinte que valer.
        if !OnboardingPath.includes(screen, a, isSubscriber: isSubscriber) {
            screen = all[index(screen)...].first { OnboardingPath.includes($0, a, isSubscriber: isSubscriber) }
                ?? .nextSteps
        }
        progress.current = screen
        return progress
    }
}

extension AppSettings {
    /// Guarda o onboarding e já aplica o que as respostas decidem: as imagens de fé (só com Espiritualidade)
    /// e as áreas do "Meu ano".
    public mutating func save(onboarding progress: OnboardingProgress) {
        guard !progress.rehearsal else { return } // o ensaio não grava nada
        onboarding = progress
        let a = progress.answers
        faithImages = a.areas.contains(.spirituality) ? a.faithImages : nil
        yearAreas = a.yearAreas
    }

    /// Fim do onboarding: não aparece de novo. As escolhas aplicadas ficam.
    public mutating func finishOnboarding() {
        onboardingDone = true
        onboarding = nil
    }

    /// O fim de um onboarding: o de verdade conclui; o ensaio não muda nada.
    public mutating func finish(onboarding progress: OnboardingProgress) {
        guard !progress.rehearsal else { return }
        finishOnboarding()
    }
}
