import SwiftUI
import LumeaCore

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
    /// Só para o que apaga de vez ("Apagar conta").
    static let danger = Color(hex: 0xA4473D)

    /// A cor de cada área, suave como o resto (rodada 6b, item 50: a faixa à esquerda dos passos e das metas).
    static func area(_ area: LifeArea) -> Color {
        switch area {
        case .healthAndBody: Color(hex: 0x7FA37A)
        case .finances: Color(hex: 0x5E8C9A)
        case .career: Color(hex: 0x8A8478)
        case .love: Color(hex: 0xC58B8B)
        case .travel: Color(hex: 0x6E9FB8)
        case .selfCare: Color(hex: 0xC490B0)
        case .family: Color(hex: 0xC9A774)
        case .home: Color(hex: 0x8C9A6A)
        case .studies: Color(hex: 0xA48C6A)
        case .spirituality: Color(hex: 0x9A93B8)
        case .personalGrowth: Color(hex: 0xD19A6A)
        case .leisure: Color(hex: 0x7CB0A6)
        }
    }

    /// Fundo dos convites de Hoje (tela de bloqueio, foco do mês, revisão).
    static let invite = Color(hex: 0xE3E9E2)
    /// O coração de favorito.
    static let heart = Color(hex: 0xC5596B)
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
