import CoreGraphics

enum SearchSwipeKind { case tabs, backEdge }

enum SearchPullOutcome { case stay, toggleKeyboard }

struct SearchSwipeModel {
    static let edgeZone: CGFloat = 30

    private(set) var kind: SearchSwipeKind?

    @discardableResult
    mutating func classify(startX: CGFloat) -> SearchSwipeKind {
        if let kind { return kind }
        let found: SearchSwipeKind = startX < Self.edgeZone ? .backEdge : .tabs
        kind = found
        return found
    }

    mutating func end() { kind = nil }

    static let keyboardPull: CGFloat = 60

    static func pullOutcome(pulled: CGFloat) -> SearchPullOutcome {
        if pulled >= keyboardPull { return .toggleKeyboard }
        return .stay
    }

    static let maxPull: CGFloat = 70

    static func pullOffset(dragged: CGFloat) -> CGFloat {
        let pulled = max(0, dragged) * 0.45
        return maxPull * pulled / (pulled + maxPull)
    }

    static func keyboardAfterEdgeSwipe(wasUp: Bool, closed: Bool) -> Bool {
        wasUp && !closed
    }

    static func edgeCloses(pulled: CGFloat, predicted: CGFloat) -> Bool {
        guard predicted > 0 else { return false }
        return pulled > 90 || predicted > 240
    }

}

final class SearchTapGuardBox {
    var `guard` = SearchTapGuard()
}

struct SearchTapGuard {
    static let slop: CGFloat = 10

    private var touch: CGPoint?
    private var movedMax: CGFloat = 0

    mutating func note(touch point: CGPoint, moved: CGFloat) {
        if touch != point {
            touch = point
            movedMax = 0
        }
        movedMax = max(movedMax, moved)
    }

    func moved(of point: CGPoint) -> CGFloat { touch == point ? movedMax : 0 }

    func allows(touch point: CGPoint) -> Bool { moved(of: point) <= Self.slop }
}
