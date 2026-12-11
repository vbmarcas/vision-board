import SwiftUI

/// Botão largo (esboços: 54 de altura, raio 16, maiúsculas espaçadas).
struct WideButton: View {
    enum Style { case filled, outline }

    let title: LocalizedStringKey
    var icon: String? = nil
    var style: Style = .filled
    var height: CGFloat = Metrics.buttonHeight
    var fontSize: CGFloat = 14.5
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let icon {
                    Image(systemName: icon).font(.system(size: 15, weight: .regular))
                }
                Text(title)
                    .font(Typo.sans(fontSize, .semibold, relativeTo: .headline))
                    .textCase(.uppercase)
                    .tracking(fontSize * 0.06)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(style == .filled ? Color.white : Palette.accent)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(style == .filled ? Palette.accent : Color.clear,
                        in: RoundedRectangle(cornerRadius: Metrics.buttonRadius, style: .continuous))
            .overlay {
                if style == .outline {
                    RoundedRectangle(cornerRadius: Metrics.buttonRadius, style: .continuous)
                        .stroke(Palette.accent, lineWidth: 1.5)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }
}

/// Botão de texto discreto ("Agora não", "Pular esta área").
struct TextLink: View {
    let title: LocalizedStringKey
    var color: Color = Palette.muted
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typo.sans(14, .medium))
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }
}

/// Toque com leve afundamento (movimento discreto, princípio 9).
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.75 : 1)
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Chip de escolha (áreas, ideias, temas).
struct Chip: View {
    let title: String
    var isOn: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            if isOn {
                Image(systemName: "checkmark").font(.system(size: 11, weight: .bold))
            }
            Text(title).font(Typo.sans(13.5, .medium)).lineLimit(1)
        }
        .foregroundStyle(isOn ? Color.white : Palette.ink)
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(isOn ? Palette.accent : Palette.card, in: Capsule())
        .overlay(Capsule().stroke(isOn ? Palette.accent : Palette.line, lineWidth: 1.5))
    }
}

/// Linha com marcação (ações do dia, plano da meta).
struct CheckRow: View {
    let title: String
    let subtitle: String
    let isDone: Bool
    var showsDivider: Bool = true
    var onToggle: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: 14) {
            Button {
                onToggle?()
            } label: {
                ZStack {
                    if isDone {
                        Circle().fill(Palette.accent)
                        Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(.white)
                    } else {
                        Circle().strokeBorder(Palette.circleOff, lineWidth: 1.5)
                    }
                }
                .frame(width: 26, height: 26)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, -9)
            .accessibilityLabel(Text(title))
            .accessibilityValue(isDone ? Text("Feito") : Text("A fazer"))

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(Typo.sans(15, .medium))
                    .foregroundStyle(isDone ? Palette.muted : Palette.ink)
                    .strikethrough(isDone, color: Palette.muted)
                Text(subtitle)
                    .font(Typo.sans(12.5))
                    .foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
        }
        .frame(minHeight: 56)
        .overlay(alignment: .bottom) {
            if showsDivider { Rectangle().fill(Palette.line).frame(height: 1) }
        }
    }
}

/// Barra de progresso fina.
struct ProgressLine: View {
    let value: Double
    var height: CGFloat = 6
    var color: Color = Palette.accent
    var track: Color = Palette.track

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule().fill(color).frame(width: geo.size.width * min(1, max(0, value)))
            }
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityValue(Text(verbatim: "\(Int((min(1, max(0, value)) * 100).rounded()))%"))
    }
}

/// Título de seção em maiúsculas, com a linha de apoio mais leve embaixo.
struct SectionTitle: View {
    let title: LocalizedStringKey
    var subtitle: LocalizedStringKey? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).capsLabel(13.5)
            if let subtitle {
                Text(subtitle).font(Typo.sans(14, .light)).foregroundStyle(Palette.muted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Passos do onboarding: 9 traços no topo.
struct StepsBar: View {
    let done: Int
    var total: Int = 9

    var body: some View {
        HStack(spacing: 5) {
            ForEach(0..<total, id: \.self) { i in
                Capsule().fill(i < done ? Palette.accent : Palette.stepOff).frame(height: 3)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text("Passo \(done) de \(total)"))
    }
}

/// Título grande em serifa com o subtítulo (telas do onboarding).
struct ScreenHeading: View {
    let title: LocalizedStringKey
    var subtitle: LocalizedStringKey? = nil
    var size: CGFloat = 31
    var alignment: TextAlignment = .leading

    var body: some View {
        VStack(alignment: alignment == .center ? .center : .leading, spacing: 10) {
            Text(title)
                .font(Typo.serif(size))
                .foregroundStyle(Palette.ink)
                .lineSpacing(size * 0.06)
                .multilineTextAlignment(alignment)
                .fixedSize(horizontal: false, vertical: true)
            if let subtitle {
                Text(subtitle)
                    .font(Typo.sans(15))
                    .foregroundStyle(Palette.muted)
                    .lineSpacing(4)
                    .multilineTextAlignment(alignment)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: alignment == .center ? .center : .leading)
    }
}

/// Botão redondo de vidro (fechar, voltar).
struct GlassCircleButton: View {
    let systemImage: String
    let label: LocalizedStringKey
    var size: CGFloat = 42
    var plain: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Palette.ink)
                .frame(width: size, height: size)
                .modifier(CircleBackground(plain: plain))
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(Text(label))
    }
}

private struct CircleBackground: ViewModifier {
    let plain: Bool
    func body(content: Content) -> some View {
        Group {
            if plain {
                content.background(Palette.card, in: Circle())
            } else {
                content.glass(Circle())
            }
        }
    }
}

/// Círculo com ícone em fundo suave (sino, cadeado).
struct IconBadge: View {
    let systemImage: String
    var size: CGFloat = 38
    var iconSize: CGFloat = 17

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: iconSize, weight: .light))
            .foregroundStyle(Palette.accent)
            .frame(width: size, height: size)
            .background(Palette.soft, in: Circle())
    }
}

/// Bloco branco de cantos arredondados (usado com parcimônia, princípio 5).
struct CardBackground: ViewModifier {
    var radius: CGFloat = Metrics.cardRadius
    func body(content: Content) -> some View {
        content.background(Palette.card, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
    }
}

extension View {
    func card(_ radius: CGFloat = Metrics.cardRadius) -> some View { modifier(CardBackground(radius: radius)) }
}

/// Selo "áudio provisório" / "PROVISÓRIO" nas telas com conteúdo de exemplo.
struct ProvisionalTag: View {
    let text: LocalizedStringKey
    var onDark: Bool = false

    var body: some View {
        Text(text)
            .font(Typo.sans(10.5, .semibold))
            .textCase(.uppercase)
            .tracking(1)
            .foregroundStyle(onDark ? Color.white : Palette.muted)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(onDark ? Color.white.opacity(0.18) : Palette.soft, in: Capsule())
    }
}
