import SwiftUI
import LumeaCore

/// Entrada do app.
@main
struct LumeaApp: App {
    @State private var model = AppModel.make()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
        }
    }
}
