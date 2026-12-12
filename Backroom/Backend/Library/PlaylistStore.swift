import Combine
import Foundation

@MainActor
final class PlaylistStore: ObservableObject {
    let shelf: LibraryShelf<[UserPlaylist]>
    let objectWillChange: ObservableObjectPublisher
    private let forwarding: AnyCancellable

    nonisolated private static let saved = SavedRead<[UserPlaylist]>("Playlists.json", format: .json)

    nonisolated static var savedItems: [MediaItem] {
        restoredPlaylists(saved.value ?? []).flatMap(\.items)
    }

    var playlists: [UserPlaylist] { shelf.value }

    init(_ write: borrowing LibraryWrite) {
        let stored = Self.saved.value ?? []
        let restored = Self.restoredPlaylists(stored)
        shelf = LibraryShelf(write, restored, saved: Self.saved)
        if restored != stored { shelf.set(write, restored) }
        let change = ObservableObjectPublisher()
        objectWillChange = change
        forwarding = shelf.objectWillChange.sink { change.send() }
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

    func create(_ write: borrowing LibraryWrite, id: UUID, name: String) {
        var book = PlaylistBook(playlists)
        let edit = book.create(id: id, name: name, at: Date())
        commit(write, book, .create, [edit])
    }

    func replaceArtwork(_ write: borrowing LibraryWrite, file: URL, where match: (MediaItem) -> Bool) {
        var book = PlaylistBook(playlists)
        guard book.replaceArtwork(file: file, where: match) else { return }
        shelf.set(write, book.playlists)
    }

    func rename(_ write: borrowing LibraryWrite, id: UUID, name: String) {
        var book = PlaylistBook(playlists)
        guard let edit = book.rename(id: id, name: name, at: Date()) else { return }
        commit(write, book, .rename, [edit])
    }

    func delete(_ write: borrowing LibraryWrite, id: UUID) {
        var book = PlaylistBook(playlists)
        guard let edit = book.delete(id: id) else { return }
        commit(write, book, .delete, [edit])
    }

    func add(_ write: borrowing LibraryWrite, _ items: [MediaItem], to id: UUID) {
        guard let missing = PlaylistBook(playlists).missing(items, from: id) else { return }
        let resolved = AlbumFactsStore.resolved(missing)
        var book = PlaylistBook(playlists)
        guard let edit = book.add(resolved, to: id, at: Date()) else { return }
        commit(write, book, .add, [edit])
    }

    func remove(_ write: borrowing LibraryWrite, itemID: String, from id: UUID) {
        var book = PlaylistBook(playlists)
        guard let edit = book.remove(itemID: itemID, from: id, at: Date()) else { return }
        commit(write, book, .remove, [edit])
    }

    func reorder(_ write: borrowing LibraryWrite, id: UUID, orderedItemIDs: [String]) {
        var book = PlaylistBook(playlists)
        guard let edit = book.reorder(id: id, orderedItemIDs: orderedItemIDs, at: Date()) else { return }
        commit(write, book, .reorder, [edit])
    }

    func move(_ write: borrowing LibraryWrite, itemIDs: [String], from source: UUID, to target: UUID) {
        var book = PlaylistBook(playlists)
        let edits = book.move(itemIDs: itemIDs, from: source, to: target, at: Date())
        guard !edits.isEmpty else { return }
        commit(write, book, .move, edits)
    }

    func applyHistory(_ write: borrowing LibraryWrite, _ targets: [(UUID, PlaylistState?)], kind: LibraryOperation.Kind,
                      undoes: UUID? = nil, restoredFrom: UUID? = nil, label: String? = nil) async -> Bool {
        var known = PlaylistBook(playlists).knownItems
        let missing = PlaylistBook.wanted(targets).filter { known[$0] == nil }
        if !missing.isEmpty {
            for (id, item) in await HistoryStore.shared.items(missing) { known[id] = item }
        }
        var book = PlaylistBook(playlists)
        guard let edits = book.restore(targets, known: known, at: Date()) else { return false }
        guard book.playlists != playlists else { return true }
        commit(write, book, kind, edits, undoes: undoes, restoredFrom: restoredFrom, label: label)
        return true
    }

    private func commit(_ write: borrowing LibraryWrite, _ book: PlaylistBook, _ kind: LibraryOperation.Kind, _ edits: [PlaylistEdit],
                        undoes: UUID? = nil, restoredFrom: UUID? = nil, label: String? = nil) {
        shelf.set(write, book.playlists)
        HistoryStore.shared.record(kind, edits.map { ($0.id, $0.before, $0.after) },
                                   undoes: undoes, restoredFrom: restoredFrom, label: label)
    }
}
