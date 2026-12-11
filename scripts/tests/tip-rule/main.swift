import Foundation

var failures = 0
func check(_ ok: Bool, _ what: String) {
    if !ok { print("FAIL: \(what)"); failures += 1 }
}

let screen = CGRect(x: 0, y: 0, width: 402, height: 874)
let musicBar = CGRect(x: 16, y: 742, width: 370, height: 56)
let tabBar = CGRect(x: 16, y: 806, width: 370, height: 62)
let clear = TipRule.clearArea(screen: screen, top: 62, bottomBars: [musicBar, tabBar])
check(clear == CGRect(x: 0, y: 62, width: 402, height: 680), "the clear area runs from under the status bar to the top of the music bar")
check(TipRule.clearArea(screen: screen, top: 62, bottomBars: [.null, tabBar]) == CGRect(x: 0, y: 62, width: 402, height: 744),
      "with no music bar the clear area ends at the tab bar")
check(TipRule.clearArea(screen: screen, top: 62, bottomBars: []) == CGRect(x: 0, y: 62, width: 402, height: 812),
      "with no bars the clear area ends at the bottom of the screen")
let lyrics = CGRect(x: 0, y: 300, width: 402, height: 300)
check(TipRule.clearArea(screen: screen, top: 62, bottomBars: [musicBar], within: lyrics) == lyrics,
      "a target inside a smaller scrolling area must be inside that area")

let row = CGRect(x: 51, y: 500, width: 300, height: 20)
check(TipRule.mayShow(target: row, clear: clear, works: true), "a row fully on screen gets its tip")
check(!TipRule.mayShow(target: row, clear: clear, works: false), "no tip for an action that doesn't work there (a song not in the library can't be swiped)")
check(!TipRule.mayShow(target: row.offsetBy(dx: 0, dy: 400), clear: clear, works: true), "no tip for a row below the screen")
check(!TipRule.mayShow(target: row.offsetBy(dx: 0, dy: 235), clear: clear, works: true), "no tip for a row under the music bar")
check(!TipRule.mayShow(target: row.offsetBy(dx: 0, dy: -445), clear: clear, works: true), "no tip for a row under the status bar")
check(!TipRule.mayShow(target: CGRect(x: 51, y: 250, width: 300, height: 100), clear: lyrics, works: true),
      "no tip for a lyric line half scrolled out of the lyrics")
check(!TipRule.mayShow(target: .null, clear: clear, works: true), "no tip before the target has a place")
check(!TipRule.mayShow(target: .zero, clear: clear, works: true), "no tip for a target with no size")
check(!TipRule.mayShow(target: row, clear: .null, works: true), "no tip when there is no screen")
check(TipRule.mayShow(target: musicBar, clear: screen, works: true), "the music bar tip shows while the whole bar is on screen")
check(!TipRule.mayShow(target: musicBar.offsetBy(dx: 0, dy: 100), clear: screen, works: true), "no music bar tip while the bar slides off")

if failures > 0 { exit(1) }
print("tip rule ok")
