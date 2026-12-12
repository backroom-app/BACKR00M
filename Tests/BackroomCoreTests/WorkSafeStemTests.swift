import Foundation
import Testing
@testable import BackroomCore

struct WorkSafeStemTests {
    @Test func threeLetterStemWithSuffixIsRecognized() {
        #expect(WorkSafeWords.kind(of: "asses") == .profanity, "ass plus es is still profanity")
        #expect(WorkSafeWords.kind(of: "sexy") == .sexual, "sexy is listed whole")
        #expect(WorkSafeWords.kind(of: "guns") == .violence, "a three-letter stem plus s is still violence")
        #expect(WorkSafeWords.kind(of: "killer") == .violence, "a four-letter word listed whole is found")
        #expect(WorkSafeWords.kind(of: "weeds") == .drugs, "a four-letter stem plus s is still drugs")
    }
}
