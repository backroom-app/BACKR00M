import Foundation

extension PasswordRule {
    static func hint(_ password: String) -> String {
        if isReady(password) { return "Password is ready" }
        let left = left(password)
        if left == 0 || left == minLength { return "At least \(minLength) characters" }
        return left == 1 ? "1 more character" : "\(left) more characters"
    }
}

enum AccountEmail {
    static func plain(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func looksValid(_ text: String) -> Bool {
        let address = plain(text)
        let parts = address.split(separator: "@", omittingEmptySubsequences: false)
        guard parts.count == 2, !parts[0].isEmpty, !address.contains(where: \.isWhitespace) else { return false }
        let domain = parts[1]
        return domain.contains(".") && !domain.hasPrefix(".") && !domain.hasSuffix(".")
    }
}

enum AccountField: Hashable, Sendable {
    case email, password
}

enum AccountFlow {
    static func fields(usePassword: Bool) -> [AccountField] {
        usePassword ? [.email, .password] : [.email]
    }

    static func next(after field: AccountField, usePassword: Bool) -> AccountField? {
        let order = fields(usePassword: usePassword)
        guard let at = order.firstIndex(of: field), at + 1 < order.count else { return nil }
        return order[at + 1]
    }

    static func canSubmit(email: String, password: String, usePassword: Bool, signingUp: Bool) -> Bool {
        guard AccountEmail.looksValid(email) else { return false }
        guard usePassword else { return true }
        return signingUp ? PasswordRule.isReady(password) : !password.isEmpty
    }
}

enum SignUpReply: Equatable, Sendable {
    case signedIn
    case confirmEmail

    static func outcome(hasSession: Bool) -> SignUpReply {
        hasSession ? .signedIn : .confirmEmail
    }
}
