import CoreGraphics

enum SearchSwipeKind { case tabs, edgeClose, vertical }

struct SearchSwipeModel {
    static let edgeZone: CGFloat = 30
    private static let closeDistance: CGFloat = 90
    private static let closeReach: CGFloat = 240
    private static let flickSeconds: CGFloat = 0.2

    private(set) var kind: SearchSwipeKind?

    var allowsTabs: Bool { kind == nil || kind == .tabs }

    @discardableResult
    mutating func classify(startX: CGFloat, width: CGFloat, dx: CGFloat, dy: CGFloat) -> SearchSwipeKind {
        if let kind { return kind }
        let fromEdge = startX < Self.edgeZone || startX > width - Self.edgeZone
        let found: SearchSwipeKind = abs(dy) > abs(dx) ? .vertical : (fromEdge ? .edgeClose : .tabs)
        kind = found
        return found
    }

    mutating func end() { kind = nil }

    static func closes(pulled: CGFloat, velocity: CGFloat) -> Bool {
        abs(pulled) > closeDistance || abs(pulled + velocity * flickSeconds) > closeReach
    }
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
