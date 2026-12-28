import SwiftUI
import LumeaCore

/// Nomes das visualizações por área. PROVISÓRIOS (o Redator revisa).
enum VisualizationTitles {
    static func title(for area: LifeArea) -> String.LocalizationValue {
        switch area {
        case .healthAndBody: "Corpo forte e leve"
        case .finances: "O dia da conquista"
        case .career: "Trabalho com propósito"
        case .studies: "Aprender com calma"
        case .love: "Amor em presença"
        case .family: "Tempo com quem amo"
        case .spirituality: "Silêncio interior"
        case .home: "Minha casa em paz"
        case .travel: "A viagem dos sonhos"
        case .selfCare: "Um tempo só meu"
        case .personalGrowth: "Quem estou me tornando"
        case .leisure: "Tempo para mim"
        }
    }

    static func photoKey(for area: LifeArea) -> String { GoalArt.key(for: area) }
}

/// Ouvir (esboço 6): ritual da manhã, as visualizações das metas e as gerais.
struct ListenView: View {
    @Environment(AppModel.self) private var model
    @State private var playing: PlayerItem?

    struct PlayerItem: Identifiable {
        let id = UUID()
        let topic: VisualizationTopic
        let title: String
        let photoKey: String
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Ouvir").font(Typo.serif(32)).foregroundStyle(Palette.ink).padding(.horizontal, 4)
                ritualCard
                SectionTitle(title: "Das suas metas", subtitle: "Montadas com as suas áreas")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(areas, id: \.self) { area in
                            let title = String(localized: VisualizationTitles.title(for: area))
                            Button {
                                playing = PlayerItem(topic: .area(area), title: title,
                                                     photoKey: VisualizationTitles.photoKey(for: area))
                            } label: {
                                TrackCard(photoKey: VisualizationTitles.photoKey(for: area), title: title,
                                          locked: !isUnlocked(area))
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                    .padding(.trailing, 18)
                }
                .padding(.trailing, -18)
                SectionTitle(title: "Para qualquer dia")
                FlowLayout(spacing: 8) {
                    ForEach(GeneralTheme.allCases, id: \.self) { theme in
                        Button {
                            playing = PlayerItem(topic: .theme(theme), title: model.language.pick(theme.name), photoKey: "mist")
                        } label: {
                            Chip(title: model.language.pick(theme.name))
                        }
                        .buttonStyle(PressStyle())
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, Metrics.tabBarClearance)
        }
        .background(Palette.background)
        .fullScreenCover(item: $playing) { item in
            PlayerView(topic: item.topic, title: item.title, length: .seven, photoKey: item.photoKey)
        }
    }

    /// Áreas das metas, sem repetir, na ordem de prioridade.
    private var areas: [LifeArea] {
        var result: [LifeArea] = []
        for goal in model.goals where !result.contains(goal.area) { result.append(goal.area) }
        return result.isEmpty ? [.healthAndBody, .spirituality] : result
    }

    /// No grátis, 2 visualizações por assunto (Entitlements); a 3ª em diante fica com cadeado.
    private func isUnlocked(_ area: LifeArea) -> Bool {
        let offers = (1...3).map { VisualizationOffer(id: "\(area.rawValue)-\($0)", topic: .area(area)) }
        return Entitlements.isUnlocked(offers[0].id, plan: model.plan, catalog: offers)
    }

    private var ritualCard: some View {
        Button {
            playing = PlayerItem(topic: .area(model.focusGoal?.area ?? .healthAndBody), title: String(localized: "Ritual da manhã"),
                                 photoKey: "dawn")
        } label: {
            ZStack(alignment: .topLeading) {
                DemoPicture(key: "dawn")
                LinearGradient(colors: [Palette.ink.opacity(0.55), Palette.ink.opacity(0)], startPoint: .leading,
                               endPoint: UnitPoint(x: 0.8, y: 0.5))
                VStack(alignment: .leading, spacing: 4) {
                    Text("Ritual da manhã").capsLabel(11, color: .white, tracking: 0.16)
                    Text("Mural, afirmação e visualização").font(Typo.serif(23)).foregroundStyle(.white)
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    Text("5 min").font(Typo.sans(12)).foregroundStyle(.white.opacity(0.9))
                }
                .padding(.leading, 18)
                .padding(.top, 20)
                .padding(.trailing, 90)
                Image(systemName: "play.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(Palette.accent)
                    .frame(width: 52, height: 52)
                    .background(Color.white, in: Circle())
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .padding(18)
            }
            .frame(height: 170)
            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        }
        .buttonStyle(PressStyle())
    }
}

struct TrackCard: View {
    let photoKey: String
    let title: String
    var locked = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            DemoPicture(key: photoKey)
                .frame(width: 140, height: 168)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(alignment: .topTrailing) {
                    if locked {
                        Image(systemName: "lock").font(.system(size: 11)).foregroundStyle(Palette.ink)
                            .frame(width: 24, height: 24).glass(Circle()).padding(8)
                    }
                }
            Text(title).font(Typo.sans(13.5, .semibold)).foregroundStyle(Palette.ink)
                .lineLimit(2).multilineTextAlignment(.leading)
            Text("3 · 7 · 12 min").font(Typo.sans(11.5)).foregroundStyle(Palette.muted).padding(.top, -3)
        }
        .frame(width: 140, alignment: .leading)
    }
}

