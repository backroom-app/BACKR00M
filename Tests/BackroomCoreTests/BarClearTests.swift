import Foundation
import Testing
@testable import BackroomCore

struct BarClearTests {
    private let screen = CGRect(x: 0, y: 0, width: 440, height: 956)
    private let tab = CGRect(x: 0, y: 873, width: 440, height: 83)
    private let resting = CGRect(x: 21, y: 817, width: 398, height: 48)

    private func accessoryBottom(moving: CGRect, resting: CGRect) -> CGFloat? {
        let bar = BottomStack.clearOfBar(moving: moving, resting: resting, screen: screen)
        return BottomStack.lane(bar: bar, tabBar: tab, screen: screen, remembered: nil)?.maxY
    }

    @Test func aRisingBarNeverPassesTheAccessories() {
        let rising = CGRect(x: 21, y: 864.3, width: 398, height: 48)
        let bottom = accessoryBottom(moving: rising, resting: resting)
        #expect(bottom.map { $0 <= resting.minY } == true, "a song starts and the music bar slides up: the page dots and floating buttons already sit above where it stops, so a busy main thread never leaves them under it (owner, Dec 16: floating buttons overlap the music bar; got \(String(describing: bottom)))")
    }

    @Test func aFallingBarIsFollowedWhereItIsOnScreen() {
        let low = CGRect(x: 21, y: 879, width: 398, height: 48)
        let falling = CGRect(x: 21, y: 840, width: 398, height: 48)
        let bottom = accessoryBottom(moving: falling, resting: low)
        #expect(bottom.map { $0 <= falling.minY && $0 > falling.minY - 20 } == true, "a bar going down is followed where it is on screen, not where it will stop (got \(String(describing: bottom)))")
    }

    @Test func glassStillTakingShapeKeepsTheBarsPlace() {
        for shaping in [CGRect(x: 219, y: 817, width: 398, height: 48), CGRect(x: 393, y: 817, width: 50, height: 48),
                        CGRect(x: 195, y: 817, width: 50, height: 48)] {
            let bar = BottomStack.clearOfBar(moving: shaping, resting: resting, screen: screen)
            let lane = BottomStack.lane(bar: bar, tabBar: tab, screen: screen, remembered: nil)
            #expect(lane.map { $0.minX == resting.minX && $0.maxX == resting.maxX && $0.maxY <= resting.minY } == true,
                    "the bar's glass taking shape (read on the simulator: \(shaping)) never narrows the accessories or drops them onto the bar (got \(String(describing: lane)))")
        }
    }

    @Test func aBarAtRestIsItsOwnPlace() {
        #expect(BottomStack.clearOfBar(moving: resting, resting: resting, screen: screen) == resting)
        #expect(BottomStack.clearOfBar(moving: .null, resting: .null, screen: screen).isNull)
    }
}
