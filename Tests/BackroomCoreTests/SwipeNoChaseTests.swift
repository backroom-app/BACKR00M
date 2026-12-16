import Foundation
import Testing
@testable import BackroomCore

struct SwipeNoChaseTests {
    @Test func accessoriesFollowOnlyTheLane() {
        let screen = CGRect(x: 0, y: 0, width: 390, height: 844)
        let lane = BottomStack.Lane(minX: 21, maxX: 369, maxY: 697)
        let before = BottomStack.insets(lane: lane, page: screen)

        for dy in stride(from: -80.0, through: 80.0, by: 10.0) {
            let moved = BottomStack.Lane(minX: lane.minX, maxX: lane.maxX, maxY: lane.maxY + CGFloat(dy))
            let after = BottomStack.insets(lane: moved, page: screen)
            #expect(before.flatMap { b in after.map { abs((b.bottom - $0.bottom) - CGFloat(dy)) <= 0.001 } } == true, "a bar accessory moves exactly as far up or down as the music bar's lane (\(dy) points)")
            #expect(after?.leading == before?.leading && after?.trailing == before?.trailing, "a bar accessory keeps the bar's width when the lane only moves up or down (\(dy) points)")
        }
        let narrow = BottomStack.Lane(minX: 90, maxX: 300, maxY: 753)
        let small = BottomStack.insets(lane: narrow, page: screen)
        #expect(small.map { screen.width - $0.leading - $0.trailing } == 210, "a bar accessory is exactly as wide as the shrunk music bar")
        #expect(small?.leading == 90, "and starts at its left edge")
    }
}
