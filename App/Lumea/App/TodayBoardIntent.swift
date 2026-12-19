import AppIntents
import UIKit
import UniformTypeIdentifiers
import LumeaCore

/// Ação "Mural do dia" para o app Atalhos (docs/TROCAR_PAPEL_DE_PAREDE.md, caminho 2): devolve a imagem do
/// mural de hoje, a mesma do álbum. Com a ação "Definir Foto do Papel de Parede" do iPhone, a pessoa monta
/// uma automação diária. Recurso oficial da Apple (App Intents): o app não troca o fundo sozinho.
/// Roda sem abrir o app e lê o mesmo retrato do widget (App Group). Nada sai do iPhone.
struct TodayBoardIntent: AppIntent {
    static let title: LocalizedStringResource = "Mural do dia"
    static let description = IntentDescription("A imagem do mural de hoje, do tamanho da tela, para usar como fundo.")
    static let openAppWhenRun = false

    @MainActor
    func perform() async throws -> some IntentResult & ReturnsValue<IntentFile> {
        let today = DayKey(date: Date(), calendar: Calendar.current)
        guard let snapshot = SharedStore.read(),
              let board = WidgetDay.make(snapshot: snapshot, today: today).board,
              let data = PhotoAlbum.render(board)?.pngData() else {
            throw TodayBoardIntentError.noBoard
        }
        return .result(value: IntentFile(data: data, filename: "mural.png", type: .png))
    }
}

enum TodayBoardIntentError: Error, CustomLocalizedStringResourceConvertible {
    case noBoard

    var localizedStringResource: LocalizedStringResource {
        "Abra o Lumea uma vez para criar o mural de hoje."
    }
}

/// Rodada 6b, item 46: "Mural do dia" como App Shortcut. Aparece sozinho no app Atalhos (e na busca), sem a
/// pessoa procurar a ação; o guia avançado só pede para abrir o Atalhos.
struct LumeaShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: TodayBoardIntent(),
                    phrases: ["Mural do dia no \(.applicationName)", "\(.applicationName) mural do dia"],
                    shortTitle: "Mural do dia",
                    systemImageName: "photo.on.rectangle")
    }
}
