import Foundation

enum ArtistReleaseList {
    struct Entry<Item> {
        let title: String
        let year: Int?
        let item: Item
    }

    static func merged<Item>(library: [Entry<Item>], apple: [Entry<Item>]) -> [Item] {
        var owned: [String: Entry<Item>] = [:]
        for entry in library where owned[key(entry.title)] == nil { owned[key(entry.title)] = entry }
        var listed: Set<String> = []
        var order: [Entry<Item>] = []
        for entry in apple where listed.insert(key(entry.title)).inserted {
            order.append(owned[key(entry.title)] ?? entry)
        }
        for entry in library where listed.insert(key(entry.title)).inserted {
            order.append(entry)
        }
        return order.enumerated().sorted { a, b in
            let ya = a.element.year ?? Int.min
            let yb = b.element.year ?? Int.min
            return ya != yb ? ya > yb : a.offset < b.offset
        }.map(\.element.item)
    }

    private static func key(_ title: String) -> String {
        CatalogMerge.folded(title).lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
