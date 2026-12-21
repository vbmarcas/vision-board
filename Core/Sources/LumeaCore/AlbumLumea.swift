import Foundation

/// Item 70 (decisão 51): o álbum "Lumea" do app Fotos espelha os murais da troca do dia.
///
/// O iPhone tira a foto de fundo do álbum ("Fotos Aleatórias"); o app só mantém o álbum igual aos murais:
/// - mural novo entra; mural editado sai e entra de novo (a imagem mudou); mural excluído (ou fora da troca) sai;
/// - "sair" é tirar do álbum (`removeAssets`), nunca apagar do Fotos: assim o iOS não abre o aviso de apagar;
/// - as mudanças se juntam e vão de uma vez quando o app vai para o segundo plano.
/// Aqui fica só a regra (o que entra e o que sai), com teste. Quem mexe no Fotos é o app (`PhotoAlbum`).
public struct LockAlbumEntry: Codable, Sendable, Equatable {
    public var boardID: UUID
    /// O que muda a imagem do mural (`LockAlbumMirror.fingerprint`).
    public var fingerprint: String
    /// O `localIdentifier` da imagem no Fotos.
    public var assetID: String

    public init(boardID: UUID, fingerprint: String, assetID: String) {
        self.boardID = boardID
        self.fingerprint = fingerprint
        self.assetID = assetID
    }
}

public enum LockAlbumMirror {
    /// O que entra na imagem do mural: o formato, as fotos na ordem e a frase. Mudou um deles, a imagem é outra.
    public static func fingerprint(_ board: Board) -> String {
        ([board.layout.rawValue.description] + board.photos.map(\.id) + [board.affirmation ?? ""])
            .joined(separator: "|")
    }

    public struct Plan: Sendable, Equatable {
        /// Os murais a desenhar e pôr no álbum, na ordem da troca.
        public var toAdd: [Board]
        /// As imagens a tirar do álbum (sem apagar do Fotos).
        public var toRemove: [String]
        /// As que ficam como estão.
        public var kept: [LockAlbumEntry]

        public var isEmpty: Bool { toAdd.isEmpty && toRemove.isEmpty }
    }

    /// Os murais da troca do dia contra o que o álbum tem.
    /// `inAlbum`: as imagens que estão no álbum agora (as que não são de nenhum mural, como as do jeito antigo de
    /// "uma por dia", também saem). `nil`: não deu para ler o álbum; só os registros contam.
    public static func plan(boards: [Board], current: [LockAlbumEntry], inAlbum: [String]? = nil) -> Plan {
        var byBoard: [UUID: LockAlbumEntry] = [:]
        var duplicates: [String] = []
        for entry in current {
            if byBoard[entry.boardID] == nil { byBoard[entry.boardID] = entry } else { duplicates.append(entry.assetID) }
        }
        let present = inAlbum.map(Set.init)
        var kept: [LockAlbumEntry] = []
        var toAdd: [Board] = []
        var seen = Set<UUID>()
        for board in boards where seen.insert(board.id).inserted {
            if let entry = byBoard[board.id], entry.fingerprint == fingerprint(board),
               present?.contains(entry.assetID) ?? true {
                kept.append(entry)
            } else {
                toAdd.append(board)
            }
        }
        let keptIDs = Set(kept.map(\.assetID))
        var toRemove = current.map(\.assetID).filter { !keptIDs.contains($0) }
        for id in duplicates where !toRemove.contains(id) && !keptIDs.contains(id) { toRemove.append(id) }
        for id in inAlbum ?? [] where !keptIDs.contains(id) && !toRemove.contains(id) { toRemove.append(id) }
        // Só tira o que ainda está no álbum (o resto já saiu por fora).
        if let present { toRemove = toRemove.filter(present.contains) }
        return Plan(toAdd: toAdd, toRemove: toRemove, kept: kept)
    }
}
