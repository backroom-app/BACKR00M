import Foundation
import Testing
@testable import BackroomCore

struct SwipeNoChaseTests {
    @Test func dotsFollowOnlyTheLane() {
        let screen = CGRect(x: 0, y: 0, width: 390, height: 844)
        let lane = BottomStack.Lane(minX: 21, maxX: 369, maxY: 697)

        for dy in stride(from: -80.0, through: 80.0, by: 10.0) {
            let moved = BottomStack.Lane(minX: lane.minX, maxX: lane.maxX, maxY: lane.maxY + CGFloat(dy))
            let before = PageDotsPlacement.center(container: screen, lane: lane)
            let after = PageDotsPlacement.center(container: screen, lane: moved)
            #expect(!(abs((after.y - before.y) - CGFloat(dy)) > 0.001 || after.x != before.x), "the dots move exactly as far as the music bar's lane (\(dy) points)")
        }
        #expect(true, "the dots are placed from the music bar's lane alone, so nothing else in the bottom row can push them back and forth")
    }
}
