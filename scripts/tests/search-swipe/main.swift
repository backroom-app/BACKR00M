import CoreGraphics

var failures = 0
func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

var m = SearchSwipeModel()

check(m.classify(startX: 200) == .tabs, "a swipe from the middle switches tabs")
check(m.classify(startX: 6) == .tabs, "kind holds for the rest of one gesture")
m.end()
check(m.kind == nil, "end clears the kind")
check(m.classify(startX: 6) == .backEdge, "a swipe from the left edge is the close swipe")
m.end()
check(m.classify(startX: 30) == .tabs, "x equal to the edge zone is inside, not edge")
m.end()

check(SearchSwipeModel.pullOutcome(pulled: 20) == .stay, "a short pull does nothing")
check(SearchSwipeModel.pullOutcome(pulled: -120) == .stay, "pulling up does nothing")
check(SearchSwipeModel.pullOutcome(pulled: 80) == .toggleKeyboard, "a medium pull shows or hides the keyboard")
check(SearchSwipeModel.pullOutcome(pulled: 199) == .toggleKeyboard, "just short of the close distance still toggles the keyboard")
check(SearchSwipeModel.pullOutcome(pulled: 200) == .close, "a long pull closes Search")

check(SearchSwipeModel.edgeCloseBegins(x: 12, vx: 400, vy: 40), "a rightward swipe at the left edge starts the close")
check(!SearchSwipeModel.edgeCloseBegins(x: 12, vx: 20, vy: 500), "a downward drag at the edge is the pull, not the close")
check(!SearchSwipeModel.edgeCloseBegins(x: 200, vx: 500, vy: 0), "a sideways swipe in the middle switches tabs")
check(!SearchSwipeModel.edgeCloseBegins(x: 12, vx: -400, vy: 0), "a leftward swipe at the edge does not close")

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
