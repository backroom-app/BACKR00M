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
        LocalAlbum(id: id, title: title, artistName: artistName, artworkURL: artworkURL, tracks: tracks)
    }

    func replacing(tracks: [MediaItem]) -> LocalAlbum {
        LocalAlbum(id: id, title: title, artistName: artistName, artworkURL: artworkURL, tracks: tracks)
    }

    var year: Int? {
        tracks.compactMap(\.year).max() ?? shelfYear
    }

    var duration: TimeInterval {
        tracks.reduce(0) { $0 + ($1.duration ?? 0) }
    }
}

enum ArtistCredits {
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

    static func primary(_ credit: String, known override: Set<String>? = nil) -> String {
        let trimmed = credit.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.components(separatedBy: ", ")
        guard parts.count > 1 else { return trimmed }
        let names = override ?? known.current
        for n in stride(from: parts.count - 1, through: 1, by: -1) {
            let head = parts[..<n].joined(separator: ", ")
            if names.contains(head.tagFolded) { return head }
        }
        return trimmed
    }

    static func names(_ credit: String, known override: Set<String>? = nil) -> [String] {
        var names: [String] = []
        var rest = credit.trimmingCharacters(in: .whitespacesAndNewlines)
        while !rest.isEmpty {
            let head = primary(rest, known: override)
            names.append(head)
            if head == rest { break }
            rest = String(rest.dropFirst(head.count + 2)).trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return names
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
    var tracks: [MediaItem]
    var lastPublish: Date = .distantPast
    init(_ tracks: [MediaItem]) { self.tracks = tracks }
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

    private var isFullyLoaded = false
    private var fullLoad: Task<Void, Never>?

    func ready() async {
        await fullLoad?.value
    }
    private(set) var albumIndex: LibraryAlbumIndex = .empty
    private var albumsVersion = 0
    var albumIndexIsCurrent: Bool { albumIndex.version == albumsVersion }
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
            fullLoad = Task { await self.loadInBackground() }
        } else {
            let (loaded, prints) = Self.loadLibrary()
            albums = loaded
            if !loaded.isEmpty { publishedFingerprint = prints }
            isFullyLoaded = true
            saveFirstScreen()
            #if DEBUG
            TouchLog.log("library launch load \(Self.ms(since: started)) albums=\(loaded.count) on-main")
            #endif
        }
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
        if !loaded.isEmpty { publishedFingerprint = prints }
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
        let shown = albums
        Work.later { LibraryFirstScreen.save(albums: shown) }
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
        LibraryState.shared.apply(.albumIndexChanged)
    }

