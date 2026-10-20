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
              let raw = try? JSONDecoder().decode([String: TagOverride].self, from: data) else {
            cachedOverrides = [:]
            return [:]
        }
        // Canonicalize legacy keys once at load (older builds wrote
        // `/var/...`, live paths read `/private/var/...`). First wins;
        // later writes persist the canonical form.
        var map: [String: TagOverride] = [:]
        map.reserveCapacity(raw.count)
        for (k, v) in raw {
            let ck = canonicalOverrideKey(k)
            if map[ck] == nil { map[ck] = v }
        }
        cachedOverrides = map
        return map
    }

    static func overrideKey(for item: MediaItem) -> String {
        if case .localFile(let url) = item.source {
            return canonicalOverrideKey(url.path)
        }
        return item.id
    }

    /// `/var` is a symlink to `/private/var`: the same file arrives as
    /// either string depending on who built the URL (the downloader's
    /// destination vs live folder enumeration). Uncanonicalized, NO exact
    /// key ever hits and every row falls into the filename-fallback scan —
    /// 1053 rows × 1271 keys of `URL(fileURLWithPath:)` (an `lstat` each)
    /// on the main thread at launch, i.e. the 0x8BADF00D watchdog kill.
    /// Canonicalize both sides (writes via `overrideKey`, reads via
    /// `loadTagOverrides`) so exact hits actually hit.
    static func canonicalOverrideKey(_ key: String) -> String {
        if key.hasPrefix("/private/var/") { return key }
        if key.hasPrefix("/var/") { return "/private" + key }
        return key
    }

    /// Last path component WITHOUT `URL(fileURLWithPath:)` — that
    /// initializer stats the disk (`lstat` via `isDirectory`), so using it
    /// per key per row turned the fallback scan below into millions of
    /// syscalls. Pure string work: identical result, zero I/O.
    private static func filename(ofOverrideKey key: String) -> String {
        guard let slash = key.lastIndex(of: "/") else { return key }
        return String(key[key.index(after: slash)...])
    }

    static func tagOverride(for item: MediaItem) -> TagOverride? {
        loadTagOverrides()[overrideKey(for: item)]
    }

    static func setTagOverride(_ override: TagOverride?, for item: MediaItem) {
        setTagOverrides([overrideKey(for: item): override])
    }

    static func setTagOverrides(_ updates: [String: TagOverride?]) {
        writeTagOverridesFile(updates)
        applyOverridesToEntriesAndPersist()
    }

    /// Overrides-file half of `setTagOverrides`: merge + atomic write.
    /// Durable and small, so batches still do it per track; the database
    /// re-apply + persist below is what waits for the batch flush.
    static func writeTagOverridesFile(_ updates: [String: TagOverride?]) {
        // Whole-body write lock: parallel downloads each land one override;
        // without this the read-modify-write interleaves and drops entries.
        dbWriteLock.lock()
        defer { dbWriteLock.unlock() }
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
    }

    /// Database half of `setTagOverrides`: re-apply to every row + persist.
    /// The per-track full-database rewrite that made big batches crawl —
    /// single downloads call it inline, batches defer it to one flush.
    static func applyOverridesToEntriesAndPersist() {
        dbWriteLock.lock()
        defer { dbWriteLock.unlock() }
        let map = loadTagOverrides()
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
                // String compare only (see `filename(ofOverrideKey:)`).
                for (k, v) in map where filename(ofOverrideKey: k) == name {
                    hits.append(v)
                    if hits.count > 1 { break }
                }
                if hits.count == 1 { ov = hits[0] }
            }
        }
        var customArtURL = item.artworkURL
        if let ov {
            if let artPath = ov.customArtworkPath, !artPath.isEmpty {
                let url = URL(fileURLWithPath: artPath)
                if FileManager.default.fileExists(atPath: url.path) {
                    customArtURL = url
                }
            }
        }
        // Container-proofing (see ArtworkStore.rebasedArtworkURL): rows read
        // from the DB may name a dead container; heal here so every consumer
        // of loaded rows (grid, detail, bar, lock screen) gets a live URL.
        // Runs for every row, override or not.
        customArtURL = ArtworkStore.rebasedArtworkURL(customArtURL)
        guard let ov else {
            guard customArtURL != item.artworkURL else { return item }
            return MediaItem(
                id: item.id,
                title: item.title,
                artistName: item.artistName,
                albumTitle: item.albumTitle,
                albumArtistName: item.albumArtistName,
                duration: item.duration,
                artworkURL: customArtURL,
                source: item.source,
                discNumber: item.discNumber,
                trackNumber: item.trackNumber,
                genre: item.genre,
                year: item.year,
                dateAdded: item.dateAdded,
                isExplicit: item.isExplicit,
                isrc: item.isrc
            )
        }
        return MediaItem(
            id: item.id,
            title: MediaItem.coalesce(ov.title, item.title) ?? item.title,
            artistName: MediaItem.coalesce(ov.artistName, item.artistName) ?? item.artistName,
            albumTitle: MediaItem.coalesce(ov.albumTitle, item.albumTitle),
            albumArtistName: MediaItem.coalesce(ov.albumArtistName, item.albumArtistName),
            duration: item.duration,
            artworkURL: customArtURL,
            source: item.source,
            discNumber: ov.discNumber ?? item.discNumber,
            trackNumber: ov.trackNumber ?? item.trackNumber,
            genre: MediaItem.coalesce(ov.genre, item.genre),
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

    /// Coarse write lock: every load→mutate→persist sequence (tag
    /// overrides, deletes, adds, download repair) holds it end to end, so
    /// parallel batch workers can't interleave a read-modify-write and
    /// lose rows. Always outermost — never acquired while holding
    /// mirrorLock/overridesLock — and never held across an await.
    fileprivate static let dbWriteLock = NSLock()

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
    /// Cover art IS saved to app files right away (see cacheLibraryArtwork):
    /// waiting on a network fetch for a just-added album's cover is silly,
    /// and the scan's promotion used to be the only path that wrote it down.
    static func addToLibrary(_ items: [MediaItem]) {
        dbWriteLock.lock()
        defer { dbWriteLock.unlock() }
        _ = loadEntries()
        mirrorLock.lock()
        defer { mirrorLock.unlock() }
        var rows = decodedRows ?? []
        // ID-set lookup: the old contains-scan per item was O(n²) — "add
        // all eras" on a 9k-row tracker did ~90M comparisons on tap.
        var known = Set(rows.map(\.item.id))
        var changed = false
        for item in items where known.insert(item.id).inserted {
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
        let addedIDs = items.map(\.id)
        Task.detached(priority: .utility) {
            await DatabaseStore.cacheLibraryArtwork(ids: addedIDs)
        }
    }

    /// Fetch + file the covers of freshly added library rows, then re-point
    /// the rows at the slot files and republish so the art is instant (and
    /// offline) instead of refetching on every cold start. Distinct remote
    /// URLs only; rows already carrying file URLs are skipped. Failures keep
    /// the remote URL — the scan's promotion pass stays the backstop.
    /// Sync plant half of `cacheLibraryArtwork`: load→repoint→persist under
    /// the write lock, so a batch flush landing mid-backfill can't
    /// interleave a read-modify-write and drop rows. Sync (not inline)
    /// because NSLock can't be taken in an async func. Returns whether any
    /// row was repointed.
    private static func plantCachedArtwork(_ stored: [URL: URL]) -> Bool {
        dbWriteLock.lock()
        defer { dbWriteLock.unlock() }
        var updated = loadEntries()
        var changed = false
        for (key, entry) in updated {
            guard let remote = entry.item.artworkURL,
                  let file = stored[remote] else { continue }
            updated[key] = StoredEntry(
                modified: entry.modified,
                item: MediaItem(
                    id: entry.item.id,
                    title: entry.item.title,
                    artistName: entry.item.artistName,
                    albumTitle: entry.item.albumTitle,
                    albumArtistName: entry.item.albumArtistName,
                    duration: entry.item.duration,
                    artworkURL: file,
                    source: entry.item.source,
                    discNumber: entry.item.discNumber,
                    trackNumber: entry.item.trackNumber,
                    genre: entry.item.genre,
                    year: entry.item.year,
                    dateAdded: entry.item.dateAdded,
                    isExplicit: entry.item.isExplicit,
                    isrc: entry.item.isrc
                ),
                version: entry.version
            )
            changed = true
        }
        guard changed else { return false }
        persist(entries: updated)
        return true
    }

    static func cacheLibraryArtwork(ids: [String]) async {
        let wanted = Set(ids)
        var targets: [String: URL] = [:] // row id -> remote art
        let entries = loadEntries()
        for (key, entry) in entries where wanted.contains(entry.item.id) {
            if let art = entry.item.artworkURL, !art.isFileURL {
                targets[key] = art
            }
        }
        guard !targets.isEmpty else { return }
        // Distinct URLs, fetched a few at a time.
        let byURL = Dictionary(grouping: targets.keys, by: { targets[$0]! })
        var stored: [URL: URL] = [:] // remote -> slot file
        await withTaskGroup(of: (URL, URL)?.self) { group in
            for remote in byURL.keys {
                group.addTask {
                    // Album key + disc from any row carrying this URL (same
                    // slot the scan's promotion would have chosen).
                    let sampleKey = byURL[remote]!.first!
                    let sample = loadEntries()[sampleKey]?.item
                    let key = (sample?.albumTitle?
                        .trimmingCharacters(in: .whitespacesAndNewlines)
                        .lowercased()).flatMap { $0.isEmpty ? nil : $0 } ?? "singles"
                    guard let data = await ArtworkStore.fetchRemoteArtwork(from: remote),
                          !data.isEmpty,
                          let file = ArtworkStore.storeSlotArtwork(
                            data: data, key: key, disc: sample?.discNumber ?? 1) else {
                        return nil
                    }
                    return (remote, file)
                }
            }
            for await result in group {
                if let (remote, file) = result { stored[remote] = file }
            }
        }
        guard !stored.isEmpty else { return }
        // Locked plant (see plantCachedArtwork): the load→persist must not
        // interleave a batch flush's.
        guard plantCachedArtwork(stored) else { return }
        // Artwork-only changes keep every track id, so `refresh`'s id-diff
        // would skip the regroup and the covers would wait for a relaunch —
        // republish unconditionally instead.
        await MediaLibrary.shared.republishCachedLibrary()
    }

    @discardableResult
    static func persist(entries: [String: StoredEntry]) -> Bool {
        let t0 = CFAbsoluteTimeGetCurrent()
        let sorted = entries.values.sorted { $0.item.id < $1.item.id }
        guard let data = try? JSONEncoder().encode(sorted) else { return false }
        do {
            try data.write(to: databaseURL, options: .atomic)
            mirrorLock.lock()
            decodedRows = sorted
            decodedByPath = entries
            mirrorLock.unlock()
            print("[Perf] persist \(entries.count) rows in \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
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

    /// Crash-consistency for batched retires: stream-row retires are staged
    /// in memory until the batch flush, so a kill mid-batch leaves the
    /// local file + override on disk with the dead stream row still in the
    /// DB (the song shows twice). Runs once per launch (see warmUp): any
    /// catalog/module row whose remote id resolves to a live local file is
    /// already superseded — drop it. File-existence gated (inside
    /// `localURL(forRemoteID:)`), so a stale remap whose file was deleted
    /// never eats the only remaining stream row.
    static func reconcileRemappedRetires() {
        dbWriteLock.lock()
        defer { dbWriteLock.unlock() }
        var entries = loadEntries()
        let before = entries.count
        entries = entries.filter { _, entry in
            guard entry.item.source.isCatalogTrack || entry.item.source.isModuleTrack else {
                return true // local rows stay
            }
            return OfflineDownloadManager.localURL(forRemoteID: entry.item.id) == nil
        }
        guard entries.count != before else { return }
        persist(entries: entries)
    }

    /// Commit half of `scanIncremental` (step 4): overlay ONLY the rows the
    /// scan touched (dropped paths, fresh parses, artwork moves) onto a
    /// FRESH snapshot under the write lock, then persist once. Committing
    /// the scan's whole working dict would clobber a concurrent writer (a
    /// batch flush landing mid-scan) — last-writer-wins would silently drop
    /// its rows. Sync (NSLock-safe) so the async scanner can call it.
    @discardableResult
    static func commitScanResults(removed: [String], upserted: [String: StoredEntry]) -> Bool {
        dbWriteLock.lock()
        defer { dbWriteLock.unlock() }
        var fresh = loadEntries()
        for path in removed { fresh.removeValue(forKey: path) }
        for (path, entry) in upserted { fresh[path] = entry }
        return persist(entries: fresh)
    }

    /// Remove specific cached entries (by MediaItem id) from the database.
    static func deleteFromDatabase(itemIDs: Set<String>) {
        guard !itemIDs.isEmpty else { return }
        dbWriteLock.lock()
        defer { dbWriteLock.unlock() }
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

    /// Serializes `jobs` reads/writes: parallel batch workers mutate it
    /// from several threads at once (concurrent Dictionary writes corrupt).
    private let jobsLock = NSLock()
    /// Serializes the remote→local index (read-modify-write UserDefaults).
    /// nonisolated so `recordRemap` (nonisolated, sync) can take it.
    private nonisolated(unsafe) static let remapLock = NSLock()

    private nonisolated static let remapKey = "amr.offlineRemap.v1"

    private init() {}

    /// RemoteID (catalogTrack trackID / item.id) -> local file path. Lets streaming
    /// items resolve to their offline copy when played from library/playlist.
    /// Nonisolated (UserDefaults + FileManager only) so the playback path can
    /// call it from any actor.
    nonisolated static func recordRemap(remoteID: String, localURL: URL) {
        guard !remoteID.isEmpty else { return }
        remapLock.lock()
        defer { remapLock.unlock() }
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
    /// Star/trophy titles (⭐★🏆) mark the keeper take: when the same song
    /// appears twice and one copy carries the mark, the marked one wins no
    /// matter the [v#] — the other is skipped.
    static func filterLatestVersions(_ items: [MediaItem]) -> [MediaItem] {
        // Single source of truth is the Mod Settings toggle
        // ("Download newest version only"), already on by default.
        guard ModSettings.shared.downloadLatestVersion else { return items }
        var best: [String: (item: MediaItem, ver: Int, idx: Int, marked: Bool)] = [:]
        for (idx, it) in items.enumerated() {
            let key = versionBaseKey(it.title)
            let v = versionNumber(it.title)
            let marked = hasPreferredMarker(it.title)
            if let cur = best[key] {
                if (marked && !cur.marked) || (marked == cur.marked && v > cur.ver) {
                    best[key] = (it, v, idx, marked)
                }
            } else {
                best[key] = (it, v, idx, marked)
            }
        }
        return best.values.sorted { $0.idx < $1.idx }.map { $0.item }
    }

    /// Keeper-mark check: ⭐ (U+2B50), ★ (U+2605), 🏆 (U+1F3C6) in the raw
    /// title. Checked on the RAW title — `sanitizedDownloadTitle` strips
    /// emoji, which is exactly why the marked take otherwise loses.
    nonisolated static func hasPreferredMarker(_ title: String) -> Bool {
        title.unicodeScalars.contains {
            $0.value == 0x2B50 || $0.value == 0x2605 || $0.value == 0x1F3C6
        }
    }

    func state(for id: String) -> JobProgress? {
        jobsLock.lock()
        defer { jobsLock.unlock() }
        return jobs[id]
    }

    private func setJob(id: String, _ job: JobProgress) {
        jobsLock.lock()
        jobs[id] = job
        jobsLock.unlock()
    }

    /// Download a single `MediaItem` (ArtistGrid, Search catalog, or module track)
    /// into `Documents/<Artist>/<Album>/<Track>.mp3` and register its tags + cover art.
    @discardableResult
    func download(_ item: MediaItem, resolvedStreamURL: URL? = nil, refreshAfter: Bool = true, writes: DownloadBatchWrites? = nil) async -> URL? {
        if case .localFile(let existing) = item.source,
           FileManager.default.fileExists(atPath: existing.path) {
            setJob(id: item.id, JobProgress(progress: 1.0, isCompleted: true, localURL: existing))
            return existing
        }

        setJob(id: item.id, JobProgress(progress: 0.02, isCompleted: false))
        do {
            let streamURL: URL
            if let resolvedStreamURL {
                streamURL = resolvedStreamURL
            } else {
                streamURL = try await MusicBackend.shared.player.resolveStreamURL(for: item)
            }

            let ext = TrackDownloader.fileExtension(for: streamURL)
            let cleanTitle = Self.sanitizedDownloadTitle(item.title.isEmpty ? "Track" : item.title)
            let artistFolder = Self.sanitizePathComponent(item.displayAlbumArtist)
            let albumFolder = Self.sanitizePathComponent(
                MediaItem.coalesce(item.albumTitle, "Singles") ?? "Singles"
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
            // Repair inputs are hoisted here so the single + batch paths
            // share them (single repairs inline below, batches stage).
            let repairedAlbum = MediaItem.coalesce(item.albumTitle, albumFolder)
            let repairedArt: URL? = {
                if let localCoverPath, !localCoverPath.isEmpty {
                    let url = URL(fileURLWithPath: localCoverPath)
                    if FileManager.default.fileExists(atPath: url.path) { return url }
                }
                return item.artworkURL
            }()
            if let writes {
                // Batched: overrides file still written per track (durable
                // + small); the database re-apply + persist waits for the
                // batch's single flush.
                DatabaseStore.writeTagOverridesFile([DatabaseStore.canonicalOverrideKey(savedURL.path): override])
                writes.repairs.append(.init(savedURL: savedURL,
                                            cleanTitle: cleanTitle,
                                            item: item,
                                            repairedAlbum: repairedAlbum,
                                            repairedArt: repairedArt))
            } else {
                DatabaseStore.setTagOverrides([savedURL.path: override])
            }

            setJob(id: item.id, JobProgress(progress: 1.0, isCompleted: true, localURL: savedURL))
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
                // Batched retires ride the flush; singles delete inline.
                if let writes {
                    writes.retiredIDs.insert(item.id)
                } else {
                    DatabaseStore.deleteFromDatabase(itemIDs: [item.id])
                }
            }
            // Self-heal the row: plant this download's metadata straight
            // onto the database entry (creating it if the scan hasn't seen
            // the file — e.g. its refresh was coalesced away), so a missed
            // override lookup can never strand downloads in "Unknown
            // Album" with filename titles again. Field-for-field identical
            // to what `applyingOverride` would have produced. Singles plant
            // inline; batches plant every repair in the one flush.
            if writes == nil {
                Self.repairDatabaseRow(savedURL: savedURL,
                                       cleanTitle: cleanTitle,
                                       item: item,
                                       repairedAlbum: repairedAlbum,
                                       repairedArt: repairedArt)
            }
            if refreshAfter {
                await MediaLibrary.shared.refresh(forceScan: true)
            }
            return savedURL
        } catch {
            setJob(id: item.id, JobProgress(progress: 0, isCompleted: false, error: error.localizedDescription))
            return nil
        }
    }

    /// Staged per-track database writes, flushed ONCE at the end of a batch
    /// (see `downloadBatch` + `DatabaseStore.flushBatchWrites`). A batch of
    /// N tracks used to do ~3 full-database rewrites PER TRACK (override
    /// re-apply, stream-row retire, repair plant) — now workers stage rows
    /// here and the coordinator persists once. MainActor-confined: every
    /// writer runs on it, and `downloadBatch` snapshots plain values out
    /// before the (nonisolated) flush.
    @MainActor
    final class DownloadBatchWrites {
        struct PendingRepair: Sendable {
            let savedURL: URL
            let cleanTitle: String
            let item: MediaItem
            let repairedAlbum: String?
            let repairedArt: URL?
        }
        var repairs: [PendingRepair] = []
        var retiredIDs: Set<String> = []
    }

    /// Download a batch of tracks (an entire ArtistGrid Era, Online Album, or Online Playlist).
    /// Bounded worker pool (4): N tracks download at once; the coordinator
    /// (this task) owns progress + status. Metadata/DB writes inside
    /// download() are serialized by DatabaseStore.dbWriteLock, so workers
    /// never interleave a read-modify-write. The mirrors are slow and
    /// rate-limit, so this stays small — still ~4x a sequential batch.
    private static let downloadConcurrency = 4

    func downloadBatch(_ items: [MediaItem],
                       resolvedURLs: [String: URL] = [:],
                       label: String,
                       refreshAfter: Bool = true,
                       keepLatestOnly: Bool = true) async {
        let items = keepLatestOnly ? Self.filterLatestVersions(items) : items
        guard !items.isEmpty else { return }
        // The batch's single database persist (see DownloadBatchWrites):
        // workers stage override/repair/retire rows, the flush writes once.
        let writes = DownloadBatchWrites()
        var completed = 0
        var succeeded = 0
        activeBatchStatus = "Downloading \(label) (0/\(items.count))…"
        await withTaskGroup(of: Bool.self) { group in
            var upcoming = items.makeIterator()
            for _ in 0..<Self.downloadConcurrency {
                guard let item = upcoming.next() else { break }
                group.addTask { await self.downloadOne(item, resolvedURLs: resolvedURLs, writes: writes) }
            }
            for await ok in group {
                if Task.isCancelled { group.cancelAll(); break }
                if ok { succeeded += 1 }
                completed += 1
                activeBatchStatus = "Downloading \(label) (\(completed)/\(items.count))…"
                if let next = upcoming.next() {
                    group.addTask { await self.downloadOne(next, resolvedURLs: resolvedURLs, writes: writes) }
                }
            }
        }
        activeBatchStatus = nil
        // One persist for the whole batch (no-op when nothing staged).
        // Overrides need no flush: every track already wrote the overrides
        // file, so the flush's loadEntries() derives them.
        Self.flushBatchWrites(repairs: writes.repairs, retiredIDs: writes.retiredIDs)
        // One refresh per batch call: the temp debug stager passes false
        // and refreshes once for all eras (a forceScan per era froze the
        // app — each one re-parses files + republishes the whole library).
        if refreshAfter {
            await MediaLibrary.shared.refresh(forceScan: true)
        }
        // Success haptic hook: ContentView fires it only when the Library
        // tab is actually visible (Now Playing over Library doesn't count).
        if succeeded > 0 {
            NotificationCenter.default.post(name: .AMRDownloadBatchCompleted,
                                            object: ["label": label, "count": succeeded])
        }
    }

    /// Pure repair-row builder shared by `repairDatabaseRow` (single) and
    /// `flushBatchWrites` (batch): nil when the row needs no repair, else
    /// the entry to plant + the file's mtime. Sync + nonisolated so both
    /// the single path and the batch flush can use it.
    nonisolated static func makeRepairedItem(savedURL: URL,
                                             cleanTitle: String,
                                             item: MediaItem,
                                             repairedAlbum: String?,
                                             repairedArt: URL?,
                                             existing: MediaItem?) -> (item: MediaItem, modified: TimeInterval)? {
        let needsRepair = existing?.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty != false
        guard needsRepair else { return nil }
        let mtime = (try? savedURL.resourceValues(forKeys: [.contentModificationDateKey]))
            .flatMap { $0.contentModificationDate?.timeIntervalSinceReferenceDate } ?? 0
        let repaired = MediaItem(
            id: existing?.id ?? "local.\(savedURL.path)",
            title: cleanTitle,
            artistName: (item.artistName.isEmpty ? (existing?.artistName ?? "") : item.artistName),
            albumTitle: repairedAlbum,
            albumArtistName: MediaItem.coalesce(item.albumArtistName,
                                                  item.artistName.isEmpty ? nil : item.artistName,
                                                  existing?.albumArtistName),
            duration: existing?.duration ?? item.duration,
            artworkURL: repairedArt ?? existing?.artworkURL,
            source: .localFile(fileURL: savedURL),
            discNumber: item.discNumber ?? existing?.discNumber,
            trackNumber: item.trackNumber ?? existing?.trackNumber,
            genre: MediaItem.coalesce(item.genre, existing?.genre),
            year: item.year ?? existing?.year,
            dateAdded: existing?.dateAdded ?? Date(),
            isExplicit: existing?.isExplicit ?? item.isExplicit
        )
        return (repaired, mtime)
    }

    /// Sync self-heal pass for one download: plants the download's metadata
    /// straight onto the database entry (creating it if the scan hasn't
    /// seen the file), field-for-field what `applyingOverride` would have
    /// produced. Sync (not inline in `download`) because NSLock can't be
    /// taken in an async func; holds DatabaseStore.dbWriteLock end to end.
    private static func repairDatabaseRow(savedURL: URL,
                                          cleanTitle: String,
                                          item: MediaItem,
                                          repairedAlbum: String?,
                                          repairedArt: URL?) {
        DatabaseStore.dbWriteLock.lock()
        defer { DatabaseStore.dbWriteLock.unlock() }
        var entries = DatabaseStore.loadEntries()
        let existing = entries[savedURL.path]?.item
        guard let built = Self.makeRepairedItem(savedURL: savedURL,
                                                         cleanTitle: cleanTitle,
                                                         item: item,
                                                         repairedAlbum: repairedAlbum,
                                                         repairedArt: repairedArt,
                                                         existing: existing) else { return }
        entries[savedURL.path] = DatabaseStore.StoredEntry(modified: built.modified,
                                                            item: built.item,
                                                            version: DatabaseStore.databaseVersion)
        DatabaseStore.persist(entries: entries)
    }

    /// One database persist for a whole download batch: retire stream rows
    /// superseded by local files, plant every staged repair, persist once.
    /// Sync (NSLock-safe) so `downloadBatch` can call it from async.
    /// Overrides need no work here — every track already wrote the
    /// overrides file, so `loadEntries()` derives them. No-op when nothing
    /// was staged: no mirror churn, no disk write.
    static func flushBatchWrites(repairs: [OfflineDownloadManager.DownloadBatchWrites.PendingRepair],
                                 retiredIDs: Set<String>) {
        guard !repairs.isEmpty || !retiredIDs.isEmpty else { return }
        let t0 = CFAbsoluteTimeGetCurrent()
        DatabaseStore.dbWriteLock.lock()
        defer { DatabaseStore.dbWriteLock.unlock() }
        var entries = DatabaseStore.loadEntries()
        if !retiredIDs.isEmpty {
            entries = entries.filter { _, entry in !retiredIDs.contains(entry.item.id) }
        }
        for r in repairs {
            let existing = entries[r.savedURL.path]?.item
            guard let built = Self.makeRepairedItem(savedURL: r.savedURL,
                                               cleanTitle: r.cleanTitle,
                                               item: r.item,
                                               repairedAlbum: r.repairedAlbum,
                                               repairedArt: r.repairedArt,
                                               existing: existing) else { continue }
            entries[r.savedURL.path] = DatabaseStore.StoredEntry(modified: built.modified,
                                                    item: built.item,
                                                    version: DatabaseStore.databaseVersion)
        }
        DatabaseStore.persist(entries: entries)
        print("[Perf] batch flush \(repairs.count) repairs + \(retiredIDs.count) retires in \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
    }

    /// One batch worker: resolve the pre-resolved hint and download without
    /// the per-track refresh (the batch refreshes once at the end — per-item
    /// refreshes churn the grid N times and can be coalesced away by the
    /// scan guards, stranding rows).
    private func downloadOne(_ item: MediaItem, resolvedURLs: [String: URL], writes: DownloadBatchWrites) async -> Bool {
        let hint: URL?
        if case .catalogTrack(_, let trackID, _) = item.source {
            hint = resolvedURLs[trackID] ?? resolvedURLs[item.id]
        } else {
            hint = resolvedURLs[item.id]
        }
        return await download(item, resolvedStreamURL: hint, refreshAfter: false, writes: writes) != nil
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
        jobsLock.lock()
        defer { jobsLock.unlock() }
        guard var current = jobs[id], !current.isCompleted else { return }
        let clamped = max(0.05, min(0.99, fraction))
        // Throttle: URLSession ticks many times a second per worker; only
        // republish (→ SwiftUI re-render) on real movement.
        guard abs(clamped - current.progress) >= 0.05 else { return }
        current.progress = clamped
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

