import Foundation

struct UserPlaylist: Identifiable, Equatable, Sendable, Codable {
    let id: UUID
    var name: String
    private(set) var items: [MediaItem]
    var createdAt: Date
    var updatedAt: Date

    init(id: UUID, name: String, items: [MediaItem], createdAt: Date, updatedAt: Date) {
        self.id = id
        self.name = name
        self.items = Self.unique(items)
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    @discardableResult
    mutating func setItems(_ next: [MediaItem]) -> Bool {
        let kept = Self.unique(next)
        guard kept != items else { return false }
        items = kept
        return true
    }

    mutating func append(_ added: [MediaItem]) -> Bool { setItems(items + added) }

    mutating func remove(itemID: String) -> Bool { setItems(items.filter { $0.id != itemID }) }

    mutating func arrange(listedFirst ids: [String]) -> Bool {
        let byID = Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let listed = ids.compactMap { byID[$0] }
        let moved = Set(listed.map(\.id))
        return setItems(listed + items.filter { !moved.contains($0.id) })
    }

    private static func unique(_ items: [MediaItem]) -> [MediaItem] {
        var seen = Set<String>()
        return items.filter { seen.insert($0.id).inserted }
    }
}
