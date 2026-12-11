import SwiftUI
import LumeaCore

/// Você (esboço 7): assinatura, lembretes, tela de bloqueio, widgets, voz, revisões, iCloud e privacidade.
struct YouView: View {
    @Environment(AppModel.self) private var model
    @State private var showWidgets = false
    @State private var showGuide = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Você").font(Typo.serif(32)).foregroundStyle(Palette.ink).padding(.horizontal, 4)
                subscriptionCard
                VStack(spacing: 0) {
                    row("bell", "Lembretes", value: remindersValue)
                    Button { showGuide = true } label: { row("lock", "Tela de bloqueio", value: String(localized: "Ativa")) }
                        .buttonStyle(.plain)
                    Button { showWidgets = true } label: { row("square.grid.2x2", "Widgets") }
                        .buttonStyle(.plain)
                    row("mic", "Minha voz", value: String(localized: "3 gravações"), last: true)
                }
                .padding(.horizontal, 16)
                .card()
                VStack(spacing: 0) {
                    row("target", "Revisões", value: String(localized: "Semanal"))
                    row("icloud", "iCloud", value: CloudSync.isAvailable ? String(localized: "Sincronizado")
                                                                         : String(localized: "Em breve"))
                    aiToggle
                    row("checkmark.shield", "Privacidade", last: true)
                }
                .padding(.horizontal, 16)
                .card()
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, Metrics.tabBarClearance)
        }
        .background(Palette.background)
        .fullScreenCover(isPresented: $showWidgets) { HomeWidgetsPreview(showsClose: true) }
        .fullScreenCover(isPresented: $showGuide) { LockGuideView() }
    }

    private var remindersValue: String {
        let times = model.snapshot.settings.notifications.effectiveTimes
        guard let first = times.first else { return String(localized: "Desligados") }
        return String(localized: "\(times.count) por dia · \(Formats.time(first, model.language))")
    }

    private var subscriptionCard: some View {
        let l = model.language
        let trialEnd = model.today.adding(days: 7)
        return ZStack(alignment: .leading) {
            DemoPicture(key: "forest")
            VStack(alignment: .leading, spacing: 3) {
                Text("\(AppIdentity.name) completo").capsLabel(11, color: .white.opacity(0.9), tracking: 0.16)
                Text("Teste grátis até \(Formats.dayMonth(trialEnd, l))").font(Typo.serif(22)).foregroundStyle(.white)
                Text("Depois, \(ExamplePrices.annual(l)) por ano").font(Typo.sans(12.5)).foregroundStyle(.white.opacity(0.9))
            }
            .padding(18)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    /// Interruptor da IA: desliga o envio do texto das metas. Sem consentimento, só o plano B.
    private var aiToggle: some View {
        Toggle(isOn: Binding(get: { model.snapshot.settings.aiConsent }, set: { model.setAIConsent($0) })) {
            HStack(spacing: 14) {
                Image(systemName: "sparkles").font(.system(size: 18, weight: .light)).foregroundStyle(Palette.accent)
                    .frame(width: 22)
                VStack(alignment: .leading, spacing: 1) {
                    Text("IA para planos e murais").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                    Text("Só o texto das metas sai do iPhone").font(Typo.sans(12)).foregroundStyle(Palette.muted)
                }
            }
        }
        .tint(Palette.accent)
        .frame(minHeight: 60)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
        .accessibilityIdentifier("voce.ia")
    }

    private func row(_ icon: String, _ title: LocalizedStringKey, value: String? = nil, last: Bool = false) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 18, weight: .light)).foregroundStyle(Palette.accent).frame(width: 22)
            Text(title).font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
            Spacer()
            if let value {
                Text(verbatim: value).font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
            }
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .light)).foregroundStyle(Palette.handle)
        }
        .frame(minHeight: 54)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) {
            if !last { Rectangle().fill(Palette.line).frame(height: 1) }
        }
    }
}

