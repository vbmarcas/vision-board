import Foundation

/// Links do app (decisão 56): os passos e o mural do dia abrem Hoje; o mural do widget pequeno abre Murais; a meta do foco abre Metas.
/// Usados pelos widgets (`widgetURL`) e pelo toque na notificação.
enum AppLink {
    static let scheme = "lumea"
    static let todayHost = "hoje"
    static let boardsHost = "murais"
    static let goalsHost = "metas"
    static let youHost = "voce"
    static let today = URL(string: "lumea://hoje")!
    static let boards = URL(string: "lumea://murais")!
    static let goals = URL(string: "lumea://metas")!
}

/// Nomes dos widgets: o app usa para pedir atualização quando o mural muda.
enum WidgetKinds {
    static let board = "LumeaMuralDoDia"
    static let affirmation = "LumeaAfirmacao"
    static let lock = "LumeaTelaDeBloqueio"
}