/// Player: sequência de blocos e tempo, sem som nesta rodada (áudio provisório).
struct PlayerView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let topic: VisualizationTopic
    let title: String
    let photoKey: String
    @State private var length: VisualizationLength
    @State private var elapsed: Int = 0
    @State private var isPlaying = false
    @State private var timer: Timer?

    init(topic: VisualizationTopic, title: String, length: VisualizationLength, photoKey: String) {
        self.topic = topic
        self.title = title
        self.photoKey = photoKey
        _length = State(initialValue: length)
    }

    var body: some View {
        let plan = model.visualization(for: topic, length: length)
        let total = max(1, plan.totalSeconds)
        let current = Self.block(at: elapsed, in: plan)
        ZStack {
            DemoPicture(key: photoKey).ignoresSafeArea()
            LinearGradient(stops: [.init(color: Color(hex: 0x141E18, opacity: 0.15), location: 0),
                                   .init(color: Color(hex: 0x141E18, opacity: 0.15), location: 0.4),
                                   .init(color: Color(hex: 0x141E18, opacity: 0.70), location: 1)],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    GlassCircleButton(systemImage: "xmark", label: "Fechar") { stop(); dismiss() }
                    Spacer()
                    ProvisionalTag(text: "Áudio provisório", onDark: true)
                }
                Spacer(minLength: 0)
                VStack(alignment: .leading, spacing: 6) {
                    Text(verbatim: "\(topicName) · \(momentName)")
                        .font(Typo.sans(11, .semibold)).tracking(1.8)
                    Text(title).font(Typo.serif(30)).fixedSize(horizontal: false, vertical: true)
                    if let kind = current?.kind {
                        Text(verbatim: "“\(model.language.pick(DemoContent.caption(for: kind)))”")
                            .font(Typo.serifItalic(16))
                            .lineSpacing(3)
                            .opacity(0.92)
                            .padding(.top, 6)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("player.frase")
                    }
                }
                .foregroundStyle(.white)
                .textCase(nil)
                Spacer().frame(height: 40)
                VStack(spacing: 8) {
                    ProgressLine(value: Double(elapsed) / Double(total), height: 4, color: .white,
                                 track: .white.opacity(0.3))
                    HStack {
                        Text(verbatim: Formats.clock(elapsed))
                        Spacer()
                        Text(verbatim: Formats.clock(total))
                    }
                    .font(Typo.sans(12)).foregroundStyle(.white.opacity(0.85))
                }
                Spacer().frame(height: 40)
                HStack {
                    HStack(spacing: 6) {
                        ForEach(VisualizationLength.allCases, id: \.self) { option in
                            Button {
                                length = option
                                elapsed = 0
                            } label: {
                                Text("\(option.rawValue) min")
                                    .font(Typo.sans(12, .semibold))
                                    .foregroundStyle(option == length ? Palette.ink : .white)
                                    .padding(.vertical, 7)
                                    .padding(.horizontal, 11)
                                    .background(option == length ? Color.white : Color.white.opacity(0.18), in: Capsule())
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                    Spacer()
                    Button {
                        isPlaying ? stop() : start(total: total)
                    } label: {
                        Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(Palette.ink)
                            .frame(width: 66, height: 66)
                            .background(Color.white, in: Circle())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(isPlaying ? Text("Pausar") : Text("Tocar"))
                }
            }
            .padding(.horizontal, 26)
            .padding(.top, 8)
            .padding(.bottom, 30)
        }
        .onAppear { prepareDemo(plan) }
        .onDisappear { stop() }
    }

    private var momentName: String { String(localized: "Manhã").uppercased() }

    private var topicName: String {
        switch topic {
        case .area(let a): model.language.pick(a.name).uppercased()
        case .theme(let t): model.language.pick(t.name).uppercased()
        }
    }

    /// Bloco tocando no segundo `t`.
    static func block(at t: Int, in plan: VisualizationPlan) -> PlannedBlock? {
        var start = 0
        for block in plan.blocks {
            if t < start + block.durationSeconds { return block }
            start += block.durationSeconds
        }
        return plan.blocks.last
    }

    /// Nas fotos: o player parado no passo do obstáculo (contraste mental), como no esboço.
    private func prepareDemo(_ plan: VisualizationPlan) {
        guard model.isDemo, elapsed == 0 else { return }
        var start = 0
        for block in plan.blocks {
            if block.kind == .mentalContrast { elapsed = start + 4; break }
            start += block.durationSeconds
        }
        isPlaying = true
    }

    private func start(total: Int) {
        isPlaying = true
        guard !model.isDemo else { return }
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                if elapsed < total { elapsed += 1 } else { stop() }
            }
        }
    }

    private func stop() {
        isPlaying = false
        timer?.invalidate()
        timer = nil
    }
}
