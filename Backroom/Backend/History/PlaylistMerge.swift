import Foundation

enum PlaylistMerge {
    enum Outcome: Equatable, Sendable {
        case apply(PlaylistState?)
        case nothing
        case conflict(String)
    }

    static func reverting(before: PlaylistState?, after: PlaylistState?, current: PlaylistState?) -> Outcome {
        switch (before, after) {
        case (nil, nil):
            return .nothing
        case (nil, .some(let after)):
            guard let current else { return .nothing }
            guard current == after else { return .conflict("The playlist changed after it was created.") }
            return .apply(nil)
        case (.some(let before), nil):
            guard current == nil else { return .nothing }
            return .apply(before)
        case (.some(let before), .some(let after)):
            guard let current else { return .conflict("The playlist was deleted afterwards.") }
            let reverted = revert(before: before, after: after, current: current)
            if reverted == current {
                return before == after || current == before ? .nothing : .conflict("Later changes already replaced this one.")
            }
            return .apply(reverted)
        }
    }

    static func revert(before: PlaylistState, after: PlaylistState, current: PlaylistState) -> PlaylistState {
        var name = current.name
        if before.name != after.name, current.name == after.name { name = before.name }

        let change = PlaylistDiff(from: before.items, to: after.items)
        let added = Set(change.added)
        var items = current.items
        items.removeAll { added.contains($0) }

        if change.reordered {
            let beforeSet = Set(before.items)
            let commonAfter = after.items.filter { beforeSet.contains($0) }
            let rank = Dictionary(before.items.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
            let afterRank = Dictionary(commonAfter.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
            let slots = items.indices.filter { afterRank[items[$0]] != nil }
            let present = slots.map { items[$0] }
            if present.sorted(by: { (afterRank[$0] ?? 0) < (afterRank[$1] ?? 0) }) == present {
                let ordered = present.sorted { (rank[$0] ?? 0) < (rank[$1] ?? 0) }
                for (slot, id) in zip(slots, ordered) { items[slot] = id }
            }
        }

        let removed = Set(change.removed)
        var present = Set(items)
        for (offset, id) in before.items.enumerated() where removed.contains(id) && !present.contains(id) {
            let anchor = before.items[..<offset].reversed().first { present.contains($0) }
            let at = anchor.flatMap { items.firstIndex(of: $0) }.map { $0 + 1 } ?? 0
            items.insert(id, at: at)
            present.insert(id)
        }
        return PlaylistState(name: name, items: items)
    }
}
