import SwiftUI
import PhotosUI
import LumeaCore

/// Fotos da própria pessoa nos murais (rodada 5a, item 35; decisão 44). A importação de um álbum inteiro e o
/// passo a passo visual (rodada 6) ficam em AlbumImport.swift e PhotoSteps.swift.
///
/// - O seletor é o do próprio iPhone (`PhotosPicker`): a pessoa escolhe e o app recebe só essas fotos.
///   Não pede a permissão da galeria (a que já existe continua só para o álbum dos murais).
/// - O app guarda uma cópia de até 1600 px, sem metadados (UserPhotoFiles), e o iPhone sugere a área
///   pelo reconhecimento de imagem do aparelho (PhotoClassifier). Nada sai do iPhone.

// MARK: - Escolher fotos

/// "Adicionar suas fotos": o seletor do iPhone e, depois, a tela de conferência.
struct AddPhotosFlow: ViewModifier {
    @Binding var isPresented: Bool
    @Environment(AppModel.self) private var model
    @State private var picked: [PhotosPickerItem] = []
    @State private var batch: PhotoDraftBatch?
    /// As fotos entrando, uma por vez (o seletor não tem limite desde a 8b).
    @State private var importing: (done: Int, total: Int)?
    /// Todas as fotos escolhidas já estavam no app.
    @State private var allRepeated = false

    func body(content: Content) -> some View {
        content
            .photosPicker(isPresented: $isPresented, selection: $picked, matching: .images,
                          preferredItemEncoding: .compatible)
            .onChange(of: picked) { _, items in
                guard !items.isEmpty else { return }
                picked = []
                importing = (0, items.count)
                let known = Set(model.snapshot.userPhotos.compactMap(\.sourceHash))
                let examples = model.learnedExamples
                Task {
                    let result = await Self.prepare(items, known: known, examples: examples) { done, total in
                        importing = (done, total)
                    }
                    importing = nil
                    if !result.drafts.isEmpty {
                        batch = PhotoDraftBatch(drafts: result.drafts, repeated: result.repeated)
                    } else if result.repeated > 0 {
                        allRepeated = true
                    }
                }
            }
            .overlay {
                if let importing {
                    let done = importing.done, total = importing.total
                    VStack(spacing: 12) {
                        ProgressView(value: Double(done), total: Double(max(total, 1))).tint(Palette.accent)
                        Text("Trazendo as fotos… \(done) de \(total)")
                            .font(Typo.sans(13.5, .medium)).foregroundStyle(Palette.ink).monospacedDigit()
                    }
                    .frame(width: 220)
                    .padding(24)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .accessibilityElement(children: .combine)
                }
            }
            .fullScreenCover(item: $batch) { batch in
                PhotoReviewView(drafts: batch.drafts, repeated: batch.repeated).environment(model)
            }
            .alert(Text("Esta foto já está nos seus murais."), isPresented: $allRepeated) {
                Button("Entendi", role: .cancel) {} // botoes.py: o botão de cancelar fecha o aviso
            }
    }

    /// Cópia sem metadados e sugestão de área, uma foto por vez, fora da tela principal.
    /// A mesma foto escolhida de novo (mesmo arquivo) não entra outra vez.
    /// Rodada 7a, item 54: a área vem do motor em camadas (texto, o que ela já ensinou, SigLIP, Vision).
    /// `progress` recebe (feitas, total) a cada foto, como no álbum (`AlbumImporter.importNew`).
    @MainActor
    static func prepare(_ items: [PhotosPickerItem], known: Set<String>, examples: [LearnedExample] = [],
                        progress: @escaping (Int, Int) -> Void = { _, _ in }) async
        -> (drafts: [PhotoDraft], repeated: Int)
    {
        var drafts: [PhotoDraft] = []
        var seen = known
        var repeated = 0
        for (index, item) in items.enumerated() {
            defer { progress(index + 1, items.count) }
            guard let data = try? await item.loadTransferable(type: Data.self) else { continue }
            let hash = UserPhotoFiles.contentHash(data)
            guard seen.insert(hash).inserted else { repeated += 1; continue }
            let id = UUID()
            let read = await Task.detached(priority: .userInitiated) { () -> (PhotoClassification, PhotoVector?)? in
                guard let image = UserPhotoFiles.save(data, id: id) else { return nil }
                let reading = PhotoClassifier.read(image)
                return (PhotoClassifier.classify(reading, examples: examples, photoID: id), reading.vector)
            }.value
            guard let read else { continue } // a imagem não abriu
            drafts.append(PhotoDraft(id: id, photoID: PhotoSource.userPhotoID(id), area: read.0.area, sourceHash: hash,
                                     classification: read.0, vector: read.1))
        }
        return (drafts, repeated)
    }
}

