import SwiftUI

/// Medidas que dependem da tela do iPhone. Só no app: extensão (widget) não pode usar `UIApplication`.
extension Metrics {
    /// Espaço sob os botões do pé: nos esboços eles ficam logo acima da barrinha do iPhone (área segura).
    /// Em iPhone sem a barrinha (SE), 12 pt para não encostar na borda.
    @MainActor static var bottomExtra: CGFloat {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        let inset = scene?.windows.first?.safeAreaInsets.bottom ?? 0
        return inset > 0 ? 0 : 12
    }

    /// Tela estreita (iPhone SE e mini): alguns detalhes encolhem.
    @MainActor static var isNarrow: Bool {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        return (scene?.screen.bounds.width ?? 390) < 380
    }

    /// Barra de abas a 22 pt da borda de baixo (esboços), mesmo abaixo da área segura.
    @MainActor static var tabBarBottom: CGFloat {
        let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
        let inset = scene?.windows.first?.safeAreaInsets.bottom ?? 0
        return inset > 0 ? 22 - inset : 10
    }
}
