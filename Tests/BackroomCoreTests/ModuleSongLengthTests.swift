import Foundation
import Testing
@testable import BackroomCore

struct ModuleSongLengthTests {
    private func number(_ value: Double) -> NSNumber { NSNumber(value: value) }

    @Test func reported() {
        #expect(SongLength.reported(seconds: number(200), milliseconds: nil) == 200, "a length in seconds")
        #expect(SongLength.reported(seconds: nil, milliseconds: number(200_000)) == 200, "a length in milliseconds")
        #expect(SongLength.reported(seconds: number(200), milliseconds: number(90_000)) == 200, "seconds come first")
        #expect(SongLength.reported(seconds: nil, milliseconds: nil) == nil, "no length")
        #expect(SongLength.reported(seconds: "200", milliseconds: nil) == nil, "a length written as text")
        #expect(SongLength.reported(seconds: number(.nan), milliseconds: nil) == nil, "a length that is not a number")
        #expect(SongLength.reported(seconds: number(.infinity), milliseconds: nil) == nil, "an endless length")
        #expect(SongLength.reported(seconds: number(-.infinity), milliseconds: nil) == nil, "a negative endless length")
        #expect(SongLength.reported(seconds: number(1e300), milliseconds: nil) == nil, "a length too big for a whole number")
        #expect(SongLength.reported(seconds: number(9.3e18), milliseconds: nil) == nil, "a length just past the whole-number limit")
        #expect(SongLength.reported(seconds: number(-5), milliseconds: nil) == nil, "a negative length")
        #expect(SongLength.reported(seconds: nil, milliseconds: number(1e22)) == nil, "milliseconds too big for a whole number")
        #expect(SongLength.reported(seconds: nil, milliseconds: number(.nan)) == nil, "milliseconds that are not a number")
        #expect(SongLength.reported(seconds: number(.nan), milliseconds: number(200_000)) == 200,
                "a bad length in seconds falls back to the milliseconds")
    }
}
