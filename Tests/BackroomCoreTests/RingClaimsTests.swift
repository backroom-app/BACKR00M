import Foundation
import Testing
@testable import BackroomCore

struct RingClaimsTests {
    @Test func onlyOneRingDrawsAtOnce() {
        var claims = RingClaims()
        claims.claim(1, at: .bar)
        claims.claim(2, at: .row)
        #expect(claims.shows(2), "the tapped row's ring does not draw")
        #expect(!claims.shows(1), "the music bar draws a second ring beside the row's")
        claims.claim(3, at: .row)
        #expect(claims.shows(2) && !claims.shows(3), "two rows draw a ring for the same song")
        claims.release(2)
        #expect(claims.shows(3) && !claims.shows(1), "the ring does not move to the row still on screen")
        claims.release(3)
        #expect(claims.shows(1), "the music bar does not take the ring back when no row shows it")
        #expect(claims.rows == 0, "rows that left the screen are still counted")
    }

    @Test func aRingNeverDrawsWithoutAClaim() {
        var claims = RingClaims()
        #expect(!claims.shows(7), "a ring with no claim draws")
        claims.claim(7, at: .bar)
        claims.claim(8, at: .bar)
        #expect(claims.shows(7) && !claims.shows(8), "two music bar rings draw at once")
    }
}
