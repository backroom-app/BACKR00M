import Foundation

struct MapXY: Equatable, Sendable {
    var x: Double
    var y: Double
}

struct MapBubblePlace: Equatable, Sendable {
    enum Arrow: Sendable {
        case down, left
    }

    let anchor: MapXY
    let center: MapXY
    let side: Double
    let arrow: Arrow
    let opacity: Double

    var frame: (minX: Double, minY: Double, maxX: Double, maxY: Double) {
        (center.x - side / 2, center.y - side / 2, center.x + side / 2, center.y + side / 2)
    }
}

enum MapBubble {
    static let padding = 8.0
    static let arrowLength = 8.0
    static let smallest = 28.0
    static let largest = 72.0
    static let share = 0.35
    static let fade = 24.0
    static let room = smallest + 2 * padding

    static func place(_ path: [MapXY]) -> MapBubblePlace? {
        guard let first = path.first else { return nil }
        let xs = path.map(\.x)
        let ys = path.map(\.y)
        let width = (xs.max() ?? first.x) - (xs.min() ?? first.x)
        let height = (ys.max() ?? first.y) - (ys.min() ?? first.y)
        let wide = width >= height
        let extent = max(width, height)
        let opacity = min(max((extent - room) / fade, 0), 1)
        guard opacity > 0 else { return nil }
        let side = min(max(extent * share, smallest), largest)
        let anchor: MapXY
        if wide {
            let middle = ((xs.min() ?? first.x) + (xs.max() ?? first.x)) / 2
            anchor = crossing(path, at: middle, along: \.x, across: \.y) ?? first
            let center = MapXY(x: anchor.x, y: anchor.y - padding - arrowLength - side / 2)
            return MapBubblePlace(anchor: anchor, center: center, side: side, arrow: .down, opacity: opacity)
        }
        let middle = ((ys.min() ?? first.y) + (ys.max() ?? first.y)) / 2
        anchor = crossing(path, at: middle, along: \.y, across: \.x) ?? first
        let center = MapXY(x: anchor.x + padding + arrowLength + side / 2, y: anchor.y)
        return MapBubblePlace(anchor: anchor, center: center, side: side, arrow: .left, opacity: opacity)
    }

    static func declutter(_ places: [MapBubblePlace?]) -> [MapBubblePlace?] {
        var shown: [MapBubblePlace] = []
        return places.map { place in
            guard let place else { return nil }
            let mine = place.frame
            let hit = shown.contains { other in
                let theirs = other.frame
                return mine.minX < theirs.maxX + padding && theirs.minX < mine.maxX + padding
                    && mine.minY < theirs.maxY + padding && theirs.minY < mine.maxY + padding
            }
            guard !hit else { return nil }
            shown.append(place)
            return place
        }
    }

    private static func crossing(_ path: [MapXY], at middle: Double,
                                 along main: KeyPath<MapXY, Double>, across other: KeyPath<MapXY, Double>) -> MapXY? {
        for (a, b) in zip(path, path.dropFirst()) {
            let low = min(a[keyPath: main], b[keyPath: main])
            let high = max(a[keyPath: main], b[keyPath: main])
            guard middle >= low, middle <= high else { continue }
            let span = b[keyPath: main] - a[keyPath: main]
            let t = span == 0 ? 0 : (middle - a[keyPath: main]) / span
            let value = a[keyPath: other] + (b[keyPath: other] - a[keyPath: other]) * t
            return main == \MapXY.x ? MapXY(x: middle, y: value) : MapXY(x: value, y: middle)
        }
        return nil
    }
}
