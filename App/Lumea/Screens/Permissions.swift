import SwiftUI
import LumeaCore

/// Tela própria antes de cada acesso (docs/copy/TEXTOS_ACESSOS.md), com "Continuar" e "Agora não".
/// Nesta rodada nenhum acesso real é pedido (rodada 4): os botões só seguem em frente.
struct PrePermissionScreen: View {
    enum Kind { case photos, notifications }

    @Environment(AppModel.self) private var model
    let kind: Kind
    let onContinue: () -> Void
    let onLater: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: kind == .photos ? 52 : 62)
            Group {
                switch kind {
                case .photos:
                    LockScreenMock(width: 190, height: 300)
                    VStack(spacing: 12) {
                        Text("Seu mural na tela de bloqueio")
                            .font(Typo.serif(29)).multilineTextAlignment(.center)
                        Text("Para trocar a imagem sozinha, guardamos seus murais em um álbum só do \(AppIdentity.name).")
                            .font(Typo.sans(15)).foregroundStyle(Palette.muted).multilineTextAlignment(.center).lineSpacing(4)
                    }
                    .padding(.top, 42)
                case .notifications:
                    IconBadge(systemImage: "bell", size: 64, iconSize: 28)
                    VStack(spacing: 14) {
                        Text("Seu mural novo, na hora que você escolher")
                            .font(Typo.serif(29)).multilineTextAlignment(.center)
                        Text("Um lembrete por dia com o mural, o seu passo de hoje e a visualização.")
                            .font(Typo.sans(15)).foregroundStyle(Palette.muted).multilineTextAlignment(.center).lineSpacing(4)
                    }
                    .padding(.top, 14)
                    reminderTimes.padding(.top, 34)
                }
            }
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, kind == .photos ? 28 : 22)
            Spacer(minLength: 0)
            VStack(spacing: 6) {
                WideButton(title: "Continuar", action: onContinue)
                TextLink(title: "Agora não", action: onLater)
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.bottom, Metrics.bottomExtra)
        }
    }

    private var reminderTimes: some View {
        let morning = model.snapshot.settings.notifications.times.first ?? NotificationSettings.defaultTime
        return VStack(spacing: 0) {
            timeRow(title: "Manhã", subtitle: "Mural novo + visualização", value: Formats.time(morning, model.language))
            Rectangle().fill(Palette.line).frame(height: 1)
            timeRow(title: "Noite", subtitle: "Desligado", value: "—")
        }
        .card()
    }

    private func timeRow(title: LocalizedStringKey, subtitle: LocalizedStringKey, value: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(Typo.sans(15, .medium))
                Text(subtitle).font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            }
            Spacer()
            Text(verbatim: value)
                .font(Typo.sans(15, .semibold))
                .foregroundStyle(Palette.accent)
                .padding(.vertical, 7)
                .padding(.horizontal, 12)
                .background(Palette.soft, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 58)
    }
}

/// O iPhone com o mural na tela de bloqueio (desenho, não foto).
struct LockScreenMock: View {
    @Environment(AppModel.self) private var model
    var width: CGFloat = 190
    var height: CGFloat = 300

    var body: some View {
        ZStack(alignment: .top) {
            if let board = model.todayBoard ?? model.snapshot.boards.first {
                Collage(board: board, gap: 2, cornerRadius: 0, padding: 0)
            } else {
                DemoPicture(key: "sea")
            }
            VStack(spacing: 0) {
                Text(verbatim: Formats.weekdayDayMonth(model.today, model.language))
                    .font(.system(size: 10, weight: .medium))
                Text(verbatim: "7:42").font(.system(size: 46, weight: .light))
            }
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.3), radius: 5)
            .padding(.top, 28)
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).stroke(Color.white, lineWidth: 5))
        .shadow(color: Palette.ink.opacity(0.22), radius: 17, x: 0, y: 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Exemplo da tela de bloqueio com o mural"))
    }
}

// MARK: - 9 · Assinatura

