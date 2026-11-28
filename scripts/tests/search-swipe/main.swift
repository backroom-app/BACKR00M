import CoreGraphics

var failures = 0
func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

let width: CGFloat = 390
var m = SearchSwipeModel()

check(m.classify(startX: 200, width: width, dx: 3, dy: 40) == .vertical, "a downward pull is vertical")
m.end()
check(m.classify(startX: 210, width: width, dx: 40, dy: 3) == .tabs, "a sideways swipe after a finished vertical pull is a tab swipe")
check(m.allowsTabs, "tabs allowed for the tab swipe")
m.end()

check(m.classify(startX: 6, width: width, dx: 40, dy: 3) == .edgeClose, "a swipe starting at the left edge closes")
check(!m.allowsTabs, "edge-start swipe never scrolls the tabs")
m.end()
check(m.classify(startX: width - 8, width: width, dx: -40, dy: 3) == .edgeClose, "right edge start also closes")
m.end()

check(m.classify(startX: 6, width: width, dx: 3, dy: 40) == .vertical, "a vertical drag from the edge zone is a pull, not a close")
m.end()

check(m.classify(startX: 200, width: width, dx: 40, dy: 3) == .tabs, "first classification")
check(m.classify(startX: 200, width: width, dx: 5, dy: 90) == .tabs, "kind holds for the rest of one gesture")
m.end()
check(m.kind == nil, "end clears the kind")
check(m.classify(startX: 200, width: width, dx: 3, dy: 40) == .vertical, "next gesture classified fresh after end")
m.end()

check(m.classify(startX: 100, width: width, dx: 30, dy: 0) == .tabs, "a page swipe reports no vertical movement and is tabs")
m.end()
check(m.classify(startX: 30, width: width, dx: 30, dy: 0) == .tabs, "x equal to the edge zone is inside, not edge")
m.end()
check(m.classify(startX: 29.9, width: width, dx: 30, dy: 0) == .edgeClose, "just inside the edge zone is edge")
m.end()

check(SearchSwipeModel.closes(pulled: 100, velocity: 0), "pulled far enough closes")
check(SearchSwipeModel.closes(pulled: 20, velocity: 1200), "a fast flick closes")
check(!SearchSwipeModel.closes(pulled: 20, velocity: 100), "a short slow pull does not close")

var tap = SearchTapGuard()
let down = CGPoint(x: 120, y: 300)
check(tap.allows(touch: down), "a plain tap opens the row")
tap.note(touch: down, moved: 4)
check(tap.allows(touch: down), "a tap that stayed inside the slop opens the row")
tap.note(touch: down, moved: 38)
check(!tap.allows(touch: down), "a touch that was pulled down does not open the row")
check(abs(tap.moved(of: down) - 38) < 0.001, "the moved distance is reported for the log")
tap.note(touch: down, moved: 5)
check(!tap.allows(touch: down), "the largest movement of the touch is kept")
check(tap.allows(touch: CGPoint(x: 121, y: 300)), "the next touch is a fresh tap")
check(tap.moved(of: CGPoint(x: 121, y: 300)) == 0, "a fresh touch has moved nothing")
tap.note(touch: CGPoint(x: 50, y: 80), moved: 20)
check(tap.allows(touch: down), "a new touch replaces the old one")

if failures == 0 { print("search swipe ok") }
exit(failures == 0 ? 0 : 1)
