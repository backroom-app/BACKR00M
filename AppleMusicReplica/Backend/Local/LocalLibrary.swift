import AVFoundation
import Foundation

/// Local file library. Files live in the app's Documents folder (what Files
/// shows as On My iPhone → Music). Metadata is read from each file's own tags
/// via AVFoundation — never guessed from filenames.
///
/// METADATA DATABASE: every launch reads `Library Database.json` first so the
/// UI shows the last known library instantly, then a background pass only
/// re-parses files that are NEW or whose modification timestamp CHANGED since
/// the database — untouched files reuse their cached metadata without a
/// single AVFoundation read. The database is plain JSON in Documents so the
/// user can inspect and repair it. Decoded once per process into an
/// in-memory mirror (see `decodedRows`), reused by every launch path.
/// One concurrent parse result from the scan worker pool (see
/// scanIncremental) — path of the audio file + the parsed track (nil when a
/// file failed to read; it's skipped, not fatal).
private struct TrackParseResult: Sendable {
    let path: String
    let track: MediaItem?
}

enum LocalLibrary {
    enum ImportError: Error {
        case unsupportedFormat(String)
        case copyFailed
        case unreadable(String)
    }

    static let supportedExtensions: Set<String> = [
        "mp3", "m4a", "aac", "wav", "flac", "aiff", "aif", "caf",
    ]

    /// What Files shows as the app's folder (On My iPhone → Music).
    static var folder: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    /// The user-visible metadata database (also holds the search index input).
    static var databaseURL: URL {
        folder.appendingPathComponent("Library Database.json")
    }

    /// Extracted cover art, stored under Documents/Artwork so artwork URLs
    /// inside the database stay valid across launches.
    ///
    /// COVER MODEL: covers are shared PER (ALBUM, DISC) instead of one file
    /// per song. A disc whose songs all carry the same art stores ONE file —
    /// `A<album>_d<disc>_<content>.<ext>` (content = stable hash of the image
    /// bytes) — and every song on that disc references it, so an album's
    /// songs never each write their own duplicate copy. An album whose discs
    /// use different covers (e.g. 16*29) keeps one file per disc. The album
    /// view shows the art of a chosen disc (default: the first) while Now
    /// Playing keeps per-disc art, and Settings can assign any cover a disc
    /// has ever carried to any other disc (swap Disc 1's art onto Disc 2).
    /// Files whose tags carry no album keep a per-song file
    /// (`F<path>.<ext>`) since there is no album metadata to share.
    static var artworkFolder: URL {
        folder.appendingPathComponent("Artwork", isDirectory: true)
    }

    // MARK: - Artwork store & models

    /// Every distinct cover ever observed per (album, disc), so the Settings
    /// picker can keep offering a cover even after the songs that carried it
    /// were re-pointed at another one. JSON in Documents (user-inspectable).
    static var artworkRegistryURL: URL {
        folder.appendingPathComponent("Artwork Registry.json")
    }

    /// User preferences: which disc's cover is shown for an album, and
    /// per-disc assignments (disc → content id). Default = the cover most of
    /// that disc's songs carry, album view = the first disc.
    static var artworkChoicesURL: URL {
        folder.appendingPathComponent("Artwork Choices.json")
    }

    struct ArtworkCandidate: Codable, Hashable, Sendable {
        let contentID: String
        let ext: String
        let byteCount: Int
        /// Number of that disc's songs currently carrying this cover.
        var rows: Int
    }

    struct ArtworkDiscRecord: Codable, Hashable, Sendable {
        let disc: Int
        var candidates: [ArtworkCandidate]
    }

    struct ArtworkAlbumRecord: Codable, Hashable, Sendable {
        /// Grouping key: trimmed, lowercased album title.
        let key: String
        /// Display title (first seen casing).
        let title: String
        var discs: [ArtworkDiscRecord]
    }

    struct ArtworkChoices: Codable, Sendable {
        /// album key → disc whose cover the album view shows (default: 1).
        var albumViewDisc: [String: Int] = [:]
        /// album key → disc → assigned content id (nil assignment = default).
        var discAssignments: [String: [Int: String]] = [:]
    }

    /// Shared cover file for one (album, disc): `A<album>_d<disc>_<content>.<ext>`.
    private static func slotArtworkFile(key: String, disc: Int,
                                        contentID: String, ext: String) -> URL {
        artworkFolder.appendingPathComponent(
            "A\(stableHash(key))_d\(disc)_\(contentID).\(ext)")
    }

