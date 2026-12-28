@_exported import SwiftUI
public enum WidgetFamily: Int, Sendable { case systemSmall, systemMedium, systemLarge, systemExtraLarge, accessoryCircular, accessoryRectangular, accessoryInline }
extension EnvironmentValues { public var widgetFamily: WidgetFamily { .systemSmall } }
public class WidgetCenter: @unchecked Sendable { public static let shared = WidgetCenter(); public func reloadAllTimelines() {} }
public protocol TimelineEntry { var date: Date { get } }
public struct TimelineReloadPolicy { public static let atEnd = Self(); public static func after(_ d: Date) -> Self { .init() } }
public struct Timeline<E: TimelineEntry> { public init(entries: [E], policy: TimelineReloadPolicy) {} }
public struct TimelineProviderContext { public var isPreview: Bool { false }; public var family: WidgetFamily { .systemSmall } }
public protocol TimelineProvider { associatedtype Entry: TimelineEntry; typealias Context = TimelineProviderContext; func placeholder(in: Context) -> Entry; func getSnapshot(in: Context, completion: @escaping (Entry) -> Void); func getTimeline(in: Context, completion: @escaping (Timeline<Entry>) -> Void) }
@MainActor @preconcurrency public protocol WidgetConfiguration { associatedtype Body: WidgetConfiguration; var body: Body { get } }
extension Never: WidgetConfiguration {}
public struct StaticConfiguration<C: View>: WidgetConfiguration { public typealias Body = Never; public var body: Never { fatalError() }; public init<P: TimelineProvider>(kind: String, provider: P, @ViewBuilder content: @escaping (P.Entry) -> C) {} }
extension WidgetConfiguration { public func configurationDisplayName(_ t: Text) -> some WidgetConfiguration { self }; public func description(_ t: Text) -> some WidgetConfiguration { self }; public func supportedFamilies(_ f: [WidgetFamily]) -> some WidgetConfiguration { self }; public func contentMarginsDisabled() -> some WidgetConfiguration { self } }
@MainActor @preconcurrency public protocol Widget { associatedtype Body: WidgetConfiguration; var body: Body { get }; init() }
@resultBuilder public enum WidgetBundleBuilder { public static func buildBlock<each W: Widget>(_ w: repeat each W) -> some Widget { _W() } }
public struct _W: Widget { public init() {}; public var body: StaticConfiguration<EmptyView> { fatalError() } }
@MainActor @preconcurrency public protocol WidgetBundle { associatedtype Body: Widget; @WidgetBundleBuilder var body: Body { get }; init() }
extension WidgetBundle { public static func main() {} }
public struct ContainerBackgroundPlacement { public static let widget = Self() }
extension View { public nonisolated func widgetURL(_ u: URL?) -> some View { EmptyView() }; public nonisolated func widgetAccentable(_ a: Bool = true) -> some View { EmptyView() }; public nonisolated func containerBackground<S: ShapeStyle>(_ s: S, for: ContainerBackgroundPlacement) -> some View { EmptyView() } }
