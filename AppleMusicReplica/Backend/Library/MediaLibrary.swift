import Combine
import Foundation

struct LocalAlbum: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let artistName: String
    let artworkURL: URL?
    let tracks: [MediaItem]
    var shelfYear: Int? = nil

    static func id(forKey key: String) -> String { "album.\(key)" }

    func replacing(artworkURL: URL?) -> LocalAlbum {
        LocalAlbum(id: id, title: title, artistName: artistName, artworkURL: artworkURL, tracks: tracks, shelfYear: shelfYear)
    }

    func replacing(tracks: [MediaItem]) -> LocalAlbum {
        LocalAlbum(id: id, title: title, artistName: artistName, artworkURL: artworkURL, tracks: tracks, shelfYear: shelfYear)
    }

    var year: Int? {
        tracks.compactMap(\.year).max() ?? shelfYear
    }

    var duration: TimeInterval {
        tracks.reduce(0) { $0 + ($1.duration ?? 0) }
    }
}

extension ArtistCredits {
    private static let known = Locked<Set<String>>([])

    private static func names(in tracks: [MediaItem]) -> Set<String> {
        var names = Set<String>()
        for t in tracks {
            for raw in [t.artistName, t.albumArtistName ?? ""] {
                let n = raw.tagFolded
                if !n.isEmpty, !n.contains(", ") { names.insert(n) }
            }
        }
        return names
    }

    static func learn(from tracks: [MediaItem]) {
        let found = names(in: tracks)
        known.withLock { $0.formUnion(found) }
    }

    static func relearn(from tracks: [MediaItem]) {
        known.set(names(in: tracks))
    }

    static func primary(_ credit: String) -> String {
        primary(credit, known: known.current)
    }

    static func names(_ credit: String) -> [String] {
        names(credit, known: known.current)
    }
}

extension MediaItem {
    var libraryArtist: String {
        let aa = albumArtistName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let useAA = !aa.isEmpty && aa.caseInsensitiveCompare("Various Artists") != .orderedSame
        return ArtistCredits.primary(useAA ? aa : artistName)
    }
}

@MainActor
private final class LibraryScanAccumulator {
    var cached: [MediaItem]
    var list: ScanProgressList?
    var pending: [MediaItem] = []
    var lastPublish: Date = .distantPast
    init(_ cached: [MediaItem]) { self.cached = cached }

    func take() -> (cached: [MediaItem], list: ScanProgressList?, pending: [MediaItem]) {
        defer {
            cached = []
            list = nil
            pending = []
        }
        return (cached, list, pending)
    }
}

@MainActor
final class MediaLibrary: ObservableObject {
    static let shared = MediaLibrary()

    @Published private(set) var albums: [LocalAlbum] = [] {
        didSet {
            guard albums != oldValue else { return }
            #if DEBUG
            Self.logAlbumChange(from: oldValue, to: albums)
            #endif
            LibraryState.shared.apply(.albums(albums))
            if !albums.isEmpty { LaunchProbe.mark("library albums published (\(albums.count))") }
            recentCache = nil
            rebuildAlbumIndex()
            if isFullyLoaded { saveFirstScreen() }
        }
    }
    private var recentCache: [LocalAlbum]?
    var recentAlbums: [LocalAlbum] {
        if let hit = recentCache { return hit }
        let sorted = Self.recentIndices(albums).map { albums[$0] }
        recentCache = sorted
        return sorted
    }

    nonisolated static func recentIndices(_ albums: [LocalAlbum]) -> [Int] {
        let newest = albums.map { $0.tracks.compactMap(\.dateAdded).max() ?? .distantPast }
        return albums.indices.sorted { newest[$0] > newest[$1] }
    }

    private(set) var isFullyLoaded = false
    private var fullLoad: Task<Void, Never>?

    func ready() async {
        await fullLoad?.value
    }
    private(set) var albumIndex: LibraryAlbumIndex = .empty
    private(set) var albumsVersion = 0
    var albumIndexIsCurrent: Bool { albumIndex.version == albumsVersion }

