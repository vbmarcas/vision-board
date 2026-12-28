import CloudKit
import Foundation
import LumeaCore

/// O lugar da conta no iCloud da própria pessoa (rodada 9, decisão 55): o banco **privado** do CloudKit. Só ela acessa; nós
/// não temos como ler. Não há servidor nosso, senha nem custo.
///
/// O que fica lá, numa zona só do app (`Lumea`), que se apaga inteira com "Apagar conta":
/// - 1 registro `Pacote` com as metas, os murais e as escolhas (o mesmo `AppSnapshot` do aparelho, num arquivo);
/// - 1 registro `Foto` por cópia das fotos dela (JPEG de até 1600 px, já sem localização nem outros dados).
/// Os arquivos (`CKAsset`) vão cifrados pelo próprio CloudKit.
///
/// Só se busca por nome de registro, nunca por consulta: nenhum índice precisa ser criado no painel do CloudKit.
/// Antes de mandar à loja, o esquema precisa ir do ambiente de desenvolvimento para o de produção (docs/loja/PASSO_A_PASSO.md).
actor CloudKitAccount: AccountCloud {
    private enum Field {
        static let account = "conta"
        static let data = "dados"
        static let photos = "fotos"
        static let savedAt = "gravadoEm"
        static let image = "imagem"
    }

    private static let packageType = "Pacote"
    private static let photoType = "Foto"
    private static let photoPrefix = "foto-"
    /// O CloudKit aceita até 400 registros por pedido.
    private static let deletesPerRequest = 200

    private let container: CKContainer
    private let zoneID = CKRecordZone.ID(zoneName: "Lumea", ownerName: CKCurrentUserDefaultName)
    /// O último registro lido ou gravado: o CloudKit só aceita a gravação por cima da versão que ele conhece.
    private var lastPackage: CKRecord?

    /// Só com o direito de iCloud no app (`AccountService.containerID`): sem ele, o CloudKit derruba o app.
    init(containerID: String) {
        container = CKContainer(identifier: containerID)
    }

    private var database: CKDatabase { container.privateCloudDatabase }
    private var packageID: CKRecord.ID { CKRecord.ID(recordName: "pacote", zoneID: zoneID) }

    private func photoRecordID(_ id: UUID) -> CKRecord.ID {
        CKRecord.ID(recordName: Self.photoPrefix + id.uuidString, zoneID: zoneID)
    }

    // MARK: - AccountCloud

    func load() async throws -> AccountPackage? {
        try await checkICloud()
        do {
            let record = try await database.record(for: packageID)
            lastPackage = record
            return try package(from: record)
        } catch let error as CKError where error.code == .unknownItem {
            lastPackage = nil
            return nil // a zona existe e ainda está vazia
        } catch {
            throw Self.translated(error)
        }
    }

    func create() async throws {
        try await translating { _ = try await database.save(CKRecordZone(zoneID: zoneID)) }
        lastPackage = nil
    }

    func store(_ data: Data, accountID: UUID, photos: Set<UUID>, replacing tag: String?) async throws -> String {
        let record: CKRecord
        if let tag, let last = lastPackage, last.recordChangeTag == tag {
            record = last
        } else if tag == nil {
            record = CKRecord(recordType: Self.packageType, recordID: packageID)
        } else {
            throw AccountSignal.changed
        }
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("conta-\(UUID().uuidString).json")
        try data.write(to: file, options: [.atomic, .completeFileProtectionUntilFirstUserAuthentication])
        defer { try? FileManager.default.removeItem(at: file) }
        record.setObject(accountID.uuidString as NSString, forKey: Field.account)
        record.setObject(CKAsset(fileURL: file), forKey: Field.data)
        // Sem foto, sem o campo: o CloudKit não sabe o tipo de uma lista vazia e recusaria a primeira gravação.
        record.setObject(photos.isEmpty ? nil : photos.map(\.uuidString).sorted() as NSArray, forKey: Field.photos)
        record.setObject(Date() as NSDate, forKey: Field.savedAt)
        // `save` só grava se ninguém mudou o registro desde a leitura (senão, `serverRecordChanged`).
        let saved = try await translating { try await database.save(record) }
        lastPackage = saved
        return saved.recordChangeTag ?? ""
    }

    func sendPhotos(_ ids: [UUID]) async throws -> Set<UUID> {
        let records = ids.compactMap { id -> CKRecord? in
            let file = UserPhotoFiles.url(id)
            guard FileManager.default.fileExists(atPath: file.path) else { return nil }
            let record = CKRecord(recordType: Self.photoType, recordID: photoRecordID(id))
            record.setObject(CKAsset(fileURL: file), forKey: Field.image)
            return record
        }
        guard !records.isEmpty else { return [] }
        // A cópia de uma foto nunca muda: gravar por cima da mesma não perde nada.
        let results = try await translating {
            try await database.modifyRecords(saving: records, deleting: [], savePolicy: .allKeys, atomically: false).saveResults
        }
        var sent: Set<UUID> = []
        var failure: Error?
        for (recordID, result) in results {
            switch result {
            case .success: if let id = photoID(of: recordID) { sent.insert(id) }
            case .failure(let error): failure = error
            }
        }
        if sent.isEmpty, let failure { throw Self.translated(failure) }
        return sent
    }

    func fetchPhotos(_ ids: [UUID]) async throws -> AccountPhotoFetch {
        let results = try await translating {
            try await database.records(for: ids.map { photoRecordID($0) }, desiredKeys: [Field.image])
        }
        var fetch = AccountPhotoFetch()
        var failure: Error?
        for (recordID, result) in results {
            guard let id = photoID(of: recordID) else { continue }
            switch result {
            case .success(let record):
                if let asset = record.object(forKey: Field.image) as? CKAsset, let source = asset.fileURL,
                   UserPhotoFiles.keepCopy(of: source, id: id) { fetch.came.insert(id) }
            case .failure(let error):
                // Só o "não existe" tira a foto da lista. Um erro de passagem não pode dar por perdida a única cópia dela.
                if (error as? CKError)?.code == .unknownItem { fetch.missing.insert(id) } else { failure = Self.translated(error) }
            }
        }
        if let signal = failure as? AccountSignal { throw signal }
        if fetch == AccountPhotoFetch(), let failure { throw failure }
        return fetch
    }

    func removePhotos(_ ids: [UUID]) async throws {
        var rest = ids.map { photoRecordID($0) }
        while !rest.isEmpty {
            let group = Array(rest.prefix(Self.deletesPerRequest))
            rest.removeFirst(group.count)
            let results = try await translating {
                try await database.modifyRecords(saving: [], deleting: group, atomically: false).deleteResults
            }
            // Só sai da lista o que saiu mesmo do iCloud dela; a que já não estava lá também vale.
            for case .failure(let error) in results.values where (error as? CKError)?.code != .unknownItem {
                throw Self.translated(error)
            }
        }
    }

    /// "Apagar conta": a zona inteira, com o pacote e todas as fotos. Já apagada também vale como feito.
    func eraseAll() async throws {
        try await checkICloud()
        do {
            _ = try await database.deleteRecordZone(withID: zoneID)
        } catch let error as CKError where error.code == .zoneNotFound || error.code == .userDeletedZone {
            // nada a apagar
        } catch {
            throw Self.translated(error)
        }
        lastPackage = nil
    }

    // MARK: - Partes

    private func package(from record: CKRecord) throws -> AccountPackage {
        guard let asset = record.object(forKey: Field.data) as? CKAsset, let file = asset.fileURL,
              let data = try? Data(contentsOf: file),
              let name = record.object(forKey: Field.account) as? String, let accountID = UUID(uuidString: name) else {
            throw AccountProblem.unreadable
        }
        let photos = (record.object(forKey: Field.photos) as? [String] ?? []).compactMap { UUID(uuidString: $0) }
        return AccountPackage(accountID: accountID, data: data, photos: Set(photos), tag: record.recordChangeTag ?? "")
    }

    private func photoID(of recordID: CKRecord.ID) -> UUID? {
        guard recordID.recordName.hasPrefix(Self.photoPrefix) else { return nil }
        return UUID(uuidString: String(recordID.recordName.dropFirst(Self.photoPrefix.count)))
    }

    private func checkICloud() async throws {
        let status: CKAccountStatus
        do { status = try await container.accountStatus() } catch { throw Self.translated(error) }
        switch status {
        case .available: return
        case .couldNotDetermine: throw AccountProblem.offline
        // Sem iCloud, bloqueado, ou à espera de ela confirmar a senha nos Ajustes (`.temporarilyUnavailable`).
        default: throw AccountProblem.noICloud
        }
    }

    private func translating<T>(_ work: () async throws -> T) async throws -> T {
        do { return try await work() } catch { throw Self.translated(error) }
    }

    /// O erro do CloudKit nas palavras do motor (`AccountProblem` e `AccountSignal`).
    static func translated(_ error: Error) -> Error {
        if error is AccountProblem || error is AccountSignal || error is CancellationError { return error }
        guard let error = error as? CKError else { return AccountProblem.other }
        switch error.code {
        case .zoneNotFound, .userDeletedZone: return AccountSignal.missing
        case .serverRecordChanged: return AccountSignal.changed
        case .quotaExceeded: return AccountProblem.full
        case .notAuthenticated, .managedAccountRestricted, .accountTemporarilyUnavailable: return AccountProblem.noICloud
        case .networkUnavailable, .networkFailure, .serviceUnavailable, .requestRateLimited, .zoneBusy, .serverResponseLost,
             .operationCancelled:
            return AccountProblem.offline
        case .incompatibleVersion: return AccountProblem.needsUpdate
        case .partialFailure:
            // Vários registros num pedido: vale o primeiro erro que diz alguma coisa.
            let inner = (error.partialErrorsByItemID ?? [:]).values.map { translated($0) }
            return inner.first { ($0 as? AccountProblem) != .other } ?? AccountProblem.other
        default: return AccountProblem.other
        }
    }
}
