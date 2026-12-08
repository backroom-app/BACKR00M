import Foundation

struct MediaItem: Sendable {
    enum Source: Sendable { case localFile(fileURL: URL) }
    let id: String
    let title: String
    let artistName: String
    let albumTitle: String
    let albumArtistName: String?
    let duration: TimeInterval?
    let artworkURL: URL?
    let source: Source
    var localFileURL: URL? { if case let .localFile(url) = source { return url }; return nil }
}

struct LocalAlbum { let tracks: [MediaItem] }

@MainActor
final class MediaLibrary {
    static let shared = MediaLibrary()
    var albums: [LocalAlbum] = []
    var scanned = false
    var indexCurrent = false
    var holdsScan = false
    var held: [CheckedContinuation<Void, Never>] = []

    func ready() async {}

    func refresh(forceScan: Bool = false) async {
        if holdsScan { await withCheckedContinuation { held.append($0) } }
        scanned = true
    }

    func indexed() async { indexCurrent = true }

    private var usable: Bool { scanned && indexCurrent }

    func duplicateVersionPairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)] { [] }
    func uncheckedDuplicatePairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)] { [] }
    func duplicateRecordings() -> [[String]] { usable ? [albums.flatMap(\.tracks).map(\.id)] : [] }
}

enum SameRecording {
    static func check(_ a: String, _ aURL: URL, _ b: String, _ bURL: URL) async -> Bool { true }
}

enum DatabaseStore {
    nonisolated(unsafe) static var folder = URL(fileURLWithPath: "/")
}

enum TouchLog {
    static func log(_ line: String) {}
}

enum Work {
    static func background<T: Sendable>(_ priority: TaskPriority, _ body: @Sendable @escaping () async -> T) async -> T {
        await body()
    }
}

enum AudioFileFormat {
    struct Format { let isLossless: Bool; let codec: String }
    static func read(_ url: URL) async -> Format? { Format(isLossless: url.pathExtension == "flac", codec: url.pathExtension.uppercased()) }
}

final class FileDefaults: @unchecked Sendable {
    static let shared = FileDefaults()
    private var values: [String: String] = [:]
    func string(forKey key: String) -> String? { values[key] }
    func set(_ value: String, forKey key: String) { values[key] = value }
    private var lists: [String: [String]] = [:]
    func stringArray(forKey key: String) -> [String]? { lists[key] }
    func set(_ value: [String], forKey key: String) { lists[key] = value }
}

@MainActor
enum LibraryScanner {
    static var archivedIDs: [String] = []
    static func archiveAlbum(tracks: [MediaItem]) -> (moved: [MediaItem], emptiedFolders: [URL]) {
        archivedIDs += tracks.map(\.id)
        return (tracks, [])
    }
}

@MainActor
final class EmptiedFolderPrompt {
    static let shared = EmptiedFolderPrompt()
    func offer(_ folders: [URL]) {}
}

@MainActor
enum SongCopies {
    static func recordings() -> [[String]] { MediaLibrary.shared.duplicateRecordings() }
}
