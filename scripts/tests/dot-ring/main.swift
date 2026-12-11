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
check(times.allSatisfy { t in DotRing.dots(at: t).allSatisfy { abs(($0.x * $0.x + $0.y * $0.y).squareRoot() - 1) < 1e-9 } },
      "every dot sits on one flat circle, so the ring never floats off its middle")
check(times.allSatisfy { t in
    let dots = DotRing.dots(at: t)
    return dots.first?.size == dots.map(\.size).max() && dots.last?.size == dots.map(\.size).min()
}, "the leading dot is the biggest and the trail gets smaller behind it, the same at every moment")
for t in times {
    let dots = DotRing.dots(at: t)
    let xs = dots.map(\.x), ys = dots.map(\.y)
    let middleX = ((xs.max() ?? 0) + (xs.min() ?? 0)) / 2
    let middleY = ((ys.max() ?? 0) + (ys.min() ?? 0)) / 2
    let meanX = xs.reduce(0, +) / Double(xs.count), meanY = ys.reduce(0, +) / Double(ys.count)
    check(abs(middleX) < 0.01 && abs(middleY) < 0.01 && abs(meanX) < 0.01 && abs(meanY) < 0.01,
          "the ring stays centered in its box at \(t) (middle \(middleX), \(middleY))")
}
if failures > 0 { exit(1) }
print("dot-ring: ok")
