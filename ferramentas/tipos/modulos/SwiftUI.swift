// Só para conferir os tipos no Windows. As assinaturas seguem a documentação do SwiftUI (iOS 17); os corpos não fazem nada.
@_exported import UIKit
@_exported import UniformTypeIdentifiers
@_exported import Observation

// MARK: - View e construtores
@MainActor @preconcurrency public protocol View { associatedtype Body: View; @ViewBuilder @MainActor @preconcurrency var body: Body { get } }
extension Never: View { public var body: Never { fatalError() } }
public protocol _Folha: View where Body == Never {}
extension _Folha { public var body: Never { fatalError() } }
public struct EmptyView: _Folha { public nonisolated init() {} }
public struct TupleView<T>: _Folha { nonisolated init() {} }
public struct _Cond<A, B>: _Folha { nonisolated init() {} }
extension Optional: View where Wrapped: View { public var body: Never { fatalError() } }
@resultBuilder public enum ViewBuilder {
    public static func buildExpression<C: View>(_ c: C) -> C { c }
    public static func buildBlock() -> EmptyView { EmptyView() }
    public static func buildBlock<C: View>(_ c: C) -> C { c }
    @_disfavoredOverload public static func buildBlock<each C: View>(_ c: repeat each C) -> TupleView<(repeat each C)> { TupleView() }
    public static func buildIf<C: View>(_ c: C?) -> C? { c }
    public static func buildEither<A: View, B: View>(first: A) -> _Cond<A, B> { _Cond() }
    public static func buildEither<A: View, B: View>(second: B) -> _Cond<A, B> { _Cond() }
    public static func buildLimitedAvailability<C: View>(_ c: C) -> AnyView { AnyView(c) }
}
public struct AnyView: _Folha { public nonisolated init<V: View>(_ v: V) {} }
public struct _V: _Folha { public nonisolated init() {} }
@MainActor @preconcurrency public protocol ViewModifier { associatedtype Body: View; typealias Content = _ViewModifier_Content<Self>; @ViewBuilder @MainActor @preconcurrency func body(content: Content) -> Body }
public struct _ViewModifier_Content<M>: _Folha {}
extension View { public nonisolated func modifier<M: ViewModifier>(_ m: M) -> some View { _V() } }

// MARK: - Texto
public struct LocalizedStringKey: ExpressibleByStringInterpolation, Equatable {
    public init(_ v: String) {}
    public init(stringLiteral v: String) {}
    public init(stringInterpolation: StringInterpolation) {}
    public struct StringInterpolation: StringInterpolationProtocol {
        public init(literalCapacity: Int, interpolationCount: Int) {}
        public mutating func appendLiteral(_ s: String) {}
        public mutating func appendInterpolation(_ s: String) {}
        public mutating func appendInterpolation(_ s: Text) {}
        public mutating func appendInterpolation(_ s: Image) {}
        public mutating func appendInterpolation<T: BinaryInteger>(_ s: T) {}
        public mutating func appendInterpolation<T: BinaryFloatingPoint>(_ s: T) {}
    }
}
public struct Text: _Folha, Equatable {
    public nonisolated init(_ k: LocalizedStringKey, tableName: String? = nil, bundle: Bundle? = nil, comment: StaticString? = nil) {}
    public nonisolated init(verbatim: String) {}
    @_disfavoredOverload public nonisolated init<S: StringProtocol>(_ s: S) {}
    public nonisolated init(_ r: LocalizedStringResource) {}
    public nonisolated init<F: FormatStyle>(_ v: F.FormatInput, format: F) where F.FormatInput: Equatable, F.FormatOutput == String {}
    public nonisolated func font(_ f: Font?) -> Text { self }
    public nonisolated func fontWeight(_ w: Font.Weight?) -> Text { self }
    public nonisolated func foregroundStyle<S: ShapeStyle>(_ s: S) -> Text { self }
    public nonisolated func foregroundColor(_ c: Color?) -> Text { self }
    public nonisolated func bold() -> Text { self }
    public nonisolated func italic() -> Text { self }
    public nonisolated func tracking(_ t: CGFloat) -> Text { self }
    public nonisolated func strikethrough(_ on: Bool = true, color: Color? = nil) -> Text { self }
    public nonisolated func underline(_ on: Bool = true, color: Color? = nil) -> Text { self }
    public nonisolated func monospacedDigit() -> Text { self }
    public nonisolated static func + (a: Text, b: Text) -> Text { a }
    public enum Case { case uppercase, lowercase }
}
public enum TextAlignment { case leading, center, trailing }
public struct Font: Hashable, Sendable {
    public enum TextStyle: Sendable { case largeTitle, title, title2, title3, headline, subheadline, body, callout, footnote, caption, caption2 }
    public struct Weight: Hashable, Sendable { public static let ultraLight = Self(), thin = Self(), light = Self(), regular = Self(), medium = Self(), semibold = Self(), bold = Self(), heavy = Self(), black = Self() }
    public enum Design: Sendable { case `default`, serif, rounded, monospaced }
    public static func system(size: CGFloat, weight: Weight? = nil, design: Design? = nil) -> Font { Font() }
    public static func system(_ s: TextStyle, design: Design? = nil, weight: Weight? = nil) -> Font { Font() }
    public static func custom(_ n: String, size: CGFloat) -> Font { Font() }
    public static func custom(_ n: String, size: CGFloat, relativeTo: TextStyle) -> Font { Font() }
    public static let body = Font(), caption = Font(), headline = Font(), title = Font(), footnote = Font(), caption2 = Font(), title2 = Font()
}

