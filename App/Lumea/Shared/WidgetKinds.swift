import Foundation

/// Links do app (decisão 38): o mural abre Murais; as ações do dia e o foco abrem Metas.
/// Usados pelos widgets (`widgetURL`) e pelo toque na notificação.
enum AppLink {
    static let scheme = "lumea"
    static let boardsHost = "murais"
    static let goalsHost = "metas"
    static let youHost = "voce"
    static let boards = URL(string: "lumea://murais")!
    static let goals = URL(string: "lumea://metas")!
}

/// Nomes dos widgets: o app usa para pedir atualização quando o mural muda.
enum WidgetKinds {
    static let board = "LumeaMuralDoDia"
    static let affirmation = "LumeaAfirmacao"
    static let lock = "LumeaTelaDeBloqueio"
}
