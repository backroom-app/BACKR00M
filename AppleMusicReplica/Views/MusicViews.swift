import ArtistGridKit
import AVFoundation
import CoreMedia
import ImageIO
import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

// Backend-bound presentation glue: the traced AlbumDetailView and the cover
// artwork helpers, plus the Last.fm settings screen. The Now Playing /
// album screens are the traced designs (AlbumDetailView, NowPlayingView)
// fed with real MediaItems via AlbumPresentation.

// MARK: - Local album → traced album detail

/// Catalog-rail backing for LocalAlbumView's More By / Other Versions
/// rails: same-artist albums and same-titled releases from the library,
/// self excluded, capped at 10.
private enum RelatedAlbums {
    static func sameArtist(as album: LocalAlbum, in albums: [LocalAlbum]) -> [AlbumDetailView.RelatedAlbum] {
        albums.filter { $0.artistName == album.artistName && $0.id != album.id }
            .prefix(10).map(mini)
    }
    static func sameTitle(as album: LocalAlbum, in albums: [LocalAlbum]) -> [AlbumDetailView.RelatedAlbum] {
        let want = fold(album.title)
        return albums.filter { $0.id != album.id && fold($0.title) == want }
            .prefix(10).map(mini)
    }
    private static func mini(_ album: LocalAlbum) -> AlbumDetailView.RelatedAlbum {
        AlbumDetailView.RelatedAlbum(id: album.id, title: album.title,
                                     artists: album.artistName,
                                     artworkURL: album.artworkURL)
    }
    private static func fold(_ s: String) -> String {
        s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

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
    @State private var removeSaved: LocalAlbum?
    @State private var quality: AlbumQuality?
    /// Apple's header line + notes for a saved iTunes album (rows keep only the track id).
    @State private var facts: AppleSearchSuggestions.AlbumFacts?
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
        let shownFacts = facts ?? AlbumFactsStore.facts(title: currentAlbum.title, artist: currentAlbum.artistName)
        let display: Album = {
            var d = AlbumPresentation
                .makeAlbum(title: currentAlbum.title,
                           artists: currentAlbum.artistName,
                           artworkURL: currentAlbum.artworkURL,
                           tracks: tracks,
                           fallbackGenreYear: shownFacts?.headerLine)
                // The yellow row badge comes from the same live map.
                .markingDuplicates(Set(duplicateMap.keys))
            d.description = shownFacts?.notes
            d.quality = quality
            return d
        }()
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
            onPlayAfter: { player.playAfter(tracks) },
            onSelectSong: { index in playAt(tracks, index) },
            menuActions: [
                // MENU OVERHAUL: Apple's album 3-dot menu shape — Play Next
                // queue insertion (after the playing track, falling back to
                // starting the album when nothing plays), then the playlist/
                // share strip. Play and Shuffle stay on the header buttons
                // (onPlay/onShuffle). No Play Last — the owner removed it.
                AlbumMenuAction(title: "Play Next",
                                systemImage: "text.line.first.and.arrowtriangle.forward") {
                    player.playNext(tracks)
                },
                AlbumMenuAction(title: "Add to Playlist…",
                                systemImage: "text.badge.plus") {
                    pendingAdd = PendingPlaylistAdd(items: tracks)
                },
                AlbumMenuAction(title: "Edit Album Tags…",
                                systemImage: "tag") {
                    showAlbumTagEditor = true
                },
                AlbumMenuAction(title: "Merge Into Another Album…",
                                systemImage: "arrow.triangle.merge") {
                    showMergeAlbumSheet = true
                },
                AlbumMenuAction(title: "Share Album",
                                systemImage: "square.and.arrow.up") {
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
            deleteAlbumAction: AlbumMenuAction(
                title: "Delete from Library",
                systemImage: "trash",
                role: .destructive
            ) {
                // Saved-from-search albums have no files to archive.
                if deletable.isEmpty { removeSaved = currentAlbum } else { confirmDeleteAlbum = true }
            },
            // The second choice behind the checkmark: the same Archive move
            // as Delete Album, plus the download bookkeeping, with no second
            // confirmation (the prompt WAS the confirmation).
            onDeleteAlbumFromLibrary: { deleteFromLibrary(deletable) },
            activeSourceID: player.currentTrack?.id,
            activeIsPlaying: player.isPlaying,
            // Library albums show the download circle (Apple's third
            // button). Fully-local files no-op inside download() while
            // stream tracks in the album actually fetch.
            onDownloadAlbum: {
                let items = tracks
                let title = currentAlbum.title
                Task { await OfflineDownloadManager.shared.downloadBatch(items, label: title) }
            },
            onShareAlbum: {
                ShareKit.present([shareText(for: display)])
            },
            moreByTitle: "More by \(album.artistName)",
            moreByAlbums: RelatedAlbums.sameArtist(as: album, in: library.albums),
            otherVersions: RelatedAlbums.sameTitle(as: album, in: library.albums),
            relatedDestination: { related in
                AnyView(LocalAlbumView(album: library.albums.first(where: { $0.id == related.id }) ?? album))
            }
        )
        // Same shape as the clear-archive confirmation: "Are you sure?" +
        // what moves where + destructive confirm + cancel.
        .albumDeleteAlerts($removeSaved) { dismiss() }
        .alert("Are you sure?", isPresented: $confirmDeleteAlbum) {
            Button("Delete from Library", role: .destructive) {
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
                // Every row of the album goes, not just the archived files' (review
                // PR #8): stream-only rows kept the album in the Library.
                DatabaseStore.deleteFromDatabase(itemIDs: Set(currentAlbum.tracks.map(\.id)))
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
        .task(id: album.tracks.map(\.id)) {
            quality = await AlbumQualityScanner.scan(AlbumPresentation.canonicalOrder(album.tracks))
        }
        .task(id: album.id) {
            // Saved from search: the rows still carry the iTunes track id.
            let id = album.tracks.lazy.compactMap { track -> String? in
                if case .catalogTrack("itunes", let id, _) = track.source { return id }
                return nil
            }.first
            let t0 = CFAbsoluteTimeGetCurrent()
            if AlbumFactsStore.facts(title: album.title, artist: album.artistName) != nil {
                amrTimingLog("album facts \"\(album.title)\": cached")
            }
            guard let id,
                  AlbumFactsStore.facts(title: album.title, artist: album.artistName) == nil,
                  let fetched = await AppleSearchSuggestions.shared.albumFacts(forTrackID: id) else { return }
            amrTimingLog("album facts \"\(album.title)\": fetched in \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
            facts = fetched
            AlbumFactsStore.save(fetched, title: album.title, artist: album.artistName)
            await AlbumFactsStore.applyArtwork(fetched, title: album.title, artist: album.artistName)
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

    /// "Delete from Library" in the downloaded album's checkmark prompt. Same
    /// semantics as the menu's Delete Album (files move to Archive — this app
    /// never trashes), plus what a downloaded album needs: its remote->local
    /// pairings are dropped and the retired stream rows are DISCARDED instead
    /// of restored, so the album leaves the Library instead of falling back
    /// to streaming the moment its files go.
    private func deleteFromLibrary(_ deletable: [MediaItem]) {
        let currentAlbum = library.albums.first(where: { $0.id == album.id }) ?? album
        var ids = currentAlbum.tracks.map(\.id)
        // The retired rows and the remap are keyed by the STREAM ids, not the files'
        // own library ids: resolve them before the pairings are forgotten (review
        // PR #8: matching on the local ids discarded nothing).
        for item in deletable {
            if let path = item.localFileURL?.path {
                ids.append(contentsOf: OfflineDownloadManager.remoteIDs(forLocalPath: path))
            }
        }
        let moved = LibraryScanner.archiveAlbum(tracks: deletable)
        for id in ids { OfflineDownloadManager.forgetDownload(remoteID: id) }
        for item in moved {
            if let path = item.localFileURL?.path {
                OfflineDownloadManager.forgetDownload(localPath: path)
            }
        }
        _ = OfflineDownloadManager.takeRetiredStreamRows(matching: ids)
        guard !moved.isEmpty else {
            deleteNothingFound = true
            return
        }
        // The whole album leaves, stream-only rows included (review PR #8).
        DatabaseStore.deleteFromDatabase(itemIDs: Set(currentAlbum.tracks.map(\.id)))
        Task { await library.refresh(forceScan: true) }
        dismiss()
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

/// Mean download progress over the tracks with a live job (nil = nothing
/// downloading). Shared by the cell icon and the grid labels, so the ring
/// and the progress slider always read the same number. Main-actor: job
/// state lives there, and all callers are view bodies.
@MainActor
func meanDownloadProgress(for tracks: [MediaItem]) -> Double? {
    let fracs = tracks.compactMap { OfflineDownloadManager.shared.state(for: $0.id) }
        .filter { !$0.isCompleted && $0.error == nil }
        .map { $0.progress }
    guard !fracs.isEmpty else { return nil }
    return fracs.reduce(0, +) / Double(fracs.count)
}

/// Album download state icon for LIBRARY album cells (the Recently Added
/// grid + the Albums grid): a trailing ring while downloading, an orange mark
/// only when the last attempt failed. Apple's own grid shows NOTHING for an
/// album that is already offline — the tile is the same tile whether its
/// songs stream or play from disk — so the red "downloaded" mark is gone.
/// Downloading itself lives in the cell's long-press menu. The success haptic
/// on completion lives in ContentView, gated on the Library tab being
/// frontmost with Now Playing closed.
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
            if let progress = meanDownloadProgress(for: tracks) {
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
            } else if hasDownloadError {
                // Failed: orange mark keeps the reason one tap away (the
                // idle download action lives in the cell's long-press menu).
                Button {
                    showDownloadError = true
                } label: {
                    Image(systemName: "arrow.down.circle")
                        .font(.system(size: 18))
                        .foregroundStyle(.orange)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Download failed — tap for details")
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
            // Idle: nothing inline — downloading lives in the long-press menu.
        }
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

    /// Single file-art resolver shared by the views AND the music-bar loader
    /// (see ArtworkLoader.uiImage): container-proofed, existence-checked,
    /// cached — whatever the grid shows, the bar can load, so the two paths
    /// can no longer disagree (restored queues with dead-container URLs
    /// placeholdered the bar while every ArtworkView rebased fine).
    /// Decoded cover for a file URL, downsampled to `maxPixel`.
    ///
    /// The covers on this device run to 2.3 MB and several thousand pixels a
    /// side, and `UIImage(contentsOfFile:)` decodes ALL of that at draw time:
    /// the Library's first frame paid ~3.5s decoding a dozen tiles at full
    /// size (measured build 43). ImageIO's thumbnail decode produces only the
    /// pixels the tile can show, so the same frame costs a few ms per tile.
    /// The cache is keyed by path + size bucket, so a 78pt tile and the 254pt
    /// album header each keep their own right-sized copy of one file.
    static func resolvedFileImage(_ url: URL, maxPixel: CGFloat = 1400) -> UIImage? {
        // Container-proofing: a persisted row may name a dead container
        // (see ArtworkStore.rebasedArtworkURL) — resolve before reading.
        let live = ArtworkStore.rebasedArtworkURL(url) ?? url
        let bucket = max(64, Int(maxPixel.rounded(.up)))
        let key = Self.fileCacheKey(path: live.path, bucket: bucket)
        // Recurring existence check: the cache holds a decoded image per
        // path, but a cover file deleted (or moved) after caching must read
        // as gone — albums, songs and managers fall back to the next cover
        // instead of showing a dead image.
        if FileManager.default.fileExists(atPath: live.path) {
            if let cached = Self.fileCache[key] { return cached }
        } else {
            Self.fileCache = Self.fileCache.filter { !$0.key.hasPrefix(live.path + "#") }
            Self.holdLastShown.removeValue(forKey: url)
            if Self.loggedArtFailures.insert(live.path).inserted {
                ArtworkDiary.note("ArtworkView file gone: \(live.lastPathComponent)")
            }
            return nil
        }
        guard let image = Self.downsampledImage(atPath: live.path, maxPixel: bucket) else {
            if Self.loggedArtFailures.insert(live.path).inserted {
                let fm = FileManager.default
                ArtworkDiary.note(
                    "ArtworkView file miss: \(live.lastPathComponent) " +
                    "stored=\(url.path) exists(stored)=\(fm.fileExists(atPath: url.path)) " +
                    "exists(live)=\(fm.fileExists(atPath: live.path))")
            }
            return nil
        }
        Self.fileCache[key] = image
        return image
    }

    nonisolated private static func fileCacheKey(path: String, bucket: Int) -> String {
        "\(path)#\(bucket)"
    }

    /// UIImage across an actor boundary. Decoded bitmaps are immutable once
    /// produced here, which is all the sendability checker needs to know.
    private struct SendableImage: @unchecked Sendable {
        let image: UIImage?
        init(_ image: UIImage?) { self.image = image }
    }

    /// ImageIO thumbnail decode: only `maxPixel`-sized pixels are ever
    /// produced, so a 4000px cover costs a tile's worth of memory and time.
    /// `ShouldCacheImmediately` forces the decode here (still a few ms at
    /// these sizes) instead of on the first draw, which is what made scrolling
    /// hitch when a new tile appeared.
    nonisolated private static func downsampledImage(atPath path: String, maxPixel: Int) -> UIImage? {
        let url = URL(fileURLWithPath: path) as CFURL
        guard let source = CGImageSourceCreateWithURL(url, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixel,
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }

    /// Cache HIT only — never a decode. A cold cover decodes in the `.task`
    /// below, off the main thread; the tile shows its placeholder for one
    /// frame instead. That is the difference between a usable launch and a
    /// frozen one: a cold grid used to decode every cover synchronously inside
    /// layout (12 tiles, measured 394ms -> 1,476ms before the first one even
    /// finished, with the whole commit landing 2.3s later).
    private var image: UIImage? {
        guard let url, url.isFileURL else { return nil }
        guard let resolved = Self.cachedFileImage(url,
                                                  maxPixel: CGFloat(ArtworkCache.pixels(for: size))) else {
            Self.holdLastShown.removeValue(forKey: url)
            return nil
        }
        return resolved
    }

    /// Decoded cover already in the cache (no file I/O beyond the existence
    /// check the resolver does), or nil when it still has to be produced.
    static func cachedFileImage(_ url: URL, maxPixel: CGFloat) -> UIImage? {
        let live = ArtworkStore.rebasedArtworkURL(url) ?? url
        let bucket = max(64, Int(maxPixel.rounded(.up)))
        guard let cached = fileCache[fileCacheKey(path: live.path, bucket: bucket)],
              FileManager.default.fileExists(atPath: live.path) else { return nil }
        return cached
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
            } else {
                // Remote misses load through the retry task below (shared,
                // de-duplicated cache). An AsyncImage here fetched every cover
                // a second time, per view.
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
                      ?? Self.cachedFileImage(oldURL, maxPixel: CGFloat(ArtworkCache.pixels(for: size)))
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
        // Keyed on the size bucket too: a tile that grows (grid 4 -> 2 columns,
        // rotation) re-decodes sharp instead of upscaling the small bitmap
        // (review PR #8).
        .task(id: "\(url?.absoluteString ?? "")|\(ArtworkCache.pixels(for: size))") {
            guard let url, url.isFileURL else { return }
            if let hit = image {
                loadedImage = hit
                return
            }
            // Decode off the main thread, then publish. No polling loop: a
            // cover that lands late (a growing scan writes it moments after
            // the row appears) re-runs this task because the view is rebuilt
            // when the library publishes, and the retry below covers the
            // window in between.
            let maxPixel = max(64, ArtworkCache.pixels(for: size))
            let live = ArtworkStore.rebasedArtworkURL(url) ?? url
            let decoded: UIImage? = await Task.detached(priority: .userInitiated) { () -> SendableImage in
                guard FileManager.default.fileExists(atPath: live.path) else { return SendableImage(nil) }
                return SendableImage(Self.downsampledImage(atPath: live.path, maxPixel: maxPixel))
            }.value.image
            guard !Task.isCancelled else { return }
            if let decoded {
                Self.fileCache[Self.fileCacheKey(path: live.path, bucket: maxPixel)] = decoded
                loadedImage = decoded
                return
            }
            // Not on disk yet: retry briefly, exactly as the old poll did.
            for _ in 0..<30 {
                try? await Task.sleep(nanoseconds: 200_000_000)
                if Task.isCancelled { return }
                if let img = Self.resolvedFileImage(url, maxPixel: CGFloat(maxPixel)) {
                    loadedImage = img
                    return
                }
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
            // Same resolver the views use (container-proofed + cached) —
            // a raw contentsOfFile here disagreed with every ArtworkView
            // on restored (dead-container) rows.
            image = ArtworkView.resolvedFileImage(url)
        } else {
            // Bar/palette art had the same one-shot disease as the grid:
            // a single failed fetch blanked the bar for the whole song.
            // Disk first: survives relaunch (shared with the lock-screen store).
            if let data = await NowPlayingArtworkStore.shared.cachedCoverData(for: url),
               let decoded = UIImage(data: data) {
                image = decoded
            }
            for attempt in 0..<3 where image == nil {
                if attempt > 0 {
                    try? await Task.sleep(nanoseconds: 400_000_000)
                }
                if let (data, _) = try? await URLSession.shared.data(from: url),
                   let decoded = UIImage(data: data) {
                    image = decoded
                    await NowPlayingArtworkStore.shared.storeCoverData(data, for: url)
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
        return bakedBar(src: src, key: (url?.absoluteString ?? "") + ".bar90")
    }

    /// Sync bake of an already-decoded image (the fullscreen/grid cache's
    /// copy) into the 90px bar treatment. Lets the bar reuse whatever the
    /// other pipelines decoded when its own load failed.
    static func bakedBar(src: UIImage, key: String) -> UIImage {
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
    @State private var confirmRegenerate = false
    @State private var databaseMessage: String?
    @State private var artworkAlbums: [ArtworkStore.AlbumArtworkOptions] = []
    @State private var showFileImporter = false
    @State private var showAlbumMergerSheet = false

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
                        .tint(ModSettings.themeRed)
                }

                spotifySection

                modSettingsSection

                libraryManagementSection

                moreSection

            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .usesToolbarBackgroundSetting()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            // White, always: never the tab tint (the leak
                            // that painted it red).
                            .foregroundStyle(.white)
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
            // Cancel must read as Cancel, not as an app-accent action: the
            // app-wide `.tint(ModSettings.themeRed)` is scoped onto the TabView
            // and reaches alert buttons, painting Cancel red (or blue when the
            // theme is blue). Apple's own alerts tint only the DESTRUCTIVE
            // button; the rest are neutral. `.tint(.primary)` here is scoped to
            // this alert only, so the destructive Regenerate stays red.
            .tint(.primary)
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
            .sheet(isPresented: $showAlbumMergerSheet) {
                AlbumMergerSheet(sourceAlbum: nil)
            }
            .task {
                // Don't snapshot the missing list mid-scan: every file reads
                // as missing until the scan lands. It recomputes below.
                if !library.isScanning {
                    missingTracks = DatabaseStore.missingTracks()
                }
                // Count rows only (the pushed Archive/Artwork managers
                // load their own full lists on open).
                archivedFiles = LibraryScanner.listArchivedFiles()
                artworkAlbums = ArtworkStore.artworkChoicesModel().filter { $0.hasChoices }
            }
            .onChange(of: library.isScanning) { _, scanning in
                if !scanning {
                    missingTracks = DatabaseStore.missingTracks()
                    archivedFiles = LibraryScanner.listArchivedFiles()
                    artworkAlbums = ArtworkStore.artworkChoicesModel().filter { $0.hasChoices }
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
                    // Switches stay system green — never the tab tint.
                    .tint(.green)
                settingDescription("Time synced lyrics show on lock screen with fullscreen animated album art")
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Hide iOS 27 toolbar background", isOn: $mod.hideToolbarBackground)
                    .tint(.green)
                settingDescription("Hides the rectangle background behind the toolbar across the app")
            }
            VStack(alignment: .leading, spacing: 3) {
                // The system color picker: a plain row with the standard color well.
                ColorPicker("Accent Color", selection: $mod.accentColor, supportsOpacity: false)
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Use animated album art as wallpaper", isOn: $mod.pinAnimatedArtwork)
                    .tint(.green)
                settingDescription("Whenever the app is open it displays the same animated album art regardless of what song is playing")
                if mod.pinAnimatedArtwork {
                    pinnedCoverRow
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Waveform playback bar in Now Playing", isOn: $mod.waveformScrubber)
                    .tint(.green)
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Skip downloads for older track [v#] versions", isOn: $mod.downloadLatestVersion)
                    .tint(.green)
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Disable colorful context menus", isOn: $mod.plainContextMenus)
                    .tint(.green)
                settingDescription("Context menus render monochrome white like Apple Music instead of the red/blue accent color.")
            }
            VStack(alignment: .leading, spacing: 3) {
                Picker("Library grid", selection: $mod.libraryGridColumns) {
                    Text("2 columns").tag(2)
                    Text("3 columns").tag(3)
                    Text("4 columns").tag(4)
                }
                .pickerStyle(.segmented)
                settingDescription("2 columns show album + artist names under each cover. 3 columns show shrunken names. 4 columns show mini names.")
            }
        } header: {
            Text("Mod settings")
        } footer: {
            Text("Lyrics display with no account.")
        }
    }

    // MARK: - Files, Imports & Folder Browser

    // MARK: - Files & Organization

    /// Red icon + white text, the Settings-wide row language. Only for
    /// rows that already had an icon — icon-less rows stay icon-less.
    private func settingsLabel(_ title: String, icon: String) -> some View {
        Label {
            Text(title).foregroundStyle(.white)
        } icon: {
            Image(systemName: icon).foregroundStyle(ModSettings.themeRed)
        }
    }

    /// Library Management: imports, files, merges, covers, trims, archive
    /// and missing songs — everything that touches what's in the library.
    private var libraryManagementSection: some View {
        Section {
            Button {
                showFileImporter = true
            } label: {
                HStack {
                    settingsLabel("Import audio, folders, or zip files", icon: "square.and.arrow.down.on.square")
                    Spacer()
                    // A popover, not a push — points up, not right.
                    Image(systemName: "chevron.up")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)
            NavigationLink {
                DirectoryListingView(directoryURL: DatabaseStore.folder, isRoot: true)
                    .navigationTitle("Music files")
                    .navigationBarTitleDisplayMode(.inline)
                    .usesToolbarBackgroundSetting()
            } label: {
                HStack {
                    settingsLabel("Manage Music files", icon: "folder")
                    Spacer()
                    Text("\(songCount) song\(songCount == 1 ? "" : "s")")
                        .foregroundStyle(.secondary)
                }
            }
            if !mergeSuggestionGroups.isEmpty {
                NavigationLink {
                    AlbumMergerView()
                        .navigationTitle("Merge Albums")
                        .navigationBarTitleDisplayMode(.inline)
                } label: {
                    HStack {
                        settingsLabel("Merge split albums…", icon: "arrow.triangle.merge")
                        Spacer()
                        Text("\(mergeSuggestionGroups.count) potential")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            NavigationLink {
                ArtworkManagerView()
            } label: {
                HStack {
                    settingsLabel("Album artwork", icon: "photo.on.rectangle.angled")
                    Spacer()
                    Text(artworkAlbums.isEmpty ? "" : "\(artworkAlbums.count)")
                        .foregroundStyle(.secondary)
                }
            }
            // No icon here on purpose — this row never had one.
            NavigationLink {
                TrimManagerView()
            } label: {
                HStack {
                    settingsLabel("Trim silence", icon: "scissors")
                }
            }
            NavigationLink {
                ArchiveView()
            } label: {
                HStack {
                    settingsLabel("Archived Songs", icon: "archivebox")
                    Spacer()
                    Text(archivedFiles.isEmpty ? "Empty" : "\(archivedFiles.count)")
                        .foregroundStyle(.secondary)
                }
            }
            Button {
                confirmRegenerate = true
            } label: {
                HStack {
                    settingsLabel("Manage missing songs", icon: "externaldrive")
                    Spacer()
                    if !library.isScanning, missingTracks.isEmpty {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    } else {
                        Text("\(missingTracks.count) missing")
                            .foregroundStyle(.orange)
                    }
                    // Buttons get no automatic chevron — add one so it
                    // reads as tappable like the rows around it. An action,
                    // not a push, so it points down.
                    Image(systemName: "chevron.down")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }
            }
            .buttonStyle(.plain)
            .disabled(library.isScanning)
            if library.isScanning {
                Text("Scanning files…")
                    .foregroundStyle(.secondary)
                // While the first scan is still running, every file looks
                // "missing" — say so instead of flashing the whole library
                // orange. The real missing list lands when the scan ends.
                Text("Reloading songs…")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(missingTracks) { song in
                    missingRow(song)
                }
                if missingTracks.count > 1 {
                    Button("Remove all \(missingTracks.count) missing songs", role: .destructive) {
                        deleteMissing(Set(missingTracks.map(\.id)))
                    }
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Auto Download Library", isOn: $mod.autoDownloadLibrary)
                    .tint(.green)
                settingDescription("Downloads every streamed song in your library and playlists to this device, and keeps downloading new ones as they appear. Uses cellular data when Wi-Fi isn't available.")
            }
            VStack(alignment: .leading, spacing: 3) {
                Picker("Songs to preload", selection: $mod.preloadWindow) {
                    Text("Off").tag(0)
                    Text("1").tag(1)
                    Text("3").tag(3)
                    Text("5").tag(5)
                    Text("10").tag(10)
                }
                .pickerStyle(.segmented)
                settingDescription("How many streamed songs before and after the current one are downloaded ahead of time, so skipping and reopening the app start instantly. They are kept for the session and cleaned up next launch.")
            }
            VStack(alignment: .leading, spacing: 3) {
                Toggle("Only preload on Wi-Fi", isOn: $mod.preloadWifiOnly)
                    .tint(.green)
                settingDescription("Waits for Wi-Fi instead of using cellular data or a hotspot to preload.")
            }
        } header: {
            Text("Library Management")
        } footer: {
            Text("Import single songs, folders, or leaked .zip archives · browse the folder hierarchy · merge splits · pick covers · trim dead air. Deleted songs wait in Archive; each file's parsed tags live in Library Database.json, inside this app's Files folder.")
        }
    }

    /// Every song in the library, for the Manage row's trailing status.
    private var songCount: Int {
        library.albums.reduce(0) { $0 + $1.tracks.count }
    }

    /// Fuzzy split-album groups for the Merge row's trailing status
    /// (same title-fold as the merger sheet's suggestions).
    private var mergeSuggestionGroups: [[LocalAlbum]] {
        Self.suggestionGroups(in: library.albums)
    }

    /// Fuzzy split-album detection, same idea as the download dedupe's
    /// version grouping: albums whose titles fold to the same key probably
    /// came from one era split across uploads. The merge itself is always
    /// user-confirmed, so near-misses are safe to suggest.
    static func suggestionGroups(in albums: [LocalAlbum]) -> [[LocalAlbum]] {
        var buckets: [String: [LocalAlbum]] = [:]
        for album in albums {
            buckets[foldAlbumTitle(album.title), default: []].append(album)
        }
        return buckets.values.filter { $0.count > 1 }
            .sorted { $0[0].title < $1[0].title }
    }

    /// Lowercase letters+digits only, with bracketed/parenthetical suffixes
    /// ([v2], (Disc 2), (Deluxe)…) stripped — the version noise that splits
    /// one album into several rows.
    static func foldAlbumTitle(_ title: String) -> String {
        var s = title.lowercased()
        // Strip bracketed runs first, then parenthesized ones.
        while let open = s.firstIndex(of: "["), let close = s[open...].firstIndex(of: "]") {
            s.removeSubrange(open...close)
        }
        while let open = s.firstIndex(of: "("), let close = s[open...].firstIndex(of: ")") {
            s.removeSubrange(open...close)
        }
        return s.filter { $0.isLetter || $0.isNumber }
    }

    // MARK: - Archive Manager (list lives in ArchiveView, pushed — the
    // main Settings screen only shows the count row).

    // MARK: - More (roadmap + suggestions)

    private var moreSection: some View {
        Section {
            NavigationLink {
                RoadmapView()
            } label: {
                settingsLabel("App roadmap", icon: "map")
            }
            // Placeholder address — swap for the real support inbox.
            if let url = URL(string: "mailto:developer@example.com?subject=Feedback") {
                Link(destination: url) {
                    HStack {
                        settingsLabel("Suggest a feature/change", icon: "envelope")
                        Spacer()
                        // A mail sheet, not a push — points up.
                        Image(systemName: "chevron.up")
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        } header: {
            Text("More")
        } footer: {
            Text("Found a bug? Want an era staged? Got an idea that would make this app insane? Send it in — every message gets read.")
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
                    .tint(.green)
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
                .tint(ModSettings.themeRed)
        }
    }
}

// MARK: - Archive manager (pushed, not inline)

/// Archived songs, out of the main Settings screen: restore or delete
/// individual files, or empty the whole archive. Reloads on open so it
/// always reflects what's on disk.
struct ArchiveView: View {
    @ObservedObject private var library = MediaLibrary.shared
    @State private var archivedFiles: [LibraryScanner.ArchivedAudioFile] = []
    @State private var confirmEmptyArchive = false

    var body: some View {
        Group {
            if archivedFiles.isEmpty {
                ContentUnavailableView("No archived songs", systemImage: "archivebox",
                    description: Text("Deleted songs land here until the archive is cleared."))
            } else {
                List {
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
                    Section {
                        Button("Empty Archive (\(archivedFiles.count) file\(archivedFiles.count == 1 ? "" : "s"))",
                               role: .destructive) {
                            confirmEmptyArchive = true
                        }
                    }
                }
            }
        }
        .navigationTitle("Archived Songs")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .task { archivedFiles = LibraryScanner.listArchivedFiles() }
        .alert("Are you sure?", isPresented: $confirmEmptyArchive) {
            Button("Delete Permanently", role: .destructive) {
                try? LibraryScanner.emptyArchive()
                archivedFiles = LibraryScanner.listArchivedFiles()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Permanently deletes all \(archivedFiles.count) archived audio file(s) from disk.")
        }
    }
}

// MARK: - Trim manager (pushed, not inline)

/// Dead-air trimmer, same per-file pattern as Archive: check a song for
/// silence at its head/tail, then one-tap trim. The original moves to
/// Archive first — a bad trim restores exactly like a deleted song.
struct TrimManagerView: View {
    @ObservedObject private var library = MediaLibrary.shared
    @State private var states: [String: TrimRowState] = [:]
    /// Frozen on open: the list never rebuilds while rows stream in, so
    /// opening never janks no matter how big the library is.
    @State private var snapshot: [MediaItem] = []
    @State private var query = ""
    @State private var scannedCount = 0
    @State private var scanTask: Task<Void, Never>?
    @State private var trimmingAll = false
    @State private var confirmTrimAll = false
    /// Trim-all scope: 0 = everything with silence, 1 = only gaps of 1s+.
    @State private var trimMinCut = 0.0

    /// Silence rows with a head or tail cut of at least a second.
    private var bigGapSongs: [MediaItem] {
        silenceSongs.filter {
            guard case .ready(let r) = states[$0.id] else { return false }
            return max(r.headCut, r.tailCut) >= 1.0
        }
    }
    /// Write-through result cache (file path → entry). Saved on disappear
    /// and whenever scanning settles, so closing the view never loses work.
    @State private var diskCache: [String: DatabaseStore.SilenceCacheEntry] = [:]

    enum TrimRowState: Equatable {
        case analyzing
        case ready(SilenceTrimmer.TrimResult)
        case trimming
        case trimmed
        case failed(String)
    }

    /// The frozen session list (see `snapshot`).
    private var songs: [MediaItem] { snapshot }

    private var filteredSongs: [MediaItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return songs }
        return songs.filter {
            $0.displayTitle.lowercased().contains(q) || $0.displayArtist.lowercased().contains(q)
        }
    }

    /// Songs proven to have dead air. Shown first, in their own section.
    private var silenceSongs: [MediaItem] {
        filteredSongs.filter {
            if case .ready(let r) = states[$0.id] { return r.cutsAnything }
            return false
        }
    }

    /// Everything already checked: clean, trimmed, or failed.
    private var cleanSongs: [MediaItem] {
        filteredSongs.filter { song in
            switch states[song.id] {
            case .ready(let r): return !r.cutsAnything
            case .trimmed, .failed: return true
            default: return false
            }
        }
    }

    private var scanning: Bool { scanTask != nil }

    var body: some View {
        Group {
            if songs.isEmpty {
                ContentUnavailableView("No songs to trim", systemImage: "scissors",
                    description: Text("Import audio first — trimming works on files in your library."))
            } else {
                List {
                    // Trim actions live ABOVE the results section, their own
                    // rows: red icon, white text, count included. Big-gaps
                    // first (the safe one-tap), then everything.
                    if !silenceSongs.isEmpty {
                        Section {
                            if !bigGapSongs.isEmpty && bigGapSongs.count < silenceSongs.count {
                                Button {
                                    trimMinCut = 1.0
                                    confirmTrimAll = true
                                } label: {
                                    Label {
                                        Text("Trim gaps over 1s (\(bigGapSongs.count))")
                                            .foregroundStyle(.white)
                                    } icon: {
                                        Image(systemName: "scissors").foregroundStyle(ModSettings.themeRed)
                                    }
                                }
                                .buttonStyle(.plain)
                                .disabled(trimmingAll)
                            }
                            Button {
                                trimMinCut = 0
                                confirmTrimAll = true
                            } label: {
                                Label {
                                    Text("Trim all (\(silenceSongs.count))")
                                        .foregroundStyle(.white)
                                } icon: {
                                    Image(systemName: "scissors").foregroundStyle(ModSettings.themeRed)
                                }
                            }
                            .buttonStyle(.plain)
                            .disabled(trimmingAll)
                        } footer: {
                            if trimmingAll {
                                Text("Trimming — originals move to Archive as each one finishes.")
                            }
                        }
                    } else if scanning {
                        Section {
                            Text("Listening for dead air… \(scannedCount)/\(songs.count)")
                                .foregroundStyle(.secondary)
                        }
                    }
                    if !silenceSongs.isEmpty {
                        Section {
                            ForEach(silenceSongs) { song in
                                trimRow(song)
                            }
                        } header: {
                            Text("Silence found · \(silenceSongs.count)")
                        }
                    }
                    if !cleanSongs.isEmpty {
                        Section {
                            ForEach(cleanSongs) { song in
                                trimRow(song)
                            }
                        } header: {
                            Text("Checked · \(cleanSongs.count)")
                        } footer: {
                            Text("Silence means quieter than −45dB; trims keep 0.05s of breathing room. Originals always move to Archive first.")
                        }
                    }
                }
            }
        }
        .navigationTitle("Trim silence")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .searchable(text: $query, prompt: "Search songs")
        .task { startScan() }
        .onDisappear { scanTask?.cancel(); scanTask = nil; DatabaseStore.saveSilenceCache(diskCache) }
        .alert(trimMinCut >= 1.0 ? "Trim \(bigGapSongs.count) songs?" : "Trim \(silenceSongs.count) songs?", isPresented: $confirmTrimAll) {
            Button("Trim", role: .destructive) { trimAll() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(trimMinCut >= 1.0
                 ? "Cuts every gap of a second or more above. Each original moves to Archive first, so anything can be restored."
                 : "Dead air gets cut off every song above. Each original moves to Archive first, so anything can be restored.")
        }
    }

    // MARK: - Scan on open

    /// Starts the moment the view opens. Songs with a still-valid cache
    /// entry (same file size + mtime) show instantly; only the rest get
    /// probed — six at a time, results streaming in as they land. Leaving
    /// cancels and saves, so reopening resumes instead of restarting.
    private func startScan() {
        scanTask?.cancel()
        // Freeze the list once — every filter/progress read below hits
        // this instead of rebuilding + resorting the library per row.
        snapshot = library.albums.flatMap(\.tracks)
            .filter(\.source.isLocalFile)
            .sorted { $0.displayTitle.lowercased() < $1.displayTitle.lowercased() }
        diskCache = DatabaseStore.loadSilenceCache()
        scannedCount = 0
        var queue: [MediaItem] = []
        for song in songs {
            if let url = song.localFileURL,
               let result = validatedCache(for: url) {
                states[song.id] = .ready(result)
                scannedCount += 1
            } else {
                states[song.id] = .analyzing
                queue.append(song)
            }
        }
        guard !queue.isEmpty else { return }
        scanTask = Task {
            await withTaskGroup(of: (String, SilenceTrimmer.TrimResult?).self) { group in
                // Prime 6 workers, then feed each finisher the next song.
                for _ in 0..<6 {
                    guard !Task.isCancelled, let next = queue.first else { break }
                    queue.removeFirst()
                    if let url = next.localFileURL {
                        group.addTask { (next.id, await SilenceTrimmer.analyze(url: url)) }
                    } else {
                        scannedCount += 1
                    }
                }
                for await (id, result) in group {
                    if Task.isCancelled { break }
                    scannedCount += 1
                    if let result {
                        states[id] = .ready(result)
                        if let song = songs.first(where: { $0.id == id }),
                           let url = song.localFileURL {
                            diskCache[url.path] = Self.cacheEntry(for: url, result: result)
                        }
                    } else {
                        states[id] = .failed("Couldn't read audio")
                    }
                    if let next = queue.first, !Task.isCancelled {
                        queue.removeFirst()
                        if let url = next.localFileURL {
                            group.addTask { (next.id, await SilenceTrimmer.analyze(url: url)) }
                        } else {
                            scannedCount += 1
                        }
                    }
                }
            }
            DatabaseStore.saveSilenceCache(diskCache)
            scanTask = nil
        }
    }

    /// A cache entry the file still matches (size + mtime), as a result.
    /// Replaced files fail validation and get rescanned — stale silence
    /// can never stick to new audio at the same path.
    private func validatedCache(for url: URL) -> SilenceTrimmer.TrimResult? {
        guard let entry = diskCache[url.path] else { return nil }
        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        let size = attrs?[.size] as? Int ?? -1
        let mtime = (attrs?[.modificationDate] as? Date)?.timeIntervalSince1970 ?? -1
        guard size == entry.fileSize && mtime == entry.modifiedAt else { return nil }
        return SilenceTrimmer.TrimResult(headCut: entry.headCut,
                                         tailCut: entry.tailCut,
                                         duration: entry.duration)
    }

    private static func cacheEntry(for url: URL,
                                   result: SilenceTrimmer.TrimResult) -> DatabaseStore.SilenceCacheEntry {
        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        return DatabaseStore.SilenceCacheEntry(
            headCut: result.headCut, tailCut: result.tailCut, duration: result.duration,
            fileSize: attrs?[.size] as? Int ?? -1,
            modifiedAt: (attrs?[.modificationDate] as? Date)?.timeIntervalSince1970 ?? -1)
    }

    private func trimRow(_ song: MediaItem) -> some View {
        let state = states[song.id] ?? .analyzing
        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(song.displayTitle)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(trimSubtitle(song, state: state))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 4)
            trimControl(song, state: state)
        }
    }

    /// Only the sides with real silence show: a tight start hides the
    /// start half, a tight end hides the end half. Under 0.1s never
    /// reaches here at all (clamped in the engine).
    private func trimSubtitle(_ song: MediaItem, state: TrimRowState) -> String {
        switch state {
        case .analyzing:
            return "Listening for dead air…"
        case .ready(let r):
            if r.isAllSilent { return "Entire file is silent — nothing to keep" }
            switch (r.headCut > 0, r.tailCut > 0) {
            case (true, true):
                return "\(fmt(r.headCut)) start · \(fmt(r.tailCut)) end"
            case (true, false):
                return "\(fmt(r.headCut)) start"
            case (false, true):
                return "\(fmt(r.tailCut)) end"
            case (false, false):
                return "Clean — starts and ends tight"
            }
        case .trimming:
            return "Cutting…"
        case .trimmed:
            return "Trimmed — original is in Archive"
        case .failed(let msg):
            return msg
        }
    }

    @ViewBuilder
    private func trimControl(_ song: MediaItem, state: TrimRowState) -> some View {
        switch state {
        case .analyzing, .trimming:
            // Apple has no spinner here: the control simply has no verdict
            // yet, and appears when there is one.
            Color.clear.frame(width: 34, height: 9)
        case .ready(let r):
            if r.isAllSilent {
                Image(systemName: "exclamationmark.circle")
                    .foregroundStyle(.secondary)
            } else if r.cutsAnything {
                Button("Trim") { cut(song, result: r, refreshAfter: true) }
                    .buttonStyle(.borderedProminent)
                    .tint(ModSettings.themeRed)
                    .controlSize(.small)
            } else {
                Image(systemName: "checkmark.circle")
                    .foregroundStyle(.secondary)
            }
        case .trimmed:
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
        case .failed:
            Button("Retry") { analyze(song) }
                .buttonStyle(.bordered)
                .tint(ModSettings.themeRed)
                .controlSize(.small)
        }
    }

    private func fmt(_ seconds: Double) -> String {
        String(format: "~%.1fs", seconds)
    }

    private func analyze(_ song: MediaItem) {
        guard let url = song.localFileURL else { return }
        states[song.id] = .analyzing
        Task {
            guard let result = await SilenceTrimmer.analyze(url: url) else {
                if !Task.isCancelled { states[song.id] = .failed("Couldn't read audio") }
                return
            }
            states[song.id] = .ready(result)
            diskCache[url.path] = Self.cacheEntry(for: url, result: result)
        }
    }

    /// Trim-all: cuts every song in scope (all silence, or only 1s+ gaps)
    /// one by one, archiving each original, then a single library refresh
    /// at the end instead of one per song.
    private func trimAll() {
        let minCut = trimMinCut
        let targets = silenceSongs.filter {
            guard case .ready(let r) = states[$0.id] else { return false }
            return minCut <= 0 || max(r.headCut, r.tailCut) >= minCut
        }
        guard !targets.isEmpty else { return }
        trimmingAll = true
        Task {
            for song in targets {
                if Task.isCancelled { break }
                guard let url = song.localFileURL,
                      case .ready(let result) = states[song.id],
                      result.cutsAnything else { continue }
                states[song.id] = .trimming
                do {
                    let trimmed = try await SilenceTrimmer.trim(
                        url: url, headCut: result.headCut, tailCut: result.tailCut)
                    try LibraryScanner.archiveFile(at: url)
                    try FileManager.default.moveItem(at: trimmed, to: url)
                    diskCache.removeValue(forKey: url.path)
                    states[song.id] = .trimmed
                } catch {
                    states[song.id] = .failed((error as? LocalizedError)?.errorDescription ?? "Trim failed")
                }
            }
            await library.refresh(forceScan: true)
            DatabaseStore.saveSilenceCache(diskCache)
            trimmingAll = false
        }
    }

    private func cut(_ song: MediaItem, result: SilenceTrimmer.TrimResult, refreshAfter: Bool) {
        guard let url = song.localFileURL else { return }
        states[song.id] = .trimming
        Task {
            do {
                let trimmed = try await SilenceTrimmer.trim(
                    url: url, headCut: result.headCut, tailCut: result.tailCut)
                // Original to Archive first — only then does the trimmed
                // file take its exact path (same filename = same rows).
                try LibraryScanner.archiveFile(at: url)
                try FileManager.default.moveItem(at: trimmed, to: url)
                if refreshAfter { await library.refresh(forceScan: true) }
                diskCache.removeValue(forKey: url.path)
                states[song.id] = .trimmed
            } catch {
                states[song.id] = .failed((error as? LocalizedError)?.errorDescription ?? "Trim failed")
            }
        }
    }
}

// MARK: - Artwork manager (pushed, not inline)

/// Album artwork choices, out of the main Settings screen. Reloads on
/// open, so covers changed or deleted elsewhere show current state — and
/// a cover file that's gone on disk reads as gone here (no art = the
/// album falls back to its next cover everywhere).
struct ArtworkManagerView: View {
    @State private var artworkAlbums: [ArtworkStore.AlbumArtworkOptions] = []
    /// Every expanded album stays expanded — several dropdowns open at
    /// once, each toggling independently.
    @State private var expandedArtworkAlbums: Set<String> = []

    var body: some View {
        Group {
            if artworkAlbums.isEmpty {
                ContentUnavailableView("No artwork choices", systemImage: "photo.on.rectangle.angled",
                    description: Text("Albums with more than one cover show up here."))
            } else {
                List {
                    ForEach(artworkAlbums) { album in
                        VStack(alignment: .leading, spacing: 0) {
                            Button {
                                withAnimation {
                                    if expandedArtworkAlbums.contains(album.key) {
                                        expandedArtworkAlbums.remove(album.key)
                                    } else {
                                        expandedArtworkAlbums.insert(album.key)
                                    }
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
                                        .rotationEffect(.degrees(expandedArtworkAlbums.contains(album.key) ? 180 : 0))
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            if expandedArtworkAlbums.contains(album.key) {
                                AlbumArtworkEditor(
                                    albumKey: album.key,
                                    album: album,
                                    onChanged: { reloadArtworkOptions() }
                                )
                                .padding(.top, 10)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Album artwork")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .task { reloadArtworkOptions() }
    }

    private func artworkSubtitle(_ album: ArtworkStore.AlbumArtworkOptions) -> String {
        let covers = album.discs.reduce(0) { $0 + $1.options.count }
        let live = album.discs.reduce(0) { $0 + $1.options.filter { $0.fileURL != nil }.count }
        let discLabel = album.discs.count == 1 ? "disc" : "discs"
        let gone = covers - live
        var s = "\(covers) cover\(covers == 1 ? "" : "s") across \(album.discs.count) \(discLabel)"
        if gone > 0 { s += " (\(gone) missing)" }
        return s
    }

    private func reloadArtworkOptions() {
        artworkAlbums = ArtworkStore.artworkChoicesModel().filter { $0.hasChoices }
    }
}

// MARK: - Roadmap

/// What's shipped and what's next. Update the NEXT list as plans change.
struct RoadmapView: View {
    // REMOTE ROADMAP (not wired up yet): publish a JSON file shaped like
    //   { "shipped": [{"title": "...", "detail": "..."}],
    //     "next": [{"title": "...", "detail": "..."}] }
    // point the URL below at its raw file, then swap the two lists above
    // for the fetched ones (keep these as the offline fallback).
    // private let roadmapURL = URL(string: "https://raw.githubusercontent.com/<owner>/<repo>/main/roadmap.json")
    //
    // private func fetchRemoteRoadmap() async rethrows ->
    //     (shipped: [(String, String)], next: [(String, String)])? {
    //     let (data, _) = try await URLSession.shared.data(from: roadmapURL!)
    //     let decoded = try JSONDecoder().decode(RemoteRoadmap.self, from: data)
    //     return (decoded.shipped.map { ($0.title, $0.detail) },
    //             decoded.next.map { ($0.title, $0.detail) })
    // }
    // private struct RemoteRoadmap: Decodable {
    //     struct Entry: Decodable { let title: String; let detail: String }
    //     let shipped: [Entry]; let next: [Entry]
    // }
    private let shipped: [(String, String)] = [
        ("One take per song", "Leak groups keep the newest take + keepers, never hundreds of dupes."),
        ("16*29 collab pool", "Uzi + Carti eras merge into one album; discs split by leak year."),
        ("Correct artists + years", "No more (prod. ...) artists; years come from leak dates, never 2026."),
        ("Instant launch", "Albums + the mini player show on open, no delay."),
        ("Missing-song fallback", "Deleted audio shows placeholder art + Now Playing, everywhere."),
        ("Archive + artwork managers", "Restore/delete and cover picks live in their own screens."),
        ("2 / 3 / 4 column grid", "Library grid density actually switches."),
    ]
    private let next: [(String, String)] = [
        ("Finish era staging", "Yandhi, Vultures, WLR, Pink Tape, Eternal Atake, Barter 16, LUV vs TW2."),
        ("More collab pools", "Any multi-tracker era merges the same way 16*29 does."),
        ("Lyrics", "Time-synced lyrics where the providers have them."),
        ("Smarter downloads", "Skip snippets, prefer keepers — automatically."),
    ]

    @State private var heroAppeared = false
    @State private var haloSpinning = false

    var body: some View {
        let total = shipped.count + next.count
        let fraction = total == 0 ? 0 : Double(shipped.count) / Double(total)
        List {
            // HERO: an experience, not a card — full-bleed black, aurora
            // bleeding to the screen edges, twinkling stars, a rotating
            // halo around the progress ring, and a light sweep. The section
            // has no chrome: no rounded rect, no border, no shadow.
            // System type only.
            Section {
                ZStack(alignment: .leading) {
                    Color.black
                    // Aurora blobs, drifting forever, bleeding off-screen.
                    Circle()
                        .fill(Color(red: 1.0, green: 0.23, blue: 0.55).opacity(0.55))
                        .frame(width: 260, height: 260)
                        .blur(radius: 60)
                        .offset(x: heroAppeared ? 170 : -110, y: heroAppeared ? -130 : 30)
                        .animation(.easeInOut(duration: 7).repeatForever(autoreverses: true),
                                   value: heroAppeared)
                    Circle()
                        .fill(Color(red: 0.45, green: 0.3, blue: 1.0).opacity(0.5))
                        .frame(width: 240, height: 240)
                        .blur(radius: 60)
                        .offset(x: heroAppeared ? -90 : 190, y: heroAppeared ? 120 : -90)
                        .animation(.easeInOut(duration: 9).repeatForever(autoreverses: true),
                                   value: heroAppeared)
                    Circle()
                        .fill(Color(red: 0.2, green: 0.7, blue: 1.0).opacity(0.3))
                        .frame(width: 180, height: 180)
                        .blur(radius: 55)
                        .offset(x: heroAppeared ? 230 : 60, y: heroAppeared ? 140 : 10)
                        .animation(.easeInOut(duration: 11).repeatForever(autoreverses: true),
                                   value: heroAppeared)
                    // Star dust, twinkling on staggered loops.
                    ForEach(0..<9, id: \.self) { i in
                        Circle()
                            .fill(Color.white)
                            .frame(width: starSize(i), height: starSize(i))
                            .position(x: starX(i), y: starY(i))
                            .opacity(heroAppeared ? starPeak(i) : 0.08)
                            .animation(.easeInOut(duration: starPeriod(i))
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.35),
                                value: heroAppeared)
                    }
                    // Top glow: light pooling down from the status area.
                    Rectangle()
                        .fill(LinearGradient(
                            colors: [Color.white.opacity(0.14), .clear],
                            startPoint: .top, endPoint: .center))
                    // Shimmer sweep.
                    LinearGradient(
                        colors: [.clear, Color.white.opacity(0.22), .clear],
                        startPoint: .leading, endPoint: .trailing)
                        .frame(width: 160)
                        .blur(radius: 6)
                        .offset(x: heroAppeared ? 430 : -220)
                        .animation(.linear(duration: 3.2).repeatForever(autoreverses: false).delay(0.6),
                                   value: heroAppeared)
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(alignment: .top) {
                            Text("THE ROADMAP")
                                .font(.caption)
                                .bold()
                                .tracking(3)
                                .foregroundStyle(.white.opacity(0.8))
                            Spacer()
                            ZStack {
                                // Rotating halo behind the ring.
                                Circle()
                                    .trim(from: 0, to: 0.22)
                                    .stroke(Color.white.opacity(0.7),
                                            style: StrokeStyle(lineWidth: 3, lineCap: .round))
                                    .rotationEffect(.degrees(haloSpinning ? 360 : 0))
                                    .animation(.linear(duration: 3).repeatForever(autoreverses: false),
                                               value: haloSpinning)
                                    .frame(width: 72, height: 72)
                                Circle()
                                    .stroke(Color.white.opacity(0.25), lineWidth: 7)
                                Circle()
                                    .trim(from: 0, to: max(ringFraction, 0.02))
                                    .stroke(Color.white, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                                    .rotationEffect(.degrees(-90))
                                Text("\(Int((fraction * 100).rounded()))%")
                                    .font(.caption)
                                    .bold()
                                    .foregroundStyle(.white)
                            }
                            .frame(width: 72, height: 72)
                            .shadow(color: .white.opacity(0.35), radius: 12)
                        }
                        Text("Where this app is going.")
                            .font(.system(size: 38, weight: .black))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.4), radius: 8, x: 0, y: 2)
                            .padding(.top, 6)
                        HStack(spacing: 8) {
                            Text("\(shipped.count) shipped")
                                .font(.caption)
                                .bold()
                                .foregroundStyle(.black)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(.white.opacity(0.92)))
                            Text("\(next.count) up next")
                                .font(.caption)
                                .bold()
                                .foregroundStyle(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(.white.opacity(0.18)))
                        }
                        .padding(.top, 6)
                    }
                    .padding(.horizontal, 28)
                    .padding(.top, 38)
                    .padding(.bottom, 32)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.black)
                .listRowSeparator(.hidden)
            }
            Section {
                ForEach(Array(shipped.enumerated()), id: \.element.0) { index, item in
                    timelineRow(item: item, index: index, isLast: index == shipped.count - 1, done: true)
                }
            } header: {
                Text("Shipped · \(shipped.count)")
            }
            Section {
                ForEach(Array(next.enumerated()), id: \.element.0) { index, item in
                    timelineRow(item: item, index: index + shipped.count,
                                isLast: index == next.count - 1, done: false)
                }
            } header: {
                Text("Next · \(next.count)")
            }
        }
        .navigationTitle("Roadmap")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .task {
            // Kick the aurora + halo + ring + stagger on open.
            try? await Task.sleep(nanoseconds: 100_000_000)
            heroAppeared = true
            haloSpinning = true
        }
    }

    // Star-dust placement: deterministic pseudo-randoms from the index so
    // the layout survives re-renders without storing positions.
    private func starX(_ i: Int) -> CGFloat { CGFloat((i * 137) % 340 + 10) }
    private func starY(_ i: Int) -> CGFloat { CGFloat((i * 89) % 260 + 16) }
    private func starSize(_ i: Int) -> CGFloat { CGFloat(2 + (i * 7) % 3) }
    private func starPeak(_ i: Int) -> Double { 0.35 + Double((i * 13) % 50) / 100 }
    private func starPeriod(_ i: Int) -> Double { 1.1 + Double((i * 29) % 14) / 10 }

    /// Ring fills from empty on open instead of popping in full.
    private var ringFraction: Double {
        heroAppeared
            ? (shipped.count + next.count == 0 ? 0
               : Double(shipped.count) / Double(shipped.count + next.count))
            : 0
    }

    /// One timeline stop: a dot on a vertical rail + the card text. Rows
    /// slide in staggered on open; shipped dots are filled, next hollow.
    private func timelineRow(item: (String, String), index: Int, isLast: Bool, done: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 0) {
                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundStyle(ModSettings.themeRed)
                    .padding(.top, 2)
                if !isLast {
                    Rectangle()
                        .fill(ModSettings.themeRed.opacity(0.4))
                        .frame(maxHeight: .infinity)
                        .frame(width: 2)
                        .padding(.vertical, 4)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(item.0)
                    .foregroundStyle(.white)
                    .fontWeight(done ? .regular : .semibold)
                Text(item.1)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, isLast ? 0 : 14)
        }
        .listRowSeparator(.hidden)
        .opacity(heroAppeared ? 1 : 0)
        .offset(y: heroAppeared ? 0 : 14)
        .animation(.spring(response: 0.45, dampingFraction: 0.8).delay(Double(index) * 0.06),
                   value: heroAppeared)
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
                                .strokeBorder(selected ? ModSettings.shared.accentColor : Color.clear, lineWidth: 3)
                                .frame(width: 100, height: 100)
                            if selected {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.system(size: 20))
                                    .foregroundStyle(ModSettings.shared.accentColor)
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
            .usesToolbarBackgroundSetting()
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
            // Overrides live in the database, not the files: regroup from
            // cache like the single-track save — no folder rescan.
            await MediaLibrary.shared.refreshAfterTagEdit()
            dismiss()
        }
    }
}

// MARK: - B2: Album Merger (pushed view + sheet wrapper)

/// The merger Form without any NavigationStack, so Settings can push it
/// (swipe-back) while the album screen keeps presenting it as a sheet.
struct AlbumMergerView: View {
    var sourceAlbum: LocalAlbum? = nil
    var showsCancelButton = false
    var dismissAfterMerge = false
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var library = MediaLibrary.shared

    @State private var selectedAlbumIDs: Set<String> = []
    @State private var targetTitle: String = ""
    @State private var targetArtist: String = ""
    /// One-tap suggested merge, set by the row button, confirmed by the
    /// alert below (same "Are you sure?" shape as the archive/artwork
    /// confirmations).
    @State private var suggestedMerge: [LocalAlbum]?
    /// Undo target, same confirm pattern. Reloaded on open + after every
    /// merge/unmerge so the list never lies.
    @State private var mergeRecords: [DatabaseStore.MergeRecord] = []
    @State private var unmergingRecord: DatabaseStore.MergeRecord?

    /// Fuzzy groups from the same title-fold the Settings row counts.
    private var suggestions: [[LocalAlbum]] {
        BackendSettingsView.suggestionGroups(in: library.albums)
    }

    var body: some View {
        Form {
                if !mergeRecords.isEmpty {
                    Section {
                        ForEach(mergeRecords) { record in
                            mergedRow(for: record)
                        }
                    } header: {
                        Text("Merged")
                    } footer: {
                        Text("Unmerge puts every song back under its original album. Songs you retagged after the merge keep the newer tags.")
                    }
                }
                if !suggestions.isEmpty {
                    Section {
                        ForEach(Array(suggestions.enumerated()), id: \.offset) { _, group in
                            suggestedRow(for: group)
                        }
                    } header: {
                        Text("Suggested")
                    } footer: {
                        Text("One tap merges the group under the first album's title and artist.")
                    }
                }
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
            .usesToolbarBackgroundSetting()
            .toolbar {
                if showsCancelButton {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Merge") {
                        let chosen = library.albums.filter { selectedAlbumIDs.contains($0.id) }
                        DatabaseStore.mergeAlbums(chosen, intoTitle: targetTitle, albumArtist: targetArtist)
                        mergeRecords = DatabaseStore.loadMergeRecords()
                        Task {
                            await library.refresh()
                            if dismissAfterMerge { dismiss() }
                        }
                    }
                    .fontWeight(.semibold)
                    .disabled(selectedAlbumIDs.count < 2 || targetTitle.trimmingCharacters(in: .whitespaces).isEmpty || library.isScanning)
                }
            }
            .onAppear {
                if let sourceAlbum {
                    selectedAlbumIDs.insert(sourceAlbum.id)
                    targetTitle = sourceAlbum.title
                    targetArtist = sourceAlbum.artistName
                }
                mergeRecords = DatabaseStore.loadMergeRecords()
            }
            .alert("Are you sure?", isPresented: Binding(
                get: { suggestedMerge != nil },
                set: { if !$0 { suggestedMerge = nil } }
            )) {
                Button("Merge", role: .destructive) {
                    guard let group = suggestedMerge else { return }
                    suggestedMerge = nil
                    DatabaseStore.mergeAlbums(group,
                                              intoTitle: group[0].title,
                                              albumArtist: group[0].artistName)
                    mergeRecords = DatabaseStore.loadMergeRecords()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(suggestedMergeMessage)
            }
            .alert("Unmerge?", isPresented: Binding(
                get: { unmergingRecord != nil },
                set: { if !$0 { unmergingRecord = nil } }
            )) {
                Button("Unmerge", role: .destructive) {
                    guard let record = unmergingRecord else { return }
                    unmergingRecord = nil
                    DatabaseStore.unmergeAlbums(recordID: record.id)
                    mergeRecords = DatabaseStore.loadMergeRecords()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text(unmergeMessage)
            }
        .preferredColorScheme(.dark)
    }

    /// One suggested fuzzy group row: titles + counts left, one-tap Merge
    /// right (the confirm alert does the rest). Split out so the Form body
    /// stays type-checkable.
    private func suggestedRow(for group: [LocalAlbum]) -> some View {
        let songTotal = group.reduce(0) { $0 + $1.tracks.count }
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(group.map(\.title).joined(separator: " + "))
                    .foregroundStyle(.white)
                    // Long split-album names wrap to 5 lines, … on the 5th.
                    .lineLimit(5)
                    .truncationMode(.tail)
                Text("\(group.count) albums · \(songTotal) songs")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Button("Merge") {
                suggestedMerge = group
            }
            .buttonStyle(.borderedProminent)
            .tint(ModSettings.themeRed)
            .controlSize(.small)
            // Refresh is still re-grouping after a merge — tapping again
            // in that window used to stack duplicate merges/records.
            .disabled(library.isScanning)
        }
    }

    /// One merged record row: what it became + where it came from, with a
    /// one-tap Unmerge on the right. Split out to keep the Form body cheap.
    private func mergedRow(for record: DatabaseStore.MergeRecord) -> some View {
        let origins = Set(record.members.map { $0.previousAlbumTitle ?? "Unknown album" })
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(record.targetTitle)
                    .foregroundStyle(.white)
                    .lineLimit(5)
                    .truncationMode(.tail)
                Text("\(origins.count) album\(origins.count == 1 ? "" : "s") · \(record.members.count) songs")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            Button("Unmerge") {
                unmergingRecord = record
            }
            .buttonStyle(.bordered)
            .tint(ModSettings.themeRed)
            .controlSize(.small)
        }
    }

    private var unmergeMessage: String {
        guard let record = unmergingRecord else { return "" }
        return "Put \(record.members.count) songs back under their original albums? Files stay where they are — only the album grouping changes."
    }

    private var suggestedMergeMessage: String {
        guard let group = suggestedMerge else { return "" }
        return "Merge \(group.count) albums into \"\(group[0].title)\" by \(group[0].artistName)? This rewrites their album tags."
    }
}

/// Sheet wrapper for the album screen's "Merge Into Another Album…" menu:
/// NavigationStack + Cancel around the shared merger view.
struct AlbumMergerSheet: View {
    let sourceAlbum: LocalAlbum?

    var body: some View {
        NavigationStack {
            AlbumMergerView(sourceAlbum: sourceAlbum,
                             showsCancelButton: true,
                             dismissAfterMerge: true)
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - B4: Folder Hierarchy Browser (pushed from Files & Organization)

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
        .usesToolbarBackgroundSetting()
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
            .usesToolbarBackgroundSetting()
            .toolbar {
                // White, always: plain toolbar text must never take the
                // tab tint (the leak that painted Edit/Done red/blue).
                ToolbarItem(placement: .cancellationAction) {
                    if isEditing {
                        Button("Save") {
                            saveEdits()
                            isEditing = false
                        }
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                    } else {
                        Button("Edit") { beginEditing() }
                            .foregroundStyle(.white)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(.white)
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
        // Capture the field values now — the write + regroup run off-main
        // so Save lands instantly instead of hitching on them.
        let title = editTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let artist = editArtist.trimmingCharacters(in: .whitespacesAndNewlines)
        let album = editAlbum.trimmingCharacters(in: .whitespacesAndNewlines)
        let genre = editGenre.trimmingCharacters(in: .whitespacesAndNewlines)
        let year = Int(editYear.trimmingCharacters(in: .whitespacesAndNewlines))
        let track = track
        Task.detached(priority: .userInitiated) {
            var ov = DatabaseStore.tagOverride(for: track) ?? DatabaseStore.TagOverride()
            ov.title = title
            ov.artistName = artist
            ov.albumTitle = album
            ov.genre = genre
            ov.year = year
            DatabaseStore.setTagOverride(ov, for: track)
            await MediaLibrary.shared.refreshAfterTagEdit()
        }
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
            }
        case .catalogTrack(let provider, _, let streamURL):
            out.formatName = "\(provider.uppercased()) Stream (\(streamURL.pathExtension.uppercased()))"
            out.filePath = streamURL.absoluteString
        case .moduleTrack(let moduleID, let trackID):
            out.formatName = "Module (\(moduleID))"
            out.filePath = trackID
        case .createTrack(let trackID):
            out.formatName = "Create upload"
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
    /// `mergedAlbumTitle`: pool this target's eras with every OTHER target
    /// sharing the title into ONE album ("16*29" = the Uzi × Carti collab
    /// pool, both trackers). Same song on both sides dedupes to ONE winner;
    /// each song lands on the disc matching its LEAK year (pre-2020 →
    /// Disc 1, 2020+ → Disc 2, never-leaked → Disc 1 vault). nil = normal
    /// (album = era name, disc 1).
    private struct DebugEraTarget {
        let artistKeyword: String
        let eraKeywords: [String]
        let label: String
        /// True = bypass the latest-version filter for this target (stage
        /// EVERY [v#] instead of only the newest + ⭐ takes).
        let allVersions: Bool
        let mergedAlbumTitle: String?
        init(artistKeyword: String, eraKeywords: [String], label: String, allVersions: Bool = false, mergedAlbumTitle: String? = nil) {
            self.artistKeyword = artistKeyword
            self.eraKeywords = eraKeywords
            self.label = label
            self.allVersions = allVersions
            self.mergedAlbumTitle = mergedAlbumTitle
        }
    }

    private static var debugEraTargets: [DebugEraTarget] = [
        // One collab pool, two trackers: Uzi's 16*29 era + Carti's 16*29
        // era merge into a single album; discs split by leak year.
        DebugEraTarget(artistKeyword: "lil uzi vert", eraKeywords: ["16*29", "16 29", "1629"], label: "16*29 (Uzi side)", mergedAlbumTitle: "16*29"),
        DebugEraTarget(artistKeyword: "playboi carti", eraKeywords: ["16*29", "16 29", "1629"], label: "16*29 (Carti side)", mergedAlbumTitle: "16*29"),
        DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["yandhi"], label: "Yandhi"),
        DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["vultures"], label: "Vultures"),
        DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["good ass job"], label: "Good Ass Job"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["whole lotta red v1"], label: "WLR v1"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["whole lotta red v2"], label: "WLR v2"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["die lit deluxe"], label: "Die Lit Deluxe"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["trackless"], label: "WLR released FLAC trackless"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["i am music v1"], label: "I Am Music v1", allVersions: true),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["i am music v2"], label: "I Am Music v2", allVersions: true),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["i am music v3"], label: "I Am Music v3", allVersions: true),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["narcissist"], label: "Narcissist v1"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["pink tape"], label: "Pink Tape sessions"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["eternal atake", "eternal awake"], label: "Eternal Atake sessions"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["barter 16"], label: "Barter 16 sessions"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["vs the world 2"], label: "LUV vs TW2 sessions"),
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
                // Merged albums (16*29): accumulate every contributing
                // era's takes across targets, then stage the pool once.
                var mergedPools: [String: [(artist: Artist, tracks: [V3Track], cover: URL?)]] = [:]
                var mergedOrder: [String] = []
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
                        if let merged = target.mergedAlbumTitle {
                            if mergedPools[merged] == nil { mergedOrder.append(merged) }
                            for group in groups {
                                let key = "\(artist.sheetId)#\(Self.fold(group.name))"
                                guard seen.insert(key).inserted else { continue }
                                mergedPools[merged, default: []].append((artist, group.tracks, group.cover))
                            }
                            break
                        }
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
                // Flush merged pools: one album per title.
                for title in mergedOrder {
                    if Task.isCancelled { break }
                    let pools = mergedPools[title] ?? []
                    guard !pools.isEmpty else { continue }
                    debugEraStatus = "\(title): resolving \(pools.count) eras…"
                    let result = await Self.downloadMergedAlbum(pools: pools,
                                                                albumTitle: title,
                                                                alreadyHave: seenIDs)
                    seenIDs.formUnion(result.ids)
                    stagedCount += result.downloaded
                    skippedCount += result.skipped
                    if result.downloaded > 0 {
                        var entry = "\(title) (\(result.downloaded) new"
                        let discs = result.discCounts.sorted(by: { $0.key < $1.key })
                            .map { "D\($0.key): \($0.value)" }.joined(separator: ", ")
                        if !discs.isEmpty { entry += " [\(discs)]" }
                        if result.skipped > 0 { entry += " [\(result.skipped) skipped]" }
                        entry += ")"
                        stagedEras.append(entry)
                    }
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
        // The artist tag is the ACT that owns the take (tracker owner,
        // or the "Artist" half of an "Artist - Title" row) — never the
        // producer parenthetical from credits. Year is the session/file
        // date (when it was made), so albums show 2018, not download day.
        // Title drops the artist prefix + [v#] + emoji (row UI keeps raw).
        let items: [MediaItem] = ordered.compactMap { (track, index) in
            guard let url = resolved[track.stableID] else { return nil }
            return MediaItem(
                id: "artistgrid.\(artist.sheetId).\(track.stableID)",
                title: ArtistCatalogView.cleanTrackTitle(track.name.title),
                artistName: ArtistCatalogView.trackArtistName(track, trackerArtist: artist.name),
                albumTitle: eraName,
                albumArtistName: artist.name,
                duration: ArtistCatalogView.seconds(track.trackLength),
                artworkURL: cover,
                source: .catalogTrack(provider: "artistgrid", trackID: track.stableID, streamURL: url),
                discNumber: 1,
                trackNumber: index + 1,
                year: ArtistCatalogView.trackYear(track))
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

    /// Pooled multi-tracker album ("16*29"): takes from every contributing
    /// era (Uzi's + Carti's) merge into ONE song pool — the same song on
    /// both sides dedupes to a single winner via the shared version
    /// filter — then each song lands on the disc matching its LEAK year
    /// (pre-2020 → Disc 1, 2020+ → Disc 2, never-leaked → Disc 1 vault).
    /// Album artist joins the contributing acts; track artists stay
    /// per-take (see trackArtistName). Ids carry the disc so re-runs are
    /// stable and discs never collide on disk.
    fileprivate static func downloadMergedAlbum(pools: [(artist: Artist, tracks: [V3Track], cover: URL?)], albumTitle: String, alreadyHave: Set<String>) async -> (downloaded: Int, skipped: Int, ids: [String], discCounts: [Int: Int]) {
        var ordered: [(artist: Artist, track: V3Track, poolIdx: Int)] = []
        for pool in pools {
            for track in pool.tracks where !ArtistCatalogView.isLowQuality(track.quality) && ArtistCatalogView.isRecording(track) {
                ordered.append((pool.artist, track, ordered.count))
            }
        }
        guard !ordered.isEmpty else { return (0, 0, [], [:]) }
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
        let owners: [String] = {
            var seen: [String] = []
            for pool in pools where !seen.contains(pool.artist.name) { seen.append(pool.artist.name) }
            return seen
        }()
        let albumArtist = owners.joined(separator: ", ")
        let cover = pools.compactMap(\.cover).first
        // Pool items (disc assigned after the merge) + per-take
        // surface dates for the disc split: leak_date first (file_date
        // is closer to a tracker-upload date), else the group's tracks
        // carry no date at all.
        var poolItems: [MediaItem] = []
        var leakByID: [String: Date] = [:]
        var fileByID: [String: Date] = [:]
        var originByID: [String: (sheet: String, stableID: String, poolIdx: Int)] = [:]
        for entry in ordered {
            guard resolved[entry.track.stableID] != nil else { continue }
            let item = MediaItem(
                id: "artistgrid.\(entry.artist.sheetId).\(entry.track.stableID)",
                title: ArtistCatalogView.cleanTrackTitle(entry.track.name.title),
                artistName: ArtistCatalogView.trackArtistName(entry.track, trackerArtist: entry.artist.name),
                albumTitle: albumTitle,
                albumArtistName: albumArtist,
                duration: ArtistCatalogView.seconds(entry.track.trackLength),
                artworkURL: cover,
                source: .catalogTrack(provider: "artistgrid", trackID: entry.track.stableID, streamURL: resolved[entry.track.stableID]!),
                year: ArtistCatalogView.trackYear(entry.track))
            poolItems.append(item)
            originByID[item.id] = (entry.artist.sheetId, entry.track.stableID, entry.poolIdx)
            if let leak = ArtistCatalogView.trackerDate(entry.track.leakDate) { leakByID[item.id] = leak }
            if let file = ArtistCatalogView.trackerDate(entry.track.fileDate) { fileByID[item.id] = file }
        }
        // One winner per song across BOTH trackers, each carrying its
        // song's earliest leak date (else earliest file/upload date).
        let winners = OfflineDownloadManager.winnersWithSongDates(poolItems, leakForID: leakByID, fileForID: fileByID)
        guard !winners.isEmpty else { return (0, 0, [], [:]) }
        let cutoff = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let ranked = winners.map { w -> (item: MediaItem, disc: Int, poolIdx: Int) in
            let disc = (w.songDate.map { $0 < cutoff } ?? true) ? 1 : 2
            let idx = originByID[w.item.id]?.poolIdx ?? 0
            return (w.item, disc, idx)
        }.sorted {
            if $0.disc != $1.disc { return $0.disc < $1.disc }
            return $0.poolIdx < $1.poolIdx
        }
        // Rebuild with disc ids + per-disc track numbers.
        var discTrackNo: [Int: Int] = [:]
        var final: [MediaItem] = []
        var batchResolved: [String: URL] = [:]
        var discCounts: [Int: Int] = [:]
        for r in ranked {
            discTrackNo[r.disc, default: 0] += 1
            let n = discTrackNo[r.disc]!
            let discPrefix = r.disc > 1 ? "d\(r.disc)." : ""
            guard let origin = originByID[r.item.id], let url = resolved[origin.stableID] else { continue }
            let item = MediaItem(
                id: "artistgrid.\(origin.sheet).\(discPrefix)\(origin.stableID)",
                title: r.item.title,
                artistName: r.item.artistName,
                albumTitle: albumTitle,
                albumArtistName: albumArtist,
                duration: r.item.duration,
                artworkURL: r.item.artworkURL,
                source: .catalogTrack(provider: "artistgrid", trackID: "\(discPrefix)\(origin.stableID)", streamURL: url),
                discNumber: r.disc,
                trackNumber: n,
                year: r.item.year)
            final.append(item)
            batchResolved[item.id] = url
            if case .catalogTrack(_, let trackID,_) = item.source { batchResolved[trackID] = url }
            discCounts[r.disc, default: 0] += 1
        }
        // Dupe guard: same shape as downloadEraGroup.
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
        guard !fresh.isEmpty else { return (0, skipped, ids, discCounts) }
        await OfflineDownloadManager.shared.downloadBatch(fresh, resolvedURLs: batchResolved, label: "\(albumArtist) — \(albumTitle)", refreshAfter: false, keepLatestOnly: false)
        return (fresh.count, skipped, ids, discCounts)
    }
}

// MARK: - Context-menu survival across the Now Playing transition

/// Heals the wedging that made context menus DEAD after opening Now Playing:
/// the regression the owner reports as "the context menu in album view is
/// not clickable again".
///
/// WHY THIS EXISTS (and why it came BACK): a menu dismissed, or open, at the
/// moment the popup transition starts gets its dismissal HIJACKED. The
/// proven failure mode, captured live before this was automated, was:
///
///     _UIContextMenuActionsOnlyViewController
///       frame=[-390,0,56x36]   <-- parked a full screen-width to the LEFT
///       [dismissing][coordinator] forever
///
/// That VC never finishes dismissing, so it is never deallocated and keeps a
/// dead interaction alive. `dismiss(animated:)` is a NO-OP on it, and
/// toggling `isEnabled` does not move its recognizers: they are private
/// continuous `_UIFlex`/selection pans, and once wedged in `.began`/`.changed`
/// they swallow every later menu touch until the app is restarted. The
/// user-visible symptom is exactly the report — items highlight grey and
/// never fire, or the menu refuses to appear, and the FIRST tap after
/// returning from Now Playing is always the one that dies.
///
/// THE FIX is therefore not "dismiss harder": find those wedged objects and
/// EUTHANIZE them (rip the view out, `removeGestureRecognizer` rather than
/// toggle) at every point where the leak can form — transition start,
/// transition settle, popup open, and 2s/6s after close. Everything is
/// scoped by class name to menu machinery and the popup bar's own long-press;
/// scroll views and every other recognizer are never touched, because a broad
/// sweep would break scrolling and is not needed.
///
/// Restored from 9cd57a5^ (where it shipped working) after commit 9cd57a5
/// dropped it while rewriting this file. Only the HEALING is restored: the
/// original's menu-health log, screenshot capture and Settings UI stayed out,
/// so this writes nothing to disk and draws nothing.
enum MenuHealth {
    /// Every window, not just the key window: a context menu frequently
    /// lives in its own window, so a keyWindow-only scan misses both the
    /// stuck VC and its wedged recognizers entirely.
    private static func allWindows() -> [UIWindow] {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
    }

    /// Is this context-menu VC actually visible on screen?
    ///
    /// The parked-bug signature is a VC that claims to be alive (view
    /// loaded, not hidden) while sitting entirely off-screen and tiny, so
    /// geometry — not presentation flags — is what distinguishes a healthy
    /// menu from a dead one.
    private static func contextGeometry(_ vc: UIViewController) -> (frame: CGRect, onScreen: Bool) {
        guard let v = vc.viewIfLoaded, let w = v.window else { return (.zero, false) }
        let screen = w.windowScene?.screen.bounds ?? UIScreen.main.bounds
        func toScreen(_ rectInWindow: CGRect) -> CGRect {
            CGRect(origin: CGPoint(x: w.frame.origin.x + rectInWindow.origin.x,
                                   y: w.frame.origin.y + rectInWindow.origin.y),
                   size: rectInWindow.size)
        }
        // Inner menu content first: the VC root is usually full-screen even
        // when the visible menu is a tiny parked box. Largest platter, not
        // a cell — cells are small even in a healthy menu.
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
    /// small even in a healthy menu. Class-name based so this file needs no
    /// private UIKit imports.
    private static func largestMenuContentFrame(in root: UIView,
                                                window: UIWindow) -> CGRect? {
        var best: CGRect?
        var bestArea: CGFloat = 0
        var visited = 0
        func walk(_ view: UIView) {
            guard visited < 4000 else { return }
            visited += 1
            let n = String(describing: type(of: view))
            let isPlatter = n.contains("ContextMenu") && !n.contains("Cell")
            if isPlatter, let superview = view.superview {
                let f = superview.convert(view.bounds, to: window)
                if f.width > 20, f.height > 20, f.width * f.height > bestArea {
                    bestArea = f.width * f.height
                    best = f
                }
            }
            for sub in view.subviews { walk(sub) }
        }
        walk(root)
        return best
    }

    /// Heal everything wedged. Idempotent and cheap when healthy: it walks
    /// the presented chains and gesture lists and changes nothing unless it
    /// finds one of the specific failure shapes above.
    ///
    /// - Parameters:
    ///   - force: dismiss ANY context-menu VC, on-screen included. Used at
    ///     transition start, where no menu may legitimately survive.
    ///   - aggressiveWindowPans: allow REMOVING window-level menu pans. Off
    ///     at menu-open time, where the opening menu's own pans are
    ///     installed and ripping them would break the menu being opened.
    /// - Returns: whether anything was actually healed.
    @discardableResult
    static func healIfStuck(force: Bool = false,
                            aggressiveWindowPans: Bool = true) -> Bool {
        let windows = allWindows()
        guard !windows.isEmpty else { return false }
        var healed = false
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
                        // A legit animated dismissal stays on-screen near its
                        // source rect; the wedge parks fully off-screen and
                        // tiny and never completes.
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
        // A stuck dimmed tint reads exactly like the report: menu items flat
        // gray as if disabled, no touch-selection highlight, yet taps
        // sometimes going through. UIKit dims the presenting window while a
        // sheet/menu is up; a leaked presentation leaves it dimmed forever.
        for w in windows where w.tintAdjustmentMode == .dimmed {
            // A live sheet or alert dims its window legitimately (review PR #8):
            // only a window with nothing presented is a leaked dim.
            if let presented = w.rootViewController?.presentedViewController, !presented.isBeingDismissed {
                continue
            }
            w.tintAdjustmentMode = .automatic
            healed = true
        }
        // Began/changed recognizers that never settle. The menu window is
        // NOT the key window, so every window is walked. Scoped to menu
        // machinery + the popup bar's own wedged long-press — never scrolls.
        var visited = 0
        func walk(_ view: UIView) {
            guard visited < 12000 else { return }
            visited += 1
            let vn = String(describing: type(of: view))
            for g in view.gestureRecognizers ?? [] {
                guard g.state == .began || g.state == .changed else { continue }
                // A finger still down means the user is mid-gesture (a long-press,
                // a drag through a menu, a selection), not a wedge (review PR #8).
                guard g.numberOfTouches == 0 else { continue }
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
            // Belt and suspenders: a dead coordinator can re-insert the view
            // (frames keep changing between samples). Hidden + zero alpha +
            // detached from the hierarchy = harmless either way.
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
