import SwiftUI

func fidget() {
    let t = Date()
    func finger(_ moves: [CGFloat], release velocity: CGFloat, on page: Int = 1, drag: inout PageSwipeDrag, at time: Date) -> Int {
        for dx in moves { _ = drag.changed(dx, index: page, count: 4, now: time) }
        return drag.ended(velocity: velocity, index: page, count: 4, now: time).target
    }

    var a = PageSwipeDrag()
    expect(finger([-20, -120, -40, 40, 120], release: 0, drag: &a, at: t), 0,
           "one touch: toward the next page, then across to the previous side and let go there lands the previous page")

    var b = PageSwipeDrag()
    expect(finger([-20, -120, 30, -120], release: 0, drag: &b, at: t), 2,
           "one touch: next, previous side, next again and let go lands the next page")

    var c = PageSwipeDrag()
    expect(finger([-20, -200, -90], release: 250, drag: &c, at: t), 1,
           "one touch: pulled far toward the next page, then moving back when let go cancels it")

    var d = PageSwipeDrag()
    expect(finger([20, 200, 90], release: -250, drag: &d, at: t), 1,
           "one touch: pulled far toward the previous page, then moving back when let go cancels it")

    var e = PageSwipeDrag()
    _ = finger([-30], release: -900, drag: &e, at: t)
    expect(finger([200, 50], release: -200, drag: &e, at: t.addingTimeInterval(mid(0.07))), 2,
           "catching a slide to the next page, pulling it back, then pushing it on again lands the next page")

    var f = PageSwipeDrag()
    _ = finger([-30], release: -900, drag: &f, at: t)
    expect(finger([-50, 150], release: 250, drag: &f, at: t.addingTimeInterval(mid(0.07))), 1,
           "catching a slide to the next page and moving it back when let go stays")

    var g = PageSwipeDrag()
    _ = finger([-40], release: 0, drag: &g, at: t)
    expect(finger([-30, 40, -60], release: -300, drag: &g, at: t.addingTimeInterval(mid(0.05))), 2,
           "catching a page springing back and wiggling it, then moving on when let go lands the next page")

    var h = PageSwipeDrag()
    var page = 1
    var now = t
    for (moves, velocity) in [([CGFloat(-30)], CGFloat(-900)), ([60], 900), ([-60], -900), ([60], 900)] {
        let target = finger(moves, release: velocity, on: page, drag: &h, at: now)
        if h.landed(target) { page = target }
        now = now.addingTimeInterval(1)
    }
    expect(page, 1, "ping pong between two pages with separate flicks ends where the last flick sends it")
}

func caughtWhereSeen() {
    let t = Date()
    for (landsPage, spring, name) in [(true, PageSwipeLanding.slideSpring, "slide"),
                                      (false, PageSwipeLanding.settleSpring, "spring back")] {
        let slide = PageSlide(from: -60, to: landsPage ? -390 : 0, start: t, landsPage: landsPage)
        var worst: CGFloat = 0
        for ms in stride(from: 0, through: 1000, by: 10) {
            let time = Double(ms) / 1000
            let seen = -60 + CGFloat(spring.value(target: Double(slide.to + 60), time: time))
            worst = max(worst, abs(slide.offset(at: t.addingTimeInterval(time)) - seen))
        }
        if worst > 1 { print("FAIL a page caught mid-\(name) is picked up where it is on screen: off by \(Int(worst)) pt"); failures += 1 }
    }
}

func releaseIsSeamless() {
    let t = Date()
    var drag = PageSwipeDrag()
    _ = drag.changed(-150, index: 1, count: 4, now: t)
    _ = drag.ended(velocity: -600, index: 1, count: 4, now: t)
    if abs(drag.slideOffset(at: t) - -150) > 0.5 { print("FAIL letting go starts the slide where the finger left the page: \(drag.slideOffset(at: t))"); failures += 1 }
    if drag.slideOffset(at: t.addingTimeInterval(2)) != -390 || drag.sliding(at: t.addingTimeInterval(2)) {
        print("FAIL the slide ends exactly one page over"); failures += 1
    }
}

func mid(_ atOldSpeed: Double) -> Double {
    atOldSpeed * PageSwipeLanding.slideSpring.response / 0.35
}

func flickCarriesSpeed() {
    let t = Date()
    var hard = PageSwipeDrag()
    _ = hard.changed(-60, index: 1, count: 4, now: t)
    _ = hard.ended(velocity: -3000, index: 1, count: 4, now: t)
    var soft = PageSwipeDrag()
    _ = soft.changed(-60, index: 1, count: 4, now: t)
    _ = soft.ended(velocity: -500, index: 1, count: 4, now: t)
    let early = t.addingTimeInterval(0.03)
    let hardMoved = -60 - hard.slideOffset(at: early)
    let softMoved = -60 - soft.slideOffset(at: early)
    if !(hardMoved > softMoved * 1.5) {
        print("FAIL a hard flick sends the page off faster than a soft one: hard \(Int(hardMoved)) pt, soft \(Int(softMoved)) pt")
        failures += 1
    }
    if !(abs(hardMoved - 3000 * 0.03) < 40) {
        print("FAIL the page leaves at the finger's speed: moved \(Int(hardMoved)) pt in 30 ms, finger would move 90")
        failures += 1
    }
    var worst: CGFloat = 0
    for ms in stride(from: 0, through: 1000, by: 5) {
        worst = min(worst, hard.slideOffset(at: t.addingTimeInterval(Double(ms) / 1000)) + 390)
    }
    if worst < -0.5 { print("FAIL a hard flick never slides past the next page: \(Int(worst)) pt past"); failures += 1 }
}
