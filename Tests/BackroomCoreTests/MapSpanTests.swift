import Foundation
import Testing
@testable import BackroomCore

struct MapSpanTests {
    private static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()

    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func theBarEndsRightNow() {
        for span in MapSpan.allCases {
            #expect(span.interval(now: now, earliest: now.addingTimeInterval(-900 * 86_400), calendar: Self.calendar).end == now,
                    "\(span) ends at this moment")
        }
        #expect(MapSpan.standard == .month, "the map opens on the past month")
    }

    @Test func spansReachBackAsNamed() {
        let earliest = now.addingTimeInterval(-900 * 86_400)
        let month = MapSpan.month.interval(now: now, earliest: earliest, calendar: Self.calendar)
        #expect(month.start == Self.calendar.date(byAdding: .month, value: -1, to: now), "past month")
        let year = MapSpan.year.interval(now: now, earliest: earliest, calendar: Self.calendar)
        #expect(year.start == Self.calendar.date(byAdding: .year, value: -1, to: now), "past year")
        #expect(MapSpan.all.interval(now: now, earliest: earliest, calendar: Self.calendar).start == earliest, "all time starts at the first point")
        #expect(MapSpan.all.interval(now: now, earliest: nil, calendar: Self.calendar).start == now, "all time with nothing recorded is empty")
    }

    @Test func scrubberCutsFromEitherEnd() {
        let range = DateInterval(start: now.addingTimeInterval(-100), end: now)
        var scrub = MapScrub()
        #expect(scrub.cut(range) == range && scrub.isFull, "the bar starts whole")
        scrub.drag(.end, to: 0.5)
        #expect(scrub.cut(range) == DateInterval(start: range.start, end: now.addingTimeInterval(-50)), "dragging the end undraws from the finish")
        scrub.drag(.start, to: 0.25)
        #expect(scrub.cut(range).start == now.addingTimeInterval(-75), "dragging the start undraws from the start")
        scrub.drag(.start, to: 0.9)
        #expect(scrub.start <= scrub.end - MapScrub.smallest, "the start never passes the end")
        scrub.drag(.end, to: 7)
        #expect(scrub.end == 1, "the end stops at now")
        scrub.drag(.start, to: -3)
        #expect(scrub.start == 0, "the start stops at the range's beginning")
    }
}
