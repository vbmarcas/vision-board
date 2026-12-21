import Foundation

/// Rodada 7a, item 55: "Organizar fotos", uma por uma.
///
/// A fila tem as fotos "Sem área ainda", da mais antiga para a mais nova. Para cada foto: a área (as 3 mais
/// prováveis em botões grandes, ou "Outra área" com as 10), "Pular" (passar para o lado) e "Desfazer".
/// A escolha é dela: vale para sempre (`UserPhoto.chooseByHand`) e ensina o motor (item 54.3).
/// Os murais que já existem não mudam: a foto passa a valer na próxima geração.
public struct PhotoSortingQueue: Sendable, Equatable {
    /// O que cada passo fez, para o "Desfazer".
    public struct Step: Sendable, Equatable {
        public var photoID: UUID
        /// `nil`: pulou.
        public var chosen: LifeArea?
        /// A foto como estava antes da escolha.
        public var before: UserPhoto?
    }

    public private(set) var photoIDs: [UUID]
    public private(set) var position: Int = 0
    public private(set) var history: [Step] = []

    /// As fotos sem área, da mais antiga para a mais nova (empate: a ordem em que entraram).
    public init(photos: [UserPhoto]) {
        photoIDs = photos.enumerated()
            .filter { $0.element.area == nil }
            .sorted { a, b in a.element.addedOn != b.element.addedOn ? a.element.addedOn < b.element.addedOn : a.offset < b.offset }
            .map(\.element.id)
    }

    /// A foto da vez (`nil`: acabou).
    public var current: UUID? { position < photoIDs.count ? photoIDs[position] : nil }
    public var total: Int { photoIDs.count }
    /// "12 de 40": a posição de 1 em diante.
    public var number: Int { min(position + 1, total) }
    public var isFinished: Bool { position >= photoIDs.count }
    public var canUndo: Bool { !history.isEmpty }
    /// Quantas ela organizou (sem contar as puladas).
    public var sortedCount: Int { history.filter { $0.chosen != nil }.count }

    /// Ela escolheu a área da foto da vez.
    public mutating func choose(_ area: LifeArea, photos: inout [UserPhoto]) {
        guard let id = current else { return }
        guard let index = photos.firstIndex(where: { $0.id == id }) else {
            // A foto saiu do app enquanto isso: segue para a próxima.
            history.append(Step(photoID: id, chosen: nil, before: nil))
            position += 1
            return
        }
        history.append(Step(photoID: id, chosen: area, before: photos[index]))
        photos[index].chooseByHand(area)
        position += 1
    }

    /// "Pular": a foto continua sem área.
    public mutating func skip() {
        guard let id = current else { return }
        history.append(Step(photoID: id, chosen: nil, before: nil))
        position += 1
    }

    /// "Desfazer": volta um passo; a foto volta a ser como era.
    public mutating func undo(photos: inout [UserPhoto]) {
        guard let last = history.popLast() else { return }
        position = max(0, position - 1)
        if let before = last.before, let index = photos.firstIndex(where: { $0.id == last.photoID }) {
            photos[index] = before
        }
    }

    /// As 3 áreas dos botões grandes: as mais prováveis do motor; se faltar, as das metas dela; depois a ordem das 10.
    public static func suggestions(for photo: UserPhoto, goalAreas: [LifeArea]) -> [LifeArea] {
        var result: [LifeArea] = []
        for area in (photo.likelyAreas ?? []) + goalAreas + LifeArea.allCases where !result.contains(area) {
            result.append(area)
            if result.count == 3 { break }
        }
        return result
    }
}

/// Os filtros da grade de Suas fotos (item 55): todas, uma área ou "Sem área".
public enum UserPhotoFilter: Hashable, Sendable {
    case all
    case area(LifeArea)
    case withoutArea

    public func matches(_ photo: UserPhoto) -> Bool {
        switch self {
        case .all: true
        case .area(let area): photo.belongs(to: area)
        case .withoutArea: photo.area == nil
        }
    }

    /// As fichas que existem: "Todas", as áreas com foto (na ordem das 10) e "Sem área" se houver.
    public static func available(_ photos: [UserPhoto]) -> [UserPhotoFilter] {
        var result: [UserPhotoFilter] = [.all]
        for area in LifeArea.allCases where photos.contains(where: { $0.belongs(to: area) }) { result.append(.area(area)) }
        if photos.contains(where: { $0.area == nil }) { result.append(.withoutArea) }
        return result
    }
}
