import Foundation

enum AlbumDownloads {
    nonisolated(unsafe) static var uncancelled: [[String]] = []
    nonisolated static func addedToLibrary(ids: Set<String>) { uncancelled.append(ids.sorted()) }
    nonisolated(unsafe) static var cancelled: [[String]] = []
    nonisolated static func removedFromLibrary(ids: Set<String>) { cancelled.append(ids.sorted()) }
    nonisolated(unsafe) static var forgotten: [(ids: [String], moved: [String])] = []
    static func forget(ids: [String], moved: [URL]) { forgotten.append((ids, moved.map(\.lastPathComponent))) }
}

@MainActor
final class EmptiedFolderPrompt {
    static let shared = EmptiedFolderPrompt()
    var offered: [String] = []
    func offer(_ folders: [EmptiedFolder]) { offered += folders.map(\.name) }
}

enum Covers {
    static func albumKey(for item: MediaItem) -> String? {
        item.albumTitle.map { $0.lowercased() + "\0" + (item.albumArtistName ?? item.artistName).lowercased() }
    }
}

enum OfflineDownloadManager {
    struct JobProgress: Equatable, Sendable { var progress: Double }
}

@MainActor
final class PlaylistStore {
    init(_: borrowing LibraryWrite) {}
    var log: [String] = []
    var historyAnswer = true
    func remove(_: borrowing LibraryWrite, itemID: String, from id: UUID) { log.append("remove \(itemID) from \(id)") }
    func rename(_: borrowing LibraryWrite, id: UUID, name: String) { log.append("rename \(id) \(name)") }
    func reorder(_: borrowing LibraryWrite, id: UUID, orderedItemIDs: [String]) { log.append("reorder \(id) \(orderedItemIDs)") }
    func delete(_: borrowing LibraryWrite, id: UUID) { log.append("delete \(id)") }
    func applyHistory(_: borrowing LibraryWrite, _ targets: [(UUID, PlaylistState?)], kind: LibraryOperation.Kind,
                      undoes: UUID? = nil, restoredFrom: UUID? = nil, label: String? = nil) async -> Bool {
        let shown = targets.map { "\($0.0)=\($0.1.map { "\($0.name)\($0.items)" } ?? "nil")" }
        log.append("history \(kind) \(shown) undoes \(undoes?.uuidString ?? "-") from \(restoredFrom?.uuidString ?? "-") label \(label ?? "-")")
        return historyAnswer
    }
    func move(_: borrowing LibraryWrite, itemIDs: [String], from source: UUID, to target: UUID) { log.append("move \(itemIDs) from \(source) to \(target)") }
    func add(_: borrowing LibraryWrite, _ items: [MediaItem], to id: UUID) { log.append("add \(items.map(\.id)) to \(id)") }
    func create(_: borrowing LibraryWrite, id: UUID, name: String) { log.append("create \(id) \(name)") }
    func replaceArtwork(_: borrowing LibraryWrite, file: URL, where match: (MediaItem) -> Bool) {
        let probes = ["keep", "other"].map {
            MediaItem(id: $0, title: $0, artistName: "A", albumTitle: "B", albumArtistName: nil, duration: nil,
                      artworkURL: nil, source: .moduleTrack(moduleID: "m", trackID: $0), trackNumber: 1)
        }
        log.append("artwork \(file.lastPathComponent) \(probes.filter(match).map(\.id))")
    }
}
