@_exported import SwiftUI
public class ASAuthorization: @unchecked Sendable { public struct Scope: Sendable { public static let fullName = Self(), email = Self() }; public var credential: any ASAuthorizationCredential { fatalError() } }
public protocol ASAuthorizationCredential {}
public class ASAuthorizationAppleIDCredential: ASAuthorizationCredential { public var user: String { "" } }
public struct ASAuthorizationError: Error { public enum Code: Int, Sendable { case unknown, canceled, invalidResponse, notHandled, failed }; public var code: Code { .unknown } }
public class ASAuthorizationAppleIDRequest { public var requestedScopes: [ASAuthorization.Scope]? }
public class ASAuthorizationAppleIDProvider: NSObject { public enum CredentialState: Int, Sendable { case revoked, authorized, notFound, transferred }
    public class var credentialRevokedNotification: NSNotification.Name { .init("") }
    public func getCredentialState(forUserID: String, completion: @escaping @Sendable (CredentialState, (any Error)?) -> Void) {} }
@MainActor @preconcurrency public struct SignInWithAppleButton: View {
    public struct Label: Sendable { public static let signIn = Self(), `continue` = Self(), signUp = Self() }
    public struct Style: Sendable { public static let black = Self(), white = Self(), whiteOutline = Self() }
    public init(_ l: Label = .signIn, onRequest: @escaping (ASAuthorizationAppleIDRequest) -> Void, onCompletion: @escaping (Result<ASAuthorization, any Error>) -> Void) {}
    public var body: some View { EmptyView() } }
extension View { public nonisolated func signInWithAppleButtonStyle(_ s: SignInWithAppleButton.Style) -> some View { EmptyView() } }
