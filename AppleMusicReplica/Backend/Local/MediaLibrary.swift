import Combine
import Foundation
import QuartzCore

/// An album as shown in the UI: local tracks grouped by their album tag.
struct LocalAlbum: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    /// Album artist when the tags agree on one; "Various Artists" for
    /// compilations (many distinct track artists, no album artist).
    let artistName: String
    let artworkURL: URL?
    /// Sorted by disc/track number (falling back to title).
    let tracks: [MediaItem]

    var duration: TimeInterval {
        tracks.reduce(0) { $0 + ($1.duration ?? 0) }
    }
}

/// Library-level artist identity for comma-joined credits ("Playboi Carti, Lil
/// Uzi Vert"). The credit string stays on the track row; Library grouping uses
/// `primary`.
enum ArtistCredits {
    private static let known = Locked<Set<String>>([])

    /// Remember every single-name artist/album-artist value in the library.
    static func learn(from tracks: [MediaItem]) {
        var names = Set<String>()
        for t in tracks {
            for raw in [t.artistName, t.albumArtistName ?? ""] {
                let n = fold(raw)
                if !n.isEmpty, !n.contains(", ") { names.insert(n) }
            }
        }
        known.withLock { $0.formUnion(names) }
    }

    /// Rule: split a ", " credit only after the longest leading part that is
    /// itself a standalone artist elsewhere in the library; otherwise keep it
    /// whole, so "Tyler, The Creator" / "Earth, Wind & Fire" never lose a half.
    static func primary(_ credit: String, known override: Set<String>? = nil) -> String {
        let trimmed = credit.trimmingCharacters(in: .whitespacesAndNewlines)
        let parts = trimmed.components(separatedBy: ", ")
        guard parts.count > 1 else { return trimmed }
        let names = override ?? known.current
        for n in stride(from: parts.count - 1, through: 1, by: -1) {
            let head = parts[..<n].joined(separator: ", ")
            if names.contains(fold(head)) { return head }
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

    private static func fold(_ s: String) -> String {
        s.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }
}

extension MediaItem {
    /// The artist this track files under in Library > Artists: the album artist
    /// when present (not a "Various Artists" compilation), else the track artist.
    var libraryArtist: String {
        let aa = albumArtistName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let useAA = !aa.isEmpty && aa.caseInsensitiveCompare("Various Artists") != .orderedSame
        return ArtistCredits.primary(useAA ? aa : artistName)
    }
}

/// Main-actor box that accumulates tracks as an incremental scan progresses,
/// so the progress callback can republish a growing library without racing.
@MainActor
private final class LibraryScanAccumulator {
    var tracks: [MediaItem]
    /// When the growing library last republished, so a first scan / big folder
    /// drop updates the grid a few times a second instead of regrouping the
    /// whole accumulator on every 8-file batch (O(n²) on a large library).
    var lastPublish: Date = .distantPast
    init(_ tracks: [MediaItem]) { self.tracks = tracks }
}

/// Owns the "albums" view of the local library. Kept deliberately dumb: it
/// asks LibraryScanner to scan the sandbox music folder and regroups; every
/// write path goes through `LibraryScanner` (import) or the Files app (drop).
@MainActor
final class MediaLibrary: ObservableObject {
    static let shared = MediaLibrary()

    @Published private(set) var albums: [LocalAlbum] = [] {
        didSet {
            guard albums != oldValue else { return }
            #if DEBUG
            Self.logAlbumChange(from: oldValue, to: albums)
            #endif
            libraryVersion += 1
            LibraryState.shared.apply(.albums(albums))
            if !albums.isEmpty { LaunchProbe.mark("library albums published (\(albums.count))") }
            // Both derived views below are read on every Library/album
            // render (player ticks included) — drop them with the source.
            recentCache = nil
            rebuildAlbumIndex()
            if isFullyLoaded { saveFirstScreen() }
        }
    }
    private(set) var libraryVersion = 0
    /// Apple's "Recently Added" rail: the same albums, newest file first.
    /// Undated tracks sort last, matching a fresh import's tail.
    /// Memoized on `albums` (see didSet): the sort runs once per library
    /// change, not once per Library render.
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
        let callers = Thread.callStackSymbols.dropFirst(3).prefix(3)
            .map { $0.split(separator: " ", omittingEmptySubsequences: true).dropFirst(3).first.map(String.init) ?? "?" }
        TouchLog.log("library albums changed n=\(changed) of \(new.count) was \(old.count) first=\(title) what=\(what) by \(callers.joined(separator: " < "))")
    }
    #endif

    nonisolated static func databaseChanged() {
        #if DEBUG
        let callers = Thread.callStackSymbols.dropFirst(1).prefix(4)
            .map { $0.split(separator: " ", omittingEmptySubsequences: true).dropFirst(3).first.map(String.init) ?? "?" }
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
        return (applyAlbumViewArtwork(group(intoAlbums: cached)), fingerprint(of: cached))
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
            AlbumQualityScanner.preload(snapshot.map(\.tracks))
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
            try? await Task.sleep(nanoseconds: 50_000_000) // fold a burst of writes into one regroup
            republishPending = false
            await refreshAfterTagEdit()
        }
    }

