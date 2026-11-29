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
    let tab = CGRect(x: d.barInset, y: d.size.height - d.bottomMargin - d.tabHeight,
                     width: d.size.width - 2 * d.barInset, height: d.tabHeight)
    let bar = CGRect(x: d.barInset, y: tab.minY - d.stackGap - 48, width: tab.width, height: 48)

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

    let docked = CGRect(x: tab.minX + 120, y: tab.minY + 7, width: 140, height: 48)
    let dockedLane = BottomStack.lane(bar: docked, tabBar: tab, screen: screen, remembered: d.stackGap)
    check(dockedLane.map { near($0.minX, tab.minX) && near($0.maxX, tab.maxX) && near($0.maxY, tab.minY - d.stackGap) } == true,
          "\(d.name): with the music bar docked in the tab bar the row lines up with the tab bar, one stack gap above it")

    let tabOnly = BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: d.stackGap)
    check(tabOnly.map { near($0.minX, tab.minX) && near($0.maxX, tab.maxX) && near($0.maxY, tab.minY - d.stackGap) } == true,
          "\(d.name): with nothing playing the row lines up with the tab bar, one stack gap above it")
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

exit(failed ? 1 : 0)