    func versions(of album: LocalAlbum) -> [LocalAlbum] {
        albumIndexIsCurrent ? albumIndex.versions(of: album) : AlbumVersions.versions(of: album, in: albums)
    }
    private var indexWaiters: [CheckedContinuation<Void, Never>] = []

    func indexed() async {
        guard !albumIndexIsCurrent else { return }
        await withCheckedContinuation { indexWaiters.append($0) }
    }
    @Published private(set) var isScanning = false {
        didSet {
            if oldValue != isScanning { LibraryState.shared.apply(.albumIndexChanged) }
        }
    }
    @Published private(set) var lastImportError: String?

    private init() {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        #endif
        if let first = LibraryFirstScreen.saved() {
            albums = first.albums
            recentCache = first.recent
            #if DEBUG
            TouchLog.log("library first screen \(Self.ms(since: started)) albums=\(first.albums.count)")
            #endif
        }
        fullLoad = Task { await self.loadInBackground() }
        rebuildAlbumIndex()
        LibraryState.shared.apply(.albums(albums))
    }

    #if DEBUG
    private static func logAlbumChange(from old: [LocalAlbum], to new: [LocalAlbum]) {
        let before = Dictionary(old.map { ($0.id, $0) }, uniquingKeysWith: { a, _ in a })
        var what = "added"
        var title = ""
        var changed = 0
        for album in new {
            guard let prior = before[album.id] else { changed += 1; if title.isEmpty { title = album.title }; continue }
            guard prior != album else { continue }
            changed += 1
            if title.isEmpty {
                title = album.title
                if prior.title != album.title { what = "title" }
                else if prior.artistName != album.artistName { what = "artist" }
                else if prior.artworkURL != album.artworkURL { what = "artwork \(prior.artworkURL?.lastPathComponent ?? "nil") -> \(album.artworkURL?.lastPathComponent ?? "nil")" }
                else if prior.tracks.count != album.tracks.count { what = "track count \(prior.tracks.count) -> \(album.tracks.count)" }
                else if let i = prior.tracks.indices.first(where: { prior.tracks[$0] != album.tracks[$0] }) {
                    let a = prior.tracks[i], b = album.tracks[i]
                    let mirrorA = Mirror(reflecting: a).children, mirrorB = Array(Mirror(reflecting: b).children)
                    let field = zip(mirrorA, mirrorB).first { String(describing: $0.value) != String(describing: $1.value) }?.0.label ?? "?"
                    what = field == "id" ? "track \(a.title) id \(a.id.suffix(70)) -> \(b.id.suffix(70)) prefix \(a.id.prefix(48)) -> \(b.id.prefix(48))" : "track \(a.title) field \(field)"
                } else { what = "order" }
            }
        }
        let callers = Self.callers(Thread.callStackSymbols, skip: 3, take: 3)
        TouchLog.log("library albums changed n=\(changed) of \(new.count) was \(old.count) first=\(title) what=\(what) by \(callers.joined(separator: " < "))")
    }
    #endif

    #if DEBUG
    nonisolated static func callers(_ symbols: [String], skip: Int, take: Int) -> [String] {
        symbols.dropFirst(skip).prefix(take)
            .map { $0.split(separator: " ", omittingEmptySubsequences: true).dropFirst(3).first.map(String.init) ?? "?" }
    }
    #endif

    nonisolated static func databaseChanged() {
        #if DEBUG
        let callers = callers(Thread.callStackSymbols, skip: 1, take: 4)
        TouchLog.log("library reload asked by \(callers.joined(separator: " < "))")
        #endif
        Task { @MainActor in shared.scheduleRepublish() }
    }