// MARK: - Cor, forma e estilo
public protocol ShapeStyle: Sendable {}
public struct Color: ShapeStyle, View, Hashable {
    public typealias Body = Never
    public var body: Never { fatalError() }
    public enum RGBColorSpace { case sRGB, displayP3, sRGBLinear }
    public nonisolated init(_ s: RGBColorSpace = .sRGB, red: Double, green: Double, blue: Double, opacity: Double = 1) {}
    public nonisolated init(_ s: RGBColorSpace = .sRGB, white: Double, opacity: Double = 1) {}
    nonisolated init() {}
    public nonisolated static let white = Color(), black = Color(), clear = Color(), red = Color(), primary = Color(), secondary = Color(), gray = Color(), accentColor = Color(), green = Color(), blue = Color()
    public nonisolated func opacity(_ o: Double) -> Color { self }
}
extension ShapeStyle where Self == Color {
    public static var white: Color { Color() }
    public static var black: Color { Color() }
    public static var clear: Color { Color() }
    public static var red: Color { Color() }
    public static var gray: Color { Color() }
}
public struct Material: ShapeStyle { init() {} }
extension ShapeStyle where Self == Material { public static var ultraThinMaterial: Material { Material() }; public static var regularMaterial: Material { Material() }; public static var thinMaterial: Material { Material() } }
public struct HierarchicalShapeStyle: ShapeStyle { init() {} }
extension ShapeStyle where Self == HierarchicalShapeStyle { public static var primary: HierarchicalShapeStyle { .init() }; public static var secondary: HierarchicalShapeStyle { .init() }; public static var tertiary: HierarchicalShapeStyle { .init() } }
public struct UnitPoint: Hashable, Sendable { public init(x: CGFloat, y: CGFloat) {}; public static let top = Self(x: 0, y: 0), bottom = Self(x: 0, y: 0), leading = Self(x: 0, y: 0), trailing = Self(x: 0, y: 0), center = Self(x: 0, y: 0), topLeading = Self(x: 0, y: 0), topTrailing = Self(x: 0, y: 0), bottomLeading = Self(x: 0, y: 0), bottomTrailing = Self(x: 0, y: 0) }
public struct Gradient: ShapeStyle { public struct Stop: Sendable { public init(color: Color, location: CGFloat) {} }; public init(colors: [Color]) {}; public init(stops: [Stop]) {} }
public struct LinearGradient: ShapeStyle, View {
    public typealias Body = Never; public var body: Never { fatalError() }
    public nonisolated init(colors: [Color], startPoint: UnitPoint, endPoint: UnitPoint) {}
    public nonisolated init(stops: [Gradient.Stop], startPoint: UnitPoint, endPoint: UnitPoint) {}
    public nonisolated init(gradient: Gradient, startPoint: UnitPoint, endPoint: UnitPoint) {}
}
public struct EllipticalGradient: ShapeStyle, View {
    public typealias Body = Never; public var body: Never { fatalError() }
    public nonisolated init(stops: [Gradient.Stop], center: UnitPoint = .center, startRadiusFraction: CGFloat = 0, endRadiusFraction: CGFloat = 0.5) {}
}
public struct Path {
    public init() {}
    public init(_ r: CGRect) {}
    public init(_ f: (inout Path) -> Void) {}
    public init(roundedRect: CGRect, cornerRadius: CGFloat) {}
    public init(ellipseIn: CGRect) {}
    public mutating func move(to: CGPoint) {}
    public mutating func addLine(to: CGPoint) {}
    public mutating func closeSubpath() {}
}
public struct StrokeStyle {
    public enum Cap { case round, butt, square }
    public enum Join { case round, bevel, miter }
    public init(lineWidth: CGFloat = 1, lineCap: Cap = .butt, lineJoin: Join = .miter, miterLimit: CGFloat = 10, dash: [CGFloat] = [], dashPhase: CGFloat = 0) {}
}
@MainActor @preconcurrency public protocol Shape: View { nonisolated func path(in: CGRect) -> Path }
extension Shape {
    public var body: _V { _V() }
    public nonisolated func fill<S: ShapeStyle>(_ s: S) -> some View { _V() }
    public nonisolated func stroke<S: ShapeStyle>(_ s: S, lineWidth: CGFloat = 1) -> some View { _V() }
    public nonisolated func stroke<S: ShapeStyle>(_ s: S, style: StrokeStyle) -> some View { _V() }
    public nonisolated func trim(from: CGFloat = 0, to: CGFloat = 1) -> some Shape { Rectangle() }
}
@MainActor @preconcurrency public protocol InsettableShape: Shape {}
extension InsettableShape { public nonisolated func strokeBorder<S: ShapeStyle>(_ s: S, lineWidth: CGFloat = 1) -> some View { _V() } }
public enum RoundedCornerStyle: Sendable { case circular, continuous }
public struct Rectangle: InsettableShape { public nonisolated init() {}; public nonisolated func path(in: CGRect) -> Path { Path() } }
public struct Circle: InsettableShape { public nonisolated init() {}; public nonisolated func path(in: CGRect) -> Path { Path() } }
public struct Capsule: InsettableShape { public nonisolated init(style: RoundedCornerStyle = .continuous) {}; public nonisolated func path(in: CGRect) -> Path { Path() } }
public struct RoundedRectangle: InsettableShape { public nonisolated init(cornerRadius: CGFloat, style: RoundedCornerStyle = .continuous) {}; public nonisolated func path(in: CGRect) -> Path { Path() } }