    /// True when `url` names a per-(album, disc) cover file. Older builds
    /// wrote plain per-song files (`<hash>.<ext>`, no prefix).
    private static func isSlotArtworkFile(_ url: URL) -> Bool {
        let name = url.lastPathComponent
        return name.hasPrefix("A") && name.contains("_d")
    }

    /// Pull (contentID, ext) out of a slot file name.
    private static func slotIdentity(from url: URL) -> (contentID: String, ext: String)? {
        let name = url.lastPathComponent
        let parts = name.split(separator: "_")
        guard parts.count >= 3, let last = parts.last,
              let dot = last.lastIndex(of: ".") else { return nil }
        return (String(last[..<dot]), String(last[last.index(after: dot)...]))
    }

    /// Find any artwork file that carries `contentID` (folder scan — the
    /// folder only holds dozens of files, so this is cheap) and copy its
    /// bytes into a slot file for (key, disc). Used when an assignment
    /// references a cover whose source rows now live on another disc.
    @discardableResult
    private static func materializeContent(contentID: String,
                                           into key: String, disc: Int) -> URL? {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(
            at: artworkFolder, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]
        ) else { return nil }
        for file in files {
            let name = file.lastPathComponent
            guard let dot = name.lastIndex(of: "."),
                  name[..<dot].hasSuffix("_\(contentID)") else { continue }
            guard let data = try? Data(contentsOf: file) else { continue }
            let ext = String(name[name.index(after: dot)...])
            return storeSlotArtwork(data: data, key: key, disc: disc, ext: ext)
        }
        return nil
    }

    /// Write artwork bytes as the shared file for (album, disc). The name
    /// embeds a hash of the bytes, so identical covers collapse to one file
    /// and changed covers get a new file (screens re-fetch via the new URL).
    private static func storeSlotArtwork(data: Data, key: String,
                                         disc: Int, ext: String? = nil) -> URL? {
        try? FileManager.default.createDirectory(
            at: artworkFolder, withIntermediateDirectories: true
        )
        let file = slotArtworkFile(key: key, disc: disc,
                                   contentID: stableHash(data),
                                   ext: ext ?? artworkFileExtension(for: data))
        if FileManager.default.fileExists(atPath: file.path) { return file }
        guard (try? data.write(to: file, options: .atomic)) != nil else { return nil }
        return file
    }

    /// Write artwork bytes for a file with no album tag (kept per-song since
    /// there is no album metadata to share).
    private static func storeFileArtwork(data: Data, for path: String) -> URL? {
        try? FileManager.default.createDirectory(
            at: artworkFolder, withIntermediateDirectories: true
        )
        let file = artworkFolder.appendingPathComponent(
            "F\(stableHash(path))\(artworkFileExtension(for: data))")
        if FileManager.default.fileExists(atPath: file.path) { return file }
        guard (try? data.write(to: file, options: .atomic)) != nil else { return nil }
        return file
    }

    /// MediaItem is immutable — rebuild one row with a different artwork URL.
    private static func withArtwork(_ item: MediaItem, _ url: URL?) -> MediaItem {
        MediaItem(
            id: item.id,
            title: item.title,
            artistName: item.artistName,
            albumTitle: item.albumTitle,
            albumArtistName: item.albumArtistName,
            duration: item.duration,
            artworkURL: url,
            source: item.source,
            discNumber: item.discNumber,
            trackNumber: item.trackNumber
        )
    }

    private static func artworkFileExtension(for data: Data) -> String {
        let isPNG = data.starts(with: [0x89, 0x50, 0x4E, 0x47])
        return isPNG ? ".png" : ".jpg"
    }

    /// Stable (launch-independent) FNV-1a hash — Swift's `Hasher` is randomly
    /// seeded per process, so file names derived from it would change every
    /// launch and defeat the instant-load artwork cache.
    private static func stableHash(_ string: String) -> String {
        stableHash(Array(string.utf8))
    }

    private static func stableHash(_ data: Data) -> String {
        stableHash(Array(data))
    }

    private static func stableHash(_ bytes: [UInt8]) -> String {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in bytes {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return String(hash, radix: 36)
    }

    private static func loadRegistry() -> [String: ArtworkAlbumRecord] {
        guard let data = try? Data(contentsOf: artworkRegistryURL),
              let list = try? JSONDecoder().decode([ArtworkAlbumRecord].self, from: data) else {
            return [:]
        }
        return Dictionary(uniqueKeysWithValues: list.map { ($0.key, $0) })
    }

    private static func saveRegistry(_ albums: [String: ArtworkAlbumRecord]) {
        let list = albums.values.sorted { $0.key < $1.key }
        if let data = try? JSONEncoder().encode(list) {
            try? data.write(to: artworkRegistryURL, options: .atomic)
        }
    }

    private static func loadChoices() -> ArtworkChoices {
        guard let data = try? Data(contentsOf: artworkChoicesURL),
              let choices = try? JSONDecoder().decode(ArtworkChoices.self, from: data) else {
            return ArtworkChoices()
        }
        return choices
    }

    private static func saveChoices(_ choices: ArtworkChoices) {
        if let data = try? JSONEncoder().encode(choices) {
            try? data.write(to: artworkChoicesURL, options: .atomic)
        }
    }

    /// Deterministic artwork-file key for an album — mirrors
    /// MediaLibrary.group(intoAlbums:)'s grouping key (trimmed, lowercased
    /// album title) so the cached cover matches what the grid shows. `nil`
    /// for untagged files, which keep per-song artwork.
    private static func albumArtworkKey(for item: MediaItem) -> String? {
        guard let album = item.albumTitle else { return nil }
        let key = album.trimmingCharacters(in: .whitespacesAndNewlines)
        return key.isEmpty ? nil : key.lowercased()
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

    // MARK: - Incremental scan

    /// Recursively rescans the folder, but only parses audio files that are
    /// new or whose modification time changed since the database wrote them.
    /// Rewrites the database when anything changed. Called in the background
    /// after the cached library is already on screen.
    ///
    /// `onProgress` is invoked (in small batches, as rows finish parsing) so
    /// the caller can show a library that grows as it's discovered instead of
    /// a blank grid until the last file lands — Apple-style progressive
    /// loading on a first scan or a big folder drop. Batching keeps the UI
    /// updates coarse enough not to stutter.
    static func scanIncremental(
        onProgress: @MainActor @Sendable ([MediaItem]) async -> Void = { _ in }
    ) async -> [MediaItem] {
        ensureVisibleFolder()

        // Synchronous enumerator pass (DirectoryEnumerator is unusable inside
        // async functions under Swift 6), then reuse/parse off the main
        // thread.
        let urls = audioFiles(in: folder)
        let oldEntries = loadEntries()

        var changed = false
        var byPath: [String: StoredEntry] = oldEntries
        var audioPaths = Set(urls.map(\.path))

        // 1) Drop database rows whose file no longer exists.
        for path in oldEntries.keys where !audioPaths.contains(path) {
            byPath.removeValue(forKey: path)
            changed = true
        }

        // 2) Parse only new or modified files — CONCURRENTLY with a bounded
        // worker pool, so even a full re-parse (first launch after a wipe,
        // parser-version bump, repaired DB) finishes in seconds instead of
        // minutes. Untouched files skip without a single AVFoundation read.
        var toParse: [(url: URL, modified: TimeInterval)] = []
        toParse.reserveCapacity(urls.count)
        for url in urls {
            let path = url.path
            let modified = modificationDate(of: url)
            if let entry = oldEntries[path],
               entry.version == Self.databaseVersion,
               entry.modified == modified {
                continue // untouched + current parser → reuse cached metadata
            }
            toParse.append((url, modified))
        }
        let parsed: [String: MediaItem] = await withTaskGroup(
            of: TrackParseResult.self,
            returning: [String: MediaItem].self
        ) { group in
            var results: [String: MediaItem] = [:]
            var iterator = toParse.makeIterator()
            let workers = min(max(1, toParse.count), 6)
            for _ in 0..<workers {
                guard let next = iterator.next() else { break }
                let url = next.url, path = url.path
                group.addTask {
                    let track = try? await track(for: url,
                                                 fallbackTitle: url.deletingPathExtension().lastPathComponent)
                    return TrackParseResult(path: path, track: track)
                }
            }
            var ready: [MediaItem] = []
            let batch = 8 // rows per progress callback
            while let result = await group.next() {
                if let track = result.track {
                    results[result.path] = track
                    ready.append(track)
                    if ready.count >= batch {
                        await onProgress(ready)
                        ready.removeAll(keepingCapacity: true)
                    }
                }
                if let next = iterator.next() {
                    let url = next.url, path = url.path
                    group.addTask {
                        let track = try? await track(for: url,
                                                     fallbackTitle: url.deletingPathExtension().lastPathComponent)
                        return TrackParseResult(path: path, track: track)
                    }
                }
            }
            if !ready.isEmpty { await onProgress(ready) }
            return results
        }
        var modifiedByPath: [String: TimeInterval] = [:]
        modifiedByPath.reserveCapacity(toParse.count)
        for item in toParse { modifiedByPath[item.url.path] = item.modified }
        for (path, track) in parsed {
            byPath[path] = StoredEntry(modified: modifiedByPath[path] ?? 0,
                                      item: track, version: Self.databaseVersion)
            changed = true
        }

        // 3) Album artwork: one shared cover per (album, disc). Freshly
        // parsed art is authoritative, rows are collapsed onto each disc's
        // chosen cover (user assignment, or the cover most of its songs
        // carry), and the Registry/choices files are refreshed.
        if reconcileArtwork(&byPath) {
            changed = true
        }

        if changed || oldEntries.isEmpty {
            if persist(entries: byPath) {
                // Drop extracted files nothing references anymore: per-song
                // duplicates from older builds, superseded covers, rows
                // deleted from the DB. The Registry's candidate covers stay.
                removeUnreferencedArtwork(referenced: artworkKeepSet(entries: byPath))
            }
        }
        return byPath.values.map(\.item)
    }

    private static func loadEntries() -> [String: StoredEntry] {
        if decodedRows == nil {
            guard let data = try? Data(contentsOf: databaseURL),
                  let entries = try? JSONDecoder().decode([StoredEntry].self, from: data) else {
                decodedRows = []
                return [:]
            }
            decodedRows = entries
        }
        // Key by raw file path (matches the enumerator), not the prefixed id.
        return Dictionary(uniqueKeysWithValues: decodedRows!.compactMap { entry in
            if case .localFile(let url) = entry.item.source {
                return (url.path, entry)
            }
            return nil
        })
    }

    @discardableResult
    private static func persist(entries: [String: StoredEntry]) -> Bool {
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

    /// Files that must not be deleted: every artwork URL the database rows
    /// reference, plus every candidate cover the Registry keeps so Settings
    /// can still offer it (even after all its songs were re-pointed away).
    private static func artworkKeepSet(entries: [String: StoredEntry]) -> Set<URL> {
        var keep = Set(entries.values.compactMap { $0.item.artworkURL })
        for album in loadRegistry().values {
            for disc in album.discs {
                for candidate in disc.candidates {
                    keep.insert(slotArtworkFile(key: album.key, disc: disc.disc,
                                                contentID: candidate.contentID,
                                                ext: candidate.ext))
                }
            }
        }
        return keep
    }

    /// Delete extracted artwork files nothing references — this is what
    /// reclaims the per-song duplicate storage from older builds and
    /// superseded album covers after a retag.
    private static func removeUnreferencedArtwork(referenced: Set<URL>) {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(
            at: artworkFolder, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]
        ) else { return }
        let keep = Set(referenced.map { $0.standardizedFileURL.path })
        for file in files where !keep.contains(file.standardizedFileURL.path) {
            try? fm.removeItem(at: file)
        }
    }

    // MARK: - Artwork reconcile (one shared cover per album × disc)

    /// Core artwork pass, run after every scan:
    /// 1. Groups rows by (album, disc). Legacy per-song artwork files from
    ///    older builds are read once and promoted into the disc's shared file.
    /// 2. Picks each disc's cover: the user's assignment for that disc, or
    ///    the cover most of its rows carry (ties → larger bytes, then
    ///    lexicographically earlier content id).
    /// 3. Points every row of the disc at that file (rows with no embedded
    ///    art adopt the disc cover too).
    /// 4. Refreshes the Registry: every distinct cover ever seen on a disc
    ///    stays listed (and its file kept) so Settings can offer it.
    /// Returns true when any database row's artwork URL changed.
    private static func reconcileArtwork(_ entries: inout [String: StoredEntry]) -> Bool {
        let choices = loadChoices()
        var registry = loadRegistry()
        var didChange = false
        var registryChanged = false

        var byAlbum: [String: [Int: [String]]] = [:]
        for (path, entry) in entries {
            guard let key = albumArtworkKey(for: entry.item) else { continue }
            let disc = entry.item.discNumber ?? 1
            byAlbum[key, default: [:]][disc, default: []].append(path)
        }

        for albumKey in byAlbum.keys.sorted() {
            let discs = byAlbum[albumKey]!
            let title = entries[discs.values.flatMap { $0 }.min() ?? ""]?.item.albumTitle
                ?? albumKey
            if registry[albumKey] == nil {
                registry[albumKey] = ArtworkAlbumRecord(key: albumKey, title: title, discs: [])
                registryChanged = true
            }

            for disc in discs.keys.sorted() {
                let paths = discs[disc]!.sorted()

                // What cover does each row currently reference? Legacy
                // per-song files are promoted to the disc's shared slot file.
                var byContent: [String: (ext: String, bytes: Int, count: Int)] = [:]
                for path in paths {
                    var url = entries[path]!.item.artworkURL
                    if let legacy = url, !isSlotArtworkFile(legacy),
                       let data = try? Data(contentsOf: legacy) {
                        url = storeSlotArtwork(data: data, key: albumKey, disc: disc)
                    }
                    guard let finalURL = url, let identity = slotIdentity(from: finalURL)
                    else { continue }
                    if byContent[identity.contentID] == nil {
                        let bytes = (try? finalURL.resourceValues(forKeys: [.fileSizeKey]))?.fileSize ?? 0
                        byContent[identity.contentID] = (identity.ext, bytes, 1)
                    } else {
                        byContent[identity.contentID]!.count += 1
                    }
                }

                // Target cover: the user's assignment, else the most common.
                var targetID: String?
                if let assigned = choices.discAssignments[albumKey]?[disc] {
                    targetID = assigned
                } else if !byContent.isEmpty {
                    targetID = byContent.max { a, b in
                        if a.value.count != b.value.count { return a.value.count < b.value.count }
                        if a.value.bytes != b.value.bytes { return a.value.bytes < b.value.bytes }
                        return a.key > b.key
                    }!.key
                }

                // Resolve the target file. An assignment can reference a cover
                // whose songs now live on another disc — copy it over.
                var targetURL: URL?
                if let id = targetID {
                    let ext = byContent[id]?.ext ?? registryExtension(id, in: registry)
                    if let ext {
                        let url = slotArtworkFile(key: albumKey, disc: disc,
                                                  contentID: id, ext: ext)
                        if FileManager.default.fileExists(atPath: url.path) {
                            targetURL = url
                        } else {
                            targetURL = materializeContent(contentID: id, into: albumKey, disc: disc)
                        }
                    }
                }

                // Point every row of the disc at the target cover.
                for path in paths {
                    let entry = entries[path]!
                    guard entry.item.artworkURL != targetURL else { continue }
                    entries[path] = StoredEntry(
                        modified: entry.modified,
                        item: withArtwork(entry.item, targetURL),
                        version: entry.version
                    )
                    didChange = true
                }

                // Registry: keep every distinct cover this disc has ever
                // carried (new contents join, old ones stay selectable).
                let existing = registry[albumKey]!.discs
                    .first { $0.disc == disc }?.candidates ?? []
                var seen = Set(existing.map { $0.contentID })
                var candidates = existing
                for (id, meta) in byContent where !seen.contains(id) {
                    candidates.append(ArtworkCandidate(contentID: id, ext: meta.ext,
                                                       byteCount: meta.bytes,
                                                       rows: meta.count))
                    seen.insert(id)
                }
                let refreshed = candidates.map { candidate in
                    var copy = candidate
                    copy.rows = byContent[candidate.contentID]?.count ?? 0
                    return copy
                }
                if refreshed != candidates { registryChanged = true }

                var albumDiscs = registry[albumKey]!.discs
                if let index = albumDiscs.firstIndex(where: { $0.disc == disc }) {
                    if albumDiscs[index].candidates != refreshed { registryChanged = true }
                    albumDiscs[index].candidates = refreshed
                } else {
                    albumDiscs.append(ArtworkDiscRecord(disc: disc, candidates: refreshed))
                    registryChanged = true
                }
                registry[albumKey]!.discs = albumDiscs
            }
        }

        if registryChanged { saveRegistry(registry) }
        return didChange
    }

    private static func registryExtension(_ contentID: String,
                                          in registry: [String: ArtworkAlbumRecord]) -> String? {
        for album in registry.values {
            for disc in album.discs {
                if let candidate = disc.candidates.first(where: { $0.contentID == contentID }) {
                    return candidate.ext
                }
            }
        }
        return nil
    }

    // MARK: - Artwork choices (Settings + album view)

    /// Stable artwork/grouping key for an album title — mirrors
    /// MediaLibrary's grouping (trimmed, lowercased album title).
    static func albumKey(title: String) -> String {
        title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    /// Re-run the artwork pass over the persisted rows (after a choice
    /// changed) and rewrite the database. Returns true when rows moved.
    @discardableResult
    static func applyArtworkPass() -> Bool {
        var entries = loadEntries()
        guard !entries.isEmpty else { return false }
        let changed = reconcileArtwork(&entries)
        if changed { persist(entries: entries) }
        removeUnreferencedArtwork(referenced: artworkKeepSet(entries: entries))
        return changed
    }

    /// Assign one specific cover to a disc of an album (`nil` = automatic:
    /// the cover most of that disc's songs carry). Re-points the disc's rows
    /// and rewrites the database + artwork files.
    @discardableResult
    static func chooseDiscArtwork(albumKey: String, disc: Int, contentID: String?) -> Bool {
        var choices = loadChoices()
        if let contentID {
            choices.discAssignments[albumKey, default: [:]][disc] = contentID
        } else {
            choices.discAssignments[albumKey]?[disc] = nil
            if choices.discAssignments[albumKey]?.isEmpty == true {
                choices.discAssignments[albumKey] = nil
            }
        }
        saveChoices(choices)
        return applyArtworkPass()
    }

    /// Which disc's cover the Library grid + album view show (default: disc 1,
    /// the first disc). Now Playing keeps per-disc covers regardless.
    static func albumViewDisc(for albumKey: String) -> Int {
        loadChoices().albumViewDisc[albumKey] ?? 1
    }

    static func setAlbumViewDisc(albumKey: String, disc: Int) {
        var choices = loadChoices()
        if disc > 1 {
            choices.albumViewDisc[albumKey] = disc
        } else {
            choices.albumViewDisc[albumKey] = nil
        }
        saveChoices(choices)
    }

    // MARK: - Settings model

    struct ArtworkOption: Identifiable, Hashable, Sendable {
        var id: String { contentID }
        let contentID: String
        let fileURL: URL?
        let byteCount: Int
        let rows: Int
    }

    struct DiscArtworkOptions: Identifiable, Hashable, Sendable {
        var id: Int { disc }
        let disc: Int
        /// Cover currently applied to this disc (assignment or most common).
        let currentContentID: String?
        /// Non-nil when the user pinned a cover (vs. the automatic default).
        let assignedContentID: String?
        let options: [ArtworkOption]
    }

    struct AlbumArtworkOptions: Identifiable, Hashable, Sendable {
        var id: String { key }
        let key: String
        let title: String
        let albumViewDisc: Int
        let discs: [DiscArtworkOptions]

        /// Worth showing in Settings: more than one disc, or a disc with
        /// more than one cover to pick from.
        var hasChoices: Bool {
            discs.contains { $0.options.count > 1 } || discs.count > 1
        }
    }

    /// Everything the Settings pickers need, computed from the database rows
    /// + Registry + choices (no audio reads, no artwork folder scans).
    static func artworkChoicesModel() -> [AlbumArtworkOptions] {
        let entries = loadEntries()
        let registry = loadRegistry()
        let choices = loadChoices()

        // Rows grouped by album/disc: which content each carries now.
        var rowsByDisc: [String: [Int: [String: Int]]] = [:]
        for entry in entries.values {
            guard let key = albumArtworkKey(for: entry.item) else { continue }
            let disc = entry.item.discNumber ?? 1
            guard let identity = entry.item.artworkURL.flatMap({ slotIdentity(from: $0) }) else { continue }
            rowsByDisc[key, default: [:]][disc, default: [:]][identity.contentID, default: 0] += 1
        }

        var albums: [AlbumArtworkOptions] = []
        for albumKey in registry.keys.sorted() {
            guard let record = registry[albumKey] else { continue }
            let discRows = rowsByDisc[albumKey] ?? [:]
            let discs: [DiscArtworkOptions] = record.discs
                .sorted { $0.disc < $1.disc }
                .map { discRecord in
                    let assignment = choices.discAssignments[albumKey]?[discRecord.disc]
                    let liveRows = discRows[discRecord.disc] ?? [:]
                    let majorityID = liveRows.max { $0.value < $1.value }?.key
                    let options = discRecord.candidates
                        .sorted { lhs, rhs in
                            if lhs.rows != rhs.rows { return lhs.rows > rhs.rows }
                            return lhs.contentID < rhs.contentID
                        }
                        .map { candidate in
                            let url = slotArtworkFile(key: albumKey, disc: discRecord.disc,
                                                      contentID: candidate.contentID,
                                                      ext: candidate.ext)
                            return ArtworkOption(contentID: candidate.contentID,
                                                 fileURL: FileManager.default.fileExists(atPath: url.path)
                                                     ? url : nil,
                                                 byteCount: candidate.byteCount,
                                                 rows: liveRows[candidate.contentID] ?? candidate.rows)
                        }
                    return DiscArtworkOptions(disc: discRecord.disc,
                                              currentContentID: assignment ?? majorityID,
                                              assignedContentID: assignment,
                                              options: options)
                }
            albums.append(AlbumArtworkOptions(key: record.key,
                                              title: record.title,
                                              albumViewDisc: choices.albumViewDisc[albumKey] ?? 1,
                                              discs: discs))
        }
        return albums
    }

    private static func modificationDate(of url: URL) -> TimeInterval {
        let values = try? url.resourceValues(forKeys: [.contentModificationDateKey])
        return values?.contentModificationDate?.timeIntervalSinceReferenceDate ?? 0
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
        try? fm.removeItem(at: artworkFolder)
    }

    // MARK: - Folder visibility

    /// Files hides the app's Documents folder entirely while it is empty, so
    /// seeding this marker at launch is what makes "Music" show up under
    /// On My iPhone. The Artwork subfolder is also created here (not lazily
    /// on first cover extraction) so the album-art cache is always visible.
    static func ensureVisibleFolder() {
        let fm = FileManager.default
        try? fm.createDirectory(at: artworkFolder, withIntermediateDirectories: true)
        let marker = folder.appendingPathComponent("Add music here.txt")
        guard !fm.fileExists(atPath: marker.path) else { return }
        let text = """
        Add music to Music

        Drag audio files (mp3, m4a, aac, wav, flac, aiff) into this folder.
        They appear in the app's Library tab automatically.

        Data files you can inspect/repair:
        - Library Database.json   (album/song metadata cache)
        - Scrobble Queue.json     (Last.fm scrobbles waiting to send)
        - Artwork/                (album cover art extracted from your files)
        """
        try? text.write(to: marker, atomically: true, encoding: .utf8)
    }

    // MARK: - Import

    /// Copy a picked/dropped file into the sandbox and parse its tags.
    @discardableResult
    static func importFile(from sourceURL: URL) async throws -> MediaItem {
        let ext = sourceURL.pathExtension.lowercased()
        guard supportedExtensions.contains(ext) else {
            throw ImportError.unsupportedFormat(sourceURL.lastPathComponent)
        }

        let needsScope = sourceURL.startAccessingSecurityScopedResource()
        defer { if needsScope { sourceURL.stopAccessingSecurityScopedResource() } }

        let destination = folder.appendingPathComponent(sourceURL.lastPathComponent)
        if sourceURL != destination {
            if FileManager.default.fileExists(atPath: destination.path) {
                try? FileManager.default.removeItem(at: destination) // re-import = replace
            }
            do {
                try FileManager.default.copyItem(at: sourceURL, to: destination)
            } catch {
                throw ImportError.copyFailed
            }
        }
        return try await track(for: destination,
                               fallbackTitle: sourceURL.deletingPathExtension().lastPathComponent)
    }

    /// Recursively list supported audio files under a folder (synchronous:
    /// `DirectoryEnumerator` is unusable inside async functions under
    /// Swift 6 strict concurrency).
    private static func audioFiles(in folder: URL) -> [URL] {
        guard let enumerator = FileManager.default.enumerator(
            at: folder,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else { return [] }
        var urls: [URL] = []
        for case let url as URL in enumerator
        where supportedExtensions.contains(url.pathExtension.lowercased()) {
            urls.append(url)
        }
        return urls
    }

    // MARK: - Tag reading

    static func track(for url: URL, fallbackTitle: String) async throws -> MediaItem {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration).seconds

        // Common metadata (works across m4a/mp3/flac).
        var title: String?
        var artist: String?
        var album: String?
        var artworkData: Data?
        let common = try await asset.load(.commonMetadata)
        for item in common {
            guard let key = item.commonKey else { continue }
            switch key {
            case .commonKeyTitle: title = try await item.load(.stringValue)
            case .commonKeyArtist: artist = try await item.load(.stringValue)
            case .commonKeyAlbumName: album = try await item.load(.stringValue)
            case .commonKeyArtwork: artworkData = try await item.load(.dataValue)
            default: break
            }
        }

        // Format-specific keys: album artist, track & disc numbers. ID3 files
        // (mp3) expose them under .id3Metadata, m4a under .iTunesMetadata —
        // scan both and keep the first value found. The identifier schemes
        // differ per format and don't map to the common keys:
        //   mp3 ID3:   TRCK (track), TPOS (disc)            → "id3/trck", "id3/tpos"
        //   m4a AAC:   trkn / disk 4CCs                     → "itsk/trkn", "itsk/disk"
        //   FLAC/ogg:  Vorbis comments TRACKNUMBER/DISCNUMBER
        // Match on all of them (lowercased substring) — a matcher written for
        // one format silently misses the others ("disk" is not "disc", and
        // ID3's keys aren't the full words).
        var albumArtist: String?
        var trackNumber: Int?
        var discNumber: Int?
        let itunes = try? await asset.loadMetadata(for: .iTunesMetadata)
        let id3 = try? await asset.loadMetadata(for: .id3Metadata)
        for item in (itunes ?? []) + (id3 ?? []) {
            guard let identifier = item.identifier?.rawValue.lowercased() else { continue }
            if albumArtist == nil,
               identifier == AVMetadataIdentifier.iTunesMetadataAlbumArtist.rawValue.lowercased()
                || identifier.contains("albumartist")
                || identifier.contains("tpe2") {
                albumArtist = try? await item.load(.stringValue)
            }
            if trackNumber == nil,
               identifier.contains("trck") || identifier.contains("trkn")
                || identifier.contains("tracknumber") {
                trackNumber = await number(from: item)
            }
            if discNumber == nil,
               identifier.contains("tpos") || identifier.contains("disk")
                || identifier.contains("disc") { // "discnumber" (vorbis) etc.
                discNumber = await number(from: item)
            }
        }

        // Cache artwork to a file so domain MediaItems can carry a plain URL:
        // one shared file per (album, disc) — keyed by the disc tag when
        // present so multi-disc albums with per-disc covers keep them.
        var artworkURL: URL?
        if let artworkData, let album = trimmed(album) {
            artworkURL = storeSlotArtwork(
                data: artworkData,
                key: album.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                disc: discNumber ?? 1
            )
        } else if let artworkData {
            artworkURL = storeFileArtwork(data: artworkData, for: url.path)
        }

        return MediaItem(
            id: "local.\(url.path)",
            title: trimmed(title) ?? fallbackTitle,
            artistName: trimmed(artist) ?? "",
            albumTitle: trimmed(album),
            albumArtistName: trimmed(albumArtist),
            duration: duration.isFinite ? duration : nil,
            artworkURL: artworkURL,
            source: .localFile(fileURL: url),
            discNumber: discNumber,
            trackNumber: trackNumber
        )
    }

    private static func number(from item: AVMetadataItem) async -> Int? {
        if let numberValue = try? await item.load(.numberValue) {
            return numberValue.intValue
        }
        if let string = try? await item.load(.stringValue) {
            // "1/19", "1 of 2", "05", or a raw description like "<0000000a ...>"
            let first = string.split(whereSeparator: { $0 == "/" || $0 == " " }).first
            if let value = first.flatMap({ Int($0) }) {
                return value
            }
        }
        // iTunes m4a packs trkn/disk as NSData (no string/number value):
        // 00 00 <track BE> <total BE> … — e.g. <0000000a 00140000> = 10/20.
        // (Apple docs + StackOverflow 10292913: dataValue is all you get.)
        if let data = try? await item.load(.dataValue), data.count >= 4 {
            let bytes = [UInt8](data)
            let value = Int(bytes[2]) << 8 | Int(bytes[3])
            if value > 0 {
                return value
            }
        }
        return nil
    }

    private static func trimmed(_ value: String?) -> String? {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines)
        return (trimmed?.isEmpty ?? true) ? nil : trimmed
    }
}
