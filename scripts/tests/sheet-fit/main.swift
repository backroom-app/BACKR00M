import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    if !ok {
        print("FAIL", what)
        failed = true
    }
}

check(!SheetFit.Measure(content: 88, shown: 380).grows, "a sheet showing one thing stays at half height")
check(SheetFit.Measure(content: 1400, shown: 380).grows, "a sheet showing a long list can grow to full screen")
check(!SheetFit.Measure(content: 380, shown: 380).grows, "content exactly as tall as the half sheet stays half")
check(!SheetFit.Measure(content: 380.5, shown: 380).grows, "half a point of rounding does not make a sheet grow")
check(!SheetFit.Measure(content: 500, shown: 0).grows, "nothing is decided before the sheet is laid out")
check(SheetFit.showsDragBar(heights: 2, reachesFull: true), "a half sheet that can grow to full shows the drag bar")
check(!SheetFit.showsDragBar(heights: 1, reachesFull: false), "a half-only sheet shows no drag bar")
check(!SheetFit.showsDragBar(heights: 1, reachesFull: true), "a full-only sheet shows no drag bar")
check(!SheetFit.showsDragBar(heights: 2, reachesFull: false), "two sizes that never reach full show no drag bar")
exit(failed ? 1 : 0)
