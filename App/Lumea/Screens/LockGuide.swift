import SwiftUI
import LumeaCore

/// Passo a passo único para a tela de bloqueio trocar sozinha (decisão 27, Photo Shuffle por álbum).
struct LockGuideView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(AppModel.self) private var model
    @State private var showShortcut = false

    var body: some View {
        GeometryReader { geo in
            content(small: geo.size.height < 700)
        }
        .background(Palette.background.ignoresSafeArea())
        .sheet(isPresented: $showShortcut) {
            ShortcutGuideSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(30)
                .presentationBackground(Palette.background)
        }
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
                // Nenhum app pode abrir a edição da tela de bloqueio (regra da Apple): fica a instrução,
                // não um botão (auditor-1, achado 4).
                HStack(spacing: 10) {
                    Image(systemName: "hand.tap").font(.system(size: 16, weight: .light)).foregroundStyle(Palette.accent)
                    Text("Com o iPhone desbloqueado, toque e segure a tela de bloqueio e escolha “Personalizar”.")
                        .font(Typo.sans(14, .medium)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 14)
                .padding(.horizontal, 16)
                .card(16)
                TextLink(title: "Prefiro o atalho automático (avançado)") { showShortcut = true }
                    .accessibilityIdentifier("guia.atalho")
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

/// Caminho 2 de docs/TROCAR_PAPEL_DE_PAREDE.md: uma automação do app Atalhos que põe o mural do dia como fundo.
/// Usa a ação "Mural do dia" do Lumea (`TodayBoardIntent`) e a "Definir foto do papel de parede" do próprio iPhone.
/// Textos PROVISÓRIOS, para o Redator.
struct ShortcutGuideSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Atalho automático")
                    .font(Typo.serif(26)).foregroundStyle(Palette.ink)
                    .padding(.top, 28)
                Text("O app Atalhos, da Apple, pode trocar o fundo pelo mural do dia, todo dia, sozinho. Você monta uma vez.")
                    .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                step(1, "Abra o app Atalhos", "Toque em Automação e depois em Nova Automação (ou em +).")
                step(2, "Escolha “Hora do Dia”", "Por exemplo, 6h, Diariamente. Marque “Executar Imediatamente”.")
                step(3, "Adicione a ação “Mural do dia”", "Ela é do \(AppIdentity.name) e entrega a imagem do mural de hoje.")
                step(4, "Adicione “Definir Foto do Papel de Parede”", "Escolha a tela de bloqueio, a tela inicial ou as duas.")
                step(5, "Desligue “Mostrar Pré-visualização”", "Assim a troca acontece sem pedir nada. Toque em OK.")
                Text("Se o seu iPhone não fizer a troca, use o passo a passo da tela anterior: ele não depende do Atalhos.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
                WideButton(title: "Entendi") { dismiss() }
                    .padding(.top, 8)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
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
                    .fixedSize(horizontal: false, vertical: true)
                Text(detail).font(Typo.sans(13)).foregroundStyle(Palette.muted).lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 4)
        }
    }
}
