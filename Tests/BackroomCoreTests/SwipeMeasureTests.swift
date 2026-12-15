import Testing
@testable import BackroomCore

struct SwipeMeasureTests {
    @Test func startsWhenANeighborShows() {
        #expect(SwipeMeasure.step(was: nil, now: 0) == .start, "a swipe toward Inbox starts the meter")
        #expect(SwipeMeasure.step(was: nil, now: 1) == .start, "a swipe toward Social starts the meter")
    }

    @Test func finishesWhenThePageSettles() {
        #expect(SwipeMeasure.step(was: 0, now: nil) == .finish, "landing or cancelling ends the meter")
    }

    @Test func keepsMeasuringMidSwipe() {
        #expect(SwipeMeasure.step(was: 0, now: 0) == .none, "the same swipe moving on is not a new one")
        #expect(SwipeMeasure.step(was: 0, now: 1) == .none, "swinging past keeps one measure")
        #expect(SwipeMeasure.step(was: nil, now: nil) == .none, "no swipe, nothing to measure")
    }
}