// MARK: - Estado
@propertyWrapper public struct State<Value> {
    let v: [Value]
    public init(wrappedValue: Value) { v = [wrappedValue] }
    public init(initialValue: Value) { v = [initialValue] }
    public var wrappedValue: Value { get { v[0] } nonmutating set {} }
    public var projectedValue: Binding<Value> { fatalError() }
}
extension State where Value: ExpressibleByNilLiteral { public init() { v = [nil] } }
@propertyWrapper @dynamicMemberLookup public struct Binding<Value> {
    let g: () -> Value, s: (Value) -> Void
    public init(get: @escaping () -> Value, set: @escaping (Value) -> Void) { g = get; s = set }
    public init(projectedValue: Binding<Value>) { self = projectedValue }
    public var wrappedValue: Value { get { g() } nonmutating set { s(newValue) } }
    public var projectedValue: Binding<Value> { self }
    public static func constant(_ v: Value) -> Binding<Value> { Binding(get: { v }, set: { _ in }) }
    public subscript<S>(dynamicMember k: WritableKeyPath<Value, S>) -> Binding<S> { fatalError() }
    public func animation(_ a: Animation? = nil) -> Binding<Value> { self }
}
@propertyWrapper public struct FocusState<Value: Hashable> {
    public struct Binding { public var wrappedValue: Value { get { fatalError() } nonmutating set {} } }
    public init() where Value == Bool {}
    public init<T: Hashable>() where Value == T? {}
    public var wrappedValue: Value { get { fatalError() } nonmutating set {} }
    public var projectedValue: Binding { Binding() }
}
@propertyWrapper public struct AppStorage<Value> {
    public init(wrappedValue: Value, _ k: String) where Value == Bool {}
    public init(wrappedValue: Value, _ k: String) where Value == String {}
    public init(wrappedValue: Value, _ k: String) where Value == Int {}
    public var wrappedValue: Value { get { fatalError() } nonmutating set {} }
    public var projectedValue: Binding<Value> { fatalError() }
}
@propertyWrapper @dynamicMemberLookup public struct Bindable<Value> {
    public var wrappedValue: Value
    public init(wrappedValue: Value) { self.wrappedValue = wrappedValue }
    public init(_ v: Value) { wrappedValue = v }
    public var projectedValue: Bindable<Value> { self }
    public subscript<S>(dynamicMember k: ReferenceWritableKeyPath<Value, S>) -> Binding<S> where Value: AnyObject { fatalError() }
}
@propertyWrapper public struct Environment<Value> {
    public init(_ k: KeyPath<EnvironmentValues, Value>) {}
    public init(_ t: Value.Type) where Value: AnyObject, Value: Observable {}
    public var wrappedValue: Value { fatalError() }
}
public protocol EnvironmentKey { associatedtype Value; static var defaultValue: Value { get } }
@MainActor @preconcurrency public struct DismissAction { public func callAsFunction() {} }
@MainActor @preconcurrency public struct OpenURLAction { public func callAsFunction(_ u: URL) {} }
public enum ScenePhase: Sendable { case background, inactive, active }
public enum ColorScheme: Sendable { case light, dark }
public enum DynamicTypeSize: Comparable, Sendable {
    case xSmall, small, medium, large, xLarge, xxLarge, xxxLarge, accessibility1, accessibility2, accessibility3, accessibility4, accessibility5
    public var isAccessibilitySize: Bool { false }
}
public struct EnvironmentValues {
    public init() {}
    public subscript<K: EnvironmentKey>(k: K.Type) -> K.Value { get { K.defaultValue } set {} }
    public var dismiss: DismissAction { fatalError() }
    public var openURL: OpenURLAction { fatalError() }
    public var scenePhase: ScenePhase { get { .active } set {} }
    public var colorScheme: ColorScheme { get { .light } set {} }
    public var dynamicTypeSize: DynamicTypeSize { get { .large } set {} }
    public var displayScale: CGFloat { get { 1 } set {} }
    public var accessibilityReduceMotion: Bool { false }
    public var locale: Locale { get { .current } set {} }
    public var isEnabled: Bool { get { true } set {} }
}

// MARK: - Contêineres
public enum HorizontalAlignment: Sendable { case leading, center, trailing }
public enum VerticalAlignment: Sendable { case top, center, bottom, firstTextBaseline, lastTextBaseline }
public struct Alignment: Equatable, Sendable { public static let center = Self(), leading = Self(), trailing = Self(), top = Self(), bottom = Self(), topLeading = Self(), topTrailing = Self(), bottomLeading = Self(), bottomTrailing = Self() }
public enum Axis: Int8, Sendable {
    case horizontal, vertical
    public struct Set: OptionSet, Sendable { public let rawValue: Int8; public init(rawValue: Int8) { self.rawValue = rawValue }; public static let horizontal = Self(rawValue: 1), vertical = Self(rawValue: 2) }
}
public enum Edge: Int8, Sendable {
    case top, leading, bottom, trailing
    public struct Set: OptionSet, Sendable {
        public let rawValue: Int8; public init(rawValue: Int8) { self.rawValue = rawValue }
        public static let top = Self(rawValue: 1), leading = Self(rawValue: 2), bottom = Self(rawValue: 4), trailing = Self(rawValue: 8)
        public static let all: Self = [.top, .leading, .bottom, .trailing], horizontal: Self = [.leading, .trailing], vertical: Self = [.top, .bottom]
    }
}
public struct EdgeInsets { public init(top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat) {} }
public struct VStack<C: View>: _Folha { public nonisolated init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> C) {} }
public struct LazyVStack<C: View>: _Folha { public nonisolated init(alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> C) {} }
public struct HStack<C: View>: _Folha { public nonisolated init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> C) {} }
public struct LazyHStack<C: View>: _Folha { public nonisolated init(alignment: VerticalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> C) {} }
public struct ZStack<C: View>: _Folha { public nonisolated init(alignment: Alignment = .center, @ViewBuilder content: () -> C) {} }
public struct Group<C: View>: _Folha { public nonisolated init(@ViewBuilder content: () -> C) {} }
public struct ViewThatFits<C: View>: _Folha { public nonisolated init(in axes: Axis.Set = [.horizontal, .vertical], @ViewBuilder content: () -> C) {} }
public struct ScrollView<C: View>: _Folha { public nonisolated init(_ a: Axis.Set = .vertical, showsIndicators: Bool = true, @ViewBuilder content: () -> C) {} }
public struct ScrollViewProxy { public func scrollTo<I: Hashable>(_ i: I, anchor: UnitPoint? = nil) {} }
public struct ScrollViewReader<C: View>: _Folha { public nonisolated init(@ViewBuilder content: @escaping (ScrollViewProxy) -> C) {} }
public enum CoordinateSpace { case global, local, named(AnyHashable) }
public struct GeometryProxy { public var size: CGSize { .zero }; public func frame(in: CoordinateSpace) -> CGRect { .zero }; public func frame(in: some CoordinateSpaceProtocol) -> CGRect { .zero } }
public struct GeometryReader<C: View>: _Folha { public nonisolated init(@ViewBuilder content: @escaping (GeometryProxy) -> C) {} }
public struct GridItem: Sendable {
    public enum Size: Sendable { case fixed(CGFloat), flexible(minimum: CGFloat = 10, maximum: CGFloat = .infinity), adaptive(minimum: CGFloat, maximum: CGFloat = .infinity) }
    public init(_ s: Size = .flexible(), spacing: CGFloat? = nil, alignment: Alignment? = nil) {}
}
public struct LazyVGrid<C: View>: _Folha { public nonisolated init(columns: [GridItem], alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> C) {} }
public struct ForEach<D: RandomAccessCollection, I: Hashable, C>: _Folha {}
extension ForEach where C: View {
    public nonisolated init(_ d: D, id: KeyPath<D.Element, I>, @ViewBuilder content: @escaping (D.Element) -> C) {}
    public nonisolated init(_ d: D, @ViewBuilder content: @escaping (D.Element) -> C) where D.Element: Identifiable, I == D.Element.ID {}
    public nonisolated init(_ d: Range<Int>, @ViewBuilder content: @escaping (Int) -> C) where D == Range<Int>, I == Int {}
}
public struct Spacer: _Folha { public nonisolated init(minLength: CGFloat? = nil) {} }
public struct Divider: _Folha { public nonisolated init() {} }
public struct Image: _Folha, Equatable {
    public nonisolated init(systemName: String) {}
    public nonisolated init(_ n: String) {}
    public nonisolated init(uiImage: UIImage) {}
    public nonisolated func resizable() -> Image { self }
}
public struct Label<T: View, I: View>: _Folha { public nonisolated init(@ViewBuilder title: () -> T, @ViewBuilder icon: () -> I) {} }
extension Label where T == Text, I == Image { public nonisolated init(_ k: LocalizedStringKey, systemImage: String) {} }

