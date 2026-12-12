import Foundation

enum VersionDuplicates {
    struct Entry {
        let albumID: String
        let albumTitle: String
        let trackID: String
        let key: String
        var path: String? = nil
    }

    struct Copy: Equatable {
        let sourceID: String
        let albumTitle: String
    }

    static func copies(_ entries: [Entry], release: [String: Int],
                       titleBefore: (String, String) -> Bool,
                       same: (String, String) -> Bool) -> [String: [Copy]] {
        var copies: [String: [Copy]] = [:]
        for group in candidates(entries) {
            let sorted = group.sorted { titleBefore($0.albumTitle, $1.albumTitle) }
            for entry in group {
                let others = sorted
                    .filter { $0.albumID != entry.albumID && !sameRelease($0.albumID, entry.albumID, release) }
                    .filter { same(entry.trackID, $0.trackID) }
                    .map { Copy(sourceID: $0.trackID, albumTitle: $0.albumTitle) }
                let twin = group.contains {
                    $0.albumID == entry.albumID && $0.trackID != entry.trackID && same(entry.trackID, $0.trackID)
                }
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
                for b in group[(i + 1)...] where a.trackID != b.trackID {
                    let otherRelease = a.albumID != b.albumID && !sameRelease(a.albumID, b.albumID, release)
                    guard a.albumID == b.albumID || otherRelease, same(a.trackID, b.trackID) else { continue }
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

    private static func sameRelease(_ a: String, _ b: String, _ release: [String: Int]) -> Bool {
        guard let left = release[a] else { return false }
        return left == release[b]
    }
}
