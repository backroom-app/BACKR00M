import Foundation

struct LibraryEditOffer: Equatable {
    let id = UUID()
    let kind: LibraryEditUndo.Kind
    let revert: [String: DatabaseStore.TagOverride?]
    let mergesBefore: Set<String>?
}

struct LibraryFiles: Sendable {
    let isLoaded: @MainActor @Sendable () -> Bool
    let isScanning: @MainActor @Sendable () -> Bool
    let loaded: @MainActor @Sendable () async -> Void
    let rescan: @MainActor @Sendable () async -> Void
    let sameRecordings: @MainActor @Sendable () -> SameRecordings?
    let soundVerdicts: @MainActor @Sendable () -> Int
    let dropFileRows: @MainActor @Sendable () -> Void
    let discCover: @Sendable (String, Int, String?) async -> Void
    let downloadRows: @MainActor @Sendable ([OfflineDownloadManager.DownloadBatchWrites.PendingRepair], Set<String>, Bool) -> Void
    let duplicatePairs: @MainActor @Sendable () async -> LibraryDuplicatePairs
    let archive: @MainActor @Sendable ([MediaItem]) -> LibraryArchive
    let replaceAudio: @MainActor @Sendable (URL, URL) throws -> Void
    let catalogCover: @MainActor @Sendable (URL, @MainActor @Sendable (MediaItem) -> Bool) -> Void
    let archived: @Sendable () async -> [ArchivedSong]
    let archivedInfo: @Sendable (URL) async -> MediaItem?
    let restoreArchived: @MainActor @Sendable ([URL]) -> Void
    let deleteArchived: @MainActor @Sendable ([URL]) -> Void
    let emptyArchive: @MainActor @Sendable () -> Void
    let removeEmptiedFolder: @MainActor @Sendable (EmptiedFolder) -> Void
    let importItem: @Sendable (URL) async throws -> Int
    let search: @MainActor @Sendable (String) -> [LibraryHit<LocalAlbum>]
    let versions: @MainActor @Sendable (LocalAlbum) -> [LocalAlbum]
    let related: @MainActor @Sendable (LocalAlbum) -> (sameArtist: [LocalAlbum], sameTitle: [LocalAlbum])
    let checkSounds: @MainActor @Sendable ([MediaItem]) async -> Bool
    let savedID: @MainActor @Sendable (MediaItem) -> String?
}

struct LibraryDuplicatePairs {
    let versions: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]
    let unchecked: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]
}
