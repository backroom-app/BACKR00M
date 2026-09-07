import Combine
import Foundation

/// One listened track: a full `MediaItem` snapshot (so rows render artwork
/// even for module tracks) plus when it played.
struct PlayHistoryEntry: Identifiable, Equatable, Sendable, Codable {
    let id: UUID
    let item: MediaItem
    let playedAt: Date
}

/// Recently listened tracks — the queue overlay's History list (Apple Music
/// shows what you actually played; ours is fed locally and doubles as the
/// local view of scrobble history). Persisted to `Play History.json` next to
/// the database, newest first, capped at 100. Consecutive repeats of the same
/// track collapse into one entry.
@MainActor
final class PlayHistoryStore: ObservableObject {
    static let shared = PlayHistoryStore()

    @Published private(set) var entries: [PlayHistoryEntry] = []

    private static let maxEntries = 100
    private static var fileURL: URL {
        DatabaseStore.folder.appendingPathComponent("Play History.json")
    }

    private init() {
        entries = Self.load()
    }

    func record(_ item: MediaItem, at date: Date = Date()) {
        // Repeats of the SAME track queue back-to-back (repeat-one, or the
        // natural-end → auto-advance double-path) shouldn't stack duplicates.
        if entries.first?.item.id == item.id { return }
        entries.insert(PlayHistoryEntry(id: UUID(), item: item, playedAt: date), at: 0)
        if entries.count > Self.maxEntries {
            entries.removeLast(entries.count - Self.maxEntries)
        }
        persist()
    }

    func clear() {
        entries = []
        persist()
    }

    private static func load() -> [PlayHistoryEntry] {
        guard let data = try? Data(contentsOf: fileURL),
              let entries = try? JSONDecoder().decode([PlayHistoryEntry].self, from: data) else {
            return []
        }
        return entries
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(entries) {
            try? data.write(to: Self.fileURL, options: .atomic)
        }
    }
}
