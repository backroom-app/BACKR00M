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
final class LibraryState {
    static let shared = LibraryState()
    var albums: [LocalAlbum] = []
    var scanned = false
    var indexCurrent = false
    var holdsScan = false
    var held: [CheckedContinuation<Void, Never>] = []

    func duplicatePairs() async -> LibraryDuplicatePairs {
        if holdsScan { await withCheckedContinuation { held.append($0) } }
        scanned = true
        indexCurrent = true
        return LibraryDuplicatePairs(versions: [], unchecked: [])
    }

    func song(_ id: String) -> MediaItem? { albums.flatMap(\.tracks).first { $0.id == id } }

    func sameRecordings() -> [[String]] { scanned && indexCurrent ? [albums.flatMap(\.tracks).map(\.id)] : [] }

    func archive(_ songs: [MediaItem]) -> LibraryArchive {
        LibraryScanner.archivedIDs += songs.map(\.id)
        return LibraryArchive(moved: songs, emptiedFolders: [])
    }
}

struct LibraryDuplicatePairs {
    let versions: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]
    let unchecked: [(VersionDuplicates.Entry, VersionDuplicates.Entry)]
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
}

@MainActor
final class EmptiedFolderPrompt {
    static let shared = EmptiedFolderPrompt()
    func offer(_ folders: [EmptiedFolder]) {}
}

@MainActor
enum SongCopies {
    static func recordings() -> [[String]] { LibraryState.shared.sameRecordings() }
}
