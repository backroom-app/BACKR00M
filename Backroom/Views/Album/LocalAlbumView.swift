import Combine
import PhotosUI
import SwiftUI

private enum RelatedAlbums {
    static func mini(_ album: LocalAlbum) -> AlbumDetailView.RelatedAlbum {
        AlbumDetailView.RelatedAlbum(id: album.id, title: album.title,
                                     artists: album.artistName,
                                     artworkURL: album.artworkURL)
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

    private struct Parts: Equatable {
        let currentAlbum: LocalAlbum
        let tracks: [MediaItem]
        let extraCount: Int
        let duplicateMap: [String: [MediaLibrary.DuplicateCopy]]
        let moreBy: [AlbumDetailView.RelatedAlbum]
        let otherVersions: [AlbumDetailView.RelatedAlbum]
    }

    @Published private(set) var snapshot: Snapshot
    @Published private(set) var deletable: AlbumRemoval?
    private(set) var tracksRevision = 0
    private(set) var album: LocalAlbum
    private var seenVersion: Int
    private var onlyTracks: Set<String>?
    private let deluxe: DeluxeExtras?
    private var parts: Parts
    private var facts: AppleSearchSuggestions.AlbumFacts?
    private var quality: AlbumQuality?
    private var loggedFirstBody = false
    private weak var activity: AlbumPageActivity?
    private var heldWhileClosed = false
    private var heldDeletable: (items: AlbumRemoval, revision: Int)?
    #if DEBUG
    let drawGeneration = AlbumDrawClock.generation
    #else
    let drawGeneration = 0
    #endif

    init(album: LocalAlbum, onlyTracks: Set<String>? = nil, deluxe: DeluxeExtras? = nil) {
        let started = CFAbsoluteTimeGetCurrent()
        let library = MediaLibrary.shared
        let state = LibraryState.shared
        let (found, parts) = Self.parts(album: album, only: onlyTracks, deluxe: deluxe, library: library, state: state)
        let quality = Self.timed("quality") { AlbumQualityScanner.cached(parts.tracks) }
        self.album = found
        self.seenVersion = state.version(of: found.id)
        self.onlyTracks = onlyTracks
        self.deluxe = deluxe
        self.parts = parts
        self.quality = quality
        self.snapshot = Self.compose(parts, facts: nil, quality: quality)
        Self.logBuild("init", since: started)
        state.watch(.album(found.id)) { [weak self] in
            guard let self else { return false }
            self.albumChanged()
            return true
        }
        state.watch(.albumIndexChanged) { [weak self] in
            guard let self else { return false }
            self.refresh()
            return true
        }
    }

    private func albumChanged() {
        let state = LibraryState.shared
        let id = state.resolve(album.id)
        let version = state.version(of: id)
        guard id != album.id || version != seenVersion else { return }
        refresh()
    }

    func follow(_ pageActivity: AlbumPageActivity?) {
        guard let pageActivity, pageActivity !== activity else { return }
        activity = pageActivity
        pageActivity.onResume = { [weak self] in self?.catchUp() }
    }

    private var isClosed: Bool { activity?.isShown == false }

    private func catchUp() {
        if let held = heldDeletable {
            heldDeletable = nil
            setDeletable(held.items, revision: held.revision)
        }
        guard heldWhileClosed else { return }
        heldWhileClosed = false
        let started = CFAbsoluteTimeGetCurrent()
        let next = rebuild()
        parts = next
        apply(Self.compose(next, facts: facts, quality: quality))
        Self.logBuild("caught up on reopen", since: started)
    }

    private func holdWhileClosed() -> Bool {
        guard isClosed else { return false }
        heldWhileClosed = true
        #if DEBUG
        TouchLog.log("album build held while closed \(album.title)")
        #endif
        return true
    }

    private func rebuild() -> Parts {
        let state = LibraryState.shared
        let (found, next) = Self.parts(album: album, only: onlyTracks, deluxe: deluxe, library: .shared, state: state)
        if found.id != album.id { facts = nil }
        album = found
        seenVersion = state.version(of: found.id)
        return next
    }

    func refresh(album newAlbum: LocalAlbum? = nil) {
        if let newAlbum { album = newAlbum }
        guard !holdWhileClosed() else { return }
        let started = CFAbsoluteTimeGetCurrent()
        let next = rebuild()
        guard next != parts else {
            #if DEBUG
            TouchLog.log("album build skipped unchanged \(Self.ms(since: started))")
            #endif
            return
        }
        parts = next
        apply(Self.compose(next, facts: facts, quality: quality))
        Self.logBuild("library changed", since: started)
    }

    func show(only tracks: Set<String>?) {
        guard tracks != onlyTracks else { return }
        onlyTracks = tracks
        refresh()
    }

    func logFirstBody() {
        guard !loggedFirstBody else { return }
        loggedFirstBody = true
        TouchLog.log("album first body \(album.title)")
    }

    func setFacts(_ newFacts: AppleSearchSuggestions.AlbumFacts?) {
        facts = newFacts
        guard !holdWhileClosed() else { return }
        let fresh = Self.compose(parts, facts: newFacts, quality: quality).display
        let shown = snapshot.display
        replaceDisplay(Album(title: shown.title, artists: shown.artists, metadata: shown.metadata,
                             songs: shown.songs, description: fresh.description,
                             artworkURL: shown.artworkURL, genreLine: fresh.genreLine, quality: quality))
    }

    func setQuality(_ newQuality: AlbumQuality?) {
        guard newQuality != quality else { return }
        quality = newQuality
        guard !holdWhileClosed() else { return }
        var display = snapshot.display
        display.quality = newQuality
        replaceDisplay(display)
    }

    func setDeletable(_ items: AlbumRemoval, revision: Int) {
        guard revision == tracksRevision else { return }
        guard !isClosed else {
            heldDeletable = (items, revision)
            return
        }
        deletable = items
    }

    private func replaceDisplay(_ display: Album) {
        snapshot = Snapshot(currentAlbum: snapshot.currentAlbum, tracks: snapshot.tracks,
                            duplicateMap: snapshot.duplicateMap, display: display,
                            moreBy: snapshot.moreBy, otherVersions: snapshot.otherVersions)
    }

    private func apply(_ next: Snapshot) {
        if next.tracks != snapshot.tracks {
            tracksRevision += 1
            deletable = nil
        }
        snapshot = next
    }

    private static func parts(album: LocalAlbum, only: Set<String>?, deluxe: DeluxeExtras?, library: MediaLibrary,
                              state: LibraryState) -> (LocalAlbum, Parts) {
        let found = timed("lookup") {
            state.album(album.id) ?? album
        }
        let currentAlbum = only.map { keep in found.replacing(tracks: found.tracks.filter { keep.contains($0.id) }) } ?? found
        var extras: [MediaItem] = []
        if let deluxe {
            let keep = Set(deluxe.ids)
            let shown = state.album(deluxe.album.id) ?? deluxe.album
            extras = AlbumPresentation.canonicalOrder(shown.tracks.filter { keep.contains($0.id) })
        }
        let ordered: [MediaItem] = timed("order") { AlbumPresentation.canonicalOrder(currentAlbum.tracks) }
        let tracks = ordered + extras
        let duplicateMap = timed("dups") { library.duplicateCopies(of: tracks) }
        let related = timed("rails") { state.relatedAlbums(of: found) }
        let moreBy = related.sameArtist.map(RelatedAlbums.mini)
        let otherVersions = related.sameTitle.map(RelatedAlbums.mini)
        return (found, Parts(currentAlbum: currentAlbum, tracks: tracks, extraCount: extras.count, duplicateMap: duplicateMap,
                             moreBy: moreBy, otherVersions: otherVersions))
    }

    private static func compose(_ parts: Parts,
                                facts: AppleSearchSuggestions.AlbumFacts?,
                                quality: AlbumQuality?) -> Snapshot {
        let currentAlbum = parts.currentAlbum
        let shownFacts = facts ?? timed("facts") {
            AlbumFactsStore.facts(title: currentAlbum.title, artist: currentAlbum.artistName)
        }
        var display = timed("compose") {
            AlbumPresentation
                .makeAlbum(title: currentAlbum.title,
                           artists: currentAlbum.artistName,
                           artworkURL: currentAlbum.artworkURL,
                           tracks: Array(parts.tracks.dropLast(parts.extraCount)),
                           deluxeExtras: Array(parts.tracks.suffix(parts.extraCount)),
                           fallbackGenreYear: shownFacts?.headerLine)
                .markingDuplicates(Set(parts.duplicateMap.keys))
        }
        display.description = shownFacts?.notes
        display.quality = quality
        return Snapshot(currentAlbum: currentAlbum,
                        tracks: parts.tracks,
                        duplicateMap: parts.duplicateMap,
                        display: display,
                        moreBy: parts.moreBy,
                        otherVersions: parts.otherVersions)
    }

    private static func ms(since started: CFAbsoluteTime) -> String {
        String(format: "%.2f", (CFAbsoluteTimeGetCurrent() - started) * 1000)
    }

    private static func timed<T>(_ step: String, _ work: () -> T) -> T {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        let result = work()
        TouchLog.log("album build \(step) \(ms(since: started))")
        return result
        #else
        return work()
        #endif
    }

    private static func logBuild(_ reason: String, since started: CFAbsoluteTime) {
        #if DEBUG
        TouchLog.log("album build total \(ms(since: started))")
        TouchLog.log("album model builds=\(AlbumDrawClock.countModelBuild()) \(reason)")
        #endif
    }
}

struct DeluxeExtras: Equatable {
    let album: LocalAlbum
    let ids: [String]
}

struct LocalAlbumView: View {
    let album: LocalAlbum
    var onlyTracks: Set<String>?
    var deluxe: DeluxeExtras?
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var editDraft: AlbumEditDraft?
    @State private var panelCollapsed = false
    @State private var returnsToEditSide = false
    @State private var editingCover = false
    @State private var pickingCover = false
    @State private var findingCovers = false
    @State private var coverItem: PhotosPickerItem?
    @State private var editingTrack: MediaItem?
    @State private var infoTrack: MediaItem?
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
    @AlbumPageDismiss private var dismiss
    @Environment(\.albumPageActivity) private var pageActivity

