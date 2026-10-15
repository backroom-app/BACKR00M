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
    @State private var loadedImage: UIImage?
    /// Remote cover that landed via the retry task below (AsyncImage
    /// alone fails permanently on a transient blip). Reset on URL change
    /// by the `.id(url)` remount, same as `loadedImage`.
    @State private var remoteImage: UIImage?

    private var image: UIImage? {
        guard let url, url.isFileURL else { return nil }
        if let cached = Self.fileCache[url.path] { return cached }
        guard let image = UIImage(contentsOfFile: url.path) else { return nil }
        Self.fileCache[url.path] = image
        return image
    }

    var body: some View {
        Group {
            if let url, url.isFileURL {
                // LOCAL FILE FAST PATH: artwork on disk loads synchronously, so
                // the album art is present the instant the screen appears
                // instead of flashing AsyncImage's placeholder while it
                // resolves. This is the album-header/queue art path — local
                // covers should never lag.
                if let image = loadedImage ?? image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    placeholder
                }
            } else if let url {
                // Remote catalog art. Cache-first: a screen that prefetched the
                // pictures it is about to draw (the artist page does — see
                // `ArtworkCache`) gets them on the first frame, with no
                // placeholder and no fade. `AsyncImage` below is the fallback
                // for what the prefetch didn't cover, and it stores what it
                // loads so scrolling back is instant too.
                if let cached = ArtworkCache.shared.image(for: url) {
                    Image(uiImage: cached)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else if let remoteImage {
                    Image(uiImage: remoteImage)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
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
                }
            } else {
                placeholder
            }
        }
        .frame(width: size, height: size)
        .clipShape(circular ? AnyShape(Circle()) : AnyShape(RoundedRectangle(cornerRadius: radius)))
        .overlay(artworkHairline)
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
                Toggle("Tick-free art morph (spike)", isOn: $mod.nativeMorph)
                settingDescription("Artwork rides the bar's own animation instead of the per-tick follower. Experimental — off unless testing.")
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
        var ctxInfo = ""
        if let c = ctxVC {
            if c.viewIfLoaded != nil {
                let g = contextGeometry(c)
                let f = g.frame
                ctxInfo = " ctx=[\(Int(f.origin.x)),\(Int(f.origin.y))," +
                    "\(Int(f.size.width)),\(Int(f.size.height))]\(g.onScreen ? "" : "OFF")"
            } else {
                ctxInfo = " ctx=noview"
            }
        }
        // Wedged recognizers: began/changed that never settled eat touch-ups
        // (button highlights, then nothing fires, menus never trigger).
        var stuck: [String] = []
        var visited = 0
        func walk(_ view: UIView) {
            guard stuck.count < 4, visited < 6000 else { return }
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
        walk(window)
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
            " stuckG=\(stuck.count) morph=\(morph) wins\(wins.count)=[\(wins.joined(separator: " "))]\(ctxInfo)"
        if !stuck.isEmpty { line += " [" + stuck.joined(separator: " ") + "]" }
        return line
    }

    /// Frame of a presented context-menu VC in window coordinates, plus
    /// whether any of it is actually on screen. Shared by the log line and
    /// the healer so both judge by the same geometry.
    private static func contextGeometry(_ vc: UIViewController) -> (frame: CGRect, onScreen: Bool) {
        guard let v = vc.viewIfLoaded, let w = v.window else { return (.zero, false) }
        let f = v.convert(v.bounds, to: w)
        let on = w.bounds.intersects(f) && !f.isEmpty && !v.isHidden && v.alpha >= 0.01
        return (f, on)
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
    static func healIfStuck(force: Bool = false) -> Bool {
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene }).first?.keyWindow else { return false }
        var vc = window.rootViewController
        var healed = false
        var depth = 0
        while let current = vc, depth < 8 {
            let next = current.presentedViewController
            let name = String(describing: type(of: current))
            if name.contains("ContextMenu"),
               current.transitionCoordinator == nil,
               !current.isBeingDismissed,
               force || !contextGeometry(current).onScreen {
                current.dismiss(animated: false)
                healed = true
            }
            vc = next
            depth += 1
        }
        // Began/changed recognizers that never settle: the dismiss drag
        // leaves the context menu's own flex + selection pans wedged, and
        // they swallow later menu-item touches (highlight, no fire).
        // Scoped to Apple's menu machinery only — never touch scrolls.
        var visited = 0
        func walk(_ view: UIView) {
            guard visited < 6000 else { return }
            visited += 1
            for g in view.gestureRecognizers ?? [] {
                guard g.state == .began || g.state == .changed else { continue }
                let n = String(describing: type(of: g))
                guard n.contains("Flex") || n.contains("ContextMenu") ||
                        n.contains("Selection") || n.contains("Preview") else { continue }
                g.isEnabled = false
                g.isEnabled = true
                healed = true
            }
            for sub in view.subviews { walk(sub) }
        }
        walk(window)
        return healed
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
                    LabeledContent("Artist", value: track.artistName.isEmpty ? "Unknown" : track.artistName)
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
