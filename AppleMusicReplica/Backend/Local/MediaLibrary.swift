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

/// Owns the "albums" view of the local library. Kept deliberately dumb: it
/// scans the sandbox music folder and regroups; every write path goes through
/// `LocalLibrary` (import) or the Files app (drop).
@MainActor
final class MediaLibrary: ObservableObject {
    static let shared = MediaLibrary()

    @Published private(set) var albums: [LocalAlbum] = []
    @Published private(set) var isScanning = false
    @Published private(set) var lastImportError: String?

    private init() {
        // Make the Files-app folder visible even before any music is imported
        // (see LocalLibrary.ensureVisibleFolder).
        LocalLibrary.ensureVisibleFolder()
    }

    /// Refresh in two phases:
    /// 1. INSTANT: show the tracks cached in the metadata database right away
    ///    (no tag reading), so relaunching never makes the user wait.
    /// 2. When `forceScan` (first launch, or returning from the Files app
    ///    where files may have been added): walk the folder, parsing only
    ///    new/changed files, and update albums + database.
    func refresh(forceScan: Bool = false) async {
        let cached = LocalLibrary.cachedTracks()
        if !cached.isEmpty || albums.isEmpty {
            albums = Self.group(intoAlbums: cached)
            LocalSearchIndex.shared.rebuild(albums: albums)
        }
        guard forceScan || !hasScannedOnce else { return }
        isScanning = true
        defer { isScanning = false }
        let tracks = await LocalLibrary.scanIncremental()
        albums = Self.group(intoAlbums: tracks)
        // Keep the instant-search index in lockstep with every scan.
        LocalSearchIndex.shared.rebuild(albums: albums)
        hasScannedOnce = true
        print("[MediaLibrary] incremental scan finished: \(tracks.count) track(s) -> \(albums.count) album(s)")
    }

    /// Whether the full incremental folder scan ran this session.
    private var hasScannedOnce = false

    /// Import one or more picked/dropped audio files, then refresh.
    func importFiles(at urls: [URL]) async {
        var failed = 0
        for url in urls {
            do {
                _ = try await LocalLibrary.importFile(from: url)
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
        let grouped = Dictionary(grouping: tracks) {
            ($0.albumTitle ?? "").trimmingCharacters(in: .whitespaces).lowercased()
        }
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
            return LocalAlbum(
                id: "album.\(title.lowercased())",
                title: title,
                artistName: artistName,
                artworkURL: sorted.compactMap(\.artworkURL).first,
                tracks: sorted
            )
        }
        .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }
}
