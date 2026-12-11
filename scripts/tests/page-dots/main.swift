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

let upright390 = CGRect(x: 0, y: 0, width: 390, height: 844)
let liveLane = BottomStack.Lane(minX: 21, maxX: 369, maxY: 697)
func onPixels(_ v: CGFloat) -> CGFloat { (v * 3).rounded() / 3 }

func shownButton(morph t: CGFloat, push: CGFloat) -> CGRect {
    let row = liveLane.maxX - liveLane.minX - push
    let label = 40 + (max(40, row - 28) - 40) * t
    let padding = 8 + 6 * t
    let width = onPixels(label + 2 * padding)
    let height = onPixels(max(20.333, 40 * (1 - t)) + 2 * padding)
    return CGRect(x: liveLane.maxX - width, y: liveLane.maxY - height, width: width, height: height)
}

func settle(morph t: CGFloat, count: Int) -> (rounds: Int?, dotsRight: CGFloat?, button: CGRect) {
    var dotsRight: CGFloat?
    var button = CGRect.null
    for round in 0..<50 {
        button = shownButton(morph: t, push: PageDotsPlacement.push(pillMaxX: dotsRight, laneMinX: liveLane.minX))
        let seen = PageDotsPlacement.dotsButton(measured: button, morph: t, lane: liveLane)
        let spot = PageDotsPlacement.spot(container: upright390, lane: liveLane, button: seen)
        let box = PageDotsPlacement.turnedBounds(PageDotsPlacement.pillSize(count: count), degrees: spot.degrees)
        let next: CGFloat? = spot.degrees > 0 ? spot.center.x + box.width / 2 : nil
        if next == dotsRight { return (round, dotsRight, button) }
        dotsRight = next
    }
    return (nil, dotsRight, button)
}

for count in Set([2, 3, HomePage.shown.count]).sorted() {
    var restless: [Int] = []
    var covered: [Int] = []
    for step in 0...10000 {
        let result = settle(morph: CGFloat(step) / 10000, count: count)
        if result.rounds.map({ $0 > 1 }) ?? true { restless.append(step) }
        else if let right = result.dotsRight, result.button.minX < right + PageDotsPlacement.gap - 0.5 { covered.append(step) }
    }
    check(restless.isEmpty, "\(count) dots: at every point of the swipe the dots and the button settle in one pass (\(restless.count) of 10001 points keep chasing each other, e.g. \(restless.prefix(3)))")
    check(covered.isEmpty, "\(count) dots: the button never covers the dots mid-swipe (\(covered.count) points, e.g. \(covered.prefix(3)))")
    let landed = settle(morph: 1, count: count)
    check(landed.dotsRight.map { abs($0 - (liveLane.minX + 23)) < 0.5 } == true && abs(landed.button.minX - (liveLane.minX + PageDotsPlacement.besideRoom)) < 0.5, "\(count) dots: landing on Settings leaves the dots upright at the edge and the pill beside them")
    let left = settle(morph: 0, count: count)
    check(left.dotsRight == nil && left.button.width == left.button.height, "\(count) dots: landing back leaves the dots flat and the button a circle")
}

check(HomePage.shown.map { HomePage.floatingPill(on: $0) } == HomePage.shown.map { $0 == .settings ? 1 : 0 }, "only Settings turns the Favorites circle into the Import audio pill")
check(HomePage.shown.firstIndex(of: .settings) == HomePage.shown.count - 1, "Settings is the last home page")
check(HomePage.toolbarPage(on: 0, 1, fraction: 0.3) == 0, "under halfway through a swipe the top-right buttons are still the page being left")
check(HomePage.toolbarPage(on: 0, 1, fraction: 0.5) == 1, "past halfway through a swipe the top-right buttons are already the page being swiped to")
check(HomePage.toolbarPage(on: 1, 0, fraction: 0.8) == 0, "the swap works swiping back the other way too")
check(HomePage.toolbarPage(on: 1, nil, fraction: 0.9) == 1, "with no page to swipe to (an edge) the buttons stay")

func topButtons(_ page: HomePage, editing: Bool = false, scrolled: Bool = false, covered: Bool = false) -> [HomePage.TopButton] {
    HomePage.topBarButtons(on: page, editingPins: editing, scrolledAway: scrolled, covered: covered)
}
check(topButtons(.library) == [.settings], "Library's top bar has the ••• that opens Settings")
check(topButtons(.settings).isEmpty, "the Settings page has no top-right buttons, so it gets no glass at all (never an empty one)")
check(topButtons(.social) == [.findFriends, .profile], "Social has the search button and the picture")
check(topButtons(.social).map(\.ownGlass) == [true, false],
      "Social's search sits in its own glass and the picture has none, so their glass is never joined")
check(topButtons(.library).allSatisfy(\.ownGlass) && topButtons(.library, editing: true).allSatisfy(\.ownGlass),
      "the ••• and the checkmark each sit in their own glass")
check(topButtons(.library, editing: true) == [.finishEditing], "editing pins puts the checkmark in place of the •••")
check(topButtons(.settings, editing: true).isEmpty && topButtons(.social, editing: true) == [.findFriends, .profile],
      "editing pins changes only Library's buttons")
check(topButtons(.social, scrolled: true).isEmpty && topButtons(.library, scrolled: true).isEmpty,
      "scrolled down, the buttons and their glass go away together")
check(topButtons(.library, editing: true, scrolled: true) == [.finishEditing], "the checkmark stays while pins are edited, even scrolled down")
check(topButtons(.library, editing: true, covered: true).isEmpty && topButtons(.social, covered: true).isEmpty
        && topButtons(.library, covered: true).isEmpty,
      "under Search no top-right glass shows")

func dot(_ page: Int, _ dragX: CGFloat, count: Int = 3) -> CGFloat {
    PageDotsPlacement.activeDot(page: page, dragX: dragX, pageWidth: 390, count: count)
}
check(dot(0, 0) == 0 && dot(2, 0) == 2, "at rest the bright dot sits on the page shown")
check(abs(dot(0, -195) - 0.5) < 0.001, "halfway through a swipe the bright dot is halfway to the next dot (got \(dot(0, -195)))")
check(abs(dot(0, -97.5) - 0.25) < 0.001 && abs(dot(1, 97.5) - 0.75) < 0.001,
      "the bright dot follows the finger both ways, not jumping when the page changes")
check(abs(dot(0, -390) - dot(1, 0)) < 0.001, "landing on the next page leaves the bright dot where the slide put it")
check(dot(0, 40) == 0 && dot(2, -40) == 2, "pulling past the first or last page keeps the bright dot on the end dot")
check(PageDotsPlacement.dotShade(1, active: 1) == 0, "the dim dot under the bright one is hidden, so the bright dot looks the same as before")
check(PageDotsPlacement.dotShade(0, active: 0.5) == 1 && PageDotsPlacement.dotShade(1, active: 0.5) == 1,
      "between two dots both dim dots show in full")

exit(failed ? 1 : 0)
