import SwiftUI

var failures = 0
func expect(_ actual: Int, _ expected: Int, _ name: String) {
    if actual != expected { print("FAIL \(name): got \(actual), expected \(expected)"); failures += 1 }
}
func land(_ index: Int = 1, dragX: CGFloat, velocity: CGFloat = 0, armed: Bool = false) -> Int {
    PageSwipeLanding.target(index: index, count: 4, dragX: dragX, velocity: velocity,
                            armed: armed, caught: false, rawDx: dragX, slideDirection: 0)
}
expect(land(dragX: -30, velocity: -900), 2, "a quick short flick left goes to the next page")
expect(land(dragX: 30, velocity: 900), 0, "a quick short flick right goes to the previous page")
expect(land(dragX: -80, velocity: 0, armed: true), 2, "a slow long drag past the mark goes to the next page")
expect(land(dragX: -30, velocity: -50), 1, "a slow short drag stays")
expect(land(dragX: -80, velocity: 900, armed: true), 1, "flicking back against the drag stays")
expect(land(3, dragX: -30, velocity: -900), 3, "the last page has nowhere to go")
expect(land(0, dragX: 30, velocity: 900), 0, "the first page has nowhere to go")
expect(PageSwipeLanding.target(index: 1, count: 4, dragX: -100, velocity: 0, armed: false, caught: true, rawDx: 20, slideDirection: -1), 1,
       "pulling a caught slide back keeps the page")
expect(PageSwipeLanding.target(index: 1, count: 4, dragX: -100, velocity: 0, armed: false, caught: true, rawDx: -20, slideDirection: -1), 2,
       "pushing a caught slide on lands the next page")
expect(PageSwipeLanding.target(index: 2, count: 4, dragX: -55, velocity: -616, armed: false, caught: false,
                               rawDx: -55, slideDirection: 0, openingDx: 30), 2,
       "starting a swipe back then dragging the other way cancels it")
if failures > 0 { exit(1) }
print("page-swipe: ok")
