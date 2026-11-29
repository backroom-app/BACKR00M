import TrackerKit
import Combine
import Foundation

enum DatabaseStore {
    static var folder: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    static let appFolderNames = ["Archive", "Favorites", "Artwork", "Lyrics"]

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

    static func reapplying(_ entry: StoredEntry, overrides: [String: TagOverride]) -> StoredEntry {
        entry.with(item: applyingOverride(to: entry.ownTags?.applied(to: entry.item) ?? entry.item, overrides: overrides))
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

    /// Last path component WITHOUT `URL(fileURLWithPath:)` — that
    /// initializer stats the disk (`lstat` via `isDirectory`), so using it
    /// per key per row turned the fallback scan below into millions of
    /// syscalls. Pure string work: identical result, zero I/O.
    private static func filename(ofOverrideKey key: String) -> String {
        guard let slash = key.lastIndex(of: "/") else { return key }
        return String(key[key.index(after: slash)...])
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
            for (pathKey, entry) in entries {
                let updated = reapplying(entry, overrides: map)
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
                                 fileExists: (String) -> Bool = { FileManager.default.fileExists(atPath: $0) }) -> MediaItem {
        var item = applyingOverrideRaw(to: item, overrides: overrides, fileExists: fileExists)
        item.discNumber = MediaItem.discNumber(item.discNumber)
        return item
    }

    private static func applyingOverrideRaw(to item: MediaItem,
                                            overrides: [String: TagOverride]?,
                                            fileExists: (String) -> Bool) -> MediaItem {
        let map = overrides ?? loadTagOverrides()
        let key = overrideKey(for: item)
        var ov = map[key]
        if ov == nil, case .localFile(let url) = item.source {
            let name = url.lastPathComponent
            if !name.isEmpty {
                var hits: [TagOverride] = []
                hits.reserveCapacity(1)
                for (k, v) in map where filename(ofOverrideKey: k) == name {
                    guard let path = filePath(ofOverrideKey: k), !fileExists(path) else { continue }
                    hits.append(v)
                    if hits.count > 1 { break }
                }
                if hits.count == 1 { ov = hits[0] }
            }
        }
        var out = item
        out.artworkURL = ArtworkStore.rebasedArtworkURL(item.artworkURL)
        guard let ov else { return out }
        return applyingFields(ov, to: applyingCustomArtwork(ov, to: out))
    }

    static func applyingCustomArtwork(_ ov: TagOverride, to item: MediaItem) -> MediaItem {
        guard let artPath = ov.customArtworkPath, !artPath.isEmpty,
              let url = ArtworkStore.rebasedArtworkURL(URL(fileURLWithPath: artPath)),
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
    private static let databaseFile = SavedFile<[StoredEntry]>(databaseURL.lastPathComponent, format: databaseFormat)

    nonisolated static func rebasedToDocuments(_ entries: [StoredEntry]) -> [StoredEntry] {
        let documents = folder.path
        return entries.map {
            $0.with(item: rebasedToDocuments($0.item, documents: documents))
        }
    }

    private static let decodedByPath = Locked<[String: StoredEntry]?>(nil)

    private static let dbWriteLock = Locked(())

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
            var keyed: [String: StoredEntry] = [:]
            for entry in rows {
                let updatedEntry = reapplying(entry, overrides: overrides)
                let itemWithOverride = updatedEntry.item
                switch itemWithOverride.source {
                case .localFile(let url):
                    keyed[url.path] = updatedEntry
                default:
                    keyed[itemWithOverride.id] = updatedEntry
                }
            }
            decodedByPath = keyed
            return keyed
        }
    }

    static func addToLibrary(_ items: [MediaItem]) {
        OfflineDownloadManager.uncancel(ids: items.map(\.id))
        dbWriteLock.withLock { _ in
            _ = loadEntries()
            decodedByPath.withLock { decodedByPath in
                var rows = databaseFile.value ?? []
                var known = Set(rows.map(\.item.id))
                var changed = false
                for item in items where known.insert(item.id).inserted {
                    rows.append(StoredEntry(modified: 0, item: item, version: DatabaseStore.databaseVersion, ownTags: OwnTags(item)))
                    changed = true
                }
                guard changed else { return }
                databaseFile.save(rows)
                decodedByPath = nil
                MediaLibrary.databaseChanged()
                let addedIDs = items.map(\.id)
                Work.later(.utility) {
                    await DatabaseStore.cacheLibraryArtwork(ids: addedIDs)
                }
            }
        }
    }

    private static func plantCachedArtwork(_ stored: [URL: URL]) -> Bool {
        mutate { entries in
            for (key, entry) in entries {
                guard let remote = entry.item.artworkURL,
                      let file = stored[remote] else { continue }
                entries[key] = entry.with(item: entry.item.withArtwork(file))
            }
        }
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
        var stored: [URL: URL] = [:]
        await withTaskGroup(of: (URL, URL)?.self) { group in
            for remote in byURL.keys {
                group.addTask {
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
        guard plantCachedArtwork(stored) else { return }
        await MediaLibrary.shared.republishCachedLibrary()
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

    static func commitScanResults(removed: [String], upserted: [String: StoredEntry]) {
        mutate { entries in
            entries = applyingScan(removed: removed, upserted: upserted, to: entries,
                                   fileExists: { FileManager.default.fileExists(atPath: $0) })
        }
        Work.io.flushBlocking()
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

struct BatchStatusLines: Equatable, Sendable {
    private var order: [UUID] = []
    private var text: [UUID: String] = [:]

    mutating func set(_ line: String?, for batch: UUID) {
        order.removeAll { $0 == batch }
        text[batch] = line
        if line != nil { order.append(batch) }
    }

    var shown: String? { order.last.flatMap { text[$0] } }
}

enum DownloadDestination {
    case library
    case favorites
}

@MainActor
final class OfflineDownloadManager: ObservableObject {
    static let shared = OfflineDownloadManager()

    struct JobProgress: Equatable, Sendable {
        var progress: Double
        var isCompleted: Bool
        var localURL: URL?
        var error: String?
    }

    @Published private(set) var jobs: [String: JobProgress] = [:]
    @Published private(set) var activeBatchStatus: String?
    private var batchStatus = BatchStatusLines() {
        didSet { activeBatchStatus = batchStatus.shown }
    }

    private let jobsLock = Locked(())
    private nonisolated static let remapLock = Locked(())

    private nonisolated static let remapKey = "amr.offlineRemap.v1"

    nonisolated static func loadRemap() -> [String: String] {
        remapCache.withLock { remapCache in
            if let remapCache { return remapCache }
            let built = buildRemap()
            remapCache = built
            return built
        }
    }

    private nonisolated static let remapCache = Locked<[String: String]?>(nil)

    private nonisolated static func storeRemap(_ value: [String: String]) {
        FileDefaults.shared.set(value, forKey: remapKey)
        remapCache.set(nil)
        videoIDsCache.set(nil)
    }

    private nonisolated static let videoIDsCache = Locked<Set<String>?>(nil)

    nonisolated static func downloadedMusicVideoIDs() -> Set<String> {
        if let cached = videoIDsCache.withLock({ $0 }) { return cached }
        let rows = retiredRows()
        let built = DownloadedVideos.localIDs(remap: loadRemap(), isVideo: { rows[$0]?.isMusicVideo == true }) {
            DatabaseStore.localID(URL(fileURLWithPath: $0))
        }
        videoIDsCache.set(built)
        return built
    }

    private nonisolated static func buildRemap() -> [String: String] {
        let raw = FileDefaults.shared.dictionary(forKey: remapKey) as? [String: String] ?? [:]
        let docs = DatabaseStore.folder.path
        guard let app = docs.range(of: "/Application/") else { return raw.mapValues(DatabaseStore.canonicalLocalPath) }
        let current = docs[app.upperBound...].prefix { $0 != "/" }
        return raw.mapValues { path in
            guard !path.contains("/Application/\(current)/"),
                  path.contains("/Containers/Data/Application/"),
                  let r = path.range(of: "/Documents/") else { return DatabaseStore.canonicalLocalPath(path) }
            return DatabaseStore.canonicalLocalPath(docs + "/" + path[r.upperBound...])
        }
    }

    private init() {
        LibraryMirrors.watch(self)
    }

    nonisolated static func recordRemap(remoteID: String, localURL: URL) {
        guard !remoteID.isEmpty else { return }
        remapLock.withLock { _ in
            var map = loadRemap()
            map[remoteID] = localURL.path
            storeRemap(map)
        }
    }

    private nonisolated static let fallbackKey = "amr.offlineFallbackMatch.v2"

    nonisolated static func recordFallbackMatch(remoteID: String, localURL: URL) {
        guard !remoteID.isEmpty else { return }
        remapLock.withLock { _ in
            var map = FileDefaults.shared.dictionary(forKey: fallbackKey) as? [String: String] ?? [:]
            map[remoteID] = localURL.path
            FileDefaults.shared.set(map, forKey: fallbackKey)
        }
    }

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
              !url.path.hasPrefix(DatabaseStore.canonicalLocalPath(DatabaseStore.favoritesFolder.path) + "/") else { return nil }
        return url
    }

    nonisolated static func forgetDownload(remoteID: String) {
        guard !remoteID.isEmpty else { return }
        remapLock.withLock { _ in
            var map = loadRemap()
            guard map.removeValue(forKey: remoteID) != nil else { return }
            storeRemap(map)
        }
        forgetJobs([remoteID])
    }

    nonisolated static func forgetDownload(localPath: String) {
        guard !localPath.isEmpty else { return }
        let forgotten = remapLock.withLock { _ -> Set<String> in
            let map = loadRemap()
            let wanted = DatabaseStore.canonicalLocalPath(localPath)
            let kept = map.filter { $0.value != wanted }
            guard kept.count != map.count else { return [] }
            storeRemap(kept)
            return Set(map.keys).subtracting(kept.keys)
        }
        forgetJobs(forgotten)
    }

    nonisolated static func forgetJobs(_ ids: Set<String>) {
        guard !ids.isEmpty else { return }
        if Thread.isMainThread {
            MainActor.assumeIsolated { shared.dropJobs(ids) }
        } else {
            Task { @MainActor in shared.dropJobs(ids) }
        }
    }

    private func dropJobs(_ ids: Set<String>) {
        jobsLock.withLock { _ in
            for id in ids { jobs.removeValue(forKey: id) }
        }
    }

    nonisolated static func remoteIDs(forLocalPath path: String) -> [String] {
        guard !path.isEmpty else { return [] }
        let wanted = DatabaseStore.canonicalLocalPath(path)
        return loadRemap().filter { $0.value == wanted }.map(\.key)
    }

    nonisolated static func isDownloadedCopy(localPath: String) -> Bool {
        guard !localPath.isEmpty else { return false }
        return loadRemap().values.contains(DatabaseStore.canonicalLocalPath(localPath))
    }

    private nonisolated static let retiredRowsKey = "amr.retiredStreamRows.v1"

    private nonisolated static let retiredRowsFile = SavedFile<[String: MediaItem]>("Retired Stream Rows.json", format: .json)

    nonisolated static func retiredRows(file: SavedFile<[String: MediaItem]> = retiredRowsFile,
                                        defaults: FileDefaults = .shared) -> [String: MediaItem] {
        if let saved = file.value { return saved }
        guard let old = defaults.dictionary(forKey: retiredRowsKey) as? [String: Data] else {
            #if DEBUG
            SavedMoveLog.log(retiredRowsKey, "Retired Stream Rows.json", ok: false)
            #endif
            return [:]
        }
        let rows = old.compactMapValues { try? JSONDecoder().decode(MediaItem.self, from: $0) }
        #if DEBUG
        SavedMoveLog.log(retiredRowsKey, "Retired Stream Rows.json", ok: true)
        #endif
        file.save(rows)
        defaults.removeObject(forKey: retiredRowsKey)
        return rows
    }

    nonisolated static func stashRetiredStreamRow(_ item: MediaItem) {
        remapLock.withLock { _ in
            var map = retiredRows()
            map[item.id] = item
            retiredRowsFile.save(map)
            videoIDsCache.set(nil)
        }
    }

    private static func retire(_ item: MediaItem, writes: DownloadBatchWrites) {
        stashRetiredStreamRow(item)
        writes.retiredIDs.insert(item.id)
    }

    nonisolated static func takeRetiredStreamRows(matching ids: [String]) -> [MediaItem] {
        guard !ids.isEmpty else { return [] }
        return remapLock.withLock { _ in
            let map = retiredRows()
            var matched: [String: MediaItem] = [:]
            for (key, item) in map {
                var trackID: String?
                if case .catalogTrack(_, let id, _) = item.source { trackID = id }
                if ids.contains(key) || trackID.map({ ids.contains($0) }) == true {
                    matched[key] = item
                }
            }
            guard !matched.isEmpty else { return [] }
            var kept = map
            for key in matched.keys { kept.removeValue(forKey: key) }
            retiredRowsFile.save(kept)
            return Array(matched.values)
        }
    }

    @MainActor
    static func localFallback(for item: MediaItem) async -> URL? {
        await MediaLibrary.shared.ready()
        let albums = MediaLibrary.shared.albums
        return await Work.background(.userInitiated) {
            localMatch(for: item, in: albums)
        }
    }

    nonisolated static func localMatch(for item: MediaItem, in albums: [LocalAlbum]) -> URL? {
        let wantTitle = sanitizedDownloadTitle(item.title)
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
        let rawArtists: [String?] = [item.artistName, item.albumArtistName]
        let wantArtists = Set(rawArtists.compactMap { $0 }.map { name in
            name.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }.filter { !$0.isEmpty })
        guard !wantTitle.isEmpty else { return nil }
        let wantVersion = versionNumber(item.title)
        for album in albums {
            for local in album.tracks {
                guard case .localFile(let url) = local.source else { continue }
                let localTitle = sanitizedDownloadTitle(local.title)
                    .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
                guard localTitle == wantTitle,
                      !RecordingPick.otherEdition(item.albumTitle, local.albumTitle,
                                                  editionKey: AlbumEditionKey.key) else { continue }
                let localVersion = versionNumber(local.title)
                if wantVersion > 0, localVersion > 0, wantVersion != localVersion { continue }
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
    private nonisolated static let minDistinctiveTokenLength = 5
    private static nonisolated(unsafe) let parentheticalRun = try? NSRegularExpression(pattern: "\\([^)]*\\)", options: [])
    private static nonisolated(unsafe) let singleTokenBracket = try? NSRegularExpression(pattern: "\\[[^\\s\\]]+\\]", options: [])
    private static nonisolated(unsafe) let versionNumberRegex = try? NSRegularExpression(pattern: "(?i)\\bv\\s*(\\d+)(?:\\s*[-–]\\s*[vV]?\\s*(\\d+))?", options: [])

    nonisolated static func sanitizedDownloadTitle(_ raw: String) -> String {
        var s = raw
        s = bracketVersionMarker?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: "") ?? s
        s = bareVersionMarker?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: " ") ?? s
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
        s = whitespaceRun?.stringByReplacingMatches(in: s, options: [], range: NSRange(s.startIndex..., in: s), withTemplate: " ") ?? s
        s = s.trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "-_—–·|"))
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return s.isEmpty ? raw.trimmingCharacters(in: .whitespacesAndNewlines) : s
    }

    nonisolated static func versionBaseKey(_ title: String) -> String {
        sanitizedDownloadTitle(title).lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    nonisolated static func versionNumber(_ title: String) -> Int {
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

    static func filterLatestVersions(_ items: [MediaItem]) -> [MediaItem] {
        guard ModSettings.shared.downloadLatestVersion else { return items }
        return latestTrackerVersions(items)
    }

    static func latestTrackerVersions(_ items: [MediaItem]) -> [MediaItem] {
        let takes = items.filter(\.isTrackerStream)
        guard !takes.isEmpty else { return items }
        let winners = Set(winnersWithSongDates(takes, leakForID: [:], fileForID: [:]).map(\.item.id))
        return items.filter { !$0.isTrackerStream || winners.contains($0.id) }
    }

    static func winnersWithSongDates(_ items: [MediaItem], leakForID: [String: Date], fileForID: [String: Date]) -> [(item: MediaItem, songDate: Date?)] {
        let kept = items.filter { !isTrashTake($0.title) }
        guard !kept.isEmpty else { return [] }
        var order: [String] = []
        var members: [String: [Int]] = [:]
        for (idx, it) in kept.enumerated() {
            let key = versionBaseKey(it.title)
            if members[key] == nil { order.append(key) }
            members[key, default: []].append(idx)
        }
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
                        let small = toks.count <= groupTokens[g].count ? toks : groupTokens[g]
                        if small.count > 1 || (small.count == 1 && (small.first?.count ?? 0) >= minDistinctiveTokenLength) {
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

    nonisolated static func isSnippetTake(_ item: MediaItem) -> Bool {
        guard let d = item.duration else { return false }
        return d < 60
    }

    nonisolated static func hasPreferredMarker(_ title: String) -> Bool {
        title.unicodeScalars.contains {
            $0.value == 0x2B50 || $0.value == 0x2605 || $0.value == 0x1F3C6
                || $0.value == 0x2728 || $0.value == 0x1F3C5 || $0.value == 0x1F947
        }
    }

    nonisolated static func isTrashTake(_ title: String) -> Bool {
        title.unicodeScalars.contains {
            $0.value == 0x1F5D1 || $0.value == 0x1F916
        }
    }

    nonisolated private static let matcherStopWords: Set<String> = [
        "the", "a", "an", "of", "in", "on", "and",
        "feat", "ft", "x", "og", "v", "vs"
    ]

    nonisolated static func titleTokens(_ title: String) -> Set<String> {
        var key = versionBaseKey(title)
        if let rx = parentheticalRun {
            key = rx.stringByReplacingMatches(in: key, options: [], range: NSRange(key.startIndex..., in: key), withTemplate: " ")
        }
        if let rx = singleTokenBracket {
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

    nonisolated static func titleArtistPrefix(_ title: String) -> String {
        let key = versionBaseKey(title)
        guard let range = key.range(of: " - ") else { return "" }
        return String(key[..<range.lowerBound]).trimmingCharacters(in: .whitespaces)
    }

    func state(for id: String) -> JobProgress? {
        return jobsLock.withLock { _ in
            return jobs[id]
        }
    }

    private nonisolated static let reservedFiles = Locked<Set<String>>([])

    nonisolated static func reserveDownloadFile(_ url: URL) -> URL {
        reservedFiles.withLock { reserved in
            let free = FileManager.default.unusedURL(for: url) { reserved.contains($0.standardizedFileURL.path) }
            reserved.insert(free.standardizedFileURL.path)
            return free
        }
    }

    nonisolated static func releaseDownloadFile(_ url: URL) {
        _ = reservedFiles.withLock { $0.remove(url.standardizedFileURL.path) }
    }

    private func setJob(id: String, _ job: JobProgress) {
        jobsLock.withLock { _ in jobs[id] = job }
    }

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
            if item.source.isStream, let writes { Self.retire(item, writes: writes) }
            return done
        }
        let replacedFavoriteCopy = destination == .library ? anyCopy : nil

        if writes == nil { Self.userAskedFor(ids: [item.id]) }
        guard !Self.isRemovedFromLibrary(item.id) else {
            clearJobs([item.id])
            return nil
        }
        if writes == nil, destination == .library, item.source.isStream {
            DatabaseStore.addToLibrary([item])
        }
        setJob(id: item.id, JobProgress(progress: 0.02, isCompleted: false))
        do {
            let preloaded = PreloadStore.fileURL(for: item.id)
            let streamURL: URL
            if let preloaded {
                streamURL = preloaded
            } else if let resolvedStreamURL {
                streamURL = resolvedStreamURL
            } else {
                let found = try await MusicBackend.shared.player.resolveStreamURL(for: item)
                let home = (destination == .favorites ? DatabaseStore.favoritesFolder : DatabaseStore.folder)
                    .appendingPathComponent(Self.artistFolderName(item.displayAlbumArtist), isDirectory: true)
                    .appendingPathComponent(Self.sanitizePathComponent(MediaItem.coalesce(item.albumTitle) ?? "Singles"),
                                            isDirectory: true)
                let same = found.isFileURL ? await SameRecording.known(item.id, DatabaseStore.localID(found)) : nil
                streamURL = DownloadReuse.allowed(source: found, into: home, soundSame: same)
                    ? found
                    : try await MusicBackend.shared.player.resolveStreamURL(for: item, fromWeb: true)
            }

            // googlevideo answers 403 to a plain GET and only serves closed byte
            // ranges (StreamAssetLoader documents it); its audio is AAC in MP4.
            let gated = preloaded == nil && StreamAssetLoader.localURL(for: streamURL) != nil
            let ext = preloaded?.pathExtension
                ?? (gated ? "m4a" : TrackDownloader.fileExtension(for: streamURL))
            let cleanTitle = Self.sanitizedDownloadTitle(item.title.isEmpty ? "Track" : item.title)
            let artistFolder = Self.artistFolderName(item.displayAlbumArtist)
            let albumFolder = Self.sanitizePathComponent(
                MediaItem.coalesce(item.albumTitle) ?? "Singles"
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
            let destURL = Self.reserveDownloadFile(destDir.appendingPathComponent("\(prefix)\(fileStem).\(ext)"))
            defer { Self.releaseDownloadFile(destURL) }

            let itemID = item.id
            let onProgress: @Sendable (Double) -> Void = { fraction in
                Task { @MainActor in
                    OfflineDownloadManager.shared.updateProgress(id: itemID, fraction: fraction)
                }
            }
            let transfer = Task<URL, Error> {
                if let preloaded {
                    try FileManager.default.createDirectory(at: destDir, withIntermediateDirectories: true)
                    try FileManager.default.copyReplacing(from: preloaded, to: destURL)
                    return destURL
                } else if gated {
                    return try await RangedDownload.download(from: streamURL, to: destURL, progress: onProgress)
                } else {
                    return try await TrackDownloader.download(from: streamURL, to: destURL, progress: onProgress)
                }
            }
            transfers[item.id] = transfer
            defer { if transfers[item.id] == transfer { transfers[item.id] = nil } }
            let savedURL = try await transfer.value

            var noBackup = URLResourceValues()
            noBackup.isExcludedFromBackup = true
            var excludable = savedURL
            try? excludable.setResourceValues(noBackup)

            var localCoverPath: String?
            if let artURL = item.artworkURL {
                if artURL.isFileURL {
                    localCoverPath = artURL.path
                } else if let artData = await ArtworkStore.fetchRemoteArtwork(from: artURL),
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

            if Self.isRemovedFromLibrary(item.id) {
                try? FileManager.default.removeItem(at: savedURL)
                clearJobs([item.id])
                return nil
            }

            let override = DatabaseStore.TagOverride(
                title: cleanTitle,
                artistName: item.artistName,
                albumTitle: item.albumTitle ?? albumFolder,
                albumArtistName: item.coverArtist,
                discNumber: item.discNumber,
                trackNumber: item.trackNumber,
                genre: item.genre,
                year: item.year,
                customArtworkPath: localCoverPath
            )
            let repairedAlbum = MediaItem.coalesce(item.albumTitle, albumFolder)
            let repairedArt: URL? = {
                if let localCoverPath, !localCoverPath.isEmpty {
                    let url = URL(fileURLWithPath: localCoverPath)
                    if FileManager.default.fileExists(atPath: url.path) { return url }
                }
                return item.artworkURL
            }()
            if let writes {
                DatabaseStore.writeTagOverridesFile([DatabaseStore.canonicalOverrideKey(savedURL.path): override])
                writes.repairs.append(.init(savedURL: savedURL,
                                            cleanTitle: cleanTitle,
                                            item: item,
                                            repairedAlbum: repairedAlbum,
                                            repairedArt: repairedArt))
            } else {
                DatabaseStore.setTagOverrides([savedURL.path: override])
            }

            SameRecording.fileReplaced(DatabaseStore.localID(savedURL))
            setJob(id: item.id, JobProgress(progress: 1.0, isCompleted: true, localURL: savedURL))
            LyricsService.carryLyrics(fromItemID: item.id, toLocalAudio: savedURL)
            if case .catalogTrack(_, let trackID, _) = item.source {
                LyricsService.carryLyrics(fromItemID: trackID, toLocalAudio: savedURL)
            }
            Self.recordRemap(remoteID: item.id, localURL: savedURL)
            if case .catalogTrack(_, let trackID, _) = item.source {
                Self.recordRemap(remoteID: trackID, localURL: savedURL)
            }
            if let replacedFavoriteCopy, replacedFavoriteCopy != savedURL {
                try? FileManager.default.removeItem(at: replacedFavoriteCopy)
            }
            if destination == .library, item.source.isStream {
                if let writes {
                    Self.retire(item, writes: writes)
                } else {
                    Self.stashRetiredStreamRow(item)
                    DatabaseStore.deleteFromDatabase(itemIDs: [item.id], cancellingDownloads: false)
                }
            }
            if writes == nil, destination == .library {
                Self.repairDatabaseRow(.init(savedURL: savedURL, cleanTitle: cleanTitle, item: item,
                                             repairedAlbum: repairedAlbum, repairedArt: repairedArt))
            }
            if refreshAfter {
                await MediaLibrary.shared.refresh(forceScan: true)
            }
            return savedURL
        } catch {
            #if DEBUG
            TouchLog.log("download failed \(item.title) source=\(item.source.isStream ? "stream" : "other") id=\(item.id) error=\(error.localizedDescription) removed=\(Self.isRemovedFromLibrary(item.id))")
            #endif
            if Self.isRemovedFromLibrary(item.id) {
                clearJobs([item.id])
            } else {
                setJob(id: item.id, JobProgress(progress: 0, isCompleted: false, error: error.localizedDescription))
            }
            return nil
        }
    }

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

    private static let downloadConcurrency = 4

    struct PendingBatch: Codable, Sendable {
        let id: UUID
        let label: String
        let items: [MediaItem]
        var automatic: Bool? = nil
        var attempts: Int? = nil
    }

    private nonisolated static let triesPerBatch = 3

    nonisolated static func remainingBatch(_ saved: PendingBatch, failedIDs: Set<String>, online: Bool = true) -> PendingBatch? {
        let tries = (saved.attempts ?? 0) + (online ? 1 : 0)
        let failed = saved.items.filter { failedIDs.contains($0.id) }
        guard !failed.isEmpty, tries < triesPerBatch else { return nil }
        return PendingBatch(id: saved.id, label: saved.label, items: failed, automatic: saved.automatic, attempts: tries)
    }
    private nonisolated static let pendingBatchesKey = "amr.pendingDownloadBatches.v1"

    private nonisolated static let pendingBatchesFile = SavedFile<[PendingBatch]>("Pending Downloads.json", format: .json)

    nonisolated static func pendingBatches(file: SavedFile<[PendingBatch]> = pendingBatchesFile,
                                           defaults: FileDefaults = .shared) -> [PendingBatch] {
        if let saved = file.value { return saved }
        guard let data = defaults.data(forKey: pendingBatchesKey),
              let old = try? JSONDecoder().decode([PendingBatch].self, from: data) else {
            #if DEBUG
            SavedMoveLog.log(pendingBatchesKey, "Pending Downloads.json", ok: false)
            #endif
            return []
        }
        #if DEBUG
        SavedMoveLog.log(pendingBatchesKey, "Pending Downloads.json", ok: true)
        #endif
        file.save(old)
        defaults.removeObject(forKey: pendingBatchesKey)
        return old
    }

    private nonisolated static func storePendingBatches(_ batches: [PendingBatch]) {
        pendingBatchesFile.save(batches)
    }

    private static func savePendingBatch(label: String, items: [MediaItem], automatic: Bool) -> UUID {
        let batch = PendingBatch(id: UUID(), label: label, items: items, automatic: automatic)
        storePendingBatches(pendingBatches() + [batch])
        return batch.id
    }

    private static func finishPendingBatch(_ id: UUID, failedIDs: Set<String>) {
        storePendingBatches(pendingBatches().compactMap { batch in
            batch.id == id ? remainingBatch(batch, failedIDs: failedIDs, online: NetworkPath.isOnline != false) : batch
        })
    }

    private static func removePendingBatch(_ id: UUID) {
        storePendingBatches(pendingBatches().filter { $0.id != id })
    }

    private nonisolated static let removedSongsFile = SavedFile<[String]>("Removed Songs.json", format: .json)
    private nonisolated static let cancelledIDs = Locked<Set<String>?>(nil)

    private nonisolated static func withRemoved<T>(_ body: (inout Set<String>) -> T) -> T {
        cancelledIDs.withLock { cached in
            var removed = cached ?? Set(removedSongsFile.value ?? [])
            let before = removed
            let out = body(&removed)
            cached = removed
            if removed != before { removedSongsFile.save(removed.sorted()) }
            return out
        }
    }

    nonisolated static func isRemovedFromLibrary(_ id: String) -> Bool {
        withRemoved { $0.contains(id) }
    }

    static func userAskedFor(ids: [String]) {
        uncancel(ids: ids)
        AutoLibraryDownloader.allowAgain(ids: ids)
    }

    nonisolated static func cancelDownloads(ids: Set<String>) {
        guard !ids.isEmpty else { return }
        withRemoved { $0.formUnion(ids) }
        storePendingBatches(pendingBatches().compactMap { batch in
            let kept = batch.items.filter { !ids.contains($0.id) }
            return kept.isEmpty ? nil : PendingBatch(id: batch.id, label: batch.label, items: kept, automatic: batch.automatic, attempts: batch.attempts)
        })
        Task { @MainActor in shared.clearJobs(ids) }
    }

    private var transfers: [String: Task<URL, Error>] = [:]

    func cancel(ids: Set<String>) {
        guard !ids.isEmpty else { return }
        Self.cancelDownloads(ids: ids)
        for id in ids { transfers.removeValue(forKey: id)?.cancel() }
        clearJobs(ids)
    }

    nonisolated static func uncancel(ids: [String]) {
        withRemoved { $0.subtract(ids) }
    }

    private func clearJobs(_ ids: Set<String>) {
        jobsLock.withLock { _ in
            for id in ids where jobs[id]?.isCompleted != true { jobs.removeValue(forKey: id) }
        }
    }

    nonisolated static func resumable(_ batches: [PendingBatch], autoDownloadOn: Bool) -> [PendingBatch] {
        batches.filter { $0.automatic != true }
    }

    private var resumeWhenOnline: AnyCancellable?

    func resumePendingBatches() async {
        guard NetworkPath.isOnline != false else {
            resumeWhenOnline = NotificationCenter.default.publisher(for: .AMRNetworkPathChanged)
                .filter { _ in NetworkPath.isOnline == true }
                .first()
                .sink { [weak self] _ in Task { await self?.resumePendingBatches() } }
            return
        }
        resumeWhenOnline = nil
        let saved = Self.pendingBatches()
        let run = Self.resumable(saved, autoDownloadOn: ModSettings.shared.autoDownloadLibrary)
        for batch in saved where !run.contains(where: { $0.id == batch.id }) { Self.removePendingBatch(batch.id) }
        for batch in run {
            await downloadBatch(batch.items, label: batch.label, keepLatestOnly: false,
                                resuming: batch.id, automatic: batch.automatic == true)
        }
    }

    static func discardAutomaticBatches() {
        storePendingBatches(pendingBatches().filter { $0.automatic != true })
    }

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
        if resumeID == nil, !automatic {
            Self.userAskedFor(ids: filtered.map(\.id))
        }
        let items = filtered.filter { !Self.isRemovedFromLibrary($0.id) }
        guard !items.isEmpty else { return }
        let batchID = resumeID ?? Self.savePendingBatch(label: label, items: items, automatic: automatic)
        let index = Self.loadRemap()
        DatabaseStore.addToLibrary(items.filter { item in
            guard item.source.isStream else { return false }
            guard let path = index[item.id] else { return true }
            return !FileManager.default.fileExists(atPath: path)
        })
        for item in items where item.source.isStream && index[item.id] == nil && jobs[item.id]?.isCompleted != true {
            setJob(id: item.id, JobProgress(progress: 0, isCompleted: false))
        }
        let writes = DownloadBatchWrites()
        var completed = 0
        var succeeded = 0
        var failedIDs: Set<String> = []
        batchStatus.set("Downloading \(label) (0/\(items.count))…", for: batchID)
        await withTaskGroup(of: (id: String, ok: Bool).self) { group in
            var upcoming = items.makeIterator()
            for _ in 0..<Self.downloadConcurrency {
                guard let item = upcoming.next() else { break }
                group.addTask { (id: item.id, ok: await self.downloadOne(item, resolvedURLs: resolvedURLs, writes: writes)) }
            }
            for await result in group {
                if Task.isCancelled { group.cancelAll(); break }
                if result.ok { succeeded += 1 } else { failedIDs.insert(result.id) }
                completed += 1
                batchStatus.set("Downloading \(label) (\(completed)/\(items.count))…", for: batchID)
                if let next = upcoming.next() {
                    group.addTask { (id: next.id, ok: await self.downloadOne(next, resolvedURLs: resolvedURLs, writes: writes)) }
                }
            }
        }
        batchStatus.set(nil, for: batchID)
        if !Task.isCancelled { Self.finishPendingBatch(batchID, failedIDs: failedIDs) }
        Self.flushBatchWrites(repairs: writes.repairs, retiredIDs: writes.retiredIDs)
        if refreshAfter {
            await MediaLibrary.shared.refresh(forceScan: true)
        }
        if succeeded > 0 {
            LibraryState.shared.apply(.downloadBatchFinished)
        }
    }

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
        var repaired = item
        repaired.id = existing?.id ?? DatabaseStore.localID(savedURL)
        repaired.title = cleanTitle
        repaired.artistName = item.artistName.isEmpty ? (existing?.artistName ?? "") : item.artistName
        repaired.albumTitle = repairedAlbum
        repaired.albumArtistName = MediaItem.coalesce(item.albumArtistName,
                                                      item.artistName.isEmpty ? nil : item.artistName,
                                                      existing?.albumArtistName)
        repaired.duration = existing?.duration ?? item.duration
        repaired.artworkURL = repairedArt ?? existing?.artworkURL
        repaired.source = .localFile(fileURL: URL(fileURLWithPath: DatabaseStore.canonicalLocalPath(savedURL.path)))
        repaired.discNumber = item.discNumber ?? existing?.discNumber
        repaired.trackNumber = item.trackNumber ?? existing?.trackNumber
        repaired.genre = MediaItem.coalesce(item.genre, existing?.genre)
        repaired.year = item.year ?? existing?.year
        repaired.dateAdded = existing?.dateAdded ?? Date()
        repaired.isExplicit = existing?.isExplicit ?? item.isExplicit
        repaired.isrc = item.isrc ?? existing?.isrc
        return (repaired, mtime)
    }

    private static func repairDatabaseRow(_ repair: DownloadBatchWrites.PendingRepair) {
        DatabaseStore.mutate { entries in
            entries = applyingBatchWrites(to: entries, repairs: [repair], retiredIDs: [], isCancelled: isRemovedFromLibrary)
        }
    }

    static func flushBatchWrites(repairs: [OfflineDownloadManager.DownloadBatchWrites.PendingRepair],
                                 retiredIDs: Set<String>) {
        guard !repairs.isEmpty || !retiredIDs.isEmpty else { return }
        #if DEBUG
        let t0 = CFAbsoluteTimeGetCurrent()
        #endif
        for r in repairs where isRemovedFromLibrary(r.item.id) {
            try? FileManager.default.removeItem(at: r.savedURL)
            forgetDownload(remoteID: r.item.id)
        }
        DatabaseStore.mutate { entries in
            entries = applyingBatchWrites(to: entries, repairs: repairs, retiredIDs: retiredIDs, isCancelled: isRemovedFromLibrary)
        }
        #if DEBUG
        TouchLog.log("database batch flush \(repairs.count) repairs + \(retiredIDs.count) retires in \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
        #endif
    }

    nonisolated static func applyingBatchWrites(to entries: [String: DatabaseStore.StoredEntry],
                                                repairs: [DownloadBatchWrites.PendingRepair],
                                                retiredIDs: Set<String>,
                                                isCancelled: (String) -> Bool) -> [String: DatabaseStore.StoredEntry] {
        var entries = entries
        if !retiredIDs.isEmpty {
            entries = entries.filter { _, entry in !retiredIDs.contains(entry.item.id) }
        }
        for r in repairs where !isCancelled(r.item.id) {
            let key = DatabaseStore.canonicalLocalPath(r.savedURL.path)
            let existing = entries[key]?.item
            guard let built = Self.makeRepairedItem(savedURL: r.savedURL,
                                               cleanTitle: r.cleanTitle,
                                               item: r.item,
                                               repairedAlbum: r.repairedAlbum,
                                               repairedArt: r.repairedArt,
                                               existing: existing) else { continue }
            entries[key] = DatabaseStore.StoredEntry(modified: built.modified,
                                                    item: built.item,
                                                    version: DatabaseStore.databaseVersion,
                                                    ownTags: DatabaseStore.OwnTags(built.item))
        }
        return entries
    }

    private func downloadOne(_ item: MediaItem, resolvedURLs: [String: URL], writes: DownloadBatchWrites) async -> Bool {
        let hint: URL?
        if case .catalogTrack(_, let trackID, _) = item.source {
            hint = resolvedURLs[trackID] ?? resolvedURLs[item.id]
        } else {
            hint = resolvedURLs[item.id]
        }
        return await download(item, resolvedStreamURL: hint, refreshAfter: false, writes: writes) != nil
    }

    private func updateProgress(id: String, fraction: Double) {
        jobsLock.withLock { _ in
            guard var current = jobs[id], !current.isCompleted else { return }
            let clamped = max(0.05, min(0.99, fraction))
            guard abs(clamped - current.progress) >= 0.05 else { return }
            current.progress = clamped
            jobs[id] = current
        }
    }

    nonisolated static func artistFolderName(_ raw: String) -> String {
        let name = sanitizePathComponent(raw)
        let taken = DatabaseStore.appFolderNames.contains { $0.caseInsensitiveCompare(name) == .orderedSame }
        return taken ? name + "_" : name
    }

    nonisolated static func sanitizePathComponent(_ raw: String) -> String {
        let invalid = CharacterSet(charactersIn: "/\\:*?\"<>|")
        let cleaned = raw.components(separatedBy: invalid).joined(separator: "_")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.isEmpty || cleaned == "." || cleaned == ".." { return "Untitled" }
        let dots = cleaned.prefix { $0 == "." }.count
        var name = String(repeating: "_", count: dots) + String(cleaned.dropFirst(dots).prefix(max(0, 90 - dots)))
        while name.utf8.count > maxNameBytes { name.removeLast() }
        return name
    }

    private nonisolated static let maxNameBytes = 200
}

extension MediaItem {
    var listsAsMusicVideo: Bool {
        isMusicVideo || OfflineDownloadManager.downloadedMusicVideoIDs().contains(id)
    }
}
