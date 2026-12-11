import CoreGraphics
import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print(ok ? "ok   \(what)" : "FAIL \(what)")
    if !ok { failed = true }
}
func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.01 }

struct Device {
    let name: String
    let size: CGSize
    let barInset: CGFloat
    let stackGap: CGFloat
    let tabHeight: CGFloat
    let bottomMargin: CGFloat
}

let devices = [
    Device(name: "small, no home indicator", size: CGSize(width: 375, height: 667), barInset: 12, stackGap: 6, tabHeight: 49, bottomMargin: 0),
    Device(name: "standard", size: CGSize(width: 390, height: 844), barInset: 21, stackGap: 8, tabHeight: 62, bottomMargin: 21),
    Device(name: "Pro", size: CGSize(width: 402, height: 874), barInset: 22, stackGap: 8, tabHeight: 62, bottomMargin: 22),
    Device(name: "Plus", size: CGSize(width: 430, height: 932), barInset: 25, stackGap: 9, tabHeight: 62, bottomMargin: 25),
    Device(name: "Pro Max", size: CGSize(width: 440, height: 956), barInset: 26, stackGap: 10, tabHeight: 62, bottomMargin: 26),
]

let buttonHeight: CGFloat = 50
let pill = PageDotsPlacement.pillSize(count: 2)

