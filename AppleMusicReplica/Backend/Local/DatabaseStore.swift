import Foundation

/// Owns the metadata database file (`Library Database.json`), its decoded
/// in-memory mirror, and the public maintenance entry points (Settings'
/// missing-track list, row deletion, regeneration).
///
/// METADATA DATABASE: every launch reads `Library Database.json` first so the
/// UI shows the last known library instantly, then the scanner (LibraryScanner)
/// only re-parses files that are NEW or whose modification timestamp CHANGED
/// since the database — untouched files reuse their cached metadata without a
/// single AVFoundation read. The database is plain JSON in Documents so the
/// user can inspect and repair it. Decoded once per process into an in-memory
/// mirror (see `decodedRows`), reused by every launch path.
enum DatabaseStore {
    /// The app's data-folder root — what Files shows as the app's folder
    /// (On My iPhone → Music). The database, artwork registry/choices, module
    /// records and playlist/scrobble files all live here.
    static var folder: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    /// The user-visible metadata database (also holds the search index input).
    static var databaseURL: URL {
        folder.appendingPathComponent("Library Database.json")
    }

    /// One persisted row: the parsed metadata plus the file's modification
    /// time, so unchanged files skip re-parsing.
    struct StoredEntry: Codable {
        let modified: TimeInterval
        let item: MediaItem
        /// Parser version that produced this row. Bump `databaseVersion`
        /// whenever tag reading changes so rows written by an older parser
        /// (or `nil` from before the field existed) are re-parsed even
        /// though their files' modification times haven't moved — otherwise
        /// a tag-parsing fix would never reach an existing library.
        let version: Int?
    }

    /// Bump when the tag parser or grouping logic changes (see StoredEntry.version).
    static let databaseVersion = 2

    // MARK: - Instant cached read (no parsing)

    /// Decoded database rows, kept in memory once read. Every launch path
    /// (Library snapshot, scan diff, search index, artwork reconciliation)
    /// asks for the DB — without this each one re-decodes the multi-hundred-
    /// KB JSON from disk on the main actor. Invalidated on persist() so the
    /// mirror never goes stale. Matches the surrounding design: the DB files
    /// themselves are read/written without locks, so a benign-stale mirror
    /// is no less safe than the status quo (worst case one extra scan pass).
    private static nonisolated(unsafe) var decodedRows: [StoredEntry]?

    /// Synchronously returns every track currently in the database — used at
    /// launch so the library shows up before the background scan finishes.
    static func cachedTracks() -> [MediaItem] {
        loadEntries().values.map(\.item)
    }

    /// Decoded rows keyed by raw file path (matches the folder enumerator),
    /// not the prefixed item id. Internal: the scanner (diff) and the artwork
    /// store (reconcile, choices model) read rows through here.
    static func loadEntries() -> [String: StoredEntry] {
        if decodedRows == nil {
            guard let data = try? Data(contentsOf: databaseURL),
                  let entries = try? JSONDecoder().decode([StoredEntry].self, from: data) else {
                decodedRows = []
                return [:]
            }
            decodedRows = entries
        }
        return Dictionary(uniqueKeysWithValues: decodedRows!.compactMap { entry in
            if case .localFile(let url) = entry.item.source {
                return (url.path, entry)
            }
            return nil
        })
    }

    @discardableResult
    static func persist(entries: [String: StoredEntry]) -> Bool {
        let sorted = entries.values.sorted { $0.item.id < $1.item.id }
        guard let data = try? JSONEncoder().encode(sorted) else { return false }
        do {
            try data.write(to: databaseURL, options: .atomic)
            decodedRows = sorted
            return true
        } catch {
            return false
        }
    }

    // MARK: - Database maintenance (Settings)

    private static func filePath(of item: MediaItem) -> String? {
        if case .localFile(let url) = item.source { return url.path }
        return nil
    }

    /// Cached entries whose audio file no longer exists on disk.
    static func missingTracks() -> [MediaItem] {
        cachedTracks().filter { item in
            guard let path = filePath(of: item) else { return true }
            return !FileManager.default.fileExists(atPath: path)
        }
    }

    /// Remove specific cached entries (by MediaItem id) from the database.
    static func deleteFromDatabase(itemIDs: Set<String>) {
        guard !itemIDs.isEmpty else { return }
        var entries = loadEntries()
        entries = entries.filter { _, entry in !itemIDs.contains(entry.item.id) }
        persist(entries: entries)
    }

    /// Drop the database and extracted artwork entirely — the next forced scan
    /// re-parses every file's tags and re-extracts cover art from scratch
    /// (used by Settings → Regenerate Database). Clears the in-memory mirror
    /// too, so the old rows can't linger after the files are gone.
    static func regenerateDatabase() {
        let fm = FileManager.default
        try? fm.removeItem(at: databaseURL)
        decodedRows = nil
        ArtworkStore.wipeExtractedFiles()
    }
}
