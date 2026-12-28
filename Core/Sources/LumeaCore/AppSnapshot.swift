import Foundation

/// Ajustes da pessoa guardados no aparelho.
public struct AppSettings: Codable, Sendable, Equatable {
    /// Consentimento da IA: a linha do onboarding (tela 4) liga; o interruptor em Você desliga.
    public var aiConsent: Bool
    /// UUID aleatório da instalação, enviado como `X-Lumea-Instalacao`. Não é dado pessoal.
    public var installationID: UUID
    public var onboardingDone: Bool
    public var notifications: NotificationSettings
    /// Nome antigo, sem uso: quem diz se há conta é o app (`AccountService`, rodada 9).
    public var iCloudSync: Bool
    /// Última situação da assinatura que a loja confirmou.
    public var lastKnownSubscription: SubscriptionStatus?
    /// Dia da revisão da semana (1 = domingo … 7 = sábado). `nil`: domingo.
    public var reviewWeekday: Int?
    /// Semana (`DayKey.weekIndex`) da última revisão concluída.
    public var lastReviewWeek: Int?
    /// De onde vêm as fotos dos murais (rodada 6b, item 44). Padrão: as do Lumea e as da pessoa.
    public var boardPhotos: BoardPhotoChoice
    /// O conserto do item 47 (rodada 6b) já rodou: fotos sem área organizadas e murais da área remontados.
    /// 0: ainda não. Sobe quando a regra mudar de novo.
    public var areaFixVersion: Int
    /// "Trocar só entre os favoritos" (rodada 7a, item 52), em Você → Tela de bloqueio. Padrão: desligado.
    public var rotateOnlyFavorites: Bool
    /// A versão do motor de separação de fotos que já passou pelas fotos importadas (rodada 7a, item 54).
    /// 0 ou 1: ainda não passou pelo motor novo (`PhotoAreaEngine.version`).
    public var photoEngineVersion: Int
    /// O onboarding em andamento (rodada 7b, item 60): as respostas e a tela. `nil` antes de começar e depois do fim.
    public var onboarding: OnboardingProgress?
    /// Imagens de fé nos murais (tela 2b, decisão 26). `nil`: decide pelo texto das metas, como antes.
    public var faithImages: Bool?
    /// Áreas do "Meu ano" que ainda não têm meta (as outras do foco e as da tela 11 do onboarding).
    public var yearAreas: [LifeArea]
    /// "Guardar também as minhas fotos" (rodada 9): com a conta, as cópias das fotos dela vão para o iCloud dela. Desligar
    /// deixa só as metas e os murais (para quem está com o iCloud cheio). Sem conta, não faz nada.
    public var accountPhotos: Bool
    /// O lembrete da revisão da semana (rodada 10): no dia escolhido, às 19h. Padrão: ligado, para quem recebe lembretes.
    public var reviewReminder: Bool

    public init(aiConsent: Bool = false, installationID: UUID = UUID(), onboardingDone: Bool = false,
                notifications: NotificationSettings = .default, iCloudSync: Bool = false,
                lastKnownSubscription: SubscriptionStatus? = nil, reviewWeekday: Int? = nil,
                lastReviewWeek: Int? = nil, boardPhotos: BoardPhotoChoice = .mixed,
                areaFixVersion: Int = 0, rotateOnlyFavorites: Bool = false, photoEngineVersion: Int = 0,
                onboarding: OnboardingProgress? = nil, faithImages: Bool? = nil, yearAreas: [LifeArea] = [],
                accountPhotos: Bool = true, reviewReminder: Bool = true) {
        self.aiConsent = aiConsent
        self.installationID = installationID
        self.onboardingDone = onboardingDone
        self.notifications = notifications
        self.iCloudSync = iCloudSync
        self.lastKnownSubscription = lastKnownSubscription
        self.reviewWeekday = reviewWeekday.flatMap { (1...7).contains($0) ? $0 : nil }
        self.lastReviewWeek = lastReviewWeek
        self.boardPhotos = boardPhotos
        self.areaFixVersion = areaFixVersion
        self.rotateOnlyFavorites = rotateOnlyFavorites
        self.photoEngineVersion = photoEngineVersion
        self.onboarding = onboarding
        self.faithImages = faithImages
        self.yearAreas = yearAreas
        self.accountPhotos = accountPhotos
        self.reviewReminder = reviewReminder
    }

    private enum CodingKeys: String, CodingKey {
        case aiConsent, installationID, onboardingDone, notifications, iCloudSync, lastKnownSubscription
        case reviewWeekday, lastReviewWeek, boardPhotos, areaFixVersion, rotateOnlyFavorites, photoEngineVersion
        case onboarding, faithImages, yearAreas, accountPhotos, reviewReminder
    }

