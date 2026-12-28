@_exported import SwiftUI
public enum VerificationResult<T> { case unverified(T, any Error), verified(T) }
public struct Transaction: Identifiable, Sendable {
    public typealias ID = UInt64
    public var id: UInt64 { 0 }
    public struct OfferType: Equatable, Sendable { public static let introductory = Self() }
    public struct Offer: Sendable { public struct PaymentMode: Equatable, Sendable { public static let freeTrial = Self() }; public var type: OfferType { .introductory }; public var paymentMode: PaymentMode? { nil } }
    public var offer: Offer? { nil }; public var offerType: OfferType? { nil }
    public var productID: String { "" }; public var revocationDate: Date? { nil }; public var expirationDate: Date? { nil }; public var purchaseDate: Date { Date() }
    public var subscriptionStatus: Product.SubscriptionInfo.Status? { get async { nil } }
    public func finish() async {}
    public struct Transactions: AsyncSequence, Sendable { public typealias Element = VerificationResult<Transaction>; public struct AsyncIterator: AsyncIteratorProtocol { public mutating func next() async -> VerificationResult<Transaction>? { nil } }; public func makeAsyncIterator() -> AsyncIterator { .init() } }
    public static var currentEntitlements: Transactions { .init() }; public static var updates: Transactions { .init() }
    public enum RefundRequestStatus: Sendable { case success, userCancelled }
    public enum RefundRequestError: Error { case duplicateRequest, failed }
}
public typealias SubscriptionStatus = Product.SubscriptionInfo.Status
public struct Product: Identifiable, Sendable {
    public var id: String { "" }; public var price: Decimal { 0 }; public var displayPrice: String { "" }; public var priceFormatStyle: Decimal.FormatStyle.Currency { fatalError() }
    public struct SubscriptionOffer: Sendable { public var paymentMode: Transaction.Offer.PaymentMode { .freeTrial }; public var period: SubscriptionPeriod { fatalError() } }
    public struct SubscriptionPeriod: Sendable { public enum Unit: Sendable { case day, week, month, year }; public var unit: Unit { .day }; public var value: Int { 0 } }
    public struct SubscriptionInfo: Sendable {
        public struct RenewalState: Hashable, Sendable { public static let subscribed = Self(), expired = Self(), inBillingRetryPeriod = Self(), inGracePeriod = Self(), revoked = Self() }
        public struct RenewalInfo: Sendable { public var willAutoRenew: Bool { true } }
        public struct Status: Sendable { public var state: RenewalState { .expired }; public var renewalInfo: VerificationResult<RenewalInfo> { fatalError() }; public var transaction: VerificationResult<Transaction> { fatalError() } }
        public var status: [Status] { get async throws { [] } }
        public var isEligibleForIntroOffer: Bool { get async { true } }
        public var introductoryOffer: SubscriptionOffer? { nil } }
    public var subscription: SubscriptionInfo? { nil }
    public static func products(for: [String]) async throws -> [Product] { [] }
    public enum PurchaseResult: Sendable { case success(VerificationResult<Transaction>), userCancelled, pending }
    @MainActor public func purchase() async throws -> PurchaseResult { .pending }
}
extension VerificationResult: Sendable where T: Sendable {}
public enum AppStore { public static func sync() async throws {} }
extension View {
    public nonisolated func manageSubscriptionsSheet(isPresented: Binding<Bool>) -> some View { EmptyView() }
    public nonisolated func offerCodeRedemption(isPresented: Binding<Bool>, onCompletion: @escaping @MainActor (Result<Void, any Error>) -> Void = { _ in }) -> some View { EmptyView() }
    public nonisolated func refundRequestSheet(for transactionID: Transaction.ID, isPresented: Binding<Bool>, onDismiss: (@MainActor (Result<Transaction.RefundRequestStatus, Transaction.RefundRequestError>) -> ())? = nil) -> some View { EmptyView() }
}
