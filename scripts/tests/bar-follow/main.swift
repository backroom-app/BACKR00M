import CoreGraphics
import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print(ok ? "ok   \(what)" : "FAIL \(what)")
    if !ok { failed = true }
}

let up = CGRect(x: 16, y: 700, width: 358, height: 56)
let down = CGRect(x: 16, y: 760, width: 358, height: 40)
let mid = CGRect(x: 16, y: 730, width: 358, height: 48)

var f = BarFollow()
var done = f.step(live: up, target: down)
check(f.shown == up, "when the bar starts moving the dots stay where the bar is now (got \(f.shown))")
check(!done, "following keeps going while the bar has not reached its end")
done = f.step(live: mid, target: down)
check(f.shown == mid, "mid-move the dots use the bar's live spot, not its end spot (got \(f.shown))")
check(!done, "still moving")
done = f.step(live: down, target: down)
check(f.shown == down && !done, "arrived; waits one more frame to be sure it stopped")
done = f.step(live: down, target: down)
check(done, "stops following once the bar sits still at its end")

var g = BarFollow()
_ = g.step(live: up, target: down)
_ = g.step(live: up, target: down)
_ = g.step(live: up, target: down)
check(g.shown == up, "a bar whose move has not begun yet is not skipped ahead")

exit(failed ? 1 : 0)