    private func loadInBackground() async {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        #endif
        let (loaded, prints) = await Work.background { Self.loadLibrary() }
        isFullyLoaded = true
        albums = loaded
        publishedFingerprint = prints
        #if DEBUG
        TouchLog.log("library launch load \(Self.ms(since: started)) albums=\(loaded.count) off-main")
        #endif
    }

    private nonisolated static func loadLibrary() -> ([LocalAlbum], Set<String>) {
        LibraryScanner.ensureVisibleFolder()
        DatabaseStore.migrateTrackNumberPrefixes()
        let cached = DatabaseStore.cachedTracks()
        guard !cached.isEmpty else { return ([], []) }
        ArtistCredits.relearn(from: cached)
        return (group(intoAlbums: cached), fingerprint(of: cached))
    }

    private nonisolated static func ms(since started: CFAbsoluteTime) -> Int {
        Int((CFAbsoluteTimeGetCurrent() - started) * 1000)
    }

    private func saveFirstScreen() {
        LibraryFirstScreen.save(albums: albums)
    }

    private func rebuildAlbumIndex() {
        albumsVersion += 1
        let version = albumsVersion
        let snapshot = albums
        Work.later(.userInitiated) {
            #if DEBUG
            let started = CFAbsoluteTimeGetCurrent()
            #endif
            let index = LibraryAlbumIndex(albums: snapshot, version: version)
            #if DEBUG
            TouchLog.log("album build index \(Int((CFAbsoluteTimeGetCurrent() - started) * 1000)) off-main albums=\(snapshot.count)")
            #endif
            await self.publishAlbumIndex(index)
        }
        Work.later(.utility) {
            await AlbumQualityScanner.preload(snapshot.map(\.tracks))
        }
    }

    private func publishAlbumIndex(_ index: LibraryAlbumIndex) {
        guard index.version == albumsVersion else { return }
        albumIndex = index
        indexWaiters.forEach { $0.resume() }
        indexWaiters = []
        LibraryState.shared.apply(.albumIndexChanged)
    }

    private var republishRunning = false
    private var republishDirty = false
    private func scheduleRepublish() {
        republishDirty = true
        guard !republishRunning else { return }
        republishRunning = true
        Task { @MainActor in
            await self.ready()
            while self.republishDirty {
                self.republishDirty = false
                await self.publishFromDatabase()
            }
            self.republishRunning = false
            LibraryState.shared.apply(.refreshed)
        }
    }

    private var publishGeneration = 0
    private func publishFromDatabase() async {
        publishGeneration += 1
        let mine = publishGeneration
        let (cached, prints) = await Self.cachedSnapshot()
        guard mine == publishGeneration, prints != publishedFingerprint else { return }
        let next = await Work.background(.userInitiated) { Self.group(intoAlbums: cached) }
        guard mine == publishGeneration else { return }
        publishedFingerprint = prints
        albums = next
    }

    func refreshAfterTagEdit() async {
        await ready()
        await publishFromDatabase()
        LibraryState.shared.apply(.refreshed)
    }

    func refresh(forceScan: Bool = false) async {
        defer { LibraryState.shared.apply(.refreshed) }
        await ready()
        guard forceScan || !hasScannedOnce else {
            await publishFromDatabase()
            return
        }
        guard scanQueue.request(forced: forceScan) else {
            await scanRun?.value
            return
        }
        let run = Task { @MainActor in
            Activity.scanStarted()
            repeat { await self.scanOnce() } while self.scanQueue.finish()
            if self.isScanning { self.isScanning = false }
            Activity.scanEnded()
        }
        scanRun = run
        await run.value
    }

