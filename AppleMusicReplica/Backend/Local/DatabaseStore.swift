import TrackerKit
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

    static var favoritesFolder: URL {
        folder.appendingPathComponent("Favorites", isDirectory: true)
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

        var filledFieldCount: Int {
            [title, artistName, albumTitle, albumArtistName, genre, customArtworkPath]
                .compactMap { $0 }.count
                + [discNumber, trackNumber, year].compactMap { $0 }.count
        }
    }

    /// One track inside a merge: which override row it was, plus the album
    /// identity the merge covered up — `nil` = the file's own tags showed
    /// (no override existed), so unmerge clears back to exactly that.
    struct MergeMember: Codable, Equatable, Sendable {
        var key: String
        var previousAlbumTitle: String?
        var previousAlbumArtist: String?
    }

    /// A completed album merge. Merges already persist (they're tag
    /// overrides in Documents, like everything else) — the record is what
    /// makes them UNDOABLE without guessing: it remembers every member's
    /// pre-merge identity, so Unmerge restores originals even when the
    /// override had user edits underneath the merge.
    struct MergeRecord: Codable, Equatable, Sendable, Identifiable {
        var id: String
        var targetTitle: String
        var targetArtist: String?
        var members: [MergeMember]
        var createdAt: Date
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
        // Canonicalize legacy keys once at load (absolute paths from old
        // containers, `/var` vs `/private/var`). Several old containers can
        // collapse onto one key: keep the fullest entry (deterministic, unlike
        // dictionary order). Later writes persist the canonical form.
        var map: [String: TagOverride] = [:]
        map.reserveCapacity(raw.count)
        for (k, v) in raw {
            let ck = canonicalOverrideKey(k)
            if let held = map[ck], held.filledFieldCount >= v.filledFieldCount { continue }
            map[ck] = v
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
    ///
    /// File keys are stored RELATIVE to the app's Documents folder: absolute
    /// paths embed the data-container id, which changes on every reinstall,
    /// so old keys never hit and a file with entries from two old containers
    /// failed the filename fallback as "ambiguous" (Pink Tape's "Aye" lost
    /// its album). Item-id keys (catalog rows) pass through.
    static func canonicalOverrideKey(_ key: String) -> String {
        guard key.hasPrefix("/") else { return key }
        if let r = key.range(of: "/Containers/Data/Application/") {
            let tail = key[r.upperBound...]
            if let slash = tail.firstIndex(of: "/") { return String(tail[tail.index(after: slash)...]) }
        }
        if key.hasPrefix("/var/") { return "/private" + key }
        return key
    }

    nonisolated static func rebasedToDocuments(_ item: MediaItem, documents: String) -> MediaItem {
        guard case .localFile(let url) = item.source,
              let app = url.path.range(of: "/Containers/Data/Application/"),
              let docs = url.path.range(of: "/Documents/", range: app.upperBound..<url.path.endIndex)
        else { return item }
        let live = documents + "/" + url.path[docs.upperBound...]
        guard live != url.path else { return item }
        return MediaItem(
            id: item.id == "local.\(url.path)" ? "local.\(live)" : item.id,
            title: item.title, artistName: item.artistName, albumTitle: item.albumTitle,
            albumArtistName: item.albumArtistName, duration: item.duration,
            artworkURL: item.artworkURL, source: .localFile(fileURL: URL(fileURLWithPath: live)),
            discNumber: item.discNumber, trackNumber: item.trackNumber, genre: item.genre,
            year: item.year, dateAdded: item.dateAdded, isExplicit: item.isExplicit, isrc: item.isrc)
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
        for (rawKey, value) in updates {
            let key = canonicalOverrideKey(rawKey)
            if let value {
                map[key] = value
            } else {
                map.removeValue(forKey: key)
            }
        }
        overridesLock.lock()
        cachedOverrides = map
        if let data = try? JSONEncoder().encode(map) {
            try? AppDataRegistry.write(data, to: tagOverridesURL)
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

    // MARK: - Artist link cache

    /// Resolved Tracker links per artist (`Documents/Link Cache.json`),
    /// keyed by `Artist.id`. Lets an artist screen paint instantly on
    /// reopen instead of re-checking hundreds of links; the Refresh menu
    /// item is the escape hatch (clears + re-runs). Failures are cached
    /// too — a revived link needs a manual Refresh to come back.
    static var linkCacheURL: URL {
        folder.appendingPathComponent("Link Cache.json")
    }

    struct LinkCache: Codable {
        var resolved: [String: String]
        var failed: [String]
    }

    private static nonisolated(unsafe) var cachedLinkCache: [String: LinkCache]?
    private static let linkCacheLock = NSLock()

    static func loadLinkCache() -> [String: LinkCache] {
        linkCacheLock.lock()
        defer { linkCacheLock.unlock() }
        if let cachedLinkCache { return cachedLinkCache }
        guard let data = try? Data(contentsOf: linkCacheURL),
              let map = try? JSONDecoder().decode([String: LinkCache].self, from: data) else {
            cachedLinkCache = [:]
            return [:]
        }
        cachedLinkCache = map
        return map
    }

    /// One artist's entry, or empty when never checked.
    static func linkCacheEntry(for artistID: String) -> LinkCache {
        loadLinkCache()[artistID] ?? LinkCache(resolved: [:], failed: [])
    }

    static func saveLinkCacheEntry(artistID: String, resolved: [String: String], failed: Set<String>) {
        dbWriteLock.lock()
        defer { dbWriteLock.unlock() }
        var map = loadLinkCache()
        map[artistID] = LinkCache(resolved: resolved, failed: Array(failed))
        linkCacheLock.lock()
        cachedLinkCache = map
        if let data = try? JSONEncoder().encode(map) {
            try? data.write(to: linkCacheURL, options: .atomic)
        }
        linkCacheLock.unlock()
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
        var members: [MergeMember] = []
        members.reserveCapacity(sourceAlbums.reduce(0) { $0 + $1.tracks.count })
        for album in sourceAlbums {
            for track in album.tracks {
                let key = overrideKey(for: track)
                let prev = current[key]
                members.append(MergeMember(key: key,
                                           previousAlbumTitle: prev?.albumTitle,
                                           previousAlbumArtist: prev?.albumArtistName))
                var ov = prev ?? TagOverride()
                ov.albumTitle = cleanTitle
                if let cleanArtist, !cleanArtist.isEmpty {
                    ov.albumArtistName = cleanArtist
                }
                updates[key] = ov
            }
        }
        guard !updates.isEmpty else { return }
        // No-op guard: every member already grouped under the target.
        // Without this, tapping Merge again before the post-merge refresh
        // lands writes a second identical record (same tags, cloned undo).
        let alreadyThere = members.allSatisfy { member in
            let ov = current[canonicalOverrideKey(member.key)]
            let title = ov?.albumTitle ?? ""
            let artist = ov?.albumArtistName ?? ""
            return title == cleanTitle
                && (cleanArtist?.isEmpty != false || artist == cleanArtist)
        }
        if alreadyThere { return }
        // Record FIRST so a crash between the two writes still leaves an
        // unmergeable record rather than an unrecorded merge.
        var records = loadMergeRecords()
        records.append(MergeRecord(id: UUID().uuidString,
                                   targetTitle: cleanTitle,
                                   targetArtist: (cleanArtist?.isEmpty == false) ? cleanArtist : nil,
                                   members: members,
                                   createdAt: Date()))
        saveMergeRecords(records)
        setTagOverrides(updates)
    }

    /// Merge history (`Documents/Merge Groups.json`). Same durability as
    /// the overrides file: survives launches, rescans and regeneration.
    static var mergeGroupsURL: URL {
        folder.appendingPathComponent("Merge Groups.json")
    }

    static func loadMergeRecords() -> [MergeRecord] {
        guard let data = try? Data(contentsOf: mergeGroupsURL),
              let records = try? JSONDecoder().decode([MergeRecord].self, from: data) else {
            return []
        }
        return records
    }

    static func saveMergeRecords(_ records: [MergeRecord]) {
        dbWriteLock.lock()
        defer { dbWriteLock.unlock() }
        if let data = try? JSONEncoder().encode(records) {
            try? AppDataRegistry.write(data, to: mergeGroupsURL)
        }
    }

    /// Trim-silence results keyed by file path (`Documents/Silence Cache.json`).
    /// An entry is only trusted when the file's size + mtime still match —
    /// a replaced file (same path, new bytes, e.g. AFTER a trim) fails
    /// validation and gets rescanned, so stale silence can never stick to
    /// new audio. Survives closing the Trim view and relaunches.
    struct SilenceCacheEntry: Codable {
        var headCut: Double
        var tailCut: Double
        var duration: Double
        var fileSize: Int
        var modifiedAt: Double
    }

    static var silenceCacheURL: URL {
        folder.appendingPathComponent("Silence Cache.json")
    }

    static func loadSilenceCache() -> [String: SilenceCacheEntry] {
        guard let data = try? Data(contentsOf: silenceCacheURL),
              let cache = try? JSONDecoder().decode([String: SilenceCacheEntry].self, from: data) else {
            return [:]
        }
        return cache
    }

    static func saveSilenceCache(_ cache: [String: SilenceCacheEntry]) {
        dbWriteLock.lock()
        defer { dbWriteLock.unlock() }
        if let data = try? JSONEncoder().encode(cache) {
            try? data.write(to: silenceCacheURL, options: .atomic)
        }
    }

    /// Undo a merge: every member whose current album identity still equals
    /// the merge target gets its pre-merge identity back (or a cleared
    /// field when the file's own tags showed). Rows the user retagged AFTER
    /// the merge no longer match the target, so they're left alone — unmerge
    /// never stomps newer edits. Missing files simply skip.
    static func unmergeAlbums(recordID: String) {
        var records = loadMergeRecords()
        guard let index = records.firstIndex(where: { $0.id == recordID }) else { return }
        let record = records.remove(at: index)
        saveMergeRecords(records)
        let map = loadTagOverrides()
        var updates: [String: TagOverride?] = [:]
        for member in record.members {
            guard var ov = map[canonicalOverrideKey(member.key)] else { continue }
            guard (ov.albumTitle ?? "") == record.targetTitle else { continue }
            if let targetArtist = record.targetArtist, !targetArtist.isEmpty {
                guard (ov.albumArtistName ?? "") == targetArtist else { continue }
            }
            ov.albumTitle = member.previousAlbumTitle
            ov.albumArtistName = member.previousAlbumArtist
            updates[canonicalOverrideKey(member.key)] = (ov == TagOverride()) ? nil : ov
        }
        if !updates.isEmpty { setTagOverrides(updates) }
    }

    /// Every row (fresh scans and database loads) funnels through here, so
    /// this is also where nonsense tags are normalized.
    static func applyingOverride(to item: MediaItem,
                                 overrides: [String: TagOverride]? = nil) -> MediaItem {
        var item = applyingOverrideRaw(to: item, overrides: overrides)
        // Legacy rows stored disc 0 before the scanner stopped writing it;
        // a stored 0 invented a "Disc 0" section and its own art slot.
        if let d = item.discNumber, d < 1 { item.discNumber = nil }
        return item
    }

    private static func applyingOverrideRaw(to item: MediaItem,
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
            // Rebased: the stored path names the container it was set in.
            if let artPath = ov.customArtworkPath, !artPath.isEmpty,
               let url = ArtworkStore.rebasedArtworkURL(URL(fileURLWithPath: artPath)) {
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
        var out = item
        out.artworkURL = customArtURL
        guard let ov else { return out }
        out.title = MediaItem.coalesce(ov.title, item.title) ?? item.title
        out.artistName = MediaItem.coalesce(ov.artistName, item.artistName) ?? item.artistName
        out.albumTitle = MediaItem.coalesce(ov.albumTitle, item.albumTitle)
        out.albumArtistName = MediaItem.coalesce(ov.albumArtistName, item.albumArtistName)
        out.discNumber = ov.discNumber ?? item.discNumber
        out.trackNumber = ov.trackNumber ?? item.trackNumber
        out.genre = MediaItem.coalesce(ov.genre, item.genre)
        out.year = ov.year ?? item.year
        return out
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

    /// Idempotent filename-debris cleanup: drops leading `NN -` track
    /// prefixes from cached titles when no track-number tag vouches for
    /// them (same rule as the scanner's fresh-parse path). Runs at every
    /// launch; rewrites the database only when a title actually changes.
    static func migrateTrackNumberPrefixes() {
        var entries = loadEntries()
        var changed = false
        for (key, entry) in entries where entry.item.trackNumber == nil {
            let clean = LibraryScanner.stripTrackNumberPrefix(entry.item.title,
                                                              trackNumber: nil)
            if clean != entry.item.title {
                var item = entry.item
                item.title = clean
                entries[key] = StoredEntry(modified: entry.modified,
                                           item: item,
                                           version: entry.version)
                changed = true
            }
        }
        if changed { persist(entries: entries) }
    }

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
            let documents = folder.path
            decodedRows = entries.map {
                StoredEntry(modified: $0.modified,
                            item: rebasedToDocuments($0.item, documents: documents),
                            version: $0.version)
            }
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
        OfflineDownloadManager.uncancel(ids: items.map(\.id))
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
            try AppDataRegistry.write(data, to: databaseURL)
            decodedRows = rows
            decodedByPath = nil // re-derive with the new rows on next read
            // Async: callers still hold dbWriteLock here, and a synchronous post to
            // MediaLibrary's main-queue observer from a background writer blocked on
            // main while main could be waiting on that lock (deadlock, review PR #7).
            DispatchQueue.main.async { NotificationCenter.default.post(name: .AMRDatabaseDidChange, object: nil) }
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
                item: entry.item.withArtwork(file),
                version: entry.version
            )
            changed = true
        }
        guard changed else { return false }
        persist(entries: updated)
        return true
    }

    /// Re-point every row `match` accepts at `file` (locked load -> persist).
    static func replaceArtwork(file: URL, where match: (MediaItem) -> Bool) {
        dbWriteLock.lock()
        defer { dbWriteLock.unlock() }
        var updated = loadEntries()
        var changed = false
        for (key, entry) in updated where match(entry.item) && entry.item.artworkURL != file {
            updated[key] = StoredEntry(modified: entry.modified,
                                       item: entry.item.withArtwork(file),
                                       version: entry.version)
            changed = true
        }
        if changed { persist(entries: updated) }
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
                    let key = sample.flatMap(ArtworkStore.albumKey(for:)) ?? "singles"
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
            try AppDataRegistry.write(data, to: databaseURL)
            mirrorLock.lock()
            decodedRows = sorted
            decodedByPath = entries
            mirrorLock.unlock()
            // Async: callers still hold dbWriteLock here, and a synchronous post to
            // MediaLibrary's main-queue observer from a background writer blocked on
            // main while main could be waiting on that lock (deadlock, review PR #7).
            DispatchQueue.main.async { NotificationCenter.default.post(name: .AMRDatabaseDidChange, object: nil) }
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
            guard let path = filePath(of: item) else { return false }
            // Stream/catalog rows have no local file by design — only
            // file-backed rows can be missing.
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
            return OfflineDownloadManager.libraryURL(forRemoteID: entry.item.id) == nil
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
    /// `cancellingDownloads: false` is for RETIRING a stream row whose download
    /// just landed: that row's download is the one that succeeded, and marking
    /// it cancelled made a concurrent batch worker for the same song delete the
    /// shared file (review PR #7).
    static func deleteFromDatabase(itemIDs: Set<String>, cancellingDownloads: Bool = true) {
        guard !itemIDs.isEmpty else { return }
        if cancellingDownloads { OfflineDownloadManager.cancelDownloads(ids: itemIDs) }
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

enum DownloadDestination {
    case library
    case favorites
}

/// Downloads online tracks (Tracker eras/rows, Search catalog songs,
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

    /// The remote->local index with every path pointed at THIS container.
    /// Paths are stored absolute and the container id changes on reinstall,
    /// so raw values named dead folders ("is downloaded" / Remove Download
    /// missed every file). Rebased by the part under Documents/.
    nonisolated static func loadRemap() -> [String: String] {
        // Memoized: rebuilding (bridge + rebase every path) on each lookup cost
        // ~1s of main thread per song start (syncDiskSlots asks once per kept id).
        remapCacheLock.lock(); defer { remapCacheLock.unlock() }
        if let remapCache { return remapCache }
        let built = buildRemap()
        remapCache = built
        return built
    }

    private nonisolated(unsafe) static var remapCache: [String: String]?
    private nonisolated(unsafe) static let remapCacheLock = NSLock()

    /// Every write to the index goes through here, so the memo can't go stale.
    private nonisolated static func storeRemap(_ value: [String: String]) {
        FileDefaults.shared.set(value, forKey: remapKey)
        remapCacheLock.lock(); remapCache = nil; remapCacheLock.unlock()
    }

    private nonisolated static func buildRemap() -> [String: String] {
        let raw = FileDefaults.shared.dictionary(forKey: remapKey) as? [String: String] ?? [:]
        let docs = DatabaseStore.folder.path
        // Current container id (the component after /Application/). Paths in
        // this container stay byte-identical (/var vs /private/var callers
        // compare against them); only other containers' paths are rebased.
        guard let app = docs.range(of: "/Application/") else { return raw }
        let current = docs[app.upperBound...].prefix { $0 != "/" }
        return raw.mapValues { path in
            guard !path.contains("/Application/\(current)/"),
                  path.contains("/Containers/Data/Application/"),
                  let r = path.range(of: "/Documents/") else { return path }
            return docs + "/" + path[r.upperBound...]
        }
    }

    private init() {}

    /// RemoteID (catalogTrack trackID / item.id) -> local file path. Lets streaming
    /// items resolve to their offline copy when played from library/playlist.
    /// Nonisolated (UserDefaults + FileManager only) so the playback path can
    /// call it from any actor.
    nonisolated static func recordRemap(remoteID: String, localURL: URL) {
        guard !remoteID.isEmpty else { return }
        remapLock.lock()
        defer { remapLock.unlock() }
        var map = loadRemap()
        map[remoteID] = localURL.path
        storeRemap(map)
    }

    /// The WHOLE remote->local index in one decode, for passes that ask about
    /// many ids at once (grouping the library asks about every streaming row).
    /// `localURL(forRemoteID:)` decodes the entire plist per call, which made
    /// grouping 333 rows cost 540ms on the main thread (measured build 42);
    /// callers here do the file-existence check themselves, once per distinct
    /// path, so nothing is stat'ed twice either.
    nonisolated static func remoteIDIndexSnapshot() -> [String: String] {
        remapLock.lock()
        defer { remapLock.unlock() }
        return loadRemap()
    }

    /// Nonisolated for the same reason as `recordRemap`.
    // MARK: fuzzy-match pairings (NOT downloads)

    /// Title+artist matches between a stream and a file the owner imported.
    /// Kept apart from the download index on purpose: that index decides what
    /// "Delete download" may delete, and these files were never downloaded
    /// (review PR #7: owner's own imports could be deleted).
    private nonisolated static let fallbackKey = "amr.offlineFallbackMatch.v1"

    nonisolated static func recordFallbackMatch(remoteID: String, localURL: URL) {
        guard !remoteID.isEmpty else { return }
        remapLock.lock()
        defer { remapLock.unlock() }
        var map = FileDefaults.shared.dictionary(forKey: fallbackKey) as? [String: String] ?? [:]
        map[remoteID] = localURL.path
        FileDefaults.shared.set(map, forKey: fallbackKey)
    }

    /// Playback only: the owner's own file previously matched to this stream.
    nonisolated static func fallbackMatchURL(forRemoteID remoteID: String) -> URL? {
        guard !remoteID.isEmpty else { return nil }
        let map = FileDefaults.shared.dictionary(forKey: fallbackKey) as? [String: String] ?? [:]
        guard let path = map[remoteID], !path.isEmpty,
              FileManager.default.fileExists(atPath: path) else { return nil }
        return URL(fileURLWithPath: path)
    }

    nonisolated static func localURL(forRemoteID remoteID: String) -> URL? {
        guard !remoteID.isEmpty else { return nil }
        let map: [String: String]? = loadRemap()
        guard let path = map?[remoteID], !path.isEmpty,
              FileManager.default.fileExists(atPath: path) else { return nil }
        return URL(fileURLWithPath: path)
    }

    nonisolated static func libraryURL(forRemoteID remoteID: String) -> URL? {
        guard let url = localURL(forRemoteID: remoteID),
              !url.path.hasPrefix(DatabaseStore.favoritesFolder.path + "/") else { return nil }
        return url
    }

    /// Forget one download pairing (album "Remove Download"): the caller
    /// deletes the file, this drops the index entry so nothing points at it
    /// and the row goes back to streaming.
    nonisolated static func forgetDownload(remoteID: String) {
        guard !remoteID.isEmpty else { return }
        remapLock.lock()
        defer { remapLock.unlock() }
        var map = loadRemap()
        guard map.removeValue(forKey: remoteID) != nil else { return }
        storeRemap(map)
    }

    /// Same, found from the file side: a downloaded copy that the library
    /// also scanned as its own row is addressed by path, not by remote id.
    nonisolated static func forgetDownload(localPath: String) {
        guard !localPath.isEmpty else { return }
        remapLock.lock()
        defer { remapLock.unlock() }
        let map = loadRemap()
        let kept = map.filter { $0.value != localPath }
        guard kept.count != map.count else { return }
        storeRemap(kept)
    }

    /// Every remote id that currently points at this local file (both the
    /// item id and the catalog track id were recorded at download time).
    nonisolated static func remoteIDs(forLocalPath path: String) -> [String] {
        guard !path.isEmpty else { return [] }
        let map = loadRemap()
        return map.filter { $0.value == path }.map(\.key)
    }

    /// True when this file is an offline copy the downloader made (a value in
    /// the remote->local index), NOT a file the owner put in the library —
    /// only those may be deleted by "Remove Download".
    nonisolated static func isDownloadedCopy(localPath: String) -> Bool {
        guard !localPath.isEmpty else { return false }
        let map = loadRemap()
        return map.values.contains(localPath)
    }

    // MARK: retired stream rows

    /// Stream rows deleted when their download landed, kept aside so
    /// "Remove Download" can put the album back to streaming. Without this,
    /// the download is the ONLY row the album has left: deleting its files
    /// emptied the album out of the Library entirely (004KT disappeared).
    private nonisolated static let retiredRowsKey = "amr.retiredStreamRows.v1"

    nonisolated static func stashRetiredStreamRow(_ item: MediaItem) {
        guard let data = try? JSONEncoder().encode(item) else { return }
        remapLock.lock()
        defer { remapLock.unlock() }
        var map = FileDefaults.shared.dictionary(forKey: retiredRowsKey) as? [String: Data] ?? [:]
        map[item.id] = data
        FileDefaults.shared.set(map, forKey: retiredRowsKey)
    }

    /// Pull retired rows back for the given ids (a row id or a catalog track
    /// id — callers pass both). Returns the rows to re-add, and forgets them.
    nonisolated static func takeRetiredStreamRows(matching ids: [String]) -> [MediaItem] {
        guard !ids.isEmpty else { return [] }
        remapLock.lock()
        defer { remapLock.unlock() }
        let map = FileDefaults.shared.dictionary(forKey: retiredRowsKey) as? [String: Data] ?? [:]
        var matched: [String: MediaItem] = [:]
        for (key, data) in map {
            guard let item = try? JSONDecoder().decode(MediaItem.self, from: data) else { continue }
            var trackID: String?
            if case .catalogTrack(_, let id, _) = item.source { trackID = id }
            if ids.contains(key) || trackID.map({ ids.contains($0) }) == true {
                matched[key] = item
            }
        }
        guard !matched.isEmpty else { return [] }
        var kept = map
        for key in matched.keys { kept.removeValue(forKey: key) }
        FileDefaults.shared.set(kept, forKey: retiredRowsKey)
        return Array(matched.values)
    }

    /// Fuzzy fallback for tracks downloaded BEFORE the remote->local index
    /// existed: match a scanned local file by sanitized title + artist. The
    /// hit is recorded through `recordRemap`, so the next play takes the
    /// fast exact path. This is what makes playlist/library rows that point
    /// at catalog streams keep playing offline with Wi-Fi off.
    @MainActor
    static func localFallback(for item: MediaItem) async -> URL? {
        let albums = MediaLibrary.shared.albums
        return await Task.detached(priority: .userInitiated) {
            localMatch(for: item, in: albums)
        }.value
    }

    nonisolated private static func localMatch(for item: MediaItem, in albums: [LocalAlbum]) -> URL? {
        let wantTitle = sanitizedDownloadTitle(item.title)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
        let rawArtists: [String?] = [item.artistName, item.albumArtistName]
        let wantArtists = Set(rawArtists.compactMap { $0 }.map { name in
            name.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }.filter { !$0.isEmpty })
        guard !wantTitle.isEmpty else { return nil }
        for album in albums {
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

    private static nonisolated(unsafe) let bracketVersionMarker = try? NSRegularExpression(pattern: "(?i)\\s*[\\(\\[]\\s*v\\s*\\d+\\s*[\\)\\]]", options: [])
    private static nonisolated(unsafe) let bareVersionMarker = try? NSRegularExpression(pattern: "(?i)(?:^|[\\s_-])+v\\d+(?:$|[\\s_-])+", options: [])
    private static nonisolated(unsafe) let whitespaceRun = try? NSRegularExpression(pattern: "\\s{2,}", options: [])
    private static nonisolated(unsafe) let versionNumberRegex = try? NSRegularExpression(pattern: "(?i)v\\s*(\\d+)(?:\\s*[-–]\\s*[vV]?\\s*(\\d+))?", options: [])

    /// Strip `[v#]` markers + emoji/pictographs from a title for *downloaded* metadata.
    /// Preview/streaming keeps the original; only the file/tags are cleaned.
    /// Pure string work — nonisolated so both actors can use it.
    nonisolated static func sanitizedDownloadTitle(_ raw: String) -> String {
        var s = raw
        s = bracketVersionMarker?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: "") ?? s
        s = bareVersionMarker?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: " ") ?? s
        // Strip emoji / pictographs / variation selectors.
        let filtered = s.unicodeScalars.filter { sc in
            if (0x1F300...0x1FAFF).contains(sc.value) { return false }
            if (0x2600...0x27BF).contains(sc.value) { return false }
            if (0x2B00...0x2BFF).contains(sc.value) { return false }
            if (0xFE00...0xFE0F).contains(sc.value) { return false }
            if sc.value == 0x200D || sc.value == 0x20E3 { return false }
            // ASCII is never an emoji on its own: 0-9, # and * are Emoji=Yes only
            // as keycap bases (their FE0F/20E3 tails are dropped above), and
            // stripping them erased every number from downloaded titles.
            if sc.isASCII { return true }
            return !sc.properties.isEmoji
        }
        s = String(String.UnicodeScalarView(filtered))
        // Collapse whitespace.
        s = whitespaceRun?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: " ") ?? s
        s = s.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-_—–·|"))
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return s.isEmpty ? raw.trimmingCharacters(in: .whitespacesAndNewlines) : s
    }

    /// Base key for version grouping: lowercased title without [v#] + emoji.
    /// Digits survive, so digit-only titles ("530 [V37]") group on their digits.
    nonisolated static func versionBaseKey(_ title: String) -> String {
        sanitizedDownloadTitle(title).lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    nonisolated static func versionNumber(_ title: String) -> Int {
        // A RANGE ("We Got Love [V15-V18]") names its newest take by its
        // END: the range spans every take in between, so the winner is the
        // last one. Plain firstMatch would crown v15 over a solo v17.
        let rx = versionNumberRegex
        if let m = rx?.firstMatch(in: title, options: [], range: NSRange(title.startIndex..., in: title)),
           m.numberOfRanges > 1,
           let r = Range(m.range(at: 1), in: title) {
            var best = Int(title[r]) ?? 0
            if m.numberOfRanges > 2, let r2 = Range(m.range(at: 2), in: title) {
                best = max(best, Int(title[r2]) ?? 0)
            }
            return best
        }
        return 0
    }

    /// When "latest version" is on, keep only the highest [v#] take per song.
    /// One song = titles that sanitize identically (phase 1) OR whose word
    /// sets contain one another after stop-word removal (phase 2: "Chakra"
    /// vs "The Chakra", "City In The Sky" vs "Sky City"). Containment
    /// needs a shared "Artist -" prefix when both sides carry one, so
    /// "CyHi - Unknown [..]" never eats "Valee - Unknown [..]".
    /// Keeper marks (⭐★🏆✨🥇 + rank 🥇🥈🥉 — every emoji the trackers use
    /// to crown a take) beat [v#]: the marked take wins outright.
    /// 🗑️/🤖 takes are shit songs: skipped before grouping, never winners.
    /// Sub-60s takes are snippets: a snippet only survives when its whole
    /// group has nothing longer (unknown lengths count as keepable). Order
    /// of the survivors follows first tracker appearance.
    /// Takes: O(n²) worst case on groups, but n is era-sized — fine.
    static func filterLatestVersions(_ items: [MediaItem]) -> [MediaItem] {
        // Single source of truth is the Mod Settings toggle
        // ("Download newest version only"), already on by default.
        guard ModSettings.shared.downloadLatestVersion else { return items }
        return winnersWithSongDates(items, leakForID: [:], fileForID: [:]).map(\.item)
    }

    /// Same merge + winner rules as filterLatestVersions, but each winner
    /// also carries its song's earliest known surface date: the min LEAK
    /// date across the merged group, else (no take leaked) the min
    /// file/upload date. Takes with no date are ignored. Lets pooled
    /// multi-tracker albums (16*29) split discs by leak era — a take's
    /// file_date must never outvote another take's leak_date — without
    /// re-implementing the matcher.
    static func winnersWithSongDates(_ items: [MediaItem], leakForID: [String: Date], fileForID: [String: Date]) -> [(item: MediaItem, songDate: Date?)] {
        let kept = items.filter { !isTrashTake($0.title) }
        guard !kept.isEmpty else { return [] }
        // Phase 1: exact groups on the sanitized key.
        var order: [String] = []
        var members: [String: [Int]] = [:]
        for (idx, it) in kept.enumerated() {
            let key = versionBaseKey(it.title)
            if members[key] == nil { order.append(key) }
            members[key, default: []].append(idx)
        }
        // Phase 2: greedy containment merge over phase-1 groups.
        var groupKeys: [[String]] = []
        var groupTokens: [Set<String>] = []
        var groupPrefix: [String] = []
        for key in order {
            let idxs = members[key] ?? []
            var toks = Set<String>()
            for i in idxs { toks.formUnion(titleTokens(kept[i].title)) }
            var prefix = ""
            for i in idxs {
                let p = titleArtistPrefix(kept[i].title)
                if !p.isEmpty { prefix = p; break }
            }
            var placed = false
            if !toks.isEmpty {
                for g in groupKeys.indices {
                    guard prefix.isEmpty || groupPrefix[g].isEmpty || groupPrefix[g] == prefix else { continue }
                    if toks == groupTokens[g] || toks.isSubset(of: groupTokens[g]) || groupTokens[g].isSubset(of: toks) {
                        // Single-token containment ("alien" ⊂ "space x alien")
                        // only counts when the token is long enough to be
                        // distinctive — "love" must never merge into
                        // "we got love", but "alien" into "space x alien"
                        // is exactly the rename case this exists for.
                        let small = toks.count <= groupTokens[g].count ? toks : groupTokens[g]
                        if small.count > 1 || (small.count == 1 && (small.first?.count ?? 0) >= 5) {
                            groupKeys[g].append(key)
                            groupTokens[g].formUnion(toks)
                            if groupPrefix[g].isEmpty { groupPrefix[g] = prefix }
                            placed = true
                            break
                        }
                    }
                }
            }
            if !placed {
                groupKeys.append([key])
                groupTokens.append(toks)
                groupPrefix.append(prefix)
            }
        }
        // Winner per merged group: marked first, then highest [v#]; a
        // sub-60s take only wins when nothing longer survives in the group.
        // songDate is the earliest known date across the group's takes.
        var out: [(idx: Int, item: MediaItem, songDate: Date?)] = []
        for keys in groupKeys {
            var takes: [(item: MediaItem, ver: Int, marked: Bool, idx: Int)] = []
            for key in keys {
                for i in members[key] ?? [] {
                    let it = kept[i]
                    takes.append((it, versionNumber(it.title), hasPreferredMarker(it.title), i))
                }
            }
            takes.sort {
                if $0.marked != $1.marked { return $0.marked }
                if $0.ver != $1.ver { return $0.ver > $1.ver }
                return $0.idx < $1.idx
            }
            if let win = takes.first(where: { !isSnippetTake($0.item) }) ?? takes.first {
                let leaks = takes.compactMap({ leakForID[$0.item.id] })
                let songDate = leaks.min() ?? takes.compactMap({ fileForID[$0.item.id] }).min()
                out.append((win.idx, win.item, songDate))
            }
        }
        return out.sorted { $0.idx < $1.idx }.map { (item: $0.item, songDate: $0.songDate) }
    }

    /// Under-60s takes are snippets — with one mercy rule: an unknown
    /// length (nil) counts as keepable, since tracker rows often omit it.
    nonisolated static func isSnippetTake(_ item: MediaItem) -> Bool {
        guard let d = item.duration else { return false }
        return d < 60
    }

    /// Keeper-mark check: ⭐ (U+2B50), ★ (U+2605), 🏆 (U+1F3C6),
    /// ✨ (U+2728), 🥇 (U+1F3C5) in the RAW title — `sanitizedDownloadTitle`
    /// strips emoji, which is exactly why the marked take otherwise loses.
    nonisolated static func hasPreferredMarker(_ title: String) -> Bool {
        title.unicodeScalars.contains {
            $0.value == 0x2B50 || $0.value == 0x2605 || $0.value == 0x1F3C6
                || $0.value == 0x2728 || $0.value == 0x1F3C5
        }
    }

    /// Shit-song check: 🗑️ (U+1F5D1, VS16 optional) or 🤖 (U+1F916) anywhere
    /// in the RAW title. Checked on raw because the sanitizer strips them.
    nonisolated static func isTrashTake(_ title: String) -> Bool {
        title.unicodeScalars.contains {
            $0.value == 0x1F5D1 || $0.value == 0x1F916
        }
    }

    /// Stop words skipped by the containment matcher: scaffolding, not song
    /// identity. NOTE: "we" is deliberately NOT here — "we got love" is
    /// a song, and dropping "we" costs nothing either way; leaving it in
    /// is the conservative half of the "love" ⊂ "we got love" guard.
    nonisolated private static let matcherStopWords: Set<String> = [
        "the", "a", "an", "of", "in", "on", "and",
        "feat", "ft", "x", "og", "v", "vs"
    ]

    /// Containment-match tokens for a title: lowercased alphanumerics off
    /// the grouping key, parentheticals ("(Remix)", "(The Storm)") and
    /// stop words dropped, plurals stemmed ("chakras" → "chakra") so
    /// renames still contain one another. Version-range residue like
    /// "[v15-v18]" is noise, not identity — every take in a group has
    /// different residue, so keeping it would BLOCK the merge (the We Got
    /// Love case: "love" ⊂ "we got love" must merge but range tags
    /// would forbid it). Single bracket tokens are dropped; multi-word
    /// bracket content stays ("[Kanye West Collaborations]" keeps the
    /// artist half of the prefix guard honest).
    nonisolated static func titleTokens(_ title: String) -> Set<String> {
        var key = versionBaseKey(title)
        if let rx = try? NSRegularExpression(pattern: "\\([^)]*\\)", options: []) {
            key = rx.stringByReplacingMatches(in: key, options: [], range: NSRange(key.startIndex..., in: key), withTemplate: " ")
        }
        // Drop single-token bracket residue: [v15-v18] → "v15v18" after
        // the alnum filter below, which would poison every comparison.
        // Multi-word brackets ("[Kanye West Collaborations]") survive.
        if let rx = try? NSRegularExpression(pattern: "\\[[^\\s\\]]+\\]", options: []) {
            key = rx.stringByReplacingMatches(in: key, options: [], range: NSRange(key.startIndex..., in: key), withTemplate: " ")
        }
        var out = Set<String>()
        for rawWord in key.split(separator: " ") {
            let letters = rawWord.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) }
            var word = String(String.UnicodeScalarView(letters))
            guard !word.isEmpty, !matcherStopWords.contains(word) else { continue }
            if word.count > 3, word.hasSuffix("s"), !word.hasSuffix("ss") {
                word.removeLast()
            }
            out.insert(word)
        }
        return out
    }

    /// The "Artist" half of an "Artist - Song" title (on the grouping
    /// key, so already lowercased); "" when the title carries no prefix.
    /// Containment refuses to merge two DIFFERENT non-empty prefixes.
    nonisolated static func titleArtistPrefix(_ title: String) -> String {
        let key = versionBaseKey(title)
        guard let range = key.range(of: " - ") else { return "" }
        return String(key[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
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

    /// Download a single `MediaItem` (Tracker, Search catalog, or module track)
    /// into `Documents/<Artist>/<Album>/<Track>.mp3` and register its tags + cover art.
    @discardableResult
    func download(_ item: MediaItem, to destination: DownloadDestination = .library, resolvedStreamURL: URL? = nil, refreshAfter: Bool = true, writes: DownloadBatchWrites? = nil) async -> URL? {
        if case .localFile(let existing) = item.source,
           FileManager.default.fileExists(atPath: existing.path) {
            setJob(id: item.id, JobProgress(progress: 1.0, isCompleted: true, localURL: existing))
            return existing
        }

        let anyCopy = Self.localURL(forRemoteID: item.id)
        if let done = destination == .favorites ? anyCopy : Self.libraryURL(forRemoteID: item.id) {
            setJob(id: item.id, JobProgress(progress: 1.0, isCompleted: true, localURL: done))
            if item.source.isCatalogTrack || item.source.isModuleTrack { writes?.retiredIDs.insert(item.id) }
            return done
        }
        let replacedFavoriteCopy = destination == .library ? anyCopy : nil

        if writes == nil { Self.uncancel(ids: [item.id]) } // explicit single download
        guard !Self.isCancelled(item.id) else { return nil }
        if writes == nil, destination == .library, item.source.isCatalogTrack || item.source.isModuleTrack {
            DatabaseStore.addToLibrary([item])
        }
        setJob(id: item.id, JobProgress(progress: 0.02, isCompleted: false))
        do {
            // Already streamed for playback/skips (same source): reuse that
            // file instead of fetching the song a second time.
            let preloaded = PreloadStore.fileURL(for: item.id)
            let streamURL: URL
            if let preloaded {
                streamURL = preloaded
            } else if let resolvedStreamURL {
                streamURL = resolvedStreamURL
            } else {
                streamURL = try await MusicBackend.shared.player.resolveStreamURL(for: item)
            }

            // googlevideo answers 403 to a plain GET and only serves closed byte
            // ranges (StreamAssetLoader documents it); its audio is AAC in MP4.
            let gated = preloaded == nil && StreamAssetLoader.localURL(for: streamURL) != nil
            let ext = preloaded?.pathExtension
                ?? (gated ? "m4a" : TrackDownloader.fileExtension(for: streamURL))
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
            let destDir = (destination == .favorites ? DatabaseStore.favoritesFolder : DatabaseStore.folder)
                .appendingPathComponent(artistFolder, isDirectory: true)
                .appendingPathComponent(albumFolder, isDirectory: true)
            let destURL = destDir.appendingPathComponent("\(prefix)\(fileStem).\(ext)")

            let itemID = item.id
            let onProgress: @Sendable (Double) -> Void = { fraction in
                Task { @MainActor in
                    OfflineDownloadManager.shared.updateProgress(id: itemID, fraction: fraction)
                }
            }
            let savedURL: URL
            if let preloaded {
                // Copy, not move: the player may have the cache file open.
                try FileManager.default.createDirectory(at: destDir, withIntermediateDirectories: true)
                try FileManager.default.copyReplacing(from: preloaded, to: destURL)
                savedURL = destURL
            } else if gated {
                savedURL = try await RangedDownload.download(from: streamURL, to: destURL, progress: onProgress)
            } else {
                savedURL = try await TrackDownloader.download(from: streamURL, to: destURL, progress: onProgress)
            }

            // Deleted while it was downloading: drop the file before anything
            // (index, overrides, scan) can bring the song back.
            if Self.isCancelled(item.id) {
                try? FileManager.default.removeItem(at: savedURL)
                clearJobs([item.id])
                return nil
            }

            // Re-downloadable, so keep it out of iCloud backups (a whole library
            // of audio would otherwise bloat every backup).
            var noBackup = URLResourceValues()
            noBackup.isExcludedFromBackup = true
            var excludable = savedURL
            try? excludable.setResourceValues(noBackup)

            // Cache remote cover art to disk if present so offline local tracks keep their cover.
            // Retried: one transient blip used to mean a permanently coverless download.
            var localCoverPath: String?
            if let artURL = item.artworkURL {
                if artURL.isFileURL {
                    localCoverPath = artURL.path
                } else if let artData = await fetchRemoteArt(from: artURL),
                          !artData.isEmpty {
                    let albumKey = ArtworkStore.albumKey(for: item)
                        ?? (item.albumTitle ?? albumFolder)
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
            if let replacedFavoriteCopy, replacedFavoriteCopy != savedURL {
                try? FileManager.default.removeItem(at: replacedFavoriteCopy)
            }
            // Retire the stream reference the user may have saved via Add to
            // Library: the local file supersedes it, and leaving both shows
            // two same-titled albums — the dead stream one silently failing
            // offline (or on an expired link) while the download sits there.
            // The local scan re-adds the file under its own id right after.
            if destination == .library, item.source.isCatalogTrack || item.source.isModuleTrack {
                // Keep the row's data first: Remove Download restores it, so
                // deleting the files can never take the album with them.
                Self.stashRetiredStreamRow(item)
                // Batched retires ride the flush; singles delete inline.
                if let writes {
                    writes.retiredIDs.insert(item.id)
                } else {
                    DatabaseStore.deleteFromDatabase(itemIDs: [item.id], cancellingDownloads: false)
                }
            }
            // Self-heal the row: plant this download's metadata straight
            // onto the database entry (creating it if the scan hasn't seen
            // the file — e.g. its refresh was coalesced away), so a missed
            // override lookup can never strand downloads in "Unknown
            // Album" with filename titles again. Field-for-field identical
            // to what `applyingOverride` would have produced. Singles plant
            // inline; batches plant every repair in the one flush.
            if writes == nil, destination == .library {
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

    /// Download a batch of tracks (an entire Tracker Era, Online Album, or Online Playlist).
    /// Bounded worker pool (4): N tracks download at once; the coordinator
    /// (this task) owns progress + status. Metadata/DB writes inside
    /// download() are serialized by DatabaseStore.dbWriteLock, so workers
    /// never interleave a read-modify-write. The mirrors are slow and
    /// rate-limit, so this stays small — still ~4x a sequential batch.
    private static let downloadConcurrency = 4

    // MARK: resumable batches

    private struct PendingBatch: Codable {
        let id: UUID
        let label: String
        let items: [MediaItem]
        /// Started by Auto Download Library (nil in batches saved by older builds).
        var automatic: Bool? = nil
    }
    private nonisolated static let pendingBatchesKey = "amr.pendingDownloadBatches.v1"

    private nonisolated static func pendingBatches() -> [PendingBatch] {
        FileDefaults.shared.data(forKey: pendingBatchesKey)
            .flatMap { try? JSONDecoder().decode([PendingBatch].self, from: $0) } ?? []
    }

    private nonisolated static func storePendingBatches(_ batches: [PendingBatch]) {
        FileDefaults.shared.set(try? JSONEncoder().encode(batches), forKey: pendingBatchesKey)
    }

    private static func savePendingBatch(label: String, items: [MediaItem], automatic: Bool) -> UUID {
        let batch = PendingBatch(id: UUID(), label: label, items: items, automatic: automatic)
        storePendingBatches(pendingBatches() + [batch])
        return batch.id
    }

    private static func removePendingBatch(_ id: UUID) {
        storePendingBatches(pendingBatches().filter { $0.id != id })
    }

    // MARK: cancellation (songs removed from the library mid-download)

    private nonisolated(unsafe) static var cancelledIDs = Set<String>()
    private nonisolated static let cancelLock = NSLock()

    nonisolated static func isCancelled(_ id: String) -> Bool {
        cancelLock.lock(); defer { cancelLock.unlock() }
        return cancelledIDs.contains(id)
    }

    /// Songs left the library: stop their downloads everywhere. In-flight
    /// workers bail (and drop a file that already landed), saved batches
    /// forget them so a relaunch can't resume them, and their rings clear.
    /// Called from `DatabaseStore.deleteFromDatabase`, so every delete path
    /// gets it (deleted songs used to come back on the next launch).
    nonisolated static func cancelDownloads(ids: Set<String>) {
        guard !ids.isEmpty else { return }
        cancelLock.lock(); cancelledIDs.formUnion(ids); cancelLock.unlock()
        storePendingBatches(pendingBatches().compactMap { batch in
            let kept = batch.items.filter { !ids.contains($0.id) }
            return kept.isEmpty ? nil : PendingBatch(id: batch.id, label: batch.label, items: kept, automatic: batch.automatic)
        })
        Task { @MainActor in shared.clearJobs(ids) }
    }

    /// Back in the library (+ or a new download): downloads may run again.
    nonisolated static func uncancel(ids: [String]) {
        cancelLock.lock(); cancelledIDs.subtract(ids); cancelLock.unlock()
    }

    private func clearJobs(_ ids: Set<String>) {
        jobsLock.lock()
        for id in ids where jobs[id]?.isCompleted != true { jobs.removeValue(forKey: id) }
        jobsLock.unlock()
    }

    /// Call once at launch: finish any batch the app was killed in the middle of.
    /// shortcut: a track that was mid-transfer restarts from byte 0 (at most 4);
    /// upgrade to a `.part` file + Range resume if tracks are large.
    func resumePendingBatches() async {
        for batch in Self.pendingBatches() {
            // Auto Download's own batches only resume while the setting is on
            // (review PR #7: turning it off still resumed them on relaunch).
            if batch.automatic == true, !ModSettings.shared.autoDownloadLibrary {
                Self.removePendingBatch(batch.id)
                continue
            }
            await downloadBatch(batch.items, label: batch.label, keepLatestOnly: false,
                                resuming: batch.id, automatic: batch.automatic == true)
        }
    }

    /// Auto Download turned off: forget its saved batches so nothing resumes.
    static func discardAutomaticBatches() {
        storePendingBatches(pendingBatches().filter { $0.automatic != true })
    }

    /// Ids with a download in flight right now (not finished, not failed).
    func isDownloading(_ id: String) -> Bool {
        guard let job = state(for: id) else { return false }
        return !job.isCompleted && job.error == nil
    }

    func downloadBatch(_ items: [MediaItem],
                       resolvedURLs: [String: URL] = [:],
                       label: String,
                       refreshAfter: Bool = true,
                       keepLatestOnly: Bool = true,
                       resuming resumeID: UUID? = nil,
                       automatic: Bool = false) async {
        let filtered = keepLatestOnly ? Self.filterLatestVersions(items) : items
        // A fresh request re-enables its songs; a resumed batch skips any
        // that were deleted since it was saved. Auto Download never re-enables:
        // a song the user deleted must stay deleted (review PR #7).
        if resumeID == nil, !automatic {
            Self.uncancel(ids: filtered.map(\.id))
            AutoLibraryDownloader.allowAgain(ids: filtered.map(\.id))
        }
        let items = filtered.filter { !Self.isCancelled($0.id) }
        guard !items.isEmpty else { return }
        // Saved so a kill mid-download resumes on next launch instead of leaving a
        // half album (finished tracks are skipped by `download`).
        let batchID = resumeID ?? Self.savePendingBatch(label: label, items: items, automatic: automatic)
        // Downloading implies Add to Library (Apple's flow): every streamed
        // song joins the library BEFORE fetching, so its row exists to show
        // progress. Without this, a download started outside the library
        // added each song only as its file landed (album looked "complete"
        // with songs missing, no rings). One index read; files already
        // downloaded are skipped (their stream row would only be retired).
        let index = Self.loadRemap()
        DatabaseStore.addToLibrary(items.filter { item in
            guard item.source.isCatalogTrack || item.source.isModuleTrack else { return false }
            guard let path = index[item.id] else { return true }
            return !FileManager.default.fileExists(atPath: path)
        })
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
        if !Task.isCancelled { Self.removePendingBatch(batchID) }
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
            isExplicit: existing?.isExplicit ?? item.isExplicit,
            isrc: item.isrc ?? existing?.isrc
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
        // ".." (and ".") would escape the album folder: remote metadata
        // is not trusted input for a path component.
        if cleaned.isEmpty || cleaned == "." || cleaned == ".." { return "Untitled" }
        return String(cleaned.prefix(90))
    }
}

// MARK: - Batch-completion notification (success haptic hook)

extension Notification.Name {
    /// Posted by `OfflineDownloadManager.downloadBatch` after at least one
    /// track lands. `object` is `["label": String, "count": Int]`.
    /// ContentView observes it and fires the success haptic only when the
    /// Library tab is actually visible.
    static let AMRDownloadBatchCompleted = Notification.Name("AMRDownloadBatchCompleted")
    /// Posted by `MediaLibrary.refresh` after albums republish (or a
    /// no-change return). The player re-runs the missing-file check so a
    /// file deleted/archived under the current track flips the bar +
    /// Now Playing to the missing-song fallback immediately.
    static let AMRLibraryDidRefresh = Notification.Name("AMRLibraryDidRefresh")
    /// Posted by every successful database write (`persist`, `addToLibrary`).
    /// MediaLibrary republishes on it, so writers never call refresh by hand.
    static let AMRDatabaseDidChange = Notification.Name("AMRDatabaseDidChange")
}

