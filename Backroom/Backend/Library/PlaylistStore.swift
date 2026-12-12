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
        HistoryStore.shared.baseline(playlists)
    }

    func playlist(_ id: UUID) -> UserPlaylist? {
        playlists.first { $0.id == id }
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
        create(id: UUID(), name: name)
    }

    @discardableResult
    func create(id: UUID, name: String) -> UserPlaylist {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let playlist = UserPlaylist(
            id: id,
            name: trimmed.isEmpty ? "New Playlist" : trimmed,
            items: [],
            createdAt: Date(),
            updatedAt: Date()
        )
        playlists.append(playlist)
        persist()
        HistoryStore.shared.record(.create, [(playlist.id, nil, playlist)])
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
        edit(id, .rename) { playlist in
            guard playlist.name != trimmed else { return false }
            playlist.name = trimmed
            return true
        }
    }

    func delete(id: UUID) {
        guard let old = playlist(id) else { return }
        playlists.removeAll { $0.id == id }
        persist()
        HistoryStore.shared.record(.delete, [(id, old, nil)])
    }

    func add(_ items: [MediaItem], to id: UUID) {
        guard let playlist = playlists.first(where: { $0.id == id }) else { return }
        let existing = Set(playlist.items.map(\.id))
        let resolved = AlbumFactsStore.resolved(items.filter { !existing.contains($0.id) })
        edit(id, .add) { $0.append(resolved) }
    }

    func remove(itemID: String, from id: UUID) {
        edit(id, .remove) { $0.remove(itemID: itemID) }
    }

    func reorder(id: UUID, orderedItemIDs: [String]) {
        edit(id, .reorder) { $0.arrange(listedFirst: orderedItemIDs) }
    }

    func move(itemIDs: [String], from source: UUID, to target: UUID) {
        guard source != target, let from = playlist(source), let to = playlist(target) else { return }
        let moving = Set(itemIDs)
        let carried = from.items.filter { moving.contains($0.id) }
        guard !carried.isEmpty else { return }
        var nextFrom = from
        var nextTo = to
        nextFrom.setItems(from.items.filter { !moving.contains($0.id) })
        let present = Set(to.items.map(\.id))
        _ = nextTo.append(carried.filter { !present.contains($0.id) })
        let now = Date()
        nextFrom.updatedAt = now
        nextTo.updatedAt = now
        playlists = playlists.map { $0.id == source ? nextFrom : $0.id == target ? nextTo : $0 }
        persist()
        HistoryStore.shared.record(.move, [(source, from, nextFrom), (target, to, nextTo)])
    }

    func applyHistory(_ targets: [(UUID, PlaylistState?)], kind: LibraryOperation.Kind,
                      undoes: UUID? = nil, restoredFrom: UUID? = nil, label: String? = nil) async -> Bool {
        let wanted = targets.flatMap { $0.1?.items ?? [] }
        var known = Dictionary(playlists.flatMap(\.items).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let missing = wanted.filter { known[$0] == nil }
        if !missing.isEmpty {
            for (id, item) in await HistoryStore.shared.items(missing) { known[id] = item }
        }
        guard wanted.allSatisfy({ known[$0] != nil }) else { return false }
        var next = playlists
        var changes: [(id: UUID, before: UserPlaylist?, after: UserPlaylist?)] = []
        let now = Date()
        for (id, state) in targets {
            let before = next.first { $0.id == id }
            guard let state else {
                next.removeAll { $0.id == id }
                changes.append((id, before, nil))
                continue
            }
            let items = state.items.compactMap { known[$0] }
            var after = before ?? UserPlaylist(id: id, name: state.name, items: [], createdAt: now, updatedAt: now)
            after.name = state.name
            after.setItems(items)
            after.updatedAt = now
            if let at = next.firstIndex(where: { $0.id == id }) { next[at] = after } else { next.append(after) }
            changes.append((id, before, after))
        }
        guard next != playlists else { return true }
        playlists = next
        persist()
        HistoryStore.shared.record(kind, changes, undoes: undoes, restoredFrom: restoredFrom, label: label)
        return true
    }

    private func edit(_ id: UUID, _ kind: LibraryOperation.Kind, _ change: (inout UserPlaylist) -> Bool) {
        guard let index = playlists.firstIndex(where: { $0.id == id }) else { return }
        let before = playlists[index]
        var playlist = before
        guard change(&playlist) else { return }
        playlist.updatedAt = Date()
        playlists[index] = playlist
        persist()
        HistoryStore.shared.record(kind, [(id, before, playlist)])
    }

    private func persist() {
        Self.file.save(playlists)
    }
}