    private func scanOnce() async {
        let cached = await Work.background(.userInitiated) { Self.relearnedTracks() }
        let growing = LibraryScanAccumulator(cached)
        let tracks = await LibraryScanner.scanIncremental(onPlanned: {
            if !self.isScanning { self.isScanning = true }
        }) { batch in
            growing.pending.append(contentsOf: batch)
            guard Date().timeIntervalSince(growing.lastPublish) > 1.0 else { return }
            growing.lastPublish = Date()
            let taken = growing.take()
            let shown = self.albums
            let (list, grouped) = await Work.background(.userInitiated) { () -> (ScanProgressList, [LocalAlbum]?) in
                var list = taken.list ?? ScanProgressList(taken.cached)
                let pending = taken.pending
                let overrides = DatabaseStore.loadTagOverrides()
                let byFilename = TagOverrideMatch.keysByFilename(overrides.keys)
                list.merge(pending.map { DatabaseStore.applyingOverride(to: $0, overrides: overrides, byFilename: byFilename) })
                let snapshot = list.tracks
                ArtistCredits.relearn(from: snapshot)
                let next = Self.group(intoAlbums: snapshot)
                return (list, Self.shape(of: next) == Self.shape(of: shown) ? nil : next)
            }
            growing.list = list
            if let grouped {
                self.publishGeneration += 1
                self.publishedFingerprint = []
                self.albums = grouped
            }
        }
        await publishFromDatabase()
        hasScannedOnce = true
        #if DEBUG
        TouchLog.log("library incremental scan finished: \(tracks.count) tracks -> \(albums.count) albums")
        #endif
    }

    func republishCachedLibrary() async {
        await ready()
        await publishFromDatabase()
    }

    private nonisolated static func relearnedTracks() -> [MediaItem] {
        let cached = DatabaseStore.cachedTracks()
        ArtistCredits.relearn(from: cached)
        return cached
    }

    private nonisolated static func cachedSnapshot() async -> ([MediaItem], Set<String>) {
        await Work.background(.userInitiated) {
            let cached = relearnedTracks()
            return (cached, fingerprint(of: cached))
        }
    }

    private nonisolated static func shape(of albums: [LocalAlbum]) -> [String: [String]] {
        Dictionary(albums.map { ($0.id, $0.tracks.map(\.id).sorted()) }, uniquingKeysWith: { first, _ in first })
    }

    private nonisolated static func applyingAlbumViewDiscs(_ albums: [LocalAlbum],
                                                           _ viewDiscs: [String: Int]) -> [LocalAlbum] {
        guard !viewDiscs.isEmpty else { return albums }
        return albums.map { album in
            let disc = album.tracks.lazy.compactMap(ArtworkStore.albumKey(for:)).compactMap { viewDiscs[$0] }.first
                ?? viewDiscs[ArtworkStore.albumKey(title: album.title)] ?? 1
            guard disc > 1 else { return album }
            guard let art = album.tracks
                .first(where: { ($0.discNumber ?? 1) == disc && $0.artworkURL != nil })?.artworkURL
            else { return album }
            return album.replacing(artworkURL: art)
        }
    }

    nonisolated static func fingerprint(of tracks: [MediaItem]) -> Set<String> {
        var keys = Set(tracks.map { "\($0.hashValue)\0\(Self.groupingKey(for: $0))" })
        keys.insert("viewDiscs\0\(ArtworkStore.albumViewDiscs().sorted { $0.key < $1.key })")
        return keys
    }

    private(set) var hasScannedOnce = false
    private var scanQueue = ScanQueue()
    private var scanRun: Task<Void, Never>?
    private var publishedFingerprint: Set<String> = []

    func importFiles(at urls: [URL]) async {
        var failed = 0
        for url in urls {
            do {
                _ = try await LibraryScanner.importAnyItem(from: url)
            } catch {
                failed += 1
            }
        }
        lastImportError = failed > 0
            ? "\(failed) of \(urls.count) item(s) could not be imported"
            : nil
        await refresh(forceScan: true)
    }

    private nonisolated static func libraryFolders(of item: MediaItem) -> [String]? {
        guard let url = item.localFileURL,
              let parts = DatabaseStore.pathComponents(of: url.path, under: DatabaseStore.folder.path) else { return nil }
        return parts.dropLast().map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    }

