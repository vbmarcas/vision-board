import SwiftUI
import UIKit

/// Teclado (21/12, achado dela no iPhone): nos campos de várias linhas o Enter pulava linha e não havia como fechar
/// o teclado, que cobria o botão de seguir. Agora: o Enter fecha, há um "OK" acima do teclado e arrastar a tela fecha.
enum Keyboard {
    static func hide() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

extension View {
    /// Para `TextField(..., axis: .vertical)`: a tecla Enter vira "OK" e fecha o teclado, sem pular linha.
    func returnClosesKeyboard(_ text: Binding<String>) -> some View {
        submitLabel(.done)
            .onChange(of: text.wrappedValue) { _, new in
                guard new.contains("\n") else { return }
                text.wrappedValue = new.replacingOccurrences(of: "\n", with: " ")
                    .trimmingCharacters(in: .whitespaces)
                Keyboard.hide()
            }
    }

    /// Barra com "OK" acima do teclado. Vai uma vez na raiz de cada tela cheia (abas, onboarding, folhas com campo).
    func keyboardOKBar() -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button { Keyboard.hide() } label: { Text("OK").font(Typo.sans(16, .semibold)) }
                    .tint(Palette.accent)
                    .accessibilityIdentifier("teclado.ok")
            }
        }
    }
}
