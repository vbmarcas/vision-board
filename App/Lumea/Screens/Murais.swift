import SwiftUI
import LumeaCore

/// Murais (rodada 10, decisão 56): todos em grade, os mais novos primeiro, com três filtros (Todos, Favoritos e Área).
/// Tocar abre em tela cheia, e arrastar para o lado passa para o próximo. O "+" gera outros.
struct MuraisView: View {
    @Environment(AppModel.self) private var model
    var scrollToEnd = false
    @State private var filter: BoardFilter = .all
    @State private var viewing: BoardsToView?
    @State private var generate: GenerateRequest?
    @State private var openGoal: Goal?
    @State private var askNewGoal = false
    @State private var boardLimit = false

    var body: some View {
        let boards = model.boards(filter)
        VStack(alignment: .leading, spacing: 0) {
            header.padding(.horizontal, 20).padding(.top, 10)
            if model.snapshot.boards.isEmpty {
                emptyState.padding(.horizontal, 20).padding(.top, 20)
                Spacer(minLength: 0)
            } else {
                pills.padding(.horizontal, 20).padding(.top, 8)
                if boards.isEmpty {
                    emptyFilter.padding(.horizontal, 20).padding(.top, 18)
                    Spacer(minLength: 0)
                } else {
                    grid(boards)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Palette.background)
        .onAppear { model.recordTodayBoard() }
        .fullScreenCover(item: $viewing) { BoardViewer($0).environment(model) }
        .fullScreenCover(item: $openGoal) { GoalDetailView(goalID: $0.id).environment(model) }
        .newGoalFlow(isAsked: $askNewGoal) { openGoal = $0 }
        .generateBoardsFlow($generate) { ids in
            // Os novos ficam no alto de "Todos", e a tela cheia já abre neles.
            filter = .all
            viewing = model.viewer(ids)
        }
        .planLimitFlow(isPresented: $boardLimit, kind: .boards)
    }

    // MARK: - Topo e filtros

    private var header: some View {
        HStack {
            Text("Murais").font(Typo.serif(32)).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            AddButton(label: "Gerar murais") { generate = GenerateRequest() }
                .accessibilityIdentifier("murais.gerar")
        }
    }

    private var pills: some View {
        HStack(spacing: 8) {
            Button { select(.all) } label: { pill(Text("Todos"), isOn: filter == .all) }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(filter == .all ? .isSelected : [])
                .accessibilityIdentifier("murais.filtro.todos")
            Button { select(.favorites) } label: { pill(Text("Favoritos"), isOn: filter == .favorites) }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(filter == .favorites ? .isSelected : [])
                .accessibilityIdentifier("murais.filtro.favoritos")
            areaMenu
            Spacer(minLength: 0)
        }
    }

    /// "Área ▾": os misturados e as 12 áreas, com a cor de cada uma.
    private var areaMenu: some View {
        Menu {
            Button { select(.mixed) } label: { Label("Misturados", systemImage: "square.grid.2x2") }
            Divider()
            ForEach(LifeArea.allCases, id: \.self) { area in
                Button { select(.area(area)) } label: {
                    Label { Text(verbatim: model.areaName(area)) } icon: { AreaDot.image(area) }
                }
            }
        } label: {
            switch filter {
            case .area(let area): pill(Text(verbatim: model.areaShortName(area)), isOn: true, opens: true)
            case .mixed: pill(Text("Misturados"), isOn: true, opens: true)
            case .all, .favorites: pill(Text("Área"), isOn: false, opens: true)
            }
        }
        .accessibilityLabel(Text("Filtrar por área"))
        .accessibilityIdentifier("murais.filtro.area")
    }

    private func pill(_ title: Text, isOn: Bool, opens: Bool = false) -> some View {
        HStack(spacing: 5) {
            title.font(Typo.sans(13.5, isOn ? .semibold : .regular)).lineLimit(1)
            if opens { Image(systemName: "chevron.down").font(.system(size: 10, weight: .semibold)) }
        }
        .foregroundStyle(isOn ? Color.white : Palette.ink)
        .padding(.horizontal, 15)
        .frame(minHeight: 36)
        .background(isOn ? Palette.accent : Palette.card, in: Capsule())
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    private func select(_ new: BoardFilter) { withAnimation(.easeOut(duration: 0.2)) { filter = new } }

    // MARK: - A grade

    private func grid(_ boards: [Board]) -> some View {
        let today = model.todayBoard?.id
        return ScrollViewReader { proxy in
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 18) {
                    ForEach(boards) { board in tile(board, isToday: board.id == today, among: boards) }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, Metrics.tabBarClearance)
                Color.clear.frame(height: 1).id("fim")
            }
            .task {
                guard scrollToEnd else { return }
                try? await Task.sleep(for: .milliseconds(200))
                proxy.scrollTo("fim", anchor: .bottom)
            }
        }
    }

    private func tile(_ board: Board, isToday: Bool, among boards: [Board]) -> some View {
        let locked = model.isLocked(board)
        return Button {
            if locked {
                boardLimit = true
            } else {
                viewing = BoardsToView(boards: boards.filter { !model.isLocked($0) }, start: board.id)
            }
        } label: {
            VStack(alignment: .leading, spacing: 7) {
                Collage(board: board, gap: 2, cornerRadius: 0, padding: 0)
                    .frame(maxWidth: .infinity)
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(alignment: .topLeading) {
                        if locked {
                            Image(systemName: "lock.fill").font(.system(size: 11, weight: .semibold)).foregroundStyle(Palette.ink)
                                .frame(width: 28, height: 28).glass(Circle()).padding(8)
                                .accessibilityLabel(Text("Plano completo"))
                        }
                    }
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 5) {
                        Text(verbatim: model.boardName(board)).font(Typo.sans(13.5, .semibold)).foregroundStyle(Palette.ink)
                            .lineLimit(1)
                        if board.isFavorite {
                            Image(systemName: "heart.fill").font(.system(size: 11)).foregroundStyle(Palette.heart)
                                .accessibilityLabel(Text("Favorito"))
                        }
                    }
                    Text(verbatim: model.boardDetail(board, isToday: isToday)).font(Typo.sans(12)).foregroundStyle(Palette.muted)
                        .lineLimit(1)
                }
                .padding(.horizontal, 2)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier("murais.mural")
    }

    // MARK: - Vazios

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Nenhum mural ainda").font(Typo.serif(23)).foregroundStyle(Palette.ink)
            if model.activeGoals.isEmpty {
                Text("Crie uma meta, e o mural dela sai pronto com as suas fotos.")
                    .font(Typo.sans(14.5)).foregroundStyle(Palette.muted).lineSpacing(3)
                WideButton(title: "Criar uma meta") { askNewGoal = true }.padding(.top, 10)
            } else {
                Text("Escolha as áreas, e o app monta os murais com as suas fotos.")
                    .font(Typo.sans(14.5)).foregroundStyle(Palette.muted).lineSpacing(3)
                WideButton(title: "Gerar murais", icon: "sparkles") { generate = GenerateRequest(areas: model.myYearAreas) }
                    .padding(.top, 10)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    /// Filtro sem mural: uma linha e o caminho para resolver.
    private var emptyFilter: some View {
        VStack(alignment: .leading, spacing: 2) {
            switch filter {
            case .favorites:
                Text("Nenhum favorito ainda. Abra um mural e toque no coração.")
                    .font(Typo.sans(14.5)).foregroundStyle(Palette.muted)
            case .mixed:
                Text("Nenhum mural com mais de uma área ainda.").font(Typo.sans(14.5)).foregroundStyle(Palette.muted)
                generateOne(GenerateRequest(areas: model.myYearAreas))
            case .area(let area):
                Text("Nenhum mural com esta área ainda.").font(Typo.sans(14.5)).foregroundStyle(Palette.muted)
                generateOne(GenerateRequest(areas: [area]))
            case .all:
                EmptyView()
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func generateOne(_ request: GenerateRequest) -> some View {
        Button { generate = request } label: {
            Text("Gerar um").font(Typo.sans(14.5, .semibold)).foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier("murais.gerar-um")
    }
}

/// A bolinha da cor da área como imagem: dentro de um menu do iPhone, a forma comum perde a cor.
enum AreaDot {
    @MainActor static func image(_ area: LifeArea) -> Image {
        let dot = UIImage(systemName: "circle.fill")?.withTintColor(UIColor(Palette.area(area)), renderingMode: .alwaysOriginal)
        return Image(uiImage: dot ?? UIImage())
    }
}