    nonisolated static func folderAlbumName(for item: MediaItem) -> String? {
        guard let name = libraryFolders(of: item)?.last, !name.isEmpty else { return nil }
        return name
    }

    nonisolated static func folderAlbumArtist(for item: MediaItem) -> String? {
        guard let folders = libraryFolders(of: item), folders.count >= 2 else { return nil }
        let name = folders[folders.count - 2]
        return name.isEmpty ? nil : name
    }

    nonisolated static func groupingKey(for item: MediaItem) -> String {
        groupingKey(for: item, override: DatabaseStore.tagOverride(for: item))
    }

    nonisolated static func groupingKey(for item: MediaItem, override: DatabaseStore.TagOverride?) -> String {
        if let ov = override, ov.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false {
            return ArtworkStore.albumKey(for: DatabaseStore.applyingFields(ov, to: item)) ?? ""
        }
        if let folder = folderAlbumName(for: item),
           let folderArtist = folderAlbumArtist(for: item) {
            return (folderArtist + "\0" + folder).lowercased()
        }
        return ArtworkStore.albumKey(for: item)
            ?? folderAlbumName(for: item)?.lowercased() ?? ""
    }

    private nonisolated static func albumFolders(of item: MediaItem) -> Set<String> {
        guard let folders = libraryFolders(of: item) else { return [] }
        guard !folders.isEmpty else { return ["/"] }
        return Set([folders, Array(folders.dropLast())].filter { !$0.isEmpty }.map { $0.joined(separator: "/") })
    }

    nonisolated static func fillingAlbumArtist(_ tracks: [MediaItem]) -> [MediaItem] {
        var artistsByTitle: [String: Set<String>] = [:]
        var discsByTitle: [String: Set<Int>] = [:]
        var foldersByTitle: [String: Set<String>] = [:]
        for t in tracks {
            guard let album = t.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !album.isEmpty, let artist = t.albumArtistName, !artist.isEmpty else { continue }
            artistsByTitle[album.lowercased(), default: []].insert(ArtistCredits.primary(artist))
            discsByTitle[album.lowercased(), default: []].insert(t.discNumber ?? 1)
            foldersByTitle[album.lowercased(), default: []].formUnion(albumFolders(of: t))
        }
        return tracks.map { t in
            guard t.albumArtistName == nil,
                  let album = t.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                  let artists = artistsByTitle[album], artists.count == 1,
                  ArtistCredits.primary(t.artistName).lowercased() == artists.first?.lowercased()
                    || (!(discsByTitle[album]?.contains(t.discNumber ?? 1) ?? true)
                        && !(foldersByTitle[album] ?? []).isDisjoint(with: albumFolders(of: t)))
            else { return t }
            var filled = t
            filled.albumArtistName = artists.first
            return filled
        }
    }

    nonisolated static func creditNames(_ credit: String) -> [String] {
        credit.components(separatedBy: ", ").map {
            $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        }
    }

    nonisolated static func leadCredit(_ credits: Set<String>) -> String? {
        let names: (String) -> [String] = { creditNames($0).flatMap { $0.components(separatedBy: " & ") } }
        guard let shortest = credits.sorted().min(by: { names($0).count < names($1).count })
        else { return nil }
        let lead = names(shortest)
        return credits.allSatisfy { names($0).starts(with: lead) } ? shortest : nil
    }

