import Foundation
import Testing
@testable import BackroomCore

struct EmailCodePasteTests {
    @Test func pasteOfTwoDigitsThatCompletesACodeSubmits() {
        #expect(EmailCode.submits(from: "1234", to: "123456"), "pasting two digits that complete a 6-digit code sends it")
        #expect(EmailCode.submits(from: "123456", to: "12345678"), "pasting two digits that make an 8-digit code sends it")
    }

    @Test func typingOneDigitWaits() {
        #expect(EmailCode.submits(from: "12345", to: "123456") == false, "typing one digit to reach 6 waits")
        #expect(EmailCode.submits(from: "1234567", to: "12345678") == false, "typing one digit to reach 8 waits")
    }

    @Test func pasteOfThreeDigitsSubmits() {
        #expect(EmailCode.submits(from: "123", to: "123456"), "pasting three digits that complete a code sends it")
    }
}