    @StateObject private var page: LocalAlbumPageModel

    init(album: LocalAlbum, onlyTracks: Set<String>? = nil, deluxe: DeluxeExtras? = nil) {
        self.album = album
        self.onlyTracks = onlyTracks
        self.deluxe = deluxe
        _page = StateObject(wrappedValue: LocalAlbumPageModel(album: album, onlyTracks: onlyTracks, deluxe: deluxe))
    }

    private func resolvedDeletable() -> AlbumRemoval {
        page.deletable ?? LibraryState.removal(of: page.snapshot.currentAlbum)
    }

    var body: some View {
        let _ = page.logFirstBody()
        #if DEBUG
        let _ = AlbumDrawClock.mark("local body start", generation: page.drawGeneration)
        #endif
        let snapshot = page.snapshot
        let currentAlbum = snapshot.currentAlbum
        let tracks = snapshot.tracks
        let duplicateMap = snapshot.duplicateMap
        let display = snapshot.display
        let content = AlbumDetailView(
            album: display,
            onPlay: { start(tracks, shuffled: false) },
            onShuffle: { start(tracks, shuffled: true) },
            onPlayAfter: { player.playAfter(SongVideoChoice.shared.queue(tracks).items) },
            onSelectSong: { index in playAt(tracks, index) },
            menuActions: [
                // MENU OVERHAUL: the reference app's album 3-dot menu shape — Play Next
                // queue insertion (after the playing track, falling back to
                // starting the album when nothing plays), then the playlist/
                // share strip. Play and Shuffle stay on the header buttons
                // (onPlay/onShuffle). No Play Last — the owner removed it.
                AlbumMenuAction(title: "Play Next",
                                icon: "text.line.first.and.arrowtriangle.forward") {
                    player.playNext(SongVideoChoice.shared.queue(tracks).items)
                },
                AlbumMenuAction(title: "Add to Playlist…",
                                icon: "text.badge.plus") {
                    AddToPlaylist.present(tracks)
                },
                AlbumMenuAction(title: "Edit",
                                icon: "pencil") {
                    openEditPanel(currentAlbum)
                },
                AlbumMenuAction(title: "Share Album",
                                icon: "square.and.arrow.up") {
                    // No vendor link exists for a local album — share a text
                    // card: title/artist plus the FULL tracklist in the
                    // album's canonical play order (owner request).
                    ShareKit.present([shareText(for: display)])
                }
            ],
            onAddSongToPlaylist: { song in
                guard let track = tracks.first(where: { $0.id == song.sourceID }) else { return }
                AddToPlaylist.present([track])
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
                icon: "trash",
                role: .destructive
            ) {
                // Saved-from-search albums have no files to archive.
                if !resolvedDeletable().archivesFiles { removeSaved = currentAlbum } else { confirmDeleteAlbum = true }
            },
            // The second choice behind the checkmark: the same Archive move
            // as Delete Album, plus the download bookkeeping, with no second
            // confirmation (the prompt WAS the confirmation).
            onDeleteAlbumFromLibrary: { deleteFromLibrary(resolvedDeletable()) },
            activeSourceID: player.currentTrack?.id,
            activeIsPlaying: player.isPlaying,
            // Library albums show the download circle (the reference app's third
            // button). Fully-local files no-op inside download() while
            // stream tracks in the album actually fetch.
            onDownloadAlbum: {
                let items = deluxe == nil ? LibraryState.shared.albumVersions(of: currentAlbum).flatMap(\.tracks) : tracks
                let title = currentAlbum.title
                Task { await AlbumDownloads.download(items, label: title) }
            },
            onCancelAlbumDownload: {
                AlbumDownloads.cancel(deluxe == nil ? LibraryState.shared.albumVersions(of: currentAlbum).flatMap(\.tracks) : tracks)
            },
            onShareAlbum: {
                ShareKit.present([shareText(for: display)])
            },
            editCart: AlbumEditCart(
                onEdit: { openEditPanel(currentAlbum) },
                onArtwork: { editingCover.toggle() },
                editingCover: editingCover,
                onChoosePhoto: { pickingCover = true },
                onPasteCover: { pasteCover(into: currentAlbum) },
                onOtherCovers: ModuleRegistry.shared.findsCovers ? { findingCovers = true } : nil,
                reordering: editDraft != nil,
                onSave: {
                    editDraft?.save()
                    endEditing()
                },
                onCancel: { endEditing() },
                startsOnEditSide: returnsToEditSide,
                onReorder: { editDraft?.setOrder($0) },
                moveTargets: editDraft == nil ? [] : AlbumEditDraft.moveTargets(excluding: currentAlbum.id),
                onMoveSong: { song, target in
                    if let id = song.sourceID { editDraft?.send(id, to: target) }
                }
            ),
            libraryPin: LibraryPin(kind: .album, key: currentAlbum.id),
            moreByTitle: "More by \(page.album.artistName)",
            moreByAlbums: snapshot.moreBy,
            otherVersions: snapshot.otherVersions,
            relatedDestination: { related in
                AnyView(LocalAlbumView(album: LibraryState.shared.album(related.id) ?? album))
            }
        )
        #if DEBUG
        let _ = AlbumDrawClock.mark("local body built", generation: page.drawGeneration)
        #endif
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
                guard LibraryState.shared.remove(currentAlbum, as: resolvedDeletable()) else {
                    deleteNothingFound = true
                    return
                }
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Moves all \(page.deletable?.files.count ?? tracks.count) downloaded audio file(s) from “\(currentAlbum.title)” to Archive. They stay there until the archive is cleared.")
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
                        await AlbumDownloads.download(tracks, label: currentAlbum.title)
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
        .onAppear { page.follow(pageActivity) }
        .onChange(of: album) { _, newAlbum in page.refresh(album: newAlbum) }
        .onChange(of: onlyTracks) { _, tracks in page.show(only: tracks) }
        .task(id: "\(page.album.id)#\(page.tracksRevision)") {
            page.setQuality(await AlbumQualityScanner.scan(page.snapshot.tracks, albumID: page.album.id))
        }
        .task(id: page.tracksRevision) {
            await LibraryState.shared.listenForSameRecordings(of: page.snapshot.tracks)
        }
        .task(id: page.tracksRevision) {
            let revision = page.tracksRevision
            let current = page.snapshot.currentAlbum
            let found = await Work.background(.utility) {
                LibraryState.removal(of: current)
            }
            page.setDeletable(found, revision: revision)
        }
        .task(id: album.id) {
            let t0 = CFAbsoluteTimeGetCurrent()
            guard let fetched = await AlbumFactsStore.fetch(for: album) else { return }
            amrTimingLog("album facts \"\(album.title)\": fetched in \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
            page.setFacts(fetched)
        }
    }

    @ViewBuilder
    private func withPresentations<V: View>(_ v: V, currentAlbum: LocalAlbum) -> some View {
        v
        .task(id: currentAlbum.id) {
            if AlbumEditOpen.take(currentAlbum.id) { openEditPanel(currentAlbum) }
        }
        .sheet(isPresented: editPanelShown) {
            if let editDraft {
                AlbumEditPanel(draft: editDraft, onReset: { endEditing() })
                    .panelSheetHeights()
            }
        }
        .overlay {
            AlbumEditDotLayer(shown: editDraft != nil && panelCollapsed) { panelCollapsed = false }
        }
        .photosPicker(isPresented: $pickingCover, selection: $coverItem, matching: .images)
        .sheet(isPresented: $findingCovers) {
            OtherCoversSheet(album: currentAlbum.title, artist: currentAlbum.artistName, year: currentAlbum.year) { choice in
                findingCovers = false
                saveCover(into: currentAlbum) { await OtherCovers.download(choice.url) }
            }
        }
        .onChange(of: coverItem) { _, item in
            guard let item else { return }
            coverItem = nil
            saveCover(into: currentAlbum) { try? await item.loadTransferable(type: Data.self) }
        }
        .popover(item: $editingTrack) { track in
            TagEditorPopoverView(mode: .track(track))
                .fittedSheetHeights()
        }
        .sheet(item: $infoTrack) { track in
            TrackInfoPopoverView(track: track, in: AlbumPresentation.canonicalOrder(currentAlbum.tracks))
                .fittedSheetHeights()
        }
    }

    private var editPanelShown: Binding<Bool> {
        Binding(
            get: { editDraft != nil && !panelCollapsed },
            set: { shown in
                if !shown && editDraft != nil { panelCollapsed = true }
            })
    }

    private func endEditing() {
        returnsToEditSide = true
        withAnimation(.smooth(duration: 0.35)) { editDraft = nil }
        panelCollapsed = false
    }

    private func openEditPanel(_ album: LocalAlbum) {
        editingCover = false
        if editDraft?.albumID != album.id {
            let draft = AlbumEditDraft(album: album)
            withAnimation(.smooth(duration: 0.35)) { editDraft = draft }
        }
        panelCollapsed = false
    }

    private func pasteCover(into album: LocalAlbum) {
        guard let cover = AlbumEdits.pastedCover() else { return }
        saveCover(into: album, cover)
    }

    private func saveCover(into album: LocalAlbum, _ makeData: @escaping @Sendable () async -> Data?) {
        Task {
            guard let file = await AlbumEdits.storeCover(albumTitle: album.title, disc: 1, makeData) else { return }
            AlbumEdits.applyCover(file, to: album)
            editingCover = false
        }
    }

    /// "Delete from Library" in the downloaded album's checkmark prompt. Same
    /// semantics as the menu's Delete Album (files move to Archive — this app
    /// never trashes), plus what a downloaded album needs: its remote->local
    /// pairings are dropped and the retired stream rows are DISCARDED instead
    /// of restored, so the album leaves the Library instead of falling back
    /// to streaming the moment its files go.
    private func deleteFromLibrary(_ deletable: AlbumRemoval) {
        let currentAlbum = page.album
        guard LibraryState.shared.remove(currentAlbum, as: deletable) else {
            deleteNothingFound = true
            return
        }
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
        let track = LibraryState.shared.songs[sourceID]
            ?? tracks?.first { $0.id == sourceID }
        guard let track, case .localFile = track.source else { return false }
        let archived = LibraryState.shared.archive([track])
        guard !archived.moved.isEmpty else { return false }
        EmptiedFolderPrompt.shared.offer(archived.emptiedFolders)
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

    private func playAt(_ given: [MediaItem], _ index: Int) {
        let plan = SongVideoChoice.shared.queue(given, tapped: index)
        let tracks = plan.items
        guard let start = plan.tapped, tracks.indices.contains(start) else { return }
        StartPlayback.song(tracks[start], in: tracks) { error in
            playbackError = playFailureMessage(error, tracks: tracks)
        }
    }

    /// Failure text that says what to do: stream rows without an offline
    /// copy need network or a download, not a retry.
    private func playFailureMessage(_ error: Error, tracks: [MediaItem]) -> String? {
        guard let reason = ErrorNotice.text(error) else { return nil }
        if OfflineCopyHint.shows(error, hasStreams: hasStreamTracks(tracks)) {
            return "\(reason)\n\nSome tracks here are saved streams with no offline copy — reconnect or download the album."
        }
        return reason
    }

    private func hasStreamTracks(_ tracks: [MediaItem]) -> Bool {
        tracks.contains { $0.source.isCatalogTrack || $0.source.isModuleTrack }
    }

}


/// Album download state icon for LIBRARY album cells (the Recently Added
/// grid + the Albums grid): a trailing ring while downloading, an orange mark
/// only when the last attempt failed. The reference app's own grid shows NOTHING for an
/// album that is already offline — the tile is the same tile whether its
/// songs stream or play from disk — so the red "downloaded" mark is gone.
/// Downloading itself lives in the cell's long-press menu. The success haptic
/// on completion lives in ContentView, gated on the Library tab being
/// frontmost with Now Playing closed.
struct AlbumDownloadIcon: View {
    static let side: CGFloat = Design.Control.small
    let tracks: [MediaItem]
    let label: String
    /// Surfaces the hidden failure reason: previously a tap retried
    /// immediately, destroying the only copy of the error string.
    @State private var showDownloadError = false

    var body: some View {
        Group {
            // Determinate progress ring (circle outline that fills) while
            // any track is mid-download — never an indeterminate spinner.
            if AlbumDownloads.phase(tracks) == .downloading {
                // Ring matches the 18pt download glyph it replaces (the
                // outer 32pt cell stays so the row never shifts mid-download).
                DownloadRing(progress: AlbumDownloads.fraction(tracks), diameter: 20)
                    .frame(width: Design.Control.small, height: Design.Control.small)
                .accessibilityLabel("Downloading for offline")
            } else if hasDownloadError {
                // Failed: orange mark keeps the reason one tap away (the
                // idle download action lives in the cell's long-press menu).
                Button {
                    showDownloadError = true
                } label: {
                    Image(icon: "arrow.down.circle")
                        .font(.system(size: Design.Album.downloadGlyphSize))
                        .foregroundStyle(.orange)
                        .frame(width: Design.Control.small, height: Design.Control.small)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Download failed — tap for details")
                .alert("Download failed", isPresented: $showDownloadError) {
                    Button("Retry") {
                        Task {
                            await AlbumDownloads.download(tracks, label: label)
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
        AlbumDownloads.failure(tracks) != nil
    }

    /// The first failure reason, so the alert names the cause.
    private var firstDownloadError: String? {
        AlbumDownloads.failure(tracks)
    }
}

struct AlbumVersionsPage: View {
    let album: LocalAlbum
    @State private var versions: [LocalAlbum]
    @State private var page: Int
    @State private var extrasArrived = 0
    @State private var neighborsReady = false
    @State private var fold: DeluxeFold.Plan

    init(album: LocalAlbum) {
        self.album = album
        let found = LibraryState.shared.albumVersions(of: album)
        _versions = State(initialValue: found)
        _page = State(initialValue: found.firstIndex { $0.id == album.id } ?? 0)
        _fold = State(initialValue: found.count == 2 ? AlbumVersions.fold(found[1], into: found[0]) : .swipe)
        if let regular = found.first {
            for version in found.dropFirst() {
                AlbumVersions.rememberKnownExtras(of: version, beside: regular)
            }
        }
    }

    var body: some View {
        if versions.count < 2 {
            LocalAlbumView(album: album)
        } else if case .oneAlbum(let extras) = fold {
            LocalAlbumView(album: versions[0], deluxe: DeluxeExtras(album: versions[1], ids: extras))
        } else {
            SwipePager(count: versions.count, page: $page, cards: true,
                       background: { AnyView(AlbumBackdrop(url: versions[$0].artworkURL)) },
                       onProgress: { if $0.neighbor != nil, !neighborsReady { neighborsReady = true } }) { index in
                if index == page || neighborsReady {
                    LocalAlbumView(album: versions[index], onlyTracks: onlyTracks(at: index, after: extrasArrived))
                } else {
                    Color.clear
                }
            }
            .background(TransitionEndProbe { neighborsReady = true })
            .task(id: versions.map(\.id)) {
                if versions.count == 2, fold == .waiting {
                    let found = await AlbumVersions.loadFold(versions[1], into: versions[0])
                    guard !Task.isCancelled else { return }
                    fold = found
                    if case .oneAlbum = found { return }
                }
                guard let regular = versions.first else { return }
                for version in versions.dropFirst() where !AlbumVersions.extrasSettled(of: version, beside: regular) {
                    guard await AlbumVersions.loadExtras(of: version, beside: regular) else { return }
                    extrasArrived += 1
                }
            }
        }
    }

    private func onlyTracks(at index: Int, after arrivals: Int) -> Set<String>? {
        guard index > 0, let regular = versions.first else { return nil }
        return AlbumVersions.shownExtras(of: versions[index], beside: regular)
    }
}