// MARK: - Controles
public struct ButtonRole: Equatable, Sendable { public static let destructive = Self(), cancel = Self() }
public struct Button<L: View>: _Folha {
    public nonisolated init(action: @escaping @MainActor () -> Void, @ViewBuilder label: () -> L) {}
    public nonisolated init(role: ButtonRole?, action: @escaping @MainActor () -> Void, @ViewBuilder label: () -> L) {}
}
extension Button where L == Text {
    public nonisolated init(_ k: LocalizedStringKey, action: @escaping @MainActor () -> Void) {}
    public nonisolated init(_ k: LocalizedStringKey, role: ButtonRole?, action: @escaping @MainActor () -> Void) {}
    @_disfavoredOverload public nonisolated init<S: StringProtocol>(_ k: S, action: @escaping @MainActor () -> Void) {}
    @_disfavoredOverload public nonisolated init<S: StringProtocol>(_ k: S, role: ButtonRole?, action: @escaping @MainActor () -> Void) {}
}
public struct Link<L: View>: _Folha { public nonisolated init(destination: URL, @ViewBuilder label: () -> L) {} }
extension Link where L == Text { public nonisolated init(_ k: LocalizedStringKey, destination: URL) {} }
public struct Toggle<L: View>: _Folha { public nonisolated init(isOn: Binding<Bool>, @ViewBuilder label: () -> L) {} }
extension Toggle where L == Text { public nonisolated init(_ k: LocalizedStringKey, isOn: Binding<Bool>) {} }
public struct Menu<L: View, C: View>: _Folha { public nonisolated init(@ViewBuilder content: () -> C, @ViewBuilder label: () -> L) {} }
public struct Picker<L: View, V: Hashable, C: View>: _Folha { public nonisolated init(selection: Binding<V>, @ViewBuilder content: () -> C, @ViewBuilder label: () -> L) {} }
extension Picker where L == Text { public nonisolated init(_ k: LocalizedStringKey, selection: Binding<V>, @ViewBuilder content: () -> C) {} }
public struct DatePickerComponents: OptionSet, Sendable { public let rawValue: UInt; public init(rawValue: UInt) { self.rawValue = rawValue }; public static let hourAndMinute = Self(rawValue: 1), date = Self(rawValue: 2) }
public struct DatePicker<L: View>: _Folha {
    public nonisolated init(selection: Binding<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date], @ViewBuilder label: () -> L) {}
    public nonisolated init(selection: Binding<Date>, in r: PartialRangeFrom<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date], @ViewBuilder label: () -> L) {}
    public nonisolated init(selection: Binding<Date>, in r: ClosedRange<Date>, displayedComponents: DatePickerComponents = [.hourAndMinute, .date], @ViewBuilder label: () -> L) {}
}
public struct TextField<L: View>: _Folha {}
extension TextField where L == Text {
    public nonisolated init(_ k: LocalizedStringKey, text: Binding<String>) {}
    public nonisolated init(_ k: LocalizedStringKey, text: Binding<String>, axis: Axis) {}
    public nonisolated init(_ k: LocalizedStringKey, text: Binding<String>, prompt: Text?) {}
    @_disfavoredOverload public nonisolated init<S: StringProtocol>(_ k: S, text: Binding<String>) {}
    @_disfavoredOverload public nonisolated init<S: StringProtocol>(_ k: S, text: Binding<String>, axis: Axis) {}
    public nonisolated init(_ k: LocalizedStringKey, text: Binding<String>, prompt: Text?, axis: Axis) {}
}
public struct ProgressView<L: View, V: View>: _Folha {}
extension ProgressView where L == EmptyView, V == EmptyView { public nonisolated init() {}; public nonisolated init<N: BinaryFloatingPoint>(value: N?, total: N = 1.0) {} }
public struct Gauge<L: View, C: View>: _Folha { public nonisolated init<N: BinaryFloatingPoint>(value: N, in r: ClosedRange<N> = 0...1, @ViewBuilder label: () -> L, @ViewBuilder currentValueLabel: () -> C) {} }
public protocol GaugeStyle {}
public struct AccessoryCircularCapacityGaugeStyle: GaugeStyle { init() {} }
extension GaugeStyle where Self == AccessoryCircularCapacityGaugeStyle { public static var accessoryCircularCapacity: Self { .init() } }
public struct TabView<S: Hashable, C: View>: _Folha { public nonisolated init(selection: Binding<S>?, @ViewBuilder content: () -> C) {} }
public protocol TabViewStyle {}
public struct PageTabViewStyle: TabViewStyle { init() {}; public enum IndexDisplayMode { case automatic, always, never } }
extension TabViewStyle where Self == PageTabViewStyle { public static func page(indexDisplayMode: PageTabViewStyle.IndexDisplayMode) -> PageTabViewStyle { .init() } }
@MainActor @preconcurrency public protocol ButtonStyle { associatedtype Body: View; typealias Configuration = ButtonStyleConfiguration; @ViewBuilder @MainActor @preconcurrency func makeBody(configuration: Configuration) -> Body }
public struct ButtonStyleConfiguration { public struct Label: _Folha { nonisolated init() {} }; public var label: Label { Label() }; public var isPressed: Bool { false }; public var role: ButtonRole? { nil } }
public protocol PrimitiveButtonStyle {}
public struct PlainButtonStyle: PrimitiveButtonStyle { init() {} }
public struct BorderlessButtonStyle: PrimitiveButtonStyle { init() {} }
extension PrimitiveButtonStyle where Self == PlainButtonStyle { public static var plain: PlainButtonStyle { .init() } }
extension PrimitiveButtonStyle where Self == BorderlessButtonStyle { public static var borderless: BorderlessButtonStyle { .init() } }

