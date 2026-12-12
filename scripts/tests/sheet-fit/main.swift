import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    if !ok {
        print("FAIL", what)
        failed = true
    }
}

let full: CGFloat = 800

check(SheetFit.heights(after: .measuring, need: 300, full: full) == .fits(300),
      "a sheet whose content fits opens at the content's height, with no empty space under it")
check(SheetFit.heights(after: .measuring, need: 88, full: full) == .fits(88),
      "a sheet showing one thing is as short as that thing")
check(SheetFit.heights(after: .measuring, need: 620, full: full) == .fits(620),
      "a card (no list) taller than half the screen that still fits opens at its own height")
check(SheetFit.heights(after: .measuring, need: 1400, full: full) == .grows,
      "a sheet whose content doesn't fit opens half and can grow to full screen")
check(SheetFit.heights(after: .fits(300), need: 1400, full: full) == .grows,
      "a list that fills in after opening and no longer fits can grow")
check(SheetFit.heights(after: .grows, need: 420, full: full) == .fits(420),
      "a list filtered down to what fits goes back to its content's height")
check(SheetFit.heights(after: .fits(300), need: 300.4, full: full) == .fits(300),
      "half a point of rounding does not move the sheet")
check(SheetFit.heights(after: .fits(300), need: 299.2, full: full) == .fits(300),
      "a sheet never shrinks by less than a point")
check(SheetFit.heights(after: .measuring, need: 300.2, full: full) == .fits(301),
      "the fitted height is rounded up so the content never needs to scroll")
check(SheetFit.heights(after: .measuring, need: 0, full: full) == .measuring,
      "nothing is decided before the sheet is laid out")
check(SheetFit.heights(after: .measuring, need: 300, full: 0) == .measuring,
      "nothing is decided before the screen height is known")
check(SheetFit.heights(after: .measuring, need: full, full: full) == .fits(full),
      "content exactly as tall as the screen opens full, with nothing to drag")
check(SheetFit.Heights.grows.showsDragBar, "a sheet that can grow shows the drag bar")
check(!SheetFit.Heights.fits(300).showsDragBar, "a sheet that fits its content shows no drag bar and cannot be dragged taller")
check(!SheetFit.Heights.measuring.showsDragBar, "no drag bar while measuring")
var fitter = SheetFit.Fitter()
fitter.list(360, full: full)
fitter.own(400, full: full)
fitter.room(400, full: full)
check(fitter.heights == .fits(360), "a list 360 points tall with its top bar makes the sheet 360 points tall, whatever height it was measured at")
var tall = SheetFit.Fitter()
tall.list(620, full: full)
check(tall.heights == .grows, "a list taller than half the screen that still fits opens half and can grow to full screen")
tall.list(300, full: full)
check(tall.heights == .fits(300), "a list filtered down below half the screen goes back to its content's height")
var halfList = SheetFit.Fitter()
halfList.list(full / 2, full: full)
check(halfList.heights == .fits(full / 2), "a list exactly half the screen tall opens at its own height")
var card = SheetFit.Fitter()
card.own(180, full: full)
check(card.heights == .measuring, "a sheet with no list waits for its room before fitting")
card.room(400, full: full)
check(card.heights == .fits(180), "a sheet with no list is as tall as what it shows")
card.room(180, full: full)
check(card.heights == .fits(180), "a sheet that now fills its room with no list keeps its height")
var replied = SheetFit.Fitter()
replied.footer(80, full: full)
replied.list(300, full: full)
check(replied.heights == .fits(380), "a list with a reply bar under it makes the sheet as tall as both, so the list is never cut off")
var tallReply = SheetFit.Fitter()
tallReply.list(360, full: full)
tallReply.footer(80, full: full)
check(tallReply.heights == .grows, "a list and its reply bar together taller than half the screen open half and can grow")
check(SheetFit.heights(after: .fits(180), need: nil, full: full) == .fits(180), "nothing new to measure leaves the sheet as it is")
check(SheetFit.listNeed(content: CGSize(width: 390, height: 900), insetTop: 100, container: CGSize(width: 390, height: 400)) == 1000,
      "a list needs its content and its top inset (top bar), never the sheet's current height")
check(SheetFit.listNeed(content: CGSize(width: 1400, height: 180), insetTop: 0, container: CGSize(width: 390, height: 180)) == nil,
      "a sideways shelf inside the sheet is not the sheet's list")
check(SheetFit.listNeed(content: .zero, insetTop: 0, container: CGSize(width: 390, height: 400)) == nil,
      "an empty list before it loads says nothing")
exit(failed ? 1 : 0)
