import Combine
import Foundation

struct UserPlaylist: Identifiable, Equatable, Sendable, Codable {
    let id: UUID
    var name: String
    var items: [MediaItem]
    var createdAt: Date
    var updatedAt: Date

    mutating func append(_ added: [MediaItem]) -> Bool {
        let existing = Set(items.map(\.id))
        let fresh = added.filter { !existing.contains($0.id) }
        guard !fresh.isEmpty else { return false }
        items.append(contentsOf: fresh)
        return true
    }

    mutating func remove(itemID: String) -> Bool {
        items.removeAll { $0.id == itemID }
        return true
    }

    mutating func arrange(listedFirst ids: [String]) -> Bool {
        let byID = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
        let listed = ids.compactMap { byID[$0] }
        let moved = Set(listed.map(\.id))
        let next = listed + items.filter { !moved.contains($0.id) }
        guard next != items else { return false }
        items = next
        return true
    }
}

@MainActor
final class PlaylistStore: ObservableObject {
    static let shared = PlaylistStore()

    @Published private(set) var playlists: [UserPlaylist] = []

    private static let file = SavedFile<[UserPlaylist]>("Playlists.json", format: .json)

    private init() {
        let stored = Self.file.value ?? []
        playlists = Self.restoredPlaylists(stored)
        if playlists != stored { persist() }
        LibraryMirrors.watch(self)
    }

    nonisolated static func restoredPlaylists(_ playlists: [UserPlaylist]) -> [UserPlaylist] {
        let documents = DatabaseStore.folder.path
        return playlists.map { playlist in
            var playlist = playlist
            playlist.items = playlist.items.map { DatabaseStore.rebasedToDocuments($0, documents: documents) }
            return playlist
        }
    }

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

    func replaceArtwork(file: URL, where match: (MediaItem) -> Bool) {
        let next = playlists.map { playlist in
            var playlist = playlist
            playlist.items = playlist.items.map { match($0) && $0.artworkURL != file ? $0.withArtwork(file) : $0 }
            return playlist
        }
        guard next != playlists else { return }
        playlists = next
        persist()
    }

    func rename(id: UUID, name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        edit(id) { $0.name = trimmed; return true }
    }

    func delete(id: UUID) {
        playlists.removeAll { $0.id == id }
        persist()
    }

    func add(_ items: [MediaItem], to id: UUID) {
        guard let playlist = playlists.first(where: { $0.id == id }) else { return }
        let existing = Set(playlist.items.map(\.id))
        let resolved = AlbumFactsStore.resolved(items.filter { !existing.contains($0.id) })
        edit(id) { $0.append(resolved) }
    }

    func remove(itemID: String, from id: UUID) {
        edit(id) { $0.remove(itemID: itemID) }
    }

    func reorder(id: UUID, orderedItemIDs: [String]) {
        edit(id) { $0.arrange(listedFirst: orderedItemIDs) }
    }

    private func edit(_ id: UUID, _ change: (inout UserPlaylist) -> Bool) {
        guard let index = playlists.firstIndex(where: { $0.id == id }) else { return }
        var playlist = playlists[index]
        guard change(&playlist) else { return }
        playlist.updatedAt = Date()
        playlists[index] = playlist
        persist()
    }

    private func persist() {
        Self.file.save(playlists)
    }
}
