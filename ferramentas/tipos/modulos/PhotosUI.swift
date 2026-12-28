@_exported import SwiftUI
@_exported import Photos
public struct PHPickerFilter: Sendable { public static let images = Self() }
public struct PhotosPickerItem: Equatable, Hashable, Sendable { public enum EncodingDisambiguationPolicy: Sendable { case automatic, current, compatible }
    public var itemIdentifier: String? { nil }
    public func loadTransferable<T: Transferable>(type: T.Type) async throws -> T? { nil } }
extension View {
    public nonisolated func photosPicker(isPresented: Binding<Bool>, selection: Binding<[PhotosPickerItem]>, maxSelectionCount: Int? = nil, matching: PHPickerFilter? = nil, preferredItemEncoding: PhotosPickerItem.EncodingDisambiguationPolicy = .automatic) -> some View { EmptyView() }
    public nonisolated func photosPicker(isPresented: Binding<Bool>, selection: Binding<PhotosPickerItem?>, matching: PHPickerFilter? = nil, preferredItemEncoding: PhotosPickerItem.EncodingDisambiguationPolicy = .automatic) -> some View { EmptyView() }
}
extension PHPhotoLibrary { @MainActor public func presentLimitedLibraryPicker(from: UIViewController) {} }