    private var republishPending = false
    private func scheduleRepublish() {
        guard !republishPending else { return }
        republishPending = true
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 50_000_000)
            republishPending = false
            await refreshAfterTagEdit()
        }
    }

    nonisolated func refreshAfterTagEdit() async {
        await ready()
        let cached = DatabaseStore.cachedTracks()
        ArtistCredits.relearn(from: cached)
        let fresh = Self.fingerprint(of: cached)
        let regrouped = await Self.groupAndApplyAlbumArt(cached)
        await MainActor.run {
            if !cached.isEmpty, fresh != self.publishedFingerprint || self.albums.isEmpty {
                self.albums = regrouped
                self.publishedFingerprint = fresh
            }
            LibraryState.shared.apply(.refreshed)
        }
    }

    func refresh(forceScan: Bool = false) async {
        defer { LibraryState.shared.apply(.refreshed) }
        await ready()
        let (cached, fresh) = await Self.cachedSnapshot()
        if !cached.isEmpty, fresh != publishedFingerprint || albums.isEmpty {
            albums = await Self.groupAndApplyAlbumArt(cached)
            publishedFingerprint = fresh
        }
        guard forceScan || !hasScannedOnce else { return }
        guard scanQueue.request(forced: forceScan) else {
            await scanRun?.value
            return
        }
        let run = Task { @MainActor in
            self.isScanning = true
            Activity.scanStarted()
            repeat { await self.scanOnce() } while self.scanQueue.finish()
            self.isScanning = false
            Activity.scanEnded()
        }
        scanRun = run
        await run.value
    }

    private func scanOnce() async {
        let (cached, _) = await Self.cachedSnapshot()
        let growing = LibraryScanAccumulator(cached)
        let tracks = await LibraryScanner.scanIncremental { batch in
            let incoming = batch.map { DatabaseStore.applyingOverride(to: $0) }
            growing.tracks = LibraryScanner.mergingProgress(growing.tracks, with: incoming)
            guard Date().timeIntervalSince(growing.lastPublish) > 1.0 else { return }
            growing.lastPublish = Date()
            let snapshot = growing.tracks
            let shown = self.albums
            let grouped = await Work.background(.userInitiated) { () -> [LocalAlbum]? in
                ArtistCredits.relearn(from: snapshot)
                let next = Self.group(intoAlbums: snapshot)
                return Self.shape(of: next) == Self.shape(of: shown) ? nil : next
            }
            if let grouped { self.albums = grouped }
        }
        let finalPrint = await Self.fingerprintInBackground(of: tracks)
        if finalPrint != publishedFingerprint || albums.isEmpty {
            albums = await Self.groupAndApplyAlbumArt(tracks)
            publishedFingerprint = finalPrint
        }
        hasScannedOnce = true
        #if DEBUG
        TouchLog.log("library incremental scan finished: \(tracks.count) tracks -> \(albums.count) albums")
        #endif
    }

    func republishCachedLibrary() async {
        await ready()
        let (cached, snapshotPrint) = await Self.cachedSnapshot()
        albums = await Self.groupAndApplyAlbumArt(cached)
        publishedFingerprint = snapshotPrint
    }

    private nonisolated static func cachedSnapshot() async -> ([MediaItem], Set<String>) {
        await Work.background(.userInitiated) {
            let cached = DatabaseStore.cachedTracks()
            ArtistCredits.relearn(from: cached)
            return (cached, fingerprint(of: cached))
        }
    }

    private nonisolated static func shape(of albums: [LocalAlbum]) -> [String: [String]] {
        Dictionary(albums.map { ($0.id, $0.tracks.map(\.id).sorted()) }, uniquingKeysWith: { first, _ in first })
    }

    private nonisolated static func fingerprintInBackground(of tracks: [MediaItem]) async -> Set<String> {
        await Work.background(.userInitiated) {
            ArtistCredits.relearn(from: tracks)
            return fingerprint(of: tracks)
        }
    }

    private static func groupAndApplyAlbumArt(_ tracks: [MediaItem]) async -> [LocalAlbum] {
        return await Work.background(.userInitiated) {
            Self.group(intoAlbums: tracks)
        }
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

    private var hasScannedOnce = false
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
        guard let shortest = credits.sorted().min(by: { creditNames($0).count < creditNames($1).count })
        else { return nil }
        let lead = creditNames(shortest)
        return credits.allSatisfy { creditNames($0).starts(with: lead) } ? shortest : nil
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
            let names: [String]
        }
        let described: [Described] = groups.compactMap { key, tracks in
            guard let first = tracks.first,
                  let title = first.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                  !title.isEmpty
            else { return nil }
            let credit = first.coverArtist
            return Described(key: key, title: title, names: creditNames(credit))
        }
        var merged = groups
        for group in described {
            let bases = described.filter {
                $0.key != group.key && $0.title == group.title
                    && $0.names.count < group.names.count && group.names.starts(with: $0.names)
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
                    : seen.joined(separator: ", ")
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
                let order = $0.title.localizedCaseInsensitiveCompare($1.title)
                return order == .orderedSame ? $0.id < $1.id : order == .orderedAscending
            }
    }

    private nonisolated static func droppingStreamTwins(_ albums: [LocalAlbum]) -> [LocalAlbum] {
        func isFileBacked(_ album: LocalAlbum) -> Bool { album.tracks.allSatisfy { $0.source.isLocalFile } }
        func titleKey(_ item: MediaItem) -> String {
            OfflineDownloadManager.sanitizedDownloadTitle(item.title).tagFolded
        }
        func sameSong(_ local: MediaItem, _ streamed: MediaItem) -> Bool {
            guard titleKey(local) == titleKey(streamed) else { return false }
            guard let localNumber = local.trackNumber, let streamedNumber = streamed.trackNumber else { return true }
            return localNumber == streamedNumber && (local.discNumber ?? 1) == (streamed.discNumber ?? 1)
        }
        var result = albums
        let localIndices = result.indices.filter { isFileBacked(result[$0]) }
        guard !localIndices.isEmpty else { return albums }
        var dropped = Set<Int>()
        for i in result.indices where result[i].tracks.allSatisfy({ !$0.source.isLocalFile }) {
            let title = result[i].title.tagFolded
            let artists = foldedAlbumArtists(result[i])
            guard let li = localIndices.first(where: { li in
                let local = result[li]
                let localArtists = foldedAlbumArtists(local)
                return local.title.tagFolded == title
                    && (localArtists.isEmpty || artists.isEmpty || !localArtists.isDisjoint(with: artists))
            }) else { continue }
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

    func duplicateCopies(of tracks: [MediaItem]) -> [String: [DuplicateCopy]] {
        guard !isScanning, hasScannedOnce else { return [:] }
        return albumIndex.copies(of: tracks)
    }

    nonisolated static func computeDuplicateCopies(in albums: [LocalAlbum]) -> [String: [DuplicateCopy]] {
        var byKey: [String: [(albumID: String, albumTitle: String, track: MediaItem)]] = [:]
        for album in albums {
            for track in album.tracks {
                if let key = Self.duplicateKey(of: track) {
                    byKey[key, default: []].append((album.id, album.title, track))
                }
            }
        }
        var copies: [String: [DuplicateCopy]] = [:]
        for (_, group) in byKey where group.count > 1 {
            let sortedAlbums = group.sorted {
                $0.albumTitle.localizedCaseInsensitiveCompare($1.albumTitle) == .orderedAscending
            }
            for entry in group {
                copies[entry.track.id] = sortedAlbums
                    .filter { $0.albumID != entry.albumID }
                    .map { DuplicateCopy(sourceID: $0.track.id, albumTitle: $0.albumTitle) }
            }
        }
        return copies
    }
}

extension MediaLibrary {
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
