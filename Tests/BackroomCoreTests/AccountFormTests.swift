import Foundation
import Testing
@testable import BackroomCore

struct AccountFormTests {
    @Test func passwordHintShowsWhatIsLeft() {
        #expect(PasswordRule.hint("") == "At least 6 characters", "the rule before typing")
        #expect(PasswordRule.hint("abc") == "3 more characters", "more left is plural")
        #expect(PasswordRule.hint("abcde") == "1 more character", "one left is singular")
        #expect(PasswordRule.hint("abcdef") == "Password is ready", "six is enough")
        #expect(PasswordRule.hint("      ") == "At least 6 characters", "spaces alone are not ready")
    }

    @Test func emailLooksLikeAnAddress() {
        #expect(AccountEmail.looksValid("a@b.co"), "a plain address")
        #expect(AccountEmail.looksValid("  a@b.co "), "spaces around are trimmed")
        #expect(!AccountEmail.looksValid("a@b"), "a domain needs a dot")
        #expect(!AccountEmail.looksValid("@b.co"), "a name before the @")
        #expect(!AccountEmail.looksValid("a b@c.co"), "no spaces inside")
        #expect(!AccountEmail.looksValid("a@@b.co"), "one @")
        #expect(!AccountEmail.looksValid("a@b."), "the domain can't end in a dot")
        #expect(AccountEmail.plain("  A@B.co\n") == "A@B.co", "trimmed, case kept")
    }

    @Test func fieldsGoInOrderAndTheLastSubmits() {
        #expect(AccountFlow.fields(usePassword: true) == [.email, .password], "email, then password")
        #expect(AccountFlow.fields(usePassword: false) == [.email], "the code flow has only the email")
        #expect(AccountFlow.next(after: .email, usePassword: true) == .password, "return on email moves to password")
        #expect(AccountFlow.next(after: .password, usePassword: true) == nil, "return on the password submits")
        #expect(AccountFlow.next(after: .email, usePassword: false) == nil, "return on email sends the code")

        #expect(AccountFlow.canSubmit(email: "a@b.co", password: "abcdef", usePassword: true, signingUp: true),
                "a good address and a long enough password can create the account")
        #expect(!AccountFlow.canSubmit(email: "a@b.co", password: "abc", usePassword: true, signingUp: true),
                "a short password can't create the account")
        #expect(AccountFlow.canSubmit(email: "a@b.co", password: "abc", usePassword: true, signingUp: false),
                "sign-in takes any password an older account may have")
        #expect(!AccountFlow.canSubmit(email: "a@b.co", password: "", usePassword: true, signingUp: false),
                "sign-in needs a password")
        #expect(!AccountFlow.canSubmit(email: "ab.co", password: "abcdef", usePassword: true, signingUp: true),
                "a bad address can't submit")
        #expect(AccountFlow.canSubmit(email: "a@b.co", password: "", usePassword: false, signingUp: true),
                "the code flow needs only the address")
    }

    @Test func signUpEitherSignsInOrAsksForTheCode() {
        #expect(SignUpReply.outcome(hasSession: true) == .signedIn, "with email confirmation off the account signs in at once")
        #expect(SignUpReply.outcome(hasSession: false) == .confirmEmail, "with it on the account waits for the email")
    }
}
