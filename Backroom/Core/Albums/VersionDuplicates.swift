import Foundation

enum VersionDuplicates {
    struct Entry {
        let albumID: String
        let albumTitle: String
        let trackID: String
        let key: String
        var path: String? = nil
    }

    struct Copy: Equatable, Sendable {
        let sourceID: String
        let albumTitle: String
    }

    static func sameRecordings(_ entries: [Entry], release: [String: Int],
                               titleBefore: (String, String) -> Bool,
                               same: (String, String) -> Bool) -> SameRecordings {
        let groups = recordings(entries, release: release, same: same)
        return SameRecordings(groups: groups, copies: copies(in: groups, entries: entries, release: release, titleBefore: titleBefore))
    }

    static func copies(in groups: [[String]], entries: [Entry], release: [String: Int],
                       titleBefore: (String, String) -> Bool) -> [String: [Copy]] {
        let wanted = Set(groups.joined())
        var byID: [String: Entry] = [:]
        for entry in entries where wanted.contains(entry.trackID) && byID[entry.trackID] == nil { byID[entry.trackID] = entry }
        var copies: [String: [Copy]] = [:]
        for group in groups {
            let sorted = group.compactMap { byID[$0] }.sorted { titleBefore($0.albumTitle, $1.albumTitle) }
            for entry in sorted {
                let others = sorted
                    .filter { $0.albumID != entry.albumID && !sameRelease(entry.albumID, $0.albumID, release) }
                    .map { Copy(sourceID: $0.trackID, albumTitle: $0.albumTitle) }
                let twin = sorted.contains { $0.trackID != entry.trackID && $0.albumID == entry.albumID }
                if !others.isEmpty || twin { copies[entry.trackID] = others }
            }
        }
        return copies
    }

    static func recordings(_ entries: [Entry], release: [String: Int],
                           same: (String, String) -> Bool) -> [[String]] {
        var result: [[String]] = []
        for group in candidates(entries) {
            var root = Dictionary(group.map { ($0.trackID, $0.trackID) }, uniquingKeysWith: { first, _ in first })
            func top(_ id: String) -> String {
                var id = id
                while let up = root[id], up != id { id = up }
                return id
            }
            var linked = Set<String>()
            for (i, a) in group.enumerated() {
                for b in group[(i + 1)...] where sameRecording(a, b, release: release, same: same) {
                    root[top(b.trackID)] = top(a.trackID)
                    linked.formUnion([a.trackID, b.trackID])
                }
            }
            var clusters: [String: [String]] = [:]
            for entry in group where linked.contains(entry.trackID) {
                clusters[top(entry.trackID), default: []].append(entry.trackID)
            }
            result += clusters.values.filter { $0.count > 1 }
        }
        return result
    }

    static func candidates(_ entries: [Entry]) -> [[Entry]] {
        var byKey: [String: [Entry]] = [:]
        for entry in entries { byKey[entry.key, default: []].append(entry) }
        return byKey.values.filter { $0.count > 1 }
    }

    static func sameRecording(_ a: Entry, _ b: Entry, release: [String: Int], same: (String, String) -> Bool) -> Bool {
        guard a.trackID != b.trackID, a.albumID == b.albumID || !sameRelease(a.albumID, b.albumID, release) else { return false }
        return same(a.trackID, b.trackID)
    }

    private static func sameRelease(_ a: String, _ b: String, _ release: [String: Int]) -> Bool {
        guard let left = release[a] else { return false }
        return left == release[b]
    }
}

struct SameRecordings: Equatable, Sendable {
    let groups: [[String]]
    let copies: [String: [VersionDuplicates.Copy]]

    static let none = SameRecordings(groups: [], copies: [:])
}

struct LibraryDuplicatePairs {
    let versions: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]
    let unchecked: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]
}
