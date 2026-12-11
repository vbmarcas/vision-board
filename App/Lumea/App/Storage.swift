import Foundation
import SwiftData
import LumeaCore

/// O pacote salvo do app (AppSnapshot em JSON), guardado no aparelho pelo SwiftData.
/// A sincronização pelo iCloud fica desligada até a rodada 4 (precisa de assinatura do app).
@Model
final class StoredSnapshot {
    var payload: Data = Data()
    var updatedAt: Date = Date()

    init(payload: Data, updatedAt: Date = Date()) {
        self.payload = payload
        self.updatedAt = updatedAt
    }
}

/// Chave da sincronização pelo iCloud: desligada nesta rodada.
enum CloudSync {
    static let isAvailable = false
}

@MainActor
final class SnapshotStore {
    let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    /// `inMemory` para o modo de demonstração (fotos das telas): nada fica gravado.
    init(inMemory: Bool) throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: inMemory,
                                        cloudKitDatabase: CloudSync.isAvailable ? .automatic : .none)
        container = try ModelContainer(for: StoredSnapshot.self, configurations: config)
    }

    /// O mais recente que dá para ler. Um pacote ilegível não é apagado: fica guardado e o app segue com o próximo.
    func load() -> SnapshotLoad {
        let descriptor = FetchDescriptor<StoredSnapshot>(sortBy: [SortDescriptor(\.updatedAt, order: .reverse)])
        let records = (try? context.fetch(descriptor)) ?? []
        var sawUnreadable = false
        for record in records {
            switch AppSnapshot.decode(record.payload) {
            case .loaded(let snapshot): return .loaded(snapshot)
            case .newerVersion: return .newerVersion
            case .unreadable: sawUnreadable = true
            case .empty: continue
            }
        }
        return sawUnreadable ? .unreadable : .empty
    }

    func save(_ snapshot: AppSnapshot) {
        let descriptor = FetchDescriptor<StoredSnapshot>(sortBy: [SortDescriptor(\.updatedAt, order: .reverse)])
        let records = (try? context.fetch(descriptor)) ?? []
        let data = snapshot.encoded()
        // Atualiza o último que dá para ler; nunca sobrescreve um ilegível.
        if let readable = records.first(where: { if case .loaded = AppSnapshot.decode($0.payload) { return true } else { return false } }) {
            readable.payload = data
            readable.updatedAt = Date()
        } else {
            context.insert(StoredSnapshot(payload: data))
        }
        try? context.save()
    }
}
