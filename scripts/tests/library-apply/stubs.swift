import Foundation

struct UserPlaylist: Equatable, Sendable {
    let id: UUID
    var name: String
    var items: [MediaItem]
}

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

enum AlbumOrder {
    static func titleBefore(_ l: String, _ r: String) -> Bool { l.localizedStandardCompare(r) == .orderedAscending }
}

enum Work {
    final class Lane: Sendable {
        func write(_ body: @escaping @Sendable () -> Void) { body() }
        func flush() async {}
    }
    static let io = Lane()
}

enum OfflineDownloadManager {
    struct JobProgress: Equatable, Sendable { var progress: Double }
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

@MainActor
final class PlaylistStore {
    static let shared = PlaylistStore()
    var log: [String] = []
    var historyAnswer = true
    func remove(_: LibraryWrite, itemID: String, from id: UUID) { log.append("remove \(itemID) from \(id)") }
    func rename(_: LibraryWrite, id: UUID, name: String) { log.append("rename \(id) \(name)") }
    func reorder(_: LibraryWrite, id: UUID, orderedItemIDs: [String]) { log.append("reorder \(id) \(orderedItemIDs)") }
    func delete(_: LibraryWrite, id: UUID) { log.append("delete \(id)") }
    func applyHistory(_: LibraryWrite, _ targets: [(UUID, PlaylistState?)], kind: LibraryOperation.Kind,
                      undoes: UUID? = nil, restoredFrom: UUID? = nil, label: String? = nil) async -> Bool {
        let shown = targets.map { "\($0.0)=\($0.1.map { "\($0.name)\($0.items)" } ?? "nil")" }
        log.append("history \(kind) \(shown) undoes \(undoes?.uuidString ?? "-") from \(restoredFrom?.uuidString ?? "-") label \(label ?? "-")")
        return historyAnswer
    }
    func move(_: LibraryWrite, itemIDs: [String], from source: UUID, to target: UUID) { log.append("move \(itemIDs) from \(source) to \(target)") }
    func add(_: LibraryWrite, _ items: [MediaItem], to id: UUID) { log.append("add \(items.map(\.id)) to \(id)") }
    func create(_: LibraryWrite, id: UUID, name: String) { log.append("create \(id) \(name)") }
    func replaceArtwork(_: LibraryWrite, file: URL, where match: (MediaItem) -> Bool) {
        let probes = ["keep", "other"].map {
            MediaItem(id: $0, title: $0, artistName: "A", albumTitle: "B", albumArtistName: nil, duration: nil,
                      artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: $0), trackNumber: 1)
        }
        log.append("artwork \(file.lastPathComponent) \(probes.filter(match).map(\.id))")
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