    /// Refresh in two phases:
    /// 1. INSTANT: show the tracks cached in the metadata database right away
    ///    (no tag reading), so relaunching never makes the user wait.
    /// 2. When `forceScan` (first launch, or returning from the Files app
    ///    where files may have been added): walk the folder, parsing only
    ///    new/changed files, and update albums + database.
    /// Tag-save path: the override write + regroup run OFF the main actor;
    /// only the publish hops back. A full synchronous regroup + index
    /// rebuild on Save is what made tapping Save hitch.
    nonisolated func refreshAfterTagEdit() async {
        await ready()
        let cached = DatabaseStore.cachedTracks()
        let fresh = Self.fingerprint(of: cached)
        let regrouped = await Self.groupAndApplyAlbumArt(cached)
        await MainActor.run {
            if !cached.isEmpty, fresh != self.publishedFingerprint || self.albums.isEmpty {
                self.albums = regrouped
                LocalSearchIndex.shared.rebuild(albums: regrouped)
                self.publishedFingerprint = fresh
            }
            LibraryState.shared.apply(.refreshed)
        }
    }

    func refresh(forceScan: Bool = false) async {
        // Every exit re-runs the player's missing-file check (cheap +
        // idempotent): a refresh that drops the current track's file must
        // flip the bar to the missing-song fallback even on no-change paths.
        defer { LibraryState.shared.apply(.refreshed) }
        await ready()
        let (cached, fresh) = await Self.cachedSnapshot()
        if !cached.isEmpty, fresh != publishedFingerprint || albums.isEmpty {
            // Grouping + the album-view artwork pass are pure; run them off
            // the main actor so a large cached library never blocks first
            // paint (the results are published back on main).
            albums = await Self.groupAndApplyAlbumArt(cached)
            LocalSearchIndex.shared.rebuild(albums: albums)
            publishedFingerprint = fresh
        }
        // warmUp(), LibraryView's .task and the scene-phase handler can all
        // ask to refresh around launch — only ONE full scan runs; the others
        // publish the cached snapshot and return.
        guard !isScanning else { return }
        guard forceScan || !hasScannedOnce else { return }
        // Returning to the foreground / dismissing a sheet fires another
        // forced scan seconds after the last one walked the exact same
        // folder. Skip the redundant walk; imports and folder drops still
        // force a scan on their own path.
        if forceScan, let finished = lastScanFinished,
           Date().timeIntervalSince(finished) < 2.0 {
            return
        }
        isScanning = true
        Activity.scanStarted()
        defer {
            isScanning = false
            lastScanFinished = Date()
            Activity.scanEnded()
        }

        // Rows that finish parsing publish in batches so a first scan / big
        // folder drop shows albums growing on screen instead of a blank grid
        // until the last file lands. The cached rows already on screen seed
        // the growing set; the final result below replaces it wholesale (it
        // also drops rows for files that disappeared). The box keeps the
        // growing list in one main-actor place so the progress callback (also
        // main-actor) can mutate it safely.
        let growing = LibraryScanAccumulator(cached)
        let tracks = await LibraryScanner.scanIncremental { batch in
            let incoming = batch.map { DatabaseStore.applyingOverride(to: $0) }
            growing.tracks = LibraryScanner.mergingProgress(growing.tracks, with: incoming)
            // Half the rate it used to be, and OFF the main actor: grouping a
            // few hundred rows measured 508ms per publish, and this callback
            // runs on the main actor — three of those was the "can't scroll
            // for ten seconds" at launch (build 42). The grid only needs to
            // grow visibly, not every 0.33s.
            guard Date().timeIntervalSince(growing.lastPublish) > 1.0 else { return }
            growing.lastPublish = Date()
            let snapshot = growing.tracks
            let shown = albums
            let grouped = await Work.background(.userInitiated) { () -> [LocalAlbum]? in
                let next = Self.group(intoAlbums: snapshot)
                return Self.shape(of: next) == Self.shape(of: shown) ? nil : next
            }
            // Only publish a genuinely DIFFERENT grid. The growing set is
            // rebuilt from the cached rows on every refresh, so a rescan that
            // re-parses files without changing a single row used to publish
            // identical arrays, one per second — and each publish re-rendered
            // the Library body and every visible album cell (measured:
            // bodyEvals +1 and cellEvals +8 per publish, with a 400-1200ms
            // main-thread stall on the same frame, for the whole scan).
            if let grouped { albums = grouped }
        }
        // The final pass applies the album-view disc artwork + rebuilds the
        // search index. Skip both when the folder produced the exact same
        // tracks we already show (the warm/foreground case) so identical
        // refreshes don't churn the grid or re-index.
        let finalPrint = await Self.fingerprintInBackground(of: tracks)
        if finalPrint != publishedFingerprint || albums.isEmpty {
            albums = await Self.groupAndApplyAlbumArt(tracks)
            LocalSearchIndex.shared.rebuild(albums: albums)
            publishedFingerprint = finalPrint
        }
        hasScannedOnce = true
        print("[MediaLibrary] incremental scan finished: \(tracks.count) track(s) -> \(albums.count) album(s)")
    }

