import SwiftUI

enum PageSwipeLanding {
    static let flickSpeed: CGFloat = 400
    static let slide = Animation.spring(response: 0.35, dampingFraction: 0.9)

    static func slideProgress(since start: Date) -> CGFloat {
        CGFloat(min(1, 1 - exp(-Date().timeIntervalSince(start) * 10)))
    }

    static func target(index: Int, count: Int, dragX: CGFloat, velocity: CGFloat,
                       armed: Bool, caught: Bool, rawDx: CGFloat, slideDirection: CGFloat,
                       openingDx: CGFloat = 0) -> Int {
        let wanted: Int
        if !caught, openingDx * dragX < 0 {
            wanted = index
        } else if caught {
            wanted = rawDx * slideDirection < -8 ? index : index + (slideDirection < 0 ? 1 : -1)
        } else if abs(velocity) >= flickSpeed, abs(dragX) > 8 {
            wanted = velocity * dragX > 0 ? index + (dragX < 0 ? 1 : -1) : index
        } else {
            wanted = armed ? index + (dragX < 0 ? 1 : -1) : index
        }
        return (0..<count).contains(wanted) ? wanted : index
    }
}