for d in devices {
    let screen = CGRect(origin: .zero, size: d.size)
    let tab = CGRect(x: 0, y: d.size.height - d.bottomMargin - d.tabHeight,
                     width: d.size.width, height: d.tabHeight + d.bottomMargin)
    let bar = CGRect(x: d.barInset, y: tab.minY - d.stackGap - 48, width: d.size.width - 2 * d.barInset, height: 48)

    check(BottomStack.measuredGap(bar: bar, tabBar: tab).map { near($0, d.stackGap) } == true,
          "\(d.name): the gap between music bar and tab bar is measured from the bars")
    guard let lane = BottomStack.lane(bar: bar, tabBar: tab, screen: screen, remembered: nil) else {
        check(false, "\(d.name): a lane above the music bar"); continue
    }
    let push = PageDotsPlacement.push(pillMaxX: lane.minX + pill.height, laneMinX: lane.minX)
    let settled: BottomStack.Insets? = BottomStack.insets(lane: lane, page: screen, push: push)
    guard let inset = settled else {
        check(false, "\(d.name): the row is placed from a lane that fits the screen"); continue
    }
    let button = CGRect(x: inset.leading, y: screen.maxY - inset.bottom - buttonHeight,
                        width: screen.width - inset.leading - inset.trailing, height: buttonHeight)
    check(near(bar.minY - button.maxY, tab.minY - bar.maxY),
          "\(d.name): Import audio sits as far above the music bar as the music bar sits above the tab bar (got \(bar.minY - button.maxY) vs \(tab.minY - bar.maxY))")
    check(near(button.maxX, bar.maxX), "\(d.name): Import audio's right edge lines up with the music bar's (got \(button.maxX) vs \(bar.maxX))")

    let spot = PageDotsPlacement.spot(container: screen, lane: lane, button: button)
    check(spot.degrees == 90, "\(d.name): settled on Settings the pill stands upright")
    check(near(spot.center.x - pill.height / 2, bar.minX), "\(d.name): the upright pill's left edge lines up with the music bar's (got \(spot.center.x - pill.height / 2) vs \(bar.minX))")
    check(near(spot.center.y, button.midY), "\(d.name): the pill is centered on Import audio's line")
    check(near(button.minX - (spot.center.x + pill.height / 2), PageDotsPlacement.gap), "\(d.name): one gap between the pill and Import audio")

    let flat = PageDotsPlacement.spot(container: screen, lane: lane, button: .null)
    check(near(bar.minY - (flat.center.y + pill.height / 2), tab.minY - bar.maxY),
          "\(d.name): on other pages the flat dots sit one stack gap above the music bar")

    let seen = BottomStack.rest(bar: bar, tabBar: tab, screen: screen)
    check(seen != nil, "\(d.name): the resting music bar is remembered")
    func keepsBarEdges(_ lane: BottomStack.Lane?, above y: CGFloat) -> Bool {
        lane.map { near($0.minX, bar.minX) && near($0.maxX, bar.maxX) && near($0.maxY, y - d.stackGap) } == true
    }

    let docked = CGRect(x: d.barInset + 70, y: tab.minY + 7, width: 140, height: 48)
    check(keepsBarEdges(BottomStack.lane(bar: docked, tabBar: tab, screen: screen, remembered: seen), above: tab.minY),
          "\(d.name): with the music bar docked in the tab bar the row keeps the music bar's edges, one stack gap above the tab bar")

    check(keepsBarEdges(BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: seen), above: tab.minY),
          "\(d.name): with nothing playing the row keeps the music bar's edges, one stack gap above the tab bar")

    let sinking = CGRect(x: d.barInset + 37, y: tab.minY - 20, width: bar.width - 50, height: 48)
    check(keepsBarEdges(BottomStack.lane(bar: sinking, tabBar: tab, screen: screen, remembered: seen), above: sinking.minY),
          "\(d.name): while the music bar slides into the tab bar the row follows it down without changing width")

    let nearlyDown = CGRect(x: d.barInset + 20, y: tab.minY - 49, width: bar.width - 33, height: 48)
    check(BottomStack.rest(bar: nearlyDown, tabBar: tab, screen: screen) == nil,
          "\(d.name): a music bar still moving is not remembered (it left a 1 point gap)")

    check(BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: nil) == nil,
          "\(d.name): before any music bar was seen the row is not stretched to the full-width tab bar")
    check(BottomStack.lane(bar: docked, tabBar: tab, screen: screen, remembered: nil) == nil,
          "\(d.name): a docked music bar never seen at rest does not stretch the row either")

    let tabGlass = CGRect(x: d.barInset, y: tab.minY, width: d.size.width - 2 * d.barInset, height: d.tabHeight)
    let tabIcon = CGRect(x: tabGlass.minX + 12, y: tabGlass.minY + 6, width: 60, height: 50)
    let glass = BottomStack.glass(parts: [tab, tabGlass, tabIcon], tabBar: tab)
    check(near(glass.minX, bar.minX) && near(glass.maxX, bar.maxX),
          "\(d.name): the tab bar's glass is found inside its full-width frame (got \(glass))")
    let searchCircle = CGRect(x: tabGlass.maxX - d.tabHeight, y: tabGlass.minY, width: d.tabHeight, height: d.tabHeight)
    let tabsPill = CGRect(x: tabGlass.minX, y: tabGlass.minY, width: tabGlass.width - d.tabHeight - 12, height: d.tabHeight)
    let split = BottomStack.glass(parts: [tab, tabsPill, searchCircle], tabBar: tab)
    check(near(split.minX, bar.minX) && near(split.maxX, bar.maxX),
          "\(d.name): a tab bar split into tabs and a search circle spans both (got \(split))")
    let nothingPlayedYet = BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: nil, tabGlass: glass)
    check(nothingPlayedYet.map { near($0.minX, bar.minX) && near($0.maxX, bar.maxX) && near($0.maxY, tab.minY - BottomStack.unmeasuredGap) } == true,
          "\(d.name): with no music bar ever shown, the row lines up with the tab bar's glass and sits one stack gap above the tab bar (got \(String(describing: nothingPlayedYet)))")
    check(BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: seen, tabGlass: glass)
            .map { near($0.maxY, tab.minY - d.stackGap) } == true,
          "\(d.name): once a music bar was seen, its measured gap wins over the first-run gap")
    check(BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: nil,
                           tabGlass: BottomStack.glass(parts: [tab], tabBar: tab)) == nil,
          "\(d.name): a tab bar with no glass inside it does not stretch the row to the screen edges")
    let offCenter = CGRect(x: d.barInset, y: tab.minY, width: d.size.width / 2, height: d.tabHeight)
    check(BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: nil, tabGlass: offCenter) == nil,
          "\(d.name): glass that is not centered (tab bar mid-change) is not used")

    let turned = CGRect(x: 0, y: 0, width: d.size.height, height: d.size.width)
    let turnedTab = CGRect(x: 0, y: turned.maxY - 64, width: turned.width, height: 64)
    check(BottomStack.lane(bar: .null, tabBar: turnedTab, screen: turned, remembered: seen) == nil,
          "\(d.name): edges remembered upright are not used sideways")
}

