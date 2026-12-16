import Foundation

enum AuthReason: Equatable, Sendable {
    case wrongPassword
    case codeExpired
    case passwordTooShort(Int)
    case passwordKnown
    case passwordNeedsMix
    case samePassword
    case alreadyRegistered
    case notConfirmed
    case rateLimited
    case invalidEmail
    case signupsOff
    case server(Int)

    private struct Body: Decodable {
        let code: String?
        let errorCode: String?
        let words: String?
        let reasons: [String]

        enum Keys: String, CodingKey {
            case code, msg, message, error, error_code, error_description, weak_password
        }

        private struct Weak: Decodable { let reasons: [String]? }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: Keys.self)
            code = try? c.decode(String.self, forKey: .code)
            errorCode = try? c.decode(String.self, forKey: .error_code)
            words = [Keys.msg, .message, .error_description, .error].lazy
                .compactMap { try? c.decode(String.self, forKey: $0) }.first
            reasons = (try? c.decode(Weak.self, forKey: .weak_password))?.reasons ?? []
        }
    }

    static func of(status: Int, body: Data) -> AuthReason {
        let parsed = try? JSONDecoder().decode(Body.self, from: body)
        let code = parsed?.errorCode ?? parsed?.code
        let words = parsed?.words?.lowercased() ?? ""
        switch code {
        case "invalid_credentials": return .wrongPassword
        case "otp_expired": return .codeExpired
        case "weak_password":
            let reasons = parsed?.reasons ?? []
            if reasons.contains("pwned") { return .passwordKnown }
            if reasons.contains("characters") { return .passwordNeedsMix }
            return .passwordTooShort(minimum(in: words))
        case "same_password": return .samePassword
        case "user_already_exists", "email_exists": return .alreadyRegistered
        case "email_not_confirmed": return .notConfirmed
        case "over_request_rate_limit", "over_email_send_rate_limit", "over_sms_send_rate_limit": return .rateLimited
        case "email_address_invalid", "email_address_not_authorized": return .invalidEmail
        case "signup_disabled", "email_provider_disabled": return .signupsOff
        default: break
        }
        if status == 429 { return .rateLimited }
        if words.contains("already registered") { return .alreadyRegistered }
        if words.contains("password should be at least") { return .passwordTooShort(minimum(in: words)) }
        if words.contains("email not confirmed") { return .notConfirmed }
        if words.contains("invalid login credentials") { return .wrongPassword }
        return .server(status)
    }

    private static func minimum(in words: String) -> Int {
        guard let range = words.range(of: #"at least (\d+)"#, options: .regularExpression) else { return PasswordRule.minLength }
        return Int(words[range].filter(\.isNumber)) ?? PasswordRule.minLength
    }
}

enum PasswordRule {
    static let minLength = 6

    static func left(_ password: String) -> Int {
        max(minLength - password.count, 0)
    }

    static func isReady(_ password: String) -> Bool {
        left(password) == 0 && !password.allSatisfy(\.isWhitespace)
    }
}
