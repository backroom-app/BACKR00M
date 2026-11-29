import CoreGraphics
import Foundation

enum AlbumSort: String, CaseIterable, Identifiable {
    case recentlyAdded, title, artist, year, custom

    var id: String { rawValue }

    var label: String {
        switch self {
        case .recentlyAdded: "Recently Added"
        case .title: "Title"
        case .artist: "Artist"
        case .year: "Year"
        case .custom: "Custom"
        }
    }
}

struct AlbumSortKeys {
    let id: String
    let title: String
    let artist: String
    let year: Int?
    var collaborators: [String] = []
}

enum AlbumOrder {
    static func titleBefore(_ l: String, _ r: String) -> Bool {
        l.localizedStandardCompare(r) == .orderedAscending
    }

    static func arrange<T>(_ recent: [T], sort: AlbumSort, saved: [String],
                           resolve: (String) -> String = { $0 }, keys: (T) -> AlbumSortKeys) -> [T] {
        guard sort != .recentlyAdded else { return recent }
        let keyed = recent.map { (item: $0, key: keys($0)) }
        let before = titleBefore
        switch sort {
        case .recentlyAdded:
            return recent
        case .title:
            return keyed.sorted { before($0.key.title, $1.key.title) }.map(\.item)
        case .artist:
            func place(_ key: AlbumSortKeys) -> (artist: String, afterSolo: Bool) {
                guard key.collaborators.count == 2 else { return (key.artist, false) }
                let pair = key.collaborators.sorted(by: before)
                return (pair[0], true)
            }
            return keyed.sorted {
                let l = place($0.key), r = place($1.key)
                if l.artist != r.artist { return before(l.artist, r.artist) }
                if l.afterSolo != r.afterSolo { return !l.afterSolo }
                return before($0.key.title, $1.key.title)
            }.map(\.item)
        case .year:
            return keyed.sorted { ($0.key.year ?? .min) > ($1.key.year ?? .min) }.map(\.item)
        case .custom:
            let rank = Dictionary(saved.enumerated().map { (resolve($1), $0) }, uniquingKeysWith: { first, _ in first })
            let unsaved = keyed.filter { rank[$0.key.id] == nil }
            let placed = keyed.compactMap { entry in rank[entry.key.id].map { (item: entry.item, rank: $0) } }
                .sorted { $0.rank < $1.rank }
            return unsaved.map(\.item) + placed.map(\.item)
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
