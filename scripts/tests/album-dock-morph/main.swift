import Foundation

var failures = 0
func check(_ ok: Bool, _ what: String) {
    if ok { print("ok: \(what)") } else { print("FAIL: \(what)"); failures += 1 }
}
func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.0001 }

let pill = CGSize(width: 160, height: 48)
let circle = CGSize(width: 44, height: 44)
check(AlbumDockPath.glass(from: pill, to: circle, progress: 0) == pill, "on the wheel the Edit glass is the pill")
check(AlbumDockPath.glass(from: pill, to: circle, progress: 1) == circle, "docked, the glass is the top-bar circle")
let half = AlbumDockPath.glass(from: pill, to: circle, progress: 0.5)
check(near(half.width, 102) && near(half.height, 46), "halfway the glass is halfway between pill and circle")
var last = pill.width
var shrinks = true
for step in 1...20 {
    let width = AlbumDockPath.glass(from: pill, to: circle, progress: CGFloat(step) / 20).width
    if width > last { shrinks = false }
    last = width
}
check(shrinks, "the glass shrinks smoothly the whole way, never jumping")
let overshoot = AlbumDockPath.glass(from: pill, to: circle, progress: 1.3)
check(overshoot.width >= circle.width && overshoot.height >= circle.height, "a spring overshoot never shrinks the glass below the circle")
let back = AlbumDockPath.glass(from: pill, to: circle, progress: -0.2)
check(back.width <= pill.width, "a spring overshoot on the way back never grows the pill past its size")

check(near(AlbumDockPath.labelShare(0), 1), "on the wheel the pill's text is fully there")
check(near(AlbumDockPath.labelShare(1), 0), "docked, only the glyph is left")
check(AlbumDockPath.labelShare(0.3) < 1 && AlbumDockPath.labelShare(0.3) > 0, "the text fades while the glass shrinks")
check(near(AlbumDockPath.labelShare(-0.2), 1) && near(AlbumDockPath.labelShare(1.2), 0), "overshoot keeps the text share between none and all")

check(near(AlbumDockPath.emergeOpacity(0), 0), "the Edit glass starts hidden inside the Play pill")
check(near(AlbumDockPath.emergeOpacity(1), 1), "docked, the Edit glass is fully there")
check(AlbumDockPath.emergeOpacity(0.5) == 1, "the glass is solid well before it settles, so it never vanishes at the end")

if failures > 0 { exit(1) }