// MARK: - Animação, transição e gestos
public struct Animation: Equatable, Sendable {
    public static let `default` = Self(), easeInOut = Self(), easeOut = Self(), easeIn = Self(), linear = Self(), spring = Self(), snappy = Self(), smooth = Self()
    public static func easeInOut(duration: Double) -> Self { .init() }
    public static func easeOut(duration: Double) -> Self { .init() }
    public static func easeIn(duration: Double) -> Self { .init() }
    public static func linear(duration: Double) -> Self { .init() }
    public static func spring(response: Double = 0.5, dampingFraction: Double = 0.825, blendDuration: Double = 0) -> Self { .init() }
    public static func spring(duration: Double, bounce: Double = 0) -> Self { .init() }
    public func delay(_ d: Double) -> Self { self }
    public func repeatForever(autoreverses: Bool = true) -> Self { self }
}
@discardableResult public func withAnimation<R>(_ a: Animation? = .default, _ b: () throws -> R) rethrows -> R { try b() }
public struct Transaction { public init() {}; public var disablesAnimations = false }
public func withTransaction<R>(_ t: Transaction, _ b: () throws -> R) rethrows -> R { try b() }
public struct AnyTransition {
    public static let opacity = Self(), scale = Self(), identity = Self(), slide = Self()
    public static func move(edge: Edge) -> Self { .init() }
    public static func asymmetric(insertion: Self, removal: Self) -> Self { insertion }
    public func combined(with: Self) -> Self { self }
    public func animation(_ a: Animation?) -> Self { self }
}
@MainActor @preconcurrency public protocol Gesture<Value> { associatedtype Value }
extension Gesture { public nonisolated func onEnded(_ a: @escaping (Value) -> Void) -> _G<Value> { _G() } }
extension Gesture where Value: Equatable { public nonisolated func onChanged(_ a: @escaping (Value) -> Void) -> _G<Value> { _G() } }
public struct _G<Value>: Gesture { nonisolated init() {} }
public struct DragGesture: Gesture {
    public struct Value: Equatable, Sendable { public var translation: CGSize { .zero }; public var location: CGPoint { .zero }; public var startLocation: CGPoint { .zero } }
    public nonisolated init(minimumDistance: CGFloat = 10) {}
}
public struct TapGesture: Gesture { public typealias Value = Void; public nonisolated init(count: Int = 1) {} }
public struct Angle: Sendable { public static func degrees(_ d: Double) -> Angle { .init() }; public static func radians(_ d: Double) -> Angle { .init() } }

// MARK: - Layout e desenho
public struct ProposedViewSize: Sendable {
    public var width: CGFloat?, height: CGFloat?
    public init(width: CGFloat?, height: CGFloat?) {}
    public init(_ s: CGSize) {}
    public static let unspecified = Self(width: nil, height: nil), zero = Self(.zero), infinity = Self(.zero)
}
public struct LayoutSubview { public func sizeThatFits(_ p: ProposedViewSize) -> CGSize { .zero }; public func place(at: CGPoint, anchor: UnitPoint = .topLeading, proposal: ProposedViewSize) {} }
public struct LayoutSubviews: RandomAccessCollection { public var startIndex: Int { 0 }; public var endIndex: Int { 0 }; public subscript(i: Int) -> LayoutSubview { LayoutSubview() } }
public protocol Layout {
    associatedtype Cache = Void
    typealias Subviews = LayoutSubviews
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache)
}
extension Layout { public func callAsFunction<V: View>(@ViewBuilder _ c: () -> V) -> _V { _V() } }
public struct GraphicsContext {
    public enum Shading { case color(Color) }
    public mutating func translateBy(x: CGFloat, y: CGFloat) {}
    public mutating func rotate(by: Angle) {}
    public func fill(_ p: Path, with: Shading) {}
    public func stroke(_ p: Path, with: Shading, lineWidth: CGFloat = 1) {}
    public var opacity: Double { get { 1 } set {} }
}
public struct Canvas: _Folha { public nonisolated init(renderer: @escaping (inout GraphicsContext, CGSize) -> Void) {} }
public protocol TimelineSchedule {}
public struct AnimationTimelineSchedule: TimelineSchedule { init() {} }
extension TimelineSchedule where Self == AnimationTimelineSchedule { public static func animation(minimumInterval: Double? = nil, paused: Bool = false) -> Self { .init() } }
public struct TimelineViewDefaultContext { public var date: Date { Date() } }
public struct TimelineView<S: TimelineSchedule, C: View>: _Folha { public nonisolated init(_ s: S, @ViewBuilder content: @escaping (TimelineViewDefaultContext) -> C) {} }
@MainActor public final class ImageRenderer<C: View> { public init(content: C) {}; public var scale: CGFloat = 1; public var uiImage: UIImage? { nil } }

