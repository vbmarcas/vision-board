import SwiftUI
import LumeaCore

/// Murais (esboço 5): GERAR NOVOS sempre à mão, a tela de bloqueio e a grade de murais.
struct BoardsView: View {
    @Environment(AppModel.self) private var model
    @State private var openBoard: Board?
    @State private var showGuide = false
    @State private var showPaywall = false
    @State private var message: LocalizedStringKey?
    @State private var working = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("Murais").font(Typo.serif(32)).foregroundStyle(Palette.ink)
                    Spacer()
                    Button {
                        Task { await generate() }
                    } label: {
                        HStack(spacing: 6) {
                            if working {
                                ProgressView().tint(.white).controlSize(.small)
                            } else {
                                Image(systemName: "sparkles").font(.system(size: 14, weight: .regular))
                            }
                            Text("Gerar novos").font(Typo.sans(12.5, .semibold)).textCase(.uppercase).tracking(0.5)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .frame(height: 40)
                        .background(Palette.accent, in: Capsule())
                    }
                    .buttonStyle(PressStyle())
                    .disabled(working)
                    .accessibilityIdentifier("murais.gerar")
                }
                .padding(.horizontal, 4)

                if let message {
                    Text(message).font(Typo.sans(13)).foregroundStyle(Palette.muted)
                        .padding(14).frame(maxWidth: .infinity, alignment: .leading).card(14)
                }

                Button { showGuide = true } label: {
                    HStack(spacing: 12) {
                        IconBadge(systemImage: "lock", size: 38, iconSize: 17)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Tela de bloqueio ativa").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.ink)
                            Text("\(model.rotationPool.count) murais trocando todo dia")
                                .font(Typo.sans(12)).foregroundStyle(Palette.muted)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.system(size: 14, weight: .light)).foregroundStyle(Palette.muted)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 14)
                    .card(16)
                }
                .buttonStyle(PressStyle())

                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 12) {
                    ForEach(model.boardsNewestFirst) { board in
                        Button { openBoard = board } label: { BoardCard(board: board) }
                            .buttonStyle(PressStyle())
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, Metrics.tabBarClearance)
        }
        .background(Palette.background)
        .fullScreenCover(item: $openBoard) { BoardFullView(board: $0) }
        .fullScreenCover(isPresented: $showGuide) { LockGuideView() }
        .fullScreenCover(isPresented: $showPaywall) {
            PaywallScreen(onClose: { showPaywall = false }, onFree: { showPaywall = false }, onStartTrial: { showPaywall = false })
                .environment(model)
        }
    }

    private func generate() async {
        guard model.canGenerateBoards else {
            showPaywall = true
            return
        }
        model.generateBoards()
    }
}

/// Um mural na grade: colagem, nome e quando entrou.
struct BoardCard: View {
    @Environment(AppModel.self) private var model
    let board: Board

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Collage(board: board, gap: 3)
                .frame(height: 200)
                .overlay(alignment: .topTrailing) {
                    if board.isPinned {
                        Image(systemName: "pin")
                            .font(.system(size: 12, weight: .regular))
                            .foregroundStyle(Palette.ink)
                            .frame(width: 26, height: 26)
                            .glass(Circle())
                            .padding(8)
                            .accessibilityLabel(Text("Fixado"))
                    }
                }
            Text(verbatim: board.title ?? String(localized: "Mural"))
                .font(Typo.sans(13, .semibold)).foregroundStyle(Palette.ink).lineLimit(1)
            Text(verbatim: when)
                .font(Typo.sans(11.5)).foregroundStyle(Palette.muted)
                .padding(.top, -4)
        }
    }

    private var when: String {
        let days = board.createdOn.days(until: model.today)
        if model.todayBoard?.id == board.id { return String(localized: "Hoje") }
        if let area = model.focusArea, (board.photoCountByArea[area] ?? 0) * 2 >= board.photos.count {
            return String(localized: "Foco: \(model.areaName(area))")
        }
        if days <= 0 { return String(localized: "novo") }
        if days == 1 { return String(localized: "ontem") }
        return String(localized: "há \(days) dias")
    }
}

/// Passo a passo único para a tela de bloqueio trocar sozinha (decisão 27, Photo Shuffle por álbum).
struct LockGuideView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model

    var body: some View {
        GeometryReader { geo in
            content(small: geo.size.height < 700)
        }
        .background(Palette.background.ignoresSafeArea())
    }

    private func content(small: Bool) -> some View {
        VStack(spacing: 0) {
            HStack {
                GlassCircleButton(systemImage: "chevron.left", label: "Voltar", plain: true) { dismiss() }
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            LockScreenMock(width: small ? 140 : 190, height: small ? 184 : 250).padding(.top, small ? 0 : 8)
            VStack(alignment: .leading, spacing: 16) {
                Text("Seus murais trocando na tela de bloqueio")
                    .font(Typo.serif(25)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                step(1, "Segure o dedo na tela de bloqueio", "Toque em + para criar uma nova.")
                step(2, "Escolha “Embaralhar fotos”", "Depois, “Álbum” e o álbum \(AppIdentity.name).")
                step(3, "Frequência: “Diariamente”", "O iPhone troca o mural sozinho todo dia.")
            }
            .padding(.horizontal, 24)
            .padding(.top, small ? 18 : 32)
            Spacer(minLength: 0)
            if model.photosRefused {
                // Recusou o acesso às fotos: o resto do app segue igual (TEXTOS_ACESSOS).
                Text("Tudo bem. Você ainda pode baixar ou compartilhar cada mural e usar como fundo de tela quando quiser. Se mudar de ideia, é só ligar em Ajustes.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 10)
            }
            VStack(spacing: 6) {
                WideButton(title: "Abrir a tela de bloqueio") {}
                TextLink(title: "Prefiro o atalho automático (avançado)") {}
            }
            .padding(.horizontal, Metrics.screenPadding)
            .padding(.bottom, Metrics.bottomExtra)
        }
    }

    private func step(_ n: Int, _ title: LocalizedStringKey, _ detail: LocalizedStringKey) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(verbatim: "\(n)")
                .font(Typo.sans(14, .semibold))
                .foregroundStyle(.white)
                .frame(width: 30, height: 30)
                .background(Palette.accent, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.sans(15, .semibold)).foregroundStyle(Palette.ink)
                Text(detail).font(Typo.sans(13)).foregroundStyle(Palette.muted).lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 4)
        }
    }
}
