#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

enum AlbumSort: String, CaseIterable, Identifiable {
    case recentlyAdded, title, artist, year, mostListened, color, custom

    var id: String { rawValue }

    var label: String {
        switch self {
        case .recentlyAdded: "Recently Added"
        case .title: "Title"
        case .artist: "Artist"
        case .year: "Year"
        case .mostListened: "Most Listened"
        case .color: "Color"
        case .custom: "Custom"
        }
    }

    var startsUp: Bool {
        switch self {
        case .title, .artist, .color, .custom: true
        case .recentlyAdded, .year, .mostListened: false
        }
    }
}

struct AlbumSortChoice: Equatable {
    var sort: AlbumSort
    var flipped = false

    private static let flippedSuffix = ".flipped"

    init(sort: AlbumSort, flipped: Bool = false) {
        self.sort = sort
        self.flipped = flipped
    }

    init(raw: String) {
        let isFlipped = raw.hasSuffix(Self.flippedSuffix)
        let name = isFlipped ? String(raw.dropLast(Self.flippedSuffix.count)) : raw
        if let sort = AlbumSort(rawValue: name) {
            self.init(sort: sort, flipped: isFlipped)
        } else {
            self.init(sort: .recentlyAdded)
        }
    }

    var raw: String { sort.rawValue + (flipped ? Self.flippedSuffix : "") }

    func tapped(_ picked: AlbumSort) -> AlbumSortChoice {
        picked == sort ? AlbumSortChoice(sort: picked, flipped: !flipped) : AlbumSortChoice(sort: picked)
    }

    var arrowSymbol: String { sort.startsUp != flipped ? "chevron.up" : "chevron.down" }
}

struct CoverShade: Codable, Equatable, Sendable {
    enum Group: Int, Codable, CaseIterable, Sendable {
        case black, gray, white, red, orange, yellow, green, blue, purple

        var name: String { String(describing: self) }
    }

    let group: Group
    let tone: Double

    var rank: Double { Double(group.rawValue) * 1000 + tone }

    static func of(pixels: [(Double, Double, Double)]) -> CoverShade? {
        var counts: [Group: Int] = [:]
        var tones: [Group: Double] = [:]
        for (r, g, b) in pixels {
            let (group, tone) = classify(r, g, b)
            counts[group, default: 0] += 1
            tones[group, default: 0] += tone
        }
        guard let top = counts.max(by: { $0.value != $1.value ? $0.value < $1.value : $0.key.rawValue > $1.key.rawValue }) else { return nil }
        return CoverShade(group: top.key, tone: (tones[top.key] ?? 0) / Double(top.value))
    }

    private static func classify(_ r: Double, _ g: Double, _ b: Double) -> (Group, Double) {
        let high = max(r, g, b), low = min(r, g, b)
        let chroma = high - low
        if high < 0.18 { return (.black, high) }
        if chroma < 0.12 || chroma / high < 0.18 { return (high > 0.85 ? .white : .gray, high) }
        var hue: Double
        if high == r {
            hue = 60 * ((g - b) / chroma)
        } else if high == g {
            hue = 60 * ((b - r) / chroma + 2)
        } else {
            hue = 60 * ((r - g) / chroma + 4)
        }
        if hue < 0 { hue += 360 }
        if hue >= 315 { hue -= 360 }
        let group: Group = switch hue {
        case ..<15: .red
        case ..<40: .orange
        case ..<70: .yellow
        case ..<165: .green
        case ..<255: .blue
        default: .purple
        }
        return (group, hue)
    }
}

struct AlbumSortKeys {
    let id: String
    let title: String
    let artist: String
    let year: Int?
    var collaborators: [String] = []
    var plays = 0
    var shade: CoverShade?
}

enum AlbumOrder {
    static func titleBefore(_ l: String, _ r: String) -> Bool {
        l.localizedStandardCompare(r) == .orderedAscending
    }

