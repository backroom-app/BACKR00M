import Combine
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

@MainActor
final class PlaylistStore: ObservableObject {
    static let shared = PlaylistStore()

    @Published private(set) var playlists: [UserPlaylist] = []

    nonisolated private static let file = SavedFile<[UserPlaylist]>("Playlists.json", format: .json)

    nonisolated static var savedItems: [MediaItem] {
        restoredPlaylists(file.value ?? []).flatMap(\.items)
    }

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
            playlist.setItems(playlist.items.map { DatabaseStore.rebasedToDocuments($0, documents: documents) })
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
            playlist.setItems(playlist.items.map { match($0) && $0.artworkURL != file ? $0.withArtwork(file) : $0 })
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
