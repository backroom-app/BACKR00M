import Foundation
import Testing
@testable import BackroomCore

struct TrailFilterTests {
    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    private func fix(_ latitude: Double, _ longitude: Double, after seconds: TimeInterval,
                     accuracy: Double = 30, simulated: Bool = false) -> TrailFix {
        TrailFix(latitude: latitude, longitude: longitude, accuracy: accuracy, simulated: simulated,
                 at: start.addingTimeInterval(seconds))
    }

    @Test func keepsGoodFixesRoundedAndSpaced() {
        var filter = TrailFilter()
        let first = filter.take(fix(27.123456, -82.654321, after: 0))
        #expect(first == [TrailPoint(latitude: 27.123, longitude: -82.654, at: start)], "the first fix is kept, rounded to about 110 m")
        #expect(filter.take(fix(27.1236, -82.6544, after: 30)).isEmpty, "a fix in the same rounded spot adds nothing")
        let moved = filter.take(fix(27.130, -82.654, after: 60))
        #expect(moved.count == 1, "a fix 150 m or more away is kept")
    }

    @Test func dropsVagueAndSimulatedFixes() {
        var filter = TrailFilter()
        #expect(filter.take(fix(27.1, -82.6, after: 0, accuracy: 900)).isEmpty, "a fix vaguer than 500 m is never drawn")
        #expect(filter.take(fix(27.1, -82.6, after: 0, accuracy: -1)).isEmpty, "an invalid fix is never drawn")
        #expect(filter.take(fix(27.1, -82.6, after: 0, simulated: true)).isEmpty, "a fix made up by software is never drawn")
        #expect(filter.last == nil, "dropped fixes leave no trail")
    }

    @Test func aJumpNoTravelCouldMakeWaitsForASecondFix() {
        var filter = TrailFilter()
        _ = filter.take(fix(27.1, -82.6, after: 0))
        #expect(filter.take(fix(59.91, 10.75, after: 120)).isEmpty, "Florida to Oslo in two minutes is held back, not drawn")
        let back = filter.take(fix(27.11, -82.6, after: 240))
        #expect(back.count == 1 && back[0].latitude == 27.11, "the next real fix is drawn and the jump is forgotten")
        #expect(filter.take(fix(27.11, -82.6, after: 300)).isEmpty, "the forgotten jump never comes back")
    }

    @Test func aRealMoveIsConfirmedBySecondFix() {
        var filter = TrailFilter()
        _ = filter.take(fix(27.1, -82.6, after: 0))
        #expect(filter.take(fix(28.5, -81.4, after: 60)).isEmpty, "190 km in a minute waits")
        let confirmed = filter.take(fix(28.502, -81.4, after: 120))
        #expect(confirmed.map(\.latitude) == [28.5, 28.502], "a second fix near the jump confirms it and both are drawn")
    }

    @Test func aFlightAtAirlinerSpeedIsKept() {
        var filter = TrailFilter()
        _ = filter.take(fix(27.98, -82.53, after: 0))
        let london = filter.take(fix(51.47, -0.45, after: 8 * 3600))
        #expect(london.count == 1, "Tampa to London in eight hours is a flight, kept at once")
    }

    @Test func stayingPutMarksTimeEveryFewMinutes() {
        var filter = TrailFilter()
        _ = filter.take(fix(27.1, -82.6, after: 0))
        #expect(filter.stay(at: start.addingTimeInterval(60)) == nil, "a minute later is too soon to mark")
        let stay = filter.stay(at: start.addingTimeInterval(TrailFilter.heartbeat))
        #expect(stay == TrailPoint(latitude: 27.1, longitude: -82.6, at: start.addingTimeInterval(TrailFilter.heartbeat)), "still listening in the same spot marks the time there")
        var empty = TrailFilter()
        #expect(empty.stay(at: start) == nil, "with no fix yet nothing is marked")
    }
}