    static func arrange<T>(_ recent: [T], sort: AlbumSort, flipped: Bool = false, saved: [String],
                           resolve: (String) -> String = { $0 }, keys: (T) -> AlbumSortKeys) -> [T] {
        if sort == .recentlyAdded { return flipped ? recent.reversed() : recent }
        let keyed = recent.map { (item: $0, key: keys($0)) }
        let before = titleBefore
        func ordered(_ l: String, _ r: String) -> Bool { flipped ? before(r, l) : before(l, r) }
        switch sort {
        case .recentlyAdded:
            return flipped ? recent.reversed() : recent
        case .title:
            return keyed.sorted { ordered($0.key.title, $1.key.title) }.map(\.item)
        case .artist:
            func place(_ key: AlbumSortKeys) -> (artist: String, afterSolo: Bool) {
                guard key.collaborators.count == 2 else { return (key.artist, false) }
                let pair = key.collaborators.sorted(by: before)
                return (pair[0], true)
            }
            return keyed.sorted {
                let l = place($0.key), r = place($1.key)
                if l.artist != r.artist { return ordered(l.artist, r.artist) }
                if l.afterSolo != r.afterSolo { return !l.afterSolo }
                return before($0.key.title, $1.key.title)
            }.map(\.item)
        case .year:
            return keyed.sorted {
                switch ($0.key.year, $1.key.year) {
                case let (l?, r?) where l != r: return flipped ? l < r : l > r
                case (nil, _?): return false
                case (_?, nil): return true
                default: return before($0.key.title, $1.key.title)
                }
            }.map(\.item)
        case .mostListened:
            return keyed.sorted {
                if $0.key.plays != $1.key.plays { return flipped ? $0.key.plays < $1.key.plays : $0.key.plays > $1.key.plays }
                return before($0.key.title, $1.key.title)
            }.map(\.item)
        case .color:
            return keyed.sorted {
                switch ($0.key.shade?.rank, $1.key.shade?.rank) {
                case let (l?, r?) where l != r: return flipped ? l > r : l < r
                case (nil, _?): return false
                case (_?, nil): return true
                default: return before($0.key.title, $1.key.title)
                }
            }.map(\.item)
        case .custom:
            let rank = Dictionary(saved.enumerated().map { (resolve($1), $0) }, uniquingKeysWith: { first, _ in first })
            let unsaved = keyed.filter { rank[$0.key.id] == nil }
            let placed = keyed.compactMap { entry in rank[entry.key.id].map { (item: entry.item, rank: $0) } }
                .sorted { $0.rank < $1.rank }
            let mine = unsaved.map(\.item) + placed.map(\.item)
            return flipped ? mine.reversed() : mine
        }
    }

    enum DropZone { case move, merge }

    static func dropZone(x: Double, y: Double) -> DropZone {
        (0.28...0.72).contains(x) && (0.15...0.75).contains(y) ? .merge : .move
    }

    static func moving(_ ids: [String], _ id: String, to target: String) -> [String] {
        guard id != target, let from = ids.firstIndex(of: id), let to = ids.firstIndex(of: target) else { return ids }
        var out = ids
        out.remove(at: from)
        out.insert(id, at: to)
        return out
    }

    static func encode(_ ids: [String]) -> String {
        (try? String(decoding: JSONEncoder().encode(ids), as: UTF8.self)) ?? "[]"
    }

    static func decode(_ raw: String) -> [String] {
        (try? JSONDecoder().decode([String].self, from: Data(raw.utf8))) ?? []
    }
}

extension AlbumOrder {
    static let edgeBand = 90.0
    static let edgeMaxSpeed = 900.0

    static func edgeScrollSpeed(y: Double, top: Double, bottom: Double) -> Double {
        if y < top + edgeBand { return -edgeMaxSpeed * min(1, (top + edgeBand - y) / edgeBand) }
        if y > bottom - edgeBand { return edgeMaxSpeed * min(1, (y - (bottom - edgeBand)) / edgeBand) }
        return 0
    }
}

extension AlbumOrder {
    struct Slots {
        private(set) var ids: [String]
        var frames: [String: CGRect]

        init(ids: [String], frames: [String: CGRect] = [:]) {
            self.ids = ids
            self.frames = frames
        }

        func hit(_ point: CGPoint, excluding id: String) -> String? {
            ids.first { $0 != id && (frames[$0]?.contains(point) ?? false) }
        }

        @discardableResult
        mutating func move(_ id: String, over target: String) -> Bool {
            let moved = AlbumOrder.moving(ids, id, to: target)
            guard moved != ids else { return false }
            var next: [String: CGRect] = [:]
            for (index, key) in moved.enumerated() {
                next[key] = frames[ids[index]]
            }
            ids = moved
            frames = next
            return true
        }
    }

    static func reconciled(_ order: [String], _ items: [String]) -> [String] {
        order.count == items.count && Set(order) == Set(items) ? order : items
    }
}
