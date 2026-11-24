import Combine
import Foundation

/// A user-created playlist: an ordered list of `MediaItem` snapshots. Items
/// carry full metadata (title/artist/art/source) so a playlist row renders
/// even for module tracks that can't be re-searched after a relaunch; playback
/// resolves the source live (local files play from disk, module tracks ask
/// their module again). Mirror of Apple Music: playlists are ordered, and a
/// song can be in many playlists.
struct UserPlaylist: Identifiable, Equatable, Sendable, Codable {
    let id: UUID
    var name: String
    var items: [MediaItem]
    var createdAt: Date
    var updatedAt: Date

    /// First item that carries artwork — the playlist tile's cover until we
    /// build the real multi-cover mosaic.
    var artworkURL: URL? {
        items.first(where: { $0.artworkURL != nil })?.artworkURL
    }

    var totalDuration: TimeInterval {
        items.reduce(0) { $0 + ($1.duration ?? 0) }
    }
}

/// Owns user playlists. Persisted as `Playlists.json` next to the library
/// database (visible in the Files-app folder, same as Modules.json). Plain
/// file read/write on every mutation — consistent with the rest of the
/// local-library layer, which never locks.
@MainActor
final class PlaylistStore: ObservableObject {
    static let shared = PlaylistStore()

    @Published private(set) var playlists: [UserPlaylist] = []

    private static var fileURL: URL {
        DatabaseStore.folder.appendingPathComponent("Playlists.json")
    }

    private init() {
        let stored = Self.load()
        playlists = Self.restoredPlaylists(stored)
        if playlists != stored { persist() }
    }

    nonisolated static func restoredPlaylists(_ playlists: [UserPlaylist]) -> [UserPlaylist] {
        playlists.map { playlist in
            var playlist = playlist
            playlist.items = playlist.items.map { DatabaseStore.rebasedToDocuments($0, documents: DatabaseStore.folder.path) }
            return playlist
        }
    }

    // MARK: - Mutations (each persists)

    @discardableResult
    func create(name: String) -> UserPlaylist {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let playlist = UserPlaylist(
            id: UUID(),
            name: trimmed.isEmpty ? "New Playlist" : trimmed,
            items: [],
            createdAt: Date(),
            updatedAt: Date()
        )
        playlists.append(playlist)
        persist()
        return playlist
    }

    /// Re-point every playlist item `match` accepts at `file`.
    func replaceArtwork(file: URL, where match: (MediaItem) -> Bool) {
        var changed = false
        for p in playlists.indices {
            for i in playlists[p].items.indices
            where match(playlists[p].items[i]) && playlists[p].items[i].artworkURL != file {
                playlists[p].items[i] = playlists[p].items[i].withArtwork(file)
                changed = true
            }
        }
        if changed { persist() }
    }

    func rename(id: UUID, name: String) {
        guard let index = playlists.firstIndex(where: { $0.id == id }) else { return }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        playlists[index].name = trimmed
        playlists[index].updatedAt = Date()
        persist()
    }

    func delete(id: UUID) {
        playlists.removeAll { $0.id == id }
        persist()
    }

    /// Append items to a playlist (dedup by item id), preserving order.
    func add(_ items: [MediaItem], to id: UUID) {
        guard let index = playlists.firstIndex(where: { $0.id == id }), !items.isEmpty else { return }
        let existing = Set(playlists[index].items.map(\.id))
        let fresh = AlbumFactsStore.resolved(items.filter { !existing.contains($0.id) })
        guard !fresh.isEmpty else { return }
        playlists[index].items.append(contentsOf: fresh)
        playlists[index].updatedAt = Date()
        persist()
    }

    func remove(itemID: String, from id: UUID) {
        guard let index = playlists.firstIndex(where: { $0.id == id }) else { return }
        playlists[index].items.removeAll { $0.id == itemID }
        playlists[index].updatedAt = Date()
        persist()
    }

    /// Apply a full drag-reorder: `orderedItemIDs` is the row order the user
    /// dragged to. Items missing from it (shouldn't happen) keep their old
    /// relative order, appended at the end, so a stale callback can never
    /// silently drop songs.
    func reorder(id: UUID, orderedItemIDs: [String]) {
        guard let index = playlists.firstIndex(where: { $0.id == id }) else { return }
        let byID = Dictionary(uniqueKeysWithValues: playlists[index].items.map { ($0.id, $0) })
        var reordered = orderedItemIDs.compactMap { byID[$0] }
        let dragged = Set(reordered.map(\.id))
        reordered += playlists[index].items.filter { !dragged.contains($0.id) }
        guard reordered != playlists[index].items else { return }
        playlists[index].items = reordered
        playlists[index].updatedAt = Date()
        persist()
    }

    // MARK: - Persistence

    private static func load() -> [UserPlaylist] {
        guard let data = try? Data(contentsOf: fileURL),
              let playlists = try? JSONDecoder().decode([UserPlaylist].self, from: data) else {
            return []
        }
        return playlists
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(playlists) {
            try? AppDataRegistry.write(data, to: Self.fileURL)
        }
    }
}
