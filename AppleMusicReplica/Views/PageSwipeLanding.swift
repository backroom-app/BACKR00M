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

struct PageSwipeDrag {
    var dragX: CGFloat = 0
    var pageWidth: CGFloat = 390
    private(set) var pending: Int?
    private(set) var held: Int?
    private(set) var dragging = false
    private var armed = false
    private var hapticFired = false
    private var caught = PageSwipeCatch.none
    private var dragBase: CGFloat = 0
    private var rawDx: CGFloat = 0
    private var openingDx: CGFloat = 0
    private var slide = PageSlide()
    private var caughtDirection: CGFloat = 0

    var restingX: CGFloat { slide.to }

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
            caught = pending != nil ? .sliding : (slide.moving(at: now) ? .settling : .none)
            dragBase = caught == .none ? 0 : slide.offset(at: now)
            caughtDirection = slide.to == 0 ? 0 : (slide.to < 0 ? -1 : 1)
            pending = nil
            held = nil
            slide = PageSlide()
        }
        rawDx = dx
        if openingDx == 0 { openingDx = dx }
        let total = dragBase + dx
        let canMove = total < 0 ? index < count - 1 : index > 0
        dragX = canMove ? total : total / 4
        let armAt = pageWidth * 0.15
        if canMove, !armed, abs(total) >= armAt {
            armed = true
            return takeHaptic()
        }
        if armed, abs(total) < armAt * 0.6 { armed = false }
        return false
    }

    mutating func ended(velocity: CGFloat, index: Int, count: Int, now: Date = Date()) -> (target: Int, haptic: Bool) {
        let target = PageSwipeLanding.target(index: index, count: count, dragX: dragX, velocity: velocity,
                                             armed: armed, caught: caught, rawDx: rawDx, slideDirection: caughtDirection,
                                             openingDx: openingDx)
        let haptic = target != index && takeHaptic()
        if target == index {
            held = neighbor(of: index, count: count)
            slide = PageSlide(from: dragX, to: 0, start: now)
        } else {
            pending = target
            slide = PageSlide(from: dragX, to: (target > index ? -1 : 1) * pageWidth, start: now, landsPage: true)
        }
        dragging = false
        armed = false
        caught = .none
        openingDx = 0
        return (target, haptic)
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
