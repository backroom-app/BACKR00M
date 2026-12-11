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

let home = PageDotsPlacement.center(container: pager, lane: lane)
check(abs(home.y - (700 - 8 - 11.5)) < 0.01, "the dots sit one gap above the music bar")
check(abs(home.x - 195) < 0.01, "the dots lie flat in the middle; nothing in the bottom row turns them")

let pill = PageDotsPlacement.pillSize(count: 2)
check(pill == CGSize(width: 2 * 7 + 7 + 22, height: 23), "the pill is the dots plus padding (got \(pill))")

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
