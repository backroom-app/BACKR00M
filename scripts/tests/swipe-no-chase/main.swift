import CoreGraphics
import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print(ok ? "ok   \(what)" : "FAIL \(what)")
    if !ok { failed = true }
}

let screen = CGRect(x: 0, y: 0, width: 390, height: 844)
let lane = BottomStack.Lane(minX: 21, maxX: 369, maxY: 697)

func measuredDotsRight(morph t: CGFloat, count: Int) -> CGFloat? {
    let button = CGRect(x: lane.maxX - 50, y: lane.maxY - 50, width: 50, height: 50)
    let seen = PageDotsPlacement.dotsButton(measured: button, morph: t, lane: lane)
    let spot = PageDotsPlacement.spot(container: screen, lane: lane, button: seen)
    guard spot.degrees > 0 else { return nil }
    return screen.minX + spot.center.x + PageDotsPlacement.turnedBounds(PageDotsPlacement.pillSize(count: count), degrees: spot.degrees).width / 2
}

for count in [2, 3] {
    var off: [Int] = []
    for step in 0...1000 {
        let t = CGFloat(step) / 1000
        let right = PageDotsPlacement.pillRight(container: screen, lane: lane, morph: t, count: count)
        let measured = measuredDotsRight(morph: t, count: count)
        if (right == nil) != (measured == nil) || abs((right ?? 0) - (measured ?? 0)) > 0.01 { off.append(step) }
    }
    check(off.isEmpty, "\(count) dots: the button knows where the dots end from the swipe alone, without waiting for them to be drawn (\(off.count) of 1001 points differ)")
}
check(PageDotsPlacement.pillRight(container: screen, lane: lane, morph: 0, count: 3) == nil, "on Library the dots lie flat and leave the button alone")

exit(failed ? 1 : 0)
