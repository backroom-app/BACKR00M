import ArtistGridKit
import AVFoundation
import CoreMedia
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

// Backend-bound presentation glue: the traced AlbumDetailView and the cover
// artwork helpers, plus the Last.fm settings screen. The Now Playing /
// album screens are the traced designs (AlbumDetailView, NowPlayingView)
// fed with real MediaItems via AlbumPresentation.

// MARK: - Local album → traced album detail

struct LocalAlbumView: View {
    let album: LocalAlbum
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var pendingAdd: PendingPlaylistAdd?
    @State private var showAlbumTagEditor = false
    @State private var showMergeAlbumSheet = false
    @State private var editingTrack: MediaItem?
    @State private var infoTrack: MediaItem?
    /// Surfaced instead of the old silent `try?`: a saved stream album
    /// with dead links used to swallow the throw and leave Now Playing
    /// frozen on the previous song.
    @State private var playbackError: String?
    @State private var confirmDeleteAlbum = false
    /// Shown when Delete confirms but no file moved (stale rows, already
    /// archived, paths gone): previously this dismissed silently and read
    /// as "delete doesn't do shit" with no signal about which half failed.
    @State private var deleteNothingFound = false
    @Environment(\.dismiss) private var dismiss

    @ObservedObject private var library = MediaLibrary.shared

    var body: some View {
        // Prefer the freshest version of this album from `library.albums` so
        // tag edits update the screen immediately without popping first.
        let currentAlbum = library.albums.first(where: { $0.id == album.id }) ?? album
        // SORT FIX: canonical album order (disc → track# → title). Without
        // this, rows followed the SCANNER's file enumeration — a fully-tagged
        // album like I AM MUSIC showed its tagged numbers scrambled. The
        // sorted array feeds BOTH the display album AND playback, so row
        // taps / Play Next / shuffle all follow the displayed order.
        let tracks = AlbumPresentation.canonicalOrder(currentAlbum.tracks)
        // Duplicate copies are computed per render from the LIVE library —
        // not `album` — so the menu reflects the library as it is now (e.g.
        // the other copy still exists after an earlier archive lands).
        let duplicateMap = library.duplicateCopies(in: library.albums)
        let display = AlbumPresentation
            .makeAlbum(title: currentAlbum.title,
                       artists: currentAlbum.artistName,
                       artworkURL: currentAlbum.artworkURL,
                       tracks: tracks)
            // The yellow row badge comes from the same live map.
            .markingDuplicates(Set(duplicateMap.keys))
        // File-backed tracks that still exist on disk: the only thing the
        // album Delete entry can move. Streaming-only albums get no entry.
        let deletable = tracks.filter {
            if case .localFile(let url) = $0.source,
               FileManager.default.fileExists(atPath: url.path) { return true }
            return false
        }
        AlbumDetailView(
            album: display,
            onPlay: { start(tracks, shuffled: false) },
            onShuffle: { start(tracks, shuffled: true) },
            onSelectSong: { index in playAt(tracks, index) },
            menuActions: [
                // MENU OVERHAUL: Apple's album 3-dot menu shape — Play Next
                // queue insertion (after the playing track, falling back to
                // starting the album when nothing plays), then the playlist/
                // share strip. Play and Shuffle stay on the header buttons
                // (onPlay/onShuffle). No Play Last — the owner removed it.
                AlbumMenuAction(title: "Play Next",
                                systemImage: "text.line.first.and.arrowtriangle.forward") {
                    MenuHealth.append(tag: "tap-tbLocal-playNext")
                    player.playNext(tracks)
                },
                AlbumMenuAction(title: "Add to Playlist…",
                                systemImage: "text.badge.plus") {
                    MenuHealth.append(tag: "tap-tbLocal-addPlaylist")
                    pendingAdd = PendingPlaylistAdd(items: tracks)
                },
                AlbumMenuAction(title: "Edit Album Tags…",
                                systemImage: "tag") {
                    MenuHealth.append(tag: "tap-tbLocal-editTags")
                    showAlbumTagEditor = true
                },
                AlbumMenuAction(title: "Merge Into Another Album…",
                                systemImage: "arrow.triangle.merge") {
                    MenuHealth.append(tag: "tap-tbLocal-merge")
                    showMergeAlbumSheet = true
                },
                AlbumMenuAction(title: "Share Album",
                                systemImage: "square.and.arrow.up") {
                    MenuHealth.append(tag: "tap-tbLocal-share")
                    // No vendor link exists for a local album — share a text
                    // card: title/artist plus the FULL tracklist in the
                    // album's canonical play order (owner request).
                    ShareKit.present([shareText(for: display)])
                }
            ],
            onAddSongToPlaylist: { song in
                guard let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
                pendingAdd = PendingPlaylistAdd(items: [track])
            },
            onEditSongTags: { song in
                guard let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
                editingTrack = track
            },
            onShowSongInfo: { song in
                guard let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
                infoTrack = track
            },
            onArchiveSong: { song in archive(song, in: tracks) },
            duplicateCopies: { song in
                (duplicateMap[song.sourceID ?? ""] ?? []).map {
                    AlbumDetailView.SongDuplicate(sourceID: $0.sourceID,
                                                  albumTitle: $0.albumTitle)
                }
            },
            onArchiveDuplicate: { sourceID in
                archiveCopy(withID: sourceID)
            },
            // Bottom of the header 3-dot menu, past a divider: moves this
            // album's local files to Archive (never trashed). Streaming-only
            // albums get no entry.
            deleteAlbumAction: deletable.isEmpty ? nil : AlbumMenuAction(
                title: "Delete Album",
                systemImage: "trash",
                role: .destructive
            ) { confirmDeleteAlbum = true }
        )
        // Same shape as the clear-archive confirmation: "Are you sure?" +
        // what moves where + destructive confirm + cancel.
        .alert("Are you sure?", isPresented: $confirmDeleteAlbum) {
            Button("Move to Archive", role: .destructive) {
                // Drop the rows from the database FIRST so the album hides
                // at once (a bare rescan leaves the stale snapshot up, and
                // streaming fallback keeps playing — "delete didn't work").
                // The forced scan after reconciles anything left. When
                // nothing moved, say so instead of vanishing silently.
                let moved = LibraryScanner.archiveAlbum(tracks: deletable)
                if moved.isEmpty {
                    deleteNothingFound = true
                    return
                }
                DatabaseStore.deleteFromDatabase(itemIDs: Set(moved.map(\.id)))
                Task { await library.refresh(forceScan: true) }
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Moves all \(deletable.count) downloaded audio file(s) from “\(currentAlbum.title)” to Archive. They stay there until the archive is cleared.")
        }
        .alert("Nothing to delete", isPresented: $deleteNothingFound) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("No audio files for this album are on this device — there is nothing to move to Archive.")
        }
        .alert("Couldn't Play", isPresented: Binding(
            get: { playbackError != nil },
            set: { if !$0 { playbackError = nil } }
        )) {
            if hasStreamTracks(tracks) {
                Button("Download Album") {
                    Task {
                        // Shared directly, not observed: progress ticks must
                        // not re-render this whole album view (each tick
                        // rebuilds open row Menus and dismisses them).
                        await OfflineDownloadManager.shared.downloadBatch(tracks, label: currentAlbum.title)
                    }
                }
            }
            Button("OK", role: .cancel) {}
        } message: {
            Text(playbackError ?? "This couldn't be played.")
        }
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
        // Popovers with an explicit two-dimensional ideal size. The earlier
        // clipped box ("Cancel Edit Album Tags Save" + a cut-off Artwork
        // section) came from sizing the popover with an ideal WIDTH only —
        // the fitting height collapsed to nearly nothing. idealWidth +
        // idealHeight gives the arrow popover its real size; the Forms
        // scroll internally if content ever exceeds it.
        .popover(isPresented: $showAlbumTagEditor) {
            TagEditorPopoverView(mode: .album(currentAlbum))
        }
        .sheet(isPresented: $showMergeAlbumSheet) {
            AlbumMergerSheet(sourceAlbum: currentAlbum)
        }
        .popover(item: $editingTrack) { track in
            TagEditorPopoverView(mode: .track(track))
        }
        .sheet(item: $infoTrack) { track in
            TrackInfoPopoverView(track: track)
                .presentationDetents([.height(380), .large])
                .presentationDragIndicator(.visible)
        }
    }

    /// Swipe-delete target: moves the song's file into Documents/Archive and
    /// rescans the library (the row hides at once; the rescan lands after).
    /// Non-file tracks (streams) can't move — returns false to keep the row.
    private func archive(_ song: Song, in tracks: [MediaItem]) -> Bool {
        archiveCopy(withID: song.sourceID, fallbackTracks: tracks)
    }

    /// Moves the file of the track with backend id `sourceID` into
    /// Documents/Archive and rescans. Looks the id up in the LIVE library —
    /// for the duplicate actions that is the OTHER album's copy, not a row
    /// of this screen — falling back to this album's tracks (the swipe path).
    /// Non-file tracks (streams) can't move; false keeps the row.
    private func archiveCopy(withID sourceID: String?,
                             fallbackTracks tracks: [MediaItem]? = nil) -> Bool {
        guard let sourceID else { return false }
        let track = MediaLibrary.shared.albums
            .flatMap(\.tracks)
            .first { $0.id == sourceID }
            ?? tracks?.first { $0.id == sourceID }
        guard let track,
              case .localFile(let fileURL) = track.source,
              (try? LibraryScanner.archiveFile(at: fileURL)) != nil else { return false }
        // Forced: a plain refresh republishes the stale snapshot and returns
        // without scanning, leaving the row's album visible (and streamable).
        Task { await MediaLibrary.shared.refresh(forceScan: true) }
        return true
    }

    private func start(_ tracks: [MediaItem], shuffled: Bool) {
        guard !tracks.isEmpty else { return }
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<tracks.count) : 0
        Task {
            do {
                try await player.play(tracks[first], queue: tracks)
            } catch {
                playbackError = playFailureMessage(error, tracks: tracks)
            }
        }
    }

    /// Share card: "Title — Artist" plus the FULL numbered tracklist in the
    /// album's canonical play order — the owner wants the whole album text,
    /// not just the title line.
    private func shareText(for album: Album) -> String {
        let list = album.songs.enumerated()
            .map { "\($0.offset + 1). \($0.element.title)" }
            .joined(separator: "\n")
        return "\(album.title) — \(album.artists)\n\n\(list)"
    }

    private func playAt(_ tracks: [MediaItem], _ index: Int) {
        guard tracks.indices.contains(index) else { return }
        Task {
            do {
                try await player.play(tracks[index], queue: tracks)
            } catch {
                playbackError = playFailureMessage(error, tracks: tracks)
            }
        }
    }

    /// Failure text that says what to do: stream rows without an offline
    /// copy need network or a download, not a retry.
    private func playFailureMessage(_ error: Error, tracks: [MediaItem]) -> String {
        let reason = (error as? PlaybackCoordinator.PlaybackError)?.reason
            ?? error.localizedDescription
        if hasStreamTracks(tracks) {
            return "\(reason)\n\nSome tracks here are saved streams with no offline copy — reconnect or download the album."
        }
        return reason
    }

    private func hasStreamTracks(_ tracks: [MediaItem]) -> Bool {
        tracks.contains { $0.source.isCatalogTrack || $0.source.isModuleTrack }
    }

}

/// Album download state icon for LIBRARY album cells (the Recently Added
/// grid + the Albums grid): the cell's title/artist VStack sits in an HStack
/// with this trailing. Three states — outline (tap downloads the missing
/// tracks), spinner (mid-download), filled (everything file-backed). The
/// success haptic on completion lives in ContentView, gated on the Library
/// tab being frontmost with Now Playing closed.
struct AlbumDownloadIcon: View {
    let tracks: [MediaItem]
    let label: String
    @ObservedObject private var downloader = OfflineDownloadManager.shared
    /// Surfaces the hidden failure reason: previously a tap retried
    /// immediately, destroying the only copy of the error string.
    @State private var showDownloadError = false

