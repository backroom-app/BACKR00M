import TrackerKit
import Combine
import Foundation

enum DatabaseStore {
    static let folder: URL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]

    static let appFolderNames = ["Archive", "Favorites", "Artwork", "Lyrics", "History"]

    static var favoritesFolder: URL {
        folder.appendingPathComponent("Favorites", isDirectory: true)
    }

    static var databaseURL: URL {
        folder.appendingPathComponent("Library Database.json")
    }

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

    struct MergeMember: Codable, Equatable, Sendable {
        var key: String
        var previousAlbumTitle: String?
        var previousAlbumArtist: String?
    }

    struct MergeRecord: Codable, Equatable, Sendable, Identifiable {
        var id: String
        var targetTitle: String
        var targetArtist: String?
        var members: [MergeMember]
        var createdAt: Date
    }

    struct OwnTags: Codable, Equatable, Sendable {
        var title: String
        var artistName: String
        var albumTitle: String?
        var albumArtistName: String?
        var discNumber: Int?
        var trackNumber: Int?
        var genre: String?
        var year: Int?

        init(_ item: MediaItem) {
            title = item.title
            artistName = item.artistName
            albumTitle = item.albumTitle
            albumArtistName = item.albumArtistName
            discNumber = item.discNumber
            trackNumber = item.trackNumber
            genre = item.genre
            year = item.year
        }

        func applied(to item: MediaItem) -> MediaItem {
            var out = item
            out.title = title
            out.artistName = artistName
            out.albumTitle = albumTitle
            out.albumArtistName = albumArtistName
            out.discNumber = discNumber
            out.trackNumber = trackNumber
            out.genre = genre
            out.year = year
            return out
        }
    }

    struct StoredEntry: Codable, Equatable {
        let modified: TimeInterval
        let item: MediaItem
        let version: Int?
        var originalCover: String?
        var ownTags: OwnTags?

        func with(item: MediaItem) -> StoredEntry {
            StoredEntry(modified: modified, item: item, version: version, originalCover: originalCover, ownTags: ownTags)
        }
    }

    static func reapplying(_ entry: StoredEntry, overrides: [String: TagOverride],
                           byFilename: [String: [String]]? = nil) -> StoredEntry {
        entry.with(item: applyingOverride(to: entry.ownTags?.applied(to: entry.item) ?? entry.item,
                                          overrides: overrides, byFilename: byFilename))
    }

    static let databaseVersion = 6

    private static let tagOverridesFile = SavedFile<[String: TagOverride]>(tagOverridesURL.lastPathComponent, format: .json(
        as: [String: TagOverride].self, save: { $0 }, load: { DatabaseStore.canonicalOverrides($0) }))

    static func loadTagOverrides() -> [String: TagOverride] {
        tagOverridesFile.value ?? [:]
    }

    static func canonicalOverrides(_ raw: [String: TagOverride]) -> [String: TagOverride] {
        var map: [String: TagOverride] = [:]
        map.reserveCapacity(raw.count)
        for (k, v) in raw.sorted(by: { $0.key < $1.key }) where canonicalOverrideKey(k) != k {
            let ck = canonicalOverrideKey(k)
            if let held = map[ck], held.filledFieldCount >= v.filledFieldCount { continue }
            map[ck] = v
        }
        for (k, v) in raw where canonicalOverrideKey(k) == k {
            map[k] = v
        }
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

    nonisolated static func canonicalLocalPath(_ path: String) -> String {
        path.hasPrefix("/var/") ? "/private" + path : path
    }

    nonisolated static func pathComponents(of path: String, under root: String) -> [String]? {
        let base = canonicalLocalPath(root) + "/"
        let full = canonicalLocalPath(path)
        guard full.hasPrefix(base) else { return nil }
        return full.dropFirst(base.count).split(separator: "/").map(String.init)
    }

    nonisolated static func localID(_ url: URL) -> String {
        "local." + canonicalLocalPath(url.path)
    }

    nonisolated static func rebasedToDocuments(_ item: MediaItem, documents: String) -> MediaItem {
        guard case .localFile(let url) = item.source,
              let app = url.path.range(of: "/Containers/Data/Application/"),
              let docs = url.path.range(of: "/Documents/", range: app.upperBound..<url.path.endIndex)
        else { return item }
        let live = canonicalLocalPath(documents) + "/" + url.path[docs.upperBound...]
        guard live != url.path else { return item }
        var out = item
        if item.id == "local.\(url.path)" { out.id = "local.\(live)" }
        out.source = .localFile(fileURL: URL(fileURLWithPath: live))
        return out
    }

    private static func filePath(ofOverrideKey key: String) -> String? {
        if key.hasPrefix("/") { return key }
        guard key.hasPrefix("Documents/") else { return nil }
        return canonicalLocalPath(folder.deletingLastPathComponent().path) + "/" + key
    }

    static func tagOverride(for item: MediaItem) -> TagOverride? {
        loadTagOverrides()[overrideKey(for: item)]
    }

    static func setTagOverrides(_ updates: [String: TagOverride?]) {
        writeTagOverridesFile(updates)
        applyOverridesToEntriesAndPersist()
    }

    static func writeTagOverridesFile(_ updates: [String: TagOverride?]) {
        tagOverridesFile.update(default: [:]) { map in
            for (rawKey, value) in updates {
                let key = canonicalOverrideKey(rawKey)
                if let value {
                    map[key] = value
                } else {
                    map.removeValue(forKey: key)
                }
            }
        }
    }

    static func applyOverridesToEntriesAndPersist() {
        mutate { entries in
            let map = loadTagOverrides()
            let byFilename = TagOverrideMatch.keysByFilename(map.keys)
            for (pathKey, entry) in entries {
                let updated = reapplying(entry, overrides: map, byFilename: byFilename)
                if updated.item != entry.item {
                    entries[pathKey] = updated
                }
            }
        }
    }

    @discardableResult
    static func mutate(_ body: (inout [String: StoredEntry]) -> Void) -> Bool {
        dbWriteLock.withLock { _ in
            let before = loadEntries()
            var after = before
            body(&after)
            guard after != before else { return false }
            persist(entries: after)
            return true
        }
    }

    static var linkCacheURL: URL {
        folder.appendingPathComponent("Link Cache.json")
    }

    struct LinkCache: Codable, Sendable {
        var resolved: [String: String]
        var failed: [String]
    }

    private static let linkCacheFile = SavedFile<[String: LinkCache]>(linkCacheURL.lastPathComponent, format: .json)

    static func loadLinkCache() -> [String: LinkCache] {
        linkCacheFile.value ?? [:]
    }

    static func linkCacheEntry(for artistID: String) -> LinkCache {
        loadLinkCache()[artistID] ?? LinkCache(resolved: [:], failed: [])
    }

    static func saveLinkCacheEntry(artistID: String, resolved: [String: String], failed: Set<String>) {
        linkCacheFile.update(default: [:]) { $0[artistID] = LinkCache(resolved: resolved, failed: Array(failed)) }
    }

    nonisolated static func mergeFields(title: String, artist: String?) -> TagOverride? {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanTitle.isEmpty else { return nil }
        let cleanArtist = artist?.trimmingCharacters(in: .whitespacesAndNewlines)
        return TagOverride(albumTitle: cleanTitle, albumArtistName: cleanArtist?.isEmpty == false ? cleanArtist : nil)
    }

    static func mergeAlbums(_ sourceAlbums: [LocalAlbum],
                            intoTitle targetAlbumTitle: String,
                            albumArtist targetAlbumArtist: String?) {
        guard let fields = mergeFields(title: targetAlbumTitle, artist: targetAlbumArtist),
              let cleanTitle = fields.albumTitle else { return }
        let cleanArtist = fields.albumArtistName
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
                if let cleanArtist {
                    ov.albumArtistName = cleanArtist
                }
                updates[key] = ov
            }
        }
        guard !updates.isEmpty else { return }
        let alreadyThere = members.allSatisfy { member in
            let ov = current[canonicalOverrideKey(member.key)]
            let title = ov?.albumTitle ?? ""
            let artist = ov?.albumArtistName ?? ""
            return title == cleanTitle
                && (cleanArtist?.isEmpty != false || artist == cleanArtist)
        }
        if alreadyThere { return }
        var records = loadMergeRecords()
        records.append(MergeRecord(id: UUID().uuidString,
                                   targetTitle: cleanTitle,
                                   targetArtist: MediaItem.coalesce(cleanArtist),
                                   members: members,
                                   createdAt: Date()))
        saveMergeRecords(records)
        setTagOverrides(updates)
    }

    static var mergeGroupsURL: URL {
        folder.appendingPathComponent("Merge Groups.json")
    }

    private static let mergeGroupsFile = SavedFile<[MergeRecord]>(mergeGroupsURL.lastPathComponent, format: .json)

    static func loadMergeRecords() -> [MergeRecord] {
        mergeGroupsFile.value ?? []
    }

    static func saveMergeRecords(_ records: [MergeRecord]) {
        dbWriteLock.withLock { _ in
            mergeGroupsFile.save(records)
        }
    }

    struct SilenceCacheEntry: Codable, Sendable {
        var headCut: Double
        var tailCut: Double
        var duration: Double
        var fileSize: Int
        var modifiedAt: Double
        var rules: Int? = nil
    }

    static func currentSilenceEntries(_ cache: [String: SilenceCacheEntry]) -> [String: SilenceCacheEntry] {
        cache.filter { $0.value.rules == SilenceTrimmer.rulesVersion }
    }

    static var silenceCacheURL: URL {
        folder.appendingPathComponent("Silence Cache.json")
    }

    private static let silenceCacheFile = SavedFile<[String: SilenceCacheEntry]>(silenceCacheURL.lastPathComponent, format: .json)

    static func loadSilenceCache() -> [String: SilenceCacheEntry] {
        currentSilenceEntries(silenceCacheFile.value ?? [:])
    }

    static func saveSilenceCache(_ cache: [String: SilenceCacheEntry]) {
        silenceCacheFile.save(cache.mapValues { entry in
            var stamped = entry
            stamped.rules = entry.rules ?? SilenceTrimmer.rulesVersion
            return stamped
        })
    }

    static func unmergeAlbums(recordID: String) {
        var records = loadMergeRecords()
        guard let index = records.firstIndex(where: { $0.id == recordID }) else { return }
        let record = records.remove(at: index)
        saveMergeRecords(records)
        let updates = unmergeUpdates(record, overrides: loadTagOverrides())
        if !updates.isEmpty { setTagOverrides(updates) }
    }

    static func unmergeUpdates(_ record: MergeRecord, overrides map: [String: TagOverride]) -> [String: TagOverride?] {
        var updates: [String: TagOverride?] = [:]
        for member in record.members {
            guard var ov = map[canonicalOverrideKey(member.key)] else { continue }
            guard (ov.albumTitle ?? "") == record.targetTitle else { continue }
            if let targetArtist = record.targetArtist, !targetArtist.isEmpty {
                guard (ov.albumArtistName ?? "") == targetArtist else { continue }
            }
            ov.albumTitle = member.previousAlbumTitle
            ov.albumArtistName = member.previousAlbumArtist
            updates.updateValue(ov == TagOverride() ? nil : ov, forKey: canonicalOverrideKey(member.key))
        }
        return updates
    }

    static func applyingOverride(to item: MediaItem,
                                 overrides: [String: TagOverride]? = nil,
                                 byFilename: [String: [String]]? = nil,
                                 fileExists: (String) -> Bool = { FileManager.default.fileExists(atPath: $0) }) -> MediaItem {
        var item = applyingOverrideRaw(to: item, overrides: overrides,
                                       byFilename: overrides == nil ? nil : byFilename, fileExists: fileExists)
        item.discNumber = MediaItem.discNumber(item.discNumber)
        return item.withCappedTags()
    }

    private static func applyingOverrideRaw(to item: MediaItem,
                                            overrides: [String: TagOverride]?,
                                            byFilename: [String: [String]]?,
                                            fileExists: (String) -> Bool) -> MediaItem {
        let map = overrides ?? loadTagOverrides()
        let key = overrideKey(for: item)
        var ov = map[key]
        if ov == nil, case .localFile(let url) = item.source {
            let name = url.lastPathComponent
            if !name.isEmpty {
                ov = TagOverrideMatch.lone(named: name, in: map, byFilename: byFilename) { candidate in
                    filePath(ofOverrideKey: candidate).map { !fileExists($0) } ?? false
                }
            }
        }
        var out = item
        out.artworkURL = ArtworkStore.rebasedArtworkURL(item.artworkURL)
        guard let ov else { return out }
        return applyingFields(ov, to: applyingCustomArtwork(ov, to: out))
    }

    static func applyingCustomArtwork(_ ov: TagOverride, to item: MediaItem) -> MediaItem {
        guard let artPath = ov.customArtworkPath, !artPath.isEmpty,
              let url = ArtworkStore.rebasedArtworkURL(URL(fileURLWithPath: artPath, isDirectory: false)),
              FileManager.default.fileExists(atPath: url.path) else { return item }
        return item.withArtwork(url)
    }

    static func applyingFields(_ ov: TagOverride, to item: MediaItem) -> MediaItem {
        var out = item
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

    static let databaseFormat = SavedFileFormat<[StoredEntry]>.json(
        as: [StoredEntry].self, save: { $0 }, load: { DatabaseStore.rebasedToDocuments($0) })
    private static let decodedReset = DecodedLibraryReset()
    private static let databaseFile: SavedFile<[StoredEntry]> = {
        AppDataRegistry.live.watch(decodedReset, as: databaseURL.lastPathComponent)
        AppDataRegistry.live.watch(decodedReset, as: tagOverridesURL.lastPathComponent)
        return SavedFile<[StoredEntry]>(databaseURL.lastPathComponent, format: databaseFormat)
    }()

    fileprivate static func forgetDecoded() {
        decodedByPath.withLock { $0 = nil }
    }

    nonisolated static func rebasedToDocuments(_ entries: [StoredEntry]) -> [StoredEntry] {
        let documents = folder.path
        return entries.map {
            $0.with(item: rebasedToDocuments($0.item, documents: documents))
        }
    }

    private static let decodedByPath = Locked<[String: StoredEntry]?>(nil)

    private static let dbWriteLock = Locked(())

    static func holdingWrites(_ body: () -> Void) {
        dbWriteLock.withLock { _ in body() }
    }

    static func migrateTrackNumberPrefixes() {
        mutate { entries in
            if let cleaned = trackNumberCleanup(entries, overrides: loadTagOverrides()) { entries = cleaned }
        }
    }

    static func trackNumberCleanup(_ entries: [String: StoredEntry], overrides: [String: TagOverride]) -> [String: StoredEntry]? {
        var entries = entries
        var changed = false
        for (key, entry) in entries where entry.item.source.isLocalFile && entry.item.trackNumber == nil
            && overrides[overrideKey(for: entry.item)]?.title == nil {
            var cleaned = entry
            if var own = entry.ownTags {
                own.title = TrackNumberPrefix.stripped(own.title)
                cleaned.ownTags = own
            }
            var item = entry.item
            item.title = TrackNumberPrefix.stripped(item.title)
            cleaned = cleaned.with(item: item)
            if item != entry.item || cleaned.ownTags != entry.ownTags {
                entries[key] = cleaned
                changed = true
            }
        }
        return changed ? entries : nil
    }

    static func cachedTracks() -> [MediaItem] {
        loadEntries().values.map(\.item)
    }

    static func loadEntries() -> [String: StoredEntry] {
        decodedByPath.withLock { decodedByPath in
            if let decodedByPath { return decodedByPath }
            let rows = databaseFile.value ?? []
            let overrides = loadTagOverrides()
            let byFilename = TagOverrideMatch.keysByFilename(overrides.keys)
            var keyed: [String: StoredEntry] = [:]
            for entry in rows {
                let updatedEntry = reapplying(entry, overrides: overrides, byFilename: byFilename)
                keyed[decodedKey(of: updatedEntry.item)] = updatedEntry
            }
            decodedByPath = keyed
            return keyed
        }
    }

    private static func decodedKey(of item: MediaItem) -> String {
        if case .localFile(let url) = item.source { return url.path }
        return item.id
    }

    static func addToLibrary(_ items: [MediaItem]) {
        OfflineDownloadManager.uncancel(ids: items.map(\.id))
        dbWriteLock.withLock { _ in
            decodedByPath.withLock { decodedByPath in
                var rows = databaseFile.value ?? []
                var known = Set(rows.map(\.item.id))
                var added: [StoredEntry] = []
                for item in items where known.insert(item.id).inserted {
                    added.append(StoredEntry(modified: 0, item: item, version: DatabaseStore.databaseVersion, ownTags: OwnTags(item)))
                }
                guard !added.isEmpty else { return }
                rows.append(contentsOf: added)
                databaseFile.save(rows)
                if decodedByPath != nil {
                    let overrides = loadTagOverrides()
                    for entry in added {
                        let updated = reapplying(entry, overrides: overrides)
                        decodedByPath?[decodedKey(of: updated.item)] = updated
                    }
                }
                MediaLibrary.databaseChanged()
                let addedIDs = items.map(\.id)
                Work.later(.utility) {
                    await DatabaseStore.cacheLibraryArtwork(ids: addedIDs)
                }
            }
        }
    }

    private static func plantCachedArtwork(_ stored: [URL: URL], lost: inout [URL]) -> Bool {
        guard !stored.isEmpty else { return false }
        var gone: [URL] = []
        let planted = mutate { entries in
            let kept = stored.filter { FileManager.default.fileExists(atPath: $0.value.path) }
            gone = stored.keys.filter { remote in kept[remote] == nil && entries.values.contains { $0.item.artworkURL == remote } }
            guard !kept.isEmpty else { return }
            for (key, entry) in entries {
                guard let remote = entry.item.artworkURL,
                      let file = kept[remote] else { continue }
                entries[key] = entry.with(item: entry.item.withArtwork(file))
            }
        }
        lost += gone
        return planted
    }

    static func replaceArtwork(file: URL, where match: (MediaItem) -> Bool) {
        mutate { entries in
            for (key, entry) in entries where match(entry.item) && entry.item.artworkURL != file {
                entries[key] = entry.with(item: entry.item.withArtwork(file))
            }
        }
    }

    static func cacheLibraryArtwork(ids: [String]) async {
        let wanted = Set(ids)
        var targets: [String: URL] = [:]
        let entries = loadEntries()
        for (key, entry) in entries where wanted.contains(entry.item.id) {
            if let art = entry.item.artworkURL, !art.isFileURL {
                targets[key] = art
            }
        }
        guard !targets.isEmpty else { return }
        let byURL = Dictionary(grouping: targets.keys, by: { targets[$0]! })
        let first = await saveCovers(byURL)
        var planted = first.planted
        if !first.lost.isEmpty, await saveCovers(byURL.filter { first.lost.contains($0.key) }).planted { planted = true }
        guard planted else { return }
        await MediaLibrary.shared.republishCachedLibrary()
    }

    private static func saveCovers(_ byURL: [URL: [String]]) async -> (planted: Bool, lost: [URL]) {
        await withTaskGroup(of: (URL, URL)?.self) { group in
            var waiting = byURL.makeIterator()
            for _ in 0..<ArtworkLimits.coverFetchesAtOnce {
                guard let (remote, rows) = waiting.next() else { break }
                group.addTask { await savedCover(remote, sampleKey: rows[0]) }
            }
            var finished: [URL: URL] = [:]
            var results = 0
            var planted = false
            var lost: [URL] = []
            while let result = await group.next() {
                results += 1
                if let (remote, file) = result { finished[remote] = file }
                if results.isMultiple(of: ArtworkLimits.coverFetchesAtOnce) {
                    if plantCachedArtwork(finished, lost: &lost) { planted = true }
                    finished = [:]
                }
                if let (remote, rows) = waiting.next() {
                    group.addTask { await savedCover(remote, sampleKey: rows[0]) }
                }
            }
            if plantCachedArtwork(finished, lost: &lost) { planted = true }
            return (planted, lost)
        }
    }

    private static func savedCover(_ remote: URL, sampleKey: String) async -> (URL, URL)? {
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

    private static func persist(entries: [String: StoredEntry]) {
        #if DEBUG
        let t0 = CFAbsoluteTimeGetCurrent()
        #endif
        let sorted = entries.values.sorted { $0.item.id < $1.item.id }
        decodedByPath.withLock { decodedByPath in
            databaseFile.save(sorted)
            decodedByPath = entries
        }
        MediaLibrary.databaseChanged()
        #if DEBUG
        TouchLog.log("database persist \(entries.count) rows in \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
        #endif
    }

    private static func filePath(of item: MediaItem) -> String? {
        if case .localFile(let url) = item.source { return url.path }
        return nil
    }

    static func missingTracks() -> [MediaItem] {
        cachedTracks().filter { item in
            guard let path = filePath(of: item) else { return false }
            return !FileManager.default.fileExists(atPath: path)
        }
    }

    nonisolated static func applyingScan(removed: [String], upserted: [String: StoredEntry],
                                         to fresh: [String: StoredEntry],
                                         fileExists: (String) -> Bool) -> [String: StoredEntry] {
        var out = fresh
        for path in removed where !fileExists(path) { out.removeValue(forKey: path) }
        for (path, entry) in upserted {
            let alive = path.hasPrefix("/") ? fileExists(path) : fresh[path] != nil
            if alive { out[path] = entry }
        }
        return out
    }

    static func commitScanResults(removed: [String], upserted: [String: StoredEntry]) async {
        mutate { entries in
            entries = applyingScan(removed: removed, upserted: upserted, to: entries,
                                   fileExists: { FileManager.default.fileExists(atPath: $0) })
        }
        await Work.io.flush()
    }

    static func deleteFromDatabase(itemIDs: Set<String>, cancellingDownloads: Bool = true) {
        guard !itemIDs.isEmpty else { return }
        if cancellingDownloads {
            OfflineDownloadManager.cancelDownloads(ids: itemIDs)
            OfflineDownloadManager.forgetJobs(itemIDs)
        }
        mutate { entries in
            entries = entries.filter { _, entry in !itemIDs.contains(entry.item.id) }
        }
    }

    static func rowsKeptByRegenerate(_ entries: [String: StoredEntry]) -> [String: StoredEntry] {
        entries.filter { !$0.value.item.source.isLocalFile }
    }

    static func regenerateDatabase() {
        ArtworkStore.wipeExtractedFiles()
        mutate { entries in
            entries = rowsKeptByRegenerate(entries)
        }
    }
}

extension MediaItem {
    var listsAsMusicVideo: Bool {
        isMusicVideo || OfflineDownloadManager.downloadedMusicVideoIDs().contains(id)
    }
}

private final class DecodedLibraryReset: AppDataFile {
    func reloadFromDisk() {
        DatabaseStore.forgetDecoded()
    }
}