    /// Re-group + republish from the cached database rows unconditionally.
    /// Artwork-only changes (add-to-library cover caching, container-path
    /// healing) keep every track id, so `refresh`'s id-diff would skip the
    /// regroup and the new covers would wait for a relaunch. Called after
    /// such writes so the art is on screen now.
    func republishCachedLibrary() async {
        await ready()
        let (cached, snapshotPrint) = await Self.cachedSnapshot()
        albums = await Self.groupAndApplyAlbumArt(cached)
        LocalSearchIndex.shared.rebuild(albums: albums)
        publishedFingerprint = snapshotPrint
    }

    private nonisolated static func cachedSnapshot() async -> ([MediaItem], Set<String>) {
        await Work.background(.userInitiated) {
            let cached = DatabaseStore.cachedTracks()
            return (cached, fingerprint(of: cached))
        }
    }

    private nonisolated static func shape(of albums: [LocalAlbum]) -> [String: [String]] {
        Dictionary(albums.map { ($0.id, $0.tracks.map(\.id).sorted()) }, uniquingKeysWith: { first, _ in first })
    }

    private nonisolated static func fingerprintInBackground(of tracks: [MediaItem]) async -> Set<String> {
        await Work.background(.userInitiated) { fingerprint(of: tracks) }
    }

    /// Album tiles and headers show the cover of the disc chosen in Settings
    /// (default: the first disc, which is already what the disc-first sorted
    /// rows point at). Now Playing is untouched — each song keeps its own
    /// disc's cover.
    /// Group + apply the album-view-disc artwork off the main actor. Both are
    /// pure (no UI state), so this keeps the main thread free while a large
    /// cached library is prepared.
    private static func groupAndApplyAlbumArt(_ tracks: [MediaItem]) async -> [LocalAlbum] {
        return await Work.background(.userInitiated) {
            applyAlbumViewArtwork(Self.group(intoAlbums: tracks))
        }
    }

    private nonisolated static func applyAlbumViewArtwork(_ albums: [LocalAlbum]) -> [LocalAlbum] {
        // One read of the choices for the whole pass — asking per album
        // re-reads + re-decodes the JSON once per album.
        let viewDiscs = ArtworkStore.albumViewDiscs()
        return albums.map { album in
            let composite = ArtworkStore.albumKey(title: album.title, artist: album.artistName)
            // Pre-composite choices were title-only: read fallback, never written.
            let disc = viewDiscs[composite] ?? viewDiscs[ArtworkStore.albumKey(title: album.title)] ?? 1
            guard disc > 1 else { return album }
            guard let art = album.tracks
                .first(where: { ($0.discNumber ?? 1) == disc && $0.artworkURL != nil })?.artworkURL
            else { return album }
            return LocalAlbum(id: album.id, title: album.title, artistName: album.artistName,
                              artworkURL: art, tracks: album.tracks)
        }
    }

