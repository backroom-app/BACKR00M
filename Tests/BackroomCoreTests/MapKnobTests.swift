import Foundation
import Testing
@testable import BackroomCore

struct MapKnobTests {
    private static let now = Date(timeIntervalSince1970: 2_000_000_000)
    private static let day = 86_400.0

    private static func range(days: Double) -> DateInterval {
        DateInterval(start: now.addingTimeInterval(-days * day), end: now)
    }

    @Test func theKnobPicksHowFarBackAndTheTrailRunsToNow() {
        let year = Self.range(days: 400)
        var scrub = MapScrub()
        #expect(scrub.cut(year) == year, "with the knob at the left end the whole bar shows")
        scrub.drag(.start, to: 0.25)
        #expect(scrub.cut(year) == DateInterval(start: Self.now.addingTimeInterval(-300 * Self.day), end: Self.now),
                "the knob a quarter along shows from that time up to now")
        scrub.drag(.start, to: -2)
        #expect(scrub.cut(year) == year, "the knob stops at the bar's left end")
    }

    @Test func theKnobAtNowStillShowsTheLastDay() {
        let year = Self.range(days: 400)
        var scrub = MapScrub()
        scrub.drag(.start, to: 1)
        #expect(scrub.cut(year) == DateInterval(start: Self.now.addingTimeInterval(-Self.day), end: Self.now),
                "the knob dragged to now shows the last day, whatever the bar covers")
        scrub.drag(.start, to: 9)
        #expect(scrub.cut(Self.range(days: 3000)).duration == Self.day, "an All Time bar keeps one day too")
        #expect(scrub.cut(Self.range(days: 0.5)) == Self.range(days: 0.5), "a bar shorter than a day shows whole")
    }
}
