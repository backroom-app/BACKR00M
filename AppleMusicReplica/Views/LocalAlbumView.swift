import SwiftUI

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

@MainActor
final class LocalAlbumPageModel: ObservableObject {
    struct Snapshot {
        let currentAlbum: LocalAlbum
        let tracks: [MediaItem]
        let duplicateMap: [String: [MediaLibrary.DuplicateCopy]]
        let display: Album
        let moreBy: [AlbumDetailView.RelatedAlbum]
        let otherVersions: [AlbumDetailView.RelatedAlbum]
    }

    @Published private(set) var snapshot: Snapshot
    @Published private(set) var deletable: [MediaItem]?
    private(set) var tracksRevision = 0
    private var album: LocalAlbum
    private var facts: AppleSearchSuggestions.AlbumFacts?
    private var quality: AlbumQuality?
    private var complete = false
    private var loggedFirstBody = false

    init(album: LocalAlbum) {
        let started = CFAbsoluteTimeGetCurrent()
        self.album = album
        self.snapshot = Self.build(album: album, facts: nil, quality: nil, complete: false)
        TouchLog.log("album page model built \(Int((CFAbsoluteTimeGetCurrent() - started) * 1000))ms")
    }

    func refresh(album newAlbum: LocalAlbum? = nil) {
        if let newAlbum { album = newAlbum }
        apply(Self.build(album: album, facts: facts, quality: quality, complete: complete))
    }

    func completeAfterFirstFrame() {
        guard !complete else { return }
        #if DEBUG
        AlbumDrawClock.mark("arrived")
        #endif
        complete = true
        refresh()
        #if DEBUG
        AlbumDrawClock.mark("completed")
        #endif
    }

    func logFirstBody() {
        guard !loggedFirstBody else { return }
        loggedFirstBody = true
        TouchLog.log("album first body \(album.title)")
    }

    func setFacts(_ newFacts: AppleSearchSuggestions.AlbumFacts?) {
        facts = newFacts
        refresh()
    }

    func setQuality(_ newQuality: AlbumQuality?) {
        guard newQuality != quality else { return }
        quality = newQuality
        refresh()
    }

    func setDeletable(_ items: [MediaItem], revision: Int) {
        guard revision == tracksRevision else { return }
        deletable = items
    }

    nonisolated static func existingFiles(in tracks: [MediaItem]) -> [MediaItem] {
        tracks.filter {
            if case .localFile(let url) = $0.source,
               FileManager.default.fileExists(atPath: url.path) { return true }
            return false
        }
    }

    private func apply(_ next: Snapshot) {
        if next.tracks != snapshot.tracks {
            tracksRevision += 1
            deletable = nil
        }
        snapshot = next
    }

    private static func build(album: LocalAlbum,
                              facts: AppleSearchSuggestions.AlbumFacts?,
                              quality: AlbumQuality?,
                              complete: Bool) -> Snapshot {
        let library = MediaLibrary.shared
        let currentAlbum = library.albums.first(where: { $0.id == album.id }) ?? album
        let tracks = AlbumPresentation.canonicalOrder(currentAlbum.tracks)
        let duplicateMap = complete ? library.duplicateCopies(in: library.albums) : [:]
        let shownFacts = facts ?? AlbumFactsStore.facts(title: currentAlbum.title, artist: currentAlbum.artistName)
        var display = AlbumPresentation
            .makeAlbum(title: currentAlbum.title,
                       artists: currentAlbum.artistName,
                       artworkURL: currentAlbum.artworkURL,
                       tracks: tracks,
                       fallbackGenreYear: shownFacts?.headerLine)
            .markingDuplicates(Set(duplicateMap.keys))
        display.description = shownFacts?.notes
        display.quality = quality
        return Snapshot(currentAlbum: currentAlbum,
                        tracks: tracks,
                        duplicateMap: duplicateMap,
                        display: display,
                        moreBy: complete ? RelatedAlbums.sameArtist(as: album, in: library.albums) : [],
                        otherVersions: complete ? RelatedAlbums.sameTitle(as: album, in: library.albums) : [])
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
    @State private var closing = false
    /// Surfaced instead of the old silent `try?`: a saved stream album
    /// with dead links used to swallow the throw and leave Now Playing
    /// frozen on the previous song.
    @State private var playbackError: String?
    @State private var confirmDeleteAlbum = false
    @State private var removeSaved: LocalAlbum?
    /// Shown when Delete confirms but no file moved (stale rows, already
    /// archived, paths gone): previously this dismissed silently and read
    /// as "delete doesn't do shit" with no signal about which half failed.
    @State private var deleteNothingFound = false
    @Environment(\.dismiss) private var dismiss

    @ObservedObject private var library = MediaLibrary.shared
    @StateObject private var page: LocalAlbumPageModel

    init(album: LocalAlbum) {
        self.album = album
        _page = StateObject(wrappedValue: LocalAlbumPageModel(album: album))
    }

    private func resolvedDeletable() -> [MediaItem] {
        page.deletable ?? LocalAlbumPageModel.existingFiles(in: page.snapshot.tracks)
    }

    var body: some View {
        let _ = page.logFirstBody()
        let snapshot = page.snapshot
        let currentAlbum = snapshot.currentAlbum
        let tracks = snapshot.tracks
        let duplicateMap = snapshot.duplicateMap
        let display = snapshot.display
        let content = AlbumDetailView(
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
                guard !closing, let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
                pendingAdd = PendingPlaylistAdd(items: [track])
            },
            onEditSongTags: { song in
                guard !closing, let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
                editingTrack = track
            },
            onShowSongInfo: { song in
                guard !closing, let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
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
                if resolvedDeletable().isEmpty { removeSaved = currentAlbum } else { confirmDeleteAlbum = true }
            },
            // The second choice behind the checkmark: the same Archive move
            // as Delete Album, plus the download bookkeeping, with no second
            // confirmation (the prompt WAS the confirmation).
            onDeleteAlbumFromLibrary: { deleteFromLibrary(resolvedDeletable()) },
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
            moreByAlbums: snapshot.moreBy,
            otherVersions: snapshot.otherVersions,
            relatedDestination: { related in
                AnyView(LocalAlbumView(album: library.albums.first(where: { $0.id == related.id }) ?? album))
            }
        )
        let alerted = withAlerts(content, tracks: tracks, currentAlbum: currentAlbum)
        let live = withLifecycle(alerted)
        withPresentations(live, currentAlbum: currentAlbum)
    }

