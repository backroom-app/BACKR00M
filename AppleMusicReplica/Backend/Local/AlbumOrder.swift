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
}

enum AlbumOrder {
    static func arrange<T>(_ recent: [T], sort: AlbumSort, saved: [String], keys: (T) -> AlbumSortKeys) -> [T] {
        let keyed = recent.map { (item: $0, key: keys($0)) }
        func before(_ l: String, _ r: String) -> Bool { l.localizedStandardCompare(r) == .orderedAscending }
        switch sort {
        case .recentlyAdded:
            return recent
        case .title:
            return keyed.sorted { before($0.key.title, $1.key.title) }.map(\.item)
        case .artist:
            return keyed.sorted {
                $0.key.artist == $1.key.artist ? before($0.key.title, $1.key.title) : before($0.key.artist, $1.key.artist)
            }.map(\.item)
        case .year:
            return keyed.sorted { ($0.key.year ?? .min) > ($1.key.year ?? .min) }.map(\.item)
        case .custom:
            let rank = Dictionary(saved.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
            let unsaved = keyed.filter { rank[$0.key.id] == nil }
            let placed = keyed.filter { rank[$0.key.id] != nil }.sorted { rank[$0.key.id]! < rank[$1.key.id]! }
            return (unsaved + placed).map(\.item)
        }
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
