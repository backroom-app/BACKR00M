import Foundation
import Testing
@testable import BackroomCore

struct PausingClockTests {
    @Test func holdsStill() {
        var clock = PausingClock()
        #expect(abs(clock.time(at: 100) - 0) <= 0.0001, "a clock that never ran stays at zero")
        clock.run(true, at: 100)
        #expect(abs(clock.time(at: 103) - 3) <= 0.0001, "running counts the time on screen")
        clock.run(false, at: 105)
        #expect(abs(clock.time(at: 500) - 5) <= 0.0001, "paused, the tiles hold still however long the app is away")
        clock.run(true, at: 500)
        #expect(abs(clock.time(at: 500) - 5) <= 0.0001, "back on screen, they start where they stopped")
        #expect(abs(clock.time(at: 502) - 7) <= 0.0001, "and move on from there")
        clock.run(true, at: 501)
        #expect(abs(clock.time(at: 502) - 7) <= 0.0001, "running twice changes nothing")
        clock.run(false, at: 503)
        clock.run(false, at: 600)
        #expect(abs(clock.time(at: 700) - 8) <= 0.0001, "pausing twice changes nothing")
        clock.run(true, at: 50)
        #expect(abs(clock.time(at: 40) - 8) <= 0.0001, "a clock set back never runs the tiles backwards")
    }
}
