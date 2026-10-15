import ArtistGridKit
import Combine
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

    /// Non-destructive tag overrides JSON (`Documents/Tag Overrides.json`),
    /// keyed by file path or item ID. Survives rescans and database regeneration.
    static var tagOverridesURL: URL {
        folder.appendingPathComponent("Tag Overrides.json")
    }

    struct TagOverride: Codable, Equatable, Sendable {
        var title: String?
        var artistName: String?
        var albumTitle: String?
        var albumArtistName: String?
        var discNumber: Int?
        var trackNumber: Int?
        var genre: String?
        var year: Int?
        var customArtworkPath: String?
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
    /// 3: MediaItem gained `genre`/`year`, so every row must be re-parsed or
    /// existing libraries would keep the pre-genre subtitle forever.
    /// 4: MediaItem gained `dateAdded`, feeding the Recently Added rail.
    static let databaseVersion = 4

    // MARK: - Tag Overrides

    private static nonisolated(unsafe) var cachedOverrides: [String: TagOverride]?
    private static let overridesLock = NSLock()

    static func loadTagOverrides() -> [String: TagOverride] {
        overridesLock.lock()
        defer { overridesLock.unlock() }
        if let cachedOverrides { return cachedOverrides }
        guard let data = try? Data(contentsOf: tagOverridesURL),
              let map = try? JSONDecoder().decode([String: TagOverride].self, from: data) else {
            cachedOverrides = [:]
            return [:]
        }
        cachedOverrides = map
        return map
    }

    static func overrideKey(for item: MediaItem) -> String {
        if case .localFile(let url) = item.source {
            return url.path
        }
        return item.id
    }

    static func tagOverride(for item: MediaItem) -> TagOverride? {
        loadTagOverrides()[overrideKey(for: item)]
    }

    static func setTagOverride(_ override: TagOverride?, for item: MediaItem) {
        setTagOverrides([overrideKey(for: item): override])
    }

    static func setTagOverrides(_ updates: [String: TagOverride?]) {
        var map = loadTagOverrides()
        for (key, value) in updates {
            if let value {
                map[key] = value
            } else {
                map.removeValue(forKey: key)
            }
        }
        overridesLock.lock()
        cachedOverrides = map
        if let data = try? JSONEncoder().encode(map) {
            try? data.write(to: tagOverridesURL, options: .atomic)
        }
        overridesLock.unlock()

        // Apply immediately to the in-memory database rows and persist.
        var entries = loadEntries()
        for (pathKey, entry) in entries {
            let updated = applyingOverride(to: entry.item, overrides: map)
            if updated != entry.item {
                entries[pathKey] = StoredEntry(modified: entry.modified,
                                               item: updated,
                                               version: entry.version)
            }
        }
        persist(entries: entries)
    }

    /// Merges two or more local albums into `targetAlbumTitle` (and optional `targetAlbumArtist`).
    static func mergeAlbums(_ sourceAlbums: [LocalAlbum],
                            intoTitle targetAlbumTitle: String,
                            albumArtist targetAlbumArtist: String?) {
        let cleanTitle = targetAlbumTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else { return }
        let cleanArtist = targetAlbumArtist?.trimmingCharacters(in: .whitespacesAndNewlines)
        let current = loadTagOverrides()
        var updates: [String: TagOverride?] = [:]
        for album in sourceAlbums {
            for track in album.tracks {
                let key = overrideKey(for: track)
                var ov = current[key] ?? TagOverride()
                ov.albumTitle = cleanTitle
                if let cleanArtist, !cleanArtist.isEmpty {
                    ov.albumArtistName = cleanArtist
                }
                updates[key] = ov
            }
        }
        setTagOverrides(updates)
    }

    static func applyingOverride(to item: MediaItem,
                                 overrides: [String: TagOverride]? = nil) -> MediaItem {
        let map = overrides ?? loadTagOverrides()
        let key = overrideKey(for: item)
        var ov = map[key]
        // Fallback: exact path missed (normalization split, move, re-import).
        // Match by filename — downloads use unique sanitized stems per album
        // folder, so a filename hit is the same song even when the parent
        // path string differs (/var vs /private/var, restored Archive copy).
        if ov == nil, case .localFile(let url) = item.source {
            let name = url.lastPathComponent
            if !name.isEmpty {
                var hits: [TagOverride] = []
                hits.reserveCapacity(1)
                for (k, v) in map where URL(fileURLWithPath: k).lastPathComponent == name {
                    hits.append(v)
                    if hits.count > 1 { break }
                }
                if hits.count == 1 { ov = hits[0] }
            }
        }
        guard let ov else { return item }
        var customArtURL = item.artworkURL
        if let artPath = ov.customArtworkPath, !artPath.isEmpty {
            let url = URL(fileURLWithPath: artPath)
            if FileManager.default.fileExists(atPath: url.path) {
                customArtURL = url
            }
        }
        return MediaItem(
            id: item.id,
            title: (ov.title?.isEmpty == false) ? ov.title! : item.title,
            artistName: (ov.artistName?.isEmpty == false) ? ov.artistName! : item.artistName,
            albumTitle: (ov.albumTitle?.isEmpty == false) ? ov.albumTitle : item.albumTitle,
            albumArtistName: (ov.albumArtistName?.isEmpty == false) ? ov.albumArtistName : item.albumArtistName,
            duration: item.duration,
            artworkURL: customArtURL,
            source: item.source,
            discNumber: ov.discNumber ?? item.discNumber,
            trackNumber: ov.trackNumber ?? item.trackNumber,
            genre: (ov.genre?.isEmpty == false) ? ov.genre : item.genre,
            year: ov.year ?? item.year,
            dateAdded: item.dateAdded,
            isExplicit: item.isExplicit
        )
    }

    // MARK: - Instant cached read (no parsing)

    /// Decoded database rows, kept in memory once read. Every launch path
    /// (Library snapshot, scan diff, search index, artwork reconciliation)
    /// asks for the DB — without this each one re-decodes the multi-hundred-
    /// KB JSON from disk on the main actor. Invalidated on persist() so the
    /// mirror never goes stale.
    ///
    /// The mirror is touched from TWO executors — the main actor (cachedTracks,
    /// missingTracks, deleteFromDatabase, artworkChoicesModel) and the
    /// background cooperative pool (LibraryScanner.scanIncremental's
    /// loadEntries/persist) — so every access is guarded by `mirrorLock`.
    /// This is a real data race otherwise (torn read / EXC_BAD_ACCESS), not a
    /// staleness question: a first scan of a large folder runs for seconds
    /// while the user can open Settings and hit the mirror on main.
    private static nonisolated(unsafe) var decodedRows: [StoredEntry]?
    /// The same rows keyed by raw file path — the shape `loadEntries()`
    /// returns. Rebuilt lazily from `decodedRows` and cached, so the many
    /// callers per launch (scan diff, artwork reconcile, settings model,
    /// search index) don't re-key the whole library every time.
    private static nonisolated(unsafe) var decodedByPath: [String: StoredEntry]?
    private static let mirrorLock = NSLock()

    /// Synchronously returns every track currently in the database — used at
    /// launch so the library shows up before the background scan finishes.
    static func cachedTracks() -> [MediaItem] {
        loadEntries().values.map(\.item)
    }

    /// Decoded rows keyed by raw file path (matches the folder enumerator),
    /// not the prefixed item id. Catalog rows saved via `addToLibrary` are
    /// NOT file-backed — they key by their item id (which can never collide
    /// with an absolute path). Internal: the scanner (diff) and the artwork
    /// store (reconcile, choices model) read rows through here.
    static func loadEntries() -> [String: StoredEntry] {
        mirrorLock.lock()
        defer { mirrorLock.unlock() }
        if let decodedByPath { return decodedByPath }
        if decodedRows == nil {
            guard let data = try? Data(contentsOf: databaseURL),
                  let entries = try? JSONDecoder().decode([StoredEntry].self, from: data) else {
                decodedRows = []
                decodedByPath = [:]
                return [:]
            }
            decodedRows = entries
        }
        let overrides = loadTagOverrides()
        var keyed: [String: StoredEntry] = [:]
        for entry in decodedRows! {
            let itemWithOverride = applyingOverride(to: entry.item, overrides: overrides)
            let updatedEntry = StoredEntry(modified: entry.modified,
                                           item: itemWithOverride,
                                           version: entry.version)
            switch itemWithOverride.source {
            case .localFile(let url):
                keyed[url.path] = updatedEntry
            default:
                // FIX(add-to-library): catalog rows ride under their item id so
                // they survive the scanner's path-based diff (planScan only
                // prunes keys that look like file paths).
                keyed[itemWithOverride.id] = updatedEntry
            }
        }
        decodedByPath = keyed
        return keyed
    }

    /// "Add to Library" from search results: persist catalog rows so they
    /// appear in the Library alongside local files. Idempotent per item id;
    /// nothing is downloaded — streaming sources keep resolving online.
    static func addToLibrary(_ items: [MediaItem]) {
        _ = loadEntries()
        mirrorLock.lock()
        defer { mirrorLock.unlock() }
        var rows = decodedRows ?? []
        var changed = false
        for item in items where !rows.contains(where: { $0.item.id == item.id }) {
            rows.append(StoredEntry(modified: 0, item: item, version: DatabaseStore.databaseVersion))
            changed = true
        }
        guard changed, let data = try? JSONEncoder().encode(rows) else { return }
        do {
            try data.write(to: databaseURL, options: .atomic)
            decodedRows = rows
            decodedByPath = nil // re-derive with the new rows on next read
        } catch {
            // Disk write failed — the in-memory mirror stays authoritative
            // for this launch; the save retries on the next add.
        }
    }

    @discardableResult
    static func persist(entries: [String: StoredEntry]) -> Bool {
        let sorted = entries.values.sorted { $0.item.id < $1.item.id }
        guard let data = try? JSONEncoder().encode(sorted) else { return false }
        do {
            try data.write(to: databaseURL, options: .atomic)
            mirrorLock.lock()
            decodedRows = sorted
            decodedByPath = entries
            mirrorLock.unlock()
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
        mirrorLock.lock()
        decodedRows = nil
        decodedByPath = nil
        mirrorLock.unlock()
        ArtworkStore.wipeExtractedFiles()
    }
}

// MARK: - 1-Tap Offline Downloader

/// Downloads online tracks (ArtistGrid eras/rows, Search catalog songs,
/// Online Albums, Online Playlists) straight into `Documents/<Artist>/<Album>/`,
/// writes `Tag Overrides.json` so untagged leaks still group cleanly under
/// their Artist/Era/Album with remote cover art cached locally, and triggers
/// `MediaLibrary.shared.refresh(forceScan: true)`.
@MainActor
final class OfflineDownloadManager: ObservableObject {
    static let shared = OfflineDownloadManager()

    struct JobProgress: Equatable, Sendable {
        var progress: Double // 0.0 ... 1.0
        var isCompleted: Bool
        var localURL: URL?
        var error: String?
    }

    @Published private(set) var jobs: [String: JobProgress] = [:]
    @Published private(set) var activeBatchStatus: String?

    private nonisolated static let remapKey = "amr.offlineRemap.v1"

    private init() {}

    /// RemoteID (catalogTrack trackID / item.id) -> local file path. Lets streaming
    /// items resolve to their offline copy when played from library/playlist.
    /// Nonisolated (UserDefaults + FileManager only) so the playback path can
    /// call it from any actor.
    nonisolated static func recordRemap(remoteID: String, localURL: URL) {
        guard !remoteID.isEmpty else { return }
        var map = UserDefaults.standard.dictionary(forKey: remapKey) as? [String: String] ?? [:]
        map[remoteID] = localURL.path
        UserDefaults.standard.set(map, forKey: remapKey)
    }

    /// Nonisolated for the same reason as `recordRemap`.
    nonisolated static func localURL(forRemoteID remoteID: String) -> URL? {
        guard !remoteID.isEmpty else { return nil }
        let map = UserDefaults.standard.dictionary(forKey: remapKey) as? [String: String]
        guard let path = map?[remoteID], !path.isEmpty,
              FileManager.default.fileExists(atPath: path) else { return nil }
        return URL(fileURLWithPath: path)
    }

    /// Fuzzy fallback for tracks downloaded BEFORE the remote->local index
    /// existed: match a scanned local file by sanitized title + artist. The
    /// hit is recorded through `recordRemap`, so the next play takes the
    /// fast exact path. This is what makes playlist/library rows that point
    /// at catalog streams keep playing offline with Wi-Fi off.
    @MainActor
    static func localFallback(for item: MediaItem) -> URL? {
        let wantTitle = sanitizedDownloadTitle(item.title)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
        let rawArtists: [String?] = [item.artistName, item.albumArtistName]
        let wantArtists = Set(rawArtists.compactMap { $0 }.map { name in
            name.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }.filter { !$0.isEmpty })
        guard !wantTitle.isEmpty else { return nil }
        for album in MediaLibrary.shared.albums {
            for local in album.tracks {
                guard case .localFile(let url) = local.source else { continue }
                let localTitle = sanitizedDownloadTitle(local.title)
                    .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
                guard localTitle == wantTitle else { continue }
                if wantArtists.isEmpty { return url }
                let localArtists = [local.artistName, local.albumArtistName].compactMap { $0 }
                    .map { $0.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
                        .trimmingCharacters(in: .whitespacesAndNewlines) }
                if localArtists.contains(where: { wantArtists.contains($0) }) { return url }
            }
        }
        return nil
    }

    /// Strip `[v#]` markers + emoji/pictographs from a title for *downloaded* metadata.
    /// Preview/streaming keeps the original; only the file/tags are cleaned.
    /// Pure string work — nonisolated so both actors can use it.
    nonisolated static func sanitizedDownloadTitle(_ raw: String) -> String {
        var s = raw
        // Remove [v12], (v3), v7-style version markers.
        if let rx = try? NSRegularExpression(pattern: "(?i)\\s*[\\(\\[]\\s*v\\s*\\d+\\s*[\\)\\]]", options: []) {
            s = rx.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: "")
        }
        if let rx2 = try? NSRegularExpression(pattern: "(?i)(?:^|[\\s_-])+v\\d+(?:$|[\\s_-])+", options: []) {
            s = rx2.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: " ")
        }
        // Strip emoji / pictographs / variation selectors.
        let filtered = s.unicodeScalars.filter { sc in
            if (0x1F300...0x1FAFF).contains(sc.value) { return false }
            if (0x2600...0x27BF).contains(sc.value) { return false }
            if (0x2B00...0x2BFF).contains(sc.value) { return false }
            if (0xFE00...0xFE0F).contains(sc.value) { return false }
            if sc.value == 0x200D || sc.value == 0x20E3 { return false }
            if sc.properties.isEmoji { return false }
            return true
        }
        s = String(String.UnicodeScalarView(filtered))
        // Collapse whitespace.
        if let ws = try? NSRegularExpression(pattern: "\\s{2,}", options: []) {
            s = ws.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: " ")
        }
        s = s.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-_—–·|"))
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return s.isEmpty ? raw.trimmingCharacters(in: .whitespacesAndNewlines) : s
    }

    /// Base key for version grouping: lowercased title without [v#] + emoji.
    nonisolated static func versionBaseKey(_ title: String) -> String {
        sanitizedDownloadTitle(title).lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    nonisolated static func versionNumber(_ title: String) -> Int {
        if let rx = try? NSRegularExpression(pattern: "(?i)v\\s*(\\d+)", options: []),
           let m = rx.firstMatch(in: title, options: [], range: NSRange(title.startIndex..., in: title)),
           m.numberOfRanges > 1,
           let r = Range(m.range(at: 1), in: title) {
            return Int(title[r]) ?? 0
        }
        return 0
    }

    /// When "latest version" is on, keep only the highest [v#] per base title.
    static func filterLatestVersions(_ items: [MediaItem]) -> [MediaItem] {
        // Single source of truth is the Mod Settings toggle
        // ("Download newest version only"), already on by default.
        guard ModSettings.shared.downloadLatestVersion else { return items }
        var best: [String: (item: MediaItem, ver: Int, idx: Int)] = [:]
        for (idx, it) in items.enumerated() {
            let key = versionBaseKey(it.title)
            let v = versionNumber(it.title)
            if let cur = best[key] {
                if v > cur.ver { best[key] = (it, v, idx) }
            } else {
                best[key] = (it, v, idx)
            }
        }
        return best.values.sorted { $0.idx < $1.idx }.map { $0.item }
    }

    func state(for id: String) -> JobProgress? {
        jobs[id]
    }

    /// Download a single `MediaItem` (ArtistGrid, Search catalog, or module track)
    /// into `Documents/<Artist>/<Album>/<Track>.mp3` and register its tags + cover art.
    @discardableResult
    func download(_ item: MediaItem, resolvedStreamURL: URL? = nil, refreshAfter: Bool = true) async -> URL? {
        if case .localFile(let existing) = item.source,
           FileManager.default.fileExists(atPath: existing.path) {
            jobs[item.id] = JobProgress(progress: 1.0, isCompleted: true, localURL: existing)
            return existing
        }

        jobs[item.id] = JobProgress(progress: 0.02, isCompleted: false)
        do {
            let streamURL: URL
            if let resolvedStreamURL {
                streamURL = resolvedStreamURL
            } else {
                streamURL = try await MusicBackend.shared.player.resolveStreamURL(for: item)
            }

            let ext = TrackDownloader.fileExtension(for: streamURL)
            let cleanTitle = Self.sanitizedDownloadTitle(item.title.isEmpty ? "Track" : item.title)
            let artistFolder = Self.sanitizePathComponent(
                item.albumArtistName ?? (item.artistName.isEmpty ? "Unknown Artist" : item.artistName)
            )
            let albumFolder = Self.sanitizePathComponent(
                (item.albumTitle?.isEmpty == false) ? item.albumTitle! : "Singles"
            )
            let fileStem = Self.sanitizePathComponent(cleanTitle)
            let prefix: String
            if let n = item.trackNumber, n > 0 {
                prefix = String(format: "%02d - ", n)
            } else {
                prefix = ""
            }
            let destDir = DatabaseStore.folder
                .appendingPathComponent(artistFolder, isDirectory: true)
                .appendingPathComponent(albumFolder, isDirectory: true)
            let destURL = destDir.appendingPathComponent("\(prefix)\(fileStem).\(ext)")

            let itemID = item.id
            let savedURL = try await TrackDownloader.download(from: streamURL, to: destURL) { fraction in
                Task { @MainActor in
                    OfflineDownloadManager.shared.updateProgress(id: itemID, fraction: fraction)
                }
            }

            // Cache remote cover art to disk if present so offline local tracks keep their cover.
            // Retried: one transient blip used to mean a permanently coverless download.
            var localCoverPath: String?
            if let artURL = item.artworkURL {
                if artURL.isFileURL {
                    localCoverPath = artURL.path
                } else if let artData = await fetchRemoteArt(from: artURL),
                          !artData.isEmpty {
                    let albumKey = (item.albumTitle ?? albumFolder)
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                        .lowercased()
                    if let storedArt = ArtworkStore.storeSlotArtwork(data: artData,
                                                                     key: albumKey,
                                                                     disc: item.discNumber ?? 1) {
                        localCoverPath = storedArt.path
                    }
                }
            }

            // Write TagOverride keyed by the local file path so even untagged raw audio
            // files show full title, artist, album/era, track#, and cover in Library.
            let override = DatabaseStore.TagOverride(
                title: cleanTitle,
                artistName: item.artistName,
                albumTitle: item.albumTitle ?? albumFolder,
                albumArtistName: item.albumArtistName ?? item.artistName,
                discNumber: item.discNumber,
                trackNumber: item.trackNumber,
                genre: item.genre,
                year: item.year,
                customArtworkPath: localCoverPath
            )
            DatabaseStore.setTagOverrides([savedURL.path: override])

            jobs[item.id] = JobProgress(progress: 1.0, isCompleted: true, localURL: savedURL)
            // Carry already-resolved lyrics onto the local copy (JSON under
            // the new local id + sidecar .lrc) so they survive Wi-Fi-off.
            LyricsService.carryLyrics(fromItemID: item.id, toLocalAudio: savedURL)
            if case .catalogTrack(_, let trackID, _) = item.source {
                LyricsService.carryLyrics(fromItemID: trackID, toLocalAudio: savedURL)
            }
            // Remember remote->local so library/playlist playback works offline.
            Self.recordRemap(remoteID: item.id, localURL: savedURL)
            if case .catalogTrack(_, let trackID, _) = item.source {
                Self.recordRemap(remoteID: trackID, localURL: savedURL)
            }
            // Retire the stream reference the user may have saved via Add to
            // Library: the local file supersedes it, and leaving both shows
            // two same-titled albums — the dead stream one silently failing
            // offline (or on an expired link) while the download sits there.
            // The local scan re-adds the file under its own id right after.
            if item.source.isCatalogTrack || item.source.isModuleTrack {
                DatabaseStore.deleteFromDatabase(itemIDs: [item.id])
            }
            // Self-heal the row: plant this download's metadata straight
            // onto the database entry (creating it if the scan hasn't seen
            // the file — e.g. its refresh was coalesced away), so a missed
            // override lookup can never strand downloads in "Unknown
            // Album" with filename titles again. Field-for-field identical
            // to what `applyingOverride` would have produced.
            let repairedAlbum = (item.albumTitle?.isEmpty == false) ? item.albumTitle : albumFolder
            let repairedArt: URL? = {
                if let localCoverPath, !localCoverPath.isEmpty {
                    let url = URL(fileURLWithPath: localCoverPath)
                    if FileManager.default.fileExists(atPath: url.path) { return url }
                }
                return item.artworkURL
            }()
            var entries = DatabaseStore.loadEntries()
            let existing = entries[savedURL.path]?.item
            let needsRepair = existing?.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false
            if needsRepair {
                let mtime = (try? savedURL.resourceValues(forKeys: [.contentModificationDateKey]))
                    .flatMap { $0.contentModificationDate?.timeIntervalSinceReferenceDate } ?? 0
                let repaired = MediaItem(
                    id: existing?.id ?? "local.\(savedURL.path)",
                    title: cleanTitle,
                    artistName: (item.artistName.isEmpty ? (existing?.artistName ?? "") : item.artistName),
                    albumTitle: repairedAlbum,
                    albumArtistName: (item.albumArtistName?.isEmpty == false) ? item.albumArtistName
                        : ((item.artistName.isEmpty ? nil : item.artistName) ?? existing?.albumArtistName),
                    duration: existing?.duration ?? item.duration,
                    artworkURL: repairedArt ?? existing?.artworkURL,
                    source: .localFile(fileURL: savedURL),
                    discNumber: item.discNumber ?? existing?.discNumber,
                    trackNumber: item.trackNumber ?? existing?.trackNumber,
                    genre: (item.genre?.isEmpty == false) ? item.genre : existing?.genre,
                    year: item.year ?? existing?.year,
                    dateAdded: existing?.dateAdded ?? Date(),
                    isExplicit: existing?.isExplicit ?? item.isExplicit
                )
                entries[savedURL.path] = DatabaseStore.StoredEntry(modified: mtime,
                                                                    item: repaired,
                                                                    version: DatabaseStore.databaseVersion)
                DatabaseStore.persist(entries: entries)
            }
            if refreshAfter {
                await MediaLibrary.shared.refresh(forceScan: true)
            }
            return savedURL
        } catch {
            jobs[item.id] = JobProgress(progress: 0, isCompleted: false, error: error.localizedDescription)
            return nil
        }
    }

    /// Download a batch of tracks (an entire ArtistGrid Era, Online Album, or Online Playlist).
    func downloadBatch(_ items: [MediaItem],
                       resolvedURLs: [String: URL] = [:],
                       label: String) async {
        let items = Self.filterLatestVersions(items)
        guard !items.isEmpty else { return }
        var completed = 0
        var succeeded = 0
        activeBatchStatus = "Downloading \(label) (0/\(items.count))…"
        for item in items {
            let hint: URL?
            if case .catalogTrack(_, let trackID, _) = item.source {
                hint = resolvedURLs[trackID] ?? resolvedURLs[item.id]
            } else {
                hint = resolvedURLs[item.id]
            }
            // One refresh at the end of the batch (not per track): per-item
            // refreshes churn the grid N times and can be coalesced away by
            // the scan guards, stranding rows. The cell icon's spinner
            // carries per-track progress meanwhile.
            if await download(item, resolvedStreamURL: hint, refreshAfter: false) != nil { succeeded += 1 }
            completed += 1
            activeBatchStatus = "Downloading \(label) (\(completed)/\(items.count))…"
        }
        activeBatchStatus = nil
        await MediaLibrary.shared.refresh(forceScan: true)
        // Success haptic hook: ContentView fires it only when the Library
        // tab is actually visible (Now Playing over Library doesn't count).
        if succeeded > 0 {
            NotificationCenter.default.post(name: .AMRDownloadBatchCompleted,
                                            object: ["label": label, "count": succeeded])
        }
    }

    /// Remote cover fetch with retries (transient blips, not permanent art loss).
    private func fetchRemoteArt(from url: URL) async -> Data? {
        for attempt in 0..<3 {
            if attempt > 0 {
                try? await Task.sleep(nanoseconds: 400_000_000)
            }
            if let (data, _) = try? await URLSession.shared.data(from: url),
               !data.isEmpty {
                return data
            }
        }
        return nil
    }

    private func updateProgress(id: String, fraction: Double) {
        guard var current = jobs[id], !current.isCompleted else { return }
        current.progress = max(0.05, min(0.99, fraction))
        jobs[id] = current
    }

    private static func sanitizePathComponent(_ raw: String) -> String {
        let invalid = CharacterSet(charactersIn: "/\\:*?\"<>|")
        let cleaned = raw.components(separatedBy: invalid).joined(separator: "_")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return cleaned.isEmpty ? "Untitled" : String(cleaned.prefix(90))
    }
}

// MARK: - Batch-completion notification (success haptic hook)

extension Notification.Name {
    /// Posted by `OfflineDownloadManager.downloadBatch` after at least one
    /// track lands. `object` is `["label": String, "count": Int]`.
    /// ContentView observes it and fires the success haptic only when the
    /// Library tab is actually visible.
    static let AMRDownloadBatchCompleted = Notification.Name("AMRDownloadBatchCompleted")
}

