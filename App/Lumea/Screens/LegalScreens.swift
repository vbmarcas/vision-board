import SwiftUI
import LumeaCore

// Privacidade, termos e ajuda dentro do app (rodada 9, decisão 55). A Apple exige a política num lugar fácil de achar (5.1.1(i)) e
// um jeito fácil de falar com quem responde pelo app (1.5). O texto da política fica em Resources/Legal: o mesmo arquivo
// gera a página do site (site/gerar_site.py), para nunca haver duas versões.

/// Quem responde pelo app e como falar (Resources/Legal/contato.json). Vazio até ela dizer; `pronto_para_loja.py` não
/// deixa mandar à Apple com algum destes em branco.
struct LegalInfo: Decodable {
    var responsavel: String
    var email: String
    var site: String
    /// aaaa-mm-dd
    var atualizado: String

    static let current: LegalInfo = {
        guard let data = LegalText.data("contato", "json"), let info = try? JSONDecoder().decode(LegalInfo.self, from: data)
        else { return LegalInfo(responsavel: "", email: "", site: "", atualizado: "") }
        return info
    }()

    /// O endereço para "Falar com a gente", com o assunto já escrito.
    var mailURL: URL? {
        guard !email.isEmpty else { return nil }
        var parts = URLComponents()
        parts.scheme = "mailto"
        parts.path = email
        parts.queryItems = [URLQueryItem(name: "subject", value: AppIdentity.name)]
        return parts.url
    }
}

/// O texto da política, já com o nome, o contato e a data.
enum LegalText {
    static func data(_ name: String, _ type: String) -> Data? {
        let url = Bundle.main.url(forResource: name, withExtension: type, subdirectory: "Legal")
            ?? Bundle.main.url(forResource: name, withExtension: type)
        return url.flatMap { try? Data(contentsOf: $0) }
    }

    static func policy(_ language: AILanguage) -> [LegalBlock] {
        let name = language == .ptBR ? "politica-pt" : "politica-en"
        guard let raw = data(name, "txt").flatMap({ String(data: $0, encoding: .utf8) }) else { return [] }
        let info = LegalInfo.current
        let missing = language == .ptBR ? "[a preencher]" : "[to be filled in]"
        let text = raw.replacingOccurrences(of: "{{app}}", with: AppIdentity.name)
            .replacingOccurrences(of: "{{responsavel}}", with: info.responsavel.isEmpty ? missing : info.responsavel)
            .replacingOccurrences(of: "{{email}}", with: info.email.isEmpty ? missing : info.email)
            .replacingOccurrences(of: "{{data}}", with: day(info.atualizado, language))
        return LegalBlock.parse(text)
    }

    private static func day(_ iso: String, _ language: AILanguage) -> String {
        let parts = iso.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, let day = DayKey(year: parts[0], month: parts[1], day: parts[2]) else { return iso }
        return Formats.fullDate(day, language)
    }
}

/// Uma linha do texto: `# ` título, `## ` seção, `- ` item; o resto é parágrafo.
struct LegalBlock: Identifiable, Equatable {
    enum Kind { case title, heading, item, paragraph }
    let id: Int
    let kind: Kind
    let text: String

    static func parse(_ raw: String) -> [LegalBlock] {
        raw.split(whereSeparator: \.isNewline).enumerated().compactMap { index, line in
            let line = line.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { return nil }
            if line.hasPrefix("## ") { return LegalBlock(id: index, kind: .heading, text: String(line.dropFirst(3))) }
            if line.hasPrefix("# ") { return LegalBlock(id: index, kind: .title, text: String(line.dropFirst(2))) }
            if line.hasPrefix("- ") { return LegalBlock(id: index, kind: .item, text: String(line.dropFirst(2))) }
            return LegalBlock(id: index, kind: .paragraph, text: line)
        }
    }
}

