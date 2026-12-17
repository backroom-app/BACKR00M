import Foundation

enum LibraryChange: Sendable {
    case albums([LocalAlbum])
    case tags([String: DatabaseStore.TagOverride?])
    case downloadTagged(file: URL, tags: DatabaseStore.TagOverride)
    case merge(albumIDs: [String], title: String, artist: String?)
    case unmerge(recordID: String)
    case playlistItemRemoved(itemID: String, playlistID: UUID)
    case playlistRenamed(id: UUID, name: String)
    case playlistReordered(id: UUID, itemIDs: [String])
    case playlistDeleted(id: UUID)
    case playlistCreated(id: UUID, name: String)
    case playlistItemsAdded([MediaItem], playlistID: UUID)
    case playlistItemsMoved(itemIDs: [String], from: UUID, to: UUID)
    case catalogCover(file: URL, where: @MainActor @Sendable (MediaItem) -> Bool)
    case cover(albumID: String, URL?)
    case favorite(MediaItem, Bool)
    case favoriteToggled(MediaItem)
    case streamDownloaded(streamIDs: [String], as: MediaItem)
    case mirrored(LibraryMirror)
    case remember([MediaItem])
    case addedToLibrary([MediaItem])
    case downloads([String: DownloadJobSnapshot])
    case downloadLine(String?)
    case albumDeleted(songIDs: Set<String>)
    case forgetSongs(Set<String>)
    case queue([MediaItem], position: Int)
    case refreshed
    case downloadBatchFinished
    case albumIndexChanged
    case archiveRestored([URL])
    case archiveDeleted([URL])
    case archiveEmptied
}
