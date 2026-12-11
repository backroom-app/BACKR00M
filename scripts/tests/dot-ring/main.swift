import Foundation

var failures = 0
func check(_ ok: Bool, _ what: String) {
    if !ok {
        print("FAIL: \(what)")
        failures += 1
    }
}

let times = stride(from: 0.0, through: 6.0, by: 0.05).map { $0 }
for t in times {
    let dots = DotRing.dots(at: t)
    check(dots.count == DotRing.count, "\(DotRing.count) dots at \(t)")
    check(dots.allSatisfy { abs($0.x) <= 1.0001 && abs($0.y) <= 1.0001 }, "dots stay inside the ring's box at \(t)")
    check(dots.allSatisfy { $0.size > 0 && $0.size <= 1 && $0.opacity > 0 && $0.opacity <= 1 }, "sizes and opacities stay in 0...1 at \(t)")
    for near in dots {
        for far in dots where near.size > far.size + 1e-9 {
            check(near.opacity >= far.opacity, "a nearer (bigger) dot is never fainter than a farther one at \(t)")
        }
    }
}
let start = DotRing.dots(at: 0)
let later = DotRing.dots(at: 0.3)
check(zip(start, later).contains { abs($0.x - $1.x) > 0.05 || abs($0.y - $1.y) > 0.05 }, "the dots move around the ring")
check(times.contains { t in
    let sizes = DotRing.dots(at: t).map(\.size)
    return (sizes.max() ?? 0) - (sizes.min() ?? 0) > 0.3
}, "the ring turns in 3D: near dots are bigger than far ones")
let outlines = times.map { t -> Double in
    let dots = DotRing.dots(at: t)
    let width = (dots.map(\.x).max() ?? 0) - (dots.map(\.x).min() ?? 0)
    let height = (dots.map(\.y).max() ?? 0) - (dots.map(\.y).min() ?? 0)
    return width - height
}
check((outlines.max() ?? 0) - (outlines.min() ?? 0) > 0.3, "the ring's outline turns, so it is not a flat circle")
if failures > 0 { exit(1) }
print("dot-ring: ok")
