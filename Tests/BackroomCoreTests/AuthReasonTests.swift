import Foundation
import Testing
@testable import BackroomCore

struct AuthReasonTests {
    private func reason(_ json: String, status: Int) -> AuthReason {
        AuthReason.of(status: status, body: Data(json.utf8))
    }

    @Test func supabaseCodesBecomePlainReasons() {
        #expect(reason(#"{"code":422,"error_code":"weak_password","msg":"Password should be at least 6 characters.","weak_password":{"reasons":["length"]}}"#, status: 422)
                == .passwordTooShort(6), "the server's minimum is read from its own words")
        #expect(reason(#"{"code":"weak_password","message":"Password should be at least 8 characters."}"#, status: 422)
                == .passwordTooShort(8), "the newer body shape with a string code reads too")
        #expect(reason(#"{"code":422,"error_code":"user_already_exists","msg":"User already registered"}"#, status: 422) == .alreadyRegistered)
        #expect(reason(#"{"error_code":"email_exists"}"#, status: 422) == .alreadyRegistered)
        #expect(reason(#"{"msg":"User already registered"}"#, status: 422) == .alreadyRegistered, "the words alone still say it")
        #expect(reason(#"{"error_code":"invalid_credentials"}"#, status: 400) == .wrongPassword)
        #expect(reason(#"{"error_code":"email_not_confirmed"}"#, status: 400) == .notConfirmed)
        #expect(reason(#"{"error_code":"otp_expired"}"#, status: 403) == .codeExpired)
        #expect(reason(#"{"error_code":"over_email_send_rate_limit"}"#, status: 429) == .rateLimited)
        #expect(reason("", status: 429) == .rateLimited)
        #expect(reason(#"{"error_code":"email_address_invalid"}"#, status: 400) == .invalidEmail)
        #expect(reason(#"{"error_code":"signup_disabled"}"#, status: 422) == .signupsOff)
        #expect(reason("<html>bad gateway</html>", status: 502) == .server(502), "anything else names the server's answer, never a bare try again")
        #expect(reason(#"{"error_code":"weak_password","msg":"Password is known to be weak","weak_password":{"reasons":["pwned"]}}"#, status: 422)
                == .passwordKnown, "a password on a breach list asks for another one")
        #expect(reason(#"{"error_code":"weak_password","weak_password":{"reasons":["characters"]}}"#, status: 422)
                == .passwordNeedsMix, "a password missing letters, numbers or symbols says so")
        #expect(reason(#"{"error_code":"same_password"}"#, status: 422) == .samePassword, "a new password like the old one says so")
    }

    @Test func thePasswordRuleMatchesTheServer() {
        #expect(PasswordRule.minLength == 6, "Supabase Auth's minimum on the live project (auth log, Dec 16)")
        #expect(!PasswordRule.isReady("abcde") && PasswordRule.isReady("abcdef"))
        #expect(PasswordRule.left("abc") == 3 && PasswordRule.left("abcdefgh") == 0)
        #expect(!PasswordRule.isReady("      "), "spaces alone are not a password")
    }
}
