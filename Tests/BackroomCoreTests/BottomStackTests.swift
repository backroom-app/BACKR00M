import Foundation
import Testing
@testable import BackroomCore

struct BottomStackTests {

    private struct Device {
        let name: String
        let size: CGSize
        let barInset: CGFloat
        let stackGap: CGFloat
        let tabHeight: CGFloat
        let bottomMargin: CGFloat
    }

    private let devices = [
        Device(name: "small, no home indicator", size: CGSize(width: 375, height: 667), barInset: 12, stackGap: 6, tabHeight: 49, bottomMargin: 0),
        Device(name: "standard", size: CGSize(width: 390, height: 844), barInset: 21, stackGap: 8, tabHeight: 62, bottomMargin: 21),
        Device(name: "Pro", size: CGSize(width: 402, height: 874), barInset: 22, stackGap: 8, tabHeight: 62, bottomMargin: 22),
        Device(name: "Plus", size: CGSize(width: 430, height: 932), barInset: 25, stackGap: 9, tabHeight: 62, bottomMargin: 25),
        Device(name: "Pro Max", size: CGSize(width: 440, height: 956), barInset: 26, stackGap: 10, tabHeight: 62, bottomMargin: 26),
    ]


    @Test func placement() {
        let buttonHeight: CGFloat = 50

        for d in devices {
            let screen = CGRect(origin: .zero, size: d.size)
            let tab = CGRect(x: 0, y: d.size.height - d.bottomMargin - d.tabHeight,
                             width: d.size.width, height: d.tabHeight + d.bottomMargin)
            let bar = CGRect(x: d.barInset, y: tab.minY - d.stackGap - 48, width: d.size.width - 2 * d.barInset, height: 48)

            #expect(BottomStack.measuredGap(bar: bar, tabBar: tab).map { near($0, d.stackGap, within: 0.01) } == true, "\(d.name): the gap between music bar and tab bar is measured from the bars")
            guard let lane = BottomStack.lane(bar: bar, tabBar: tab, screen: screen, remembered: nil) else {
                Issue.record("\(d.name): a lane above the music bar"); continue
            }
            let settled: BottomStack.Insets? = BottomStack.insets(lane: lane, page: screen)
            guard let inset = settled else {
                Issue.record("\(d.name): the row is placed from a lane that fits the screen"); continue
            }
            let button = CGRect(x: inset.leading, y: screen.maxY - inset.bottom - buttonHeight,
                                width: screen.width - inset.leading - inset.trailing, height: buttonHeight)
            #expect(near(bar.minY - button.maxY, tab.minY - bar.maxY, within: 0.01), "\(d.name): a floating row sits as far above the music bar as the music bar sits above the tab bar (got \(bar.minY - button.maxY) vs \(tab.minY - bar.maxY))")
            #expect(near(button.minX, bar.minX, within: 0.01) && near(button.maxX, bar.maxX, within: 0.01), "\(d.name): a floating row's edges line up with the music bar's (got \(button.minX)...\(button.maxX) vs \(bar.minX)...\(bar.maxX))")

            #expect(near(bar.minY - (screen.maxY - inset.bottom), tab.minY - bar.maxY, within: 0.01), "\(d.name): every bar accessory, the page dots too, ends one stack gap above the music bar")

            let seen = BottomStack.rest(bar: bar, tabBar: tab, screen: screen)
            #expect(seen != nil, "\(d.name): the resting music bar is remembered")
            func keepsBarEdges(_ lane: BottomStack.Lane?, above y: CGFloat) -> Bool {
                lane.map { near($0.minX, bar.minX, within: 0.01) && near($0.maxX, bar.maxX, within: 0.01) && near($0.maxY, y - d.stackGap, within: 0.01) } == true
            }

            let docked = CGRect(x: d.barInset + 70, y: tab.minY + 7, width: 140, height: 48)
            func followsBar(_ lane: BottomStack.Lane?, _ small: CGRect, above y: CGFloat, gap: CGFloat) -> Bool {
                lane.map { near($0.minX, small.minX, within: 0.01) && near($0.maxX, small.maxX, within: 0.01) && near($0.maxY, y - gap, within: 0.01) } == true
            }
            #expect(followsBar(BottomStack.lane(bar: docked, tabBar: tab, screen: screen, remembered: seen), docked, above: tab.minY, gap: d.stackGap), "\(d.name): with the music bar shrunk into the tab bar the row and dots take the small bar's edges, one stack gap above the tab bar")

            #expect(keepsBarEdges(BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: seen), above: tab.minY), "\(d.name): with nothing playing the row keeps the music bar's edges, one stack gap above the tab bar")

            let sinking = CGRect(x: d.barInset + 37, y: tab.minY - 20, width: bar.width - 50, height: 48)
            #expect(followsBar(BottomStack.lane(bar: sinking, tabBar: tab, screen: screen, remembered: seen), sinking, above: sinking.minY, gap: d.stackGap), "\(d.name): while the music bar slides into the tab bar the row and dots follow its own edges down")

            let nearlyDown = CGRect(x: d.barInset + 20, y: tab.minY - 49, width: bar.width - 33, height: 48)
            #expect(BottomStack.rest(bar: nearlyDown, tabBar: tab, screen: screen) == nil, "\(d.name): a music bar still moving is not remembered (it left a 1 point gap)")

            #expect(BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: nil) == nil, "\(d.name): before any music bar was seen the row is not stretched to the full-width tab bar")
            #expect(followsBar(BottomStack.lane(bar: docked, tabBar: tab, screen: screen, remembered: nil), docked, above: tab.minY, gap: BottomStack.unmeasuredGap), "\(d.name): a shrunk music bar never seen at rest still gives the row its own edges, never the full-width tab bar")

            let collapsedTab = CGRect(x: d.barInset, y: tab.minY, width: d.tabHeight, height: d.tabHeight)
            let inline = CGRect(x: collapsedTab.maxX + 10, y: tab.minY + 7, width: d.size.width - d.barInset - collapsedTab.maxX - 10, height: 48)
            let collapsedLane = BottomStack.lane(bar: inline, tabBar: tab, screen: screen, remembered: seen, tabGlass: collapsedTab)
            #expect(collapsedLane.map { near($0.minX, collapsedTab.minX, within: 0.01) && near($0.maxX, inline.maxX, within: 0.01) } == true, "\(d.name): with the tab bar collapsed to its circle and the music bar beside it, the row spans from the tab circle's left edge to the music bar's right edge (got \(String(describing: collapsedLane)))")
            let restingGlass = CGRect(x: bar.minX, y: tab.minY, width: bar.width, height: d.tabHeight)
            #expect(BottomStack.lane(bar: bar, tabBar: tab, screen: screen, remembered: seen, tabGlass: restingGlass).map { near($0.minX, bar.minX, within: 0.01) && near($0.maxX, bar.maxX, within: 0.01) } == true, "\(d.name): with both bars at rest the row keeps the music bar's edges")
            let tabGlass = CGRect(x: d.barInset, y: tab.minY, width: d.size.width - 2 * d.barInset, height: d.tabHeight)
            let tabIcon = CGRect(x: tabGlass.minX + 12, y: tabGlass.minY + 6, width: 60, height: 50)
            let glass = BottomStack.glass(parts: [tab, tabGlass, tabIcon], tabBar: tab)
            #expect(near(glass.minX, bar.minX, within: 0.01) && near(glass.maxX, bar.maxX, within: 0.01), "\(d.name): the tab bar's glass is found inside its full-width frame (got \(glass))")
            let searchCircle = CGRect(x: tabGlass.maxX - d.tabHeight, y: tabGlass.minY, width: d.tabHeight, height: d.tabHeight)
            let tabsPill = CGRect(x: tabGlass.minX, y: tabGlass.minY, width: tabGlass.width - d.tabHeight - 12, height: d.tabHeight)
            let split = BottomStack.glass(parts: [tab, tabsPill, searchCircle], tabBar: tab)
            #expect(near(split.minX, bar.minX, within: 0.01) && near(split.maxX, bar.maxX, within: 0.01), "\(d.name): a tab bar split into tabs and a search circle spans both (got \(split))")
            let nothingPlayedYet = BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: nil, tabGlass: glass)
            #expect(nothingPlayedYet.map { near($0.minX, bar.minX, within: 0.01) && near($0.maxX, bar.maxX, within: 0.01) && near($0.maxY, tab.minY - BottomStack.unmeasuredGap, within: 0.01) } == true, "\(d.name): with no music bar ever shown, the row lines up with the tab bar's glass and sits one stack gap above the tab bar (got \(String(describing: nothingPlayedYet)))")
            #expect(BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: seen, tabGlass: glass)
                    .map { near($0.maxY, tab.minY - d.stackGap, within: 0.01) } == true, "\(d.name): once a music bar was seen, its measured gap wins over the first-run gap")
            #expect(BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: nil,
                                   tabGlass: BottomStack.glass(parts: [tab], tabBar: tab)) == nil, "\(d.name): a tab bar with no glass inside it does not stretch the row to the screen edges")
            let offCenter = CGRect(x: d.barInset, y: tab.minY, width: d.size.width / 2, height: d.tabHeight)
            #expect(BottomStack.lane(bar: .null, tabBar: tab, screen: screen, remembered: nil, tabGlass: offCenter) == nil, "\(d.name): glass that is not centered (tab bar mid-change) is not used")

            let turned = CGRect(x: 0, y: 0, width: d.size.height, height: d.size.width)
            let turnedTab = CGRect(x: 0, y: turned.maxY - 64, width: turned.width, height: 64)
            #expect(BottomStack.lane(bar: .null, tabBar: turnedTab, screen: turned, remembered: seen) == nil, "\(d.name): edges remembered upright are not used sideways")
        }

        let upright = CGRect(x: 0, y: 0, width: 390, height: 844)
        let sideways = CGRect(x: 0, y: 0, width: 844, height: 390)
        let uprightLane = BottomStack.Lane(minX: 21, maxX: 369, maxY: 697)
        let sidewaysLane = BottomStack.Lane(minX: 102, maxX: 742, maxY: 262)

        func placed(_ lane: BottomStack.Lane, on page: CGRect) -> BottomStack.Insets? {
            BottomStack.insets(lane: lane, page: page)
        }

        #expect(placed(uprightLane, on: upright) != nil, "an upright lane places the row on an upright screen")
        #expect(placed(sidewaysLane, on: sideways) != nil, "a sideways lane places the row on a sideways screen")
        #expect(placed(sidewaysLane, on: upright) == nil, "right after turning back upright, the sideways bar position is not used (it left no room for the list)")
        #expect(placed(uprightLane, on: sideways) == nil, "right after turning sideways, the upright bar position is not used")
        #expect(placed(BottomStack.Lane(minX: 21, maxX: 823, maxY: -172), on: upright) == nil, "a half-turned bar position above the top of the screen is not used")

        let uprightTab = CGRect(x: 0, y: 761, width: 390, height: 83)
        for half in [CGRect(x: 21, y: 270, width: 802, height: 49), CGRect(x: 21, y: 681, width: 373, height: 49)] {
            #expect(BottomStack.rest(bar: half, tabBar: uprightTab, screen: upright) == nil, "a bar position logged while the phone was turning (\(half)) is not remembered")
        }

        let uprightBar = CGRect(x: 21, y: 705, width: 348, height: 48)
        let uprightRest = BottomStack.rest(bar: uprightBar, tabBar: uprightTab, screen: upright)
        let leftOver = BottomStack.lane(bar: CGRect(x: 21, y: 270, width: 802, height: 49), tabBar: uprightTab,
                                        screen: upright, remembered: uprightRest)
        #expect(leftOver == BottomStack.Lane(minX: 21, maxX: 369, maxY: 753), "a bar position left over from before the turn does not pull the row up the screen (got \(String(describing: leftOver)))")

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
        #expect(writes == 1, "the resting music bar is saved once, not on every frame (got \(writes))")
        firstRun.see(sidewaysRest)
        let nextRun = launch()
        #expect(BottomStack.lane(bar: .null, tabBar: uprightTab, screen: upright, remembered: nextRun.rest(width: 390))
                == BottomStack.Lane(minX: 21, maxX: 369, maxY: 753), "right after a relaunch with nothing playing, the row keeps the music bar's edges and gap")
        #expect(nextRun.rest(width: 844) == sidewaysRest, "sideways edges are remembered next to the upright ones")
        #expect(nextRun.rest(width: 402) == nil, "a screen width never seen has no remembered edges")
        disk = Data("junk".utf8)
        #expect(launch().rest(width: 390) == nil, "unreadable saved edges are ignored")

        let shownLayer = BottomStack.Layer(hidden: false, alpha: 1)
        #expect(BottomStack.shows([shownLayer, shownLayer, shownLayer]), "a music bar whose views are all shown counts as shown")
        #expect(!BottomStack.shows([BottomStack.Layer(hidden: true, alpha: 1), shownLayer]), "a hidden music bar counts as gone")
        #expect(!BottomStack.shows([shownLayer, BottomStack.Layer(hidden: true, alpha: 1), shownLayer]), "a music bar whose holder is hidden is invisible, so it counts as gone")
        #expect(!BottomStack.shows([shownLayer, shownLayer, BottomStack.Layer(hidden: false, alpha: 0)]), "a music bar whose holder is faded out is invisible, so it counts as gone")
        #expect(!BottomStack.shows([BottomStack.Layer(hidden: false, alpha: 0.1), BottomStack.Layer(hidden: false, alpha: 0.05)]), "faded holders add up: a bar drawn at 0.5% is invisible")
        #expect(!BottomStack.shows([]), "no view, no music bar")

        let homeTab = CGRect(x: 0, y: 761, width: 390, height: 83)
        let restingBar = CGRect(x: 21, y: 705, width: 348, height: 48)
        let invisible = [shownLayer, BottomStack.Layer(hidden: false, alpha: 0)]
        let seenBar = BottomStack.shows(invisible) ? restingBar : .null
        let homeRest = BottomStack.rest(bar: restingBar, tabBar: homeTab, screen: upright)
        let invisibleLane = BottomStack.lane(bar: seenBar, tabBar: homeTab, screen: upright, remembered: homeRest)
        #expect(invisibleLane == BottomStack.Lane(minX: 21, maxX: 369, maxY: 753), "with the music bar invisible, the bottom row sits one stack gap above the tab bar, not above the invisible bar (got \(String(describing: invisibleLane)))")
        let invisibleBottom = invisibleLane.flatMap { BottomStack.insets(lane: $0, page: upright) }.map { upright.maxY - $0.bottom }
        #expect(invisibleBottom.map { abs($0 - (homeTab.minY - 8)) < 0.01 } == true, "with the music bar invisible, the page dots sit one stack gap above the tab bar (got bottom \(String(describing: invisibleBottom)))")

        let shownTab = CGRect(x: 0, y: 761, width: 390, height: 83)
        let grownBar = CGRect(x: 21, y: 705, width: 348, height: 48)
        let shrunkBar = CGRect(x: 80, y: 770, width: 230, height: 40)
        let page = CGRect(x: 0, y: 0, width: 390, height: 844)
        func wanted(_ bar: CGRect) -> CGFloat {
            let lane = BottomStack.lane(bar: bar, tabBar: shownTab, screen: upright, remembered: uprightRest)!
            return BottomStack.insets(lane: lane, page: page)!.bottom + 40 + PageDotsPlacement.gap
        }
        #expect(wanted(grownBar) != wanted(shrunkBar), "the floating row itself moves with the music bar")
        var room = BottomStack.ScrollRoom()
        let grown = room.room(wanted: wanted(grownBar), pageHeight: 844)
        let shrunk = room.room(wanted: wanted(shrunkBar), pageHeight: 844)
        let grownAgain = room.room(wanted: wanted(grownBar), pageHeight: 844)
        #expect(grown == shrunk && shrunk == grownAgain, "a list's bottom space stays put while the music bar shrinks and grows, so the list never moves and flips the bar back (got \(grown), \(shrunk), \(grownAgain))")
        let turned = room.room(wanted: 60, pageHeight: 390)
        #expect(turned == 60, "a new page height (phone turned) starts over (got \(turned))")

        let lnView = CGRect(x: 0, y: 705, width: 390, height: 48)
        let lnCapsule = CGRect(x: 21, y: 705, width: 348, height: 48)
        #expect(BottomStack.barGlass(view: lnView, capsule: lnCapsule) == lnCapsule, "LNPopup's music bar is measured by its glass capsule, not by its full-width view")
        #expect(BottomStack.barGlass(view: lnCapsule, capsule: nil) == lnCapsule, "a music bar view that is its own capsule (the Apple port's accessory) is measured as it is")
        #expect(BottomStack.barGlass(view: lnView, capsule: .null) == lnView, "a capsule that is not on screen falls back to the bar's view")
        #expect(BottomStack.rest(bar: lnView, tabBar: homeTab, screen: upright) == nil, "a music bar as wide as the screen is never remembered as the row's edges")
        #expect(BottomStack.lane(bar: lnView, tabBar: homeTab, screen: upright, remembered: homeRest) == BottomStack.Lane(minX: 21, maxX: 369, maxY: 697), "a full-width bar view keeps the remembered edges and only sets how high the row sits")
        #expect(BottomStack.lane(bar: lnView, tabBar: homeTab, screen: upright, remembered: nil) == nil, "a full-width bar view with nothing remembered does not stretch the row to the screen edges")
        #expect(BottomStack.lane(bar: .null, tabBar: homeTab, screen: upright,
                               remembered: BottomStack.Rest(minX: 0, maxX: 390, gap: 8, screenWidth: 390)) == nil, "remembered edges as wide as the screen are not used")
        disk = try? JSONEncoder().encode([BottomStack.Rest(minX: 0, maxX: 390, gap: 8, screenWidth: 390)])
        #expect(launch().rest(width: 390) == nil, "full-width edges saved by an earlier build are dropped, so the row and dots go back to the music bar's edges")

        let lnBar = BottomStack.barGlass(view: lnView, capsule: lnCapsule)
        if let lnLane = BottomStack.lane(bar: lnBar, tabBar: homeTab, screen: upright, remembered: nil),
           let lnRow = BottomStack.insets(lane: lnLane, page: upright) {
            let row = CGRect(x: lnRow.leading, y: upright.maxY - lnRow.bottom - 56, width: upright.width - lnRow.leading - lnRow.trailing, height: 56)
            #expect(near(row.minX, lnCapsule.minX, within: 0.01) && near(row.maxX, lnCapsule.maxX, within: 0.01), "a floating row ends at the music bar's glass edges (got \(row.minX)...\(row.maxX) vs \(lnCapsule.minX)...\(lnCapsule.maxX))")
        } else {
            Issue.record("the row is placed from LNPopup's measured capsule")
        }

        let sheetPage = CGRect(x: 0, y: 59, width: 390, height: 785)
        let listBox = CGRect(x: 16, y: 140, width: 358, height: 72)
        #expect(BottomStack.sheetInsets(box: listBox, page: sheetPage)
                == BottomStack.Insets(leading: 16, trailing: 16, bottom: BottomStack.sheetGap), "in the Settings sheet Import Audio sits at the bottom, as wide as the list's boxes")
        #expect(BottomStack.sheetInsets(box: .null, page: sheetPage)
                == BottomStack.Insets(leading: Design.List.side, trailing: Design.List.side, bottom: BottomStack.sheetGap), "before the list's boxes are measured it keeps the list's usual side margin")
    }

    @Test func anAccessoryHoldsItsLaneOnlyWhileAskedTo() {
        let rest = BottomStack.Lane(minX: 21, maxX: 369, maxY: 697)
        let flying = BottomStack.Lane(minX: 21, maxX: 369, maxY: 200)
        #expect(BottomStack.lane(live: flying, held: rest, holds: true) == rest, "while Now Playing opens, a holding accessory keeps its place instead of riding up with the music bar")
        #expect(BottomStack.lane(live: rest, held: flying, holds: false) == rest, "otherwise every accessory follows the music bar's lane")
        #expect(BottomStack.lane(live: rest, held: nil, holds: true) == rest, "with nothing held yet, the live lane is used")
    }

    @Test func theListMakesRoomForTheAccessoryAboveTheBar() {
        let insets = BottomStack.Insets(leading: 21, trailing: 21, bottom: 147)
        #expect(BottomStack.room(insets: insets, accessoryHeight: 50) == 147 + 50 + PageDotsPlacement.gap, "a list scrolls its last row clear of the accessory and one gap more")
        #expect(BottomStack.room(insets: nil, accessoryHeight: 50) == BottomStack.unplacedRoom, "before the music bar is measured the list keeps a fixed room")
    }

    @Test func risesOnceAboveTheKeyboard() {
        let page = CGRect(x: 0, y: 0, width: 393, height: 852)
        #expect(BottomStack.keyboardOverlap(page: page, shown: page) == 0, "no keyboard, no overlap")
        let shown = CGRect(x: 0, y: 0, width: 393, height: 516)
        #expect(BottomStack.keyboardOverlap(page: page, shown: shown) == 336, "the keyboard covers what the page lost")
        #expect(BottomStack.keyboardOverlap(page: .null, shown: shown) == 0, "an unmeasured page never lifts the row")
        #expect(BottomStack.keyboardOverlap(page: shown, shown: page) == 0, "a page measured shorter than what is shown never lowers the row")
        #expect(BottomStack.aboveKeyboard(placed: 110, overlap: 0) == 110, "without the keyboard the row keeps its lane")
        #expect(BottomStack.aboveKeyboard(placed: 110, overlap: 336) == BottomStack.keyboardGap,
                "with the keyboard up the row sits one gap above it, never its lane height above it (owner, Dec 16: it jumped too high)")
        #expect(BottomStack.aboveKeyboard(placed: 110, overlap: 50) == 60, "mid-rise the row rides the keyboard down from its lane, one move")
        let rises = stride(from: 0.0, through: 336.0, by: 12).map { 852 - $0 - BottomStack.aboveKeyboard(placed: 110, overlap: $0) }
        #expect(zip(rises, rises.dropFirst()).allSatisfy { $0 >= $1 }, "as the keyboard rises the row only ever rises, never jumps back down")
    }

    @Test func anAccessoryWaitsWhileTheBarsPlaceIsUnknown() {
        let held = BottomStack.Lane(minX: 16, maxX: 386, maxY: 760)
        #expect(!BottomStack.settled(live: nil, held: held), "after Now Playing closes the bar's place can be unknown for a moment: the accessory keeps its place instead of falling to its default spot over the music bar (owner, Dec 16)")
        #expect(BottomStack.settled(live: nil, held: nil), "with nothing held there is nothing to wait for")
        #expect(BottomStack.settled(live: held, held: held), "the bar back at its place lets the accessory follow it again")
    }
}
