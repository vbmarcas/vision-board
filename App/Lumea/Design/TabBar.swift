import SwiftUI

/// As 5 abas (decisão 21): Hoje · Metas · Murais · Ouvir · Você.
enum AppTab: String, CaseIterable, Identifiable {
    case today, goals, boards, listen, you

    var id: String { rawValue }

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
            ForEach(AppTab.allCases) { tab in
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
