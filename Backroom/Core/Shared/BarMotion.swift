import Foundation

enum BarMotion: Equatable, Sendable {
    case system
    case spring(mass: Double, stiffness: Double, damping: Double, velocity: Double)
    case curve(x1: Double, y1: Double, x2: Double, y2: Double, seconds: Double)

    static func following(_ found: BarMotion?, inheritedSeconds: Double) -> BarMotion {
        switch found {
        case .spring?: return found ?? .system
        case .curve(_, _, _, _, let seconds)? where seconds > 0: return found ?? .system
        default: break
        }
        guard inheritedSeconds > 0 else { return .system }
        return .curve(x1: 0.42, y1: 0, x2: 0.58, y2: 1, seconds: inheritedSeconds)
    }
}

enum BarWatch {
    static let partDepth = 4

    enum Fact: String, CaseIterable, Sendable {
        case position, bounds, transform, opacity, hidden
    }

    struct Move: Equatable, Sendable {
        struct Spring: Equatable, Sendable {
            let mass: Double
            let stiffness: Double
            let damping: Double
            let velocity: Double
        }

        struct Curve: Equatable, Sendable {
            let x1: Double
            let y1: Double
            let x2: Double
            let y2: Double
        }

        let key: String
        let spring: Spring?
        let curve: Curve?
        let seconds: Double
    }

    static func motion(among moves: [Move]) -> BarMotion? {
        guard let key = move(among: moves.map(\.key)), let found = moves.last(where: { $0.key == key }) else { return nil }
        if let spring = found.spring {
            return .spring(mass: spring.mass, stiffness: spring.stiffness, damping: spring.damping, velocity: spring.velocity)
        }
        guard let curve = found.curve else { return nil }
        return .curve(x1: curve.x1, y1: curve.y1, x2: curve.x2, y2: curve.y2, seconds: found.seconds)
    }

    static func isMove(_ key: String) -> Bool {
        ["position", "bounds", "transform"].contains { key.hasPrefix($0) }
    }

    static func move(among keys: [String]) -> String? {
        keys.last(where: isMove)
    }

    static func views<View: AnyObject>(bar: View?, capsule: View?, tabBar: View?,
                                       parent: (View) -> View?, children: (View) -> [View]) -> [View] {
        var views: [View] = []
        for start in [capsule, bar, tabBar].compactMap({ $0 }) {
            var next: View? = start
            while let current = next {
                views.append(current)
                next = parent(current)
            }
        }
        if let tabBar { views += parts(of: tabBar, depth: 0, children: children) }
        var seen: Set<ObjectIdentifier> = []
        return views.filter { seen.insert(ObjectIdentifier($0)).inserted }
    }

    private static func parts<View: AnyObject>(of view: View, depth: Int, children: (View) -> [View]) -> [View] {
        guard depth < partDepth else { return [] }
        return children(view).flatMap { [$0] + parts(of: $0, depth: depth + 1, children: children) }
    }
}
