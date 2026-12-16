import Foundation
import Testing
@testable import BackroomCore

struct EmailCodeTests {
    @Test func digitsAndBoxes() {
        #expect(EmailCode.shortest == 6, "the shortest code Supabase sends is 6 digits")
        #expect(EmailCode.longest == 10, "the longest code Supabase sends is 10 digits")

        #expect(EmailCode.digits(in: "12a3 4-5") == "12345", "only digits are kept")
        #expect(EmailCode.digits(in: "1234567890") == "1234567890", "a 10-digit code is kept whole")
        #expect(EmailCode.digits(in: "12345678") == "12345678", "an 8-digit code is kept whole")
        #expect(EmailCode.digits(in: "123456789012") == "1234567890", "more than 10 digits are cut to 10")
        #expect(EmailCode.digits(in: "\u{0661}\u{0662}\u{0663}\u{0664}\u{0665}\u{0666}") == "123456", "digits from another script count")
        #expect(EmailCode.digits(in: "") == "", "nothing typed keeps nothing")

        #expect(EmailCode.canSubmit("12345") == false, "5 digits can't be sent")
        #expect(EmailCode.canSubmit("123456"), "6 digits can be sent")
        #expect(EmailCode.canSubmit("12345678"), "8 digits can be sent")
        #expect(EmailCode.canSubmit("1234567890"), "10 digits can be sent")
        #expect(EmailCode.canSubmit("") == false, "an empty code can't be sent")
        #expect(EmailCode.canSubmit("12345678901") == false, "11 digits can't be sent")
        #expect(EmailCode.digits(in: "12345678901") == "1234567890", "an 11th digit is cut off")

        #expect(EmailCode.submits(from: "12345", to: "123456") == false, "typing the 6th digit waits, the code may be longer")
        #expect(EmailCode.submits(from: "1234567", to: "12345678") == false, "typing the 8th digit waits")
        #expect(EmailCode.submits(from: "123456789", to: "1234567890"), "typing the 10th digit sends the code")
        #expect(EmailCode.submits(from: "", to: "123456"), "a 6-digit code filled in at once is sent")
        #expect(EmailCode.submits(from: "", to: "12345678"), "an 8-digit code filled in at once is sent")
        #expect(EmailCode.submits(from: "", to: "1234567890"), "a 10-digit code filled in at once is sent")
        #expect(EmailCode.submits(from: "", to: "123 456"), "a pasted code with a space is sent")
        #expect(EmailCode.submits(from: "", to: "1234-5678"), "a pasted code with a dash is sent")
        #expect(EmailCode.submits(from: "12", to: "123456"), "pasting the rest of a code sends it")
        #expect(EmailCode.submits(from: "", to: "12345") == false, "a 5-digit paste is not sent")
        #expect(EmailCode.submits(from: "", to: "12345678901") == false, "an 11-digit paste is not a code")
        #expect(EmailCode.submits(from: "12345678901", to: "1234567890") == false, "cutting a long paste to 10 does not send it")
        #expect(EmailCode.submits(from: "", to: "Code 123456 lasts 10 min") == false, "a pasted sentence is not sent")
        #expect(EmailCode.submits(from: "1234567", to: "123456") == false, "deleting a digit sends nothing")
        #expect(EmailCode.submits(from: "123456", to: "") == false, "clearing the code sends nothing")
        #expect(EmailCode.submits(from: "123456", to: "123456a") == false, "a typed letter sends nothing")

        #expect(EmailCode.digits(in: "123456123456") == "123456", "a 6-digit code filled in twice is kept once")
        #expect(EmailCode.digits(in: "1234567812345678") == "12345678", "an 8-digit code filled in twice is kept once")
        #expect(EmailCode.digits(in: "12345678901234567890") == "1234567890", "a 10-digit code filled in twice is kept once")
        #expect(EmailCode.digits(in: "123456123457") == "1234561234", "12 digits that are not one code twice are cut to 10")
        #expect(EmailCode.submits(from: "", to: "123456123456"), "a 6-digit code filled in twice is sent")
        #expect(EmailCode.submits(from: "", to: "1234567890 1234567890"), "a 10-digit code filled in twice is sent")
        #expect(EmailCode.submits(from: "", to: "123456123457") == false, "12 digits that are not one code twice are not sent")

        #expect(EmailCode.boxes(for: "") == 6, "6 boxes before anything is typed")
        #expect(EmailCode.boxes(for: "123") == 6, "6 boxes while typing the first digits")
        #expect(EmailCode.boxes(for: "123456") == 6, "6 full boxes at 6 digits")
        #expect(EmailCode.boxes(for: "1234567") == 7, "a 7th digit adds a box")
        #expect(EmailCode.boxes(for: "1234567890") == 10, "10 boxes at 10 digits")
    }

    @Test func pasteOfTwoDigitsThatCompletesACodeSubmits() {
        #expect(EmailCode.submits(from: "1234", to: "123456"), "pasting two digits that complete a 6-digit code sends it")
        #expect(EmailCode.submits(from: "123456", to: "12345678"), "pasting two digits that make an 8-digit code sends it")
    }

    @Test func typingOneDigitWaits() {
        #expect(!EmailCode.submits(from: "12345", to: "123456"), "typing one digit to reach 6 waits")
        #expect(!EmailCode.submits(from: "1234567", to: "12345678"), "typing one digit to reach 8 waits")
    }

    @Test func pasteOfThreeDigitsSubmits() {
        #expect(EmailCode.submits(from: "123", to: "123456"), "pasting three digits that complete a code sends it")
    }
}
