import SwiftUI

struct PageSlide {
    var from: CGFloat = 0
    var to: CGFloat = 0
    var start = Date.distantPast
    var landsPage = false
    var velocity: CGFloat = 0

    private var spring: Spring { landsPage ? PageSwipeLanding.slideSpring : PageSwipeLanding.settleSpring }

    func offset(at now: Date) -> CGFloat {
        let time = max(0, now.timeIntervalSince(start))
        let moved = from + CGFloat(spring.value(target: Double(to - from), initialVelocity: Double(velocity), time: time))
        guard landsPage else { return moved }
        return to < from ? max(to, moved) : min(to, moved)
    }

    func moving(at now: Date) -> Bool {
        abs(offset(at: now) - to) > 0.5
    }
}

enum PageSwipeLanding {
    static let flickSpeed: CGFloat = 400
    static let backSpeed: CGFloat = 150
    static let armShare: CGFloat = 0.15
    static let slideSpring = Spring(response: 0.33, dampingRatio: 0.9)
    static let settleSpring = Spring(response: 0.3, dampingRatio: 0.85)

    static func target(index: Int, count: Int, position: CGFloat, velocity: CGFloat, pageWidth: CGFloat) -> Int {
        let armAt = pageWidth * armShare
        let toward: CGFloat
        if abs(velocity) >= flickSpeed, abs(position) < armAt || velocity * position > 0 {
            toward = velocity
        } else if velocity * position < 0, abs(velocity) >= backSpeed {
            toward = 0
        } else {
            toward = abs(position) >= armAt ? position : 0
        }
        let wanted = toward == 0 ? index : index + (toward < 0 ? 1 : -1)
        return (0..<count).contains(wanted) ? wanted : index
    }
}

enum PageSwipeStart {
    static func pagerTakes(along: CGFloat, across: CGFloat, onRowWithTrailingActions: Bool) -> Bool {
        guard abs(along) > abs(across) else { return false }
        return !(onRowWithTrailingActions && along < 0)
    }

    static func innerScrollerTakes(speed: CGFloat, offset: CGFloat, content: CGFloat, visible: CGFloat,
                                   leading: CGFloat = 0, trailing: CGFloat = 0) -> Bool {
        let start = -leading
        let end = content + trailing - visible
        guard end > start + 0.5 else { return false }
        return speed < 0 ? offset < end - 0.5 : offset > start + 0.5
    }

    static func hasPage(toward speed: CGFloat, index: Int, count: Int) -> Bool {
        speed < 0 ? index < count - 1 : index > 0
    }

    static func along(_ axis: Axis, _ point: CGPoint) -> CGFloat {
        axis == .horizontal ? point.x : point.y
    }

    static func across(_ axis: Axis, _ point: CGPoint) -> CGFloat {
        axis == .horizontal ? point.y : point.x
    }

    static func onRowWithTrailingActions<Node: AnyObject>(_ start: Node?, top: Node, parent: (Node) -> Node?,
                                                          isRow: (Node) -> Bool, hasActions: (Node) -> Bool) -> Bool {
        var node = start
        while let current = node, current !== top {
            if isRow(current) { return hasActions(current) }
            node = parent(current)
        }
        return false
    }
}

enum CardSwipe {
    static func sideways(_ x: CGFloat, _ y: CGFloat) -> CGFloat {
        abs(x) > abs(y) ? x : 0
    }
}

struct PageSwipeDrag {
    var dragX: CGFloat = 0
    var pageWidth: CGFloat = 390
    private(set) var pending: Int?
    private(set) var held: Int?
    private(set) var dragging = false
    private var armed = false
    private var hapticFired = false
    private var dragBase: CGFloat = 0
    private var slide = PageSlide()

    func slideOffset(at now: Date) -> CGFloat {
        slide.moving(at: now) ? slide.offset(at: now) : slide.to
    }

    func sliding(at now: Date) -> Bool { slide.moving(at: now) }

    func neighbor(of index: Int, count: Int) -> Int? {
        if let pending { return pending }
        guard dragX != 0 else { return held }
        let next = index + (dragX < 0 ? 1 : -1)
        return (0..<count).contains(next) ? next : nil
    }

    mutating func changed(_ dx: CGFloat, index: Int, count: Int, now: Date = Date()) -> Bool {
        if !dragging {
            dragging = true
            hapticFired = false
            dragBase = pending != nil || slide.moving(at: now) ? slide.offset(at: now) : 0
            pending = nil
            held = nil
            slide = PageSlide()
        }
        let total = dragBase + dx
        let canMove = total < 0 ? index < count - 1 : index > 0
        dragX = canMove ? total : 0
        let armAt = pageWidth * PageSwipeLanding.armShare
        if canMove, !armed, abs(total) >= armAt {
            armed = true
            return takeHaptic()
        }
        if armed, abs(total) < armAt * 0.6 { armed = false }
        return false
    }

    mutating func ended(velocity: CGFloat, index: Int, count: Int, now: Date = Date()) -> (target: Int, haptic: Bool) {
        let target = PageSwipeLanding.target(index: index, count: count, position: dragX,
                                             velocity: velocity, pageWidth: pageWidth)
        let haptic = target != index && takeHaptic()
        if target == index {
            held = neighbor(of: index, count: count)
            slide = PageSlide(from: dragX, to: 0, start: now, velocity: velocity)
        } else {
            pending = target
            slide = PageSlide(from: dragX, to: (target > index ? -1 : 1) * pageWidth, start: now,
                              landsPage: true, velocity: velocity)
        }
        dragging = false
        armed = false
        return (target, haptic)
    }

    /// A new touch on a page still sliding in: the page it's heading to
    /// becomes the current one (returned), so the next swipe counts from it.
    mutating func catchLanding(now: Date = Date()) -> Int? {
        guard !dragging, let target = pending else { return nil }
        // Same spot on screen, measured from the target page instead.
        let rebased = slide.offset(at: now) - slide.to
        pending = nil
        held = nil
        dragX = rebased
        slide = PageSlide(from: rebased, to: 0, start: now)
        return target
    }

    mutating func landed(_ target: Int) -> Bool {
        guard pending == target else { return false }
        pending = nil
        dragX = 0
        return true
    }

    mutating func settled() {
        if dragX == 0 { held = nil }
    }

    private mutating func takeHaptic() -> Bool {
        guard !hapticFired else { return false }
        hapticFired = true
        return true
    }
}

enum MeaningPages {
    static func lines(_ meanings: [String?]) -> [Int] {
        meanings.indices.filter { i in
            guard let meaning = meanings[i] else { return false }
            return i == 0 || meanings[i - 1] != meaning
        }
    }

    static func page(of line: Int, in meanings: [String?]) -> Int? {
        guard meanings.indices.contains(line), let meaning = meanings[line] else { return nil }
        var start = line
        while start > 0, meanings[start - 1] == meaning { start -= 1 }
        return lines(meanings).firstIndex(of: start)
    }
}
