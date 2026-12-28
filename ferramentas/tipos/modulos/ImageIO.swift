@_exported import UIKit
public final class CGImageSource {}
public final class CGImageDestination {}
public let kCGImageSourceShouldCache: CFString = "", kCGImageSourceCreateThumbnailFromImageAlways: CFString = "", kCGImageSourceCreateThumbnailWithTransform: CFString = "", kCGImageSourceShouldCacheImmediately: CFString = "", kCGImageSourceThumbnailMaxPixelSize: CFString = "", kCGImageDestinationLossyCompressionQuality: CFString = ""
public func CGImageSourceCreateWithURL(_ u: CFURL, _ o: CFDictionary?) -> CGImageSource? { nil }
public func CGImageSourceCreateWithData(_ u: CFData, _ o: CFDictionary?) -> CGImageSource? { nil }
public func CGImageSourceCreateThumbnailAtIndex(_ s: CGImageSource, _ i: Int, _ o: CFDictionary?) -> CGImage? { nil }
public func CGImageDestinationCreateWithURL(_ u: CFURL, _ t: CFString, _ n: Int, _ o: CFDictionary?) -> CGImageDestination? { nil }
public func CGImageDestinationAddImage(_ d: CGImageDestination, _ i: CGImage, _ o: CFDictionary?) {}
public func CGImageDestinationFinalize(_ d: CGImageDestination) -> Bool { true }
