import Foundation

var failed = false
func check(_ ok: Bool, _ what: String) {
    print(ok ? "ok   \(what)" : "FAIL \(what)")
    if !ok { failed = true }
}

func symbol(_ page: HomePage, favorites: Int = 3, unread: Int = 0) -> String {
    HomePage.floatingCircle(on: page, favorites: favorites, unread: unread).symbol
}

for step in 1...10 {
    let share = Double(step) / 10
    let back = HomePage.floatingFade(on: .settings, toward: .social, fraction: share)
    check(back.from == .social && back.to == .social, "Settings to Social at \(step * 10)%: the pill turns into the bell (got \(symbol(back.from)) to \(symbol(back.to)))")
}

let leaving = HomePage.floatingFade(on: .social, toward: .library, fraction: 0.3)
check(leaving == FloatingCircleFade(from: .social, to: .library, share: 0.3), "Social to Library: the bell turns into the star with the finger (got \(leaving))")

let entering = HomePage.floatingFade(on: .library, toward: .social, fraction: 0.8)
check(entering == FloatingCircleFade(from: .library, to: .social, share: 0.8), "Library to Social: the star turns into the bell with the finger (got \(entering))")

let toPill = HomePage.floatingFade(on: .social, toward: .settings, fraction: 0.4)
check(toPill.from == .social && toPill.to == .social, "Social to Settings: the bell stays while it grows into the pill (got \(toPill))")

for page in [HomePage.library, .social] {
    let rest = HomePage.floatingFade(on: page, toward: nil, fraction: 0)
    check(rest.from == page && rest.to == page, "resting on \(page.title) shows only its own symbol (got \(rest))")
}

check(symbol(.library, favorites: 3) == "star.fill", "the Library star is filled with favorites")
check(symbol(.library, favorites: 0) == "star", "the Library star is an outline with no favorites")
check(symbol(.social, unread: 0) == "bell", "the bell is an outline with no notifications")
check(symbol(.social, unread: 6) == "bell.fill", "the bell is filled with notifications")
check(HomePage.floatingCircle(on: .social, favorites: 3, unread: 6).count == 6, "the bell shows how many notifications there are")
check(HomePage.floatingCircle(on: .library, favorites: 3, unread: 6).count == 3, "the star shows how many favorites there are")
check(HomePage.floatingCircle(on: .library, favorites: 0, unread: 6).count == 0, "the star shows no count with no favorites")

check(HomePage.floatingCircle(on: .library, favorites: 7, unread: 0).countText == "7", "a small count shows as is")
check(HomePage.floatingCircle(on: .library, favorites: 99, unread: 0).countText == "99", "99 still shows as 99")
check(HomePage.floatingCircle(on: .library, favorites: 240, unread: 0).countText == "99+", "a big favorites count shows 99+")
check(HomePage.floatingCircle(on: .social, favorites: 0, unread: 1500).countText == "99+", "a big notification count shows 99+")
check(HomePage.floatingCircle(on: .library, favorites: 0, unread: 0).countText == nil, "no count shows nothing")

check(FloatingCircle.countText(1500) == "99+" && FloatingCircle.countText(0) == nil && FloatingCircle.countText(5) == "5", "the Library tab badge uses the same short count")

exit(failed ? 1 : 0)
