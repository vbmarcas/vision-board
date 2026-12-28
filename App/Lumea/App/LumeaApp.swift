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
                .environment(\.photoImage, Self.photoReader(model.photosTick))
                .onOpenURL { model.open($0) }
                .task {
                    NotificationRouter.shared.onTab = { model.requestedTab = $0 }
                    // Virou o dia com o app aberto: Hoje, o mural e os passos passam para o dia novo.
                    NotificationCenter.default.addObserver(forName: .NSCalendarDayChanged, object: nil, queue: .main) { _ in
                        MainActor.assumeIsolated { _ = Task { await model.becameActive() } }
                    }
                    await model.start()
                    started = true
                }
                .onChange(of: scenePhase) { _, phase in
                    // Mesmo com a 1ª abertura ainda arrumando as fotos: o que ela mudou precisa ser guardado.
                    if phase == .background {
                        // Item 70: o álbum Lumea se atualiza uma vez, com todas as mudanças juntas.
                        let task = BackgroundTask()
                        task.begin()
                        Task {
                            await model.mirrorLockAlbum()
                            await model.account.flush() // o que mudou agora vai para a conta, se houver uma
                            task.end()
                        }
                        return
                    }
                    guard started, phase == .active else { return }
                    Task { await model.becameActive() }
                }
        }
    }

    /// Quem lê as fotos dos murais. `tick` sobe quando chegam fotos pela conta: guardado no leitor, faz dele outro leitor, e
    /// as telas desenham de novo as que estavam sem imagem.
    private static func photoReader(_ tick: Int) -> PhotoImageProvider {
        return { id, maxPixel in
            _ = tick
            return PhotoLibrary.image(id, maxPixel: maxPixel)
        }
    }
}

/// Uns segundos a mais no segundo plano para o álbum Lumea terminar de se atualizar (item 70).
@MainActor
private final class BackgroundTask {
    private var id = UIBackgroundTaskIdentifier.invalid

    func begin() {
        id = UIApplication.shared.beginBackgroundTask(withName: "lumea.album") { [weak self] in
            MainActor.assumeIsolated { self?.end() } // o iOS chama no fio principal
        }
    }

    func end() {
        guard id != .invalid else { return }
        UIApplication.shared.endBackgroundTask(id)
        id = .invalid
    }
}
