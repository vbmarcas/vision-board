@_exported import Extras
public protocol PersistentModel: AnyObject {}
public struct ModelConfiguration { public struct CloudKitDatabase { public static let automatic = Self(), none = Self() }; public init(isStoredInMemoryOnly: Bool = false, cloudKitDatabase: CloudKitDatabase = .automatic) {}; public var url: URL { fatalError() } }
public class ModelContainer { public init(for: any PersistentModel.Type..., configurations: ModelConfiguration...) throws {}; @MainActor public var mainContext: ModelContext { ModelContext() } }
public struct FetchDescriptor<T: PersistentModel> { public init(sortBy: [SortDescriptor<T>] = []) {} }
public class ModelContext { public func fetch<T: PersistentModel>(_ d: FetchDescriptor<T>) throws -> [T] { [] }; public func insert<T: PersistentModel>(_ m: T) {}; public func delete<T: PersistentModel>(_ m: T) {}; public func save() throws {} }