/// Como os widgets ficam na tela inicial (desenho; o widget de verdade é da rodada 4).
struct HomeWidgetsPreview: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    var showsClose = false

    var body: some View {
        let board = model.todayBoard ?? model.snapshot.boards.first
        let goal = model.goals.first { $0.area == model.focusArea } ?? model.goals.first
        ZStack(alignment: .top) {
            DemoPicture(key: "sky").ignoresSafeArea()
            VStack(spacing: 0) {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 22), GridItem(.flexible(), spacing: 22)], spacing: 22) {
                    ZStack(alignment: .bottomLeading) {
                        if let board {
                            Collage(layout: .four, photoIDs: board.photos.prefix(4).map(\.id), gap: 2, cornerRadius: 0, padding: 0)
                        }
                        Text("Mural do dia").capsLabel(10, color: .white, tracking: 0.12)
                            .shadow(color: .black.opacity(0.4), radius: 3).padding(10)
                    }
                    .frame(height: 158).clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .shadow(color: Palette.ink.opacity(0.15), radius: 9, y: 6)

                    VStack(alignment: .leading) {
                        Text("Hoje").capsLabel(10, color: Palette.accent, tracking: 0.12)
                        Spacer(minLength: 4)
                        Text(board?.affirmation ?? "").font(Typo.serifItalic(15)).foregroundStyle(Palette.ink)
                            .lineLimit(4).minimumScaleFactor(0.8)
                        Spacer(minLength: 4)
                        let rows = model.todayActions
                        Text("\(rows.filter(\.isDone).count) de \(rows.count) ações").font(Typo.sans(11)).foregroundStyle(Palette.muted)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, minHeight: 158, maxHeight: 158, alignment: .leading)
                    .background(Palette.background, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .shadow(color: Palette.ink.opacity(0.15), radius: 9, y: 6)
                }
                HStack(spacing: 0) {
                    if let board {
                        Collage(board: board, gap: 2, cornerRadius: 0, padding: 0).frame(width: 150)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        if let area = model.focusArea {
                            Text("Foco: \(model.areaName(area))").capsLabel(10, color: Palette.accent, tracking: 0.12)
                        }
                        if let goal {
                            Text(goal.text).font(Typo.sans(13, .semibold)).foregroundStyle(Palette.ink).lineLimit(1)
                            ProgressLine(value: model.progress(of: goal) ?? 0, height: 5)
                            Text(verbatim: GoalArt.status(of: goal, model: model)).font(Typo.sans(11)).foregroundStyle(Palette.muted)
                        }
                        Spacer(minLength: 0)
                        Label { Text("Visualizar 3 min") } icon: { Image(systemName: "play.fill") }
                            .font(Typo.sans(11.5, .semibold)).foregroundStyle(Palette.accent)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(height: 158)
                .background(Palette.background)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .shadow(color: Palette.ink.opacity(0.15), radius: 9, y: 6)
                .padding(.top, 22)

                LazyVGrid(columns: Array(repeating: GridItem(.fixed(62), spacing: 0), count: 4), spacing: 26) {
                    ForEach(["stone", "rose", "mist", "olive", "sage", "linen", "dawn", "lake"], id: \.self) { key in
                        DemoPicture(key: key).frame(width: 62, height: 62)
                            .clipShape(RoundedRectangle(cornerRadius: 15, style: .continuous))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 34)
                .accessibilityHidden(true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 22)
            .padding(.top, 26)
            if showsClose {
                HStack {
                    Spacer()
                    GlassCircleButton(systemImage: "xmark", label: "Fechar") { dismiss() }
                }
                .padding(.horizontal, 18)
                .offset(y: -6)
            }
        }
    }
}

/// A tela de bloqueio com o mural do dia (desenho do que o Photo Shuffle e o widget fazem).
struct LockScreenPreview: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let board = model.todayBoard ?? model.snapshot.boards.first
        let goal = model.goals.first { $0.area == model.focusArea } ?? model.goals.first
        ZStack {
            if let board {
                Collage(board: board, gap: 2, cornerRadius: 0, padding: 0).ignoresSafeArea()
            }
            Color.black.opacity(0.12).ignoresSafeArea()
            VStack(spacing: 0) {
                Text(verbatim: Formats.weekdayDayMonth(model.today, model.language))
                    .font(.system(size: 17, weight: .medium))
                Text(verbatim: "7:42").font(.system(size: 92, weight: .light)).tracking(-2)
                HStack(spacing: 10) {
                    if let goal, let p = model.progress(of: goal) {
                        pill(Text(verbatim: "\(GoalShort.name(goal)) · \(Int((p * 100).rounded()))%"))
                    }
                    pill(Text("Visualizar · 3 min"))
                }
                .padding(.top, 10)
                Spacer()
            }
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.25), radius: 7)
            .padding(.top, 20)
            if let text = board?.affirmation {
                AffirmationPlate(text: text, size: 19, opacity: 0.88)
                    .padding(.horizontal, 54)
                    .offset(y: 60)
            }
        }
        .statusBarHidden(true)
    }

    private func pill(_ text: Text) -> some View {
        // (a barra de status some: na tela de bloqueio de verdade o relógio grande já está lá)
        text.font(.system(size: 12.5, weight: .semibold))
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(.ultraThinMaterial, in: Capsule())
            .environment(\.colorScheme, .dark)
    }
}

enum GoalShort {
    /// Nome curto da meta para espaços pequenos: as 2 primeiras palavras que importam.
    static func name(_ goal: Goal) -> String {
        let stop: Set<String> = ["viajar", "para", "o", "a", "os", "as", "de", "do", "da", "com", "e", "travel", "to", "the", "with", "and"]
        let words = goal.text.split(separator: " ").map(String.init)
        let meaningful = words.filter { !stop.contains($0.lowercased().trimmingCharacters(in: .punctuationCharacters)) }
        return (meaningful.first ?? words.first ?? "").trimmingCharacters(in: .punctuationCharacters)
    }
}
