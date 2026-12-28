@_exported import StoreKit
public class SKTestTransaction { public var productIdentifier: String { "" }; public var identifier: UInt { 0 } }
public class SKTestSession {
    public init(contentsOf: URL) throws {}
    public var disableDialogs = false
    public func resetToDefaultState() {}
    public func clearTransactions() {}
    public func allTransactions() -> [SKTestTransaction] { [] }
    public func refundTransaction(identifier: UInt) throws {}
    public var billingGracePeriodIsEnabled = false
    public var shouldEnterBillingRetryOnRenewal = false
    public func forceRenewalOfSubscription(productIdentifier: String) throws {}
}