    nonisolated static func albumTagTitle(_ item: MediaItem) -> String? {
        guard let tag = item.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines),
              !tag.isEmpty else { return nil }
        return tag
    }

    nonisolated static func mergingSameTagFolders(_ groups: [String: [MediaItem]]) -> [String: [MediaItem]] {
        var merged: [String: [MediaItem]] = [:]
        var homeByIdentity: [String: String] = [:]
        for key in groups.keys.sorted() {
            let tracks = groups[key] ?? []
            guard let first = tracks.first,
                  let artistFolder = folderAlbumArtist(for: first),
                  let tag = albumTagTitle(first)?.lowercased(),
                  tracks.allSatisfy({ albumTagTitle($0)?.lowercased() == tag })
            else {
                merged[key, default: []] += tracks
                continue
            }
            let identity = artistFolder.lowercased() + "\0" + tag
            if let home = homeByIdentity[identity] {
                merged[home, default: []] += tracks
            } else {
                homeByIdentity[identity] = key
                merged[key, default: []] += tracks
            }
        }
        return merged
    }

    nonisolated static func mergingGuestCredits(_ groups: [String: [MediaItem]]) -> [String: [MediaItem]] {
        struct Described {
            let key: String
            let title: String
            let credit: String
            let names: [String]
        }
        let described: [Described] = groups.compactMap { key, tracks in
            guard let first = tracks.first,
                  let title = first.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                  !title.isEmpty
            else { return nil }
            let credit = first.coverArtist
            return Described(key: key, title: title, credit: credit, names: creditNames(credit))
        }
        var merged = groups
        for group in described {
            let sameTitle = described.filter { $0.key != group.key && $0.title == group.title }
            let lead = CatalogMerge.guestCreditBase(of: group.credit, among: sameTitle.map(\.credit))
            let bases = sameTitle.filter {
                ($0.names.count < group.names.count && group.names.starts(with: $0.names)) || $0.credit == lead
            }
            guard let base = bases.min(by: { ($0.names.count, $0.key) < ($1.names.count, $1.key) }) else { continue }
            let moved = merged.removeValue(forKey: group.key) ?? []
            merged[base.key, default: []] += moved
        }
        return merged
    }

    nonisolated static func group(intoAlbums tracks: [MediaItem],
                                  viewDiscs: [String: Int] = ArtworkStore.albumViewDiscs()) -> [LocalAlbum] {
        var seen = Set<String>()
        let deduped = tracks.sorted { $0.id < $1.id }.filter { seen.insert(LibraryScanner.identityKey($0)).inserted }

        let downloadIndex = OfflineDownloadManager.loadRemap()
        var liveDownloadFiles: [String: Bool] = [:]
        let unshadowed = deduped.filter { item in
            guard item.source.isStream,
                  let path = downloadIndex[item.id]
            else { return true }
            if let live = liveDownloadFiles[path] { return !live }
            let live = FileManager.default.fileExists(atPath: path)
            liveDownloadFiles[path] = live
            return !live
        }

        let grouped = Self.mergingGuestCredits(Self.mergingSameTagFolders(
            Dictionary(grouping: Self.fillingAlbumArtist(unshadowed)) { Self.groupingKey(for: $0) }))
        let albums = grouped.keys.sorted().compactMap { grouped[$0] }.map { albumTracks in
            let title: String
            if let tag = albumTagTitle(albumTracks[0]),
               albumTracks.allSatisfy({ albumTagTitle($0)?.lowercased() == tag.lowercased() }) {
                title = tag
            } else {
                title = folderAlbumName(for: albumTracks[0])
                    ?? MediaItem.unknownAlbum
            }
            let sorted = TrackOrder.sorted(albumTracks)
            let albumArtist = Set(albumTracks.compactMap(\.albumArtistName))
            let trackArtists = Set(albumTracks.map(\.artistName).filter { !$0.isEmpty }.map { ArtistCredits.primary($0) })
            let artistName: String
            if let artist = Self.leadCredit(albumArtist) {
                artistName = artist
            } else if trackArtists.count == 1, let artist = trackArtists.first {
                artistName = artist
            } else {
                var seen: [String] = []
                for t in sorted {
                    let a = ArtistCredits.primary(t.artistName)
                    if !a.isEmpty && !seen.contains(a) { seen.append(a) }
                }
                artistName = seen.isEmpty
                    ? folderAlbumArtist(for: albumTracks[0]) ?? MediaItem.unknownArtist
                    : Self.leadCredit(Set(seen)) ?? seen.joined(separator: ", ")
            }
            let key = Self.groupingKey(for: albumTracks[0])
            var artCounts: [URL: Int] = [:]
            for url in sorted.compactMap(\.artworkURL) { artCounts[url, default: 0] += 1 }
            let topCount = artCounts.values.max()
            return LocalAlbum(
                id: LocalAlbum.id(forKey: key.isEmpty ? title.lowercased() : key),
                title: title,
                artistName: artistName,
                artworkURL: sorted.compactMap(\.artworkURL).first { artCounts[$0] == topCount },
                tracks: sorted
            )
        }
        return Self.applyingAlbumViewDiscs(Self.droppingStreamTwins(albums), viewDiscs)
            .sorted {
                if AlbumOrder.titleBefore($0.title, $1.title) { return true }
                if AlbumOrder.titleBefore($1.title, $0.title) { return false }
                return $0.id < $1.id
            }
    }

    private nonisolated static func droppingStreamTwins(_ albums: [LocalAlbum]) -> [LocalAlbum] {
        func isFileBacked(_ album: LocalAlbum) -> Bool { album.tracks.allSatisfy { $0.source.isLocalFile } }
        var titleKeys: [String: String] = [:]
        func titleKey(_ item: MediaItem) -> String {
            if let known = titleKeys[item.title] { return known }
            let key = OfflineDownloadManager.sanitizedDownloadTitle(item.title).tagFolded
            titleKeys[item.title] = key
            return key
        }
        func sameSong(_ local: MediaItem, _ streamed: MediaItem) -> Bool {
            guard titleKey(local) == titleKey(streamed) else { return false }
            guard let localNumber = local.trackNumber, let streamedNumber = streamed.trackNumber else { return true }
            return localNumber == streamedNumber && (local.discNumber ?? 1) == (streamed.discNumber ?? 1)
        }
        var result = albums
        let localIndices = result.indices.filter { isFileBacked(result[$0]) }
        guard !localIndices.isEmpty else { return albums }
        let localKeys = localIndices.map { (index: $0, title: result[$0].title.tagFolded, artists: foldedAlbumArtists(result[$0])) }
        var dropped = Set<Int>()
        for i in result.indices where result[i].tracks.allSatisfy({ !$0.source.isLocalFile }) {
            let title = result[i].title.tagFolded
            let artists = foldedAlbumArtists(result[i])
            guard let li = localKeys.first(where: { local in
                local.title == title
                    && (local.artists.isEmpty || artists.isEmpty || !local.artists.isDisjoint(with: artists))
            })?.index else { continue }
            let local = result[li]
            let missing = result[i].tracks.filter { track in !local.tracks.contains { sameSong($0, track) } }
            if !missing.isEmpty {
                let merged = TrackOrder.sorted(local.tracks + missing)
                result[li] = local.replacing(tracks: merged)
            }
            dropped.insert(i)
        }
        return result.indices.filter { !dropped.contains($0) }.map { result[$0] }
    }

    private nonisolated static func foldedAlbumArtists(_ album: LocalAlbum) -> Set<String> {
        Set(album.artistName.split(separator: ",")
            .map { String($0).tagFolded }
            .filter { !$0.isEmpty && $0 != "various artists" })
    }
}

