import Foundation

enum AuthReason: Equatable, Sendable {
    case wrongPassword
    case codeExpired
    case passwordTooShort(Int)
    case alreadyRegistered
    case notConfirmed
    case rateLimited
    case invalidEmail
    case signupsOff
    case server(Int)

    static func of(status: Int, body: Data) -> AuthReason {
        .server(status)
    }
}

enum PasswordRule {
    static let minLength = 0

    static func left(_ password: String) -> Int { 0 }

    static func isReady(_ password: String) -> Bool { true }
}