let upright = CGRect(x: 0, y: 0, width: 390, height: 844)
let sideways = CGRect(x: 0, y: 0, width: 844, height: 390)
let uprightLane = BottomStack.Lane(minX: 21, maxX: 369, maxY: 697)
let sidewaysLane = BottomStack.Lane(minX: 102, maxX: 742, maxY: 262)

func placed(_ lane: BottomStack.Lane, on page: CGRect) -> BottomStack.Insets? {
    BottomStack.insets(lane: lane, page: page, push: 0)
}

check(placed(uprightLane, on: upright) != nil, "an upright lane places the row on an upright screen")
check(placed(sidewaysLane, on: sideways) != nil, "a sideways lane places the row on a sideways screen")
check(placed(sidewaysLane, on: upright) == nil,
      "right after turning back upright, the sideways bar position is not used (it left no room for the list)")
check(placed(uprightLane, on: sideways) == nil,
      "right after turning sideways, the upright bar position is not used")
check(placed(BottomStack.Lane(minX: 21, maxX: 823, maxY: -172), on: upright) == nil,
      "a half-turned bar position above the top of the screen is not used")

let uprightTab = CGRect(x: 0, y: 761, width: 390, height: 83)
for half in [CGRect(x: 21, y: 270, width: 802, height: 49), CGRect(x: 21, y: 681, width: 373, height: 49)] {
    check(BottomStack.rest(bar: half, tabBar: uprightTab, screen: upright) == nil,
          "a bar position logged while the phone was turning (\(half)) is not remembered")
}

let uprightBar = CGRect(x: 21, y: 705, width: 348, height: 48)
let uprightRest = BottomStack.rest(bar: uprightBar, tabBar: uprightTab, screen: upright)
let leftOver = BottomStack.lane(bar: CGRect(x: 21, y: 270, width: 802, height: 49), tabBar: uprightTab,
                                screen: upright, remembered: uprightRest)
check(leftOver == BottomStack.Lane(minX: 21, maxX: 369, maxY: 753),
      "a bar position left over from before the turn does not pull the row up the screen (got \(String(describing: leftOver)))")

let sidewaysRest = BottomStack.Rest(minX: 102, maxX: 742, gap: 8, screenWidth: 844)
var disk: Data?
var writes = 0
func launch() -> BottomStack.Memory {
    BottomStack.Memory(saved: disk) { disk = $0; writes += 1 }
}
var firstRun = launch()
firstRun.see(uprightRest)
firstRun.see(uprightRest)
firstRun.see(nil)
check(writes == 1, "the resting music bar is saved once, not on every frame (got \(writes))")
firstRun.see(sidewaysRest)
let nextRun = launch()
check(BottomStack.lane(bar: .null, tabBar: uprightTab, screen: upright, remembered: nextRun.rest(width: 390))
        == BottomStack.Lane(minX: 21, maxX: 369, maxY: 753),
      "right after a relaunch with nothing playing, the row keeps the music bar's edges and gap")
check(nextRun.rest(width: 844) == sidewaysRest, "sideways edges are remembered next to the upright ones")
check(nextRun.rest(width: 402) == nil, "a screen width never seen has no remembered edges")
disk = Data("junk".utf8)
check(launch().rest(width: 390) == nil, "unreadable saved edges are ignored")

let shownLayer = BottomStack.Layer(hidden: false, alpha: 1)
check(BottomStack.shows([shownLayer, shownLayer, shownLayer]), "a music bar whose views are all shown counts as shown")
check(!BottomStack.shows([BottomStack.Layer(hidden: true, alpha: 1), shownLayer]), "a hidden music bar counts as gone")
check(!BottomStack.shows([shownLayer, BottomStack.Layer(hidden: true, alpha: 1), shownLayer]),
      "a music bar whose holder is hidden is invisible, so it counts as gone")
check(!BottomStack.shows([shownLayer, shownLayer, BottomStack.Layer(hidden: false, alpha: 0)]),
      "a music bar whose holder is faded out is invisible, so it counts as gone")
check(!BottomStack.shows([BottomStack.Layer(hidden: false, alpha: 0.1), BottomStack.Layer(hidden: false, alpha: 0.05)]),
      "faded holders add up: a bar drawn at 0.5% is invisible")
check(!BottomStack.shows([]), "no view, no music bar")