    /// Identity + every grouping/display tag. Two snapshots with equal
    /// fingerprints group identically, so refresh can safely skip.
    nonisolated static func fingerprint(of tracks: [MediaItem]) -> Set<String> {
        // Whole-row hash: every field counts (genre/year edits used to be
        // skipped). Grouping inputs are display inputs too, so the key rides along.
        var keys = Set(tracks.map { "\($0.hashValue)\0\(Self.groupingKey(for: $0))" })
        keys.insert("viewDiscs\0\(ArtworkStore.albumViewDiscs().sorted { $0.key < $1.key })")
        return keys
    }

    /// Whether the full incremental folder scan ran this session.
    private var hasScannedOnce = false
    /// When the last incremental scan finished (redundant-force-scan guard).
    private var lastScanFinished: Date?
    /// Track ids currently represented by `albums`, plus every tag the
    /// grid shows — so a refresh that finds the same files with CHANGED
    /// tags (merge, unmerge, retitle, trim) regroups instead of skipping on
    /// an id-only diff. (Merges used to silently no-op: same ids, skipped
    /// regroup, suggestion still listed.)
    private var publishedFingerprint: Set<String> = []

    /// Import one or more picked/dropped audio files, folders, or .zip archives, then refresh.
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

    /// Files dropped *from within the app's own music folder* (e.g. local
    /// re-arrangement) are already imported — just rescan.
    func rescanIfNeeded(urls: [URL]) async {
        await refresh()
    }

    // MARK: - Grouping

