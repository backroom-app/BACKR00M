import Foundation

enum DuplicateFinder {
    struct Copy: Sendable, Equatable {
        let trackID: String
        let isLossless: Bool
        let bitrate: Int
        let bytes: Int64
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

    static func archiveCount(_ groups: [Group]) -> Int {
        groups.reduce(0) { $0 + $1.archive.count }
    }
}
