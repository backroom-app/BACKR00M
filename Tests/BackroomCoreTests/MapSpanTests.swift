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
}
