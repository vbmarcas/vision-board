import SwiftUI
import LumeaCore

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
