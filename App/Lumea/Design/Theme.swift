import SwiftUI

/// Cores dos esboços aprovados (decisões 23 e 32; medidas em docs/esbocos/gerador_esbocos.py).
enum Palette {
    static let background = Color(hex: 0xF4F5F0)
    static let ink = Color(hex: 0x1F2A22)
    static let muted = Color(hex: 0x56625A)
    static let accent = Color(hex: 0x3D5C45)
    static let line = Color(hex: 0xE1E5DD)
    static let card = Color.white
    /// Destaque a 10%: fundo de ícones e botões suaves.
    static let soft = Color(hex: 0x3D5C45).opacity(0.10)
    static let track = Color(hex: 0xDCE2D8)
    static let stepOff = Color(hex: 0xD3D9CF)
    static let circleOff = Color(hex: 0xB9C2B6)
    static let handle = Color(hex: 0xA9B2A6)
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

/// Fontes: Montserrat na interface e Playfair Display nos títulos e afirmações (decisão 24).
/// Os tamanhos seguem os esboços (pontos numa tela de 390) e crescem com o Texto Grande do iPhone.
enum Typo {
    enum Weight { case light, regular, medium, semibold }

    static func sans(_ size: CGFloat, _ weight: Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        let name: String
        switch weight {
        case .light: name = "Montserrat-Light"
        case .regular: name = "Montserrat-Regular"
        case .medium: name = "Montserrat-Medium"
        case .semibold: name = "Montserrat-SemiBold"
        }
        return .custom(name, size: size, relativeTo: style)
    }

    static func serif(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .custom("PlayfairDisplay-Regular", size: size, relativeTo: style)
    }

    /// Afirmação: serifa e itálico (princípio 7 de docs/DESIGN_PRINCIPIOS.md).
    static func serifItalic(_ size: CGFloat, relativeTo style: Font.TextStyle = .title2) -> Font {
        .custom("PlayfairDisplay-Italic", size: size, relativeTo: style)
    }
}

/// Medidas comuns dos esboços.
enum Metrics {
    static let screenPadding: CGFloat = 22
    static let buttonHeight: CGFloat = 54
    static let buttonRadius: CGFloat = 16
    static let cardRadius: CGFloat = 18
    /// Espaço livre embaixo das abas que flutuam.
    static let tabBarClearance: CGFloat = 104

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

extension View {
    /// Rótulo em maiúsculas espaçadas (títulos de seção, botões).
    func capsLabel(_ size: CGFloat, color: Color = Palette.ink, tracking: CGFloat = 0.1) -> some View {
        self.font(Typo.sans(size, .semibold, relativeTo: .caption))
            .textCase(.uppercase)
            .tracking(size * tracking)
            .foregroundStyle(color)
    }

    /// Vidro dos botões redondos e da barra de abas.
    func glass<S: Shape>(_ shape: S) -> some View {
        self.background(.ultraThinMaterial, in: shape)
            .background(Color.white.opacity(0.45), in: shape)
            .overlay(shape.stroke(Color.white.opacity(0.85), lineWidth: 1))
            .shadow(color: Palette.ink.opacity(0.10), radius: 12, x: 0, y: 8)
    }
}
