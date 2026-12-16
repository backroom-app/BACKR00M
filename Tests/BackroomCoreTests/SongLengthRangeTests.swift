import Foundation
import Testing
@testable import BackroomCore

struct SongLengthRangeTests {
    @Test func ranges() {
        #expect(SongLength.text(200) == "3:20", "a normal song")
        #expect(SongLength.clock(3725) == "1:02:05", "an hour-long song")
        #expect(SongLength.clock(-3) == "0:00", "a negative play time")
        #expect(SongLength.text(0) == nil, "no length")
        #expect(SongLength.text(-5) == nil, "a negative length")
        #expect(SongLength.text(.nan) == nil, "a length that is not a number")
        #expect(SongLength.text(.infinity) == nil, "an endless length")
        #expect(SongLength.text(10_000_001) == nil, "a length of more than 115 days")
        #expect(SongLength.clock(9.3e18) == "0:00", "a play time too big for a whole number")
        #expect(SongLength.text(Double(Int.max)) == nil, "a length at the whole-number limit")
        #expect(SongLength.text(4.7e18) == nil, "half the whole-number limit")
    }
}
