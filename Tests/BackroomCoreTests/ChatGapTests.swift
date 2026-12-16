import Foundation
import Testing
@testable import BackroomCore

struct ChatGapTests {
    @Test func senderChangeDoublesTheGap() {
        #expect(ChatGap.above(fromMe: true, after: false, gap: 6) == 12, "my message after theirs sits twice the gap below it")
        #expect(ChatGap.above(fromMe: false, after: true, gap: 6) == 12, "their message after mine sits twice the gap below it")
    }

    @Test func sameSenderKeepsTheGap() {
        #expect(ChatGap.above(fromMe: true, after: true, gap: 6) == 6, "two of my messages keep the usual gap")
        #expect(ChatGap.above(fromMe: false, after: false, gap: 6) == 6, "two of their messages keep the usual gap")
    }

    @Test func firstMessageHasNoGap() {
        #expect(ChatGap.above(fromMe: true, after: nil, gap: 6) == 0, "the first message has nothing above it to keep apart from")
    }
}
