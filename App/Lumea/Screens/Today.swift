import SwiftUI
import LumeaCore

/// Hoje (esboço 3, opção A): o mural do dia em cima, o ritual da manhã, o foco do mês e as ações de hoje.
struct TodayView: View {
    @Environment(AppModel.self) private var model
    @State private var openBoard: Board?
    @State private var playing = false

    var body: some View {
        let board = model.todayBoard
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                header(board)
                VStack(spacing: 14) {
                    WideButton(title: "Ritual da manhã · 5 min", icon: "play.fill") { playing = true }
                    focusRow
                    VStack(spacing: 0) {
                        SectionTitle(title: "Hoje")
                        let rows = model.todayActions
                        if rows.isEmpty {
                            Text("Nada para hoje. Aproveite o dia.")
                                .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.vertical, 14)
                        }
                        ForEach(Array(rows.enumerated()), id: \.element.id) { i, row in
                            CheckRow(title: row.title, subtitle: row.subtitle, isDone: row.isDone,
                                     showsDivider: i < rows.count - 1) {
                                withAnimation(.easeOut(duration: 0.2)) { model.toggle(row) }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, Metrics.tabBarClearance)
            }
        }
        .ignoresSafeArea(edges: .top)
        .background(Palette.background)
        .onAppear { model.recordTodayBoard() }
        .fullScreenCover(item: $openBoard) { BoardFullView(board: $0) }
        .fullScreenCover(isPresented: $playing) {
            PlayerView(topic: .area(model.focusArea ?? .healthAndBody),
                       title: String(localized: "Ritual da manhã"), length: .seven, photoKey: "dawn")
        }
    }

    private func header(_ board: Board?) -> some View {
        ZStack(alignment: .bottom) {
            Group {
                if let board {
                    Button { openBoard = board } label: {
                        Collage(board: board, gap: 3, cornerRadius: 0, padding: 0)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("hoje.mural")
                    .accessibilityLabel(Text("Abrir o mural do dia"))
                } else {
                    DemoPicture(key: "mist")
                }
            }
            .frame(height: 470)
            LinearGradient(stops: [
                .init(color: Palette.background.opacity(0), location: 0.40),
                .init(color: Palette.background.opacity(0.92), location: 0.74),
                .init(color: Palette.background, location: 0.86),
            ], startPoint: .top, endPoint: .bottom)
            .allowsHitTesting(false)
            VStack(spacing: 4) {
                Text(verbatim: Formats.weekdayDayMonth(model.today, model.language).uppercased())
                    .font(Typo.sans(11.5, .semibold))
                    .tracking(2)
                    .foregroundStyle(Palette.accent)
                if let text = board?.affirmation {
                    Text(text)
                        .font(Typo.serifItalic(25))
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 6)
        }
        .frame(height: 470)
    }

    private var focusRow: some View {
        HStack(spacing: 12) {
            if let area = model.focusArea {
                Text("Foco de \(Formats.monthName(model.today, model.language))")
                    .capsLabel(11, color: Palette.accent)
                    .lineLimit(1)
                    .fixedSize()
                Text(verbatim: model.areaName(area))
                    .font(Typo.sans(14, .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .layoutPriority(1)
                ProgressLine(value: model.focusProgress ?? 0).frame(minWidth: 44, maxWidth: 90)
            } else {
                Text("Escolha o foco do mês em Metas")
                    .font(Typo.sans(13.5, .medium)).foregroundStyle(Palette.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .card(14)
    }
}

/// Mural do dia aberto, em tela cheia (Baixar, Enviar, Fixar, Editar).
struct BoardFullView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    let board: Board

    var body: some View {
        let current = model.snapshot.boards.first { $0.id == board.id } ?? board
        ZStack {
            Collage(board: current, gap: 3, cornerRadius: 0, padding: 0).ignoresSafeArea()
            LinearGradient(stops: [
                .init(color: .black.opacity(0.25), location: 0),
                .init(color: .black.opacity(0), location: 0.2),
                .init(color: .black.opacity(0), location: 0.6),
                .init(color: .black.opacity(0.45), location: 1),
            ], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            if let text = current.affirmation {
                AffirmationPlate(text: text, size: 21, opacity: 0.92)
                    .padding(.horizontal, 50)
                    .offset(y: -30)
            }
            VStack {
                HStack {
                    GlassCircleButton(systemImage: "xmark", label: "Fechar") { dismiss() }
                    Spacer()
                }
                Spacer()
                HStack {
                    actionButton("arrow.down.to.line", "Baixar") {}
                    actionButton("square.and.arrow.up", "Enviar") {}
                    actionButton(current.isPinned ? "pin.fill" : "pin", current.isPinned ? "Fixado" : "Fixar") {
                        model.togglePin(current.id)
                    }
                    actionButton("pencil", "Editar") {}
                }
                .frame(height: 66)
                .glass(Capsule())
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 12)
        }
    }

    private func actionButton(_ icon: String, _ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: icon).font(.system(size: 19, weight: .light))
                Text(title).font(Typo.sans(10.5, .medium))
            }
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, minHeight: 56)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
    }
}