/// A política inteira, sem depender da internet.
struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    /// O idioma do iPhone (o mesmo que o AppModel usa), sem depender do modelo.
    private let blocks = LegalText.policy(AILanguage(languageCode: Locale.preferredLanguages.first ?? "pt-BR"))

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 14)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(blocks) { block in line(block) }
                }
                .padding(.bottom, 32)
                .textSelection(.enabled)
            }
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .presentationBackground(Palette.background)
    }

    @ViewBuilder private func line(_ block: LegalBlock) -> some View {
        switch block.kind {
        case .title:
            Text(verbatim: block.text).font(Typo.serif(28)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
        case .heading:
            Text(verbatim: block.text).font(Typo.sans(16, .semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
                .accessibilityAddTraits(.isHeader)
        case .item:
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Circle().fill(Palette.handle).frame(width: 5, height: 5).offset(y: -3)
                Text(verbatim: block.text).font(Typo.sans(14.5)).foregroundStyle(Palette.ink).lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
        case .paragraph:
            Text(verbatim: block.text).font(Typo.sans(14.5)).foregroundStyle(Palette.ink).lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - Ajuda

/// Você → Ajuda: as dúvidas mais comuns, cada uma com o caminho no app, e o e-mail de contato.
struct HelpView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var open: Int?

    private struct Question {
        let title: LocalizedStringKey
        let answer: LocalizedStringKey
    }

    private var questions: [Question] {
        var list = [
            Question(title: "Como coloco os murais na tela de bloqueio?",
                     answer: "Em Você, toque em Álbum \(AppIdentity.name). O passo a passo cria o álbum no Fotos e mostra onde escolher esse álbum no iPhone."),
            Question(title: "Como uso as minhas fotos?",
                     answer: "Em Você, toque em Suas fotos. Dá para trazer um álbum inteiro ou escolher uma a uma, e trocar a área de cada foto."),
            Question(title: "Como uso só as minhas fotos nos murais?",
                     answer: "Em Você, toque em Fotos dos murais e escolha Só as minhas fotos. Os murais que já existem também mudam."),
            Question(title: "Como mudo um mural?",
                     answer: "Na aba Murais, abra o mural e toque em Editar. Você troca as fotos, a frase, o título e o formato."),
        ]
        if model.account.isAvailable {
            list.append(Question(title: "Como troco de iPhone sem perder nada?",
                                 answer: "Crie sua conta em Você, Sua conta. No iPhone novo, toque em Já tenho conta na primeira tela."))
        }
        list.append(Question(title: "Como cancelo a assinatura?",
                             answer: "Em Você, toque em \(AppIdentity.name) completo e em Gerenciar ou cancelar. Quem cobra é a Apple."))
        list.append(model.account.isAvailable
            ? Question(title: "Como apago meus dados?",
                       answer: "Em Você, Sua conta, toque em Apagar conta. Sem conta, basta desinstalar o app.")
            : Question(title: "Como apago meus dados?", answer: "Desinstale o app: os dados dele saem do iPhone."))
        return list
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 10)
            Text("Ajuda").font(Typo.serif(30)).foregroundStyle(Palette.ink)
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    ForEach(Array(questions.enumerated()), id: \.offset) { index, question in
                        row(index, question, last: index == questions.count - 1)
                    }
                }
                .padding(.horizontal, 16)
                .card()
                .padding(.top, 18)
                contact.padding(.top, 18)
            }
        }
        .padding(.horizontal, Metrics.screenPadding)
        .padding(.bottom, Metrics.bottomExtra)
        .background(Palette.background.ignoresSafeArea())
    }

    private func row(_ index: Int, _ question: Question, last: Bool) -> some View {
        let isOpen = open == index
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { open = isOpen ? nil : index }
            } label: {
                HStack(spacing: 12) {
                    Text(question.title).font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.down").font(.system(size: 13, weight: .light)).foregroundStyle(Palette.handle)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .padding(.vertical, 16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(isOpen ? Text("Fecha a resposta") : Text("Mostra a resposta"))
            if isOpen {
                Text(question.answer).font(Typo.sans(14)).foregroundStyle(Palette.muted).lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 16)
                    .transition(.opacity)
            }
            if !last { Rectangle().fill(Palette.line).frame(height: 1) }
        }
    }

    @ViewBuilder private var contact: some View {
        if let url = LegalInfo.current.mailURL {
            Link(destination: url) {
                Text("Falar com a gente").font(Typo.sans(15, .semibold)).foregroundStyle(Palette.accent)
                    .frame(maxWidth: .infinity, minHeight: Metrics.buttonHeight)
                    .overlay(RoundedRectangle(cornerRadius: Metrics.buttonRadius, style: .continuous)
                        .stroke(Palette.accent, lineWidth: 1.5))
            }
            .accessibilityIdentifier("ajuda.contato")
        } else {
            #if DEBUG || PERSONAL
            Text("Aqui entra o botão Falar com a gente, com o e-mail de contato (teste).")
                .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            #endif
        }
    }
}
