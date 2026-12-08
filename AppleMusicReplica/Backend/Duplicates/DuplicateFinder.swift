import Foundation

enum DuplicateFinder {
    struct Copy: Sendable, Equatable {
        let trackID: String
        let isLossless: Bool
        let bitrate: Int
        let bytes: Int64
        var codec = ""
    }

    static let sameBitrateSlack = 0.03

    static func identical(_ a: Copy, _ b: Copy) -> Bool {
        guard a.isLossless == b.isLossless, a.codec == b.codec, !a.codec.isEmpty else { return false }
        if a.isLossless { return true }
        let top = Double(max(a.bitrate, b.bitrate))
        return top > 0 && Double(abs(a.bitrate - b.bitrate)) <= max(8, top * sameBitrateSlack)
    }

    static func automatic(_ groups: [Group], quality: [String: Copy], keptByHand: Set<String> = []) -> [String] {
        groups.flatMap { group -> [String] in
            var kept: [Copy] = []
            var removed: [String] = []
            for id in group.ids {
                guard let copy = quality[id] else { continue }
                if !keptByHand.contains(id), kept.contains(where: { identical($0, copy) }) {
                    removed.append(id)
                } else {
                    kept.append(copy)
                }
            }
            return removed
        }
    }

    struct Group: Sendable, Equatable, Identifiable {
        let ids: [String]
        let kept: Set<String>

        var id: String { ids.sorted().joined(separator: "|") }
        var keep: String? { ids.first { kept.contains($0) } }
        var archive: [String] { kept.isEmpty ? [] : ids.filter { !kept.contains($0) } }

        func keeping(_ chosen: Set<String>) -> Group {
            Group(ids: ids, kept: chosen.intersection(ids))
        }
    }

    static func better(_ a: Copy, _ b: Copy) -> Bool {
        if a.isLossless != b.isLossless { return a.isLossless }
        if a.bitrate != b.bitrate { return a.bitrate > b.bitrate }
        if a.bytes != b.bytes { return a.bytes > b.bytes }
        return a.trackID < b.trackID
    }

    static func groups(_ recordings: [[String]], quality: [String: Copy]) -> [Group] {
        recordings
            .map { $0.compactMap { quality[$0] }.sorted(by: better).map(\.trackID) }
            .filter { $0.count > 1 }
            .map { Group(ids: $0, kept: [$0[0]]) }
            .sorted { $0.ids[0] < $1.ids[0] }
    }

    static func songProgress(_ pairs: [(String, String)], done: Int) -> (checked: Int, total: Int) {
        var last: [String: Int] = [:]
        for (index, pair) in pairs.enumerated() {
            last[pair.0] = index
            last[pair.1] = index
        }
        return (last.values.filter { $0 < done }.count, last.count)
    }

    static func archiveCount(_ groups: [Group]) -> Int {
        groups.reduce(0) { $0 + $1.archive.count }
    }
    struct Review: Sendable, Equatable {
        let cards: [String]
        private(set) var position = 0
        private(set) var archived: [String] = []

        init(_ groups: [Group]) {
            cards = groups.flatMap(\.archive)
        }

        var current: String? { cards.indices.contains(position) ? cards[position] : nil }
        var next: String? { cards.indices.contains(position + 1) ? cards[position + 1] : nil }
        var done: Bool { position >= cards.count }
        var shown: Int { min(position + 1, cards.count) }
        var remaining: [String] { Array(cards.dropFirst(position)) }

        mutating func decide(keep: Bool) {
            guard let card = current else { return }
            if !keep { archived.append(card) }
            position += 1
        }
    }
}
