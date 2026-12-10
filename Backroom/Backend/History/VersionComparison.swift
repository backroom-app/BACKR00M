import Foundation

struct VersionComparison: Equatable, Sendable {
    let comesBack: [String]
    let leaves: [String]
    let reordered: Bool
    let nameNow: String?
    let nameThen: String

    init(version: PlaylistState, now: PlaylistState?) {
        let thenItems = version.items
        let nowItems = now?.items ?? []
        let thenSet = Set(thenItems)
        let nowSet = Set(nowItems)
        comesBack = Self.unique(thenItems.filter { !nowSet.contains($0) })
        leaves = Self.unique(nowItems.filter { !thenSet.contains($0) })
        reordered = thenItems.filter(nowSet.contains) != nowItems.filter(thenSet.contains)
        nameThen = version.name
        nameNow = now?.name
    }

    var renamed: Bool { nameNow.map { $0 != nameThen } ?? false }
    var isSame: Bool { comesBack.isEmpty && leaves.isEmpty && !reordered && !renamed }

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

    private static func unique(_ ids: [String]) -> [String] {
        var seen: Set<String> = []
        return ids.filter { seen.insert($0).inserted }
    }
}
