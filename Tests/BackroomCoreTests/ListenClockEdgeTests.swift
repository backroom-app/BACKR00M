import Foundation
import Testing
@testable import BackroomCore

struct ListenClockEdgeTests {
    @Test func jumpSizeDecidesListening() {
        var under = ListenClock(at: 0)
        under.played(to: 19.999)
        #expect(near(under.heard, 19.999, within: 0.0001), "a step just under 20 seconds is listening")

        var exact = ListenClock(at: 0)
        exact.played(to: 20)
        #expect(exact.heard == 0, "a jump of exactly 20 seconds is a seek, not listening")

        var over = ListenClock(at: 0)
        over.played(to: 20.001)
        #expect(over.heard == 0, "a jump just over 20 seconds is a seek, not listening")
    }

    @Test func zeroAndBackwardSteps() {
        var clock = ListenClock(at: 10)
        clock.played(to: 10)
        #expect(clock.heard == 0, "a step of zero adds nothing")
        clock.played(to: 9)
        #expect(clock.heard == 0, "a step backward adds nothing")
        clock.played(to: 11)
        #expect(clock.heard == 2, "listening continues from where the backward step landed")
    }
}