extension View {
    func addPhotosFlow(isPresented: Binding<Bool>) -> some View { modifier(AddPhotosFlow(isPresented: isPresented)) }
}

// MARK: - Nos seus murais (item 71)

/// "Nos seus murais": só as fotos dela ou as dela e as do Lumea. Aparece quando ela escolhe fotos (tela 9b do
/// onboarding, "Importar um álbum" e "Adicionar do iPhone"); continua editável em Suas fotos.
struct BoardPhotosQuestion: View {
    @Binding var choice: BoardPhotoChoice
    let ownPhotos: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Nos seus murais").capsLabel(11, color: Palette.muted, tracking: 0.12)
                .padding(.top, 12)
                .padding(.bottom, 4)
            row(.onlyMine, last: false) { Text("Só as minhas fotos") }
            row(.mixed, last: true) { Text("As minhas e as do \(AppIdentity.name)") }
            if ownPhotos < BoardPhotoChoice.enoughForOnlyMine {
                Text("Com poucas fotos, os murais ficam com menos quadros.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
            Color.clear.frame(height: 10)
        }
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func row(_ option: BoardPhotoChoice, last: Bool, @ViewBuilder title: () -> Text) -> some View {
        Button { choice = option } label: {
            HStack(spacing: 12) {
                title().font(Typo.sans(15)).foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                Image(systemName: choice == option ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(choice == option ? Palette.accent : Palette.handle)
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) { if !last { Rectangle().fill(Palette.line).frame(height: 1) } }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(choice == option ? .isSelected : [])
        .accessibilityIdentifier("murais.origem." + option.rawValue)
    }
}

// MARK: - Conferência

/// Depois da escolha: as fotos em grade, cada uma com a área sugerida; um toque troca a área.
/// Rodada 6: "Sem área" vem primeiro, e "Selecionar" muda a área de várias fotos de uma vez (uma área por foto).
struct PhotoReviewView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var drafts: [PhotoDraft]
    /// Quantas das escolhidas já estavam no app (aviso de uma linha).
    private let repeated: Int
    /// O álbum importado: "Usar nos murais" deixa ele ligado.
    private let album: DeviceAlbum?
    /// Fotos que passaram do teto de 300 por álbum.
    private let overCap: Int
    @State private var choosing: PhotoDraft.ID?
    @State private var selecting: Bool
    @State private var selected: Set<UUID>
    @State private var changingBatch = false
    @State private var showGuide = false
    @State private var saved = false
    /// Item 71: "Nos seus murais", já marcada pelo número de fotos dela (gravada ao tocar em "Usar nos murais").
    @State private var boardChoice: BoardPhotoChoice?

    init(drafts: [PhotoDraft], repeated: Int = 0, album: DeviceAlbum? = nil, overCap: Int = 0,
         selecting: Bool = false, selected: Set<UUID> = []) {
        _drafts = State(initialValue: drafts.noAreaFirst)
        self.repeated = repeated
        self.album = album
        self.overCap = overCap
        _selecting = State(initialValue: selecting)
        _selected = State(initialValue: selected)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                if drafts.count > 1 {
                    Button {
                        selecting.toggle()
                        selected = []
                    } label: {
                        Group {
                            if selecting { Text("Cancelar") } else { Text("Selecionar") }
                        }
                        .font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minWidth: 44, minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("fotos.selecionar")
                }
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { discard() }
            }
            .padding(.top, 6)
            Text("Suas fotos").font(Typo.serif(30)).foregroundStyle(Palette.ink)
            // Linha curta (R11): o iPhone sugeriu a área de cada foto, no aparelho.
            Text("Conferimos onde cada foto combina. Mude se preferir.")
                .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            if drafts.contains(where: { $0.area == nil }) {
                // Rodada 6b, item 47: as sem área vêm primeiro; uma linha diz o que fazer com elas.
                Text("Sem área ainda. Toque para escolher a área.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            if repeated > 0 {
                Text("Esta foto já está nos seus murais.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .padding(.top, 2)
            }
            if overCap > 0 {
                Text("O limite é de 300 fotos por álbum. As mais antigas ficaram de fora.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
            ScrollView(showsIndicators: false) {
                PhotoGrid(photos: drafts, selected: selecting ? selected : nil) { photo in
                    if selecting {
                        if selected.contains(photo.id) { selected.remove(photo.id) } else { selected.insert(photo.id) }
                    } else {
                        choosing = photo.id
                    }
                }
                .padding(.top, 16)
                .padding(.bottom, 12)
                if !selecting {
                    // Item 71 (decisão 51): a pergunta vem na hora de escolher as fotos.
                    BoardPhotosQuestion(choice: Binding(get: { boardChoice ?? suggestedChoice },
                                                        set: { boardChoice = $0 }),
                                        ownPhotos: ownPhotos)
                        .padding(.bottom, 12)
                }
            }
            VStack(spacing: 6) {
                if selecting {
                    WideButton(title: "Mudar área") { changingBatch = true }
                        .disabled(selected.isEmpty)
                        .opacity(selected.isEmpty ? 0.45 : 1)
                        .accessibilityIdentifier("fotos.mudar-area")
                    Text("\(selected.count) selecionadas").font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                        .frame(minHeight: 44)
                } else {
                    WideButton(title: "Usar nos murais") { use() }
                        .accessibilityIdentifier("fotos.usar")
                    TextLink(title: "Como escolher suas imagens") { showGuide = true }
                }
            }
            .padding(.bottom, Metrics.bottomExtra)
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .areaDialog(choosing: $choosing) { id, area in
            if let i = drafts.firstIndex(where: { $0.id == id }) {
                drafts[i].area = area
                drafts[i].changedByHand = true
            }
        }
        .confirmationDialog(Text("Mudar área"), isPresented: $changingBatch, titleVisibility: .visible) {
            ForEach(LifeArea.allCases, id: \.self) { area in
                Button(model.language.pick(area.name)) { changeSelected(to: area) }
            }
            Button("Sem área ainda") { changeSelected(to: nil) }
        }
        .sheet(isPresented: $showGuide) { PhotoStepsView().environment(model) }
    }

    private func changeSelected(to area: LifeArea?) {
        drafts = drafts.settingArea(area, for: selected).map { draft in
            var draft = draft
            if selected.contains(draft.id) { draft.changedByHand = true }
            return draft
        }
        selected = []
        selecting = false
    }

    /// As fotos dela com área, contando as desta vez.
    private var ownPhotos: Int {
        MyPhotosOnly.usable(model.snapshot.userPhotos).count + drafts.filter { $0.area != nil }.count
    }

    private var suggestedChoice: BoardPhotoChoice { .suggested(ownPhotos: ownPhotos) }

    private func use() {
        saved = true
        model.addUserPhotos(drafts)
        if let album { model.linkAlbum(album) }
        model.setBoardPhotos(boardChoice ?? suggestedChoice) // depois das fotos: só as dela precisa delas
        dismiss()
    }

    /// Fechou sem usar: as cópias saem do app (a galeria não muda).
    private func discard() {
        if !saved && !model.isDemo { drafts.forEach { UserPhotoFiles.delete($0.id) } }
        dismiss()
    }
}

/// A grade das fotos, cada uma com o rótulo da área.
struct PhotoGrid: View {
    @Environment(AppModel.self) private var model
    let photos: [PhotoDraft]
    /// Na seleção em lote, as fotos marcadas (`nil`: fora da seleção).
    var selected: Set<UUID>? = nil
    let onTap: (PhotoDraft) -> Void

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
            ForEach(photos) { photo in
                Button { onTap(photo) } label: {
                    VStack(alignment: .leading, spacing: 5) {
                        GeometryReader { geo in
                            PhotoTile(photoID: photo.photoID, size: geo.size)
                        }
                        .aspectRatio(1, contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(alignment: .topTrailing) {
                            if let selected {
                                Image(systemName: selected.contains(photo.id) ? "checkmark.circle.fill" : "circle")
                                    .font(.system(size: 22, weight: .regular))
                                    .foregroundStyle(selected.contains(photo.id) ? Palette.accent : Color.white)
                                    .background(Circle().fill(Color.black.opacity(selected.contains(photo.id) ? 0 : 0.15)))
                                    .padding(6)
                            }
                        }
                        areaLabel(photo.area)
                    }
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(Text(areaName(photo.area)))
            }
        }
    }

    /// A área embaixo da foto, na largura toda do quadro e em até 2 linhas: o nome cabe inteiro mesmo no
    /// iPhone SE ("Desenvolvimento pessoal"), sem letra menor (rodada 5b, item 39).
    private func areaLabel(_ area: LifeArea?) -> some View {
        // 10,5 pt, o mesmo tamanho do rótulo antigo; "Desenvolvimento" (a palavra mais longa) tem ~95 pt e o
        // quadro do SE tem ~105 pt.
        Text(areaName(area))
            .font(Typo.sans(10.5, .semibold, relativeTo: .caption))
            .foregroundStyle(area == nil ? Palette.muted : Palette.ink)
            .lineLimit(2)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 2)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func areaName(_ area: LifeArea?) -> String {
        area.map { model.language.pick($0.name) } ?? String(localized: "Sem área ainda")
    }
}

extension View {
    /// A lista das áreas e "Sem área" para uma foto; `extra` acrescenta ações (ex.: tirar do app).
    func areaDialog(choosing: Binding<UUID?>, removable: Bool = false, onRemove: @escaping (UUID) -> Void = { _ in },
                    onPick: @escaping (UUID, LifeArea?) -> Void) -> some View {
        modifier(AreaDialog(choosing: choosing, removable: removable, onRemove: onRemove, onPick: onPick))
    }
}

private struct AreaDialog: ViewModifier {
    @Environment(AppModel.self) private var model
    @Binding var choosing: UUID?
    let removable: Bool
    let onRemove: (UUID) -> Void
    let onPick: (UUID, LifeArea?) -> Void

    func body(content: Content) -> some View {
        content.confirmationDialog(Text("Área da foto"), isPresented: Binding(get: { choosing != nil },
                                                                             set: { if !$0 { choosing = nil } }),
                                   titleVisibility: .visible, presenting: choosing) { id in
            ForEach(LifeArea.allCases, id: \.self) { area in
                Button(model.language.pick(area.name)) { onPick(id, area) }
            }
            Button("Sem área ainda") { onPick(id, nil) }
            if removable {
                Button("Tirar do app", role: .destructive) { onRemove(id) }
            }
        } message: { id in
            // Rodada 6b, item 47: a foto sem área não entra nos murais; a linha diz o que fazer.
            if model.snapshot.userPhotos.first(where: { $0.id == id })?.area == nil && !model.isDemo {
                Text("Escolha a área para ela entrar nos murais.")
            } else if removable {
                Text("A foto continua na galeria do iPhone.")
            }
        }
    }
}

// MARK: - Suas fotos (Você)

/// Em Você, "Suas fotos": ver as fotos, trocar a área, tirar do app, importar um álbum e escolher mais.
struct UserPhotosView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var choosing: UUID?
    @State private var picking = false
    @State private var importing = false
    @State private var showGuide = false
    @State private var confirmingUnlink = false
    /// "Só as minhas fotos" tocada sem nenhuma foto importada: o aviso com "Importar um álbum".
    @State private var noPhotosYet = false
    /// Rodada 7a, item 55: o filtro da grade, a seleção em lote e "Organizar fotos".
    @State private var photoFilter: UserPhotoFilter = .all
    @State private var selecting = false
    @State private var selected: Set<UUID> = []
    @State private var changingBatch = false
    @State private var organizing = false

    private var allPhotos: [PhotoDraft] {
        if model.isDemo { return model.demoUserPhotos }
        return model.snapshot.userPhotos.map { PhotoDraft(id: $0.id, photoID: $0.photoID, area: $0.area, assetID: $0.assetID) }
    }

    /// As fotos do filtro (a 2ª área também conta).
    private var photos: [PhotoDraft] {
        guard photoFilter != .all else { return allPhotos }
        if model.isDemo {
            return allPhotos.filter { draft in
                switch photoFilter {
                case .all: true
                case .area(let area): draft.area == area
                case .withoutArea: draft.area == nil
                }
            }
        }
        let ids = Set(model.snapshot.userPhotos.filter { photoFilter.matches($0) }.map(\.id))
        return allPhotos.filter { ids.contains($0.id) }
    }

    private var filters: [UserPhotoFilter] { UserPhotoFilter.available(model.snapshot.userPhotos) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                if allPhotos.count > 1 {
                    Button {
                        selecting.toggle()
                        selected = []
                    } label: {
                        Group {
                            if selecting { Text("Cancelar") } else { Text("Selecionar") }
                        }
                        .font(Typo.sans(14, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minWidth: 44, minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("suas-fotos.selecionar")
                }
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 6)
            Text("Suas fotos").font(Typo.serif(30)).foregroundStyle(Palette.ink)
            if let linked = model.shownLinkedAlbum { linkedRow(linked).padding(.top, 12) }
            ScrollView(showsIndicators: false) {
                sortingSection
                organizeNotice
                boardPhotosSection.padding(.top, 12)
                if allPhotos.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Suas fotos ainda não chegaram").font(Typo.sans(16, .semibold)).foregroundStyle(Palette.ink)
                        Text("Adicione fotos suas, da família e de viagens. Elas aparecem primeiro nos seus murais.")
                            .font(Typo.sans(14)).foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 12)
                } else {
                    if filters.count > 1 { filterRow.padding(.top, 16) }
                    PhotoGrid(photos: photos, selected: selecting ? selected : nil) { photo in
                        if selecting {
                            if selected.contains(photo.id) { selected.remove(photo.id) } else { selected.insert(photo.id) }
                        } else {
                            choosing = photo.id
                        }
                    }
                    .padding(.top, 12)
                    .padding(.bottom, 12)
                }
            }
            VStack(spacing: 8) {
                if selecting {
                    WideButton(title: "Mudar área") { changingBatch = true }
                        .disabled(selected.isEmpty)
                        .opacity(selected.isEmpty ? 0.45 : 1)
                        .accessibilityIdentifier("suas-fotos.mudar-area")
                    Text("\(selected.count) selecionadas").font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                        .frame(minHeight: 44)
                } else {
                    WideButton(title: "Importar um álbum", icon: "rectangle.stack.badge.plus") { importing = true }
                        .accessibilityIdentifier("fotos.importar")
                    WideButton(title: "Adicionar suas fotos", icon: "plus", style: .outline) { picking = true }
                    TextLink(title: "Como escolher suas imagens") { showGuide = true }
                }
            }
            .padding(.bottom, Metrics.bottomExtra)
        }
        .padding(.horizontal, Metrics.screenPadding)
        .background(Palette.background.ignoresSafeArea())
        .areaDialog(choosing: $choosing, removable: true, onRemove: { model.removeUserPhoto($0) }) { id, area in
            model.setArea(area, ofUserPhoto: id)
        }
        .confirmationDialog(Text("Mudar área"), isPresented: $changingBatch, titleVisibility: .visible) {
            ForEach(LifeArea.allCases, id: \.self) { area in
                Button(model.language.pick(area.name)) { changeSelected(to: area) }
            }
            Button("Sem área ainda") { changeSelected(to: nil) }
        }
        .fullScreenCover(isPresented: $organizing) { OrganizePhotosView().environment(model) }
        .onChange(of: filters) { _, list in if !list.contains(photoFilter) { photoFilter = .all } }
        .addPhotosFlow(isPresented: $picking)
        .albumImportFlow(isPresented: $importing)
        .sheet(isPresented: $showGuide) { PhotoStepsView(onImport: { importing = true }).environment(model) }
        .confirmationDialog(Text("Desligar"), isPresented: $confirmingUnlink, titleVisibility: .hidden) {
            Button("Desligar", role: .destructive) { model.unlinkAlbum() }
        } message: {
            Text("As fotos já importadas continuam no app. Tire cada uma em Suas fotos.")
        }
    }

    // MARK: Organizar por área (rodada 6b, item 47)

    /// O progresso da Vision, o resultado e o aviso das fotos sem área (seção 4 do AJUSTES_FOTOS_E_MURAIS.md).
    @ViewBuilder private var sortingSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            switch model.photoSorting {
            case .running(let done, let total):
                ProgressView(value: Double(done), total: Double(max(total, 1))).tint(Palette.accent)
                Text("Organizando as fotos por área… \(done) de \(total)")
                    .font(Typo.sans(14, .medium)).foregroundStyle(Palette.ink).monospacedDigit()
                Text("Pode sair desta tela. Continuamos em segundo plano.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            case .finished(let sorted, let left):
                if left == 0 {
                    Text("\(sorted) fotos organizadas por área.").font(Typo.sans(14, .medium)).foregroundStyle(Palette.ink)
                } else {
                    Text("\(sorted) organizadas. \(left) ficaram sem área.")
                        .font(Typo.sans(14, .medium)).foregroundStyle(Palette.ink)
                }
            case .failed:
                Text("Não foi possível organizar as fotos agora. Elas continuam salvas. Tente de novo ao abrir o app.")
                    .font(Typo.sans(13.5)).foregroundStyle(Palette.ink)
                Button { Task { await model.retryPhotoSorting() } } label: {
                    Text("Organizar de novo").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            case nil:
                EmptyView()
            }
            if model.photoSorting != .failed, !isRunning, model.photosWithoutArea > 0 {
                Text("\(model.photosWithoutArea) fotos sem área não entram nos murais. Toque em uma para escolher.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 12)
        .accessibilityElement(children: .combine)
    }

    private var isRunning: Bool {
        if case .running = model.photoSorting { return true }
        return false
    }

    // MARK: Organizar fotos e filtros (rodada 7a, item 55; seção 8.4 do AJUSTES_FOTOS_E_MURAIS.md)

    /// "{N} fotos sem área" com "Organizar agora" (só depois que o motor terminou).
    @ViewBuilder private var organizeNotice: some View {
        let count = model.photosWithoutArea
        if count > 0, !isRunning, !model.isDemo {
            HStack(spacing: 12) {
                Image(systemName: "square.stack.3d.up").font(.system(size: 16, weight: .regular))
                    .foregroundStyle(Palette.accent).frame(width: 22)
                Group {
                    if count == 1 { Text("1 foto sem área") } else { Text("\(count) fotos sem área") }
                }
                .font(Typo.sans(14, .semibold)).foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                Button { organizing = true } label: {
                    Text("Organizar agora").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("suas-fotos.organizar")
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 4)
            .card()
            .padding(.top, 12)
        }
    }

    /// "Todas · {área} · Sem área".
    private var filterRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filters, id: \.self) { option in
                    let on = option == photoFilter
                    Button { withAnimation(.easeOut(duration: 0.15)) { photoFilter = option } } label: {
                        HStack(spacing: 6) {
                            if case .area(let area) = option {
                                Circle().fill(Palette.area(area)).frame(width: 8, height: 8)
                            }
                            filterTitle(option)
                                .font(Typo.sans(13, on ? .semibold : .regular))
                                .foregroundStyle(on ? Color.white : Palette.ink)
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 14)
                        .frame(minHeight: 36)
                        .background(on ? Palette.accent : Color.clear, in: Capsule())
                        .overlay(Capsule().stroke(on ? Palette.accent : Palette.line, lineWidth: 1))
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        }
    }

    private func filterTitle(_ option: UserPhotoFilter) -> Text {
        switch option {
        case .all: return Text("Todas")
        case .area(let area): return Text(verbatim: model.areaName(area))
        case .withoutArea: return Text("Sem área")
        }
    }

    private func changeSelected(to area: LifeArea?) {
        for id in selected { model.setArea(area, ofUserPhoto: id) }
        selected = []
        selecting = false
    }

    // MARK: Fotos dos murais (rodada 6b, item 44)

    private var choice: BoardPhotoChoice { model.boardPhotos }

    /// "Fotos dos murais": as do Lumea e as da pessoa (padrão) ou só as dela. Textos do Redator
    /// (docs/copy/AJUSTES_FOTOS_E_MURAIS.md).
    private var boardPhotosSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Fotos dos murais").capsLabel(11, color: Palette.muted, tracking: 0.12)
                .padding(.top, 14)
                .padding(.bottom, 4)
            choiceRow(.mixed, last: false) { Text("Fotos do \(AppIdentity.name) e as minhas") }
            choiceRow(.onlyMine, last: true) { Text("Só as minhas fotos") }
            Group {
                if choice == .onlyMine {
                    Text("Os murais usam apenas as fotos que você importou.")
                } else {
                    Text("Os murais misturam as fotos do app com as suas.")
                }
            }
            .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 8)
            // Item 71 (R21): a escolha fica editável aqui.
            Text("Vale para os murais novos. Os que já existem se refazem ao mudar.")
                .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            if choice == .onlyMine && MyPhotosOnly.fewPhotos(model.snapshot.userPhotos) {
                Text("Poucas fotos por enquanto. Com poucas fotos, os murais ficam com menos quadros.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 4)
            }
            if noPhotosYet {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Você ainda não importou fotos. Importe um álbum para usar só as suas.")
                        .font(Typo.sans(12.5)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Button { importing = true } label: {
                        Text("Importar um álbum").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent)
                            .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.top, 8)
            }
            if model.showsFaithChoice && !model.isDemo {
                Rectangle().fill(Palette.line).frame(height: 1).padding(.top, 12)
                // Rodada 7b, tela 2b: a escolha do onboarding, para mudar depois.
                Toggle(isOn: Binding(get: { model.faithImagesOn }, set: { model.setFaithImages($0) })) {
                    Text("Incluir imagens de fé").font(Typo.sans(15)).foregroundStyle(Palette.ink)
                }
                .tint(Palette.accent)
                .frame(minHeight: 48)
                .accessibilityIdentifier("fotos.fe")
            }
            Color.clear.frame(height: 12)
        }
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    private func choiceRow(_ option: BoardPhotoChoice, last: Bool, @ViewBuilder title: () -> Text) -> some View {
        Button { pick(option) } label: {
            HStack(spacing: 12) {
                title().font(Typo.sans(15)).foregroundStyle(Palette.ink)
                Spacer(minLength: 0)
                Image(systemName: choice == option ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(choice == option ? Palette.accent : Palette.handle)
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
            .overlay(alignment: .bottom) { if !last { Rectangle().fill(Palette.line).frame(height: 1) } }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(choice == option ? .isSelected : [])
        .accessibilityIdentifier("fotos.origem." + option.rawValue)
    }

    private func pick(_ option: BoardPhotoChoice) {
        // Sem foto importada, "Só as minhas fotos" não liga: fica o aviso com o botão.
        noPhotosYet = option == .onlyMine && !MyPhotosOnly.canTurnOn(model.snapshot.userPhotos)
        guard !noPhotosYet else { return }
        withAnimation(.easeOut(duration: 0.2)) { model.setBoardPhotos(option) }
    }

    /// "Álbum ligado: Vision Board · 42 fotos", com "Desligar" (R19).
    private func linkedRow(_ linked: LinkedAlbum) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "link").font(.system(size: 16, weight: .regular)).foregroundStyle(Palette.accent)
                .frame(width: 22).padding(.top, 2)
            VStack(alignment: .leading, spacing: 3) {
                Text("Álbum ligado: \(linked.title) · \(linked.photoCount) fotos")
                    .font(Typo.sans(14, .semibold)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Fotos novas no álbum entram sozinhas quando você abre o app.")
                    .font(Typo.sans(12.5)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Button { confirmingUnlink = true } label: {
                Text("Desligar").font(Typo.sans(13, .semibold)).foregroundStyle(Palette.accent)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("fotos.desligar")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .card()
    }
}

// MARK: - Créditos (item 34)

/// "Créditos das imagens": autor, fonte e link de cada foto do pacote, pelo manifest.
/// As pinturas mostram "Domínio público". Texto PROVISÓRIO até o Redator (R11).
struct ImageCreditsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var showLicenses = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 6)
            Text("Créditos das imagens").font(Typo.serif(28)).foregroundStyle(Palette.ink)
            Text("Fotos de quem as fez, com a licença de cada uma.")
                .font(Typo.sans(13.5)).foregroundStyle(Palette.muted)
                .padding(.top, 4)
            // Rodada 7a, item 57b: a linha "Licenças", com os textos completos.
            Button { showLicenses = true } label: {
                HStack {
                    Text("Licenças").font(Typo.sans(15, .medium)).foregroundStyle(Palette.ink)
                    Spacer()
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .light)).foregroundStyle(Palette.handle)
                }
                .padding(.horizontal, 16)
                .frame(minHeight: 50)
                .contentShape(Rectangle())
                .card()
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
            .accessibilityIdentifier("creditos.licencas")
            // Por área, lidos do manifest (rodada 5b): nenhuma lista escrita à mão.
            ScrollView(showsIndicators: false) {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(PhotoLibrary.pack.creditSections) { section in
                        Text(verbatim: model.language.pick(section.area.name))
                            .capsLabel(11.5, color: Palette.muted, tracking: 0.12)
                            .padding(.horizontal, 4)
                            .padding(.top, 18)
                            .padding(.bottom, 8)
                        VStack(spacing: 0) {
                            ForEach(section.items) { item in row(item, last: item.id == section.items.last?.id) }
                        }
                        .padding(.horizontal, 16)
                        .card()
                    }
                }
                .padding(.bottom, 24)
            }
        }
        .padding(.horizontal, 18)
        .background(Palette.background.ignoresSafeArea())
        .fullScreenCover(isPresented: $showLicenses) { LicensesView() }
    }

    private func row(_ item: ImagePackItem, last: Bool) -> some View {
        let source = item.fonte ?? ""
        // As pinturas: "Domínio público"; as fotos dos bancos: a licença de cada banco.
        let license: String = item.isPublicDomain ? String(localized: "Domínio público")
            : source == "Pexels" ? String(localized: "Licença do Pexels")
            : source == "Unsplash" ? String(localized: "Licença do Unsplash")
            : source == "Pixabay" ? String(localized: "Licença do Pixabay") : ""
        let line = [source, license].filter { !$0.isEmpty }.joined(separator: " · ")
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: item.autor ?? source).font(Typo.sans(14, .medium)).foregroundStyle(Palette.ink)
                    .lineLimit(2)
                Text(verbatim: line).font(Typo.sans(12)).foregroundStyle(Palette.muted)
            }
            Spacer(minLength: 0)
            if let page = item.pagina.flatMap(URL.init(string:)) {
                Link(destination: page) {
                    Image(systemName: "arrow.up.right").font(.system(size: 13, weight: .regular))
                        .foregroundStyle(Palette.accent)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(Text("Abrir a página da imagem"))
            }
        }
        .frame(minHeight: 52)
        .overlay(alignment: .bottom) { if !last { Rectangle().fill(Palette.line).frame(height: 1) } }
    }
}

// MARK: - Licenças (rodada 7a, item 57b)

/// "Licenças": uma tela que rola com as licenças do que vem dentro do app.
/// - O SigLIP 2 (Google), que separa as fotos por área, com licença Apache 2.0: a linha da seção 8.7 do
///   AJUSTES_FOTOS_E_MURAIS.md, o NOTICE se vier com o modelo e o texto completo da licença
///   (Resources/Licencas/Apache-2.0.txt). Só aparece quando o modelo está no app (sem ele, o app não usa o SigLIP).
/// - As fotos do pacote: a licença de cada banco, com o link, e "Domínio público" das pinturas.
struct LicensesView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Spacer()
                GlassCircleButton(systemImage: "xmark", label: "Fechar", plain: true) { dismiss() }
            }
            .padding(.top, 6)
            Text("Licenças").font(Typo.serif(28)).foregroundStyle(Palette.ink)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    if SigLIPModel.isAvailable {
                        Text(verbatim: "SigLIP 2 · Google").capsLabel(11.5, color: Palette.muted, tracking: 0.12)
                            .padding(.top, 18).padding(.bottom, 8)
                        VStack(alignment: .leading, spacing: 12) {
                            Text("A separação das fotos por área usa o modelo SigLIP 2, do Google, com licença Apache 2.0. Ele roda no seu iPhone.")
                                .font(Typo.sans(14)).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            if let notice = Self.text("SigLIP-NOTICE") {
                                Text(verbatim: notice).font(.system(size: 11, design: .monospaced)).foregroundStyle(Palette.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            if let license = Self.text("Apache-2.0") {
                                Text(verbatim: license).font(.system(size: 10.5, design: .monospaced)).foregroundStyle(Palette.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .textSelection(.enabled)
                            }
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .card()
                    }
                    Text("Créditos das imagens").capsLabel(11.5, color: Palette.muted, tracking: 0.12)
                        .padding(.top, 18).padding(.bottom, 8)
                    VStack(spacing: 0) {
                        ForEach(Array(Self.sources.enumerated()), id: \.offset) { index, source in
                            licenseRow(source, last: index == Self.sources.count - 1 && !Self.hasPaintings)
                        }
                        if Self.hasPaintings {
                            HStack {
                                Text("Domínio público").font(Typo.sans(14, .medium)).foregroundStyle(Palette.ink)
                                Spacer(minLength: 0)
                            }
                            .frame(minHeight: 52)
                        }
                    }
                    .padding(.horizontal, 16)
                    .card()
                }
                .padding(.bottom, 24)
            }
        }
        .padding(.horizontal, 18)
        .background(Palette.background.ignoresSafeArea())
    }

    private func licenseRow(_ source: String, last: Bool) -> some View {
        HStack(spacing: 12) {
            Group {
                if source == "Pexels" {
                    Text("Licença do Pexels")
                } else if source == "Unsplash" {
                    Text("Licença do Unsplash")
                } else {
                    Text("Licença do Pixabay")
                }
            }
            .font(Typo.sans(14, .medium)).foregroundStyle(Palette.ink)
            Spacer(minLength: 0)
            if let page = Self.licensePages[source].flatMap(URL.init(string:)) {
                Link(destination: page) {
                    Image(systemName: "arrow.up.right").font(.system(size: 13, weight: .regular))
                        .foregroundStyle(Palette.accent)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(Text("Abrir a página da imagem"))
            }
        }
        .frame(minHeight: 52)
        .overlay(alignment: .bottom) { if !last { Rectangle().fill(Palette.line).frame(height: 1) } }
    }

    /// Os bancos de fotos do pacote (lidos do manifest).
    private static let sources: [String] = {
        let all = Set(PhotoLibrary.pack.creditSections.flatMap(\.items).compactMap(\.fonte))
        return ["Pexels", "Unsplash", "Pixabay"].filter { all.contains($0) }
    }()

    private static let hasPaintings = PhotoLibrary.pack.creditSections.flatMap(\.items).contains { $0.isPublicDomain }

    private static let licensePages = [
        "Pexels": "https://www.pexels.com/license/",
        "Unsplash": "https://unsplash.com/license",
        "Pixabay": "https://pixabay.com/service/license-summary/",
    ]

    /// Um texto de Resources/Licencas (o XcodeGen põe na raiz do pacote; a pasta fica de reserva).
    private static func text(_ name: String) -> String? {
        let url = Bundle.main.url(forResource: name, withExtension: "txt", subdirectory: "Licencas")
            ?? Bundle.main.url(forResource: name, withExtension: "txt")
        return url.flatMap { try? String(contentsOf: $0, encoding: .utf8) }
    }
}