extension MediaLibrary {
    struct DuplicateCopy: Sendable, Equatable {
        let sourceID: String
        let albumTitle: String
    }

    private nonisolated static func duplicateKey(of track: MediaItem) -> String? {
        let title = track.title.tagFolded
        let artist = track.artistName.tagFolded
        guard !title.isEmpty, !artist.isEmpty else { return nil }
        return title + "\n" + artist
    }

    struct DuplicateCandidates: Sendable {
        let byTrack: [String: [VersionDuplicates.Entry]]
        let release: [String: Int]
        let versions: [String: [String]]

        var allEntries: [VersionDuplicates.Entry] {
            var seen = Set<String>()
            return byTrack.keys.sorted().flatMap { byTrack[$0] ?? [] }.filter { seen.insert($0.trackID).inserted }
        }

        func entries(for tracks: [MediaItem]) -> [VersionDuplicates.Entry] {
            var seen = Set<String>()
            var entries: [VersionDuplicates.Entry] = []
            for track in tracks {
                for entry in byTrack[track.id] ?? [] where seen.insert(entry.trackID).inserted {
                    entries.append(entry)
                }
            }
            return entries
        }
    }

    func duplicateCopies(of tracks: [MediaItem]) -> [String: [DuplicateCopy]] {
        guard !isScanning, hasScannedOnce else { return [:] }
        return albumIndex.copies(of: tracks) { SameRecording.known($0, $1) == true }
    }

