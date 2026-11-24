import SwiftUI

enum PageSwipeCatch {
    case none
    case sliding
    case settling
}

struct PageSlide {
    var from: CGFloat = 0
    var to: CGFloat = 0
    var start = Date.distantPast
    var landsPage = false

    func progress(at now: Date) -> CGFloat {
        CGFloat(min(1, 1 - exp(-now.timeIntervalSince(start) * 10)))
    }

    func offset(at now: Date) -> CGFloat {
        from + (to - from) * progress(at: now)
    }

    func moving(at now: Date) -> Bool {
        progress(at: now) < 0.98
    }
}

enum PageSwipeLanding {
    static let flickSpeed: CGFloat = 400
    static let slide = Animation.spring(response: 0.35, dampingFraction: 0.9)
    static let settle = Animation.spring(response: 0.3, dampingFraction: 0.85)

    static func target(index: Int, count: Int, dragX: CGFloat, velocity: CGFloat,
                       armed: Bool, caught: PageSwipeCatch, rawDx: CGFloat, slideDirection: CGFloat,
                       openingDx: CGFloat = 0) -> Int {
        let wanted: Int
        switch caught {
        case .sliding:
            wanted = rawDx * slideDirection < -8 ? index : index + (slideDirection < 0 ? 1 : -1)
        case .settling:
            if abs(velocity) >= flickSpeed, abs(rawDx) > 8, velocity * rawDx > 0 {
                wanted = index + (rawDx < 0 ? 1 : -1)
            } else {
                wanted = armed ? index + (dragX < 0 ? 1 : -1) : index
            }
        case .none:
            if openingDx * dragX < 0 {
                wanted = index
            } else if abs(velocity) >= flickSpeed, abs(dragX) > 8 {
                wanted = velocity * dragX > 0 ? index + (dragX < 0 ? 1 : -1) : index
            } else {
                wanted = armed ? index + (dragX < 0 ? 1 : -1) : index
            }
        }
        return (0..<count).contains(wanted) ? wanted : index
    }
}
