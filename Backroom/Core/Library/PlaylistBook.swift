import Foundation

struct PlaylistEdit: Equatable, Sendable {
    let id: UUID
    let before: UserPlaylist?
    let after: UserPlaylist?
}

struct PlaylistBook: Equatable, Sendable {
    private(set) var playlists: [UserPlaylist]

    init(_ playlists: [UserPlaylist]) {
        self.playlists = playlists
    }

    func playlist(_ id: UUID) -> UserPlaylist? {
        playlists.first { $0.id == id }
    }

    mutating func create(id: UUID, name: String, at now: Date) -> PlaylistEdit {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let playlist = UserPlaylist(id: id, name: trimmed.isEmpty ? "New Playlist" : trimmed, items: [],
                                    createdAt: now, updatedAt: now)
        playlists.append(playlist)
        return PlaylistEdit(id: id, before: nil, after: playlist)
    }

    mutating func rename(id: UUID, name: String, at now: Date) -> PlaylistEdit? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return edit(id, at: now) { playlist in
            guard playlist.name != trimmed else { return false }
            playlist.name = trimmed
            return true
        }
    }

    mutating func delete(id: UUID) -> PlaylistEdit? {
        guard let old = playlist(id) else { return nil }
        playlists.removeAll { $0.id == id }
        return PlaylistEdit(id: id, before: old, after: nil)
    }

    func missing(_ items: [MediaItem], from id: UUID) -> [MediaItem]? {
        guard let playlist = playlist(id) else { return nil }
        let existing = Set(playlist.items.map(\.id))
        return items.filter { !existing.contains($0.id) }
    }

    mutating func add(_ items: [MediaItem], to id: UUID, at now: Date) -> PlaylistEdit? {
        edit(id, at: now) { $0.append(items) }
    }

    mutating func remove(itemID: String, from id: UUID, at now: Date) -> PlaylistEdit? {
        edit(id, at: now) { $0.remove(itemID: itemID) }
    }

    mutating func reorder(id: UUID, orderedItemIDs: [String], at now: Date) -> PlaylistEdit? {
        edit(id, at: now) { $0.arrange(listedFirst: orderedItemIDs) }
    }

    mutating func move(itemIDs: [String], from source: UUID, to target: UUID, at now: Date) -> [PlaylistEdit] {
        guard source != target, let from = playlist(source), let to = playlist(target) else { return [] }
        let moving = Set(itemIDs)
        let carried = from.items.filter { moving.contains($0.id) }
        guard !carried.isEmpty else { return [] }
        var nextFrom = from
        var nextTo = to
        nextFrom.setItems(from.items.filter { !moving.contains($0.id) })
        let present = Set(to.items.map(\.id))
        _ = nextTo.append(carried.filter { !present.contains($0.id) })
        nextFrom.updatedAt = now
        nextTo.updatedAt = now
        playlists = playlists.map { $0.id == source ? nextFrom : $0.id == target ? nextTo : $0 }
        return [PlaylistEdit(id: source, before: from, after: nextFrom), PlaylistEdit(id: target, before: to, after: nextTo)]
    }

    mutating func replaceArtwork(file: URL, where match: (MediaItem) -> Bool) -> Bool {
        let next = playlists.map { playlist in
            var playlist = playlist
            playlist.setItems(playlist.items.map { match($0) && $0.artworkURL != file ? $0.withArtwork(file) : $0 })
            return playlist
        }
        guard next != playlists else { return false }
        playlists = next
        return true
    }

    static func wanted(_ targets: [(UUID, PlaylistState?)]) -> [String] {
        targets.flatMap { $0.1?.items ?? [] }
    }

    var knownItems: [String: MediaItem] {
        Dictionary(playlists.flatMap(\.items).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    mutating func restore(_ targets: [(UUID, PlaylistState?)], known: [String: MediaItem], at now: Date) -> [PlaylistEdit]? {
        guard Self.wanted(targets).allSatisfy({ known[$0] != nil }) else { return nil }
        var next = playlists
        var edits: [PlaylistEdit] = []
        for (id, state) in targets {
            let before = next.first { $0.id == id }
            guard let state else {
                next.removeAll { $0.id == id }
                edits.append(PlaylistEdit(id: id, before: before, after: nil))
                continue
            }
            var after = before ?? UserPlaylist(id: id, name: state.name, items: [], createdAt: now, updatedAt: now)
            after.name = state.name
            after.setItems(state.items.compactMap { known[$0] })
            after.updatedAt = now
            if let at = next.firstIndex(where: { $0.id == id }) { next[at] = after } else { next.append(after) }
            edits.append(PlaylistEdit(id: id, before: before, after: after))
        }
        playlists = next
        return edits
    }

    private mutating func edit(_ id: UUID, at now: Date, _ change: (inout UserPlaylist) -> Bool) -> PlaylistEdit? {
        guard let index = playlists.firstIndex(where: { $0.id == id }) else { return nil }
        let before = playlists[index]
        var playlist = before
        guard change(&playlist) else { return nil }
        playlist.updatedAt = now
        playlists[index] = playlist
        return PlaylistEdit(id: id, before: before, after: playlist)
    }
}
