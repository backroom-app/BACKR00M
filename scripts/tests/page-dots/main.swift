import CoreGraphics
import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print(ok ? "ok   \(what)" : "FAIL \(what)")
    if !ok { failed = true }
}

let pager = CGRect(x: 0, y: 0, width: 390, height: 844)
let bar = CGRect(x: 16, y: 700, width: 358, height: 56)
let noButton = CGRect.null

let barOnly = PageDotsPlacement.centerY(container: pager, bar: bar, button: noButton)
check(abs(barOnly - (700 - 8 - 11.5)) < 0.01, "with no floating button the dots sit just above the music bar")

let importAudio = CGRect(x: 16, y: 620, width: 358, height: 50)
let above = PageDotsPlacement.centerY(container: pager, bar: bar, button: importAudio)
check(above + 11.5 <= 620 - 8 + 0.01, "a floating button on screen pushes the dots above it (got \(above))")

let offscreen = CGRect(x: 406, y: 620, width: 358, height: 50)
let besidePage = PageDotsPlacement.centerY(container: pager, bar: bar, button: offscreen)
check(abs(besidePage - barOnly) < 0.01, "a button on the page beside the shown one does not move the dots")

let noBar = PageDotsPlacement.centerY(container: pager, bar: .null, button: importAudio)
check(noBar + 11.5 <= 620 - 8 + 0.01, "with the bar hidden the dots still clear the button")

let halfway = CGRect(x: 211, y: 620, width: 358, height: 50)
let mid = PageDotsPlacement.centerY(container: pager, bar: bar, button: halfway)
let expectedMid = (barOnly + above) / 2
check(abs(mid - expectedMid) < 0.5, "halfway through the swipe the dots sit halfway between (got \(mid), want \(expectedMid))")

let quarter = CGRect(x: 113.5, y: 620, width: 358, height: 50)
let q = PageDotsPlacement.centerY(container: pager, bar: bar, button: quarter)
check(abs(q - (barOnly + (above - barOnly) * 0.75)) < 0.5, "the dots move with the page, not in one jump (got \(q))")

exit(failed ? 1 : 0)
