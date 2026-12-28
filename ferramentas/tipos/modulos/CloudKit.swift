// Assinaturas conferidas na documentação da Apple em 23/12/2026.
@_exported import Extras
public protocol __CKRecordObjCValue: NSObjectProtocol {}
extension NSString: __CKRecordObjCValue {}
extension NSArray: __CKRecordObjCValue {}
extension NSDate: __CKRecordObjCValue {}
extension NSNumber: __CKRecordObjCValue {}
public let CKCurrentUserDefaultName = ""
public enum CKAccountStatus: Int, Sendable { case couldNotDetermine, available, restricted, noAccount, temporarilyUnavailable }
public class CKAsset: NSObject, __CKRecordObjCValue, @unchecked Sendable { public init(fileURL: URL) {}; public var fileURL: URL? { nil } }
public class CKRecordZone: NSObject, @unchecked Sendable {
    public class ID: NSObject, @unchecked Sendable { public init(zoneName: String, ownerName: String = CKCurrentUserDefaultName) {} }
    public init(zoneName: String) {}
    public init(zoneID: ID) {}
}
public class CKRecord: NSObject, @unchecked Sendable {
    public typealias RecordType = String
    public typealias FieldKey = String
    public class ID: NSObject, @unchecked Sendable { public init(recordName: String, zoneID: CKRecordZone.ID) {}; public var recordName: String { "" } }
    public init(recordType: RecordType, recordID: ID) {}
    public func object(forKey: FieldKey) -> (any __CKRecordObjCValue)? { nil }
    public func setObject(_ o: (any __CKRecordObjCValue)?, forKey: FieldKey) {}
    public var recordChangeTag: String? { nil }
    public var recordID: ID { fatalError() }
}
public struct CKError: Error {
    public enum Code: Int, Sendable { case accountTemporarilyUnavailable, alreadyShared, assetFileModified, assetFileNotFound, assetNotAvailable, badContainer, badDatabase, batchRequestFailed, changeTokenExpired, constraintViolation, incompatibleVersion, internalError, invalidArguments, limitExceeded, managedAccountRestricted, missingEntitlement, networkFailure, networkUnavailable, notAuthenticated, operationCancelled, partialFailure, participantMayNeedVerification, permissionFailure, quotaExceeded, referenceViolation, requestRateLimited, serverRecordChanged, serverRejectedRequest, serverResponseLost, serviceUnavailable, tooManyParticipants, unknownItem, userDeletedZone, zoneBusy, zoneNotFound }
    public var code: Code { .unknownItem }
    public var partialErrorsByItemID: [AnyHashable: any Error]? { nil }
}
public class CKModifyRecordsOperation { public enum RecordSavePolicy: Int, Sendable { case ifServerRecordUnchanged, changedKeys, allKeys } }
public class CKDatabase: NSObject, @unchecked Sendable {
    public func record(for: CKRecord.ID) async throws -> CKRecord { fatalError() }
    public func save(_ r: CKRecord) async throws -> CKRecord { r }
    public func save(_ z: CKRecordZone) async throws -> CKRecordZone { z }
    public func records(for: [CKRecord.ID], desiredKeys: [CKRecord.FieldKey]? = nil) async throws -> [CKRecord.ID: Result<CKRecord, any Error>] { [:] }
    public func modifyRecords(saving: [CKRecord], deleting: [CKRecord.ID], savePolicy: CKModifyRecordsOperation.RecordSavePolicy = .ifServerRecordUnchanged, atomically: Bool = true) async throws -> (saveResults: [CKRecord.ID: Result<CKRecord, any Error>], deleteResults: [CKRecord.ID: Result<Void, any Error>]) { ([:], [:]) }
    public func deleteRecordZone(withID: CKRecordZone.ID) async throws -> CKRecordZone.ID { withID }
}
public class CKContainer: NSObject, @unchecked Sendable {
    public init(identifier: String) {}
    public var privateCloudDatabase: CKDatabase { CKDatabase() }
    public func accountStatus() async throws -> CKAccountStatus { .available }
}
