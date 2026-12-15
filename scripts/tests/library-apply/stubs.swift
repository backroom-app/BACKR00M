import Foundation

enum ActivityKind { case library }
enum ActivitySubject { case text(String), url(URL) }
enum Activity {
    nonisolated(unsafe) static var notes: [String] = []
    nonisolated(unsafe) static var subjects: [String] = []
    static func note(_ kind: ActivityKind, _ tag: String = "", _ subject: ActivitySubject, detail: String? = nil) {
        notes.append(tag)
        switch subject {
        case .text(let text): subjects.append(text)
        case .url(let url): subjects.append(url.lastPathComponent)
        }
    }
}

enum Work {
    static func onMain(_ body: @escaping @MainActor @Sendable () -> Void) {
        Task { @MainActor in body() }
    }
    final class Lane: @unchecked Sendable {
        private var pending: [@Sendable () -> Void] = []
        func write(_ body: @escaping @Sendable () -> Void) { pending.append(body) }
        func flush() async {
            let queued = pending
            pending = []
            queued.forEach { $0() }
        }
    }
    static let io = Lane()
    static func background<T: Sendable>(_ body: @escaping @Sendable () async -> T) async -> T { await body() }
}

extension DatabaseStore {
    struct TagOverride: Equatable, Sendable {
        var title: String?
        var albumTitle: String?
        var albumArtistName: String?
    }
    nonisolated(unsafe) static var log: [String] = []
    static func overrideKey(for item: MediaItem) -> String { "key." + item.id }
    static func writeTagOverridesFile(_ updates: [String: TagOverride?]) {
        log.append("tags " + updates.keys.sorted().map { "\($0)=\(updates[$0]!.map { $0.title ?? "-" } ?? "nil")" }.joined(separator: ","))
    }
    static func applyOverridesToEntriesAndPersist() { log.append("persist") }
    static func mergeAlbums(_ albums: [LocalAlbum], intoTitle: String, albumArtist: String?) {
        log.append("merge \(albums.map(\.id)) \(intoTitle) \(albumArtist ?? "nil")")
    }
    static func unmergeAlbums(recordID: String) { log.append("unmerge \(recordID)") }
    static func addToLibrary(_ items: [MediaItem]) { log.append("add rows \(items.map(\.id))") }
    static func deleteFromDatabase(itemIDs: Set<String>) { log.append("delete rows \(itemIDs.sorted())") }
    static func missingTracks() -> [MediaItem] { [] }
    static func tagOverride(for item: MediaItem) -> TagOverride? { nil }
    static func applyingFields(_ ov: TagOverride, to item: MediaItem) -> MediaItem {
        var out = item
        if let title = ov.title { out.title = title }
        if let album = ov.albumTitle { out.albumTitle = album }
        if let artist = ov.albumArtistName { out.albumArtistName = artist }
        return out
    }
    static func applyingCustomArtwork(_ ov: TagOverride, to item: MediaItem) -> MediaItem { item }
    static func mergeFields(title: String, artist: String?) -> TagOverride? {
        title.isEmpty ? nil : TagOverride(albumTitle: title, albumArtistName: artist)
    }
}

enum MediaLibrary {
    static func group(intoAlbums tracks: [MediaItem]) -> [LocalAlbum] {
        let grouped = Dictionary(grouping: tracks) { ($0.albumTitle ?? "").lowercased() }
        return grouped.keys.sorted().map { key in
            let songs = grouped[key, default: []].sorted { ($0.trackNumber ?? 0, $0.id) < ($1.trackNumber ?? 0, $1.id) }
            return LocalAlbum(id: "album.\(key)", title: songs[0].albumTitle ?? "", artistName: songs[0].artistName,
                              artworkURL: songs.compactMap(\.artworkURL).first, tracks: songs)
        }
    }
}

extension DatabaseStore {
    struct MergeRecord: Equatable, Sendable, Identifiable {
        var id: String
    }
    nonisolated(unsafe) static var fileTagsTable: [String: FileTags] = [:]
    nonisolated(unsafe) static var mergeTable: [MergeRecord] = []
    nonisolated(unsafe) static var unmergeTable: [String: [String: TagOverride?]] = [:]
    static func fileTags(of item: MediaItem) -> FileTags? { fileTagsTable[item.id] }
    static func loadMergeRecords() -> [MergeRecord] { mergeTable }
    static func unmergeEdits(recordID: String) -> [String: TagOverride?] { unmergeTable[recordID] ?? [:] }
}

@MainActor
final class LibraryReloads {
    var count = 0
    func refreshAfterTagEdit() async { count += 1 }
    var scans: [Bool] = []
    func refresh(forceScan: Bool) async { scans.append(forceScan) }
}

extension MediaLibrary {
    @MainActor static let shared = LibraryReloads()
}

extension LibraryFiles {
    static let disk = unused.rescanning { await MediaLibrary.shared.refresh(forceScan: true) }
    static let unused = LibraryFiles(isLoaded: { false }, isScanning: { false }, loaded: {}, rescan: {}, sameRecordings: { nil }, soundVerdicts: { 0 }, dropFileRows: {}, discCover: { _, _, _ in }, downloadRows: { _, _, _ in },
                                     duplicatePairs: { LibraryDuplicatePairs(versions: [], unchecked: []) },
                                     archive: { _ in LibraryArchive(moved: [], emptiedFolders: []) },
                                     replaceAudio: { _, _ in }, catalogCover: { _, _ in },
                                     archived: { [] }, archivedInfo: { _ in nil }, restoreArchived: { _ in }, deleteArchived: { _ in },
                                     emptyArchive: {}, removeEmptiedFolder: { _ in }, importItem: { _ in 0 }, search: { _ in [] },
                                     versions: { [$0] }, related: { _ in ([], []) }, checkSounds: { _ in false }, savedID: { _ in nil })
}

extension LibraryFiles {
    func rescanning(_ rescan: @escaping @MainActor @Sendable () async -> Void) -> LibraryFiles {
        LibraryFiles(isLoaded: isLoaded, isScanning: isScanning, loaded: loaded, rescan: rescan, sameRecordings: sameRecordings, soundVerdicts: soundVerdicts, dropFileRows: dropFileRows, discCover: discCover, downloadRows: downloadRows, duplicatePairs: duplicatePairs,
                     archive: archive, replaceAudio: replaceAudio, catalogCover: catalogCover,
                     archived: archived, archivedInfo: archivedInfo, restoreArchived: restoreArchived, deleteArchived: deleteArchived,
                     emptyArchive: emptyArchive, removeEmptiedFolder: removeEmptiedFolder, importItem: importItem, search: search,
                     versions: versions, related: related, checkSounds: checkSounds, savedID: savedID)
    }
}

enum Covers {
    static func albumKey(for item: MediaItem) -> String? {
        guard let album = item.albumTitle else { return nil }
        return album.lowercased() + "\0" + (item.albumArtistName ?? item.artistName).lowercased()
    }
}
