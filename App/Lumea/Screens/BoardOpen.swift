import SwiftUI
import LumeaCore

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
