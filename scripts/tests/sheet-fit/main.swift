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
      "content taller than half the screen that still fits opens at its own height, not half")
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
check(SheetFit.need(sheet: 400, overflow: 260) == 660, "a list running 260 points past the bottom needs the sheet 260 points taller")
check(SheetFit.need(sheet: 400, overflow: -150) == 250, "a list leaving 150 points empty at the bottom needs the sheet 150 points shorter")
check(SheetFit.need(sheet: 400, overflow: nil) == 400, "a sheet with no scrolling list is as tall as what it shows")
exit(failed ? 1 : 0)
