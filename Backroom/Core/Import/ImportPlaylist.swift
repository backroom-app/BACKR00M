import Foundation

struct ImportPlaylist: Equatable, Sendable {
    private(set) var id: UUID?
    private(set) var found: [MediaItem] = []

    mutating func open(_ name: String, making make: () -> UUID = UUID.init,
                       create: (UUID, String) -> Void) -> (id: UUID, created: Bool) {
        if let id { return (id, false) }
        let made = make()
        create(made, name)
        id = made
        return (made, true)
    }

    mutating func keep(_ item: MediaItem) {
        found.append(item)
    }

    mutating func save(_ add: ([MediaItem], UUID) -> Void) {
        guard let id, !found.isEmpty else { return }
        add(found, id)
        found.removeAll()
    }

    mutating func close() {
        id = nil
    }

    mutating func reset() {
        id = nil
        found = []
    }
}
