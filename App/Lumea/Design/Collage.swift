import SwiftUI
import LumeaCore

/// Colagem do mural: 4 (2×2), 6 (uma grande 2×2 e cinco pequenas numa grade 3×3) ou 9 (3×3).
struct Collage: View {
    let layout: BoardLayout
    let photoIDs: [String]
    var gap: CGFloat = 4
    var cellRadius: CGFloat = 6
    var cornerRadius: CGFloat = 14
    var padding: CGFloat? = nil
    var affirmation: String? = nil
    var affirmationSize: CGFloat = 17

    init(board: Board, gap: CGFloat = 4, cornerRadius: CGFloat = 14, padding: CGFloat? = nil,
         affirmation: String? = nil, affirmationSize: CGFloat = 17) {
        self.layout = board.layout
        self.photoIDs = board.photos.map(\.id)
        self.gap = gap
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.affirmation = affirmation
        self.affirmationSize = affirmationSize
    }

    init(layout: BoardLayout, photoIDs: [String], gap: CGFloat = 4, cornerRadius: CGFloat = 14, padding: CGFloat? = nil,
         affirmation: String? = nil, affirmationSize: CGFloat = 17) {
        self.layout = layout
        self.photoIDs = photoIDs
        self.gap = gap
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.affirmation = affirmation
        self.affirmationSize = affirmationSize
    }

    /// Quadros em unidades da grade: (coluna, linha, largura, altura).
    static func cells(for layout: BoardLayout) -> (columns: Int, rows: Int, frames: [(Int, Int, Int, Int)]) {
        switch layout {
        case .four:
            return (2, 2, [(0, 0, 1, 1), (1, 0, 1, 1), (0, 1, 1, 1), (1, 1, 1, 1)])
        case .six:
            return (3, 3, [(0, 0, 2, 2), (2, 0, 1, 1), (2, 1, 1, 1), (0, 2, 1, 1), (1, 2, 1, 1), (2, 2, 1, 1)])
        case .nine:
            return (3, 3, (0..<9).map { ($0 % 3, $0 / 3, 1, 1) })
        }
    }

    var body: some View {
        let inset = padding ?? gap
        GeometryReader { geo in
            let grid = Self.cells(for: layout)
            let w = geo.size.width - inset * 2
            let h = geo.size.height - inset * 2
            let cw = (w - gap * CGFloat(grid.columns - 1)) / CGFloat(grid.columns)
            let ch = (h - gap * CGFloat(grid.rows - 1)) / CGFloat(grid.rows)
            ZStack(alignment: .topLeading) {
                ForEach(Array(grid.frames.enumerated()), id: \.offset) { index, f in
                    let width = cw * CGFloat(f.2) + gap * CGFloat(f.2 - 1)
                    let height = ch * CGFloat(f.3) + gap * CGFloat(f.3 - 1)
                    picture(at: index, size: CGSize(width: max(0, width), height: max(0, height)))
                        .frame(width: max(0, width), height: max(0, height))
                        .clipShape(RoundedRectangle(cornerRadius: cellRadius, style: .continuous))
                        .offset(x: inset + CGFloat(f.0) * (cw + gap), y: inset + CGFloat(f.1) * (ch + gap))
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
        .background(Palette.card)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay {
            if let affirmation {
                AffirmationPlate(text: affirmation, size: affirmationSize)
                    .padding(.horizontal, 24)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Mural"))
        .accessibilityValue(Text(affirmation ?? ""))
    }

    @ViewBuilder
    private func picture(at index: Int, size: CGSize) -> some View {
        if photoIDs.isEmpty {
            Palette.line
        } else {
            PhotoTile(photoID: photoIDs[index % photoIDs.count], size: size)
        }
    }
}

/// Quem entrega a imagem de uma foto do mural no tamanho pedido (rodada 5a). O app põe o leitor dele
/// (PhotoLibrary: miniatura do pacote ou da foto da pessoa); o widget não tem leitor e usa a imagem
/// pequena que o app deixa no App Group. Sem leitor, ou foto sem imagem, fica o gradiente de hoje.
typealias PhotoImageProvider = (_ photoID: String, _ maxPixel: CGFloat) -> UIImage?

private struct PhotoImageProviderKey: EnvironmentKey {
    static let defaultValue: PhotoImageProvider? = nil
}

extension EnvironmentValues {
    var photoImage: PhotoImageProvider? {
        get { self[PhotoImageProviderKey.self] }
        set { self[PhotoImageProviderKey.self] = newValue }
    }
}

/// Uma foto do mural no tamanho do quadro: a miniatura do tamanho da tela, nunca a foto de 1600 px inteira.
struct PhotoTile: View {
    let photoID: String
    let size: CGSize
    @Environment(\.photoImage) private var provider
    @Environment(\.displayScale) private var scale

    var body: some View {
        if let provider, let image = provider(photoID, max(size.width, size.height) * scale) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: size.width, height: size.height)
                .clipped()
        } else {
            DemoPicture(photoID: photoID)
        }
    }
}

/// A afirmação sobre a foto: serifa itálica numa placa clara.
struct AffirmationPlate: View {
    let text: String
    var size: CGFloat = 17
    var opacity: Double = 0.9

    var body: some View {
        Text(text)
            .font(Typo.serifItalic(size))
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .lineSpacing(size * 0.12)
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            .frame(maxWidth: 300)
            .background(Palette.background.opacity(opacity), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
