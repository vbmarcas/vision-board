import SwiftUI
import LumeaCore

/// Entrada do app. Rodada 3, item 9: o app mínimo que abre e mostra o nome.
@main
struct LumeaApp: App {
    var body: some Scene {
        WindowGroup {
            Text(AppIdentity.name)
                .accessibilityIdentifier("app.nome")
        }
    }
}
