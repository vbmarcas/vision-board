import SwiftUI
import LumeaCore

/// As telas dos widgets (item 18). O mesmo código desenha o widget de verdade e a prévia dentro do app
/// (fotos 20 e 21), então a prévia nunca fica diferente do widget.
///
/// Widget discreto (decisão 41; auditor-1, achado 9): com o iPhone bloqueado, o iOS esconde o que tem
/// `.privacySensitive()`: a afirmação, a área do foco, o texto da meta e a situação dela. Ficam o nome do
/// widget, o mural, o enfeite e a contagem de ações. As fotos 20-widgets-escondidos mostram esse modo.

/// Pequeno: o mural do dia.
struct BoardWidgetView: View {
    let day: WidgetDay

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            WidgetBoardPicture(board: day.board, small: true)
            Text("Mural do dia").capsLabel(10, color: .white, tracking: 0.12)
                .shadow(color: .black.opacity(0.4), radius: 3).padding(10)
        }
    }
}

/// Pequeno: a afirmação de hoje e as ações.
struct AffirmationWidgetView: View {
    let day: WidgetDay

    var body: some View {
        VStack(alignment: .leading) {
            Text("Hoje").capsLabel(10, color: Palette.accent, tracking: 0.12)
            Spacer(minLength: 4)
            if let text = day.affirmation {
                Text(verbatim: text).font(Typo.serifItalic(15)).foregroundStyle(Palette.ink)
                    .lineLimit(4).minimumScaleFactor(0.8)
                    .privacySensitive()
            } else {
                OpenAppHint()
            }
            Spacer(minLength: 4)
            Text("\(day.actionsDone) de \(day.actionsTotal) ações").font(Typo.sans(11)).foregroundStyle(Palette.muted)
        }
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

/// Médio: o mural e a meta do foco do mês.
struct FocusWidgetView: View {
    let day: WidgetDay
    let language: AILanguage

    var body: some View {
        HStack(spacing: 0) {
            WidgetBoardPicture(board: day.board, small: false)
            .frame(width: 150)
            .clipped()
            VStack(alignment: .leading, spacing: 8) {
                if let area = day.focusArea {
                    Text("Foco: \(language.pick(area.name))").capsLabel(10, color: Palette.accent, tracking: 0.12)
                        .lineLimit(1)
                        .privacySensitive()
                }
                if let goal = day.focusGoal {
                    Text(verbatim: goal.text).font(Typo.sans(13, .semibold)).foregroundStyle(Palette.ink).lineLimit(1)
                        .privacySensitive()
                    ProgressLine(value: GoalTexts.progress(goal, today: day.day) ?? 0, height: 5)
                    Text(verbatim: GoalTexts.status(of: goal, today: day.day, language: language))
                        .font(Typo.sans(11)).foregroundStyle(Palette.muted)
                        .privacySensitive()
                } else {
                    OpenAppHint()
                }
                Spacer(minLength: 0)
                // Sem as visualizações (1.0, R19): "Passo de hoje", com o próximo passo da meta do foco.
                if Recursos.visualizacoes {
                    Label { Text("Visualizar 3 min") } icon: { Image(systemName: "play.fill") }
                        .font(Typo.sans(11.5, .semibold)).foregroundStyle(Palette.accent)
                } else if let step = day.nextStep {
                    VStack(alignment: .leading, spacing: 2) {
                        Label { Text("Passo de hoje") } icon: { Image(systemName: "checkmark.circle") }
                            .font(Typo.sans(11, .semibold)).foregroundStyle(Palette.accent)
                        Text(verbatim: step).font(Typo.sans(11.5)).foregroundStyle(Palette.ink).lineLimit(1)
                            .privacySensitive()
                    }
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

/// O mural no widget. No app (prévia), a colagem com as fotos; no widget, a imagem pequena que o app deixou no
/// App Group (rodada 5a); sem ela, a colagem com os gradientes.
struct WidgetBoardPicture: View {
    let board: Board?
    let small: Bool
    @Environment(\.photoImage) private var provider

    var body: some View {
        if let board {
            if provider == nil, let image = SharedStore.readBoardImage(board, small: small) {
                Image(uiImage: image).resizable().scaledToFill()
            } else if small {
                Collage(layout: .four, photoIDs: board.photos.prefix(4).map(\.id), gap: 2, cornerRadius: 0, padding: 0)
            } else {
                Collage(board: board, gap: 2, cornerRadius: 0, padding: 0)
            }
        } else {
            DemoPicture(key: "dawn")
        }
    }
}

/// Sem retrato ainda (app nunca aberto): convite para abrir.
struct OpenAppHint: View {
    var body: some View {
        Text("Abra o app para ver o mural de hoje.").font(Typo.sans(12)).foregroundStyle(Palette.muted)
            .lineLimit(3)
    }
}
