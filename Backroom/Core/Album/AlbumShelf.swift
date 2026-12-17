import Foundation

struct AlbumShelf<Entry> {
    let entries: [Entry]
    let index: Int

    init(_ entries: [Entry], at index: Int) {
        self.entries = entries
        self.index = PagerPages.shown(index, count: entries.count)
    }

    init?(_ entries: [Entry], opening id: String, by key: (Entry) -> String) {
        guard let found = entries.firstIndex(where: { key($0) == id }) else { return nil }
        self.init(entries, at: found)
    }

    var arrows: PagerArrows { PagerArrows.at(index, count: entries.count) }
}

struct PagerArrows: Equatable {
    var back = false
    var forward = false

    static let none = PagerArrows()

    static func at(_ index: Int, count: Int) -> PagerArrows {
        guard count > 1 else { return PagerArrows.none }
        let shown = PagerPages.shown(index, count: count)
        return PagerArrows(back: shown > 0, forward: shown < count - 1)
    }
}

enum AlbumShelfOrder {
    static func releases<Item>(_ items: [Item], id: (Item) -> String, versions: (Item) -> [Item]) -> [Item] {
        var seen = Set<String>()
        var ordered: [Item] = []
        for item in items {
            for release in versions(item) where seen.insert(id(release)).inserted {
                ordered.append(release)
            }
        }
        return ordered
    }

    static func oneEach<Item>(_ items: [Item], keeping kept: Set<String>, id: (Item) -> String,
                              name: (Item) -> String, isExplicit: (Item) -> Bool) -> [Item] {
        let keptNames = Set(items.filter { kept.contains(id($0)) }.map(name))
        var slots: [Item] = []
        var extra: [String: Int] = [:]
        for item in items {
            if kept.contains(id(item)) {
                slots.append(item)
                continue
            }
            let key = name(item)
            if keptNames.contains(key) { continue }
            if let slot = extra[key] {
                if isExplicit(item) && !isExplicit(slots[slot]) { slots[slot] = item }
            } else {
                extra[key] = slots.count
                slots.append(item)
            }
        }
        return slots
    }
}
