import Foundation

enum BarWatch {
    static let partDepth = 4

    enum Fact: String, CaseIterable, Sendable {
        case position, bounds, transform, opacity, hidden
    }

    static func isMove(_ key: String) -> Bool {
        ["position", "bounds", "transform"].contains { key.hasPrefix($0) }
    }

    static func isFollowed(_ key: String) -> Bool {
        isMove(key) || ["opacity", "hidden"].contains { key.hasPrefix($0) }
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

struct BarTrack: Equatable, Sendable {
    static let stillFrames = 30

    private(set) var still = 0

    mutating func keepsTicking(animating keys: [String], changed: Bool) -> Bool {
        still = changed ? 0 : still + 1
        guard keys.contains(where: BarWatch.isFollowed) else { return changed }
        return still < Self.stillFrames
    }
}
