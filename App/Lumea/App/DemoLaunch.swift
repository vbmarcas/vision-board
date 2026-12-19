import Foundation
import LumeaCore

/// Telas que abrem direto por argumento de abertura (`-demo -tela <id>`), para as fotos do LumeaUITests.
/// Só funciona nos builds Debug e Personal (LUMEA_DEMO); no Release o app ignora os argumentos.
enum DemoScreen: String, CaseIterable {
    case welcome = "01-boas-vindas"
    case areas = "02-areas"
    case dream = "03-sonho"
    case plan = "04-plano"
    case firstBoard = "05-primeiro-mural"
    case affirmation = "06-afirmacao"
    case photosAccess = "07-acesso-fotos"
    case reminder = "08-lembrete"
    case paywall = "09-assinatura"
    case paywallNoReminders = "09-assinatura-sem-lembretes"
    case boards = "10-murais"
    case boardOpen = "11-mural-aberto"
    case goals = "12-metas"
    case goalsEnd = "12-metas-fim"
    case goalDetail = "13-meta"
    case newGoalSheet = "14-folha-gerar-murais"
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
    case step1 = "35-passo-1"
    case step2 = "35-passo-2"
    case step3 = "35-passo-3"
    case step4 = "35-passo-4"
    case step5 = "35-passo-5"

    /// A tela do passo a passo das fotos 35-passo-N (0 a 4).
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
