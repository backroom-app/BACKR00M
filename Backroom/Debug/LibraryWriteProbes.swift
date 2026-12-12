#if LIBRARY_WRITE_PROBES
import Foundation

@MainActor
enum LibraryWriteProbes {
    static func playlistDeleteWithoutToken(_ id: UUID) { PlaylistStore.shared.delete(id: id) }
    static func favoriteToggleWithoutToken(_ item: MediaItem) { FavoritesStore.shared.toggle(item) }
    static func diskWriterOutside(_ id: UUID) { LibraryWriter.disk.deletePlaylist(id) }
    static func secondStateOnDisk() -> LibraryState { LibraryState(writer: .disk) }
    static func tokenMadeOutside() { PlaylistStore.shared.delete(LibraryWrite(), id: UUID()) }
    static func shelfBuiltWithoutToken() -> LibraryShelf<[UserPlaylist]> { LibraryShelf([], saved: nil) }
    static func shelfSetWithoutToken() { PlaylistStore.shared.shelf.set([]) }
    static func shelfValueAssigned() { PlaylistStore.shared.shelf.value = [] }
    static func savedFileReached() { SavedRead<[UserPlaylist]>("Playlists.json", format: .json).file.save([]) }
    static func favoritesFormatReached() -> SavedFileFormat<Set<String>> { FavoritesFile.format }
    static func playlistsShownWithoutStore() { LibraryState.shared.apply(LibraryChange.playlists([])) }
    static func favoritesShownWithoutStore() { LibraryState.shared.apply(LibraryChange.favorites([], kept: [])) }
    static func mirrorMadeOutside() { LibraryState.shared.apply(.mirrored(LibraryMirror(.playlists([])))) }
}

extension PlaylistStore {
    func wipeWithoutToken() { shelf.set([]) }
}

extension FavoritesStore {
    func clearWithoutToken() { songIDShelf.set([]) }
}
#endif
