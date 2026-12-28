import Foundation
import LumeaCore

/// Telas que abrem direto por argumento de abertura (`-demo -tela <id>`), para as fotos do LumeaUITests.
/// Só funciona nos builds Debug e Personal (LUMEA_DEMO); no Release o app ignora os argumentos.
enum DemoScreen: String, CaseIterable {
    // Rodada 7b: o onboarding novo (decisão 49). Os nomes que já existiam ficam (01, 02, 03, 07, 08, 09);
    // os das telas novas começam com "onb-".
    case welcome = "01-boas-vindas"
    case areas = "02-areas"
    case faith = "onb-02b-fe"
    case dream = "03-sonho"
    case today = "onb-04-hoje"
    case breath = "onb-05-respiro"
    case tried = "onb-06-ja-tentou"
    case whyNot = "onb-06b-por-que-nao-deu"
    // Rodada 8b: as perguntas primeiro; as fotos num pedido só, no fim.
    case firstStep = "onb-07-seu-plano"
    case commitment = "onb-08-compromisso"
    case photos = "onb-09-fotos"
    case myPhotos = "onb-09b-seu-album"
    case building = "onb-10-montando"
    case lockDemo = "onb-11-demonstracao"
    case result = "onb-12-resultado"
    case paywall = "09-assinatura"
    case paywallNoReminders = "09-assinatura-sem-lembretes"
    case congrats = "onb-14-parabens"
    case nextSteps = "onb-15-a-seguir"
    /// As duas telas de permissão do passo 15 (desenho do aviso, uma linha e "Continuar").
    case photosAccess = "07-acesso-fotos"
    case reminder = "08-lembrete"
    case boards = "10-murais"
    case boardOpen = "11-mural-aberto"
    case goals = "12-metas"
    case goalsEnd = "12-metas-fim"
    case goalDetail = "13-meta"
    case generateSheet = "14-folha-gerar-murais"
    case boardsEnd = "15-murais-fim"
    case lockGuide = "16-guia-bloqueio"
    case shortcutGuide = "16-guia-atalho"
    case listen = "17-ouvir"
    case player = "18-player"
    case you = "19-voce"
    case homeWidgets = "20-widgets"
    case homeWidgetsHidden = "20-widgets-escondidos"
    case lockScreen = "21-tela-de-bloqueio"
    case lockWidgets = "21-widgets-bloqueio"
    case lockWidgetsHidden = "21-widgets-bloqueio-escondidos"
    case newGoalForm = "22-meta-nova-plano"
    case newGoalReady = "22-meta-nova-pronto"
    case review = "23-revisao"
    case reviewAdjust = "24-revisao-ajustes"
    case reviewDone = "25-revisao-fim"
    case photoReview = "26-suas-fotos-conferencia"
    case photoGuide = "27-guia-fotos"
    case credits = "28-creditos"
    case userPhotos = "29-suas-fotos"
    // Rodada 5b: o mural aberto sem acesso às Fotos (texto da 4e) e o mural do dia de cada área.
    case boardOpenNoAccess = "11-mural-aberto-sem-acesso"
    case areaHealth = "30-mural-health_body"
    case areaFinances = "30-mural-finances"
    case areaCareer = "30-mural-career"
    case areaStudies = "30-mural-studies"
    case areaSelfCare = "30-mural-self_care"
    case areaLove = "30-mural-love"
    case areaFamily = "30-mural-family"
    case areaSpirituality = "30-mural-spirituality"
    case areaHome = "30-mural-home"
    case areaTravel = "30-mural-travel"
    case areaGrowth = "30-mural-personal_growth"
    case areaLeisure = "30-mural-leisure"

    // Rodada 6: importar um álbum e o passo a passo visual.
    case albums = "31-albuns"
    case albumImporting = "32-importando"
    case albumLinked = "33-album-ligado"
    case batchReview = "34-conferencia-lote"
    // Rodada 9: a conta, a assinatura, os lembretes, a privacidade e a ajuda.
    case account = "36-conta"
    case accountOn = "36-conta-ligada"
    case accountDelete = "37-apagar-conta"
    case accountDeleted = "37-conta-apagada"
    case haveAccount = "38-ja-tenho-conta"
    case subscription = "39-assinatura-em-voce"
    case reminders = "40-lembretes"
    case privacy = "41-privacidade"
    case help = "42-ajuda"
    case testTools = "43-ferramentas-de-teste"
    // Rodada 10: a aba Hoje e as telas que mudaram de jeito.
    case day = "44-hoje"
    case dayEnd = "44-hoje-fim"
    case boardEdit = "45-editar-mural"
    case goalEdit = "46-editar-meta"
    case step1 = "35-passo-1"
    case step2 = "35-passo-2"
    case step3 = "35-passo-3"

    /// A tela do onboarding que este nome abre, ou `nil` fora do onboarding.
    var onboardingScreen: OnboardingScreen? {
        switch self {
        case .welcome: .welcome
        case .areas: .areas
        case .faith: .faith
        case .dream: .dream
        case .today: .today
        case .breath: .breath
        case .tried: .tried
        case .whyNot: .whyNot
        case .firstStep: .firstStep
        case .commitment: .commitment
        case .photos: .photos
        case .myPhotos: .myPhotos
        case .building: .building
        case .lockDemo: .demo
        case .result: .result
        case .paywall, .paywallNoReminders: .offer
        case .congrats: .congrats
        case .nextSteps: .nextSteps
        default: nil
        }
    }

    /// A tela do passo a passo das fotos 35-passo-N (0 a 2).
    var stepIndex: Int? {
        guard rawValue.hasPrefix("35-passo-"), let n = Int(rawValue.dropFirst("35-passo-".count)) else { return nil }
        return n - 1
    }

    /// A área das fotos 30-mural-<área>.
    var area: LifeArea? {
        guard rawValue.hasPrefix("30-mural-") else { return nil }
        return LifeArea(rawValue: String(rawValue.dropFirst("30-mural-".count)))
    }
}

enum DemoLaunch {
    /// `true` quando o app abriu em modo de demonstração (dados de exemplo, nada gravado, IA falsa).
    static var isDemo: Bool {
        #if LUMEA_DEMO
        return ProcessInfo.processInfo.arguments.contains("-demo")
        #else
        return false
        #endif
    }

    /// A conta das fotos das telas: nada é lido nem gravado.
    @MainActor static var account: AccountService? {
        #if LUMEA_DEMO
        let on: [DemoScreen] = [.accountOn, .accountDelete, .you, .nextSteps]
        // 14:32 de hoje: a linha "Última vez" sai igual em todas as fotos.
        let last = Calendar.current.date(bySettingHour: 14, minute: 32, second: 0, of: Date()) ?? Date()
        return AccountService.demo(signedIn: screen.map { on.contains($0) } ?? false, at: last)
        #else
        return nil
        #endif
    }

    static var screen: DemoScreen? {
        #if LUMEA_DEMO
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-tela"), i + 1 < args.count else { return nil }
        return DemoScreen(rawValue: args[i + 1])
        #else
        return nil
        #endif
    }
}