    /// Parent-folder album name for untagged tracks. Nil for module tracks
    /// and for files sitting directly in the library root (no folder to
    /// name them) — those keep the "Unknown Album" bucket.
    nonisolated static func folderAlbumName(for item: MediaItem) -> String? {
        guard let url = item.localFileURL else { return nil }
        let parent = url.deletingLastPathComponent()
        guard parent.path != DatabaseStore.folder.path else { return nil }
        let name = parent.lastPathComponent.trimmingCharacters(
            in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : name
    }

    /// Artist from the folder above the album folder (`Artist/Album/`).
    /// Leak folders carry this structure while their files carry no tags —
    /// without it those albums credit "Various Artists". Nil for module
    /// tracks and for albums sitting directly in the library root.
    nonisolated static func folderAlbumArtist(for item: MediaItem) -> String? {
        guard let url = item.localFileURL else { return nil }
        let albumFolder = url.deletingLastPathComponent()
        guard albumFolder.path != DatabaseStore.folder.path else { return nil }
        let artistFolder = albumFolder.deletingLastPathComponent()
        guard artistFolder.path != DatabaseStore.folder.path else { return nil }
        let name = artistFolder.lastPathComponent.trimmingCharacters(
            in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : name
    }

    /// The one grouping key. Files at curated Artist/Album depth join the
    /// folder (artist + album folder — two artists' "Greatest Hits"
    /// folders stay two albums); shallower files group by the composite
    /// title+artist tag key. Same namespace throughout, so folder and
    /// tag-agreeing files of one album always merge. A file in the WRONG
    /// folder joins that folder (owner's curation wins over tags).
    nonisolated static func groupingKey(for item: MediaItem) -> String {
        if let ov = DatabaseStore.tagOverride(for: item), ov.albumTitle != nil {
            let merged = DatabaseStore.applyingOverride(
                to: item, overrides: [DatabaseStore.overrideKey(for: item): ov])
            return ArtworkStore.albumKey(for: merged) ?? ""
        }
        if let folder = folderAlbumName(for: item),
           let folderArtist = folderAlbumArtist(for: item) {
            return (folderArtist + "\0" + folder).lowercased()
        }
        return ArtworkStore.albumKey(for: item)
            ?? folderAlbumName(for: item)?.lowercased() ?? ""
    }

    nonisolated static func fillingAlbumArtist(_ tracks: [MediaItem]) -> [MediaItem] {
        var artistsByTitle: [String: Set<String>] = [:]
        var discsByTitle: [String: Set<Int>] = [:]
        for t in tracks {
            guard let album = t.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !album.isEmpty, let artist = t.albumArtistName, !artist.isEmpty else { continue }
            artistsByTitle[album.lowercased(), default: []].insert(ArtistCredits.primary(artist))
            discsByTitle[album.lowercased(), default: []].insert(t.discNumber ?? 1)
        }
        return tracks.map { t in
            guard t.albumArtistName == nil,
                  let album = t.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(),
                  let artists = artistsByTitle[album], artists.count == 1,
                  ArtistCredits.primary(t.artistName).lowercased() == artists.first?.lowercased()
                    || !(discsByTitle[album]?.contains(t.discNumber ?? 1) ?? true)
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
        guard let shortest = credits.min(by: { creditNames($0).count < creditNames($1).count })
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
            let credit = first.albumArtistName ?? first.artistName
            return Described(key: key, title: title, names: creditNames(credit))
        }
        var merged = groups
        for group in described {
            let bases = described.filter {
                $0.key != group.key && $0.title == group.title
                    && $0.names.count < group.names.count && group.names.starts(with: $0.names)
            }
            guard let base = bases.min(by: { $0.names.count < $1.names.count }) else { continue }
            let moved = merged.removeValue(forKey: group.key) ?? []
            merged[base.key, default: []] += moved
        }
        return merged
    }

    nonisolated static func group(intoAlbums tracks: [MediaItem]) -> [LocalAlbum] {
        // Dedup by track id BEFORE grouping: the incremental-scan accumulator
        // seeds with the cached rows, then the progress callback appends
        // re-parsed batches of the SAME files during a first-launch forceScan,
        // so the growing list transiently holds each track twice (the final
        // result is keyed by path and comes out clean, but the intermediate
        // publish — what the user sees when they tap into an album — shows
        // two of every song). Collapse to one row per id so the grid and
        // album detail never show the SAME FILE twice. (Scan hygiene, not
        // the duplicate-song feature: a file that legitimately also lives in
        // another album is `duplicateGroups(in:)`' territory, below.)
        ArtistCredits.learn(from: tracks) // before any albumKey: keys depend on it
        var seen = Set<String>()
        let deduped = tracks.filter { seen.insert(LibraryScanner.identityKey($0)).inserted }

        // A downloaded album is ONE album: the files the downloader wrote and
        // the streaming rows they replaced must never list side by side. The
        // download retires its stream row, but a row can outlive that (the
        // batch flushed it differently, it was re-added afterwards, or it was
        // carried in from an older database) — and then the album tiles
        // twice, the dead stream copy failing offline right next to the file
        // that works. A stream row whose remote id already resolves to a
        // downloaded file is that dead twin; the file's own row is the album.
        // `localURL` stats the file, so deleting a download puts its stream
        // row straight back.
        // One decode of the index for the whole pass, and one stat per
        // DISTINCT file: the per-id `localURL` accessor re-decodes the entire
        // UserDefaults plist on every call, which cost ~1.6ms per row here.
        let downloadIndex = OfflineDownloadManager.remoteIDIndexSnapshot()
        var liveDownloadFiles: [String: Bool] = [:]
        let unshadowed = deduped.filter { item in
            guard item.source.isCatalogTrack || item.source.isModuleTrack,
                  let path = downloadIndex[item.id]
            else { return true }
            if let live = liveDownloadFiles[path] { return !live }
            let live = FileManager.default.fileExists(atPath: path)
            liveDownloadFiles[path] = live
            return !live
        }

        // Group by ArtworkStore.albumKey — the single canonical grouping key
        // (album title alone, trimmed + lowercased) — so the grid, cached
        // covers, and artwork pickers always agree. Tracks with NO album tag
        // (leaks usually carry none) fall back to their parent folder name,
        // so a folder of loose tracks groups as its own album instead of
        // one giant "Unknown Album" — same key namespace as tags, so
        // tagged + untagged files of one album merge. Curated-folder
        // override (groupingKey): a tagged file sitting in an Artist/Album
        // folder with a different name joins the folder — leak files carry
        // junk embedded tags (song-title-as-album like "XTCY"), the folder
        // structure is the owner's real curation. Files sitting directly
        // in the library root have no folder to name them and keep "".
        let grouped = Self.mergingGuestCredits(Self.mergingSameTagFolders(
            Dictionary(grouping: Self.fillingAlbumArtist(unshadowed)) { Self.groupingKey(for: $0) }))
        let albums = grouped.values.map { albumTracks in
            let title: String
            if let tag = albumTagTitle(albumTracks[0]),
               albumTracks.allSatisfy({ albumTagTitle($0)?.lowercased() == tag.lowercased() }) {
                title = tag
            } else {
                title = folderAlbumName(for: albumTracks[0])
                    ?? MediaItem.unknownAlbum
            }
            // Features ("A, B" on one track) must not make the album multi-artist.
            let albumArtist = Set(albumTracks.compactMap(\.albumArtistName))
            let trackArtists = Set(albumTracks.map(\.artistName).filter { !$0.isEmpty }.map { ArtistCredits.primary($0) })
            let artistName: String
            if let artist = Self.leadCredit(albumArtist) {
                artistName = artist
            } else if trackArtists.count == 1, let artist = trackArtists.first {
                artistName = artist
            } else {
                // Multi-artist album (no single album artist): mirror Apple —
                // list the contributing artists in track order; the tile's
                // lineLimit truncates the tail.
                var seen: [String] = []
                for t in albumTracks {
                    let a = ArtistCredits.primary(t.artistName)
                    if !a.isEmpty && !seen.contains(a) { seen.append(a) }
                }
                artistName = seen.isEmpty
                    // Untagged leak folders carry no artist tags at all —
                    // credit the Artist/Album folder instead of "Various".
                    ? folderAlbumArtist(for: albumTracks[0]) ?? "Various Artists"
                    : seen.joined(separator: ", ")
            }
            let sorted = albumTracks.sorted {
                if $0.discNumber != $1.discNumber {
                    return ($0.discNumber ?? 1) < ($1.discNumber ?? 1)
                }
                // Numbered tracks stay in number order; a track with no number
                // tag must not interleave by TITLE among numbered ones (it
                // used to land wherever its alphabet put it). Unnumbered rows
                // go after the numbered block of their disc, title-ordered.
                switch ($0.trackNumber, $1.trackNumber) {
                case let (a?, b?) where a != b:
                    return a < b
                case (_, nil):
                    return true
                case (nil, _):
                    return false
                default:
                    return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
                }
            }
            // Id embeds the full grouping key so two artists' same-titled
            // albums stay distinct (the key carries the artist half).
            let key = Self.groupingKey(for: albumTracks[0])
            // The cover is the art MOST rows carry, not simply the first
            // row's: one file with different embedded art used to become the
            // album's cover (I AM MUSIC [V3] showed an art no other row had).
            var artCounts: [URL: Int] = [:]
            for url in sorted.compactMap(\.artworkURL) { artCounts[url, default: 0] += 1 }
            return LocalAlbum(
                id: "album.\(key.isEmpty ? title.lowercased() : key)",
                title: title,
                artistName: artistName,
                artworkURL: artCounts.max { $0.value < $1.value }?.key,
                tracks: sorted
            )
        }
        return Self.droppingStreamTwins(albums)
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    /// Drop a streaming-only album when a file-backed album of the same name
    /// is already in the grid — the second half of the downloaded-album
    /// identity rule above. The two can land in DIFFERENT groups even when
    /// they are one album: downloaded files group under their Artist/Album
    /// folder while catalog rows group by their album tag, so the keys differ
    /// while the title does not. Titles are folded (case + diacritics) and an
    /// artist must be shared when both sides name one, so two different
    /// artists' same-titled releases stay two tiles. A partly-downloaded
    /// album is already a single mixed tile and is left alone.
    private nonisolated static func droppingStreamTwins(_ albums: [LocalAlbum]) -> [LocalAlbum] {
        func isFileBacked(_ album: LocalAlbum) -> Bool { album.tracks.allSatisfy { $0.source.isLocalFile } }
        func songKey(_ item: MediaItem) -> String {
            foldedAlbumIdentity(OfflineDownloadManager.sanitizedDownloadTitle(item.title))
        }
        var result = albums
        let localIndices = result.indices.filter { isFileBacked(result[$0]) }
        guard !localIndices.isEmpty else { return albums }
        var dropped = Set<Int>()
        for i in result.indices where !isFileBacked(result[i]) {
            let title = foldedAlbumIdentity(result[i].title)
            let artists = foldedAlbumArtists(result[i])
            guard let li = localIndices.first(where: { li in
                let local = result[li]
                let localArtists = foldedAlbumArtists(local)
                return foldedAlbumIdentity(local.title) == title
                    && (localArtists.isEmpty || artists.isEmpty || !localArtists.isDisjoint(with: artists))
            }) else { continue }
            // A partly downloaded album is two tiles (files group by folder, streams
            // by tags). Its not-yet-downloaded songs used to vanish with the stream
            // tile, and Auto Download never saw them again (review PR #7). Fold them
            // into the downloaded tile instead; songs already on disk aren't doubled.
            let local = result[li]
            let have = Set(local.tracks.map(songKey))
            let missing = result[i].tracks.filter { !have.contains(songKey($0)) }
            if !missing.isEmpty {
                let merged = (local.tracks + missing).sorted {
                    ($0.discNumber ?? 1, $0.trackNumber ?? Int.max, $0.title)
                        < ($1.discNumber ?? 1, $1.trackNumber ?? Int.max, $1.title)
                }
                result[li] = LocalAlbum(id: local.id, title: local.title, artistName: local.artistName,
                                        artworkURL: local.artworkURL, tracks: merged)
            }
            dropped.insert(i)
        }
        return result.indices.filter { !dropped.contains($0) }.map { result[$0] }
    }

    private nonisolated static func foldedAlbumIdentity(_ raw: String) -> String {
        raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }

    /// The artists an album credits, folded and split so a track list joined
    /// with ", " still compares against a single album artist.
    private nonisolated static func foldedAlbumArtists(_ album: LocalAlbum) -> Set<String> {
        Set(album.artistName.split(separator: ",")
            .map { foldedAlbumIdentity(String($0)) }
            .filter { !$0.isEmpty && $0 != "various artists" })
    }
}

// MARK: - Duplicate songs (same recording in more than one album)

extension MediaLibrary {
    /// One same-song copy living in another album: the copy's backend id (to
    /// archive it from this row's menu) and the album it lives in (for the
    /// "Also in:" line). Consumed by AlbumDetailView.SongDuplicate.
    struct DuplicateCopy: Sendable, Equatable {
        let sourceID: String
        let albumTitle: String
    }

    /// Normalize a tag for comparison: trim, case-fold, then strip
    /// diacritics ("Beyoncé" == "Beyonce", "Café" == "Cafe"). The rest of
    /// the library folds with trim + lowercase (ArtworkStore.albumKey,
    /// LocalSearchIndex); this is that fold plus the diacritic pass, so a
    /// compilation whose tags disagree only on accents still matches.
    private nonisolated static func duplicateFold(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let folded = trimmed.folding(options: [.diacriticInsensitive, .caseInsensitive],
                                     locale: nil)
        return folded
    }

    /// Identity key of a recording: folded title + folded primary artist.
    /// Songs with no artist never match ("" would make every untagged song a
    /// "duplicate" of every other); their key is nil and they are skipped.
    private nonisolated static func duplicateKey(of track: MediaItem) -> String? {
        let title = duplicateFold(track.title)
        let artist = duplicateFold(track.artistName)
        guard !title.isEmpty, !artist.isEmpty else { return nil }
        return title + "\n" + artist
    }

    /// Every copy of `song` in OTHER albums. Deterministic order: albums in
    /// the library's canonical (title-sorted) order — the "Also in:" line and
    /// the per-album archive actions read the same every render.
    func duplicates(of song: Song, in albums: [LocalAlbum]) -> [DuplicateCopy] {
        guard let sourceID = song.sourceID,
              let own = albums.first(where: { $0.tracks.contains { $0.id == sourceID } }),
              let ownTrack = own.tracks.first(where: { $0.id == sourceID }),
              let key = Self.duplicateKey(of: ownTrack)
        else { return [] }
        return albums
            .filter { $0.id != own.id }
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
            .compactMap { album in
                guard let copy = album.tracks.first(where: {
                    Self.duplicateKey(of: $0) == key
                }) else { return nil }
                return DuplicateCopy(sourceID: copy.id, albumTitle: album.title)
            }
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
        return albums.first { $0.id == "album.\(key)" }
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
