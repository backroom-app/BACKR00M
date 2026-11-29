import CoreGraphics
import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print(ok ? "ok   \(what)" : "FAIL \(what)")
    if !ok { failed = true }
}

let pager = CGRect(x: 0, y: 0, width: 390, height: 844)
let bar = CGRect(x: 16, y: 700, width: 358, height: 56)
let lane = BottomStack.Lane(minX: bar.minX, maxX: bar.maxX, maxY: bar.minY - 8)
let room = PageDotsPlacement.besideRoom
let settled = CGRect(x: 16 + room, y: 640, width: 358 - room, height: 50)
func shifted(_ dx: CGFloat) -> CGRect { settled.offsetBy(dx: dx, dy: 0) }

let home = PageDotsPlacement.spot(container: pager, lane: lane, button: .null)
check(abs(home.center.y - (700 - 8 - 11.5)) < 0.01, "with no floating button the dots sit just above the music bar")
check(abs(home.center.x - 195) < 0.01 && home.degrees == 0, "with no floating button the dots lie flat in the middle")

let there = PageDotsPlacement.spot(container: pager, lane: lane, button: settled)
check(there.degrees == 90, "on the page with the button the pill stands upright (got \(there.degrees))")
check(abs(there.center.x - (settled.minX - 8 - 11.5)) < 0.01, "the upright pill sits one gap left of the button")
check(abs(there.center.y - settled.midY) < 0.01, "the upright pill is centered on the button's line")
check(there.center.x - 11.5 >= 16 - 0.01, "the upright pill keeps the screen-edge inset")

let away = PageDotsPlacement.spot(container: pager, lane: lane, button: shifted(390))
check(away == home, "a button one page away leaves the dots flat at home")

let half = PageDotsPlacement.spot(container: pager, lane: lane, button: shifted(195))
check(abs(half.degrees - 45) < 0.01, "halfway through the swipe the pill is turned halfway (got \(half.degrees))")
check(abs(half.center.x - (home.center.x + there.center.x) / 2) < 0.5, "halfway through the swipe the pill is halfway to its spot")

for step in stride(from: 0.0, through: 1.0, by: 0.1) {
    let s = PageDotsPlacement.spot(container: pager, lane: lane, button: shifted(390 * (1 - step)))
    let slid = (s.center.x - home.center.x) / (there.center.x - home.center.x)
    if abs(slid - s.degrees / 90) > 0.001 { check(false, "turn and slide end together (at \(step): slid \(slid), turned \(s.degrees / 90))") }
}
check(true, "turn and slide move together the whole way")

let back = PageDotsPlacement.spot(container: pager, lane: lane, button: shifted(-195))
check(abs(back.degrees - 45) < 0.01, "swiping either way turns the pill by how far the button is from its spot")

let pill = PageDotsPlacement.pillSize(count: 3)
check(pill == CGSize(width: 3 * 7 + 2 * 7 + 22, height: 23), "the pill is the dots plus padding (got \(pill))")
let upright = PageDotsPlacement.turnedBounds(pill, degrees: 90)
check(abs(upright.width - pill.height) < 0.01 && abs(upright.height - pill.width) < 0.01, "upright, the glass is the pill turned on its side, never bigger (got \(upright))")
let glass = PageDotsPlacement.glassPath(pill, degrees: 45, in: CGRect(origin: .zero, size: PageDotsPlacement.turnedBounds(pill, degrees: 45)))
let turned = PageDotsPlacement.turnedBounds(pill, degrees: 45)
let capsuleReach = (pill.width - pill.height) * cos(.pi / 4) + pill.height
check(abs(glass.boundingBoxOfPath.width - capsuleReach) < 0.5 && abs(glass.boundingBoxOfPath.height - capsuleReach) < 0.5 && capsuleReach <= turned.width, "mid-turn the glass is the pill's own outline, not a box around it")
check(!glass.contains(CGPoint(x: 1, y: 1)), "mid-turn the glass leaves the box corners empty")

let edge: CGFloat = 16
check(PageDotsPlacement.push(pillMaxX: nil, laneMinX: edge) == 0, "with no dots the button is full width")
check(PageDotsPlacement.push(pillMaxX: edge - 20, laneMinX: edge) == 0, "a pill far from the button leaves it full width")
check(PageDotsPlacement.push(pillMaxX: edge - PageDotsPlacement.gap, laneMinX: edge) == 0, "the button starts shrinking only when the pill reaches its gap")
check(abs(PageDotsPlacement.push(pillMaxX: edge + 5, laneMinX: edge) - (5 + PageDotsPlacement.gap)) < 0.01, "past the gap the pill pushes the button's edge along")
check(abs(PageDotsPlacement.push(pillMaxX: 16 + 23, laneMinX: 16) - room) < 0.01, "settled upright beside it, the button leaves exactly the pill and a gap")

let circle = CGRect(x: bar.maxX - 50, y: 640, width: 50, height: 50)
let onLibrary = PageDotsPlacement.spot(container: pager, lane: lane, button: circle)
check(onLibrary == home, "the round Favorites button on Library leaves the dots flat in the middle (got \(onLibrary.degrees))")
let morphing = CGRect(x: (circle.minX + settled.minX) / 2, y: 640, width: bar.maxX - (circle.minX + settled.minX) / 2, height: 50)
let midMorph = PageDotsPlacement.spot(container: pager, lane: lane, button: morphing)
check(abs(midMorph.degrees - 45) < 0.5, "halfway from circle to pill the dots are turned halfway (got \(midMorph.degrees))")

check(HomePage.shown.map { HomePage.floatingPill(on: $0) } == HomePage.shown.map { $0 == .settings ? 1 : 0 }, "only Settings turns the Favorites circle into the Import audio pill")
check(HomePage.shown.firstIndex(of: .settings) == HomePage.shown.count - 1, "Settings is the last home page")

exit(failed ? 1 : 0)
