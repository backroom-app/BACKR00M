import Foundation

/// Owns everything about album cover art: extracting bytes into shared files,
/// the (album × disc) reconcile pass that points rows at one cover per disc,
/// the Registry of every cover a disc has ever carried, and the user choices
/// (album-view disc + per-disc assignments) that Settings manipulates.
///
/// COVER MODEL: covers are shared PER (ALBUM, DISC) instead of one file per
/// song. A disc whose songs all carry the same art stores ONE file —
/// `A<album>_d<disc>_<content>.<ext>` (content = stable hash of the image
/// bytes) — and every song on that disc references it, so an album's songs
/// never each write their own duplicate copy. An album whose discs use
/// different covers (e.g. 16*29) keeps one file per disc. The album view
/// shows the art of a chosen disc (default: the first) while Now Playing
/// keeps per-disc art, and Settings can assign any cover a disc has ever
/// carried to any other disc (swap Disc 1's art onto Disc 2). Files whose
/// tags carry no album keep a per-song file (`F<path>.<ext>`) since there is
/// no album metadata to share.
enum ArtworkStore {
    /// Extracted cover art, stored under Documents/Artwork so artwork URLs
    /// inside the database stay valid across launches.
    static var artworkFolder: URL {
        DatabaseStore.folder.appendingPathComponent("Artwork", isDirectory: true)
    }

    /// Every distinct cover ever observed per (album, disc), so the Settings
    /// picker can keep offering a cover even after the songs that carried it
    /// were re-pointed at another one. JSON in Documents (user-inspectable).
    static var artworkRegistryURL: URL {
        DatabaseStore.folder.appendingPathComponent("Artwork Registry.json")
    }

    /// User preferences: which disc's cover is shown for an album, and
    /// per-disc assignments (disc → content id). Default = the cover most of
    /// that disc's songs carry, album view = the first disc.
    static var artworkChoicesURL: URL {
        DatabaseStore.folder.appendingPathComponent("Artwork Choices.json")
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

    /// Shared cover file for one (album, disc): `<Album> - Disc <n> - <content>.<ext>`
    /// (older builds: `A<album hash>_d<disc>_<content>.<ext>`, still read).
    private static func slotArtworkFile(key: String, disc: Int,
                                        contentID: String, ext: String) -> URL {
        artworkFolder.appendingPathComponent(
            "\(fileTitle(key)) - Disc \(disc) - \(contentID).\(ext)")
    }

    /// Album title for a file name. The key is lowercased, so words are
    /// capitalised again (shortcut: "NOT LIKE US" becomes "Not Like Us").
    private static func fileTitle(_ key: String) -> String {
        let title = key.split(separator: "\0", maxSplits: 1, omittingEmptySubsequences: false).first.map(String.init) ?? key
        let bad = CharacterSet(charactersIn: "/\\:?*\"<>|").union(.controlCharacters)
        let clean = title.components(separatedBy: bad).joined(separator: "-")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return clean.isEmpty ? "Album" : String(clean.prefix(80)).capitalized
    }

    /// True when `url` names a per-(album, disc) cover file (new or old
    /// naming). Older builds wrote plain per-song files (`<hash>.<ext>`).
    private static func isSlotArtworkFile(_ url: URL) -> Bool {
        let name = url.lastPathComponent
        return name.contains(" - Disc ") || (name.hasPrefix("A") && name.contains("_d"))
    }

    /// Pull (contentID, ext) out of a slot file name (either naming).
    private static func slotIdentity(from url: URL) -> (contentID: String, ext: String)? {
        let name = url.lastPathComponent
        guard let dot = name.lastIndex(of: ".") else { return nil }
        let stem = name[..<dot], ext = String(name[name.index(after: dot)...])
        if let r = stem.range(of: " - ", options: .backwards), stem.contains(" - Disc ") {
            return (String(stem[r.upperBound...]), ext)
        }
        let parts = name.split(separator: "_")
        guard parts.count >= 3, let last = parts.last,
              let d = last.lastIndex(of: ".") else { return nil }
        return (String(last[..<d]), String(last[last.index(after: d)...]))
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
                  (name[..<dot].hasSuffix("_\(contentID)") || name[..<dot].hasSuffix(" - \(contentID)")) else { continue }
            guard let data = try? Data(contentsOf: file) else { continue }
            let ext = String(name[name.index(after: dot)...])
            return storeSlotArtwork(data: data, key: key, disc: disc, ext: ext)
        }
        return nil
    }

