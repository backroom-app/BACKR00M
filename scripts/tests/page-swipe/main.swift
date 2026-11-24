import SwiftUI

var failures = 0
func expect(_ actual: Int, _ expected: Int, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}
func land(_ index: Int = 1, dragX: CGFloat, velocity: CGFloat = 0, armed: Bool = false) -> Int {
    PageSwipeLanding.target(index: index, count: 4, dragX: dragX, velocity: velocity,
                            armed: armed, caught: .none, rawDx: dragX, slideDirection: 0)
}
expect(land(dragX: -30, velocity: -900), 2, "a quick short flick left goes to the next page")
expect(land(dragX: 30, velocity: 900), 0, "a quick short flick right goes to the previous page")
expect(land(dragX: -80, velocity: 0, armed: true), 2, "a slow long drag past the mark goes to the next page")
expect(land(dragX: -30, velocity: -50), 1, "a slow short drag stays")
expect(land(dragX: -80, velocity: 900, armed: true), 1, "flicking back against the drag stays")
expect(land(3, dragX: -30, velocity: -900), 3, "the last page has nowhere to go")
expect(land(0, dragX: 30, velocity: 900), 0, "the first page has nowhere to go")
expect(PageSwipeLanding.target(index: 1, count: 4, dragX: -100, velocity: 0, armed: false, caught: .sliding, rawDx: 20, slideDirection: -1), 1,
       "pulling a caught slide back keeps the page")
expect(PageSwipeLanding.target(index: 1, count: 4, dragX: -100, velocity: 0, armed: false, caught: .sliding, rawDx: -20, slideDirection: -1), 2,
       "pushing a caught slide on lands the next page")
expect(PageSwipeLanding.target(index: 2, count: 4, dragX: -55, velocity: -616, armed: false, caught: .none,
                               rawDx: -55, slideDirection: 0, openingDx: 30), 2,
       "starting a swipe back then dragging the other way cancels it")
let t0 = Date()
let settling = PageSlide(from: -80, to: 0, start: t0, landsPage: false)
let live = settling.offset(at: t0.addingTimeInterval(0.05))
if !(live < -20 && live > -80) { print("FAIL a page springing back is caught where it is: got \(live)"); failures += 1 }
if settling.moving(at: t0.addingTimeInterval(1)) { print("FAIL a finished spring back is not caught"); failures += 1 }
expect(PageSwipeLanding.target(index: 1, count: 4, dragX: -20, velocity: 900, armed: false, caught: .settling,
                               rawDx: 40, slideDirection: 0, openingDx: 40), 0,
       "a fast swipe back caught while the page springs back goes to the previous page")
expect(PageSwipeLanding.target(index: 1, count: 4, dragX: -50, velocity: -900, armed: true, caught: .settling,
                               rawDx: -30, slideDirection: 0, openingDx: -30), 2,
       "a fast swipe on caught while the page springs back goes to the next page")
expect(PageSwipeLanding.target(index: 1, count: 4, dragX: -40, velocity: 50, armed: false, caught: .settling,
                               rawDx: 20, slideDirection: 0, openingDx: 20), 1,
       "a slow small touch on a page springing back stays")
var drag = PageSwipeDrag()
let start = Date()
_ = drag.changed(-20, index: 1, count: 4, now: start)
expect(drag.ended(velocity: -50, index: 1, count: 4, now: start).target, 1, "a slow short drag stays (ping pong setup)")
_ = drag.changed(10, index: 1, count: 4, now: start.addingTimeInterval(0.03))
if !(drag.dragX < 10) { print("FAIL the next drag starts where the springing page is, not at the finger: dragX \(drag.dragX)"); failures += 1 }
_ = drag.changed(40, index: 1, count: 4, now: start.addingTimeInterval(0.06))
expect(drag.ended(velocity: 900, index: 1, count: 4, now: start.addingTimeInterval(0.06)).target, 0,
       "ping pong: a fast swipe back while the page springs back lands the previous page")
var forward = PageSwipeDrag()
_ = forward.changed(-30, index: 1, count: 4, now: start)
expect(forward.ended(velocity: -900, index: 1, count: 4, now: start).target, 2, "a flick left lands the next page")
_ = forward.changed(20, index: 1, count: 4, now: start.addingTimeInterval(0.05))
expect(forward.ended(velocity: 600, index: 1, count: 4, now: start.addingTimeInterval(0.05)).target, 1,
       "ping pong: catching that slide and flicking back keeps the page")
if failures > 0 { exit(1) }
print("page-swipe: ok")
