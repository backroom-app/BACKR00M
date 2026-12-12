import Foundation
import Testing
@testable import BackroomCore

struct BarMotionTests {
    @Test func theRowMovesWithTheBarsOwnSpring() {
        let spring = BarMotion.spring(mass: 3, stiffness: 1000, damping: 500, velocity: 0)
        #expect(BarMotion.following(spring, inheritedSeconds: 0.5) == spring, "the music bar shrinks on a spring: the row uses that spring, not a time picked by eye (owner, Dec 12: the buttons don't move with the music bar, they overlap sometimes)")
    }

    @Test func theRowMovesOnTheBarsOwnCurve() {
        let curve = BarMotion.curve(x1: 0.25, y1: 0.1, x2: 0.25, y2: 1, seconds: 0.35)
        #expect(BarMotion.following(curve, inheritedSeconds: 0) == curve, "a timed move keeps its curve and length")
        let instant = BarMotion.curve(x1: 0.25, y1: 0.1, x2: 0.25, y2: 1, seconds: 0)
        #expect(BarMotion.following(instant, inheritedSeconds: 0.4) == .curve(x1: 0.42, y1: 0, x2: 0.58, y2: 1, seconds: 0.4), "a curve with no length falls back to the animation the bar is moving in")
    }

    @Test func insideAnAnimationWithNothingOnTheLayer() {
        #expect(BarMotion.following(nil, inheritedSeconds: 0.25) == .curve(x1: 0.42, y1: 0, x2: 0.58, y2: 1, seconds: 0.25), "the bar moves inside an animation block: the row takes its length on the system ease in and out")
    }

    @Test func nothingFoundIsTheSystemEase() {
        #expect(BarMotion.following(nil, inheritedSeconds: 0) == .system)
    }
}