    /// Write artwork bytes as the shared file for (album, disc). The name
    /// embeds a hash of the bytes, so identical covers collapse to one file
    /// and changed covers get a new file (screens re-fetch via the new URL).
    /// Internal: LibraryScanner caches freshly parsed art through here.
    @discardableResult
    static func storeSlotArtwork(data: Data, key: String,
                                 disc: Int, ext: String? = nil) -> URL? {
        try? FileManager.default.createDirectory(
            at: artworkFolder, withIntermediateDirectories: true
        )
        // A disc below 1 is "no disc": it shares the first disc's slot so a
        // 0-tagged file can never create a second cover for the album.
        let file = slotArtworkFile(key: key, disc: max(1, disc),
                                   contentID: stableHash(data),
                                   // artworkFileExtension includes the dot; the slot name adds its own
                                   // (a double dot made "<id>." a second content id for the same bytes).
                                   ext: ext ?? String(artworkFileExtension(for: data).dropFirst()))
        if FileManager.default.fileExists(atPath: file.path) { return file }
        guard (try? data.write(to: file, options: .atomic)) != nil else { return nil }
        return file
    }

    /// Write artwork bytes for a file with no album tag (kept per-song since
    /// there is no album metadata to share). Internal: LibraryScanner caches
    /// untagged files' art through here.
    @discardableResult
    static func storeFileArtwork(data: Data, for path: String) -> URL? {
        try? FileManager.default.createDirectory(
            at: artworkFolder, withIntermediateDirectories: true
        )
        let file = artworkFolder.appendingPathComponent(
            "F\(stableHash(path))\(artworkFileExtension(for: data))")
        if FileManager.default.fileExists(atPath: file.path) { return file }
        guard (try? data.write(to: file, options: .atomic)) != nil else { return nil }
        return file
    }