let homeTab = CGRect(x: 0, y: 761, width: 390, height: 83)
let restingBar = CGRect(x: 21, y: 705, width: 348, height: 48)
let invisible = [shownLayer, BottomStack.Layer(hidden: false, alpha: 0)]
let seenBar = BottomStack.shows(invisible) ? restingBar : .null
let homeRest = BottomStack.rest(bar: restingBar, tabBar: homeTab, screen: upright)
let invisibleLane = BottomStack.lane(bar: seenBar, tabBar: homeTab, screen: upright, remembered: homeRest)
check(invisibleLane == BottomStack.Lane(minX: 21, maxX: 369, maxY: 753),
      "with the music bar invisible, the favorites circle sits one stack gap above the tab bar, not above the invisible bar (got \(String(describing: invisibleLane)))")
let invisibleSpot = PageDotsPlacement.spot(container: upright, lane: invisibleLane, button: .null)
check(abs(invisibleSpot.center.y + PageDotsPlacement.pillHeight / 2 - (homeTab.minY - 8)) < 0.01,
      "with the music bar invisible, the page dots sit one stack gap above the tab bar (got bottom \(invisibleSpot.center.y + PageDotsPlacement.pillHeight / 2))")

let shownTab = CGRect(x: 0, y: 761, width: 390, height: 83)
let grownBar = CGRect(x: 21, y: 705, width: 348, height: 48)
let shrunkBar = CGRect(x: 80, y: 770, width: 230, height: 40)
let page = CGRect(x: 0, y: 0, width: 390, height: 844)
func wanted(_ bar: CGRect) -> CGFloat {
    let lane = BottomStack.lane(bar: bar, tabBar: shownTab, screen: upright, remembered: uprightRest)!
    return BottomStack.insets(lane: lane, page: page, push: 0)!.bottom + 40 + PageDotsPlacement.gap
}
check(wanted(grownBar) != wanted(shrunkBar), "the floating row itself moves with the music bar")
var room = BottomStack.ScrollRoom()
let grown = room.room(wanted: wanted(grownBar), pageHeight: 844)
let shrunk = room.room(wanted: wanted(shrunkBar), pageHeight: 844)
let grownAgain = room.room(wanted: wanted(grownBar), pageHeight: 844)
check(grown == shrunk && shrunk == grownAgain,
      "a list's bottom space stays put while the music bar shrinks and grows, so the list never moves and flips the bar back (got \(grown), \(shrunk), \(grownAgain))")
let turned = room.room(wanted: 60, pageHeight: 390)
check(turned == 60, "a new page height (phone turned) starts over (got \(turned))")

let lnView = CGRect(x: 0, y: 705, width: 390, height: 48)
let lnCapsule = CGRect(x: 21, y: 705, width: 348, height: 48)
check(BottomStack.barGlass(view: lnView, capsule: lnCapsule) == lnCapsule,
      "LNPopup's music bar is measured by its glass capsule, not by its full-width view")
check(BottomStack.barGlass(view: lnCapsule, capsule: nil) == lnCapsule,
      "a music bar view that is its own capsule (the Apple port's accessory) is measured as it is")
check(BottomStack.barGlass(view: lnView, capsule: .null) == lnView,
      "a capsule that is not on screen falls back to the bar's view")
check(BottomStack.rest(bar: lnView, tabBar: homeTab, screen: upright) == nil,
      "a music bar as wide as the screen is never remembered as the row's edges")
check(BottomStack.lane(bar: lnView, tabBar: homeTab, screen: upright, remembered: homeRest) == BottomStack.Lane(minX: 21, maxX: 369, maxY: 697),
      "a full-width bar view keeps the remembered edges and only sets how high the row sits")
check(BottomStack.lane(bar: lnView, tabBar: homeTab, screen: upright, remembered: nil) == nil,
      "a full-width bar view with nothing remembered does not stretch the row to the screen edges")
check(BottomStack.lane(bar: .null, tabBar: homeTab, screen: upright,
                       remembered: BottomStack.Rest(minX: 0, maxX: 390, gap: 8, screenWidth: 390)) == nil,
      "remembered edges as wide as the screen are not used")
disk = try? JSONEncoder().encode([BottomStack.Rest(minX: 0, maxX: 390, gap: 8, screenWidth: 390)])
check(launch().rest(width: 390) == nil,
      "full-width edges saved by an earlier build are dropped, so the row and dots go back to the music bar's edges")

