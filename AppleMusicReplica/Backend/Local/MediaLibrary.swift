import Combine
import Foundation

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

/// Main-actor box that accumulates tracks as an incremental scan progresses,
/// so the progress callback can republish a growing library without racing.
@MainActor
private final class LibraryScanAccumulator {
    var tracks: [MediaItem]
    init(_ tracks: [MediaItem]) { self.tracks = tracks }
}

/// Owns the "albums" view of the local library. Kept deliberately dumb: it
/// asks LibraryScanner to scan the sandbox music folder and regroups; every
/// write path goes through `LibraryScanner` (import) or the Files app (drop).
@MainActor
final class MediaLibrary: ObservableObject {
    static let shared = MediaLibrary()

    @Published private(set) var albums: [LocalAlbum] = []
    @Published private(set) var isScanning = false
    @Published private(set) var lastImportError: String?

    private init() {
        // Make the Files-app folder visible even before any music is imported
        // (see LibraryScanner.ensureVisibleFolder).
        LibraryScanner.ensureVisibleFolder()
    }

    /// Refresh in two phases:
    /// 1. INSTANT: show the tracks cached in the metadata database right away
    ///    (no tag reading), so relaunching never makes the user wait.
    /// 2. When `forceScan` (first launch, or returning from the Files app
    ///    where files may have been added): walk the folder, parsing only
    ///    new/changed files, and update albums + database.
    func refresh(forceScan: Bool = false) async {
        let cached = DatabaseStore.cachedTracks()
        if !cached.isEmpty || albums.isEmpty {
            albums = applyAlbumViewArtwork(Self.group(intoAlbums: cached))
            LocalSearchIndex.shared.rebuild(albums: albums)
        }
        // warmUp(), LibraryView's .task and the scene-phase handler can all
        // ask to refresh around launch — only ONE full scan runs; the others
        // publish the cached snapshot and return.
        guard !isScanning else { return }
        guard forceScan || !hasScannedOnce else { return }
        isScanning = true
        defer { isScanning = false }

        // Rows that finish parsing publish immediately (in batches) so a
        // first scan / big folder drop shows albums growing on screen instead
        // of a blank grid until the last file lands. The cached rows already
        // on screen seed the growing set; the final result below replaces it
        // wholesale (it also drops rows for files that disappeared). The box
        // keeps the growing list in one main-actor place so the progress
        // callback (also main-actor) can mutate it safely.
        let growing = LibraryScanAccumulator(cached)
        let tracks = await LibraryScanner.scanIncremental { batch in
            growing.tracks.append(contentsOf: batch)
            albums = applyAlbumViewArtwork(Self.group(intoAlbums: growing.tracks))
        }
        albums = applyAlbumViewArtwork(Self.group(intoAlbums: tracks))
        // Keep the instant-search index in lockstep with every scan (rebuilt
        // once at the end, not per batch).
        LocalSearchIndex.shared.rebuild(albums: albums)
        hasScannedOnce = true
        print("[MediaLibrary] incremental scan finished: \(tracks.count) track(s) -> \(albums.count) album(s)")
    }

    /// Album tiles and headers show the cover of the disc chosen in Settings
    /// (default: the first disc, which is already what the disc-first sorted
    /// rows point at). Now Playing is untouched — each song keeps its own
    /// disc's cover.
    private func applyAlbumViewArtwork(_ albums: [LocalAlbum]) -> [LocalAlbum] {
        albums.map { album in
            let disc = ArtworkStore.albumViewDisc(for: ArtworkStore.albumKey(title: album.title))
            guard disc > 1 else { return album }
            guard let art = album.tracks
                .first(where: { ($0.discNumber ?? 1) == disc && $0.artworkURL != nil })?.artworkURL
            else { return album }
            return LocalAlbum(id: album.id, title: album.title, artistName: album.artistName,
                              artworkURL: art, tracks: album.tracks)
        }
    }

    /// Whether the full incremental folder scan ran this session.
    private var hasScannedOnce = false

    /// Import one or more picked/dropped audio files, then refresh.
    func importFiles(at urls: [URL]) async {
        var failed = 0
        for url in urls {
            do {
                _ = try await LibraryScanner.importFile(from: url)
            } catch {
                failed += 1
            }
        }
        lastImportError = failed > 0
            ? "\(failed) of \(urls.count) file(s) could not be imported"
            : nil
        await refresh(forceScan: true)
    }

    /// Files dropped *from within the app's own music folder* (e.g. local
    /// re-arrangement) are already imported — just rescan.
    func rescanIfNeeded(urls: [URL]) async {
        await refresh()
    }

    // MARK: - Grouping

    static func group(intoAlbums tracks: [MediaItem]) -> [LocalAlbum] {
        // Dedup by track id BEFORE grouping: the incremental-scan accumulator
        // seeds with the cached rows, then the progress callback appends
        // re-parsed batches of the SAME files during a first-launch forceScan,
        // so the growing list transiently holds each track twice (the final
        // result is keyed by path and comes out clean, but the intermediate
        // publish — what the user sees when they tap into an album — shows
        // two of every song). Collapse to one row per id here so the grid and
        // album detail never render duplicates.
        var seen = Set<String>()
        let deduped = tracks.filter { seen.insert($0.id).inserted }

        // Group by ArtworkStore.albumKey — the single canonical grouping key
        // (album title alone, trimmed + lowercased) — so the grid, cached
        // covers, and artwork pickers always agree. Untagged tracks share the
        // "" bucket and display as "Unknown Album".
        let grouped = Dictionary(grouping: deduped) { ArtworkStore.albumKey(for: $0) ?? "" }
        return grouped.values.map { albumTracks in
            let title = albumTracks.compactMap(\.albumTitle).first ?? "Unknown Album"
            let albumArtist = Set(albumTracks.compactMap(\.albumArtistName))
            let trackArtists = Set(albumTracks.map(\.artistName).filter { !$0.isEmpty })
            let artistName: String
            if albumArtist.count == 1, let artist = albumArtist.first {
                artistName = artist
            } else if trackArtists.count == 1, let artist = trackArtists.first {
                artistName = artist
            } else {
                artistName = "Various Artists"
            }
            let sorted = albumTracks.sorted {
                if $0.discNumber != $1.discNumber {
                    return ($0.discNumber ?? 1) < ($1.discNumber ?? 1)
                }
                if $0.trackNumber != $1.trackNumber,
                   let a = $0.trackNumber, let b = $1.trackNumber {
                    return a < b
                }
                return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
            }
            // Id embeds the full grouping key so two artists' same-titled
            // albums stay distinct (the key carries the artist half).
            let key = ArtworkStore.albumKey(for: albumTracks[0]) ?? ""
            return LocalAlbum(
                id: "album.\(key.isEmpty ? title.lowercased() : key)",
                title: title,
                artistName: artistName,
                artworkURL: sorted.compactMap(\.artworkURL).first,
                tracks: sorted
            )
        }
        .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }
}