    /// Container-proof artwork URL. Absolute file URLs rot whenever iOS hands
    /// the app a new data container (every reinstall while developing, device
    /// restores): the slot file still sits under the same name in the live
    /// Artwork folder, but the persisted row still names the dead container —
    /// and the scan only rewrites rows when it persists, so the dead path sat
    /// in the DB and the art placeholdered forever (Pink Tape, device-proven:
    /// three containers across Tag Overrides, art pointing at the oldest).
    /// Rebase by basename onto the live folder. Remote URLs and healthy file
    /// URLs pass through untouched; a file missing everywhere keeps its URL
    /// (callers already treat that as "no art").
    static func rebasedArtworkURL(_ url: URL?) -> URL? {
        guard let url else { return nil }
        guard url.isFileURL else { return url }
        if FileManager.default.fileExists(atPath: url.path) { return url }
        let name = url.lastPathComponent
        guard !name.isEmpty else { return nil }
        let live = artworkFolder.appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: live.path) { return live }
        return url
    }

    /// Remote cover bytes with retries (transient blips, not permanent loss).
    /// `ArtworkCache.fetch` is private to the memory cache; this is the
    /// disk-persist path's own fetch (add-to-library, download repair).
    static func fetchRemoteArtwork(from url: URL) async -> Data? {
        for attempt in 0..<3 {
            if attempt > 0 {
                try? await Task.sleep(nanoseconds: 400_000_000)
            }
            if let (data, response) = try? await URLSession.shared.data(from: url),
               !data.isEmpty {
                if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
                    continue
                }
                return data
            }
        }
        return nil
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

    // The Registry and Choices JSON are tiny, but they are read on every
    // grouping pass, every reconcile, and once per album for the album-view
    // disc — hundreds to hundreds-of-thousands of file reads + decodes on a
    // large library. Cache both in memory (guarded: main actor and the scan
    // pool both touch them) and keep the cache authoritative in the writers.
    private static let prefsLock = NSLock()
    private static nonisolated(unsafe) var registryCache: [String: ArtworkAlbumRecord]?
    private static nonisolated(unsafe) var choicesCache: ArtworkChoices?

    private static func loadRegistry() -> [String: ArtworkAlbumRecord] {
        prefsLock.lock(); defer { prefsLock.unlock() }
        if let registryCache { return registryCache }
        guard let data = try? Data(contentsOf: artworkRegistryURL),
              let list = try? JSONDecoder().decode([ArtworkAlbumRecord].self, from: data) else {
            registryCache = [:]
            return [:]
        }
        let keyed = Dictionary(uniqueKeysWithValues: list.map { ($0.key, $0) })
        registryCache = keyed
        return keyed
    }

    private static func saveRegistry(_ albums: [String: ArtworkAlbumRecord]) {
        prefsLock.lock()
        registryCache = albums
        prefsLock.unlock()
        let list = albums.values.sorted { $0.key < $1.key }
        if let data = try? JSONEncoder().encode(list) {
            try? AppDataRegistry.write(data, to: artworkRegistryURL)
        }
    }

    private static func loadChoices() -> ArtworkChoices {
        prefsLock.lock(); defer { prefsLock.unlock() }
        if let choicesCache { return choicesCache }
        guard let data = try? Data(contentsOf: artworkChoicesURL),
              let choices = try? JSONDecoder().decode(ArtworkChoices.self, from: data) else {
            choicesCache = ArtworkChoices()
            return ArtworkChoices()
        }
        choicesCache = choices
        return choices
    }

    private static func saveChoices(_ choices: ArtworkChoices) {
        prefsLock.lock()
        choicesCache = choices
        prefsLock.unlock()
        if let data = try? JSONEncoder().encode(choices) {
            try? AppDataRegistry.write(data, to: artworkChoicesURL)
        }
    }

    /// Single source of truth for how a track groups into an album — used by
    /// BOTH MediaLibrary's grid grouping AND the artwork slot keys, so cached
    /// covers always line up with what the grid shows. Albums are keyed by
    /// ALBUM TITLE plus ARTIST (title alone merged Queen's and ABBA's
    /// "Greatest Hits" into one album with one cover). The artist half is
    /// the album artist with feat-credits stripped ("Artist feat. Guest"
    /// → "artist"), falling back to the curated folder artist, then the
    /// track artist; with none of those it is title-only so untagged
    /// compilations still collapse. `nil` for untagged tracks, which keep
    /// per-song artwork (and land in the grid's "Unknown Album" bucket).
    static func albumKey(for item: MediaItem) -> String? {
        guard let album = item.albumTitle else { return nil }
        let title = album.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return nil }
        let artist = normalizedKeyArtist(for: item)
        guard !artist.isEmpty else { return title.lowercased() }
        return title.lowercased() + "\0" + artist
    }

    /// The artist half of the album key. Feat-credits never split an album
    /// ("Artist" vs "Artist feat. Guest" pressings collapse); different
    /// artists never share one.
    nonisolated static func normalizedKeyArtist(for item: MediaItem) -> String {
        let raw = item.albumArtistName
            ?? folderKeyArtist(for: item)
            ?? item.artistName
        // Strip a trailing feat/ft/featuring credit (suffix or
        // parenthesized) — "&" and "with" are left alone, they name
        // real duos. Case-insensitive, trailing separators trimmed.
        let stripped = raw.replacingOccurrences(
            of: #"[\s\(\[]*(feat\.?|ft\.?|featuring)\s+[^\]\)]+[\]\)]?\s*$"#,
            with: "", options: [.regularExpression, .caseInsensitive])
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: ",;-/\\"))
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return ArtistCredits.primary(stripped.isEmpty ? raw : stripped).lowercased()
    }

    /// Curated-folder artist for the key (`Artist/Album/` depth only —
    /// shallower files keep tag-wins). Nil outside the library, so unit
    /// fixtures at /tmp never inherit a fake artist.
    private static func folderKeyArtist(for item: MediaItem) -> String? {
        guard let url = item.localFileURL,
              url.path.hasPrefix(DatabaseStore.folder.path) else { return nil }
        let albumFolder = url.deletingLastPathComponent()
        guard albumFolder.path != DatabaseStore.folder.path else { return nil }
        let artistFolder = albumFolder.deletingLastPathComponent()
        guard artistFolder.path != DatabaseStore.folder.path else { return nil }
        let name = artistFolder.lastPathComponent.trimmingCharacters(
            in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : name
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
    /// Returns true when any database row's artwork URL changed. Internal:
    /// LibraryScanner runs this after every scan.
    static func reconcileArtwork(_ entries: inout [String: DatabaseStore.StoredEntry]) -> Bool {
        let t0 = CFAbsoluteTimeGetCurrent()
        defer {
            print("[Perf] reconcileArtwork \(entries.count) rows in \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
        }
        let choices = loadChoices()
        var registry = loadRegistry()
        var didChange = false
        var registryChanged = false

        var byAlbum: [String: [Int: [String]]] = [:]
        for (path, entry) in entries {
            guard let key = albumKey(for: entry.item) else { continue }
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
                // Legacy title-only assignments (pre-composite keys) are
                // honored on read, never written.
                var targetID: String?
                if let assigned = choices.discAssignments[albumKey]?[disc]
                    ?? choices.discAssignments[Self.albumKey(title: title)]?[disc] {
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
                func resolve(_ id: String) -> URL? {
                    guard let ext = byContent[id]?.ext ?? registryExtension(id, in: registry)
                    else { return nil }
                    let url = slotArtworkFile(key: albumKey, disc: disc, contentID: id, ext: ext)
                    if FileManager.default.fileExists(atPath: url.path) { return url }
                    return materializeContent(contentID: id, into: albumKey, disc: disc)
                }
                var targetURL = targetID.flatMap(resolve)
                // No row carries art (files re-downloaded or retagged without an
                // embedded cover): keep the disc's known cover instead of wiping
                // every row to nil (Pink Tape lost its cover in every view this way).
                if targetURL == nil {
                    targetURL = registry[albumKey]?.discs.first { $0.disc == disc }?.candidates
                        .sorted { $0.byteCount > $1.byteCount }
                        .lazy.compactMap { resolve($0.contentID) }.first
                }

                // Point every row of the disc at the target cover.
                for path in paths {
                    let entry = entries[path]!
                    guard entry.item.artworkURL != targetURL else { continue }
                    entries[path] = DatabaseStore.StoredEntry(
                        modified: entry.modified,
                        item: entry.item.withArtwork(targetURL),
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

        let live = RegistryPrune.keepingLive(registry, liveKeys: Set(byAlbum.keys))
        if live.count != registry.count {
            registry = live
            registryChanged = true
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

    /// Stable artwork/grouping key for an album title + artist — mirrors
    /// MediaLibrary's grouping. The single-arg title-only form survives for
    /// one purpose: reading user choices written before keys carried the
    /// artist half (lookup fallback, never written).
    static func albumKey(title: String, artist: String) -> String {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let a = artist.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return a.isEmpty ? t : t + "\0" + a
    }
    static func albumKey(title: String) -> String {
        title.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    /// Re-run the artwork pass over the persisted rows (after a choice
    /// changed) and rewrite the database. Returns true when rows moved.
    @discardableResult
    static func applyArtworkPass() -> Bool {
        var entries = DatabaseStore.loadEntries()
        guard !entries.isEmpty else { return false }
        let changed = reconcileArtwork(&entries)
        if changed { DatabaseStore.persist(entries: entries) }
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

    /// The whole album-view disc map in one read — the grouping pass asks per
    /// album, and re-reading + re-decoding the JSON for every album is the
    /// dominant cost on a large library.
    static func albumViewDiscs() -> [String: Int] {
        loadChoices().albumViewDisc
    }

    static func setAlbumViewDisc(albumKey: String, disc: Int) {
        var choices = loadChoices()
        if disc > 1 {
            choices.albumViewDisc[albumKey] = disc
        } else {
            choices.albumViewDisc[albumKey] = nil
        }
        saveChoices(choices)
        DispatchQueue.main.async { NotificationCenter.default.post(name: .AMRDatabaseDidChange, object: nil) }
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
        let entries = DatabaseStore.loadEntries()
        let registry = loadRegistry()
        let choices = loadChoices()

        // Rows grouped by album/disc: which content each carries now.
        var rowsByDisc: [String: [Int: [String: Int]]] = [:]
        for entry in entries.values {
            guard let key = albumKey(for: entry.item) else { continue }
            let disc = entry.item.discNumber ?? 1
            guard let identity = entry.item.artworkURL.flatMap({ slotIdentity(from: $0) }) else { continue }
            rowsByDisc[key, default: [:]][disc, default: [:]][identity.contentID, default: 0] += 1
        }

        var albums: [AlbumArtworkOptions] = []
        for albumKey in registry.keys.sorted() {
            guard let record = registry[albumKey],
                  let discRows = rowsByDisc[albumKey], !discRows.isEmpty else { continue }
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

    // MARK: - Cleanup (called by LibraryScanner after each scan)

    /// Files that must not be deleted: every artwork URL the database rows
    /// reference, plus every candidate cover the Registry keeps so Settings
    /// can still offer it (even after all its songs were re-pointed away).
    static func artworkKeepSet(entries: [String: DatabaseStore.StoredEntry]) -> Set<URL> {
        // Rebase: rows may name a dead container (see rebasedArtworkURL) —
        // without this the live file they mean is "unreferenced" and deleted.
        var keep = Set(entries.values.compactMap { $0.item.artworkURL }.compactMap { rebasedArtworkURL($0) })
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
    static func removeUnreferencedArtwork(referenced: Set<URL>) {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(
            at: artworkFolder, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]
        ) else { return }
        let keep = Set(referenced.map { $0.standardizedFileURL.path })
        for file in files where !keep.contains(file.standardizedFileURL.path) {
            try? fm.removeItem(at: file)
        }
    }

    // MARK: - Folder lifecycle

    /// Create the Artwork folder (called at launch and by the scanner so the
    /// cover cache directory always exists).
    static func ensureFolderExists() {
        try? FileManager.default.createDirectory(
            at: artworkFolder, withIntermediateDirectories: true
        )
    }

    /// Delete every extracted cover — Regenerate Database wipes covers with
    /// the database so the next scan re-extracts from scratch.
    static func wipeExtractedFiles() {
        try? FileManager.default.removeItem(at: artworkFolder)
        prefsLock.lock()
        registryCache = nil
        choicesCache = nil
        prefsLock.unlock()
    }
}
