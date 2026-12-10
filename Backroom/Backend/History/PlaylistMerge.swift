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

        let beforeSet = Set(before.items)
        let afterSet = Set(after.items)
        let added = afterSet.subtracting(beforeSet)
        var items = current.items.filter { !added.contains($0) }

        let common = before.items.filter { afterSet.contains($0) }
        let commonAfter = after.items.filter { beforeSet.contains($0) }
        if common != commonAfter {
            let rank = Dictionary(before.items.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
            let afterRank = Dictionary(commonAfter.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
            let slots = items.indices.filter { afterRank[items[$0]] != nil }
            let present = slots.map { items[$0] }
            if present.sorted(by: { (afterRank[$0] ?? 0) < (afterRank[$1] ?? 0) }) == present {
                let ordered = present.sorted { (rank[$0] ?? 0) < (rank[$1] ?? 0) }
                for (slot, id) in zip(slots, ordered) { items[slot] = id }
            }
        }

        var present = Set(items)
        for (offset, id) in before.items.enumerated() where !afterSet.contains(id) && !present.contains(id) {
            let anchor = before.items[..<offset].reversed().first { present.contains($0) }
            let at = anchor.flatMap { items.firstIndex(of: $0) }.map { $0 + 1 } ?? 0
            items.insert(id, at: at)
            present.insert(id)
        }
        return PlaylistState(name: name, items: items)
    }

    static func movedCount(from old: [String], to new: [String]) -> Int {
        let newSet = Set(new)
        let oldSet = Set(old)
        let common = old.filter { newSet.contains($0) }
        guard common.count > 1 else { return 0 }
        let rank = Dictionary(common.enumerated().map { ($1, $0) }, uniquingKeysWith: { first, _ in first })
        let sequence = new.filter { oldSet.contains($0) }.compactMap { rank[$0] }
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
