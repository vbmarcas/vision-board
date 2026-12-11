import SwiftUI
import LumeaCore

/// Entrada do app.
@main
struct LumeaApp: App {
    @State private var model = AppModel.make()
    @Environment(\.scenePhase) private var scenePhase
    @State private var started = false

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .task {
                    await model.start()
                    started = true
                }
                .onChange(of: scenePhase) { _, phase in
                    guard phase == .active, started else { return }
                    Task { await model.becameActive() }
                }
        }
    }
}
