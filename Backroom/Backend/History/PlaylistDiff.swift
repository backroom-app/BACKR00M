import Foundation

struct PlaylistDiff: Equatable, Sendable {
    let added: [String]
    let removed: [String]
    let moved: Int
    let reordered: Bool

    static let none = PlaylistDiff(from: [], to: [])

    init(from old: [String], to new: [String]) {
        let oldSongs = Self.songs(old)
        let newSongs = Self.songs(new)
        let oldSet = Set(oldSongs)
        let newSet = Set(newSongs)
        added = newSongs.filter { !oldSet.contains($0) }
        removed = oldSongs.filter { !newSet.contains($0) }
        let keptOld = oldSongs.filter(newSet.contains)
        let keptNew = newSongs.filter(oldSet.contains)
        reordered = keptOld != keptNew
        moved = reordered ? Self.moves(from: keptOld, to: keptNew) : 0
    }

    init(_ kind: LibraryOperation.Kind, before: PlaylistState?, after: PlaylistState?) {
        guard kind != .baseline else {
            self = .none
            return
        }
        self.init(from: before?.items ?? [], to: after?.items ?? [])
    }

    var isEmpty: Bool { added.isEmpty && removed.isEmpty && !reordered }

    static func songs(_ list: [String]) -> [String] {
        var seen: Set<String> = []
        return list.filter { seen.insert($0).inserted }
    }

    private static func moves(from old: [String], to new: [String]) -> Int {
        let rank = Dictionary(uniqueKeysWithValues: old.enumerated().map { ($1, $0) })
        let sequence = new.compactMap { rank[$0] }
        var tails: [Int] = []
        for value in sequence {
            var low = 0
            var high = tails.count
            while low < high {
                let mid = (low + high) / 2
                if tails[mid] < value { low = mid + 1 } else { high = mid }
            }
            if low == tails.count { tails.append(value) } else { tails[low] = value }
        }
        return sequence.count - tails.count
    }
}

struct VersionComparison: Equatable, Sendable {
    let restoring: PlaylistDiff
    let nameNow: String?
    let nameThen: String

    init(version: PlaylistState, now: PlaylistState?) {
        restoring = PlaylistDiff(from: now?.items ?? [], to: version.items)
        nameThen = version.name
        nameNow = now?.name
    }

    var comesBack: [String] { restoring.added }
    var leaves: [String] { restoring.removed }
    var reordered: Bool { restoring.reordered }
    var renamed: Bool { nameNow.map { $0 != nameThen } ?? false }
    var isSame: Bool { restoring.isEmpty && !renamed }

    var effect: String {
        var parts: [String] = []
        if !comesBack.isEmpty { parts.append("brings back \(OperationText.songs(comesBack.count))") }
        if !leaves.isEmpty { parts.append("takes out \(OperationText.songs(leaves.count))") }
        if reordered { parts.append(parts.isEmpty ? "puts the songs back in this order" : "puts them in this order") }
        if renamed { parts.append("names it “\(nameThen)” again") }
        guard !parts.isEmpty else { return "Your playlist already matches this version." }
        let joined = parts.count > 1 ? parts.dropLast().joined(separator: ", ") + " and " + (parts.last ?? "") : parts[0]
        return "Restoring " + joined + "."
    }
}