/// Preços de exemplo (decisão 29). PROVISÓRIOS: na rodada 4 o preço vem sempre da loja, nunca do código.
enum ExamplePrices {
    static func annual(_ l: AILanguage) -> String { l == .ptBR ? "R$ 129,90" : "$39.99" }
    static func annualPerMonth(_ l: AILanguage) -> String { l == .ptBR ? "R$ 10,83" : "$3.33" }
    static func monthly(_ l: AILanguage) -> String { l == .ptBR ? "R$ 24,90" : "$7.99" }
}

struct PaywallScreen: View {
    @Environment(AppModel.self) private var model
    let onClose: () -> Void
    let onFree: () -> Void
    let onStartTrial: () -> Void
    @State private var annual = true

    var body: some View {
        let l = model.language
        ZStack(alignment: .top) {
            Palette.background.ignoresSafeArea()
            DemoPicture(key: "sage")
                .frame(height: 190)
                .overlay(LinearGradient(stops: [.init(color: Palette.background.opacity(0), location: 0.3),
                                                .init(color: Palette.background, location: 1)],
                                        startPoint: .top, endPoint: .bottom))
                .ignoresSafeArea(edges: .top)
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Spacer()
                    GlassCircleButton(systemImage: "xmark", label: "Fechar", size: 40, action: onClose)
                }
                .padding(.top, 6)
                Text("Murais novos todo dia, para todas as suas metas")
                    .font(Typo.serif(29))
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 26)
                VStack(alignment: .leading, spacing: 12) {
                    timelineRow("sparkle", "Hoje", "Tudo liberado")
                    timelineRow("bell", "Dia 5", "Lembramos que o teste acaba")
                    timelineRow("star", "Dia 7", "Cobrança de \(ExamplePrices.annual(l)). Cancele antes, se quiser")
                }
                .padding(.top, 48)
                Spacer(minLength: 16)
                VStack(spacing: 14) {
                    planOption(title: "Anual", price: ExamplePrices.annual(l),
                               detail: "7 dias grátis · \(ExamplePrices.annualPerMonth(l)) por mês",
                               selected: annual, tag: "Mais escolhido") { annual = true }
                    planOption(title: "Mensal", price: ExamplePrices.monthly(l), detail: "sem teste grátis",
                               selected: !annual, tag: nil) { annual = false }
                }
                Spacer(minLength: 16)
                VStack(spacing: 6) {
                    WideButton(title: annual ? "Começar 7 dias grátis" : "Assinar o mensal", action: onStartTrial)
                    TextLink(title: "Continuar com o grátis", action: onFree)
                    HStack(spacing: 4) {
                        Text("Restaurar compras")
                        Text(verbatim: "·")
                        Text("Termos")
                        Text(verbatim: "·")
                        Text("Privacidade")
                    }
                    .font(Typo.sans(11))
                    .foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity)
                }
                .padding(.bottom, 4)
            }
            .padding(.horizontal, 22)
        }
    }

    private func timelineRow(_ icon: String, _ title: LocalizedStringKey, _ detail: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 12) {
            IconBadge(systemImage: icon, size: 26, iconSize: 12)
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(Typo.sans(14, .semibold)).foregroundStyle(Palette.ink)
                Text(detail).font(Typo.sans(12.5)).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func planOption(title: LocalizedStringKey, price: String, detail: LocalizedStringKey, selected: Bool,
                            tag: LocalizedStringKey?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    if selected {
                        Circle().fill(Color(hex: 0xDDE6DC))
                        Circle().fill(Palette.accent).padding(6)
                    } else {
                        Circle().strokeBorder(Palette.circleOff, lineWidth: 1.5)
                    }
                }
                .frame(width: 22, height: 22)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.sans(15.5, .semibold))
                    Text(detail).font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                        .lineLimit(Metrics.isNarrow ? 2 : 1).minimumScaleFactor(0.85)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 8)
                Text(verbatim: price).font(Typo.sans(15, .semibold))
            }
            .foregroundStyle(Palette.ink)
            .padding(16)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(selected ? Palette.accent : Palette.line, lineWidth: selected ? 2 : 1.5))
            .overlay(alignment: .topTrailing) {
                if let tag {
                    Text(tag)
                        .font(Typo.sans(11, .semibold))
                        .textCase(.uppercase)
                        .tracking(0.66)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Palette.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .offset(x: -14, y: -11)
                }
            }
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
