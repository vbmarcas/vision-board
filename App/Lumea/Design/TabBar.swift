import SwiftUI
import LumeaCore

/// As abas (decisão 56): Hoje · Metas · Murais · Você, e Ouvir na 1.1. O app abre em Hoje.
enum AppTab: String, CaseIterable, Identifiable {
    case today, goals, boards, listen, you

    /// Aba de um link do app (`AppLink`, widget ou notificação).
    init?(link: URL) {
        switch link.host() ?? "" {
        case AppLink.todayHost: self = .today
        case AppLink.boardsHost: self = .boards
        case AppLink.goalsHost: self = .goals
        case AppLink.youHost: self = .you
        default: return nil
        }
    }

    /// Aba pelo nome guardado na notificação ("hoje" / "murais" / "metas").
    init?(linkName: String) {
        guard let url = URL(string: AppLink.scheme + "://" + linkName) else { return nil }
        self.init(link: url)
    }

    var id: String { rawValue }

    /// As abas que aparecem: sem as visualizações (1.0, decisão 46), Hoje · Metas · Murais · Você.
    static var visible: [AppTab] { allCases.filter { $0 != .listen || Recursos.visualizacoes } }

    var title: LocalizedStringKey {
        switch self {
        case .today: "Hoje"
        case .goals: "Metas"
        case .boards: "Murais"
        case .listen: "Ouvir"
        case .you: "Você"
        }
    }

    var icon: String {
        switch self {
        case .today: "sun.max"
        case .goals: "target"
        case .boards: "square.grid.2x2"
        case .listen: "waveform"
        case .you: "person"
        }
    }
}

/// Barra de abas de vidro, flutuando sobre o conteúdo (decisão 23).
struct FloatingTabBar: View {
    @Binding var selection: AppTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.visible) { tab in
                let active = tab == selection
                Button {
                    selection = tab
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: tab.icon).font(.system(size: 19, weight: .light))
                        Text(tab.title).font(Typo.sans(10.5, active ? .semibold : .regular, relativeTo: .caption2))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(active ? Palette.accent : Palette.ink)
                    .frame(maxWidth: .infinity, minHeight: 50)
                    .background(active ? Palette.accent.opacity(0.12) : Color.clear, in: Capsule())
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("aba.\(tab.rawValue)")
                .accessibilityAddTraits(active ? .isSelected : [])
            }
        }
        .padding(.horizontal, 7)
        .frame(height: 64)
        .glass(Capsule())
        .padding(.horizontal, 14)
        .padding(.bottom, Metrics.tabBarBottom)
    }
}