    @ViewBuilder
    private func withAlerts<V: View>(_ v: V, tracks: [MediaItem], currentAlbum: LocalAlbum) -> some View {
        v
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
                let archived = LibraryScanner.archiveAlbum(tracks: resolvedDeletable())
                EmptiedFolderPrompt.shared.offer(archived.emptiedFolders)
                if archived.moved.isEmpty {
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
            Text("Moves all \(page.deletable?.count ?? tracks.count) downloaded audio file(s) from “\(currentAlbum.title)” to Archive. They stay there until the archive is cleared.")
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
    }

    @ViewBuilder
    private func withLifecycle<V: View>(_ v: V) -> some View {
        v
        .onChange(of: library.albums) { page.refresh() }
        .onChange(of: library.isScanning) { page.refresh() }
        .onChange(of: album) { _, newAlbum in page.refresh(album: newAlbum) }
        .background(TransitionEndProbe { page.completeAfterFirstFrame() })
        .tracksPageClosing($closing)
        .onChange(of: closing) { _, isClosing in
            guard isClosing else { return }
            pendingAdd = nil
            showAlbumTagEditor = false
            showMergeAlbumSheet = false
            editingTrack = nil
            infoTrack = nil
            confirmDeleteAlbum = false
            removeSaved = nil
        }
        .task(id: album) {
            page.setQuality(await AlbumQualityScanner.scan(AlbumPresentation.canonicalOrder(album.tracks)))
        }
        .task(id: page.tracksRevision) {
            let revision = page.tracksRevision
            let current = page.snapshot.tracks
            let found = await Task.detached(priority: .utility) {
                LocalAlbumPageModel.existingFiles(in: current)
            }.value
            page.setDeletable(found, revision: revision)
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
            page.setFacts(fetched)
            AlbumFactsStore.save(fetched, title: album.title, artist: album.artistName)
            await AlbumFactsStore.applyArtwork(fetched, title: album.title, artist: album.artistName)
        }
    }

    @ViewBuilder
    private func withPresentations<V: View>(_ v: V, currentAlbum: LocalAlbum) -> some View {
        v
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
            TrackInfoPopoverView(track: track, in: AlbumPresentation.canonicalOrder(currentAlbum.tracks))
                .sheetHeights([.height(380), .large])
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
        let archived = LibraryScanner.archiveAlbum(tracks: deletable)
        EmptiedFolderPrompt.shared.offer(archived.emptiedFolders)
        let moved = archived.moved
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
              let archived = try? LibraryScanner.archiveFile(at: fileURL) else { return false }
        EmptiedFolderPrompt.shared.offer(archived.emptiedFolder)
        // Forced: a plain refresh republishes the stale snapshot and returns
        // without scanning, leaving the row's album visible (and streamable).
        Task { await MediaLibrary.shared.refresh(forceScan: true) }
        return true
    }

    private func start(_ tracks: [MediaItem], shuffled: Bool) {
        StartPlayback.album(tracks, shuffled: shuffled) { error in
            playbackError = playFailureMessage(error, tracks: tracks)
        }
    }

    /// Share card: "Title — Artist" plus the FULL numbered tracklist in the
    /// album's canonical play order — the owner wants the whole album text,
    /// not just the title line.
    private func shareText(for album: Album) -> String {
        ShareText.album(album.title, album.artists, trackTitles: album.songs.map(\.title))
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