// MARK: - Compartilhar
public protocol TransferRepresentation<Item> { associatedtype Item }
@resultBuilder public enum TransferRepresentationBuilder<Item> { public static func buildExpression<C: TransferRepresentation>(_ c: C) -> C where C.Item == Item { c }; public static func buildBlock<C: TransferRepresentation>(_ c: C) -> C where C.Item == Item { c } }
public protocol Transferable { associatedtype Representation: TransferRepresentation; @TransferRepresentationBuilder<Self> static var transferRepresentation: Representation { get } }
public struct DataRepresentation<Item>: TransferRepresentation { public init(exportedContentType: UTType, exporting: @escaping @Sendable (Item) async throws -> Data) {} }
public struct _ProxyRepresentation<Item>: TransferRepresentation { init() {} }
extension Image: Transferable { public static var transferRepresentation: _ProxyRepresentation<Image> { _ProxyRepresentation<Image>() } }
extension Data: Transferable { public static var transferRepresentation: _ProxyRepresentation<Data> { _ProxyRepresentation<Data>() } }
public struct SharePreview<I, C> {}
extension SharePreview where I: Transferable, C == Never { public init(_ t: Text, image: I) {} }
extension SharePreview where I == Never, C == Never { public init(_ t: Text) {} }
public struct ShareLink<L: View>: _Folha { public nonisolated init<I: Transferable, PI, PC>(item: I, preview: SharePreview<PI, PC>, @ViewBuilder label: () -> L) {} }

// MARK: - App
@MainActor @preconcurrency public protocol Scene { associatedtype Body: Scene; @SceneBuilder @MainActor @preconcurrency var body: Body { get } }
extension Never: Scene {}
@resultBuilder public enum SceneBuilder { public static func buildBlock<C: Scene>(_ c: C) -> C { c } }
public struct WindowGroup<C: View>: Scene { public typealias Body = Never; public var body: Never { fatalError() }; public nonisolated init(@ViewBuilder content: () -> C) {} }
@MainActor @preconcurrency public protocol App { associatedtype Body: Scene; @SceneBuilder @MainActor @preconcurrency var body: Body { get }; @MainActor @preconcurrency init() }
extension App { public static func main() {} }
@propertyWrapper public struct UIApplicationDelegateAdaptor<D: NSObject & UIApplicationDelegate> { public init(_ t: D.Type = D.self) {}; public var wrappedValue: D { fatalError() } }

// MARK: - Barra
public struct ToolbarItemPlacement { public static let keyboard = Self(), topBarTrailing = Self(), topBarLeading = Self() }
public protocol ToolbarContent {}
@resultBuilder public enum ToolbarContentBuilder { public static func buildBlock<C: ToolbarContent>(_ c: C) -> C { c } }
public struct ToolbarItemGroup<C: View>: ToolbarContent { public init(placement: ToolbarItemPlacement, @ViewBuilder content: () -> C) {} }

// MARK: - Modificadores
public struct PresentationDetent: Hashable, Sendable { public static let medium = Self(), large = Self(); public static func height(_ h: CGFloat) -> Self { .init() }; public static func fraction(_ h: CGFloat) -> Self { .init() } }
public enum Visibility: Sendable { case automatic, visible, hidden }
public enum ContentMode: Sendable { case fit, fill }
public struct AccessibilityTraits: OptionSet, Sendable { public let rawValue: Int; public init(rawValue: Int) { self.rawValue = rawValue }; public static let isSelected = Self(rawValue: 1), isButton = Self(rawValue: 2), isHeader = Self(rawValue: 4), isImage = Self(rawValue: 8), updatesFrequently = Self(rawValue: 16) }
public struct AccessibilityChildBehavior: Sendable { public static let ignore = Self(), combine = Self(), contain = Self() }
public struct AccessibilityActionKind: Sendable { public static let `default` = Self(), escape = Self() }
public enum AccessibilityAdjustmentDirection { case increment, decrement }
public struct SubmitLabel { public static let done = Self(), next = Self(), go = Self(), `return` = Self() }
public struct ScrollBounceBehavior: Sendable { public static let automatic = Self(), always = Self(), basedOnSize = Self() }
public struct ScrollDismissesKeyboardMode { public static let interactively = Self(), immediately = Self(), never = Self() }
public struct RedactionReasons: OptionSet, Sendable { public let rawValue: Int; public init(rawValue: Int) { self.rawValue = rawValue }; public static let privacy = Self(rawValue: 1), placeholder = Self(rawValue: 2) }
public enum ControlSize: Sendable { case mini, small, regular, large, extraLarge }
public protocol TextSelectability {}
public struct EnabledTextSelectability: TextSelectability { init() {} }
extension TextSelectability where Self == EnabledTextSelectability { public static var enabled: Self { .init() } }
public struct SafeAreaRegions: OptionSet, Sendable { public let rawValue: UInt; public init(rawValue: UInt) { self.rawValue = rawValue }; public static let container = Self(rawValue: 1), keyboard = Self(rawValue: 2), all: Self = [.container, .keyboard] }
public protocol CoordinateSpaceProtocol {}
public struct NamedCoordinateSpace: CoordinateSpaceProtocol { init() {} }
extension CoordinateSpaceProtocol where Self == NamedCoordinateSpace { public static func named(_ n: some Hashable) -> Self { .init() } }

