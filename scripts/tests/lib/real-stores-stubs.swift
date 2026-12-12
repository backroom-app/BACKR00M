import Foundation

enum OfflineDownloadManager {
    struct JobProgress: Equatable, Sendable { var progress: Double }
    enum Place { case favorites }
    static let shared = Downloads()
    final class Downloads: Sendable {
        func download(_ item: MediaItem, to place: Place) async {}
    }
}

final class SavedFile<Value>: @unchecked Sendable {
    let name: String
    private var memory: Value?

    init(_ name: String, format: SavedFileFormat<Value>) { self.name = name }

    var value: Value? { memory }
    func save(_ value: Value) { memory = value }
    func remove() { memory = nil }
}

enum SavedMoveLog {
    static func log(_ old: String, _ file: String, ok: Bool) {}
}

@MainActor
final class HistoryStore {
    static let shared = HistoryStore()
    func baseline(_ playlists: [UserPlaylist]) {}
    func record(_ kind: LibraryOperation.Kind, _ edits: [(UUID, UserPlaylist?, UserPlaylist?)],
                undoes: UUID?, restoredFrom: UUID?, label: String?) {}
    func items(_ ids: [String]) async -> [String: MediaItem] { [:] }
}

enum AlbumFactsStore {
    static func resolved(_ items: [MediaItem]) -> [MediaItem] { items }
}

@MainActor
enum LibraryMirrors {
    static func watch(_ store: FavoritesStore) {}
    static func watch(_ store: PlaylistStore) {}
}

extension DatabaseStore {
    static let folder = URL(fileURLWithPath: "/nonexistent")
    static func rebasedToDocuments(_ item: MediaItem, documents: String) -> MediaItem { item }
}

final class FileDefaults: Sendable {
    static let shared = FileDefaults()
    func stringArray(forKey key: String) -> [String]? { nil }
    func data(forKey key: String) -> Data? { nil }
    func removeObject(forKey key: String) {}
}
