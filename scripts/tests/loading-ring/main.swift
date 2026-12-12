import Foundation

var failures = 0
func check(_ ok: Bool, _ what: String) {
    if !ok {
        print("FAIL: \(what)")
        failures += 1
    }
}

func distance(_ one: LoadingRing.Point, _ two: LoadingRing.Point) -> Double {
    let dx = one.x - two.x, dy = one.y - two.y
    return (dx * dx + dy * dy).squareRoot()
}

func wrapped(_ angle: Double) -> Double {
    let turn = 2 * Double.pi
    let a = angle.truncatingRemainder(dividingBy: turn)
    let b = a > Double.pi ? a - turn : a < -Double.pi ? a + turn : a
    return b
}

let frame = 1.0 / 120
let times = stride(from: 0.0, through: 12.0, by: frame).map { $0 }
let degree = Double.pi / 180

for t in times {
    let pose = LoadingRing.pose(at: t)
    check(pose.tip >= LoadingRing.tipLeast - 1e-9 && pose.tip <= LoadingRing.tipMost + 1e-9,
          "the ring tips between \(LoadingRing.tipLeast / degree) and \(LoadingRing.tipMost / degree) degrees at \(t)")
    check(pose.tip > 5 * degree, "the ring always leans a little, so it always reads as 3D, at \(t)")
    check(pose.tip < 75 * degree, "the ring never turns edge-on into a thin line at \(t)")
    let outline = LoadingRing.outline(at: t)
    let xs = outline.map(\.x), ys = outline.map(\.y)
    check(xs.allSatisfy { abs($0) <= 1 + 1e-9 } && ys.allSatisfy { abs($0) <= 1 + 1e-9 }, "the ring stays inside its box at \(t)")
    let middleX = ((xs.max() ?? 0) + (xs.min() ?? 0)) / 2, middleY = ((ys.max() ?? 0) + (ys.min() ?? 0)) / 2
    let meanX = xs.reduce(0, +) / Double(xs.count), meanY = ys.reduce(0, +) / Double(ys.count)
    check(abs(middleX) < 1e-6 && abs(middleY) < 1e-6 && abs(meanX) < 1e-6 && abs(meanY) < 1e-6,
          "the ring stays centered in its box at \(t) (middle \(middleX), \(middleY)): no near side drawn bigger")
    let far = outline.map { ($0.x * $0.x + $0.y * $0.y).squareRoot() }.max() ?? 0
    check(abs(far - 1) < 0.01, "the ring's long side always spans the whole box at \(t) (\(far))")
}

for (a, b) in zip(times, times.dropFirst()) {
    let one = LoadingRing.outline(at: a), two = LoadingRing.outline(at: b)
    let jump = zip(one, two).map { distance($0, $1) }.max() ?? 0
    check(jump < 0.08, "the ring moves smoothly from frame to frame at \(a) (a point jumped \(jump))")
}

let spins = times.prefix(Int(LoadingRing.spinPeriod / frame) + 1).map { LoadingRing.pose(at: $0).spin }
let spinSteps = zip(spins, spins.dropFirst()).map { wrapped($1 - $0) }
check(spinSteps.allSatisfy { abs($0 - spinSteps[0]) < 1e-6 } && abs(spinSteps[0]) > 0,
      "the ring spins flat at one steady pace, like a pinwheel")
check(abs(abs(spinSteps.reduce(0, +)) - 2 * Double.pi) < 0.05, "the ring spins one full turn every \(LoadingRing.spinPeriod) s")
let turns = times.prefix(Int(LoadingRing.turnPeriod / frame) + 1).map { LoadingRing.pose(at: $0).turn }
let turnSteps = zip(turns, turns.dropFirst()).map { wrapped($1 - $0) }
check(abs(abs(turnSteps.reduce(0, +)) - 2 * Double.pi) < 0.05, "the way the ring leans goes all the way around every \(LoadingRing.turnPeriod) s")
check(turnSteps.allSatisfy { abs($0 - turnSteps[0]) < 1e-6 }, "the lean turns at one steady pace")
let tips = times.map { LoadingRing.pose(at: $0).tip }
check((tips.max() ?? 0) - (tips.min() ?? 0) > 30 * degree, "the ring tips toward you and back, not one fixed lean")

let lit = times.prefix(200).map { LoadingRing.point(0, at: LoadingRing.pose(at: $0)) }
check(zip(lit, lit.dropFirst()).contains { abs($0.x - $1.x) > 0.01 || abs($0.y - $1.y) > 0.01 }, "the ring's bright spot travels around it, so the spin shows")

for t in [0.3, 1.1, 2.9, 4.4] {
    let one = LoadingRing.pose(at: t), two = LoadingRing.pose(at: t + LoadingRing.loop)
    check(abs(wrapped(one.spin - two.spin)) < 1e-6 && abs(one.tip - two.tip) < 1e-6 && abs(wrapped(one.turn - two.turn)) < 1e-6,
          "the motion repeats exactly every \(LoadingRing.loop) s, the same look every time")
}
let now = Date().timeIntervalSinceReferenceDate
let a = LoadingRing.outline(at: now), b = LoadingRing.outline(at: now + frame)
check(zip(a, b).allSatisfy { abs($0.x - $1.x) < 0.08 && abs($0.y - $1.y) < 0.08 }, "smooth at today's clock time too")

check(!LoadingRing.glass.isEmpty && LoadingRing.glass.allSatisfy { $0.opacity > 0 && $0.opacity <= 1 && $0.at >= 0 && $0.at <= 1 },
      "the glass light goes around the ring with see-through to bright white")
check((LoadingRing.glass.map(\.opacity).max() ?? 0) - (LoadingRing.glass.map(\.opacity).min() ?? 0) > 0.4,
      "the glass is brighter on one side, so its spin shows")
check(LoadingRing.glass.first?.opacity == LoadingRing.glass.last?.opacity, "the light has no seam where it meets itself")

if failures > 0 { exit(1) }
print("loading-ring: ok")
