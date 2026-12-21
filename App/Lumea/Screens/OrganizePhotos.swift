import SwiftUI
import LumeaCore

/// "Organizar fotos" (rodada 7a, item 55; textos da seção 8.4 do AJUSTES_FOTOS_E_MURAIS.md): as fotos sem
/// área, uma por vez. A foto grande; as 3 áreas mais prováveis em botões grandes e "Outra área" (as 10);
/// passar para o lado (ou "Pular") deixa a foto sem área; "Desfazer" volta um passo; "12 de 40" no topo.
/// A escolha dela vale para sempre e ensina o motor, só neste iPhone. Os murais que já existem não mudam.
struct OrganizePhotosView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var queue: PhotoSortingQueue
    @State private var choosingOther = false
    @State private var drag: CGFloat = 0

    init() {
        // A fila nasce no `onAppear` (o modelo ainda não está no ambiente aqui).
        _queue = State(initialValue: PhotoSortingQueue(photos: []))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                if queue.canUndo {
                    Button { withAnimation(.easeOut(duration: 0.2)) { model.undo(in: &queue) } } label: {
                        Label("Desfazer", systemImage: "arrow.uturn.backward")
                            .font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("organizar.desfazer")
                }
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 6)
            if let id = queue.current {
                sorting(id)
            } else {
                finished
            }
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .onAppear { if queue.total == 0 { queue = PhotoSortingQueue(photos: model.snapshot.userPhotos) } }
        .confirmationDialog(Text("Outra área"), isPresented: $choosingOther, titleVisibility: .visible) {
            ForEach(LifeArea.allCases, id: \.self) { area in
                Button(model.language.pick(area.name)) { choose(area) }
            }
        }
    }

    // MARK: - Uma foto

    private func sorting(_ id: UUID) -> some View {
        let suggestions = model.sortingSuggestions(for: id)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text("Organizar fotos").font(Typo.serif(28)).foregroundStyle(Palette.ink)
                Spacer()
                Text("\(queue.number) de \(queue.total)")
                    .font(Typo.sans(13, .medium)).foregroundStyle(Palette.muted).monospacedDigit()
                    .accessibilityIdentifier("organizar.contagem")
            }
            Text("Escolha a área desta foto.").font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                .padding(.top, 2)
            GeometryReader { geo in
                PhotoTile(photoID: PhotoSource.userPhotoID(id), size: geo.size)
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    .offset(x: drag)
                    .rotationEffect(.degrees(Double(drag / 40)))
                    .opacity(1 - min(abs(drag) / 600, 0.4))
                    .gesture(
                        DragGesture(minimumDistance: 20)
                            .onChanged { value in drag = value.translation.width }
                            .onEnded { value in
                                if abs(value.translation.width) > geo.size.width * 0.3 {
                                    skip()
                                } else {
                                    withAnimation(.spring(duration: 0.3)) { drag = 0 }
                                }
                            }
                    )
                    .accessibilityLabel(Text("Escolha a área desta foto."))
                    .accessibilityAction(named: Text("Pular")) { skip() }
            }
            .id(id)
            .padding(.top, 14)
            Text("Passe para o lado para pular.").font(Typo.sans(12)).foregroundStyle(Palette.muted)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
            VStack(spacing: 8) {
                ForEach(suggestions, id: \.self) { area in
                    Button { choose(area) } label: {
                        HStack(spacing: 10) {
                            Circle().fill(Palette.area(area)).frame(width: 12, height: 12)
                            Text(verbatim: model.areaName(area))
                                .font(Typo.sans(15.5, .semibold)).foregroundStyle(Palette.ink)
                                .lineLimit(1).minimumScaleFactor(0.8)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 16)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Palette.area(area).opacity(0.16),
                                    in: RoundedRectangle(cornerRadius: Metrics.buttonRadius, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: Metrics.buttonRadius, style: .continuous)
                            .stroke(Palette.area(area), lineWidth: 1.2))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                }
                HStack(spacing: 8) {
                    Button { choosingOther = true } label: {
                        Text("Outra área").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .card(14)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityIdentifier("organizar.outra")
                    Button { skip() } label: {
                        Text("Pular").font(Typo.sans(14, .semibold)).foregroundStyle(Palette.muted)
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .card(14)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityIdentifier("organizar.pular")
                }
            }
            .padding(.top, 12)
            Text("O app aprende com as suas escolhas, só neste iPhone.")
                .font(Typo.sans(11.5)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.top, 10)
                .padding(.bottom, Metrics.bottomExtra)
        }
    }

    // MARK: - Fim

    private var finished: some View {
        let left = model.photosWithoutArea
        return VStack(alignment: .leading, spacing: 10) {
            Spacer(minLength: 0)
            Image(systemName: left == 0 ? "checkmark.circle" : "square.stack.3d.up")
                .font(.system(size: 34, weight: .light)).foregroundStyle(Palette.accent)
            if left == 0 {
                Text("Fotos organizadas").font(Typo.serif(28)).foregroundStyle(Palette.ink)
                Text("Todas as fotos têm uma área.").font(Typo.sans(15)).foregroundStyle(Palette.muted)
            } else {
                Text("Fila terminada").font(Typo.serif(28)).foregroundStyle(Palette.ink)
                Text("\(left) ficaram sem área. Você pode voltar quando quiser.")
                    .font(Typo.sans(15)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            VStack(spacing: 8) {
                WideButton(title: "Concluir") { dismiss() }
                    .accessibilityIdentifier("organizar.concluir")
                WideButton(title: "Ver murais", style: .outline) {
                    model.requestedTab = .boards
                    dismiss()
                }
            }
            .padding(.bottom, Metrics.bottomExtra)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Ações

    private func choose(_ area: LifeArea) {
        withAnimation(.easeOut(duration: 0.2)) {
            model.choose(area, in: &queue)
            drag = 0
        }
    }

    private func skip() {
        withAnimation(.easeOut(duration: 0.2)) {
            queue.skip()
            drag = 0
        }
    }
}
