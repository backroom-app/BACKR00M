import Foundation

enum DuplicateFinder {
    struct Copy: Sendable, Equatable {
        let trackID: String
        let key: String
        let isLossless: Bool
        let bitrate: Int
        let bytes: Int64
    }

    struct Group: Sendable, Equatable {
        let keep: String
        let archive: [String]
        var all: [String] { [keep] + archive }
    }

    static func better(_ a: Copy, _ b: Copy) -> Bool {
        if a.isLossless != b.isLossless { return a.isLossless }
        if a.bitrate != b.bitrate { return a.bitrate > b.bitrate }
        if a.bytes != b.bytes { return a.bytes > b.bytes }
        return a.trackID < b.trackID
    }

    static func pairs(_ copies: [Copy]) -> [(Copy, Copy)] {
        var byKey: [String: [Copy]] = [:]
        for copy in copies { byKey[copy.key, default: []].append(copy) }
        var result: [(Copy, Copy)] = []
        for key in byKey.keys.sorted() {
            let group = byKey[key] ?? []
            guard group.count > 1 else { continue }
            for i in 0..<group.count {
                for j in (i + 1)..<group.count { result.append((group[i], group[j])) }
            }
        }
        return result
    }

    static func pending(_ copies: [Copy], sameSound: (String, String) -> Bool?) -> Int {
        pairs(copies).filter { sameSound($0.0.trackID, $0.1.trackID) == nil }.count
    }

    static func groups(_ copies: [Copy], sameSound: (String, String) -> Bool?) -> [Group] {
        var parent: [String: String] = [:]
        func root(_ id: String) -> String {
            var id = id
            while let up = parent[id], up != id { id = up }
            return id
        }
        for (a, b) in pairs(copies) where sameSound(a.trackID, b.trackID) == true {
            parent[a.trackID] = parent[a.trackID] ?? a.trackID
            parent[b.trackID] = parent[b.trackID] ?? b.trackID
            let ra = root(a.trackID), rb = root(b.trackID)
            if ra != rb { parent[rb] = ra }
        }
        var clusters: [String: [Copy]] = [:]
        for copy in copies where parent[copy.trackID] != nil {
            clusters[root(copy.trackID), default: []].append(copy)
        }
        return clusters.values
            .map { $0.sorted(by: better) }
            .filter { $0.count > 1 }
            .map { Group(keep: $0[0].trackID, archive: $0.dropFirst().map(\.trackID)) }
            .sorted { $0.keep < $1.keep }
    }
}