let lnBar = BottomStack.barGlass(view: lnView, capsule: lnCapsule)
if let lnLane = BottomStack.lane(bar: lnBar, tabBar: homeTab, screen: upright, remembered: nil),
   let lnRow = BottomStack.insets(lane: lnLane, page: upright, push: 0) {
    let star = CGRect(x: upright.width - lnRow.trailing - 56, y: upright.maxY - lnRow.bottom - 56, width: 56, height: 56)
    check(near(star.maxX, lnCapsule.maxX),
          "the star and the bell end at the music bar's right edge (got \(star.maxX) vs \(lnCapsule.maxX))")
    let settingsPill = PageDotsPlacement.dotsButton(measured: star, morph: 1, lane: lnLane)
    let settingsDots = PageDotsPlacement.spot(container: upright, lane: lnLane, button: settingsPill)
    check(near(settingsDots.center.x - PageDotsPlacement.pillHeight / 2, lnCapsule.minX),
          "on Settings the page dots start at the music bar's left edge (got \(settingsDots.center.x - PageDotsPlacement.pillHeight / 2) vs \(lnCapsule.minX))")
} else {
    check(false, "the row is placed from LNPopup's measured capsule")
}

let sheetPage = CGRect(x: 0, y: 59, width: 390, height: 785)
let listBox = CGRect(x: 16, y: 140, width: 358, height: 72)
check(BottomStack.sheetInsets(box: listBox, page: sheetPage)
        == BottomStack.Insets(leading: 16, trailing: 16, bottom: BottomStack.sheetGap),
      "in the Settings sheet Import Audio sits at the bottom, as wide as the list's boxes")
check(BottomStack.sheetInsets(box: .null, page: sheetPage)
        == BottomStack.Insets(leading: Design.List.side, trailing: Design.List.side, bottom: BottomStack.sheetGap),
      "before the list's boxes are measured it keeps the list's usual side margin")

var lift = BottomStack.LiftCopies()
let firstCopy = UUID()
let secondCopy = UUID()
let firstSpot = CGRect(x: 313, y: 641, width: 56, height: 56)
let secondSpot = CGRect(x: 313, y: 649, width: 56, height: 56)
lift.arrive(firstCopy)
lift.place(firstSpot, for: firstCopy)
lift.setShown(true, for: firstCopy)
check(lift.current == firstCopy && lift.pageShown && lift.frame == firstSpot,
      "the bottom-right button is lifted once its copy is on a shown page")
lift.arrive(secondCopy)
lift.place(secondSpot, for: secondCopy)
lift.setShown(true, for: secondCopy)
lift.setShown(false, for: firstCopy)
lift.leave(firstCopy)
check(lift.current == secondCopy && lift.pageShown && lift.frame == secondSpot,
      "a copy that leaves after its replacement came (the row rebuilt inside an animation) does not take the star, bell or Import Audio away")
lift.setShown(false, for: secondCopy)
check(!lift.pageShown, "a page pushed over Library hides the lifted button")
lift.setShown(true, for: secondCopy)
lift.leave(secondCopy)
check(lift.current == nil && !lift.pageShown && lift.frame.isNull, "with every copy gone nothing is lifted")

let underBars = BottomStack.Margins(top: 103, left: 0, bottom: 83, right: 0)
let offscreenSettings = BottomStack.Margins(top: 111, left: 8, bottom: 91, right: 418)
let restingSettings = BottomStack.Margins(top: 111, left: 16, bottom: 91, right: 16)
check(BottomStack.slidingListMargins(kept: offscreenSettings, safe: underBars, side: 16)
        == BottomStack.Margins(top: 8, left: 16, bottom: 8, right: 16),
      "Settings sliding in from Social keeps its list's side margins, not the ones it took while it sat beside the screen")
check(BottomStack.slidingListMargins(kept: restingSettings, safe: underBars, side: 16)
        == BottomStack.slidingListMargins(kept: offscreenSettings, safe: underBars, side: 16),
      "Settings' list has the same width mid-swipe as after the swipe lands")
check(BottomStack.slidingListMargins(kept: restingSettings, safe: underBars, side: 20).left == 20,
      "a phone with wider system margins keeps its own side margin")

exit(failed ? 1 : 0)