    /// Campo ausente (dado antigo) usa o padrão. Sem id salvo, cria um novo.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            aiConsent: try c.decodeIfPresent(Bool.self, forKey: .aiConsent) ?? false,
            installationID: try c.decodeIfPresent(UUID.self, forKey: .installationID) ?? UUID(),
            onboardingDone: try c.decodeIfPresent(Bool.self, forKey: .onboardingDone) ?? false,
            notifications: try c.decodeIfPresent(NotificationSettings.self, forKey: .notifications) ?? .default,
            iCloudSync: try c.decodeIfPresent(Bool.self, forKey: .iCloudSync) ?? false,
            lastKnownSubscription: try c.decodeIfPresent(SubscriptionStatus.self, forKey: .lastKnownSubscription),
            reviewWeekday: try c.decodeIfPresent(Int.self, forKey: .reviewWeekday),
            lastReviewWeek: try c.decodeIfPresent(Int.self, forKey: .lastReviewWeek),
            boardPhotos: (try? c.decodeIfPresent(BoardPhotoChoice.self, forKey: .boardPhotos)) ?? .mixed,
            areaFixVersion: (try? c.decodeIfPresent(Int.self, forKey: .areaFixVersion)) ?? 0,
            rotateOnlyFavorites: (try? c.decodeIfPresent(Bool.self, forKey: .rotateOnlyFavorites)) ?? false,
            photoEngineVersion: (try? c.decodeIfPresent(Int.self, forKey: .photoEngineVersion)) ?? 0,
            onboarding: try? c.decodeIfPresent(OnboardingProgress.self, forKey: .onboarding),
            faithImages: try? c.decodeIfPresent(Bool.self, forKey: .faithImages),
            yearAreas: (try? c.decodeIfPresent([LifeArea].self, forKey: .yearAreas)) ?? [],
            accountPhotos: (try? c.decodeIfPresent(Bool.self, forKey: .accountPhotos)) ?? true,
            reviewReminder: (try? c.decodeIfPresent(Bool.self, forKey: .reviewReminder)) ?? true
        )
    }
}

/// Tudo o que o app guarda, num pacote só. O app grava isto no SwiftData.
public struct AppSnapshot: Codable, Sendable, Equatable {
    public static let schemaVersion = 1

    public var schemaVersion: Int
    public var dreams: [Dream]
    public var goals: [Goal]
    public var boards: [Board]
    public var log: DailyBoardLog
    public var focus: FocusSchedule
    public var settings: AppSettings
    /// Última vez que murais foram gerados (para a regra de renovação).
    public var lastGeneration: DayKey?
    /// Fotos da própria pessoa (rodada 5a). As imagens ficam em arquivos do app; aqui só id e área.
    public var userPhotos: [UserPhoto]
    /// O álbum do iPhone ligado ao app (rodada 6): as fotos novas dele entram sozinhas.
    public var linkedAlbum: LinkedAlbum?

    public init(dreams: [Dream] = [], goals: [Goal] = [], boards: [Board] = [], log: DailyBoardLog = DailyBoardLog(),
                focus: FocusSchedule = FocusSchedule(), settings: AppSettings = AppSettings(), lastGeneration: DayKey? = nil,
                userPhotos: [UserPhoto] = [], linkedAlbum: LinkedAlbum? = nil) {
        self.schemaVersion = Self.schemaVersion
        self.dreams = dreams
        self.goals = goals
        self.boards = boards
        self.log = log
        self.focus = focus
        self.settings = settings
        self.lastGeneration = lastGeneration
        self.userPhotos = userPhotos
        self.linkedAlbum = linkedAlbum
    }

    private enum CodingKeys: String, CodingKey {
        case schemaVersion, dreams, goals, boards, log, focus, settings, lastGeneration, userPhotos, linkedAlbum
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try c.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? Self.schemaVersion
        dreams = try c.decodeIfPresent([Dream].self, forKey: .dreams) ?? []
        goals = try c.decodeIfPresent([Goal].self, forKey: .goals) ?? []
        boards = try c.decodeIfPresent([Board].self, forKey: .boards) ?? []
        log = try c.decodeIfPresent(DailyBoardLog.self, forKey: .log) ?? DailyBoardLog()
        focus = try c.decodeIfPresent(FocusSchedule.self, forKey: .focus) ?? FocusSchedule()
        settings = try c.decodeIfPresent(AppSettings.self, forKey: .settings) ?? AppSettings()
        lastGeneration = try c.decodeIfPresent(DayKey.self, forKey: .lastGeneration)
        userPhotos = try c.decodeIfPresent([UserPhoto].self, forKey: .userPhotos) ?? []
        linkedAlbum = try c.decodeIfPresent(LinkedAlbum.self, forKey: .linkedAlbum)
    }

    /// Lê o pacote salvo. Dado ilegível nunca falha calado: devolve `.unreadable` e o app começa limpo
    /// guardando a cópia ilegível à parte.
    public static func decode(_ data: Data) -> SnapshotLoad {
        if data.isEmpty { return .empty }
        guard let snapshot = try? JSONDecoder().decode(AppSnapshot.self, from: data) else { return .unreadable }
        if snapshot.schemaVersion > schemaVersion { return .newerVersion }
        return .loaded(snapshot)
    }

    public func encoded() -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return (try? encoder.encode(self)) ?? Data()
    }
}

public enum SnapshotLoad: Sendable, Equatable {
    case empty
    case loaded(AppSnapshot)
    case unreadable
    /// Salvo por uma versão mais nova do app: não sobrescrever.
    case newerVersion
}
