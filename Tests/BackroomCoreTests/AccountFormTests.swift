import Foundation
import Testing
@testable import BackroomCore

struct AccountFormTests {
    @Test func everyServerAnswerHasPlainWords() {
        let exists = AuthProblem.of(status: 422, code: "user_already_exists", mode: .signUp)
        #expect(exists == .accountExists, "an address already signed up is its own problem")
        #expect(exists.offersSignIn, "an address already signed up offers Sign In instead")
        #expect(exists.message.text == "There's already an account with this email.", "it says so plainly")
        #expect(AuthProblem.of(status: 422, code: "email_exists", mode: .signUp) == .accountExists,
                "the older code for the same answer reads the same")

        #expect(AuthProblem.of(status: 422, code: "weak_password", reasons: ["length"], mode: .signUp) == .passwordTooShort,
                "a short password says how long it must be")
        #expect(AuthProblem.passwordTooShort.message.text == "Use at least 6 characters for your password.",
                "the length is the rule's own")
        #expect(AuthProblem.of(status: 422, code: "weak_password", reasons: ["pwned"], mode: .signUp) == .passwordKnown,
                "a password found in a breach list asks for another one")
        #expect(AuthProblem.of(status: 422, code: "weak_password", reasons: ["characters"], mode: .signUp) == .passwordNeedsMix,
                "a password missing letters, numbers or symbols says so")
        #expect(AuthProblem.of(status: 422, code: "weak_password", mode: .signUp) == .passwordTooShort,
                "a weak password with no reasons is the length rule")

        #expect(AuthProblem.of(status: 400, code: "invalid_credentials", mode: .signIn) == .wrongPassword,
                "wrong email or password")
        #expect(AuthProblem.wrongPassword.offersReset, "a wrong password offers Forgot Password")
        #expect(AuthProblem.of(status: 400, code: "email_not_confirmed", mode: .signIn) == .emailNotConfirmed,
                "an unconfirmed address says to confirm it")
        #expect(AuthProblem.of(status: 400, code: "email_address_invalid", mode: .signUp) == .invalidEmail,
                "a bad address says so")
        #expect(AuthProblem.of(status: 400, code: "validation_failed", mode: .signUp) == .invalidEmail,
                "the server's format check is a bad address")
        #expect(AuthProblem.of(status: 422, code: "signup_disabled", mode: .signUp) == .signUpsClosed,
                "closed sign-ups say so")
        #expect(AuthProblem.of(status: 429, code: "over_email_send_rate_limit", mode: .reset) == .tooManyEmails,
                "too many emails says to wait")
        #expect(AuthProblem.of(status: 429, code: nil, mode: .signIn) == .tooManyTries,
                "any 429 says to wait")
        #expect(AuthProblem.of(status: 403, code: "otp_expired", mode: .signIn) == .codeExpired,
                "an old code says to send a new one")
        #expect(AuthProblem.of(status: 422, code: "same_password", mode: .newPassword) == .samePassword,
                "a new password like the old one says so")
        #expect(AuthProblem.of(status: 400, code: "email_address_not_authorized", mode: .reset) == .emailNotSent,
                "an email the server can't send says so")
        #expect(AuthProblem.of(status: nil, code: nil, offline: true, mode: .signUp) == .offline,
                "no connection says you're offline")

        #expect(AuthProblem.of(status: 500, code: "unexpected_failure", mode: .signUp) == .other(.signUp),
                "an unknown answer falls back to the action's own words")
        #expect(AuthProblem.other(.signUp).message.text == "Couldn't create the account. Try again.",
                "the fallback names the action")
        #expect(AuthProblem.other(.reset).message.text == "Couldn't send the email. Try again.",
                "the reset fallback names the email")
        #expect(AuthProblem.of(status: 400, code: nil, mode: .signIn) == .wrongPassword,
                "a plain 400 on sign-in is a wrong password")
        #expect(!AuthProblem.wrongPassword.offersSignIn, "only an existing account offers Sign In")
    }

    @Test func passwordRuleShowsWhatIsLeft() {
        #expect(PasswordRule.shortest == 6, "Supabase's minimum password length")
        #expect(PasswordRule.state("") == .empty, "nothing typed")
        #expect(PasswordRule.state("abc") == .short(left: 3), "three to go")
        #expect(PasswordRule.state("abcde") == .short(left: 1), "one to go")
        #expect(PasswordRule.state("abcdef") == .ready, "six is enough")
        #expect(PasswordRule.state("abcdefghij") == .ready, "longer is fine")
        #expect(PasswordRule.state("ab   ") == .short(left: 1), "spaces count, as on the server")
        #expect(PasswordRule.State.short(left: 1).hint == "1 more character", "one left is singular")
        #expect(PasswordRule.State.short(left: 3).hint == "3 more characters", "more left is plural")
        #expect(PasswordRule.State.empty.hint == "At least 6 characters", "the rule before typing")
        #expect(PasswordRule.State.ready.hint == "At least 6 characters", "the rule stays put when met")
        #expect(PasswordRule.State.ready.met && !PasswordRule.State.empty.met, "only ready is met")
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

        #expect(AccountFlow.canSubmit(email: "a@b.co", password: "abcdef", usePassword: true, mode: .signUp),
                "a good address and a long enough password can create the account")
        #expect(!AccountFlow.canSubmit(email: "a@b.co", password: "abc", usePassword: true, mode: .signUp),
                "a short password can't create the account")
        #expect(AccountFlow.canSubmit(email: "a@b.co", password: "abc", usePassword: true, mode: .signIn),
                "sign-in takes any password an older account may have")
        #expect(!AccountFlow.canSubmit(email: "a@b.co", password: "", usePassword: true, mode: .signIn),
                "sign-in needs a password")
        #expect(!AccountFlow.canSubmit(email: "ab.co", password: "abcdef", usePassword: true, mode: .signUp),
                "a bad address can't submit")
        #expect(AccountFlow.canSubmit(email: "a@b.co", password: "", usePassword: false, mode: .signUp),
                "the code flow needs only the address")
    }

    @Test func signUpEitherSignsInOrAsksForTheCode() {
        #expect(SignUpReply.outcome(hasSession: true) == .signedIn, "with email confirmation off the account signs in at once")
        #expect(SignUpReply.outcome(hasSession: false) == .confirmEmail, "with it on the account waits for the email")
    }
}
