import Foundation
import SwiftData
import LumeaCore

/// O pacote salvo do app (AppSnapshot em JSON), guardado no aparelho pelo SwiftData.
/// O banco daqui é só deste iPhone. Quem leva uma cópia ao iCloud da pessoa, quando ela cria a conta, é o `AccountService`
/// (rodada 9): ele junta dois aparelhos sem perder nada, o que a sincronização automática do SwiftData não faria com um pacote só.
@Model
final class StoredSnapshot {
    var payload: Data = Data()
    var updatedAt: Date = Date()

    init(payload: Data, updatedAt: Date = Date()) {
        self.payload = payload
        self.updatedAt = updatedAt
    }
}

@MainActor
final class SnapshotStore {
    let container: ModelContainer
    private var context: ModelContext { container.mainContext }

    /// `inMemory` para o modo de demonstração (fotos das telas): nada fica gravado.
    init(inMemory: Bool) throws {
        // `.none` de propósito: com o direito de iCloud no app, o padrão (`.automatic`) sincronizaria o banco sozinho.
        let config = ModelConfiguration(isStoredInMemoryOnly: inMemory, cloudKitDatabase: .none)
        container = try ModelContainer(for: StoredSnapshot.self, configurations: config)
        if !inMemory { Self.protect(config.url) }
    }

    /// Proteção explícita do banco (auditor-1, achado 7): até o 1º desbloqueio depois de ligar o iPhone, a mesma
    /// padrão do iOS, agora escrita. Não a `.complete`: o app grava o mural no álbum e refaz os lembretes ao voltar
    /// para a tela, e a classe mais forte travaria a leitura com o iPhone bloqueado. Inclui os arquivos -wal e -shm.
    private static func protect(_ url: URL) {
        let attributes: [FileAttributeKey: Any] = [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication]
        for suffix in ["", "-wal", "-shm"] {
            let path = url.path + suffix
            if FileManager.default.fileExists(atPath: path) {
                try? FileManager.default.setAttributes(attributes, ofItemAtPath: path)
            }
        }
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

    /// `false`: não deu para gravar (sem espaço, por exemplo).
    @discardableResult
    func save(_ snapshot: AppSnapshot) -> Bool {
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
        do {
            try context.save()
            return true
        } catch {
            return false
        }
    }

    /// "Começar do zero (teste)": o único caminho que apaga, e só porque ela pediu. Saem todos os pacotes,
    /// inclusive os antigos e os ilegíveis.
    func eraseAll() {
        let records = (try? context.fetch(FetchDescriptor<StoredSnapshot>())) ?? []
        for record in records { context.delete(record) }
        try? context.save()
    }
}
