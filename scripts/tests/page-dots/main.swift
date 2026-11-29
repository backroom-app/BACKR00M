import CoreGraphics
import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print(ok ? "ok   \(what)" : "FAIL \(what)")
    if !ok { failed = true }
}

let pager = CGRect(x: 0, y: 0, width: 390, height: 844)
let bar = CGRect(x: 16, y: 700, width: 358, height: 56)
let room = PageDotsPlacement.besideRoom
let settled = CGRect(x: 16 + room, y: 640, width: 358 - room, height: 50)
func shifted(_ dx: CGFloat) -> CGRect { settled.offsetBy(dx: dx, dy: 0) }

let home = PageDotsPlacement.spot(container: pager, bar: bar, button: .null)
check(abs(home.center.y - (700 - 8 - 11.5)) < 0.01, "with no floating button the dots sit just above the music bar")
check(abs(home.center.x - 195) < 0.01 && home.degrees == 0, "with no floating button the dots lie flat in the middle")

let there = PageDotsPlacement.spot(container: pager, bar: bar, button: settled)
check(there.degrees == 90, "on the page with the button the pill stands upright (got \(there.degrees))")
check(abs(there.center.x - (settled.minX - 8 - 11.5)) < 0.01, "the upright pill sits one gap left of the button")
check(abs(there.center.y - settled.midY) < 0.01, "the upright pill is centered on the button's line")
check(there.center.x - 11.5 >= 16 - 0.01, "the upright pill keeps the screen-edge inset")

let away = PageDotsPlacement.spot(container: pager, bar: bar, button: shifted(390))
check(away == home, "a button one page away leaves the dots flat at home")

let half = PageDotsPlacement.spot(container: pager, bar: bar, button: shifted(195))
check(abs(half.degrees - 45) < 0.01, "halfway through the swipe the pill is turned halfway (got \(half.degrees))")
check(abs(half.center.x - (home.center.x + there.center.x) / 2) < 0.5, "halfway through the swipe the pill is halfway to its spot")

for step in stride(from: 0.0, through: 1.0, by: 0.1) {
    let s = PageDotsPlacement.spot(container: pager, bar: bar, button: shifted(390 * (1 - step)))
    let slid = (s.center.x - home.center.x) / (there.center.x - home.center.x)
    if abs(slid - s.degrees / 90) > 0.001 { check(false, "turn and slide end together (at \(step): slid \(slid), turned \(s.degrees / 90))") }
}
check(true, "turn and slide move together the whole way")

let back = PageDotsPlacement.spot(container: pager, bar: bar, button: shifted(-195))
check(abs(back.degrees - 45) < 0.01, "swiping either way turns the pill by how far the button is from its spot")

exit(failed ? 1 : 0)
