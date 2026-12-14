import SwiftUI
import LumeaCore

/// Entrada do app.
@main
struct LumeaApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @State private var model = AppModel.make()
    @Environment(\.scenePhase) private var scenePhase
    @State private var started = false

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                // Miniaturas das fotos do pacote e da pessoa nos murais (rodada 5a).
                .environment(\.photoImage, { PhotoLibrary.image($0, maxPixel: $1) })
                .onOpenURL { model.open($0) }
                .task {
                    NotificationRouter.shared.onTab = { model.requestedTab = $0 }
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