    func checkDuplicateSounds(of tracks: [MediaItem]) async -> Bool {
        guard !isScanning, hasScannedOnce else { return false }
        var found = false
        for (mine, other) in albumIndex.soundPairs(of: tracks) where SameRecording.known(mine.trackID, other.trackID) == nil {
            guard !Task.isCancelled else { return found }
            guard let a = mine.path, let b = other.path else { continue }
            if await SameRecording.check(mine.trackID, URL(fileURLWithPath: a), other.trackID, URL(fileURLWithPath: b)) {
                found = true
            }
        }
        return found
    }

    func duplicateRecordings() -> [[String]] {
        guard !isScanning, hasScannedOnce else { return [] }
        return albumIndex.recordings { SameRecording.known($0, $1) == true }
    }

    func uncheckedDuplicatePairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)] {
        guard !isScanning, hasScannedOnce else { return [] }
        return albumIndex.allSoundPairs().filter { SameRecording.known($0.0.trackID, $0.1.trackID) == nil }
    }

    func duplicateVersionPairs() -> [(VersionDuplicates.Entry, VersionDuplicates.Entry)] {
        albumIndex.versionPairs()
    }

    nonisolated static func duplicateCandidates(in albums: [LocalAlbum]) -> DuplicateCandidates {
        let videos = OfflineDownloadManager.downloadedMusicVideoIDs()
        var entries: [VersionDuplicates.Entry] = []
        for album in albums {
            for track in album.tracks where DownloadedVideos.countsAsDuplicate(isVideo: track.isMusicVideo || videos.contains(track.id)) {
                if let key = Self.duplicateKey(of: track) {
                    entries.append(.init(albumID: album.id, albumTitle: album.title, trackID: track.id, key: key,
                                         path: track.source.localFileURL?.path))
                }
            }
        }
        var release: [String: Int] = [:]
        let groups = AlbumVersions.groups(albums)
        for (index, group) in groups.enumerated() where group.count > 1 {
            for album in group { release[album.id] = index }
        }
        var byTrack: [String: [VersionDuplicates.Entry]] = [:]
        for group in VersionDuplicates.candidates(entries) {
            for entry in group { byTrack[entry.trackID] = group }
        }
        return DuplicateCandidates(byTrack: byTrack, release: release,
                                   versions: AlbumEditions.members(of: groups, id: \.id))
    }
}

extension MediaLibrary {
    func loadedAlbum(_ album: LocalAlbum) async -> LocalAlbum {
        await ready()
        return albums.first { $0.id == album.id } ?? album
    }

    func album(containing track: MediaItem) -> LocalAlbum? {
        if let own = albums.first(where: { $0.tracks.contains { $0.id == track.id } }) { return own }
        let key = Self.groupingKey(for: track)
        guard !key.isEmpty else { return nil }
        return albums.first { $0.id == LocalAlbum.id(forKey: key) }
    }

    func artistName(for track: MediaItem) -> String? {
        let wanted = [track.libraryArtist, ArtistCredits.primary(track.artistName)]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
        for album in albums {
            if let hit = album.tracks.first(where: { wanted.contains($0.libraryArtist.lowercased()) }) {
                return hit.libraryArtist
            }
        }
        return nil
    }
}
