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

/// Restart notice: a background scan found songs that were ADDED to the folder
/// or whose tags were re-written by another app since the snapshot the UI is
/// currently showing. The on-screen library is left untouched (it always shows
/// one consistent snapshot) — the app asks the user to restart to pick up the
/// refreshed database, which the scan already persisted.
struct LibraryUpdateNotice: Identifiable {
    let id = UUID()
    let added: Int
    let updated: Int
}

/// Owns the "albums" view of the local library. Kept deliberately dumb: it
/// scans the sandbox music folder and regroups; every write path goes through
/// `LocalLibrary` (import) or the Files app (drop).
@MainActor
final class MediaLibrary: ObservableObject {
    static let shared = MediaLibrary()

    /// What's on screen. Always ONE consistent snapshot: the database read at
    /// launch, or the result of an explicit in-app action (import, regenerate,
    /// missing-song removal). Background scans refresh the database ON DISK
    /// but never swap this mid-session — when they find real changes they
    /// publish `updateNotice` instead.
    @Published private(set) var albums: [LocalAlbum] = []
    @Published private(set) var isScanning = false
    @Published private(set) var lastImportError: String?
    /// Non-nil = a background scan found added/re-tagged songs and the UI
    /// should ask the user to restart to see them.
    @Published var updateNotice: LibraryUpdateNotice?

    private var hasShownSnapshot = false
    private var scanRunning = false

    private init() {
        // Make the Files-app folder visible even before any music is imported
        // (see LocalLibrary.ensureVisibleFolder).
        LocalLibrary.ensureVisibleFolder()
    }

    // MARK: - Launch: instant snapshot from the database

    /// Reads `Library Database.json` (zero tag parsing) and displays it — rows,
    /// artwork paths and playable file URLs are all there, so the library is
    /// usable the moment the first frame draws. Called on launch and on first
    /// Library appearance. Artwork URLs are memory-cached in the same pass so
    /// existing covers render immediately.
    func showCachedSnapshotIfNeeded() {
        guard !hasShownSnapshot else { return }
        hasShownSnapshot = true
        reloadFromDatabase()
    }

    /// Re-derive the visible albums from the database file. Used after in-app
    /// edits (missing-song removal) and by `showCachedSnapshotIfNeeded`.
    func reloadFromDatabase() {
        let grouped = Self.group(intoAlbums: LocalLibrary.cachedTracks())
        albums = grouped
        LocalSearchIndex.shared.rebuild(albums: grouped)
        ArtworkLoader.preload(urls: grouped.compactMap(\.artworkURL))
    }

    // MARK: - Background incremental scan

    /// Walks the folder (parsing only new/changed files) and refreshes the
    /// database on disk. Never touches what's on screen. If the scan found
    /// songs that were added or whose tags changed, it publishes a restart
    /// notice; when nothing is displayed yet (fresh install or an empty
    /// database) it applies the result directly instead of asking.
    func scanForUpdates() async {
        guard !scanRunning else { return }
        scanRunning = true
        isScanning = true
        defer {
            scanRunning = false
            isScanning = false
        }
        // Always show the persisted snapshot first so the "is something on
        // screen?" decision below is made against the real cached library —
        // a launch scan must never blank the grid while it works.
        showCachedSnapshotIfNeeded()
        let outcome = await LocalLibrary.scanIncremental()
        guard outcome.restartWorthy else { return }
        if albums.isEmpty {
            // No snapshot to preserve (first run / regenerated database was
            // empty) — show the freshly scanned library right away.
            apply(outcome.tracks)
        } else {
            updateNotice = LibraryUpdateNotice(added: outcome.added, updated: outcome.changed)
        }
    }

    // MARK: - In-app file flows (show the result right away)

    /// Import one or more picked/dropped audio files, then rescan and show the
    /// result in place — the user is already in the app and expects it now.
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
            ? "\\(failed) of \\(urls.count) file(s) could not be imported"
            : nil
        await rescanAndApply()
    }

    /// Settings → Regenerate Database: wipe the database + extracted artwork,
    /// re-read every file's tags from scratch, and show the rebuilt library
    /// immediately (explicit user action — no restart prompt).
    func regenerateAndRescan() async -> (albums: Int, tracks: Int) {
        LocalLibrary.regenerateDatabase()
        hasShownSnapshot = true
        isScanning = true
        defer { isScanning = false }
        let outcome = await LocalLibrary.scanIncremental()
        apply(outcome.tracks)
        return (albums.count, outcome.tracks.count)
    }

    /// Scan after an in-app change and display the result (no restart prompt —
    /// the change happened inside this session on purpose).
    private func rescanAndApply() async {
        let outcome = await LocalLibrary.scanIncremental()
        apply(outcome.tracks)
    }

    private func apply(_ tracks: [MediaItem]) {
        let grouped = Self.group(intoAlbums: tracks)
        albums = grouped
        LocalSearchIndex.shared.rebuild(albums: grouped)
        ArtworkLoader.preload(urls: grouped.compactMap(\.artworkURL))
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
                id: "album.\\(title.lowercased())",
                title: title,
                artistName: artistName,
                artworkURL: sorted.compactMap(\.artworkURL).first,
                tracks: sorted
            )
        }
        .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }
}