    var body: some View {
        Group {
            // Determinate progress ring (circle outline that fills) while
            // any track is mid-download — never an indeterminate spinner.
            if let progress = downloadProgress {
                // Ring matches the 18pt download glyph it replaces (the
                // outer 32pt cell stays so the row never shifts mid-download).
                ZStack {
                    Circle()
                        .stroke(.white.opacity(0.25), lineWidth: 2)
                    Circle()
                        .trim(from: 0, to: CGFloat(min(max(progress, 0.02), 1)))
                        .stroke(Palette.pillIcon, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                .frame(width: 20, height: 20)
                .frame(width: 32, height: 32)
                .accessibilityLabel("Downloading for offline")
            } else if isDownloaded {
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(Palette.pillIcon)
                    .frame(width: 32, height: 32)
                    .accessibilityLabel("Downloaded for offline")
            } else {
                Button {
                    // Failed first: show WHY before retrying, so a dead
                    // resolver/expired link reads as a reason, not a color.
                    if hasDownloadError {
                        showDownloadError = true
                    } else {
                        Task {
                            await downloader.downloadBatch(tracks, label: label)
                        }
                    }
                } label: {
                    Image(systemName: "arrow.down.circle")
                        .font(.system(size: 18))
                        .foregroundStyle(hasDownloadError ? .orange : .secondary)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(hasDownloadError ? "Download failed — tap for details" : "Download album for offline")
                .alert("Download failed", isPresented: $showDownloadError) {
                    Button("Retry") {
                        Task {
                            await downloader.downloadBatch(tracks, label: label)
                        }
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text(firstDownloadError ?? "Unknown download error.")
                }
            }
        }
    }

    /// Mean fraction of the still-in-flight tracks (nil = nothing
    /// downloading). Errored jobs read as finished so the icon falls back
    /// to the outline tap-to-retry instead of spinning forever.
    private var downloadProgress: Double? {
        let fracs = tracks.compactMap { downloader.state(for: $0.id) }
            .filter { !$0.isCompleted && $0.error == nil }
            .map { $0.progress }
        guard !fracs.isEmpty else { return nil }
        return fracs.reduce(0, +) / Double(fracs.count)
    }

    /// Any track whose last download attempt failed — the outline turns
    /// orange so a dead resolver/expired link reads as failed, not idle.
    /// Tap shows the reason with a retry.
    private var hasDownloadError: Bool {
        tracks.contains { downloader.state(for: $0.id)?.error != nil }
    }

    /// The first failure reason, so the alert names the cause.
    private var firstDownloadError: String? {
        tracks.compactMap { downloader.state(for: $0.id)?.error }.first
    }

    private var isDownloaded: Bool {
        !tracks.isEmpty && tracks.allSatisfy { track in
            if case .localFile(let url) = track.source {
                return FileManager.default.fileExists(atPath: url.path)
            }
            if OfflineDownloadManager.localURL(forRemoteID: track.id) != nil { return true }
            if case .catalogTrack(_, let trackID, _) = track.source {
                return OfflineDownloadManager.localURL(forRemoteID: trackID) != nil
            }
            return false
        }
    }
}

// MARK: - Square cover artwork (file URL or remote catalog art)

struct ArtworkView: View {
    let url: URL?
    let size: CGFloat
    /// Corner-radius override. Defaults to the proportional `size * 0.04`
    /// (Apple's continuous-corner ratio); library grid tiles pass an explicit
    /// value because the trace measures ~1pt rounder than the ratio at 169pt.
    var cornerRadius: CGFloat? = nil
    /// Circle crop (artist rows) instead of the rounded rect.
    var circular: Bool = false

    private var radius: CGFloat { cornerRadius ?? size * 0.04 }

    /// Cached UIImage per file path so a rendered cover isn't re-read from
    /// disk on every SwiftUI recompute (a fresh scan writes the file right
    /// after the row first renders — the cache keeps the first successful
    /// decode; `.task` below re-checks the file so the art pops in the moment
    /// it lands on disk).
    private static var fileCache: [String: UIImage] = [:]

    /// ROUND 51 (art desync): per-URL hold of the last art actually shown,
    /// STATIC so it survives the `.id(url)` remount (per-instance @State is
    /// wiped exactly when it is needed — mid-switch). On a URL switch the
    /// new identity's first pass finds the previous URL's image here and
    /// shows it until its own art resolves, so Now Playing never flashes
    /// the placeholder square while the bar still shows old art — both cut
    /// together. Written on every pass that shows real art (live images
    /// never bypass it); deleted entries are only the nil-URL/blank case.
    private static var holdLastShown: [URL: UIImage] = [:]

    /// What was under this url the last time a pass of ANY ArtworkView drew
    /// it — but only if it actually rendered (never a placeholder).
    private static func lastShownFor(_ u: URL?) -> UIImage? {
        guard let u else { return nil }
        return holdLastShown[u]
    }

    @State private var loadedImage: UIImage?
    /// Remote cover that landed via the retry task below (AsyncImage
    /// alone fails permanently on a transient blip). Written on a hit;
    /// cleared only by the onChange(url) transition, never by the task
    /// start (the clearing WAS the desync).
    @State private var remoteImage: UIImage?

    /// ROUND 54 (Pink Tape device trace): file-art failures log once per
    /// path so the diary says WHY a cover won't load (body re-runs would
    /// otherwise spam one line per frame).
    private static var loggedArtFailures: Set<String> = []

    private var image: UIImage? {
        guard let url, url.isFileURL else { return nil }
        // Container-proofing: a persisted row may name a dead container
        // (see ArtworkStore.rebasedArtworkURL) — resolve before reading.
        let live = ArtworkStore.rebasedArtworkURL(url) ?? url
        if let cached = Self.fileCache[live.path] { return cached }
        guard let image = UIImage(contentsOfFile: live.path) else {
            if Self.loggedArtFailures.insert(live.path).inserted {
                let fm = FileManager.default
                ArtworkDiary.note(
                    "ArtworkView file miss: \(live.lastPathComponent) " +
                    "stored=\(url.path) exists(stored)=\(fm.fileExists(atPath: url.path)) " +
                    "exists(live)=\(fm.fileExists(atPath: live.path))")
            }
            return nil
        }
        Self.fileCache[live.path] = image
        return image
    }

    /// The effective image for this pass. Local: sync fast path. Remote:
    /// cache-first, then the retry-task image, then the STATIC hold while
    /// this url's own art still resolves.
    private var shownImage: UIImage? {
        guard let url else { return nil }
        if url.isFileURL { return loadedImage ?? image }
        if let cached = ArtworkCache.shared.image(for: url) { return cached }
        if let remoteImage { return remoteImage }
        // The hold: an image another pass/identity showed for a DIFFERENT
        // url (a skip), or for this url before an identity rebuild (never
        // a live miss for the same url — those arrive via remoteImage).
        if let held = Self.lastShownFor(url) { return held }
        return nil
    }

    var body: some View {
        Group {
            if let shown = shownImage {
                Image(uiImage: shown)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else if let url {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .task {
                                await ArtworkCache.shared.remember(
                                    url, pixels: ArtworkCache.pixels(for: size))
                            }
                    case .failure:
                        placeholder
                    default:
                        ZStack { placeholder; ProgressView() }
                    }
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(circular ? AnyShape(Circle()) : AnyShape(RoundedRectangle(cornerRadius: radius)))
        .overlay(artworkHairline)
        // HOLD WIRING: record what rendered THIS pass (under the CURRENT
        // url), so a future url switch holds it. Local file path included.
        .onChange(of: url) { oldURL, newURL in
            guard let newURL else {
                if let oldURL { Self.holdLastShown.removeValue(forKey: oldURL) }
                return
            }
            // Seed the hold for the incoming URL from whatever this
            // identity currently shows (old-identity @State is still alive
            // here; body switches next pass). Covers state, both caches,
            // and the previous hold — whichever actually rendered.
            if let img = loadedImage ?? remoteImage {
                Self.holdLastShown[newURL] = img
            } else if let oldURL,
                      let img = ArtworkCache.shared.image(for: oldURL)
                      ?? Self.fileCache[oldURL.path]
                      ?? Self.lastShownFor(oldURL) {
                Self.holdLastShown[newURL] = img
            }
        }
        .onChange(of: loadedImage) { _, img in
            if let img, let url { Self.holdLastShown[url] = img }
        }
        .onChange(of: remoteImage) { _, img in
            if let img, let url { Self.holdLastShown[url] = img }
        }
        // First-scan case: the cover file may be written a moment after this
        // row first renders (a growing scan). Re-check so the art appears as
        // soon as it exists rather than leaving the placeholder.
        .task(id: url) {
            guard let url, url.isFileURL else { return }
            for _ in 0..<30 {
                if let img = image {
                    loadedImage = img
                    return
                }
                try? await Task.sleep(nanoseconds: 200_000_000)
            }
        }
        // Remote retry: AsyncImage never retries, so one failed fetch
        // meant a permanently empty frame (the "art sometimes doesn't
        // load" bug, everywhere incl. the bar). Four attempts with
        // backoff fill the shared cache; a hit sets state to redraw.
        // Size-aware: a smaller cached rendering does NOT stand the task
        // down — a 48 pt row's 144 px bitmap must not pin the 254 pt
        // header to an upscale (the "blurry until you move" bug: the move
        // only upgraded it via a later prefetch overwrite).
        .task(id: url) {
            guard let url, !url.isFileURL else { return }
            let need = ArtworkCache.pixels(for: size)
            // NO clearing of remoteImage/hold on URL change: body already
            // switched to hold the previous art; the clearing WAS the
            // desync. both are maintained by the onChange hooks above.
            if ArtworkCache.shared.isCached(url, minPixels: need) { return }
            for attempt in 0..<4 {
                if attempt > 0 {
                    try? await Task.sleep(nanoseconds: UInt64(500_000_000 * attempt))
                }
                await ArtworkCache.shared.remember(url, pixels: need)
                if let img = ArtworkCache.shared.image(for: url) {
                    remoteImage = img
                    return
                }
            }
        }
        // Remount per URL: `loadedImage` otherwise survives song switches and
        // takes precedence over the new cover (the "stale art on skip" bug).
        // The HOLD state is STATIC and survives exactly this remount.
        .id(url)
    }

    /// Inside 1 px hairline matching the Search genre grid: rounded-rect or
    /// circular to follow the clip.
    @ViewBuilder
    private var artworkHairline: some View {
        if circular {
            Circle()
                .stroke(.white.opacity(0.1), lineWidth: 1.0 / 3.0)
                .padding(1.0 / 6.0)
        } else {
            RoundedRectangle(cornerRadius: max(0, radius - 1.0 / 6.0))
                .stroke(.white.opacity(0.1), lineWidth: 1.0 / 3.0)
                .padding(1.0 / 6.0)
        }
    }

    private var placeholder: some View {
        Group {
            if circular {
                Circle().fill(Palette.controlBackground)
            } else {
                RoundedRectangle(cornerRadius: radius)
                    .fill(Palette.controlBackground)
            }
        }
        .overlay(Image(systemName: "music.note")
            .font(.system(size: size * 0.3))
            .foregroundStyle(.white.opacity(0.4)))
    }
}

/// Loads a track's cover art into a UIImage (for places that need one — the
/// popup bar item, the Now Playing palette background). File URLs load
/// synchronously; remote catalog URLs fetch over the network. Cached per URL.
@MainActor
enum ArtworkLoader {
    private static var cache: [String: UIImage] = [:]

    static func uiImage(from url: URL?) async -> UIImage? {
        guard let url else { return nil }
        let key = url.absoluteString
        if let cached = cache[key] { return cached }
        var image: UIImage?
        if url.isFileURL {
            image = UIImage(contentsOfFile: url.path)
        } else {
            // Bar/palette art had the same one-shot disease as the grid:
            // a single failed fetch blanked the bar for the whole song.
            for attempt in 0..<3 {
                if attempt > 0 {
                    try? await Task.sleep(nanoseconds: 400_000_000)
                }
                if let (data, _) = try? await URLSession.shared.data(from: url),
                   let decoded = UIImage(data: data) {
                    image = decoded
                    break
                }
            }
        }
        if let image { cache[key] = image }
        return image
    }

    /// Popup-bar art: the raw cover baked to a 90px square with the traced
    /// music-bar treatment, because the bar's image view is
    /// framework-rendered and can't take a SwiftUI overlay. Reference is the
    /// trace's 88-unit art (rx16, 1-unit centered white-5% stroke), scaled to
    /// px. If LNPopup's own clip radius eats the baked corners, shrink the
    /// baked radius — device check, one number.
    static func barImage(from url: URL?) async -> UIImage? {
        guard let src = await uiImage(from: url) else { return nil }
        let key = (url?.absoluteString ?? "") + ".bar90"
        if let cached = cache[key] { return cached }
        let px: CGFloat = 90
        let radius = 16.0 / 88.0 * px
        let line = 1.0 / 88.0 * px
        var format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let baked = UIGraphicsImageRenderer(
            size: CGSize(width: px, height: px), format: format
        ).image { _ in
            let full = CGRect(x: 0, y: 0, width: px, height: px)
            let path = UIBezierPath(
                roundedRect: full.insetBy(dx: line / 2, dy: line / 2),
                cornerRadius: radius
            )
            path.addClip()
            let s = src.size
            guard s.width > 0, s.height > 0 else { return }
            let m = max(px / s.width, px / s.height)
            let w = s.width * m, h = s.height * m
            src.draw(in: CGRect(x: (px - w) / 2, y: (px - h) / 2, width: w, height: h))
            path.lineWidth = line
            UIColor.white.withAlphaComponent(0.05).setStroke()
            path.stroke()
        }
        cache[key] = baked
        return baked
    }

    /// Placeholder glyph used before artwork loads (SF Symbol as an image).
    static var notePlaceholder: UIImage {
        UIImage(systemName: "music.note")?.withTintColor(.white) ?? UIImage()
    }

    /// No-art tile for the popup bar: the same placeholder every other
    /// surface shows (controlBackground tile + 40%-white note), baked to
    /// the bar's 90px treatment — not the bare SF glyph.
    static var barPlaceholder: UIImage {
        let key = ".barPlaceholder90"
        if let cached = cache[key] { return cached }
        let px: CGFloat = 90
        let radius = 16.0 / 88.0 * px
        let line = 1.0 / 88.0 * px
        var format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let baked = UIGraphicsImageRenderer(
            size: CGSize(width: px, height: px), format: format
        ).image { _ in
            let full = CGRect(x: 0, y: 0, width: px, height: px)
            let path = UIBezierPath(
                roundedRect: full.insetBy(dx: line / 2, dy: line / 2),
                cornerRadius: radius
            )
            UIColor(red: CGFloat(0x1C) / 255, green: CGFloat(0x1C) / 255, blue: CGFloat(0x1E) / 255, alpha: 1).setFill()
            path.fill()
            if let glyph = UIImage(systemName: "music.note")?
                .withTintColor(UIColor.white.withAlphaComponent(0.4)) {
                let s = px * 0.3
                glyph.draw(in: CGRect(x: (px - s) / 2, y: (px - s) / 2, width: s, height: s))
            }
            path.lineWidth = line
            UIColor.white.withAlphaComponent(0.05).setStroke()
            path.stroke()
        }
        cache[key] = baked
        return baked
    }
}

// MARK: - Last.fm settings (credentials set by the user, persisted)

struct BackendSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var settings = LastFMSettings.shared
    @ObservedObject private var scrobbles = MusicBackend.shared.scrobbleService
    @ObservedObject private var spotify = SpotifySettings.shared
    @ObservedObject private var spotifyClient = SpotifyClient.shared
    @ObservedObject private var mod = ModSettings.shared


    @State private var username = ""
    @State private var password = ""
    @State private var message: String?
    @State private var busy = false

    @ObservedObject private var library = MediaLibrary.shared
    @State private var missingTracks: [MediaItem] = []
    /// TEMP DEBUG (owner): one-tap staging of the problem-era list.
    /// Delete with the debug Section + the extension at file bottom.
    @State private var debugEraBusy = false
    @State private var debugEraStatus: String?
    @State private var archivedFiles: [LibraryScanner.ArchivedAudioFile] = []
    @State private var expandedArtworkAlbum: String?
    @State private var confirmRegenerate = false
    @State private var confirmEmptyArchive = false
    @State private var databaseMessage: String?
    @State private var artworkAlbums: [ArtworkStore.AlbumArtworkOptions] = []
    @State private var showFileImporter = false
    @State private var showFolderBrowserPopover = false
    @State private var showAlbumMergerSheet = false
    /// Last lines of the menu-health log (see MenuHealth below). Read when
    /// the sheet opens and after each manual check.
    @State private var menuHealthLog: String? = nil

    var body: some View {
        NavigationStack {
            Form {
                // TEMP DEBUG (owner): one-tap staging of the problem-era
                // list → Library + offline. Delete with the state above +
                // the extension at the bottom of this file when done.
                Section {
                    Button(debugEraBusy ? "Staging debug eras…" : "DEBUG: Stage problem eras (offline)") {
                        stageDebugEras()
                    }
                    .disabled(debugEraBusy)
                    if let debugEraStatus {
                        Text(debugEraStatus)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                } header: {
                    Text("TEMP DEBUG — delete me")
                }
                Section {
                    // Last.fm: ONE section, not two. Credentials and the
                    // account sign-in used to be separate sections, with
                    // Spotify / Mod / artwork wedged between them, so the
                    // whole Last.fm flow was scattered across the screen.
                    TextField("API key", text: $settings.apiKey)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    SecureField("Secret", text: $settings.apiSecret)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    if let username = scrobbles.username {
                        LabeledContent("Connected as", value: username)
                        Button("Sign out", role: .destructive) {
                            Task {
                                await LastFMClient().signOut()
                                message = "Signed out."
                            }
                        }
                    } else {
                        TextField("last.fm username", text: $username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                        SecureField("last.fm password", text: $password)
                        Button(busy ? "Connecting…" : "Connect") {
                            connect()
                        }
                        .disabled(!settings.isConfigured || busy)
                        if !settings.isConfigured {
                            Text("Fill in API key & Secret")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Last.fm")
                } footer: {
                    Text("Create a key/secret: [last.fm/api/account](https://www.last.fm/api/account)")
                        .tint(.red)
                }

                spotifySection

                modSettingsSection

                filesAndImportsSection

                archiveSection

                artworkSection

                databaseSection

                menuHealthSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
            .alert("Last.fm", isPresented: Binding(
                get: { message != nil },
                set: { if !$0 { message = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(message ?? "")
            }
            .alert("Regenerate Database?", isPresented: $confirmRegenerate) {
                Button("Regenerate", role: .destructive) { regenerate() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Re-reads every audio file's tags from scratch and rebuilds Library Database.json. Albums already on screen stay visible while the background scan runs.")
            }
            .alert("Are you sure?", isPresented: $confirmEmptyArchive) {
                Button("Delete Permanently", role: .destructive) {
                    try? LibraryScanner.emptyArchive()
                    archivedFiles = LibraryScanner.listArchivedFiles()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Permanently deletes all \(archivedFiles.count) archived audio file(s) from disk.")
            }
            .alert("Database", isPresented: Binding(
                get: { databaseMessage != nil },
                set: { if !$0 { databaseMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(databaseMessage ?? "")
            }
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [.audio, .zip, .folder],
                allowsMultipleSelection: true
            ) { result in
                guard case .success(let urls) = result, !urls.isEmpty else { return }
                Task {
                    var totalImported = 0
                    for url in urls {
                        totalImported += (try? await LibraryScanner.importAnyItem(from: url)) ?? 0
                    }
                    await library.refresh(forceScan: true)
                    databaseMessage = "Imported \(totalImported) audio file\(totalImported == 1 ? "" : "s")."
                }
            }
            .popover(isPresented: $showFolderBrowserPopover) {
                FolderBrowserPopoverView()
            }
            .sheet(isPresented: $showAlbumMergerSheet) {
                AlbumMergerSheet(sourceAlbum: nil)
            }
            .task {
                // Don't snapshot the missing list mid-scan: every file reads
                // as missing until the scan lands. It recomputes below.
                if !library.isScanning {
                    missingTracks = DatabaseStore.missingTracks()
                }
                archivedFiles = LibraryScanner.listArchivedFiles()
                reloadArtworkOptions()
            }
            .onChange(of: library.isScanning) { _, scanning in
                if !scanning {
                    missingTracks = DatabaseStore.missingTracks()
                    archivedFiles = LibraryScanner.listArchivedFiles()
                    reloadArtworkOptions()
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Mod Settings

    /// The feature switches the owner asked for, in one place:
    /// lock-screen lyrics, artist logos, animated-cover pin — plus the
    /// stem-cache management.
    private var modSettingsSection: some View {
        Section {
            // OWNER REQUEST: every switch carries a one-line description of
            // what it actually does, so the section is self-documenting.
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Lockscreen lyrics", isOn: $mod.lockScreenLyrics)
                settingDescription("Time synced lyrics show on lock screen with fullscreen animated album art")
            }
            VStack(alignment: .leading, spacing: 3) {
                // OWNER DECISION 2026-10-13: artist logos are always on, so
                // there is no toggle here any more. The removal is not a
                // silent regression — OnlineArtistView now draws the page's
                // own lettering whenever the asset exists.
                settingDescription("Artist pages always show the artist's official logo lettering instead of their plain name, when one exists.")
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Hide iOS 27 toolbar background", isOn: $mod.hideToolbarBackground)
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Hide iOS 27 merged tab bar", isOn: $mod.connectedSearchTab)
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Use animated album art as wallpaper", isOn: $mod.pinAnimatedArtwork)
                settingDescription("Whenever the app is open it displays the same animated album art regardless of what song is playing")
                if mod.pinAnimatedArtwork {
                    pinnedCoverRow
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Track volume normalization", isOn: $mod.loudnessNormalization)
                settingDescription("Makes quiet songs louder and loud songs quiter.")
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Waveform playback bar in Now Playing", isOn: $mod.waveformScrubber)
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Skip downloads for older track [v#] versions", isOn: $mod.downloadLatestVersion)
            }
            VStack(alignment: .leading, spacing: 3) {
                Picker("Library grid", selection: $mod.libraryGridColumns) {
                    Text("2 columns").tag(2)
                    Text("3 columns").tag(3)
                    Text("4 columns").tag(4)
                }
                .pickerStyle(.segmented)
                settingDescription("2 columns show album + artist names under each cover. 3 columns show shrunken names. 4 columns show covers only.")
            }
        } header: {
            Text("Mod settings")
        } footer: {
            Text("Lyrics display with no account.")
        }
    }

    // MARK: - Files, Imports & Folder Browser

    private var filesAndImportsSection: some View {
        Section {
            Button {
                showFileImporter = true
            } label: {
                Label("Import audio, folders, or zip files", systemImage: "square.and.arrow.down.on.square")
            }
            Button {
                showFolderBrowserPopover = true
            } label: {
                Label("Manage Music files", systemImage: "folder")
            }
            if library.albums.count >= 2 {
                Button {
                    showAlbumMergerSheet = true
                } label: {
                    Label("Merge split albums…", systemImage: "arrow.triangle.merge")
                }
            }
        } header: {
            Text("Files & Organization")
        } footer: {
            Text("Import single songs, folders, or leaked .zip album archives directly, browse your raw folder hierarchy, or merge split albums.")
        }
    }

    // MARK: - Archive Manager

    private var archiveSection: some View {
        Section {
            if archivedFiles.isEmpty {
                Label("No archived songs", systemImage: "archivebox")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(archivedFiles) { file in
                    HStack(spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(file.filename)
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text(ByteCountFormatter.string(fromByteCount: file.byteSize, countStyle: .file))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Button {
                            if (try? LibraryScanner.restoreArchivedFile(file.url)) != nil {
                                archivedFiles = LibraryScanner.listArchivedFiles()
                                Task { await library.refresh(forceScan: true) }
                            }
                        } label: {
                            Image(systemName: "arrow.uturn.backward.circle")
                                .font(.system(size: 18))
                                .foregroundStyle(Palette.pillIcon)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Restore \(file.filename)")

                        Button(role: .destructive) {
                            try? LibraryScanner.deleteArchivedFile(file.url)
                            archivedFiles = LibraryScanner.listArchivedFiles()
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 16))
                                .foregroundStyle(.red)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Delete \(file.filename) permanently")
                    }
                }
                Button("Empty Archive (\(archivedFiles.count) file\(archivedFiles.count == 1 ? "" : "s"))",
                       role: .destructive) {
                    confirmEmptyArchive = true
                }
            }
        } header: {
            Text("Archived Songs")
        } footer: {
            Text("Any songs deleted are kept in archive until cleared.")
        }
    }

    /// The grey explanatory line under a Mod Settings toggle.
    private func settingDescription(_ text: String) -> some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Pin picker: which song's animated cover the lock screen keeps.
    /// Nothing chosen = per-track behavior (no default pin).
    @ViewBuilder
    private var pinnedCoverRow: some View {
        if let label = mod.pinnedArtworkLabel {
            HStack {
                Text("Pinned: \(label)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
                Button("Clear") { mod.pinnedArtworkTrack = nil }
                    .font(.footnote)
            }
        } else {
            Text("No cover chosen — each song shows its own (or none).")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        Button("Use current song") {
            guard let current = MusicBackend.shared.player.currentTrack else { return }
            mod.pinnedArtworkTrack = current
            Task {
                await AnimatedArtworkService.shared.prepare(for: current)
                MusicBackend.shared.player.republishNowPlaying()
            }
        }
        .font(.footnote)
        .disabled(MusicBackend.shared.player.currentTrack == nil)
    }

    // MARK: - Spotify search ranking

    /// Spotify is not a source and not a login — it only orders the catalog,
    /// so this section is explicit about that. Nothing here can play or show a
    /// track that the app's own providers cannot.
    private var spotifySection: some View {
        Section {
            TextField("Client ID", text: $spotify.clientID)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            SecureField("Client Secret", text: $spotify.clientSecret)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            Toggle("Use Spotify search result ranking", isOn: $spotify.isEnabled)
                .disabled(!spotify.hasCredentials)

            if spotify.isConfigured {
                if let error = spotifyClient.lastError {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .font(.footnote)
                        .foregroundStyle(.orange)
                } else {
                    Label("Connected", systemImage: "checkmark.circle")
                        .font(.footnote)
                        .foregroundStyle(.green)
                }
            }
        } header: {
            Text("Spotify — result ordering")
        } footer: {
            Text("Create a client id/secret: [developer.spotify.com/dashboard](https://developer.spotify.com/dashboard)")
                .tint(.red)
        }
    }

    // MARK: - Album artwork pickers

    /// Albums with several covers (multiple discs, or one disc with several
    /// observed covers) expand inline: tap the row, pick covers under it.
    /// Only shown when there's a choice. Everything applies instantly.
    private var artworkSection: some View {
        Group {
            if !artworkAlbums.isEmpty {
                Section {
                    ForEach(artworkAlbums) { album in
                        VStack(alignment: .leading, spacing: 0) {
                            Button {
                                withAnimation {
                                    expandedArtworkAlbum =
                                        (expandedArtworkAlbum == album.key) ? nil : album.key
                                }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(album.title)
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        Text(artworkSubtitle(album))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 4)
                                    Image(systemName: "chevron.down")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                        .rotationEffect(.degrees(expandedArtworkAlbum == album.key ? 180 : 0))
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            if expandedArtworkAlbum == album.key {
                                AlbumArtworkEditor(
                                    albumKey: album.key,
                                    album: album,
                                    onChanged: { reloadArtworkOptions() }
                                )
                                .padding(.top, 10)
                            }
                        }
                    }
                } header: {
                    Text("Album artwork")
                } footer: {
                    Text("Choose the Library disc cover, or change the covers discs use. Albums by default show the cover most used.")
                }
            }
        }
    }

    private func artworkSubtitle(_ album: ArtworkStore.AlbumArtworkOptions) -> String {
        let covers = album.discs.reduce(0) { $0 + $1.options.count }
        let discLabel = album.discs.count == 1 ? "disc" : "discs"
        return "\(covers) cover\(covers == 1 ? "" : "s") across \(album.discs.count) \(discLabel)"
    }

    private func reloadArtworkOptions() {
        artworkAlbums = ArtworkStore.artworkChoicesModel().filter { $0.hasChoices }
    }

    // MARK: - Database maintenance

    /// Settings → Library database: regenerate + missing-song repair.
    private var databaseSection: some View {
        Section {
            Button("Regenerate Database", role: .destructive) {
                confirmRegenerate = true
            }
            .disabled(library.isScanning)
            if library.isScanning {
                HStack(spacing: 8) {
                    ProgressView().controlSize(.small)
                    Text("Scanning files…")
                        .foregroundStyle(.secondary)
                }
                // While the first scan is still running, every file looks
                // "missing" — say so instead of flashing the whole library
                // orange. The real missing list lands when the scan ends.
                HStack(spacing: 8) {
                    ProgressView().controlSize(.small)
                    Text("Reloading songs…")
                        .foregroundStyle(.secondary)
                }
            } else if missingTracks.isEmpty {
                Label("No missing songs", systemImage: "checkmark.circle")
                    .foregroundStyle(.secondary)
            } else {
                Text("\(missingTracks.count) missing \(missingTracks.count == 1 ? "song" : "songs")")
                    .foregroundStyle(.orange)
                ForEach(missingTracks) { song in
                    missingRow(song)
                }
                if missingTracks.count > 1 {
                    Button("Remove all \(missingTracks.count) missing songs", role: .destructive) {
                        deleteMissing(Set(missingTracks.map(\.id)))
                    }
                }
            }
        } header: {
            Text("Library database")
        } footer: {
            Text("Each file's parsed tags live in Library Database.json, inside this app's Files folder. Songs whose audio file was deleted still show here until removed.")
        }
    }

    /// Menu-health probe (dots menus dying after fullscreen). One compact
    /// line is appended to menu-health.txt on every popup close; this
    /// section shows the tail. If a line's depth > 1 a presented VC is
    /// stuck (menus/sheets can't present over it); stuckGestures > 0 is a
    /// wedged recognizer eating touch-ups; morph flags stuck at 1 are a
    /// leaked morph surface.
    private var menuHealthSection: some View {
        Section {
            Button("Run menu check now") {
                let healed = MenuHealth.healIfStuck()
                MenuHealth.append(tag: healed ? "manual+healed" : "manual")
                menuHealthLog = MenuHealth.read()
            }
            if let log = menuHealthLog, !log.isEmpty {
                Text(log)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            } else {
                Text("No checks yet — open then close Now Playing.")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Menu health")
        } footer: {
            Text("If the dots stop opening menus, screenshot these lines.")
        }
        .onAppear { menuHealthLog = MenuHealth.read() }
        .onReceive(NotificationCenter.default.publisher(for: MenuHealth.updatedNotification)) { _ in
            menuHealthLog = MenuHealth.read()
        }
    }
}

// MARK: - Menu-health probe (dots menus dying after fullscreen)

/// Synchronous UIKit introspection, called on popup close and from the
/// Settings section. Everything runs on the main thread in one pass; the
/// view walk is capped so a huge hierarchy can't stall it.
@MainActor
enum MenuHealth {
    static var logURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("menu-health.txt")
    }

    /// Last 14 lines of the log, newest last. Empty when nothing recorded.
    static func read() -> String? {
        guard let data = try? Data(contentsOf: logURL),
              let text = String(data: data, encoding: .utf8),
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        let lines = text.components(separatedBy: "\n").filter { !$0.isEmpty }
        return lines.suffix(14).joined(separator: "\n")
    }

    static let updatedNotification = Notification.Name("menuHealthUpdated")

    /// One compact line for `tag` ("close"/"manual"), capped at 60 lines.
    /// Manual checks also append a main-thread lag line 0.25s later.
    static func append(tag: String) {
        appendRaw(compactLine(tag: tag))
        if tag == "manual" {
            let start = DispatchTime.now()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                let ms = Double(DispatchTime.now().uptimeNanoseconds - start.uptimeNanoseconds) / 1_000_000 - 250
                appendRaw(String(format: "lag=%dms (main-thread queue delay)", max(0, Int(ms))))
                NotificationCenter.default.post(name: updatedNotification, object: nil)
            }
        }
    }

    private static func appendRaw(_ line: String) {
        var lines = ((try? String(contentsOf: logURL, encoding: .utf8))?
            .components(separatedBy: "\n").filter { !$0.isEmpty } ?? [])
        lines.append(line)
        lines = Array(lines.suffix(60))
        try? lines.joined(separator: "\n").appending("\n").write(
            to: logURL, atomically: true, encoding: .utf8)
    }

    private static func short(_ cls: AnyClass) -> String {
        String(describing: cls).components(separatedBy: ".").last ?? String(describing: cls)
    }

    static func compactLine(tag: String) -> String {
        let time: String = {
            let f = DateFormatter()
            f.dateFormat = "HH:mm:ss"
            return f.string(from: Date())
        }()
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).first?.keyWindow else {
            return "\(time) tag=\(tag) NO-KEY-WINDOW"
        }
        // Presented chain: depth > 1 (or stuck flags) means a later
        // presentation — sheets and menu sheets included — has nowhere to go.
        var names: [String] = []
        var vc = window.rootViewController
        var depth = 0
        var ctxVC: UIViewController? = nil
        while let current = vc, depth < 8 {
            var name = short(type(of: current))
            if current.isBeingPresented { name += "[presenting]" }
            if current.isBeingDismissed { name += "[dismissing]" }
            if current.transitionCoordinator != nil { name += "[coordinator]" }
            names.append(name)
            if name.contains("ContextMenu") { ctxVC = current }
            vc = current.presentedViewController
            depth += 1
        }
        // Context-menu geometry: a presented menu the user can't see is
        // either off-screen or zero-sized. OFF = not intersecting the
        // window (or no view at all) despite looking alive.
        // Context-menu VC: key window first, then any other window's chain
        // (a menu often lives in its own window).
        var ctxInfo = ""
        var ctxFound: UIViewController? = ctxVC
        if ctxFound == nil {
            for w in MenuHealth.allWindows() where w !== window {
                var ovc = w.rootViewController
                var odepth = 0
                while let cur = ovc, odepth < 8 {
                    if String(describing: type(of: cur)).contains("ContextMenu") {
                        ctxFound = cur
                        names.append("+" + short(type(of: cur)))
                        break
                    }
                    ovc = cur.presentedViewController
                    odepth += 1
                }
                if ctxFound != nil { break }
            }
        }
        if let c = ctxFound {
            if c.viewIfLoaded != nil {
                let g = contextGeometry(c)
                let f = g.frame
                // Instance pointer: tells a recurring zombie apart from a
                // fresh one across samples.
                let ptr = Unmanaged.passUnretained(c).toOpaque()
                ctxInfo = " ctx=<\(ptr)>[\(Int(f.origin.x)),\(Int(f.origin.y))," +
                    "\(Int(f.size.width)),\(Int(f.size.height))]\(g.onScreen ? "" : "OFF")"
            } else {
                ctxInfo = " ctx=noview"
            }
        }
        // Wedged recognizers: began/changed that never settled eat touch-ups
        // (button highlights, then nothing fires, menus never trigger).
        // All windows: the menu window is not the key window.
        var stuck: [String] = []
        var visited = 0
        func walk(_ view: UIView) {
            guard stuck.count < 4, visited < 12000 else { return }
            visited += 1
            for g in view.gestureRecognizers ?? [] {
                if g.state == .began || g.state == .changed {
                    stuck.append("\(short(type(of: g))):\(g.state.rawValue)" +
                                 "\(g.cancelsTouchesInView ? "C" : "")@\(short(type(of: view)))")
                    if stuck.count >= 4 { return }
                }
            }
            for sub in view.subviews { walk(sub) }
        }
        for w in MenuHealth.allWindows() { walk(w) }
        // Dimmed tint on any window reads as flat-gray disabled menu items
        // with no highlight — surface it so the log names it.
        let dimmed = MenuHealth.allWindows().filter { $0.tintAdjustmentMode == .dimmed }.count
        let t = PopupTransitionProgress.shared
        let b = { (v: Bool) in v ? "1" : "0" }
        let morph = "t\(b(t.transitioning))a\(b(t.artInFlight))" +
            "g\(b(SharedGlassController.shared.isActive))" +
            "c\(b(ArtMorphController.shared.isCarrying))" +
            "n\(b(NativeMorphDriver.activeThisFlight))"
        // Every window in the scene: a leftover (mirror, transition,
        // context-menu window stuck on top) hides menus while everything
        // else looks clean. L=level K=key H=hidden.
        var wins: [String] = []
        for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            for w in scene.windows.prefix(8) {
                var d = "L\(w.windowLevel.rawValue):\(short(type(of: w)))"
                if w.isKeyWindow { d += "*" }
                if w.isHidden { d += "H" }
                if w.alpha < 0.99 { d += String(format: "a%.2f", w.alpha) }
                wins.append(d)
            }
        }
        var line = "\(time) tag=\(tag) depth=\(depth) chain=\(names.joined(separator: ">"))" +
            " stuckG=\(stuck.count) tintD=\(dimmed) morph=\(morph) wins\(wins.count)=[\(wins.joined(separator: " "))]\(ctxInfo)"
        // Rest-vs-flight capsule: the overlay converges to the LIVE read;
        // if the live read corrupts mid-flight the handoff snaps. Compare
        // with the glass= rect in flight-frames.log, not here.
        let cap = SharedGlassController.shared.liveCapsuleForDebug
        line += " cap=[\(Int(cap.minX)),\(Int(cap.minY)),\(Int(cap.width)),\(Int(cap.height))]"
        if !stuck.isEmpty { line += " [" + stuck.joined(separator: " ") + "]" }
        return line
    }

    /// Frame of a presented context-menu VC in SCREEN coordinates, plus
    /// whether any of it is actually on screen. Shared by the log line and
    /// the healer so both judge by the same geometry.
    ///
    /// Screen coords (not the VC's own window): a menu often lives in its
    /// own window, where converting to itself always "intersects". The tiny
    /// ~56x36 / 44x44 box parked off-screen left is the inner menu content
    /// while the VC root stays a full-screen dimming view — so the inner
    /// content is checked too.
    private static func contextGeometry(_ vc: UIViewController) -> (frame: CGRect, onScreen: Bool) {
        guard let v = vc.viewIfLoaded, let w = v.window else { return (.zero, false) }
        let screen = w.windowScene?.screen.bounds ?? UIScreen.main.bounds
        func toScreen(_ rectInWindow: CGRect) -> CGRect {
            CGRect(origin: CGPoint(x: w.frame.origin.x + rectInWindow.origin.x,
                                   y: w.frame.origin.y + rectInWindow.origin.y),
                   size: rectInWindow.size)
        }
        // Inner menu content first: the VC root is usually full-screen even
        // when the visible menu is a tiny parked box. Largest platter (not
        // a cell): cells are small even in a healthy menu.
        if let inner = largestMenuContentFrame(in: v, window: w) {
            let f = toScreen(inner)
            let tiny = f.width < 80 && f.height < 80
            let on = !f.isNull && !f.isEmpty && !v.isHidden && v.alpha >= 0.01
                && screen.intersects(f) && !tiny
            return (f, on)
        }
        let inWindow = v.convert(v.bounds, to: w)
        let f = toScreen(inWindow)
        let tiny = f.width < 80 && f.height < 80
        let on = !f.isNull && !f.isEmpty && !v.isHidden && v.alpha >= 0.01
            && screen.intersects(f) && !tiny
        return (f, on)
    }

    /// Window-frame of the largest menu-platter-like subview (the visible
    /// menu box), nil when none found. Largest, not smallest: cells are
    /// small even in a healthy menu. Class-name based so MetalKit stays
    /// out of this file's imports.
    private static func largestMenuContentFrame(in root: UIView, window: UIWindow) -> CGRect? {
        var best: CGRect?
        var bestArea: CGFloat = 0
        var visited = 0
        func walk(_ view: UIView) {
            guard visited < 2000 else { return }
            visited += 1
            let n = String(describing: type(of: view))
            if n.contains("Menu") || n.contains("Platter") {
                let f = view.convert(view.bounds, to: window)
                let area = f.width * f.height
                if !f.isNull && !f.isEmpty && f.width > 1 && f.height > 1 && area > bestArea {
                    bestArea = area
                    best = f
                }
            }
            for sub in view.subviews { walk(sub) }
        }
        walk(root)
        return best
    }

    /// Called from menu content builders (evaluated at open and on
    /// re-render). Samples the wedge exactly when it matters and heals
    /// then — the close+2s/+6s timer heals can't see breakage that forms
    /// at open time, and broken taps never reach their append() so the
    /// timers have no broken-time samples at all. Throttled: builders
    /// re-run often. Window-pan removal is OFF here: the opening menu's
    /// own pans may already be installed with no other healthy menu up,
    /// and ripping them would break the menu being opened.
    private static var lastOpenNote = Date.distantPast
    static func noteMenuOpen() {
        let now = Date()
        guard now.timeIntervalSince(lastOpenNote) > 1 else { return }
        lastOpenNote = now
        let healed = healIfStuck(aggressiveWindowPans: false)
        append(tag: healed ? "menu-open+healed" : "menu-open")
        // Follow-up after presentation should have settled: a healthy menu
        // is presented and coordinator-free; capture what iOS actually drew
        // (menu-open.png, latest only) plus a stuck tag when its
        // presentation never finished. This is the broken-moment sample the
        // timers can never take — broken taps never reach their actions.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            var presented: UIViewController?
            var stuck = false
            for w in allWindows() {
                var vc = w.rootViewController
                var depth = 0
                while let cur = vc, depth < 8 {
                    if String(describing: type(of: cur)).contains("ContextMenu"),
                       !cur.isBeingDismissed {
                        presented = cur
                        if cur.transitionCoordinator != nil || !contextGeometry(cur).onScreen {
                            stuck = true
                        }
                    }
                    vc = cur.presentedViewController
                    depth += 1
                }
            }
            guard presented != nil else { return }
            capturePhoto(named: "menu-open.png")
            append(tag: stuck ? "menu-open+stuck" : "menu-open+shot")
        }
    }

    /// Composite every window's layer into one image so a pulled screenshot
    /// shows the UI exactly as drawn. Latest only, overwritten each time —
    /// a few hundred KB.
    static func capturePhoto(named name: String) {
        let wins = allWindows().sorted { $0.windowLevel.rawValue < $1.windowLevel.rawValue }
        let size = UIScreen.main.bounds.size
        guard size.width > 1, size.height > 1 else { return }
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = 1.0
        let img = UIGraphicsImageRenderer(size: size, format: fmt).image { ctx in
            UIColor.black.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
            for w in wins {
                guard !w.isHidden, w.alpha > 0.01 else { continue }
                ctx.cgContext.saveGState()
                ctx.cgContext.translateBy(x: w.frame.origin.x, y: w.frame.origin.y)
                w.layer.render(in: ctx.cgContext)
                ctx.cgContext.restoreGState()
            }
        }
        if let data = img.pngData() {
            try? data.write(to: Self.logURL.deletingLastPathComponent()
                .appendingPathComponent(name))
        }
    }

    /// Bar chrome at closed rest (bar-rest.png): settles whether the bar
    /// shows a 330 capsule, a 372 capsule, or full-bleed — i.e. what the
    /// glass overlay's 330-wide end state hands off to.
    static func captureRestPhoto() {
        capturePhoto(named: "bar-rest.png")
    }

    /// Every window in the scene: menus present in their own window, so a
    /// keyWindow-only scan misses both the stuck VC and its wedged
    /// recognizers.
    private static func allWindows() -> [UIWindow] {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
    }

    /// Dismiss a wedged context-menu sheet: presented, not mid-transition,
    /// but with nothing on screen (never finished presenting, or parked
    /// off-screen by the popup dismiss drag hijacking its flex
    /// interaction). Also force-resets any recognizer stuck in
    /// began/changed window-wide — toggling isEnabled cancels it, and a
    /// began-stuck pan with cancelsTouches eats menu-item touches
    /// app-wide even after its VC is gone. A menu with any pixels on
    /// screen is never touched — unless `force`, which is only used when
    /// fullscreen opens (any open menu is hidden behind it anyway, and one
    /// left open across the transition wedges). Returns true when
    /// something was healed.
    @discardableResult
    static func healIfStuck(force: Bool = false, aggressiveWindowPans: Bool = true) -> Bool {
        let windows = allWindows()
        guard !windows.isEmpty else { return false }
        var healed = false
        // Context-menu VCs in ANY window's presented chain (a menu often
        // lives in its own window — a keyWindow-only scan misses it).
        // Proven failure mode (menu-health.txt): a menu dismissed as the
        // popup transition starts gets its dismissal hijacked — the VC
        // parks tiny one screen-width left ([-390,0,56x36]OFF) stuck
        // [dismissing]+coordinator forever. Plain dismiss() is a no-op on
        // it and isEnabled toggles don't move its began/changed pans, so
        // the dead interaction eats the touches of every later menu (gray,
        // no highlight, first taps die). Those get euthanized below.
        var zombies: [UIViewController] = []
        var healthyMenuOpen = false
        for window in windows {
            var vc = window.rootViewController
            var depth = 0
            while let current = vc, depth < 8 {
                let next = current.presentedViewController
                let name = String(describing: type(of: current))
                if name.contains("ContextMenu") {
                    if current.isBeingDismissed || current.transitionCoordinator != nil {
                        let geo = contextGeometry(current)
                        // A legit animated dismissal stays on-screen near
                        // its source rect; the wedge parks fully off-screen
                        // and tiny and never completes.
                        if current.isBeingDismissed && !geo.onScreen {
                            zombies.append(current)
                        }
                    } else if force || !contextGeometry(current).onScreen {
                        current.dismiss(animated: false)
                        healed = true
                    } else {
                        healthyMenuOpen = true
                    }
                }
                vc = next
                depth += 1
            }
        }
        for z in zombies {
            if euthanize(z) { healed = true }
        }
        // A stuck dimmed tint reads exactly like the report: menu items
        // flat gray as if disabled, with no touch-selection highlight, yet
        // taps sometimes going through. UIKit dims the presenting window
        // while a sheet/menu is up; a leaked presentation leaves it dimmed.
        for w in windows where w.tintAdjustmentMode == .dimmed {
            w.tintAdjustmentMode = .automatic
            healed = true
        }
        // Began/changed recognizers that never settle: the popup transition
        // leaves the dead menu's flex + selection pans wedged, and they
        // swallow later menu-item touches (highlight, no fire) — first taps
        // after close die, retries start working. The menu window is NOT
        // the key window, so every window is walked, menu windows first.
        // Scoped to menu machinery + the popup bar's own wedged long-press
        // — never touch scrolls.
        var visited = 0
        func walk(_ view: UIView) {
            guard visited < 12000 else { return }
            visited += 1
            let vn = String(describing: type(of: view))
            for g in view.gestureRecognizers ?? [] {
                guard g.state == .began || g.state == .changed else { continue }
                let n = String(describing: type(of: g))
                let menuMachinery = n.contains("Flex") || n.contains("ContextMenu") ||
                    n.contains("Selection") || n.contains("Preview") || n.contains("Menu")
                // Plain container pan wedged changed, on menu views only.
                let containerPan = n == "UIPanGestureRecognizer"
                    && (vn.contains("ContextMenu") || vn.contains("Menu"))
                // The bar's own long-press wedged began by the transition.
                let barPress = n.contains("LongPress") && vn.contains("PopupBar")
                guard menuMachinery || containerPan || barPress else { continue }
                if view is UIWindow, !healthyMenuOpen, aggressiveWindowPans,
                   menuMachinery || containerPan {
                    // Owner is dead (no healthy menu needs it): removal, not
                    // toggle — toggles demonstrably don't move these private
                    // continuous pans once wedged.
                    view.removeGestureRecognizer(g)
                } else {
                    g.isEnabled = false
                    g.isEnabled = true
                }
                healed = true
            }
            for sub in view.subviews { walk(sub) }
        }
        // Menu/other windows first (cheap, where zombies live), the big key
        // window tree last so the visit budget is spent where it matters.
        let ordered = windows.filter { !$0.isKeyWindow } + windows.filter { $0.isKeyWindow }
        for w in ordered { walk(w) }
        return healed
    }

    /// A context-menu VC stuck mid-dismissal whose coordinator never
    /// completes: dismiss() no-ops on it, so its view (the tiny parked box)
    /// is ripped out and its subtree gestures detached. The presenter
    /// re-dismiss is best-effort and skipped while the presenter itself is
    /// mid-transition.
    private static func euthanize(_ vc: UIViewController) -> Bool {
        var did = false
        if let v = vc.viewIfLoaded {
            detachMenuGestures(in: v)
            did = true
            // Belt and suspenders: a dead coordinator can re-insert the
            // view (frames keep changing between samples). Hidden + zero
            // alpha + detached from the hierarchy = harmless either way.
            v.isHidden = true
            v.alpha = 0
            if v.superview != nil { v.removeFromSuperview() }
        }
        if vc.presentingViewController?.transitionCoordinator == nil {
            vc.presentingViewController?.dismiss(animated: false)
        }
        return did
    }

    /// Detach (not toggle) the dead interaction's recognizers inside the
    /// zombie's subtree. Plain pans only on menu/container views — scrolls
    /// are never touched.
    private static func detachMenuGestures(in root: UIView) {
        var visited = 0
        func walk(_ view: UIView) {
            guard visited < 4000 else { return }
            visited += 1
            let vn = String(describing: type(of: view))
            for g in view.gestureRecognizers ?? [] {
                let n = String(describing: type(of: g))
                if n.contains("Flex") || n.contains("ContextMenu") ||
                    n.contains("Selection") || n.contains("Preview") || n.contains("Menu") ||
                    (n == "UIPanGestureRecognizer" &&
                     (vn.contains("ContextMenu") || vn.contains("Menu"))) {
                    view.removeGestureRecognizer(g)
                }
            }
            for sub in view.subviews { walk(sub) }
        }
        walk(root)
    }
}

extension BackendSettingsView {
    private func missingRow(_ song: MediaItem) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(song.title)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(missingSubtitle(song))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            Button {
                deleteMissing([song.id])
            } label: {
                Image(systemName: "trash")
                    .foregroundStyle(.red)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Remove \(song.title) from database")
        }
    }

    private func missingSubtitle(_ song: MediaItem) -> String {
        let file: String?
        if case .localFile(let url) = song.source {
            file = url.lastPathComponent
        } else {
            file = nil
        }
        let artist: String? = song.artistName.isEmpty ? nil : song.artistName
        return [file, artist].compactMap { $0 }.joined(separator: " — ")
    }

    /// Remove specific stale rows, then re-sync the visible library + search.
    private func deleteMissing(_ ids: Set<String>) {
        guard !ids.isEmpty else { return }
        DatabaseStore.deleteFromDatabase(itemIDs: ids)
        missingTracks = DatabaseStore.missingTracks()
        Task { await library.refresh() }
    }

    /// Full rebuild: wipe the database + extracted artwork, then force a scan
    /// that re-parses every file's tags in the background.
    private func regenerate() {
        DatabaseStore.regenerateDatabase()
        missingTracks = []
        Task {
            await library.refresh(forceScan: true)
            let count = library.albums.count
            let trackCount = library.albums.reduce(0) { $0 + $1.tracks.count }
            databaseMessage = "Database regenerated — \(count) album\(count == 1 ? "" : "s"), \(trackCount) track(s) rescanned."
        }
    }

    private func connect() {
        guard !username.isEmpty, !password.isEmpty else { return }
        busy = true
        message = nil
        Task {
            defer { busy = false }
            do {
                let session = try await LastFMClient().authenticate(username: username, password: password)
                message = "Connected as \(session.username)."
                password = ""
            } catch {
                message = error.localizedDescription
            }
        }
    }
}

// MARK: - Per-album artwork picker (Settings)

/// Pick which disc's cover an album shows and assign the covers its discs
/// use. Unassigned discs keep the cover most of their songs carry (set at
/// scan time). Every change re-points the affected disc's rows and refreshes
/// the library, so the grid/header/Now Playing update immediately.
/// The inline per-album cover editor (expanded inside the artwork
/// section — no pushed view). Same pickers the old sheet had: display
/// disc + per-disc cover grids. Everything applies instantly.
private struct AlbumArtworkEditor: View {
    private let albumKey: String
    @State private var album: ArtworkStore.AlbumArtworkOptions
    @ObservedObject private var library = MediaLibrary.shared
    var onChanged: () -> Void = {}

    init(albumKey: String, album: ArtworkStore.AlbumArtworkOptions,
         onChanged: @escaping () -> Void = {}) {
        self.albumKey = albumKey
        _album = State(initialValue: album)
        self.onChanged = onChanged
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if album.discs.count > 1 {
                Picker("Show in album view", selection: Binding(
                    get: { album.albumViewDisc },
                    set: { disc in
                        ArtworkStore.setAlbumViewDisc(albumKey: albumKey, disc: disc)
                        refresh()
                    }
                )) {
                    ForEach(album.discs, id: \.disc) { disc in
                        Text("Disc \(disc.disc)").tag(disc.disc)
                    }
                }
                .pickerStyle(.segmented)
            }

            ForEach(album.discs.filter { $0.options.count > 1 }, id: \.disc) { disc in
                VStack(alignment: .leading, spacing: 6) {
                    Text("Disc \(disc.disc)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    coverChoices(for: disc)
                    if disc.assignedContentID != nil {
                        Button {
                            apply(contentID: nil, disc: disc.disc)
                        } label: {
                            Label("Use automatic (most common)", systemImage: "wand.and.stars")
                        }
                        .font(.footnote)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func coverChoices(for disc: ArtworkStore.DiscArtworkOptions) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
            ForEach(disc.options) { option in
                let selected = option.contentID == disc.currentContentID
                Button {
                    apply(contentID: option.contentID, disc: disc.disc)
                } label: {
                    VStack(spacing: 6) {
                        ZStack(alignment: .topTrailing) {
                            ArtworkView(url: option.fileURL, size: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(selected ? Color.accentColor : Color.clear, lineWidth: 3)
                                .frame(width: 100, height: 100)
                            if selected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundStyle(Color.accentColor)
                                    .background(Circle().fill(.black.opacity(0.65)))
                                    .padding(4)
                            }
                        }
                        Text("\(option.rows) \(option.rows == 1 ? "song" : "songs")")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .listRowBackground(Color.clear)
    }

    private func apply(contentID: String?, disc: Int) {
        Task { @MainActor in
            ArtworkStore.chooseDiscArtwork(albumKey: albumKey, disc: disc, contentID: contentID)
            await library.refresh()
            reload()
        }
    }

    private func refresh() {
        Task { @MainActor in
            await library.refresh()
            reload()
            onChanged()
        }
    }

    private func reload() {
        if let fresh = ArtworkStore.artworkChoicesModel().first(where: { $0.key == albumKey }) {
            album = fresh
        }
    }
}

// MARK: - B2: In-App Tag & Artwork Override Editor (Popover)

struct TagEditorPopoverView: View {
    enum Mode {
        case track(MediaItem)
        case album(LocalAlbum)
    }

    let mode: Mode
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var artistName: String = ""
    @State private var albumTitle: String = ""
    @State private var albumArtistName: String = ""
    @State private var trackNumberText: String = ""
    @State private var discNumberText: String = ""
    @State private var genre: String = ""
    @State private var yearText: String = ""
    @State private var customArtworkPath: String?
    @State private var selectedPhotoItem: PhotosPickerItem?

    private var isSingleTrack: Bool {
        if case .track = mode { return true }
        return false
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Artwork") {
                    HStack(spacing: 14) {
                        ArtworkView(
                            url: previewArtworkURL,
                            size: 68
                        )
                        VStack(alignment: .leading, spacing: 8) {
                            PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                Label("Choose Cover from Photos…", systemImage: "photo.on.rectangle")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(Palette.pillIcon)
                            }
                            Button {
                                pasteArtworkFromClipboard()
                            } label: {
                                Label("Paste Image from Clipboard", systemImage: "doc.on.clipboard")
                                    .font(.system(size: 13))
                                    .foregroundStyle(.white.opacity(0.85))
                            }
                        }
                    }
                }

                Section(isSingleTrack ? "Song & Album Tags" : "Album Batch Tags") {
                    if isSingleTrack {
                        LabeledContent("Title") {
                            TextField("Song Title", text: $title)
                                .multilineTextAlignment(.trailing)
                        }
                        LabeledContent("Artist") {
                            TextField("Track Artist", text: $artistName)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                    LabeledContent("Album") {
                        TextField("Album Title", text: $albumTitle)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Album Artist") {
                        TextField("Album Artist", text: $albumArtistName)
                            .multilineTextAlignment(.trailing)
                    }
                    if isSingleTrack {
                        LabeledContent("Track #") {
                            TextField("—", text: $trackNumberText)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                        }
                        LabeledContent("Disc #") {
                            TextField("1", text: $discNumberText)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                    LabeledContent("Genre") {
                        TextField("Hip-Hop/Rap, Pop…", text: $genre)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Year") {
                        TextField("2026", text: $yearText)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section {
                    Button("Reset to Embedded File Tags", role: .destructive) {
                        resetOverrides()
                    }
                }
            }
            .navigationTitle(isSingleTrack ? "Edit Song Tags" : "Edit Album Tags")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveOverrides()
                    }
                    .fontWeight(.semibold)
                }
            }
            .onAppear { populateInitialValues() }
            .onChange(of: selectedPhotoItem) { _, newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self) {
                        storeCustomCoverData(data)
                    }
                }
            }
        }
        // Explicit popover size in BOTH dimensions: width-only sizing is
        // what collapsed the popover into the clipped box. The Form scrolls
        // if content ever exceeds the height.
        .frame(idealWidth: 380, idealHeight: 560)
        .preferredColorScheme(.dark)
    }

    private var previewArtworkURL: URL? {
        if let customArtworkPath {
            return URL(fileURLWithPath: customArtworkPath)
        }
        switch mode {
        case .track(let item): return item.artworkURL
        case .album(let album): return album.artworkURL
        }
    }

    private func populateInitialValues() {
        switch mode {
        case .track(let item):
            title = item.title
            artistName = item.artistName
            albumTitle = item.albumTitle ?? ""
            albumArtistName = item.albumArtistName ?? item.artistName
            trackNumberText = item.trackNumber.map(String.init) ?? ""
            discNumberText = item.discNumber.map(String.init) ?? ""
            genre = item.genre ?? ""
            yearText = item.year.map(String.init) ?? ""
            customArtworkPath = DatabaseStore.tagOverride(for: item)?.customArtworkPath
        case .album(let album):
            albumTitle = album.title
            albumArtistName = album.artistName
            genre = album.tracks.compactMap(\.genre).first ?? ""
            yearText = album.tracks.compactMap(\.year).first.map(String.init) ?? ""
            if let first = album.tracks.first {
                customArtworkPath = DatabaseStore.tagOverride(for: first)?.customArtworkPath
            }
        }
    }

    private func pasteArtworkFromClipboard() {
        guard let img = UIPasteboard.general.image,
              let data = img.jpegData(compressionQuality: 0.9) else { return }
        storeCustomCoverData(data)
    }

    private func storeCustomCoverData(_ data: Data) {
        let key = albumTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let fallbackKey = key.isEmpty ? "custom.\(UUID().uuidString)" : key
        if let stored = ArtworkStore.storeSlotArtwork(data: data, key: fallbackKey, disc: Int(discNumberText) ?? 1) {
            customArtworkPath = stored.path
        }
    }

    private func saveOverrides() {
        switch mode {
        case .track(let item):
            let ov = DatabaseStore.TagOverride(
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                artistName: artistName.trimmingCharacters(in: .whitespacesAndNewlines),
                albumTitle: albumTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                albumArtistName: albumArtistName.trimmingCharacters(in: .whitespacesAndNewlines),
                discNumber: Int(discNumberText),
                trackNumber: Int(trackNumberText),
                genre: genre.trimmingCharacters(in: .whitespacesAndNewlines),
                year: Int(yearText),
                customArtworkPath: customArtworkPath
            )
            DatabaseStore.setTagOverride(ov, for: item)
        case .album(let album):
            let current = DatabaseStore.loadTagOverrides()
            var updates: [String: DatabaseStore.TagOverride?] = [:]
            let cleanAlbum = albumTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanAlbumArtist = albumArtistName.trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanGenre = genre.trimmingCharacters(in: .whitespacesAndNewlines)
            let parsedYear = Int(yearText)
            for track in album.tracks {
                let k = DatabaseStore.overrideKey(for: track)
                var ov = current[k] ?? DatabaseStore.TagOverride()
                if !cleanAlbum.isEmpty { ov.albumTitle = cleanAlbum }
                if !cleanAlbumArtist.isEmpty { ov.albumArtistName = cleanAlbumArtist }
                if !cleanGenre.isEmpty { ov.genre = cleanGenre }
                if let parsedYear { ov.year = parsedYear }
                if let customArtworkPath { ov.customArtworkPath = customArtworkPath }
                updates[k] = ov
            }
            DatabaseStore.setTagOverrides(updates)
        }
        Task {
            await MediaLibrary.shared.refresh()
            dismiss()
        }
    }

    private func resetOverrides() {
        switch mode {
        case .track(let item):
            DatabaseStore.setTagOverride(nil, for: item)
        case .album(let album):
            var updates: [String: DatabaseStore.TagOverride?] = [:]
            for track in album.tracks {
                updates[DatabaseStore.overrideKey(for: track)] = nil
            }
            DatabaseStore.setTagOverrides(updates)
        }
        Task {
            await MediaLibrary.shared.refresh(forceScan: true)
            dismiss()
        }
    }
}

// MARK: - B2: Album Merger Sheet

struct AlbumMergerSheet: View {
    let sourceAlbum: LocalAlbum?
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var library = MediaLibrary.shared

    @State private var selectedAlbumIDs: Set<String> = []
    @State private var targetTitle: String = ""
    @State private var targetArtist: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Select Albums to Merge") {
                    ForEach(library.albums) { album in
                        Button {
                            if selectedAlbumIDs.contains(album.id) {
                                selectedAlbumIDs.remove(album.id)
                            } else {
                                selectedAlbumIDs.insert(album.id)
                                if targetTitle.isEmpty {
                                    targetTitle = album.title
                                    targetArtist = album.artistName
                                }
                            }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: selectedAlbumIDs.contains(album.id) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(selectedAlbumIDs.contains(album.id) ? Palette.pillIcon : .secondary)
                                ArtworkView(url: album.artworkURL, size: 42)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(album.title)
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    Text("\(album.artistName) · \(album.tracks.count) songs")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                }

                Section("Unified Album Identity") {
                    TextField("Merged Album Title", text: $targetTitle)
                    TextField("Merged Album Artist", text: $targetArtist)
                }
            }
            .navigationTitle("Merge Albums")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Merge") {
                        let chosen = library.albums.filter { selectedAlbumIDs.contains($0.id) }
                        DatabaseStore.mergeAlbums(chosen, intoTitle: targetTitle, albumArtist: targetArtist)
                        Task {
                            await library.refresh()
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                    .disabled(selectedAlbumIDs.count < 2 || targetTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                if let sourceAlbum {
                    selectedAlbumIDs.insert(sourceAlbum.id)
                    targetTitle = sourceAlbum.title
                    targetArtist = sourceAlbum.artistName
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - B4: Folder Hierarchy Browser (Tucked in Settings Popover)

struct FolderBrowserPopoverView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            DirectoryListingView(directoryURL: DatabaseStore.folder, isRoot: true)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                    }
                }
        }
        .frame(idealWidth: 370, idealHeight: 540)
        .preferredColorScheme(.dark)
    }
}

private struct DirectoryListingView: View {
    let directoryURL: URL
    let isRoot: Bool

    @State private var subdirectories: [URL] = []
    @State private var audioFiles: [URL] = []

    var body: some View {
        List {
            if !audioFiles.isEmpty {
                Section {
                    HStack(spacing: 12) {
                        Button {
                            playDirectory(shuffled: false)
                        } label: {
                            Label("Play Folder", systemImage: "play.fill")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Palette.pillIcon)
                        }
                        Spacer()
                        Button {
                            playDirectory(shuffled: true)
                        } label: {
                            Label("Shuffle", systemImage: "shuffle")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Palette.pillIcon)
                        }
                    }
                }
            }

            if !subdirectories.isEmpty {
                Section("Folders") {
                    ForEach(subdirectories, id: \.path) { folderURL in
                        NavigationLink {
                            DirectoryListingView(directoryURL: folderURL, isRoot: false)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "folder.fill")
                                    .foregroundStyle(Palette.pillIcon)
                                Text(folderURL.lastPathComponent)
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                            }
                        }
                    }
                }
            }

            if !audioFiles.isEmpty {
                Section("Audio Files (\(audioFiles.count))") {
                    ForEach(Array(audioFiles.enumerated()), id: \.element.path) { index, fileURL in
                        Button {
                            playFile(at: index)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "music.note")
                                    .foregroundStyle(.secondary)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(track(for: fileURL).title)
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    Text(fileURL.lastPathComponent)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                }
            }

            if subdirectories.isEmpty && audioFiles.isEmpty {
                Section {
                    Text("No subfolders or audio files in this directory.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(isRoot ? "Music Folder" : directoryURL.lastPathComponent)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { loadDirectory() }
    }

    private func loadDirectory() {
        let fm = FileManager.default
        guard let urls = try? fm.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) else { return }

        let systemSkip: Set<String> = ["Artwork", "Archive"]
        var dirs: [URL] = []
        var files: [URL] = []
        for url in urls {
            let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
            if isDir {
                if isRoot && systemSkip.contains(url.lastPathComponent) { continue }
                dirs.append(url)
            } else if LibraryScanner.supportedExtensions.contains(url.pathExtension.lowercased()) {
                files.append(url)
            }
        }
        subdirectories = dirs.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
        audioFiles = files.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
    }

    private func track(for fileURL: URL) -> MediaItem {
        let entries = DatabaseStore.loadEntries()
        if let cached = entries[fileURL.path]?.item {
            return cached
        }
        return MediaItem(
            id: "local.\(fileURL.path)",
            title: fileURL.deletingPathExtension().lastPathComponent,
            artistName: directoryURL.lastPathComponent,
            albumTitle: directoryURL.lastPathComponent,
            albumArtistName: nil,
            duration: nil,
            artworkURL: nil,
            source: .localFile(fileURL: fileURL)
        )
    }

    private func playDirectory(shuffled: Bool) {
        let queue = audioFiles.map { track(for: $0) }
        guard !queue.isEmpty else { return }
        let player = MusicBackend.shared.player
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<queue.count) : 0
        Task { try? await player.play(queue[first], queue: queue) }
    }

    private func playFile(at index: Int) {
        let queue = audioFiles.map { track(for: $0) }
        guard queue.indices.contains(index) else { return }
        Task { try? await MusicBackend.shared.player.play(queue[index], queue: queue) }
    }
}

// MARK: - D5: Track Technical Info & Audio Specs Popover

struct TrackInfoPopoverView: View {
    let track: MediaItem
    @Environment(\.dismiss) private var dismiss

    struct AudioSpecs: Sendable {
        var formatName: String = "—"
        var sampleRateHz: Double?
        var bitDepth: Int?
        var channels: Int?
        var fileSizeBytes: Int64?
        var estimatedBitrateKbps: Int?
        var peakDB: Float?
        var rmsDB: Float?
        var recommendedGain: Float?
        var filePath: String?
    }

    @State private var specs = AudioSpecs()
    @State private var loading = true
    @State private var isEditing = false
    @State private var editTitle = ""
    @State private var editArtist = ""
    @State private var editAlbum = ""
    @State private var editGenre = ""
    @State private var editYear = ""

    var body: some View {
        NavigationStack {
            TrackInfoBody(
                track: track,
                specs: specs,
                isEditing: $isEditing,
                editTitle: $editTitle,
                editArtist: $editArtist,
                editAlbum: $editAlbum,
                editGenre: $editGenre,
                editYear: $editYear,
                onSaveEdits: saveEdits
            )
            .navigationTitle("Track Info")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if isEditing {
                        Button("Save") {
                            saveEdits()
                            isEditing = false
                        }
                        .fontWeight(.semibold)
                    } else {
                        Button("Edit") { beginEditing() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task { await inspectTrack() }
        }
        .frame(idealWidth: 350, idealHeight: 480)
        .preferredColorScheme(.dark)
    }

    private func beginEditing() {
        editTitle = track.title
        editArtist = track.artistName
        editAlbum = track.albumTitle ?? ""
        editGenre = track.genre ?? ""
        editYear = track.year.map(String.init) ?? ""
        isEditing = true
    }

    /// Metadata edits write a `TagOverride` (non-destructive, keyed by file
    /// path or item id) and refresh the library, so local rows regroup
    /// immediately and streamed rows keep their corrections too.
    private func saveEdits() {
        var ov = DatabaseStore.tagOverride(for: track) ?? DatabaseStore.TagOverride()
        ov.title = editTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        ov.artistName = editArtist.trimmingCharacters(in: .whitespacesAndNewlines)
        ov.albumTitle = editAlbum.trimmingCharacters(in: .whitespacesAndNewlines)
        ov.genre = editGenre.trimmingCharacters(in: .whitespacesAndNewlines)
        ov.year = Int(editYear.trimmingCharacters(in: .whitespacesAndNewlines))
        DatabaseStore.setTagOverride(ov, for: track)
        Task { await MediaLibrary.shared.refresh() }
    }

    private func inspectTrack() async {
        var out = AudioSpecs()
        switch track.source {
        case .localFile(let url):
            out.filePath = url.path
            out.formatName = url.pathExtension.uppercased()
            let vals = try? url.resourceValues(forKeys: [.fileSizeKey])
            if let fsize = vals?.fileSize {
                out.fileSizeBytes = Int64(fsize)
            }
            let asset = AVURLAsset(url: url)
            let dur = (try? await asset.load(.duration).seconds) ?? track.duration ?? 0
            if let fsize = out.fileSizeBytes, dur > 0.5 {
                out.estimatedBitrateKbps = Int((Double(fsize) * 8.0 / dur / 1000.0).rounded())
            }
            if let audioTrack = (try? await asset.loadTracks(withMediaType: .audio))?.first,
               let descs = try? await audioTrack.load(.formatDescriptions),
               let firstDesc = descs.first,
               let asbd = CMAudioFormatDescriptionGetStreamBasicDescription(firstDesc)?.pointee {
                out.sampleRateHz = asbd.mSampleRate
                out.channels = Int(asbd.mChannelsPerFrame)
                if asbd.mBitsPerChannel > 0 {
                    out.bitDepth = Int(asbd.mBitsPerChannel)
                }
            }
            if let env = await AudioEnvelope.load(url: url) {
                if env.rawPeak > 0 {
                    out.peakDB = 20.0 * log10(env.rawPeak)
                }
                if env.rawRMS > 0 {
                    out.rmsDB = 20.0 * log10(env.rawRMS)
                }
                out.recommendedGain = env.recommendedGain
            }
        case .catalogTrack(let provider, _, let streamURL):
            out.formatName = "\(provider.uppercased()) Stream (\(streamURL.pathExtension.uppercased()))"
            out.filePath = streamURL.absoluteString
        case .moduleTrack(let moduleID, let trackID):
            out.formatName = "Module (\(moduleID))"
            out.filePath = trackID
        }
        specs = out
        loading = false
    }
}

private struct TrackInfoBody: View {
    typealias Specs = TrackInfoPopoverView.AudioSpecs
    let track: MediaItem
    let specs: Specs
    @Binding var isEditing: Bool
    @Binding var editTitle: String
    @Binding var editArtist: String
    @Binding var editAlbum: String
    @Binding var editGenre: String
    @Binding var editYear: String
    let onSaveEdits: () -> Void

    var body: some View {
        List {
            Section("Track") {
                if isEditing {
                    LabeledContent("Title") {
                        TextField("Title", text: $editTitle)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Artist") {
                        TextField("Artist", text: $editArtist)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Album") {
                        TextField("Album", text: $editAlbum)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Genre") {
                        TextField("Genre", text: $editGenre)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Year") {
                        TextField("Year", text: $editYear)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                    }
                } else {
                    LabeledContent("Title", value: track.title)
                    LabeledContent("Artist", value: track.displayArtist)
                    if let album = track.albumTitle {
                        LabeledContent("Album", value: album)
                    }
                    if let genre = track.genre {
                        LabeledContent("Genre", value: genre)
                    }
                    if let year = track.year {
                        LabeledContent("Year", value: String(year))
                    }
                    LabeledContent("Source", value: track.sourceLabel)
                }
            }

            Section("Audio Signal & Format") {
                LabeledContent("Codec / Container", value: specs.formatName)
                if let sr = specs.sampleRateHz, sr > 0 {
                    LabeledContent("Sample Rate", value: String(format: "%.1f kHz", sr / 1000.0))
                }
                if let depth = specs.bitDepth, depth > 0 {
                    LabeledContent("Bit Depth", value: "\(depth)-bit")
                }
                if let ch = specs.channels, ch > 0 {
                    LabeledContent("Channels", value: ch == 1 ? "Mono (1)" : (ch == 2 ? "Stereo (2)" : "\(ch) ch"))
                }
                if let kbps = specs.estimatedBitrateKbps, kbps > 0 {
                    LabeledContent("Bitrate", value: "\(kbps) kbps")
                }
                if let size = specs.fileSizeBytes, size > 0 {
                    LabeledContent("File Size", value: ByteCountFormatter.string(fromByteCount: size, countStyle: .file))
                }
            }

            if specs.rmsDB != nil || specs.peakDB != nil {
                Section("Loudness & Dynamics") {
                    if let peak = specs.peakDB {
                        LabeledContent("True Peak", value: String(format: "%+.1f dBFS", peak))
                    }
                    if let rms = specs.rmsDB {
                        LabeledContent("Average RMS", value: String(format: "%+.1f dBFS", rms))
                    }
                    if let gain = specs.recommendedGain {
                        let gainDB = 20.0 * log10(max(0.01, gain))
                        LabeledContent("Auto-Norm Gain", value: String(format: "%.2f× (%+.1f dB)", gain, gainDB))
                    }
                }
            }

            if let path = specs.filePath {
                Section("File Location") {
                    Text(path)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .textSelection(.enabled)
                }
            }
        }
    }
}

// MARK: - TEMP DEBUG (owner): stage named eras → Library + offline

/// TEMP DEBUG — fetches the trackers for the owner's problem-era list,
/// matches eras by folded name, runs the EXISTING recording (<20s + dead
/// markings) and quality filters, resolves links, and downloads offline
/// (which also lands the rows in the Library). Features stay included —
/// nothing here excludes them. Delete this whole extension plus the debug
/// Section / state in BackendSettingsView when done.
extension BackendSettingsView {
    /// Artist keyword (folded substring of the archive artist name) + era
    /// keywords (folded substring of the era name, ANY matches) + label.
    private struct DebugEraTarget {
        let artistKeyword: String
        let eraKeywords: [String]
        let label: String
        /// True = bypass the latest-version filter for this target (stage
        /// EVERY [v#] instead of only the newest + ⭐ takes).
        let allVersions: Bool
        init(artistKeyword: String, eraKeywords: [String], label: String, allVersions: Bool = false) {
            self.artistKeyword = artistKeyword
            self.eraKeywords = eraKeywords
            self.label = label
            self.allVersions = allVersions
        }
    }

    private static var debugEraTargets: [DebugEraTarget] = [
        // TEMP: everything else finished staging — only I AM MUSIC runs.
        // Uncomment to re-stage the rest.
        // DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["yandhi"], label: "Yandhi"),
        // DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["vultures"], label: "Vultures"),
        // DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["pastel"], label: "Good Ass Job (pastel)"),
        // DebugEraTarget(artistKeyword: "carti", eraKeywords: ["whole lotta red v1"], label: "WLR v1"),
        // DebugEraTarget(artistKeyword: "carti", eraKeywords: ["whole lotta red v2"], label: "WLR v2"),
        // DebugEraTarget(artistKeyword: "carti", eraKeywords: ["die lit deluxe"], label: "Die Lit Deluxe"),
        // DebugEraTarget(artistKeyword: "carti", eraKeywords: ["trackless"], label: "WLR released FLAC trackless"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["i am music"], label: "I Am Music sessions", allVersions: true),
        // DebugEraTarget(artistKeyword: "carti", eraKeywords: ["narcissist"], label: "Narcissist v1"),
        // DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["pink tape"], label: "Pink Tape sessions"),
        // DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["eternal atake", "eternal awake"], label: "Eternal Atake sessions"),
        // DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["16*29", "1629"], label: "16*29 sessions"),
        // DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["barter 16"], label: "Barter 16 sessions"),
        // DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["vs the world 2"], label: "LUV vs TW2 sessions"),
    ]

    /// TEMP DEBUG entry point (the button). Sequential per era so the
    /// status line says which era is resolving/downloading right now.
    fileprivate func stageDebugEras() {
        guard !debugEraBusy else { return }
        debugEraBusy = true
        debugEraStatus = "Fetching artist list…"
        Task {
            var stagedCount = 0
            var skippedCount = 0
            var stagedEras: [String] = []
            var missing: [String] = []
            var seen: Set<String> = []
            var seenIDs: Set<String> = []
            // The version filter is default-ON: if it got switched off,
            // every [v#] take downloads (the dupes). Force it back on.
            var filterNote = ""
            if !ModSettings.shared.downloadLatestVersion {
                ModSettings.shared.downloadLatestVersion = true
                filterNote = " (Version filter was OFF — turned back ON.)"
            }
            do {
                let artists = try await ArtistGridAPI.shared.fetchArtists()
                for target in Self.debugEraTargets {
                    if Task.isCancelled { break }
                    debugEraStatus = "Finding \(target.label)…"
                    let candidates = artists.filter { Self.fold($0.name).contains(target.artistKeyword) }
                    var matched = false
                    for artist in candidates {
                        if Task.isCancelled { break }
                        guard let response = try? await ArtistGridAPI.shared.fetchTracker(for: artist) else { continue }
                        let groups = Self.matchingEraGroups(in: response, keywords: target.eraKeywords)
                        if groups.isEmpty { continue }
                        // First artist that owns these eras wins: one keyword
                        // (e.g. "kanye") can match several artist rows and
                        // restage the same songs under each — the "cycling".
                        matched = true
                        for (gi, group) in groups.enumerated() {
                            let key = "\(artist.sheetId)#\(Self.fold(group.name))"
                            guard seen.insert(key).inserted else { continue }
                            if Task.isCancelled { break }
                            debugEraStatus = "\(target.label): \(group.name) (\(gi + 1)/\(groups.count)) — resolving…"
                            let result = await Self.downloadEraGroup(artist: artist,
                                                                    eraName: group.name,
                                                                    tracks: group.tracks,
                                                                    cover: group.cover,
                                                                    alreadyHave: seenIDs,
                                                                    keepLatestOnly: !target.allVersions)
                            seenIDs.formUnion(result.ids)
                            stagedCount += result.downloaded
                            skippedCount += result.skipped
                            if result.downloaded > 0 {
                                var entry = "\(artist.name) — \(group.name) (\(result.downloaded) new)"
                                if result.skipped > 0 { entry += " [\(result.skipped) skipped]" }
                                stagedEras.append(entry)
                            }
                        }
                        break
                    }
                    if !matched { missing.append(target.label) }
                }
            } catch {
                debugEraStatus = "Artist list failed: \(error.localizedDescription)"
                debugEraBusy = false
                return
            }
            debugEraStatus = "Final library refresh…"
            await MediaLibrary.shared.refresh(forceScan: true)
            debugEraBusy = false
            var summary = "Staged \(stagedCount) tracks in \(stagedEras.count) eras, skipped \(skippedCount) dupes/already-have.\(filterNote)"
            if !missing.isEmpty { summary += " Missing: \(missing.joined(separator: ", "))." }
            debugEraStatus = summary
        }
    }

    /// Fold for matching: diacritic/case-insensitive, punctuation → space.
    fileprivate static func fold(_ s: String) -> String {
        let lowered = s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).lowercased()
        let spaced = lowered.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? Character($0) : " " }
        return String(spaced).split(separator: " ").joined(separator: " ")
    }

    /// Eras (or flat-representation era groups) whose folded name contains
    /// any keyword. Era order = tracker order; dupes by folded name skipped.
    fileprivate static func matchingEraGroups(in response: V3Response, keywords: [String])
    -> [(name: String, tracks: [V3Track], cover: URL?)] {
        var out: [(name: String, tracks: [V3Track], cover: URL?)] = []
        var seen: Set<String> = []
        if let eras = response.eras, !eras.isEmpty {
            for era in eras where keywords.contains(where: { fold(era.name).contains($0) }) {
                guard seen.insert(fold(era.name)).inserted else { continue }
                out.append((era.name, era.tracks, ArtistCatalogView.eraArtworkURL(era)))
            }
        } else if let flat = response.tracks, !flat.isEmpty {
            let byEra = Dictionary(grouping: flat, by: \.era)
            for eraName in byEra.keys.sorted() where keywords.contains(where: { fold(eraName).contains($0) }) {
                guard seen.insert(fold(eraName)).inserted else { continue }
                out.append((eraName, (byEra[eraName] ?? []).map(\.track), nil))
            }
        }
        return out
    }

    /// Filter (existing recording + quality logic) → resolve (bounded at 4,
    /// mirroring the artist screen — links are slow right now) → dupe-skip
    /// (same song across eras / re-runs / already on disk) → offline
    /// download through the existing latest-version filter (which also
    /// lands the rows in the Library). Returns downloaded + skipped counts
    /// and every considered id (so later eras skip them too).
    fileprivate static func downloadEraGroup(artist: Artist, eraName: String, tracks: [V3Track], cover: URL?, alreadyHave: Set<String>, keepLatestOnly: Bool = true) async -> (downloaded: Int, skipped: Int, ids: [String]) {
        var ordered: [(track: V3Track, index: Int)] = []
        var position = 0
        for track in tracks where !ArtistCatalogView.isLowQuality(track.quality) && ArtistCatalogView.isRecording(track) {
            ordered.append((track, position))
            position += 1
        }
        guard !ordered.isEmpty else { return (0, 0, []) }
        let resolved: [String: URL] = await withTaskGroup(of: (String, URL?).self, returning: [String: URL].self) { group in
            var upcoming = ordered.makeIterator()
            for _ in 0..<4 {
                guard let next = upcoming.next() else { break }
                group.addTask { (next.track.stableID, await TrackLinkResolver.resolve(track: next.track)) }
            }
            var out: [String: URL] = [:]
            for await (id, url) in group {
                if Task.isCancelled { break }
                if let url { out[id] = url }
                if let next = upcoming.next() {
                    group.addTask { (next.track.stableID, await TrackLinkResolver.resolve(track: next.track)) }
                }
            }
            return out
        }
        let items: [MediaItem] = ordered.compactMap { (track, index) in
            guard let url = resolved[track.stableID] else { return nil }
            return MediaItem(
                id: "artistgrid.\(artist.sheetId).\(track.stableID)",
                title: track.name.title,
                artistName: track.name.credits.first ?? artist.name,
                albumTitle: eraName,
                albumArtistName: artist.name,
                duration: ArtistCatalogView.seconds(track.trackLength),
                artworkURL: cover,
                source: .catalogTrack(provider: "artistgrid", trackID: track.stableID, streamURL: url),
                trackNumber: index + 1)
        }
        let final = keepLatestOnly ? OfflineDownloadManager.filterLatestVersions(items) : items
        // Dupe guard: the same song shows up in several eras (and re-runs
        // restage everything). Skip ids seen this run and anything whose
        // audio is already on disk from before — no double downloads.
        var fresh: [MediaItem] = []
        var skipped = 0
        for item in final {
            var remoteIDs = [item.id]
            if case .catalogTrack(_, let trackID, _) = item.source { remoteIDs.append(trackID) }
            if remoteIDs.contains(where: { alreadyHave.contains($0) }) { skipped += 1; continue }
            if remoteIDs.contains(where: { OfflineDownloadManager.localURL(forRemoteID: $0) != nil }) { skipped += 1; continue }
            fresh.append(item)
        }
        let ids = final.map(\.id)
        guard !fresh.isEmpty else { return (0, skipped, ids) }
        // No per-era refresh: the stager refreshes once for all eras.
        // (Single-era callers keep the default refresh via downloadBatch.)
        await OfflineDownloadManager.shared.downloadBatch(fresh, resolvedURLs: resolved, label: "\(artist.name) — \(eraName)", refreshAfter: false, keepLatestOnly: keepLatestOnly)
        return (fresh.count, skipped, ids)
    }
}
