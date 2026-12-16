import Foundation

enum AccountMode: Equatable, Sendable {
    case signIn, signUp, reset, newPassword
}

enum AuthProblem: Equatable, Sendable {
    case accountExists
    case passwordTooShort
    case passwordKnown
    case passwordNeedsMix
    case wrongPassword
    case emailNotConfirmed
    case invalidEmail
    case signUpsClosed
    case tooManyEmails
    case tooManyTries
    case codeExpired
    case samePassword
    case emailNotSent
    case offline
    case other(AccountMode)

    static func of(status: Int?, code: String?, reasons: [String] = [], offline: Bool = false,
                   mode: AccountMode) -> AuthProblem {
        .other(mode)
    }

    var offersSignIn: Bool { self == .accountExists }
    var offersReset: Bool { self == .wrongPassword }

    var message: Notice {
        switch self {
        case .accountExists: "There's already an account with this email."
        case .passwordTooShort: "Use at least \(PasswordRule.shortest) characters for your password."
        case .passwordKnown: "That password is on a list of known passwords. Pick another one."
        case .passwordNeedsMix: "Use letters, numbers and symbols in your password."
        case .wrongPassword: "Wrong email or password."
        case .emailNotConfirmed: "Confirm your email first. Check your inbox for the link."
        case .invalidEmail: "That email address doesn't look right."
        case .signUpsClosed: "New accounts can't be made right now."
        case .tooManyEmails: "Too many emails sent. Wait a minute, then try again."
        case .tooManyTries: "Too many attempts. Try again in a few minutes."
        case .codeExpired: "That code has expired or is wrong. Send a new one."
        case .samePassword: "Pick a password you haven't used before."
        case .emailNotSent: "Couldn't send an email to this address."
        case .offline: "You're offline. Connect and try again."
        case .other(.signIn): "Couldn't sign in. Try again."
        case .other(.signUp): "Couldn't create the account. Try again."
        case .other(.reset): "Couldn't send the email. Try again."
        case .other(.newPassword): "Couldn't change the password. Try again."
        }
    }
}

enum PasswordRule {
    static let shortest = 6

    enum State: Equatable, Sendable {
        case empty
        case short(left: Int)
        case ready

        var met: Bool { self == .ready }

        var hint: String {
            switch self {
            case .short(let left): left == 1 ? "1 more character" : "\(left) more characters"
            case .empty, .ready: "At least \(PasswordRule.shortest) characters"
            }
        }
    }

    static func state(_ password: String) -> State {
        password.count >= shortest ? .ready : .empty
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

    static func canSubmit(email: String, password: String, usePassword: Bool, mode: AccountMode) -> Bool {
        guard AccountEmail.looksValid(email) else { return false }
        guard usePassword else { return true }
        return mode == .signUp ? PasswordRule.state(password).met : !password.isEmpty
    }
}

enum SignUpReply: Equatable, Sendable {
    case signedIn
    case confirmEmail

    static func outcome(hasSession: Bool) -> SignUpReply {
        .signedIn
    }
}