extension View {
    public nonisolated func padding(_ e: Edge.Set = .all, _ l: CGFloat? = nil) -> some View { _V() }
    public nonisolated func padding(_ l: CGFloat) -> some View { _V() }
    public nonisolated func padding(_ l: EdgeInsets) -> some View { _V() }
    public nonisolated func frame(width: CGFloat? = nil, height: CGFloat? = nil, alignment: Alignment = .center) -> some View { _V() }
    public nonisolated func frame(minWidth: CGFloat? = nil, idealWidth: CGFloat? = nil, maxWidth: CGFloat? = nil, minHeight: CGFloat? = nil, idealHeight: CGFloat? = nil, maxHeight: CGFloat? = nil, alignment: Alignment = .center) -> some View { _V() }
    public nonisolated func fixedSize() -> some View { _V() }
    public nonisolated func fixedSize(horizontal: Bool, vertical: Bool) -> some View { _V() }
    public nonisolated func font(_ f: Font?) -> some View { _V() }
    public nonisolated func fontWeight(_ f: Font.Weight?) -> some View { _V() }
    public nonisolated func foregroundStyle<S: ShapeStyle>(_ s: S) -> some View { _V() }
    public nonisolated func tint<S: ShapeStyle>(_ s: S?) -> some View { _V() }
    public nonisolated func tint(_ s: Color?) -> some View { _V() }
    public nonisolated func background<S: ShapeStyle>(_ s: S, ignoresSafeAreaEdges: Edge.Set = .all) -> some View { _V() }
    public nonisolated func background<S: ShapeStyle, T: Shape>(_ s: S, in t: T) -> some View { _V() }
    public nonisolated func background<B: View>(alignment: Alignment = .center, @ViewBuilder content: () -> B) -> some View { _V() }
    @_disfavoredOverload public nonisolated func background<B: View>(_ b: B, alignment: Alignment = .center) -> some View { _V() }
    public nonisolated func overlay<B: View>(alignment: Alignment = .center, @ViewBuilder content: () -> B) -> some View { _V() }
    @_disfavoredOverload public nonisolated func overlay<B: View>(_ b: B, alignment: Alignment = .center) -> some View { _V() }
    public nonisolated func overlay<S: ShapeStyle>(_ s: S, ignoresSafeAreaEdges: Edge.Set = .all) -> some View { _V() }
    public nonisolated func mask<B: View>(alignment: Alignment = .center, @ViewBuilder _ m: () -> B) -> some View { _V() }
    public nonisolated func clipShape<S: Shape>(_ s: S) -> some View { _V() }
    public nonisolated func clipped() -> some View { _V() }
    public nonisolated func contentShape<S: Shape>(_ s: S, eoFill: Bool = false) -> some View { _V() }
    public nonisolated func shadow(color: Color = .black, radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> some View { _V() }
    public nonisolated func opacity(_ o: Double) -> some View { _V() }
    public nonisolated func offset(x: CGFloat = 0, y: CGFloat = 0) -> some View { _V() }
    public nonisolated func position(x: CGFloat = 0, y: CGFloat = 0) -> some View { _V() }
    public nonisolated func scaleEffect(_ s: CGFloat, anchor: UnitPoint = .center) -> some View { _V() }
    public nonisolated func scaleEffect(x: CGFloat = 1, y: CGFloat = 1, anchor: UnitPoint = .center) -> some View { _V() }
    public nonisolated func rotationEffect(_ a: Angle, anchor: UnitPoint = .center) -> some View { _V() }
    public nonisolated func blur(radius: CGFloat, opaque: Bool = false) -> some View { _V() }
    public nonisolated func aspectRatio(_ r: CGFloat? = nil, contentMode: ContentMode) -> some View { _V() }
    public nonisolated func scaledToFill() -> some View { _V() }
    public nonisolated func scaledToFit() -> some View { _V() }
    public nonisolated func layoutPriority(_ p: Double) -> some View { _V() }
    public nonisolated func zIndex(_ p: Double) -> some View { _V() }
    public nonisolated func ignoresSafeArea(_ r: SafeAreaRegions = .all, edges: Edge.Set = .all) -> some View { _V() }
    public nonisolated func safeAreaInset<B: View>(edge: VerticalEdge, alignment: HorizontalAlignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> B) -> some View { _V() }
    public nonisolated func id<I: Hashable>(_ i: I) -> some View { _V() }
    public nonisolated func tag<I: Hashable>(_ i: I) -> some View { _V() }
    public nonisolated func disabled(_ d: Bool) -> some View { _V() }
    public nonisolated func allowsHitTesting(_ d: Bool) -> some View { _V() }
    public nonisolated func labelsHidden() -> some View { _V() }
    public nonisolated func controlSize(_ d: ControlSize) -> some View { _V() }
    public nonisolated func lineLimit(_ n: Int?) -> some View { _V() }
    public nonisolated func lineLimit(_ n: Int, reservesSpace: Bool) -> some View { _V() }
    public nonisolated func lineLimit(_ n: ClosedRange<Int>) -> some View { _V() }
    public nonisolated func lineLimit(_ n: PartialRangeFrom<Int>) -> some View { _V() }
    public nonisolated func lineSpacing(_ n: CGFloat) -> some View { _V() }
    public nonisolated func multilineTextAlignment(_ a: TextAlignment) -> some View { _V() }
    public nonisolated func minimumScaleFactor(_ a: CGFloat) -> some View { _V() }
    public nonisolated func textCase(_ a: Text.Case?) -> some View { _V() }
    public nonisolated func tracking(_ a: CGFloat) -> some View { _V() }
    public nonisolated func underline(_ on: Bool = true, color: Color? = nil) -> some View { _V() }
    public nonisolated func strikethrough(_ on: Bool = true, color: Color? = nil) -> some View { _V() }
    public nonisolated func monospacedDigit() -> some View { _V() }
    public nonisolated func textSelection<S: TextSelectability>(_ s: S) -> some View { _V() }
    public nonisolated func submitLabel(_ s: SubmitLabel) -> some View { _V() }
    public nonisolated func onSubmit(_ a: @escaping () -> Void) -> some View { _V() }
    public nonisolated func focused(_ b: FocusState<Bool>.Binding) -> some View { _V() }
    public nonisolated func focused<F: Hashable>(_ b: FocusState<F>.Binding, equals: F) -> some View { _V() }
    public nonisolated func scrollDismissesKeyboard(_ m: ScrollDismissesKeyboardMode) -> some View { _V() }
    public nonisolated func scrollClipDisabled(_ d: Bool = true) -> some View { _V() }
    public nonisolated func scrollBounceBehavior(_ behavior: ScrollBounceBehavior, axes: Axis.Set = [.vertical]) -> some View { _V() }
    public nonisolated func buttonStyle<S: ButtonStyle>(_ s: S) -> some View { _V() }
    public nonisolated func buttonStyle<S: PrimitiveButtonStyle>(_ s: S) -> some View { _V() }
    public nonisolated func tabViewStyle<S: TabViewStyle>(_ s: S) -> some View { _V() }
    public nonisolated func gaugeStyle<S: GaugeStyle>(_ s: S) -> some View { _V() }
    public nonisolated func environment<X>(_ k: WritableKeyPath<EnvironmentValues, X>, _ v: X) -> some View { _V() }
    public nonisolated func environment<T: AnyObject & Observable>(_ o: T?) -> some View { _V() }
    public nonisolated func animation<X: Equatable>(_ a: Animation?, value: X) -> some View { _V() }
    public nonisolated func transition(_ a: AnyTransition) -> some View { _V() }
    public nonisolated func gesture<G: Gesture>(_ g: G) -> some View { _V() }
    public nonisolated func simultaneousGesture<G: Gesture>(_ g: G) -> some View { _V() }
    public nonisolated func onTapGesture(count: Int = 1, perform: @escaping () -> Void) -> some View { _V() }
    public nonisolated func onAppear(perform: (() -> Void)? = nil) -> some View { _V() }
    public nonisolated func onDisappear(perform: (() -> Void)? = nil) -> some View { _V() }
    public nonisolated func onChange<X: Equatable>(of x: X, initial: Bool = false, _ a: @escaping (X, X) -> Void) -> some View { _V() }
    public nonisolated func onChange<X: Equatable>(of x: X, initial: Bool = false, _ a: @escaping () -> Void) -> some View { _V() }
    public nonisolated func onOpenURL(perform: @escaping (URL) -> Void) -> some View { _V() }
    public nonisolated func task(priority: TaskPriority = .userInitiated, @_inheritActorContext _ a: @escaping @Sendable () async -> Void) -> some View { _V() }
    public nonisolated func task<X: Equatable>(id: X, priority: TaskPriority = .userInitiated, @_inheritActorContext _ a: @escaping @Sendable () async -> Void) -> some View { _V() }
    public nonisolated func sheet<C: View>(isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> C) -> some View { _V() }
    public nonisolated func sheet<I: Identifiable, C: View>(item: Binding<I?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (I) -> C) -> some View { _V() }
    public nonisolated func fullScreenCover<C: View>(isPresented: Binding<Bool>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping () -> C) -> some View { _V() }
    public nonisolated func fullScreenCover<I: Identifiable, C: View>(item: Binding<I?>, onDismiss: (() -> Void)? = nil, @ViewBuilder content: @escaping (I) -> C) -> some View { _V() }
    public nonisolated func confirmationDialog<A: View>(_ t: Text, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A) -> some View { _V() }
    public nonisolated func confirmationDialog<A: View, M: View>(_ t: Text, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View { _V() }
    public nonisolated func confirmationDialog<A: View, M: View, T>(_ t: Text, isPresented: Binding<Bool>, titleVisibility: Visibility = .automatic, presenting: T?, @ViewBuilder actions: (T) -> A, @ViewBuilder message: (T) -> M) -> some View { _V() }
    public nonisolated func alert<A: View>(_ t: Text, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A) -> some View { _V() }
    public nonisolated func alert<A: View, M: View>(_ t: Text, isPresented: Binding<Bool>, @ViewBuilder actions: () -> A, @ViewBuilder message: () -> M) -> some View { _V() }
    public nonisolated func interactiveDismissDisabled(_ d: Bool = true) -> some View { _V() }
    public nonisolated func presentationDetents(_ d: Set<PresentationDetent>) -> some View { _V() }
    public nonisolated func presentationDragIndicator(_ d: Visibility) -> some View { _V() }
    public nonisolated func presentationCornerRadius(_ d: CGFloat?) -> some View { _V() }
    public nonisolated func presentationBackground<S: ShapeStyle>(_ d: S) -> some View { _V() }
    public nonisolated func preferredColorScheme(_ c: ColorScheme?) -> some View { _V() }
    public nonisolated func statusBarHidden(_ h: Bool = true) -> some View { _V() }
    public nonisolated func toolbar<C: ToolbarContent>(@ToolbarContentBuilder content: () -> C) -> some View { _V() }
    public nonisolated func redacted(reason: RedactionReasons) -> some View { _V() }
    public nonisolated func privacySensitive(_ s: Bool = true) -> some View { _V() }
    public nonisolated func coordinateSpace(_ n: NamedCoordinateSpace) -> some View { _V() }
    public nonisolated func accessibilityIdentifier(_ s: String) -> some View { _V() }
    public nonisolated func accessibilityLabel(_ s: Text) -> some View { _V() }
    public nonisolated func accessibilityLabel(_ s: LocalizedStringKey) -> some View { _V() }
    public nonisolated func accessibilityValue(_ s: Text) -> some View { _V() }
    public nonisolated func accessibilityValue(_ s: LocalizedStringKey) -> some View { _V() }
    public nonisolated func accessibilityHint(_ s: Text) -> some View { _V() }
    @_disfavoredOverload public nonisolated func accessibilityLabel<S: StringProtocol>(_ s: S) -> some View { _V() }
    @_disfavoredOverload public nonisolated func accessibilityValue<S: StringProtocol>(_ s: S) -> some View { _V() }
    public nonisolated func accessibilityHint(_ s: LocalizedStringKey) -> some View { _V() }
    public nonisolated func accessibilityHidden(_ s: Bool) -> some View { _V() }
    public nonisolated func accessibilityElement(children: AccessibilityChildBehavior = .ignore) -> some View { _V() }
    public nonisolated func accessibilityAddTraits(_ s: AccessibilityTraits) -> some View { _V() }
    public nonisolated func accessibilityRemoveTraits(_ s: AccessibilityTraits) -> some View { _V() }
    public nonisolated func accessibilityAction(_ k: AccessibilityActionKind = .default, _ a: @escaping () -> Void) -> some View { _V() }
    public nonisolated func accessibilityAction(named: Text, _ a: @escaping () -> Void) -> some View { _V() }
    public nonisolated func accessibilityAdjustableAction(_ a: @escaping (AccessibilityAdjustmentDirection) -> Void) -> some View { _V() }
}
public enum VerticalEdge: Sendable { case top, bottom }
extension UIColor { public convenience init(_ color: Color) { self.init() } }
