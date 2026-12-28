@_exported import UIKit
public enum PHAuthorizationStatus: Int, Sendable { case notDetermined, restricted, denied, authorized, limited }
public enum PHAccessLevel: Int, Sendable { case addOnly, readWrite }
public enum PHAssetMediaType: Int, Sendable { case unknown, image, video, audio }
public let PHImageResultIsDegradedKey = ""
public class PHObject: NSObject, @unchecked Sendable { public var localIdentifier: String { "" } }
public class PHFetchOptions: NSObject { public var predicate: NSPredicate?; public var sortDescriptors: [NSSortDescriptor]?; public var fetchLimit = 0 }
public class PHFetchResult<T: AnyObject>: NSObject { public var count: Int { 0 }; public var firstObject: T? { nil }; public var lastObject: T? { nil }; public func object(at: Int) -> T { fatalError() }
    public func enumerateObjects(_ b: @escaping (T, Int, UnsafeMutablePointer<Bool>) -> Void) {} }
public class PHAsset: PHObject, @unchecked Sendable { public var creationDate: Date? { nil }
    public class func fetchAssets(in: PHAssetCollection, options: PHFetchOptions?) -> PHFetchResult<PHAsset> { fatalError() }
    public class func fetchAssets(withLocalIdentifiers: [String], options: PHFetchOptions?) -> PHFetchResult<PHAsset> { fatalError() } }
public enum PHAssetCollectionType: Int { case album = 1, smartAlbum = 2 }
public enum PHAssetCollectionSubtype: Int { case albumRegular = 2, any = 9999 }
public class PHAssetCollection: PHObject, @unchecked Sendable { public var localizedTitle: String? { nil }
    public class func fetchAssetCollections(with: PHAssetCollectionType, subtype: PHAssetCollectionSubtype, options: PHFetchOptions?) -> PHFetchResult<PHAssetCollection> { fatalError() }
    public class func fetchAssetCollections(withLocalIdentifiers: [String], options: PHFetchOptions?) -> PHFetchResult<PHAssetCollection> { fatalError() } }
public class PHObjectPlaceholder: PHObject, @unchecked Sendable {}
public class PHAssetChangeRequest: NSObject { public class func creationRequestForAsset(from: UIImage) -> PHAssetChangeRequest { fatalError() }; public var placeholderForCreatedAsset: PHObjectPlaceholder? { nil } }
public class PHAssetCollectionChangeRequest: NSObject { public class func creationRequestForAssetCollection(withTitle: String) -> PHAssetCollectionChangeRequest { fatalError() }; public init?(for: PHAssetCollection) {}
    public var placeholderForCreatedAssetCollection: PHObjectPlaceholder { fatalError() }; public func addAssets(_ a: AnyObject) {}; public func removeAssets(_ a: AnyObject) {} }
public class PHPhotoLibrary: NSObject, @unchecked Sendable { public class func shared() -> PHPhotoLibrary { fatalError() }
    public class func authorizationStatus(for: PHAccessLevel) -> PHAuthorizationStatus { .denied }
    public class func requestAuthorization(for: PHAccessLevel) async -> PHAuthorizationStatus { .denied }
    public func performChanges(_ b: @escaping @Sendable () -> Void) async throws {} }
public enum PHImageRequestOptionsDeliveryMode { case opportunistic, highQualityFormat, fastFormat }
public enum PHImageRequestOptionsResizeMode { case none, fast, exact }
public enum PHImageRequestOptionsVersion { case current, unadjusted, original }
public class PHImageRequestOptions: NSObject { public var deliveryMode: PHImageRequestOptionsDeliveryMode = .opportunistic; public var resizeMode: PHImageRequestOptionsResizeMode = .fast; public var version: PHImageRequestOptionsVersion = .current; public var isNetworkAccessAllowed = false }
public enum PHImageContentMode { case aspectFit, aspectFill }
public class PHImageManager: NSObject { public class func `default`() -> PHImageManager { fatalError() }
    @discardableResult public func requestImage(for: PHAsset, targetSize: CGSize, contentMode: PHImageContentMode, options: PHImageRequestOptions?, resultHandler: @escaping (UIImage?, [AnyHashable: Any]?) -> Void) -> Int32 { 0 }
    @discardableResult public func requestImageDataAndOrientation(for: PHAsset, options: PHImageRequestOptions?, resultHandler: @escaping (Data?, String?, Int, [AnyHashable: Any]?) -> Void) -> Int32 { 0 } }
