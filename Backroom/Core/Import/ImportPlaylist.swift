import Foundation

struct ImportPlaylist: Equatable, Sendable {
    private var id: UUID?
    private var found: [MediaItem] = []

    mutating func open() -> (id: UUID, created: Bool) {
        if let id { return (id, false) }
        let made = UUID()
        id = made
        return (made, true)
    }

    mutating func keep(_ item: MediaItem) {
        found.append(item)
    }

    mutating func save() -> (items: [MediaItem], id: UUID)? {
        guard let id, !found.isEmpty else { return nil }
        let items = found
        found.removeAll()
        return (items, id)
    }

    mutating func close() {
        id = nil
    }

    mutating func reset() {
        id = nil
        found = []
    }
}
