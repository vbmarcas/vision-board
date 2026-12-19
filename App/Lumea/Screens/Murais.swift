import SwiftUI
import UniformTypeIdentifiers
import LumeaCore

/// Aba Murais (rodada 6b, item 48, desenho do Gerente): um mural por vez.
/// De cima para baixo: "Murais" e o "+" (gerar novos); o carrossel, com o mural de hoje primeiro; a contagem
/// "3 de 11"; sob o mural, a área e a frase, "Editar" e "Compartilhar"; no fim, a linha da tela de bloqueio.
/// Saíram a grade de miniaturas e "Adicionar suas fotos" (que fica em Você). Textos: seção 5 do
/// AJUSTES_FOTOS_E_MURAIS.md.
struct MuraisView: View {
    @Environment(AppModel.self) private var model
    /// Foto do fim da tela (modo de demonstração): sem rolagem agora, fica para a compatibilidade.
    var scrollToEnd = false

    @State private var selection: UUID?
    @State private var openBoard: Board?
    @State private var editing: Board?
    @State private var showGuide = false
    @State private var showPaywall = false
    @State private var boardLimit = false
    @State private var deletedToast = false
    @State private var saved: UUID?

    var body: some View {
        let boards = model.carouselBoards
        GeometryReader { geo in
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline) {
                    Text("Murais").font(Typo.serif(32)).foregroundStyle(Palette.ink)
                    Spacer()
                    Button(action: generate) {
                        Image(systemName: "plus").font(.system(size: 18, weight: .regular)).foregroundStyle(Palette.ink)
                            .frame(width: 44, height: 44).glass(Circle())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(Text("Gerar novos murais"))
                    .accessibilityIdentifier("murais.gerar")
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                if boards.isEmpty {
                    emptyState.padding(.horizontal, 20).padding(.top, 24)
                    Spacer(minLength: 0)
                } else {
                    TabView(selection: $selection) {
                        ForEach(boards) { board in
                            page(board, height: max(260, geo.size.height * 0.56))
                                .tag(Optional(board.id))
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    let index = boards.firstIndex { $0.id == selection } ?? 0
                    Text("\(index + 1) de \(boards.count)")
                        .font(Typo.sans(12)).foregroundStyle(Palette.muted).monospacedDigit()
                        .frame(maxWidth: .infinity)
                        .accessibilityIdentifier("murais.contagem")
                }
                lockLine
                    .padding(.horizontal, 20)
                    .padding(.bottom, Metrics.tabBarClearance)
            }
        }
        .background(Palette.background)
        .overlay(alignment: .bottom) {
            if deletedToast {
                Text("Mural excluído.").font(Typo.sans(13, .medium)).foregroundStyle(Palette.ink)
                    .padding(.vertical, 10).padding(.horizontal, 16).glass(Capsule())
                    .padding(.bottom, Metrics.tabBarClearance + 40)
                    .transition(.opacity)
            }
        }
        .onAppear {
            model.recordTodayBoard()
            if selection == nil || !boards.contains(where: { $0.id == selection }) { selection = boards.first?.id }
        }
        .onChange(of: boards.map(\.id)) { _, ids in
            if selection == nil || !ids.contains(where: { $0 == selection }) { selection = ids.first }
        }
        .fullScreenCover(item: $openBoard) { BoardFullView(board: $0).environment(model) }
        .fullScreenCover(item: $editing) { board in
            BoardEditView(boardID: board.id, onDeleted: { showDeleted() }).environment(model)
        }
        .fullScreenCover(isPresented: $showGuide) { LockGuideView().environment(model) }
        .sheet(isPresented: $boardLimit) {
            FreeLimitSheet(kind: .boards, onPlans: {
                boardLimit = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { showPaywall = true }
            })
            .environment(model)
        }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallScreen(onClose: { showPaywall = false }, onFree: { showPaywall = false }, onStartTrial: {
                showPaywall = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { model.generateBoards() }
            })
            .environment(model)
        }
    }

    // MARK: - Um mural do carrossel

    private func page(_ board: Board, height: CGFloat) -> some View {
        let isToday = board.id == model.todayBoard?.id
        let area = BoardEditing.area(of: board)
        return VStack(alignment: .leading, spacing: 10) {
            Button { openBoard = board } label: {
                Collage(board: board, gap: 3, cornerRadius: 0, padding: 0)
                    .frame(maxWidth: .infinity)
                    .frame(height: height)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(alignment: .topLeading) {
                        if isToday {
                            Text("Mural de hoje").font(Typo.sans(11.5, .semibold)).foregroundStyle(Palette.ink)
                                .padding(.vertical, 6).padding(.horizontal, 12).glass(Capsule())
                                .padding(12)
                        }
                    }
            }
            .buttonStyle(PressStyle())
            .accessibilityIdentifier(isToday ? "hoje.mural" : "murais.mural")
            .accessibilityLabel(Text("Abrir o mural do dia"))
            Group {
                if let area, let text = board.affirmation {
                    Text(verbatim: model.areaName(area) + " · " + text)
                } else if let text = board.affirmation {
                    Text(verbatim: text)
                } else if let area {
                    Text(verbatim: model.areaName(area))
                }
            }
            .font(Typo.sans(14)).foregroundStyle(Palette.ink)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
            if let area, let notice = model.photoNotice(area: area, layout: board.layout) {
                BoardPhotoNoticeText(notice: notice, size: 12)
            }
            HStack(spacing: 10) {
                Button { editing = board } label: {
                    actionLabel("Editar", icon: "pencil")
                }
                .buttonStyle(PressStyle())
                .accessibilityIdentifier("murais.editar")
                shareMenu(board)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 14)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    /// "Compartilhar": o mesmo de antes, Baixar (no app Fotos) e Enviar.
    private func shareMenu(_ board: Board) -> some View {
        Menu {
            Button {
                guard !model.isDemo else { return }
                Task { if await PhotoAlbum.saveToLibrary(board) { saved = board.id } }
            } label: {
                if saved == board.id {
                    Label("Salvo", systemImage: "checkmark")
                } else {
                    Label("Baixar", systemImage: "arrow.down.to.line")
                }
            }
            ShareLink(item: BoardImage(board: board), preview: SharePreview(Text("Mural do dia"))) {
                Label("Enviar", systemImage: "square.and.arrow.up")
            }
        } label: {
            actionLabel("Compartilhar", icon: "square.and.arrow.up")
        }
        .accessibilityIdentifier("murais.compartilhar")
    }

    private func actionLabel(_ title: LocalizedStringKey, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).font(.system(size: 13, weight: .regular))
            Text(title).font(Typo.sans(14, .semibold))
        }
        .foregroundStyle(Palette.accent)
        .frame(maxWidth: .infinity, minHeight: 44)
        .card()
    }

    // MARK: - Vazio e tela de bloqueio

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Nenhum mural ainda").font(Typo.sans(17, .semibold)).foregroundStyle(Palette.ink)
            if model.snapshot.goals.isEmpty {
                Text("Crie uma meta e gere murais com as suas fotos.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                WideButton(title: "Criar uma meta") { model.requestedTab = .goals }
                    .padding(.top, 8)
            } else {
                Text("Gere murais a partir das suas metas.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                WideButton(title: "Gerar murais", icon: "sparkles") { generate() }
                    .padding(.top, 8)
            }
        }
    }

    /// A linha pequena do fim, com o plural certo (1 mural / N murais).
    private var lockLine: some View {
        let count = model.rotationPool.count
        return Button { showGuide = true } label: {
            HStack(spacing: 8) {
                Image(systemName: "lock").font(.system(size: 12, weight: .regular)).foregroundStyle(Palette.accent)
                Group {
                    if count == 0 {
                        Text("Tela de bloqueio: nenhum mural ainda")
                    } else if count == 1 {
                        Text("Tela de bloqueio ativa · 1 mural")
                    } else {
                        Text("Tela de bloqueio ativa · \(count) murais")
                    }
                }
                .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.system(size: 11, weight: .light)).foregroundStyle(Palette.handle)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressStyle())
        .accessibilityIdentifier("murais.bloqueio")
    }

    // MARK: - Ações

    /// "+": gerar novos. No grátis, a folha do limite antes da assinatura (item 49).
    private func generate() {
        guard model.canGenerateBoards else {
            boardLimit = true
            return
        }
        let before = Set(model.snapshot.boards.map(\.id))
        withAnimation(.easeOut(duration: 0.2)) { model.generateBoards() }
        if let first = model.carouselBoards.first(where: { !before.contains($0.id) }) { selection = first.id }
    }

    private func showDeleted() {
        withAnimation(.easeOut(duration: 0.2)) { deletedToast = true }
        Task {
            try? await Task.sleep(for: .seconds(1.8))
            withAnimation(.easeIn(duration: 0.2)) { deletedToast = false }
        }
    }
}

/// A imagem do mural para "Enviar", feita só quando ela escolhe enviar.
private struct BoardImage: Transferable {
    let board: Board

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .jpeg) { item in
            await MainActor.run { PhotoAlbum.render(item.board)?.jpegData(compressionQuality: 0.9) } ?? Data()
        }
    }
}
