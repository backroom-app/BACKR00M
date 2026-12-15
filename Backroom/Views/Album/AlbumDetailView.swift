import Accelerate
import AVFoundation
import Combine
import SwiftUI
import TipKit
import UIKit

// Rebuilt from the two Album View traces (~/Downloads/Untitled.zip, 1170x2532
// px @3x = 390x844 pt; pt = px / 3). Every text sits in a fixed glyph-box
// frame (alignment .top) and every vertical gap is the exact distance between
// adjacent trace boxes — same discipline as NowPlayingView. Text boxes reach
// the tallest letter (baseline-ish), not descenders, so paddings are stable
// regardless of the string displayed.
struct AlbumDetailView: View {
    let album: Album
    @StateObject private var rowAccessories = DownloadAccessoryIDs()
    #if DEBUG
    @State private var drawGeneration = AlbumDrawClock.generation
    #else
    private var drawGeneration: Int { 0 }
    #endif
    @State private var showQuality = false
    @State private var showArtists = false
    @State private var artistPage: String?
    /// Called by the Play/Shuffle pills and on row taps — bound to the
    /// backend player by the presenting screen. Row taps pass the tapped
    /// song's `backendIndex` (its position in the source track list).
    var onPlay: (() -> Void)? = nil
    var onShuffle: (() -> Void)? = nil
    /// "Play After": append this album to the END of the queue (the reference app's own
    /// Play After, as opposed to Play Next's insert-after-current).
    var onPlayAfter: (() -> Void)? = nil
    var onSelectSong: ((Int) -> Void)? = nil
    /// Header … menu entries. When empty no ellipsis shows at all (albums
    /// have no header menu yet); playlists pass Rename/Delete here.
    var menuActions: [AlbumMenuAction] = []
    var opensArtistPage: Bool = true
    var artistTarget: ((String) -> AlbumArtistTarget)? = nil
    /// When set, row 3-dot / long-press menus gain "Add to Playlist…"
    /// (albums bound to the live library).
    var onAddSongToPlaylist: ((Song) -> Void)? = nil
    var onMoveSongToPlaylist: ((Song) -> Void)? = nil
    /// When set, row 3-dot menus gain "Download Offline" (online albums/playlists).
    var onDownloadSong: ((Song) -> Void)? = nil
    /// When set, row 3-dot menus gain "Edit Tags…" (local albums).
    var onEditSongTags: ((Song) -> Void)? = nil
    /// When set, row 3-dot menus gain "Track Info & Specs…".
    var onShowSongInfo: ((Song) -> Void)? = nil
    var onReportSong: ((Song) -> Void)? = nil
    /// When set this view is a playlist: confirming a swipe-delete removes the
    /// song from the playlist via this callback instead of only hiding it.
    var onDeleteSong: ((Song) -> Void)? = nil
    /// When set, confirming a swipe-delete on an album moves the song's file
    /// into Documents/Archive (see LibraryScanner) instead of only hiding
    /// the row. Returns true when the file moved — the row then hides
    /// immediately while the library rescan lands; false keeps the row.
    var onArchiveSong: ((Song) -> Bool)? = nil
    /// When set, rows are drag-reorderable (playlists): the toolbar gains an
    /// Edit button, and after a move this receives the NEW full row order as
    /// source ids so the owner can persist it.
    var onReorderSongs: (([String]) -> Void)? = nil
    /// One same-song copy living in ANOTHER album (same normalized title +
    /// artist — see MediaLibrary's duplicate queries). Feeds the row menu's
    /// "Also in:" entries; `sourceID` is that copy's backend id.
    struct SongDuplicate: Identifiable {
        let sourceID: String
        let albumTitle: String
        var id: String { sourceID }
    }
    /// Optional trailing accessory beside the title/artist header (the
    /// library passes its download-state icon). A clear 44pt balancer on
    /// the leading side keeps the text optically centered, so the traced
    /// geometry reads unchanged when this is nil — which is every other
    /// caller.
    var headerTrailing: AnyView? = nil
    /// When set, rows whose song also exists in another album gain the
    /// duplicate menu entries: a disabled "Also in: …" line and one
    /// destructive "Move to Archive (from <album>)" per other copy. The
    /// closure maps a row's song to those copies (the album screen hands in
    /// one precomputed dictionary per render — see MediaLibrary.duplicates).
    var duplicateCopies: ((Song) -> [SongDuplicate])? = nil
    /// Archives the copy with the given backend id — a copy in ANOTHER album
    /// (the row's own album goes through `onArchiveSong`). True when the
    /// file moved; the library rescan then refreshes every screen.
    var onArchiveDuplicate: ((String) -> Bool)? = nil
    /// Album-level destructive action (move this album's local files to
    /// Archive), rendered after a divider at the BOTTOM of the header
    /// 3-dot menu. Nil (other callers) = no entry.
    var deleteAlbumAction: AlbumMenuAction? = nil
    /// The SECOND choice behind the downloaded album's checkmark: after the
    /// owner picks "Delete from Library" in that prompt, this takes the album
    /// out of the Library entirely (files archived, download pairings
    /// dropped, retired stream rows discarded). Nil (online album pages,
    /// playlists) = the prompt only offers removing the download.
    var onDeleteAlbumFromLibrary: (() -> Void)? = nil
    /// Backend id of the currently playing song (owners pass
    /// `player.currentTrack?.id`): its number column becomes the red/blue
    /// wavetable instead of the track number.
    var activeSourceID: String? = nil
    /// Whether playback is running (owners pass `player.isPlaying`): the
    /// wavetable animates while playing, freezes low while paused.
    var activeIsPlaying: Bool = true
    /// Album-level offline download (online albums): renders the download
    /// circle right of Play. Nil = no circle (local files are already local).
    var onDownloadAlbum: (() -> Void)? = nil
    var onCancelAlbumDownload: (() -> Void)? = nil
    /// Add-to-library circle (catalog pages show + instead). Nil = hidden.
    /// Download takes precedence when both are set.
    var onAddAlbumToLibrary: (() -> Void)? = nil
    /// Toolbar share button (the reference album header pairs share with the
    /// ... in one pill). Nil = no share button (playlists).
    var onShareAlbum: (() -> Void)? = nil
    var editCart: AlbumEditCart? = nil
    var libraryPin: LibraryPin? = nil
    /// "More by <artist>" rail title (nil = no rail). Owners pass the
    /// artist's other albums in `moreByAlbums`.
    var moreByTitle: String? = nil
    /// Other albums by the same artist (local library backs this).
    var moreByAlbums: [RelatedAlbum] = []
    /// Same-titled releases (deluxe/versions) for the Other Versions rail.
    var otherVersions: [RelatedAlbum] = []
    /// Builds the pushed album screen for a rail card. Nil = rails hidden
    /// (no navigation target, e.g. online pages).
    var relatedDestination: ((RelatedAlbum) -> AnyView)? = nil
    @Environment(\.editMode) private var editMode
    @Environment(\.pagerShowsPage) private var shownInPager
    @Environment(\.pagerDrawsBackground) private var pagerDrawsBackground
    @Environment(\.pagerGate) private var pagerGate
    @Environment(\.pagerArrows) private var pagerArrows
    @State private var wheelDocked = false
    @State private var dockLanded = false
    @State private var flightLive = false
    @State private var wheelFace = 0
    @State private var dockFace = 0
    @State private var flight: CGFloat = 0
    @State private var homeRow = DockHomeRow()
    @State private var dockFrames: [Int: CGRect] = [:]
    @State private var topBarBottom: CGFloat = 0
    // Deletable copy: swipe-to-delete removes rows from here (albums) or asks
    // the owner to (playlists). Resynced whenever the owner passes a new
    // `album` (see onChange below) so store-driven changes always land.
    @State private var songs: [Song]
    /// Screen-space top of each later disc's header (disc 2+), keyed by disc.
    /// The page background switches to that disc's cover from there down.
    @State private var discBackdropTops = DiscBackdropTops()
    @State private var songPendingDeletion: Song?
    @State private var arrived = false
    @State private var tallURL: URL?
    @State private var wikiNote: String?
    @ObservedObject private var modSettings = ModSettings.shared
    @State private var listReady = false
    @Environment(\.albumOpensWithZoom) private var opensWithZoom
    @Environment(\.albumBuiltBeforeOpen) private var builtBeforeOpen
    @State private var lightMatch = AlbumLightMatch()
    /// Download ring state. Nil = derive it from what is on disk; once the
    /// owner taps Download the sequence drives it to `.downloaded`.
    @State private var downloadPhase: AlbumDownloadPhase? = nil
    @State private var downloadTask: Task<Void, Never>? = nil
    /// The checkmark's confirmation (the reference app asks which of the two the owner
    /// means: drop the download, or the album too).
    @State private var confirmRemoveDownload = false
    #if DEBUG
    /// Snapshot flash: dims the art briefly when a debug shot fires, so
    /// the tap is visibly acknowledged. Debug-only state.
    @State private var snapFlash = false
    #endif
    /// Tap guard for the push-in zoom: row taps are dead until the open
    /// animation settles, so a tap meant for the grid can't mis-fire a
    /// song mid-flight. Re-arms on every appearance (fresh push = fresh
    /// task); dots/swipe stay live — only play is gated.
    /// ONE art size only: the trace's medium box (204,345 762x762 → 254pt,
    /// top at 115pt). The old small/maximized overscroll scaling is gone.

    /// Catalog-only blocks (traces 0175/0177-79): the popular-songs block
    /// and the video/playlist rails. Local owners pass nil (no catalog
    /// data) and get skeleton shells, so the layout stays verifiable
    /// before a data source exists; the shell swaps to real content the
    /// moment an array arrives.
    var popularSongs: [Song]? = nil
    var coverItems: [MediaItem]? = nil
    var marksFavorites: Bool = true

    init(album: Album,
         opensArtistPage: Bool = true,
         artistTarget: ((String) -> AlbumArtistTarget)? = nil,
         onPlay: (() -> Void)? = nil,
         onShuffle: (() -> Void)? = nil,
         onPlayAfter: (() -> Void)? = nil,
         onSelectSong: ((Int) -> Void)? = nil,
         menuActions: [AlbumMenuAction] = [],
         onAddSongToPlaylist: ((Song) -> Void)? = nil,
         onMoveSongToPlaylist: ((Song) -> Void)? = nil,
         onDownloadSong: ((Song) -> Void)? = nil,
         onEditSongTags: ((Song) -> Void)? = nil,
         onShowSongInfo: ((Song) -> Void)? = nil,
         onReportSong: ((Song) -> Void)? = nil,
         onDeleteSong: ((Song) -> Void)? = nil,
         onArchiveSong: ((Song) -> Bool)? = nil,
         onReorderSongs: (([String]) -> Void)? = nil,
         headerTrailing: AnyView? = nil,
        duplicateCopies: ((Song) -> [SongDuplicate])? = nil,
        onArchiveDuplicate: ((String) -> Bool)? = nil,
        deleteAlbumAction: AlbumMenuAction? = nil,
        onDeleteAlbumFromLibrary: (() -> Void)? = nil,
        activeSourceID: String? = nil,
        activeIsPlaying: Bool = true,         onDownloadAlbum: (() -> Void)? = nil,
         onCancelAlbumDownload: (() -> Void)? = nil,
         onAddAlbumToLibrary: (() -> Void)? = nil,
         onShareAlbum: (() -> Void)? = nil,
         editCart: AlbumEditCart? = nil,
         libraryPin: LibraryPin? = nil,
        moreByTitle: String? = nil,
        moreByAlbums: [RelatedAlbum] = [],
        otherVersions: [RelatedAlbum] = [],
        relatedDestination: ((RelatedAlbum) -> AnyView)? = nil,
        popularSongs: [Song]? = nil,
        coverItems: [MediaItem]? = nil,
        marksFavorites: Bool = true) {
        self.album = album
        self.opensArtistPage = opensArtistPage
        self.artistTarget = artistTarget
        self.onPlay = onPlay
        self.onShuffle = onShuffle
        self.onPlayAfter = onPlayAfter
        self.onSelectSong = onSelectSong
        self.menuActions = menuActions
        self.onAddSongToPlaylist = onAddSongToPlaylist
        self.onMoveSongToPlaylist = onMoveSongToPlaylist
        self.onDownloadSong = onDownloadSong
        self.onEditSongTags = onEditSongTags
        self.onShowSongInfo = onShowSongInfo
        self.onReportSong = onReportSong
        self.onDeleteSong = onDeleteSong
        self.onArchiveSong = onArchiveSong
        self.onReorderSongs = onReorderSongs
        self.headerTrailing = headerTrailing
        self.duplicateCopies = duplicateCopies
        self.onArchiveDuplicate = onArchiveDuplicate
        self.deleteAlbumAction = deleteAlbumAction
        self.onDeleteAlbumFromLibrary = onDeleteAlbumFromLibrary
        self.activeSourceID = activeSourceID
        self.activeIsPlaying = activeIsPlaying
        self.onDownloadAlbum = onDownloadAlbum
        self.onCancelAlbumDownload = onCancelAlbumDownload
        self.onAddAlbumToLibrary = onAddAlbumToLibrary
        self.onShareAlbum = onShareAlbum
        self.editCart = editCart
        self.libraryPin = libraryPin
        self.moreByTitle = moreByTitle
        self.moreByAlbums = moreByAlbums
        self.otherVersions = otherVersions
        self.relatedDestination = relatedDestination
        self.popularSongs = popularSongs
        self.coverItems = coverItems
        self.marksFavorites = marksFavorites
        _songs = State(initialValue: Song.rows(album.songs))
        _tallURL = State(initialValue: ModSettings.shared.animatedCovers && onDeleteSong == nil
            ? Covers.albumMotionNow(albumTitle: album.title, artist: album.artists, type: "tall") : nil)
    }

    /// Album vs playlist mode: playlists remove rows through the owner
    /// (persisted), albums only hide them from this screen.
    private var isPlaylist: Bool { onDeleteSong != nil }

    private var rowsSwipe: Bool { isPlaylist || onArchiveSong != nil }

    /// Header … button: nothing when the menu is empty (albums have no
    /// header menu yet), so there is never a dead ellipsis. A helper, not
    /// inline: this pushed the body past the solver limit (same lesson as
    /// the delete alert below).
    @ToolbarContentBuilder
    private var headerTrailingMenu: some ToolbarContent {
        // The reference album header pairs share with the ... in ONE pill
        // (traces 0231/0232). Both buttons ride one capsule of glass;
        // each keeps its own 44pt tap zone.
        if wheelDocked {
            dockedWheelItems
        }
        if onShareAlbum != nil || !menuActions.isEmpty
            || (wheelDocked && (deleteAlbumAction != nil || onDownloadAlbum != nil)) {
            ToolbarItemGroup(placement: .topBarTrailing) {
                if let share = onShareAlbum {
                    TopBarButton(systemName: "square.and.arrow.up", label: "Share", action: share)
                }
                if !menuActions.isEmpty || deleteAlbumAction != nil || onDownloadAlbum != nil {
                    TopBarMenu(systemName: "ellipsis", label: "More") {
                        LazyMenuItems { albumMenuContent }
                    }
                    .plainMenuTint()
                }
            }
        }
    }

    private var dockHasEdit: Bool { editCart.map { !$0.reordering } ?? false }

    private var dockHasThird: Bool { justAddedToLibrary || onDownloadAlbum != nil || onAddAlbumToLibrary != nil }

    private var dockOnEditSide: Bool { dockFace == 1 && dockHasEdit }

    private var dockingPlaySide: Bool { flightLive && !dockOnEditSide }

    private var dockingEditSide: Bool { flightLive && dockOnEditSide }

    private var dockHasRight: Bool { dockOnEditSide ? editCart?.onUpload == nil : hasThirdButton }

    private var flightSlots: [Int] {
        if dockOnEditSide { return dockHasRight ? [0, 1, 2] : [0, 1] }
        return [0] + (dockHasThird ? [2] : [])
    }

    @ToolbarContentBuilder
    private var dockedWheelItems: some ToolbarContent {
        if let editCart, dockOnEditSide {
            ToolbarItem(placement: .topBarTrailing) {
                if let upload = editCart.onUpload {
                    docked(0, TopBarButton(systemName: "plus", label: "Upload", action: upload))
                } else {
                    docked(0, TopBarButton(systemName: "photo", label: "Artwork", action: editCart.onArtwork))
                }
            }
            .sharedBackgroundVisibility(dockLanded ? .visible : .hidden)
            ToolbarSpacer(.fixed, placement: .topBarTrailing)
            ToolbarItem(placement: .topBarTrailing) {
                docked(1, TopBarButton(systemName: "pencil", label: "Edit", action: editCart.onEdit))
            }
            .sharedBackgroundVisibility(dockLanded ? .visible : .hidden)
            if editCart.onUpload == nil {
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
                ToolbarItem(placement: .topBarTrailing) {
                    docked(2, TopBarButton(systemName: "arrow.triangle.merge", label: "Merge", action: editCart.onMerge))
                }
                .sharedBackgroundVisibility(dockLanded ? .visible : .hidden)
            }
        }
        if !dockOnEditSide {
            ToolbarItem(placement: .topBarTrailing) {
                docked(0, TopBarButton(systemName: "shuffle", label: "Shuffle") { onShuffle?() })
            }
            .sharedBackgroundVisibility(dockLanded ? .visible : .hidden)
            if dockHasThird {
                ToolbarSpacer(.fixed, placement: .topBarTrailing)
                ToolbarItem(placement: .topBarTrailing) {
                    dockedThirdButton
                }
                .sharedBackgroundVisibility(dockLanded ? .visible : .hidden)
            }
        }
        ToolbarSpacer(.fixed, placement: .topBarTrailing)
    }

    private func docked<Content: View>(_ slot: Int, _ content: Content) -> some View {
        content
            .hiddenUntil(dockLanded)
            .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { dockFrames[slot] = $0 }
    }

    @ViewBuilder
    private var dockedThirdButton: some View {
        if justAddedToLibrary {
            docked(2, TopBarButton(systemName: "checkmark", label: "Added to Library") {})
        } else if onDownloadAlbum != nil {
            docked(2, DockedDownloadButton(songs: songs, phase: downloadPhase, onSettled: endAlbumDownload) { phase in
                switch AlbumDownloadSummary.tap(phase) {
                case .confirmRemove: confirmRemoveDownload = true
                case .start: beginAlbumDownload()
                case .cancel: cancelAlbumDownload()
                }
            })
            .removeDownloadsDialog(isPresented: Binding(get: { confirmRemoveDownload && wheelDocked },
                                                        set: { confirmRemoveDownload = $0 }),
                                   onlyRemoveDownload: removeAlbumDownloads,
                                   deleteFromLibrary: onDeleteAlbumFromLibrary)
        } else if onAddAlbumToLibrary != nil {
            docked(2, TopBarButton(systemName: "plus", label: "Add to Library", action: addAlbumToLibrary))
        }
    }

    private func addAlbumToLibrary() {
        withAnimation(.snappy) { justAddedToLibrary = true }
        onAddAlbumToLibrary?()
        Toast.show("Added \(name: album.title) to your Library", icon: "checkmark")
        Task {
            try? await Task.sleep(for: .seconds(1.2))
            withAnimation(.snappy) { justAddedToLibrary = false }
        }
    }

    private func homePoint(_ slot: Int, in row: CGRect) -> CGPoint {
        let y = row.midY + 9.17
        let shift: CGFloat = dockHasRight ? 0 : 118.33 - 87.17
        switch slot {
        case 0: return CGPoint(x: row.midX - 118.33 + shift, y: y)
        case 1: return CGPoint(x: row.midX + shift, y: y)
        default: return CGPoint(x: row.midX + 118.33, y: y)
        }
    }

    @ViewBuilder
    private func flyerGlyph(_ slot: Int) -> some View {
        if dockOnEditSide {
            switch slot {
            case 0: Image(icon: editCart?.onUpload == nil ? "photo" : "plus")
            case 1: Image(icon: "pencil")
            default: Image(icon: "arrow.triangle.merge")
            }
        } else {
            playFlyerGlyph(slot)
        }
    }

    @ViewBuilder
    private func playFlyerGlyph(_ slot: Int) -> some View {
        switch slot {
        case 0: Image(icon: "shuffle")
        case 1: Image(icon: "pencil")
        default:
            if justAddedToLibrary {
                Image(icon: "checkmark")
            } else if onDownloadAlbum != nil {
                DockedDownloadGlyph(songs: songs, phase: downloadPhase)
            } else {
                Image(icon: "plus")
            }
        }
    }

    @ViewBuilder
    private var flightLayer: some View {
        let slots = flightSlots
        if flightLive, !dockLanded, slots.allSatisfy({ dockFrames[$0] != nil }) {
            AlbumDockFlight(homeRow: homeRow, slots: slots, dockFrames: dockFrames, target: flight,
                            pillTitle: dockOnEditSide ? "Edit" : nil,
                            home: homePoint, onSettled: flightSettled) { flyerGlyph($0) }
        }
    }

    private func updateWheelDock(midY: CGFloat) {
        guard shownInPager, landed, topBarBottom > 0, editCart?.reordering != true else { return }
        if !wheelDocked, midY < topBarBottom {
            dockFace = wheelFace
            flightLive = true
            var swap = Transaction()
            swap.disablesAnimations = true
            withTransaction(swap) {
                dockLanded = false
                wheelDocked = true
            }
            flight = 1
        } else if wheelDocked, midY > topBarBottom + 12 {
            var swap = Transaction()
            swap.disablesAnimations = true
            withTransaction(swap) {
                dockLanded = false
                wheelDocked = false
            }
            flight = 0
        }
    }

    private func flightSettled(_ end: CGFloat) {
        if end == 1, wheelDocked {
            var swap = Transaction()
            swap.disablesAnimations = true
            withTransaction(swap) { dockLanded = true }
        }
        if end == 0, !wheelDocked { flightLive = false }
    }

    var body: some View {
        #if DEBUG
        let _ = AlbumDrawClock.mark("body", generation: drawGeneration)
        let _ = AlbumDrawClock.mark(landed ? "mode full" : "mode light list", generation: drawGeneration)
        let _ = AlbumDrawClock.watchCover(album.artworkURL, side: ArtworkView.albumHeaderSide, generation: drawGeneration)
        #endif
        return ZStack {
            if !pagerDrawsBackground {
                AlbumBackdrop(url: album.artworkURL)
                    .ignoresSafeArea()
                ForEach(discBackdrops, id: \.disc) { item in
                    DiscBackdropLayer(url: item.url, disc: item.disc, tops: discBackdropTops)
                }
            }
            if showsList {
                songList
            }
            if showsLightPage {
                lightPage
                    .allowsHitTesting(!landed)
            }
        }
        .coordinateSpace(.named(AlbumLightLayout.space))
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: {
            lightMatch.pageGlobalY = $0
        }
        .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: {
            topBarBottom = $0
        }
        .overlay { flightLayer }
        .onScrollGeometryChange(for: CGFloat.self) {
            $0.contentOffset.y + $0.contentInsets.top
        } action: { _, offset in
            if shownInPager { pagerGate?.open = offset <= 40 }
        }
        .albumDrawGeometryMark(generation: drawGeneration)
        .frame(maxWidth: .infinity)
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .onChange(of: album.songs) { _, newSongs in
            songs = Song.rows(newSongs)
        }
        .toolbar {
            if shownInPager {
                if onReorderSongs != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        EditButton()
                    }
                }
                headerTrailingMenu
            }
        }
        .confirmationDialog(
            deletePromptTitle,
            isPresented: Binding(
                get: { songPendingDeletion != nil },
                set: { if !$0 { songPendingDeletion = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button(role: .destructive) {
                confirmDelete()
            } label: {
                Text(deletePromptButton)
                    .foregroundStyle(.red)
            }
            Button("Cancel", role: .cancel) { songPendingDeletion = nil }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(TransitionEndProbe {
            #if DEBUG
            AlbumDrawClock.mark("arrived", generation: drawGeneration)
            AlbumDrawClock.measureLanding(generation: drawGeneration)
            #endif
            arrived = true
        })
    }

    /// Later discs whose cover differs from the album's: each paints its own
    /// blurred backdrop from its "Disc N" header down. Album view only.
    private var discBackdrops: [(disc: Int, url: URL)] {
        guard !isPlaylist else { return [] }
        return AlbumSection.groups(of: songs).dropFirst().compactMap { section in
            guard section.id.hasPrefix("disc-"), let disc = Int(section.id.dropFirst(5)),
                  let url = section.songs.first?.artworkURL, url != album.artworkURL
            else { return nil }
            return (disc, url)
        }
    }

    private var songList: some View {
        let sections = AlbumSection.groups(of: songs)
        return List {
            Section {
                header(light: !landed)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                        lightMatch.recordList(header: $0)
                    }
                    .onAppear { showListReady() }
            }
                .albumListRow()
                // Every section in this list spaces 0: the default inter-
                // section gap was pushing the first song row ~6.3pt below
                // the reference's divider-to-title-ink distance.
                // -1.67: the song block still measured 1.33-2.00 low against
                // a fresh reference capture (titles 619.33/669.67/732.33 against
                // 618.00/668.00/730.67), and the section's own spacing and the
                // header's negative pad both clamp before they reach it. This
                // is the header section's spacing, a different knob.
                .listSectionSpacing(-Design.Album.songDuplicateSpacing)

            // Catalog popular block (trace 0175: dots both sides, no
            // numbers): real rows when the owner passes them, and no
            // section at all when there are none. Album mode only —
            // playlists differ.
            if !isPlaylist, let popular = popularSongs, !popular.isEmpty {
                Section {
                    popularBlock
                }
                .albumListRow()
            }

            // Song sections per the reference app's rules (see AlbumSection.groups(of:)):
            // one headerless list when the files carry at most "Disc 1",
            // "Disc N" headers only for 2+ distinct real disc tags, and an
            // "Unsorted" section always LAST when unnumbered songs exist
            // (an all-unnumbered album stays one flat list). Rows render
            // from the `songs` state, so a confirmed delete re-sections the
            // remaining rows immediately.
            ForEach(sections) { section in
                songSection(section, isFirstSection: section.id == sections.first?.id, isLastSection: section.id == sections.last?.id)
            }

            // Catalog-style bottom rails (trace 0177-0179): Other Versions
            // then More By. Backed by the library for local albums;
            // hidden when the owner supplies no destination.
            if landed, relatedDestination != nil, !otherVersions.isEmpty {
                Section {
                    relatedRail(title: "Other Versions", albums: otherVersions)
                }
                .albumListRow()
            }
            if landed, let title = moreByTitle, relatedDestination != nil, !moreByAlbums.isEmpty {
                Section {
                    relatedRail(title: title, albums: moreByAlbums)
                }
                .albumListRow()
            }

            Section {
                SongFooter(text: album.footerText)
                .albumListRow()
            }
            .listSectionSpacing(0)
            if let wikiNote {
                Section {
                    AlbumDescription(text: wikiNote)
                        .padding(.horizontal, Design.Page.side)
                        .padding(.top, Design.Album.descriptionTop)
                }
                .albumListRow()
            }
            }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        // Fill the page even when the album has no cover. An art-less album
        // used to lay out narrower than a covered one: its header rule
        // measured 35.00-354.67 against the normal 20.00-369.67 and every
        // row sat 15pt right (004KT). Nothing in the ZStack demanded the
        // full width once the 420pt backdrop art was absent, so the list
        // settled at its content width and centred. The page must never
        // depend on whether a cover exists.
        .frame(maxWidth: .infinity)
        // Art top lands at trace y=115pt (345px). Overlay against the real
        // screenshot: with 24pt the art edge sat at 375px vs the reference's
        // 348px (9pt low, pushing the whole header down), so the gap is 15pt.
        // 8.33 now: the full-page overlay put the art's first lit row on
        // 121.67 against the reference's 115.00 — 6.67 (20 device px) low,
        // with the cover's left/right edges already exact at 68.00/321.67.
        // The title's top pad hands the 6.67 back so nothing below moves.
        .contentMargins(.top, Design.Album.albumScrollContentTop, for: .scrollContent)
        .task(id: "\(album.title)|\(album.artists)|\(modSettings.animatedCovers)|\(isPlaylist)") { await loadTallCover() }
        .task(id: "\(album.title)|\(album.artists)|\(isPlaylist)") {
            wikiNote = isPlaylist ? nil : await DescriptionLookup.album(title: album.title, artist: album.artists)
        }
        .scrollBounceBehavior(.always, axes: .vertical)
        .scrollEdgeEffectStyle(.soft, for: .top)
    }

    // MARK: - album 3-dot menu

    /// The reference app's album menu. The trick for the top row inside a REGULAR
    /// (system) context menu is `ControlGroup`: it lays its buttons out in a
    /// horizontal strip of icon-over-label buttons, which is exactly the
    /// Download / Favorite / Share row. Everything under the divider is a
    /// plain vertical list, and each `Divider()` is one of the reference's four
    /// rules (above Pin Album, above Play Next, above Suggest Less, above
    /// Delete from Library).
    @ViewBuilder
    private var albumMenuContent: some View {
        ControlGroup {
            if onDownloadAlbum != nil, AlbumDownloadSummary.shown(started: downloadPhase, downloadStatuses) == .idle {
                Button {
                    beginAlbumDownload()
                } label: {
                    Label("Download", menuIcon: DownloadMenuSymbol.name)
                }
            }
            let favoriteItems = songs.compactMap(\.sourceID).compactMap { FavoritesStore.shared.item(forSourceID: $0) }
            if !favoriteItems.isEmpty {
                let allFavorite = LibraryState.shared.shown(favoriteItems).allSatisfy(\.isFavorite)
                Button {
                    // One tap marks (or clears) the whole album — the reference
                    // album favorite is the album, not a single row.
                    let target = !allFavorite
                    for item in favoriteItems where LibraryState.shared.shown(item).isFavorite != target {
                        LibraryState.shared.apply(.favorite(item, target), reported: false)
                    }
                } label: {
                    Label(FavoriteSymbol.actionTitle(allFavorite), menuIcon: FavoriteSymbol.action(allFavorite))
                }
            }
            if let share = onShareAlbum {
                Button {
                    share()
                } label: {
                    Label("Share", menuIcon: "square.and.arrow.up")
                }
            }
        }

        Divider()

        if let libraryPin {
            PinMenuItem(pin: libraryPin, spot: .pin)
        }

        // Add to Playlist (and this app's own album actions) from the
        // owner's menu entries; Play Next and Share are placed below/top.
        ForEach(menuActions.filter {
            $0.title != "Play Next"
                && !(($0.title == "Share Album" || $0.title == "Share") && onShareAlbum != nil)
                && !($0.title == "Download Offline" && onDownloadAlbum != nil)
        }) { action in
            Button(role: action.role) {
                action.action()
            } label: {
                Label(action.title.replacingOccurrences(of: "…", with: ""),
                      menuIcon: action.icon)
            }
        }

        Divider()

        if let next = menuActions.first(where: { $0.title == "Play Next" }) {
            Button {
                next.action()
            } label: {
                Label("Play Next", menuIcon: "text.line.first.and.arrowtriangle.forward")
            }
        }
        if let playAfter = onPlayAfter {
            Button {
                playAfter()
            } label: {
                Label("Play After", menuIcon: "text.line.last.and.arrowtriangle.forward")
            }
        }

        Divider()

        // The reference app's feedback entry: there is no recommendation backend to feed,
        // so it only closes the menu.
        Button {} label: {
            Label("Suggest Less", menuIcon: "hand.thumbsdown")
        }

        if let del = deleteAlbumAction {
            Divider()
            Button(role: .destructive) {
                del.action()
            } label: {
                DeleteFromLibraryLabel()
            }
        }

        if let libraryPin {
            PinMenuItem(pin: libraryPin, spot: .unpin)
        }
    }

    // MARK: - album download state

    private var downloadStatuses: [TrackDownloadStatus] {
        AlbumRowDownload.statuses(songs)
    }

    /// "Remove Download" behind the checkmark: delete this album's offline
    /// copies and forget their index entries so every row streams again.
    /// Only files the downloader made are touched — `isDownloadedCopy`
    /// refuses anything the owner put in the library, so a fully-local album
    /// is never erased by this button.
    private func removeAlbumDownloads() {
        let ids = songs.compactMap(\.sourceID)
        Task { @MainActor in
            await AlbumDownloads.removeOwnCopies(ids: ids)
            withAnimation(.easeOut(duration: 0.2)) { downloadPhase = nil }
        }
    }

    /// Download, then the traced sequence: a spinning quarter ring while the
    /// app works out what it is fetching, the real arc plus the rounded
    /// square during the transfer (25% floor), a full ring, then the
    /// checkmark drawn on. The 1.5s estimating beat is the recording's own
    /// (ring at 00:01:23, the square joining at 00:01:53).
    private func beginAlbumDownload() {
        guard onDownloadAlbum != nil else { return }
        downloadTask?.cancel()
        withAnimation(.easeOut(duration: 0.15)) { downloadPhase = .estimating }
        TouchLog.log("album download tapped \(album.title) songs=\(songs.count)")
        onDownloadAlbum?()
        downloadTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            if Task.isCancelled || downloadPhase != .estimating { return }
            withAnimation(.easeOut(duration: 0.15)) { downloadPhase = .downloading }
        }
    }

    private func endAlbumDownload() {
        downloadTask?.cancel()
        withAnimation(.easeOut(duration: 0.15)) { downloadPhase = nil }
    }

    private func cancelAlbumDownload() {
        TouchLog.log("album download cancelled \(album.title)")
        onCancelAlbumDownload?()
        endAlbumDownload()
    }

    private var deletePromptTitle: String {
        let name = songPendingDeletion?.title ?? ""
        return isPlaylist ? "Remove \"\(name)\" from this playlist?" : "Move \"\(name)\" to Archive?"
    }

    private var deletePromptButton: String {
        isPlaylist ? "Remove" : "Move to Archive"
    }

    private func confirmDelete() {
        guard let pending = songPendingDeletion else { return }
        if isPlaylist {
            onDeleteSong?(pending)
        } else {
            archiveRow(pending)
        }
        songPendingDeletion = nil
    }

    /// Archives the row's OWN copy — shared by the swipe-confirm dialog and
    /// the row menu's "Move to Archive (from this album)". The owner moves
    /// the file into Documents/Archive (see LibraryScanner.archiveFile);
    /// on success the row hides immediately while the library rescan lands,
    /// on failure the row stays (silent-safe, e.g. non-file tracks).
    private func archiveRow(_ song: Song) {
        if onArchiveSong?(song) == true,
           let index = songs.firstIndex(where: { $0.id == song.id }) {
            songs.remove(at: index)
        }
    }

    /// Small yellow warning at the row's trailing edge on rows whose song also
    /// exists in another album (see MediaLibrary's duplicate queries). It is
    /// a leading sibling of the 44pt dots zone in `row`'s trailing stack, so
    /// it never shifts the Menu — the dots keep their traced frame (glyph
    /// TAPPING the badge opens the per-copy archive choices directly — one
    /// destructive entry per other album, so the owner picks WHICH album's
    /// copy moves to Archive without going through the dots menu. Geometry
    /// unchanged: the glyph is the Menu's label, so non-duplicate rows still
    /// emit nothing and the dots keep their traced position.
    @ViewBuilder
    private func duplicateBadge(for song: Song, live: Bool = true) -> some View {
        if song.isDuplicate {
            rowMenuHost(live: live) {
                if onArchiveSong != nil {
                    Button(role: .destructive) {
                        archiveRow(song)
                    } label: {
                        Label("Move to Archive from '\(album.title)'",
                              icon: "archivebox")
                            .foregroundStyle(.red)
                    }
                }
                ForEach(duplicateCopies?(song) ?? []) { duplicate in
                    Button(role: .destructive) {
                        onArchiveDuplicate?(duplicate.sourceID)
                    } label: {
                        Label("Move to Archive from '\(duplicate.albumTitle)'",
                              icon: "archivebox")
                            .foregroundStyle(.red)
                    }
                }
            } label: {
                Image(icon: "exclamationmark.triangle.fill")
                    // badge box 330,1206 30x28 -> 10x9.33pt at 12pt (symbolic)
                    .font(.system(size: Design.TextSize.caption))
                    .foregroundStyle(.yellow)
                    // Same 44pt tap zone as the row's dots, which is what the
                    // 12pt glyph alone was never giving: trailing alignment
                    // keeps the triangle's ink exactly where it was (the box
                    // grows leftwards, away from the dots).
                    .frame(width: Design.Control.tap, height: Design.Control.tap, alignment: .trailing)
                    .contentShape(Rectangle())
                    .accessibilityLabel("\(song.title) is also in another album — choose which copy to archive")
            }
        }
    }

    // MARK: - header (identical in both traces)

    private func loadTallCover() async {
        guard modSettings.animatedCovers, !isPlaylist else {
            if tallURL != nil { withAnimation(.smooth(duration: 0.45)) { tallURL = nil } }
            return
        }
        let found = await Covers.albumMotion(albumTitle: album.title, artist: album.artists, type: "tall")
        guard !Task.isCancelled, found != tallURL else { return }
        withAnimation(.smooth(duration: 0.45)) { tallURL = found }
    }

    private var headerLayout: AlbumHeaderLayout {
        .choose(hasTallCover: tallURL != nil, animatedCoversOn: modSettings.animatedCovers, isPlaylist: isPlaylist)
    }

    private func titleBlock(light: Bool) -> some View {
        Group {
            if let trailing = headerTrailing {
                HStack(spacing: 0) {
                    Color.clear.frame(width: Design.Control.tap)
                    VStack(spacing: 0) {
                        titleText
                        artistsText(light: light)
                        subtitleLine(light: light)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    trailing.frame(width: Design.Control.tap)
                }
            } else {
                VStack(spacing: 0) {
                    titleText
                    artistsText(light: light)
                    subtitleLine(light: light)
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func tallHeader(url: URL) -> some View {
        let width = UIScreen.main.bounds.width
        let height = AlbumHeaderLayout.coverHeight(width: width, titleBlockHeight: Design.Album.tallTitleBlock)
        let total = height + topBarBottom
        let fade = AlbumHeaderLayout.fadeStart(coverHeight: total) / total
        return ZStack(alignment: .bottom) {
            FrameVideoView(url: url, paused: !shownInPager)
                .id(url)
                .frame(width: width, height: total)
                .clipped()
                .overlay {
                    LinearGradient(colors: [.clear, .black.opacity(Design.Album.tallScrimOpacity)],
                                   startPoint: .center, endPoint: .bottom)
                }
                .mask {
                    LinearGradient(stops: [.init(color: .black, location: fade), .init(color: .clear, location: 1)],
                                   startPoint: .top, endPoint: .bottom)
                }
                .allowsHitTesting(false)
            VStack(spacing: 0) {
                titleBlock(light: false)
                pillsRow
            }
            .padding(.bottom, Design.Album.tallTitleBottom)
        }
        .frame(width: width, height: total)
        .padding(.top, -(topBarBottom + Design.Album.albumScrollContentTop))
        .transition(.opacity)
    }

    private func header(light: Bool) -> some View {
        VStack(spacing: 0) {
            if !light, headerLayout == .fullBleed, let tallURL {
                tallHeader(url: tallURL)
                    .albumDrawMark("artwork", generation: drawGeneration)
            } else {
                artwork(light: light)
                    .albumDrawMark("artwork", generation: drawGeneration)
                    .frame(maxWidth: .infinity)
                    .overlay { shelfArrows }
                titleBlock(light: light)
                pillsRow
            }
            descriptionBlock
            fullDivider
                // Reference divider 597.33; ours measured 598.67 with the
                // description block 1.49 taller after the body-size fix, so
                // 19.3 - (1.34 + 0.91).
                // 17.19: the block is 0.48 shorter at 15.1, so the divider
                // keeps its 597.33.
                .padding(.top, Design.Album.headerDividerTop)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.bottom, Design.Album.headerBottomPad)
    }

    private var shelfArrows: some View {
        HStack(spacing: 0) {
            if pagerArrows.back { PagerArrow(icon: "chevron.left") }
            Spacer(minLength: 0)
            if pagerArrows.forward { PagerArrow(icon: "chevron.right") }
        }
        .padding(.horizontal, Design.Page.side)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var titleText: some View {
        Text(album.title)
            .font(.system(size: Design.TextSize.title2, weight: .bold))
            .foregroundStyle(.white)
            // Ink-box frame (not the full line box): single-line titles
            // space exactly against the measured gaps, wrapped titles
            // still grow via minHeight.
            .fixedSize(horizontal: false, vertical: true)
            // Box = cap-height ink (15.3) for one line, growing a line pitch per
            // wrapped line. Done by cancelling the font's own extra line box
            // instead of a minHeight, which only sets a floor: the natural
            // 26pt box won whenever layout didn't happen to squeeze the Text,
            // and the title->artist gap doubled (measured on device).
            .padding(.bottom, -(UIFont.systemFont(ofSize: Design.TextSize.title2, weight: .bold).lineHeight - Design.Album.songDuplicateBottomPadding))
            // Reference title cap top 396.33 (cap ink 15.33 tall at 22pt
            // bold — identical to ours); measured on device at 402.67, so
            // the whole text stack sat 6.34 low and squeezed the gap to
            // the artist line. 21.6 - 6.34.
            // 27.59 = 21.93 + 5.66: the calibrated screen was laid out in a header row 11.33
            // taller than its content (centred, so 5.66 above and below). The title box is
            // exact now, so the same 5.66 is spelled out here and on the header's bottom.
            .padding(.top, Design.Album.headerTitleTop)   // 15.26 + the art's 6.67 + 5.66
    }

    // Word-wraps onto new lines (never "..." truncation) — the block
    // grows and the metadata/pills below flow down with it.
    /// The artist line under the title. 19pt, not 13: against today's
    /// reference the SAME string ("Playboi Carti") inks 107.67pt wide there
    /// and 74pt here — 13 x 107.67/74 = 18.9 — and the crop makes it obvious
    /// (our red line sits visibly smaller and 4.3pt lower than the reference's blue).
    /// The frame height is the ink height so the gaps below stay box-exact.
    @ViewBuilder
    private func artistsText(light: Bool) -> some View {
        if opensArtistPage && !light {
            artistsLine
                .onTapGesture { tapArtists() }
                .popover(isPresented: $showArtists) {
                    AlbumArtistsPopover(names: ArtistCredits.names(album.artists)) { name in
                        showArtists = false
                        openArtist(name)
                    }
                    .presentationCompactAdaptation(.popover)
                }
                .albumPageDestination(item: $artistPage) { name in
                    switch resolvedTarget(name) {
                    case .online(let id, let name):
                        OnlineArtistView(artist: OnlineArtist(provider: .itunes, artistID: id, name: name,
                                                              artworkURL: nil, subtitle: "Artist"))
                    case .library(let name):
                        ArtistPageView(name: name)
                    case .none:
                        EmptyView()
                    }
                }
        } else {
            artistsLine
        }
    }

    private var artistsLine: some View {
        Text(album.artists)
            // Same string 1:1 ("Playboi Carti"): the reference inks 107.67
            // wide and 18.00 tall, ours measured 104.00 x 17.33 at 19pt ->
            // 19.67, and the frame grows to the reference's own ink height.
            // 19.9 + 0.05 tracking: "Playboi" inked 59.67 where the reference
            // has 60.66 and "Carti" 39.00 where it has 40.33 — the same word
            // in the same font ends 1.33 (4px) short, which reads as drift
            // inside "Carti" because its start already lands on 209.00.
            .font(.system(size: Design.Album.headerArtistFont))
            .tracking(0.05)
            .seeThrough(Palette.rowDots)
            .lineLimit(1)
            .frame(height: Design.Album.headerArtistHeight, alignment: .top)
            .contentShape(Rectangle())
            // Reference: title cap bottom 411.67 -> artist ink top 425.33 =
            // 13.67pt of air. Ours measured 8.67 (owner: "no gap … its
            // missing the 13.33 gap"). +6.34 hands back the title's own
            // upward move, -1.34 lifts the artist ink onto the reference's 425.33.
            .padding(.top, Design.Album.headerArtistTop)
    }

    private func tapArtists() {
        guard !isPlaylist else { return }
        let names = ArtistCredits.names(album.artists)
        if names.count > 1 {
            showArtists = true
        } else if let name = names.first {
            openArtist(name)
        }
    }

    private func resolvedTarget(_ name: String) -> AlbumArtistTarget {
        artistTarget?(name) ?? .library(name)
    }

    private func openArtist(_ name: String) {
        if case .none = resolvedTarget(name) { return }
        artistPage = name
    }

    private var metadataText: some View {
        Text(album.metadata)
            .font(.system(size: Design.TextSize.caption))
            .seeThrough(Palette.rowDots)
            .lineLimit(1)
            .frame(height: Design.Album.headerMetadataHeight, alignment: .top)
            .padding(.top, Design.Album.headerMetadataTop)
    }

    /// Album subtitle slot: the reference app's "Genre · Year" when the files carry
    /// tags, a visible shell until then (never the counts line — counts
    /// live in the footer). Playlists keep the counts line: the reference
    /// playlist header shows "39 Songs, 2 Hours" in this slot.
    private func subtitleLine(light: Bool) -> some View {
        Group {
            if isPlaylist {
                metadataText
            } else {
                genreLine(album.genreLine ?? "", light: light)
            }
        }
    }

    /// "Genre · Year · Lossless" with the reference app's hand-drawn Lossless squiggle
    /// before the word.
    ///
    /// Reference ink (IMG_0175, 1170x2532 @3x): the whole line runs
    /// 105.33 -> 286.00 (180.67), the glyph alone 222.33-236.67 (14.33) and
    /// "Lossless" 242.00-286.00 (44.00). Ours had no glyph at all and ran
    /// 169.00 wide from 111.00 — 5.67pt right of the reference's and 11.67 short,
    /// which is most of why the line read as a placeholder rather than the
    /// real metadata row.
    /// Pixel knobs for the metadata line. Everything here is measured off
    /// IMG_0175 (1170x2532 @3x) so a nudge is a one-number edit instead of a
    /// re-derivation: the 1:1 string widths solve the tracking, and the badge
    /// box comes from its own ink.
    private enum GenreLineMetrics {
        static let size: CGFloat = Design.Album.genreLineFont
        static let weight: Font.Weight = .semibold
        /// Reference word inks: "Hip-Hop/Rap" 69.00, "2025" 27.00,
        /// "Lossless" 45.33; at 12pt semibold those solve to -0.60 (we were at
        /// -0.70, which left the whole line 3.00 narrow).
        ///
        /// 11.6 / -0.235: the line's HEIGHT was the giveaway — our ink ran
        /// 451.67-460.33 (8.66) against the reference's 452.00-460.00 (8.00),
        /// i.e. 12pt glyphs drawn bigger than the reference's, and because the ink is
        /// narrower at that size the whole line was tracking tight enough to
        /// pull "2025" 2.00 LEFT (182.33 vs 184.33). 11.6 restores the height
        /// and -0.235 holds the reference's 75.33 "Hip-Hop/Rap".
        /// -0.44: at -0.235 the line measured 4.33 too wide (102.00-288.33
        /// against 104.00-286.00), which with centred text pushed the first
        /// token 2.00 left and the last 2.33 right. -0.205 per glyph across
        /// ~21 glyphs returns the reference's own token positions.
        /// -0.32: at -0.35 the word "Hip-Hop/Rap" inked 75.00 where the
        /// reference has 75.67, which left the dot, "2025" and the second dot
        /// 1.00 left of the reference's.
        /// -0.25, not -0.32: against the fresh capture the line was 1.33 narrow
        /// (ours 105.00-285.67 vs the reference 104.00-286.00) with each of the three
        /// pieces ~0.33 short — head 107.00 (ref 107.33), glyph 14.33 (14.67),
        /// "Lossless" 45.34 (45.66). The ink CENTRE was exact, so this is
        /// tracking, not position: +0.07 a glyph over ~21 glyphs ≈ +1.4.
        static let tracking: CGFloat = -0.30
        /// Gaps inside the line, measured ink to ink: the badge sits 4.33
        /// after the second dot and "Lossless" 3.67 after the badge. The
        /// dotted glyphs and the image carry their own advance, so the pads
        /// are the ink targets MINUS that slack (0.67 and 1.00 measured).
        static let badgeGap: CGFloat = Design.Album.genreLineBadgeGap
        static let losslessGap: CGFloat = Design.Album.genreLineLosslessGap
        /// The badge's own ink box and offset live on LosslessGlyph
        /// (`inkWidth` / `inkHeight` / `inkYOffset`) — it is a separate type,
        /// so the numbers are kept there rather than copied here.
        ///
        /// There is deliberately no whole-line nudge here: the line's ink
        /// position is carried entirely by the top/bottom pads on
        /// `genreLine`, so the action row below keeps its reference 478.00
        /// and nothing has to be hand-shifted.
    }

    private func genreLine(_ line: String, light: Bool) -> some View {
        let color = Color(red: 196 / 255, green: 196 / 255, blue: 201 / 255)
        let quality = album.quality
        let words = HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text(quality != nil && !line.isEmpty ? line + " ·" : line)
            if let quality {
                if quality.isLossless {
                    LosslessGlyph()
                        .foregroundStyle(color)
                        .padding(.leading, GenreLineMetrics.badgeGap)
                }
                Text(quality.label)
                    .padding(.leading, quality.isLossless ? GenreLineMetrics.losslessGap : GenreLineMetrics.badgeGap)
            }
        }
        return Group {
            if light {
                words
            } else {
                words
                    .contentShape(Rectangle())
                    .onTapGesture {
                        guard quality != nil else { return }
                        QualityTip().invalidate(reason: .actionPerformed)
                        showQuality = true
                    }
                    .anchoredTip(QualityTip(), works: quality != nil)
                    .popover(isPresented: $showQuality) {
                        if let quality {
                            QualityPopover(quality: quality)
                                .presentationCompactAdaptation(.popover)
                        }
                    }
            }
        }
        .font(.system(size: GenreLineMetrics.size, weight: GenreLineMetrics.weight))
        .tracking(GenreLineMetrics.tracking)
        .foregroundStyle(color)
        .lineLimit(1)
        .frame(height: Design.Album.genreLineHeight, alignment: .top)
        // Reference ink top 451.67; ours measured 453.67 on device. The 0.17
        // the ink needed to rise is taken off the top pad and handed back as a
        // bottom pad, so the line's total height (and everything under it)
        // stays where it was and no offset is involved.
        .padding(.top, Design.Album.genreLineTop)
        .padding(.bottom, Design.Album.genreLineBottom)
    }

    /// Shuffle circle, Play pill, download/+ circle — the trace's header
    /// action row. The third circle is download when the owner wired
    /// album-level offline (online), else + for add-to-library; local
    /// albums show neither (their files are already local).
    @State private var justAddedToLibrary = false

    private var hasThirdButton: Bool {
        justAddedToLibrary || onDownloadAlbum != nil || onAddAlbumToLibrary != nil
    }

    private var pillsRow: some View {
        // Traced gaps (IMG_0231 + the 2026-10-27 reference): the two side
        // circles sit 14.33pt off the pill, not 25 — with 25 the row ran
        // 306pt wide and the side buttons drifted 20pt outward, and the
        // row's own 53pt side margins come out of that gap.
        Group {
            if let editCart, editCart.reordering {
                HStack(spacing: Design.Album.actionRowSpacing) {
                    ActionPill(icon: "xmark", title: "Cancel", transparent: true, action: editCart.onCancel)
                    ActionPill(icon: "checkmark", title: "Save", transparent: true, action: editCart.onSave)
                }
                .transition(.blurReplace)
            } else if let editCart, hasThirdButton || editCart.onUpload != nil {
                ActionWheel(carts: [
                    WheelCart(left: AnyView(CircleActionButton(icon: "shuffle") { onShuffle?() }.hiddenWhile(dockingPlaySide)),
                              center: AnyView(ActionPill(icon: "play.fill", title: "Play") { onPlay?() }),
                              right: hasThirdButton ? AnyView(thirdButton.hiddenWhile(dockingPlaySide)) : nil,
                              hidesSides: dockingPlaySide),
                    editSide(editCart)
                ], startsOnSecond: editCart.startsOnEditSide, onFace: { wheelFace = $0 })
                .transition(.blurReplace)
            } else {
                AlbumActionRow(hasThird: hasThirdButton, hidesSide: dockingPlaySide, onPlay: { onPlay?() }, onShuffle: { onShuffle?() }) {
                    thirdButton.hiddenWhile(dockingPlaySide)
                }
            }
        }
        .padding(.top, Design.Album.actionsTop)
        .padding(.horizontal, Design.Page.side)
        .allowsHitTesting(arrived)
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
            homeRow.rect = $0
            updateWheelDock(midY: $0.midY + 9.17)
        }
    }

    private func editSide(_ editCart: AlbumEditCart) -> WheelCart {
        let hide = dockingEditSide
        let edit = AnyView(ActionPill(icon: "pencil", title: "Edit", action: editCart.onEdit).hiddenWhile(hide))
        if let upload = editCart.onUpload {
            return WheelCart(left: AnyView(CircleActionButton(icon: "plus", action: upload).hiddenWhile(hide)),
                             center: edit, hidesSides: hide, hidesCenter: dockingEditSide)
        }
        return WheelCart(left: AnyView(CircleActionButton(icon: "photo", action: editCart.onArtwork).hiddenWhile(hide)),
                         center: edit,
                         right: AnyView(CircleActionButton(icon: "arrow.triangle.merge", action: editCart.onMerge).hiddenWhile(hide)),
                         hidesSides: hide, hidesCenter: dockingEditSide)
    }

    @ViewBuilder
    private var thirdButton: some View {
            if justAddedToLibrary {
                // + -> checkmark ("it's in your Library") -> download arrow (owner).
                CircleActionButton(icon: "checkmark") {}
                    .transition(.blurReplace)
            } else if onDownloadAlbum != nil {
                // The reference app's third circle is stateful: arrow -> spinning ring ->
                // ring + square (live progress) -> checkmark. Same 48pt
                // circle in every state, so the row never shifts.
                AlbumDownloadHost(songs: songs, phase: downloadPhase, onSettled: endAlbumDownload) { phase in
                    switch AlbumDownloadSummary.tap(phase) {
                    case .confirmRemove: confirmRemoveDownload = true
                    case .start: beginAlbumDownload()
                    case .cancel: cancelAlbumDownload()
                    }
                }
                // Attached to the control itself so the popover's arrow points at it.
                // Always white (not the red/blue accent, not the menu setting): Cancel is
                // the plain default action; only the destructive roles stay red.
                .tint(.white)
                .transition(.blurReplace)
                // The reference app's own wording, options in its order: remove just the offline
                // copies, or take the album out of the Library (destructive), with
                // the system Cancel at the bottom of the sheet.
                .removeDownloadsDialog(isPresented: Binding(get: { confirmRemoveDownload && !wheelDocked },
                                                            set: { confirmRemoveDownload = $0 }),
                                       onlyRemoveDownload: removeAlbumDownloads,
                                       deleteFromLibrary: onDeleteAlbumFromLibrary)
            } else if onAddAlbumToLibrary != nil {
                CircleActionButton(icon: "plus", action: addAlbumToLibrary)
                .transition(.blurReplace)
            }
    }

    private func artwork(light: Bool) -> some View {
        Group {
            if let coverItems, !coverItems.isEmpty {
                MosaicArtworkView(items: coverItems, size: ArtworkView.albumHeaderSide)
            } else if light {
                coverImage
            } else {
                coverImage
                    .animatedCover(album: isPlaylist ? nil : album.title, artist: album.artists,
                                   side: ArtworkView.albumHeaderSide, fetch: true,
                                   paused: !shownInPager)
            }
        }
        .overlay {
            if let editCart, editCart.editingCover {
                CoverEditButtons(onChoosePhoto: editCart.onChoosePhoto,
                                 onPaste: editCart.onPasteCover,
                                 onClose: editCart.onArtwork)
                    .transition(.opacity)
            }
        }
        .animation(.smooth(duration: 0.3), value: editCart?.editingCover == true)
        .shadow(color: .black.opacity(0.4), radius: 30, y: 10)
        #if DEBUG
        .opacity(snapFlash ? 0.3 : 1)
        .onTapGesture(count: 3) { snapArtwork() }
        .onLongPressGesture(minimumDuration: 0.8) { snapArtwork() }
        #endif
    }

    private var coverImage: some View {
        ArtworkView(url: album.artworkURL, size: ArtworkView.albumHeaderSide)
    }

    // MARK: - sections

    /// One block of the song list (see AlbumSection.groups(of:)): headerless
    /// when flat, "Disc N" / "Unsorted" otherwise. Row dividers stop at the
    /// song-name edge; only the LAST divider of the LAST section stretches
    /// all the way to the left (trace note). Each SongRow carries its own
    /// bottom divider so the 19.67/19.33 gaps are exact.
    private func songSection(_ section: AlbumSection, isFirstSection: Bool = false, isLastSection: Bool) -> some View {
        Section {
            if let header = section.header {
                sectionHeader(header)
                    .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { y in
                        guard !isPlaylist, section.id.hasPrefix("disc-"), let disc = Int(section.id.dropFirst(5)), disc > 1,
                              let url = section.songs.first?.artworkURL, url != album.artworkURL else { return }
                        discBackdropTops.tops[disc] = y
                    }
                    .onDisappear {
                        // The list recycles the row once it leaves the screen;
                        // park the edge fully above or below so a fast fling
                        // never leaves it stuck mid-screen.
                        guard let disc = Int(section.id.dropFirst(5)), let y = discBackdropTops.tops[disc] else { return }
                        discBackdropTops.tops[disc] = y < UIScreen.main.bounds.midY ? -.infinity : .infinity
                    }
            }
            // The header's bottom pad delivers the traced gap header box
            // bottom(586.33) -> first song box top(622.67) = 36.33; row
            // cells stay one uniform height (see sectionHeader).
            let shown = shownByID(section.songs)
            ForEach(Array(section.songs.enumerated()), id: \.element.id) { index, song in
                row(for: song,
                    shown: song.sourceID.flatMap { shown[$0] },
                    // Reference separators are inset to the TITLE column,
                    // not full-bleed: measured 51.00-369.67 on device
                    // (ours ran 0.00-389.67). Only the final row of the
                    // final section stretches to the left edge.
                    dividerStyle: isLastSection && index == section.songs.count - 1
                        ? .full : .indented,
                    isActive: song.sourceID != nil && song.sourceID == activeSourceID,
                    showSwipeTip: arrived && isFirstSection && index == 0 && rowsSwipe,
                    recordsFirstRow: isFirstSection && index == 0)
                .albumDrawMark("tracklist", generation: drawGeneration)
            }
            .onMove(perform: onReorderSongs != nil || editCart?.reordering == true
                ? { from, to in performMove(section: section, fromOffsets: from, toOffset: to) }
                : nil)
        }
        // -8.67, not 0: with 0 the plain list still left a 5.67 band between
        // the header's rule (which inks on the reference's 597.50) and the first song
        // row, and the rows' separators want 3.00 more than the old content
        // offset could give them (an offset does not move the cell a list
        // separator is drawn in — see `row(for:)`). Zero does not mean zero
        // here; the negative value hands both bands back and moves cells and
        // content together, so the text stays where build 49 had it.
        .listSectionSpacing(-Design.Album.genreLineMetricsSpacing)
        // Same transparent-row treatment as every other Section here.
        // Without it this one section painted the plain list's own opaque
        // background, so the blurred cover backdrop stopped dead at the
        // first song row and came back below the last one (owner: "the
        // background blur stops when list starts and resumes when list
        // ends"). The header Section had these three all along.
        .albumListRow()
        // A section separator is drawn at the boundary between the album
        // header and this section even though every row here specifies its
        // own: on build 48 it inked a second rule 3.67 under the header's
        // (owner: "the top divider has 2"), carrying this section's row
        // separator geometry. Only the top edge is suppressed; the row
        // separators inside are the traced ones.
        .listSectionSeparator(.hidden, edges: .top)
        .listSectionSeparator(isLastSection ? .hidden : .automatic, edges: .bottom)
    }
    private func sectionHeader(_ title: String) -> some View {
        // gap divider(551) -> "Disc 1" box top(574) = 23
        HStack(spacing: Design.Space.m) {
            Text(title)
                .font(.system(size: Design.TextSize.callout, weight: .semibold))
                .frame(height: Design.Album.discHeaderHeight, alignment: .top)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, Design.Page.side)
            // 23 to the trace's Disc ink box, minus the 4.46 line-box slack
            // (asc-cap at 17pt) so the GLYPH ink, not the line box, lands
            // at y=574. The 4/3 the ink reads inside its own box is folded
            // in here and handed back by the bottom pad below.
            .padding(.top, Design.Album.discHeaderTop)
            // The extra gap before a disc's first song lives on the HEADER,
            // not inside the song cell: otherwise that cell is taller than
            // its siblings, so its swipe pill / row background stretches up
            // to just below "Disc N". Keeping every song cell the same
            // height keeps every swipe pill the same height.
            // 16.66 gap + the 4.46 ink slack the Disc glyph gave back above,
            // less the 4/3 folded into the top pad.
            .padding(.bottom, Design.Album.discHeaderBottom)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden) // must be here too, or the SYSTEM
                                       // separator shows under "Disc N"
    }

    /// One song row. The trailing dots Menu is a SIBLING of the row Button
    /// inside a ZStack — NOT an overlay/nest inside it. Nested inside the
    /// Button (the old arrangement), the enclosing Button's press gesture
    /// won every touch inside its full-row content shape and the Menu never
    /// opened; as the top-layer sibling, the Menu takes the taps that land
    /// in its own 44pt zone while the rest of the row keeps playing. On a
    /// duplicate row the yellow warning badge is a leading sibling of the
    /// Menu — itself a Menu (tap = per-copy archive choices) — and neither
    /// moves the dots from their traced 363.33pt edge; non-duplicate rows
    /// are untouched because the badge emits nothing.
    private func shownByID(_ rows: [Song]) -> [String: SongShown] {
        let shown = LibraryState.shared.shown(rows.compactMap(\.item))
        return Dictionary(shown.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    private func row(for song: Song, shown: SongShown?, dividerStyle: SongRow.DividerStyle, isActive: Bool = false,
                     showSwipeTip: Bool = false, recordsFirstRow: Bool = false) -> some View {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer { AlbumDrawClock.addRow(since: started) }
        #endif
        return ZStack(alignment: Alignment(horizontal: .trailing, vertical: .center)) {
            Button {
                if let backendIndex = song.backendIndex {
                    onSelectSong?(backendIndex)
                }
            } label: {
                SongRow(song: song, shown: shown, dividerStyle: dividerStyle,
                        isActive: isActive, isPlaying: activeIsPlaying,
                        trailingReserve: trailingReserve(for: song, shown: shown),
                        showSwipeTip: showSwipeTip)
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: {
                    if recordsFirstRow { lightMatch.recordList(firstRow: $0) }
                }
                // Inside the label: a plain Button only hits what its label DRAWS.
                // The title is a UIKit label (not drawn by SwiftUI) and the gaps are
                // empty, so only the track number played (owner).
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())
            // Per-row 3-dot Menu AND long-press carry the same actions
            // (owner: dots restored). The Menu is a top-layer sibling of
            // the row Button — never nested inside it — so the taps that
            // land in its own 44pt zone open the menu while the rest of
            // the row keeps playing.
            .contextMenu {
                if !song.pending {
                    LazyMenuItems { rowActions(for: song) }
                }
            }
            HStack(spacing: 0) {
                // The reference app's offline disc: filled circle, arrow knocked out of
                // it, 12.5pt, left of the dots on the title's line.
                SongVideoSwitchButton(song: song)
                RowDownloadAccessory(song: song, shown: shown, tracked: tracksDownload(song), marksFavorite: marksFavorites)
                // The badge is a TAPPABLE Menu (per-copy archive choices);
                // it still emits nothing on non-duplicate rows, so their
                // layout is untouched.
                duplicateBadge(for: song)
                // Trailing dots, same actions as long-press (shared
                // helper — popular rows use the same menu). The badge
                // (when present) sits leading of it and moves nothing.
                // 0.67 more than the traced 0 / 6.33: the dots measured
                // +1.00/+1.34/+1.33 against the reference's 622.33/672.33/735.00 while
                // the titles in the same rows were only +0.33/+0.67/+0.66 —
                // i.e. the dots sat 0.67 low inside their row, not the block.
                dotsMenu(for: song)
            }
        }
        // NO content offset here any more. It used to carry the last 3.00 of
        // the -5.67 band that `listSectionSpacing` would not give back, but an
        // offset moves the row's DRAWING and not its cell — and the rule is
        // now the list's own separator, drawn at the cell's bottom edge, so
        // the offset moved the text up 3 and left the rules behind (build 49:
        // text exact, rules 652.33/713.33/765.33 against 649.50/710.17/
        // 762.17). The 3.00 lives in the SECTION's spacing instead (see
        // `songSection`), where it moves cell and content together.
        .listRowInsets(EdgeInsets())
        // The rule is the LIST's separator, tinted to the trace's #575656 and
        // inset to the title column: the reference rule runs screen x=51.00-369.67.
        // BOTH guides resolve to a POSITION from the row's LEADING EDGE (which
        // here is the screen edge — the 15pt insets are inside it), not an
        // inset: returning 36 measured 36.00 on device, and `width - 5.33`
        // measured 384.67, i.e. 15pt wide of the reference rule on both sides.
        // So: 51.00 and 369.67 for the indented rule, 0 and 390 for the last
        // row's full bleed.
        .overlay(alignment: .bottom) {
            if dividerStyle == .full { fullDivider }
        }
        .listRowSeparator(dividerStyle == .full ? .hidden : .visible)
        .listRowSeparatorTint(AlbumRowRule.color)
        .alignmentGuide(.listRowSeparatorLeading) { _ in dividerStyle == .full ? 0 : 51 }
        .alignmentGuide(.listRowSeparatorTrailing) { d in
            dividerStyle == .full ? d.width : d.width - 20.33
        }
        .songSwipeActions(add: queueSwipe(for: song), delete: rowsSwipe ? {
            TrackSwipeTip().invalidate(reason: .actionPerformed)
            songPendingDeletion = song
        } : nil)
        // Monochrome row menus (setting-gated). Role-destructive entries
        // keep system red — role wins over tint.
        .plainMenuTint()
    }

    private func performMove(section: AlbumSection, fromOffsets: IndexSet, toOffset: Int) {
        var block = section.songs
        block.move(fromOffsets: fromOffsets, toOffset: toOffset)
        let blockIDs = Set(section.songs.map(\.id))
        var rest = block.makeIterator()
        songs = songs.map { blockIDs.contains($0.id) ? (rest.next() ?? $0) : $0 }
        let ids = songs.compactMap(\.sourceID)
        if let onReorderSongs {
            onReorderSongs(ids)
        } else if let editCart, editCart.reordering {
            editCart.onReorder(ids)
        }
    }

    private func queueSwipe(for song: Song) -> SongSwipeAdd? {
        guard !song.pending,
              let item = song.item ?? song.sourceID.flatMap({ FavoritesStore.shared.item(forSourceID: $0) })
        else { return nil }
        return .playAfter { MusicBackend.shared.player.playAfter(SongVideoChoice.shared.queue([item]).items) }
    }

    // MARK: - song row actions (long-press)

    /// Favorite toggle always; "Add to Playlist…" when an owner wired it up;
    /// duplicate-song entries ("Also in: …" + per-album "Move to Archive")
    /// when the owner supplied the copy map. Sample/preview songs (no
    /// backend id) get a disabled stub.
    @ViewBuilder
    private func rowActions(for song: Song) -> some View {
        if let sourceID = song.sourceID {
            let item = FavoritesStore.shared.item(forSourceID: sourceID)
            let isFavorite = item.map { LibraryState.shared.shown($0).isFavorite } ?? false
            Button {
                if let item { LibraryState.shared.apply(.favoriteToggled(item)) }
            } label: {
                Label(FavoriteSymbol.actionTitle(isFavorite),
                      icon: FavoriteSymbol.action(isFavorite))
            }
            .disabled(item == nil)
            if onAddSongToPlaylist != nil {
                Button {
                    onAddSongToPlaylist?(song)
                } label: {
                    Label("Add to Playlist…", icon: "text.badge.plus")
                }
            }
            if onMoveSongToPlaylist != nil {
                Button {
                    onMoveSongToPlaylist?(song)
                } label: {
                    Label("Move to Playlist…", icon: "arrow.right.circle")
                }
            }
            if onDownloadSong != nil {
                Button {
                    onDownloadSong?(song)
                } label: {
                    Label("Download Offline", icon: DownloadMenuSymbol.name)
                }
            }
            if onReportSong != nil {
                Button(role: .destructive) {
                    onReportSong?(song)
                } label: {
                    Label("Report…", icon: "flag")
                }
            }
            if onShowSongInfo != nil {
                Button {
                    onShowSongInfo?(song)
                } label: {
                    Label("Track Info…", icon: "info.circle")
                }
            }
            if let editCart, editCart.reordering, !editCart.moveTargets.isEmpty {
                Menu {
                    ForEach(editCart.moveTargets) { target in
                        Button(target.title, icon: "square.stack") { editCart.onMoveSong(song, target.id) }
                    }
                } label: {
                    Label("Move to Album", icon: "arrow.right.circle")
                }
            }
            let duplicates = duplicateCopies?(song) ?? []
            if !duplicates.isEmpty {
                // Joined once here: an interpolation split across source
                // lines is a syntax error in Swift (the predecessor's kill
                // point — string literals cannot wrap mid-literal).
                let alsoIn = duplicates.map(\.albumTitle)
                    .joined(separator: ", ")
                Section {
                    // Disabled info line: where else this song lives.
                    Button("Also in: \(alsoIn)", icon: "square.on.square") {}
                        .disabled(true)
                    // This row's own copy — same path the swipe confirm uses.
                    Button(role: .destructive) {
                        archiveRow(song)
                    } label: {
                        Label("Move to Archive (from this album)",
                              icon: "archivebox")
                            .foregroundStyle(.red)
                    }
                    // One action per OTHER album's copy: the user picks
                    // which album's file moves to Archive.
                    ForEach(duplicates) { duplicate in
                        Button(role: .destructive) {
                            onArchiveDuplicate?(duplicate.sourceID)
                        } label: {
                            Label("Move to Archive (from \(duplicate.albumTitle))",
                                  icon: "archivebox")
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
        } else {
            // Preview/sample songs have no backend id to favorite.
            Button {} label: { Label(FavoriteSymbol.actionTitle(false), icon: FavoriteSymbol.action(false)) }.disabled(true)
        }
    }

    // MARK: - dividers (3px @3x = 1pt, #2A2A2C 100%)

    /// Editorial description under the action row (catalog pages):
    /// left-aligned paragraph with a MORE toggle past 3 lines. Nil
    /// description = no block at all (local library albums).
    @ViewBuilder
    private var descriptionBlock: some View {
        if let description = album.description, !description.isEmpty {
            AlbumDescription(text: description)
                .padding(.top, Design.Album.descriptionTop)
                .padding(.horizontal, Design.Page.side)
        }
    }

    #if DEBUG
    /// Fires a window snapshot and flashes the art as acknowledgement.
    private func snapArtwork() {
        DebugSnapshot.save()
        snapFlash = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { snapFlash = false }
    }
    #endif

    private var ruleRectangle: some View {
        Rectangle()
            .fill(AlbumRowRule.color)
    }

    private var fullDivider: some View {
        ruleRectangle
            .frame(height: Design.Line.hairline)
            .padding(.horizontal, Design.Page.side)
    }

    private var landed: Bool { arrived || !opensWithZoom || builtBeforeOpen }

    private var opensWithLightRows: Bool {
        opensWithZoom && !builtBeforeOpen && (isPlaylist || (popularSongs?.isEmpty ?? true))
    }

    private var showsList: Bool { landed || !opensWithLightRows }

    private var showsLightPage: Bool { opensWithLightRows && !listReady }

    private func showListReady() {
        guard opensWithLightRows, !listReady else { return }
        #if DEBUG
        AlbumDrawClock.listReady(generation: drawGeneration)
        #endif
        listReady = true
    }

    private struct LightItem: Identifiable {
        let id: String
        let sectionTitle: String?
        let song: Song?
        let dividerStyle: SongRow.DividerStyle
    }

    private func lightItems(budget: Int) -> [LightItem] {
        let sections = AlbumSection.groups(of: songs)
        var items: [LightItem] = []
        for section in sections {
            if items.count >= budget { break }
            if let title = section.header {
                items.append(LightItem(id: "header-\(section.id)", sectionTitle: title, song: nil, dividerStyle: .indented))
            }
            for (index, song) in section.songs.enumerated() {
                if items.count >= budget { break }
                let last = section.id == sections.last?.id && index == section.songs.count - 1
                items.append(LightItem(id: "song-\(song.id)", sectionTitle: nil, song: song,
                                       dividerStyle: last ? .full : .indented))
            }
        }
        return items
    }

    private var lightPage: some View {
        GeometryReader { proxy in
            let items = lightItems(budget: AlbumLightLayout.rowBudget(height: proxy.size.height + proxy.safeAreaInsets.bottom))
            let rowCount = items.filter { $0.song != nil }.count
            let firstSongID = items.first { $0.song != nil }?.id
            let shown = shownByID(items.compactMap(\.song))
            VStack(spacing: 0) {
                header(light: true)
                    .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(AlbumLightLayout.space)) } action: {
                        lightMatch.recordLight(header: $0)
                    }
                VStack(spacing: 0) {
                    ForEach(items) { item in
                        if let title = item.sectionTitle {
                            sectionHeader(title)
                        } else if let song = item.song {
                            lightRow(for: song, shown: song.sourceID.flatMap { shown[$0] },
                                     dividerStyle: item.dividerStyle, first: item.id == firstSongID)
                        }
                    }
                }
                .padding(.top, AlbumLightLayout.gap)
                .albumDrawMark("light rows \(rowCount)", generation: drawGeneration)
            }
            .padding(.top, AlbumLightLayout.top)
            .frame(width: proxy.size.width, alignment: .top)
        }
    }

    private func lightRow(for song: Song, shown: SongShown?, dividerStyle: SongRow.DividerStyle, first: Bool) -> some View {
        ZStack(alignment: Alignment(horizontal: .trailing, vertical: .center)) {
            SongRow(song: song, shown: shown, dividerStyle: dividerStyle,
                    isActive: song.sourceID != nil && song.sourceID == activeSourceID,
                    isPlaying: activeIsPlaying,
                    trailingReserve: trailingReserve(for: song, shown: shown),
                    light: true)
            HStack(spacing: 0) {
                SongVideoSwitchButton(song: song)
                    .allowsHitTesting(false)
                RowDownloadAccessory(song: song, shown: shown, tracked: tracksDownload(song), marksFavorite: marksFavorites)
                duplicateBadge(for: song, live: false)
                dotsMenu(for: song, live: false)
            }
        }
        .overlay(alignment: .bottom) {
            AlbumRowRule()
                .frame(height: Design.Line.hairline)
                .padding(.leading, dividerStyle == .full ? Design.Page.side : AlbumLightLayout.ruleLeading)
                .padding(.trailing, dividerStyle == .full ? Design.Page.side : AlbumLightLayout.ruleTrailing)
        }
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .named(AlbumLightLayout.space)).minY } action: {
            if first { lightMatch.recordLight(firstRow: $0) }
        }
    }

    /// One related-album card target: the owner maps it back to a full
    /// album screen (local library lookup).
    struct RelatedAlbum: Identifiable, Hashable {
        let id: String
        let title: String
        let artists: String
        var artworkURL: URL? = nil
    }

    /// Horizontal album rail (art + title + artist cards) with push
    /// navigation supplied by the owner.
    private func relatedRail(title: String, albums: [RelatedAlbum]) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.ml) {
            Text(title)
                .font(.system(size: Design.TextSize.title3, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, Design.Page.side)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: Design.Space.l) {
                    ForEach(albums) { related in
                        AlbumPageLink {
                            relatedDestination?(related)
                        } label: {
                            VStack(alignment: .leading, spacing: Design.Space.xs) {
                                ArtworkView(url: related.artworkURL, size: Design.Album.relatedRailArtSide)
                                    .animatedCover(album: related.title, artist: related.artists, side: Design.Album.relatedRailArtSide)
                                TileLabel(text: related.title, font: .caption, color: .white)
                                    .frame(width: Design.Album.relatedRailArtSide)
                                TileLabel(text: related.artists, font: .caption, color: Palette.secondaryText)
                                    .frame(width: Design.Album.relatedRailArtSide)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Design.Page.side)
            }
            .padding(.bottom, Design.Space.m)
        }
        .padding(.top, Design.Album.relatedRailTop)
    }

    /// Mirrors the accessory HStack in `row(for:)`: dots ink (+28 past the
    /// row's 20pt pad), offline disc (+26) or progress ring (+36), duplicate
    /// badge (+38). Keep in step with that HStack.
    private func tracksDownload(_ song: Song) -> Bool {
        song.sourceID.map(rowAccessories.ids.contains) == true
    }

    private func trailingReserve(for song: Song, shown: SongShown?) -> CGFloat {
        guard !song.pending else { return 0 }
        var w: CGFloat = 28
        if shown.map({ RowDownloadMark.draws($0.download) }) == true || tracksDownload(song) { w += 26 }
        if shown?.isFavorite == true {
            w += Design.Album.downloadedDisc + Design.Space.s
        }
        if song.isDuplicate { w += 38 }
        if song.videoBackendIndex != nil { w += 40 }
        if song.coverInRow, SongLength.text(TimeInterval(song.durationSeconds)) != nil { w += 38 }
        return w
    }

    @ViewBuilder
    private func rowMenuHost<Items: View, Glyph: View>(live: Bool,
                                                       @ViewBuilder items: @escaping () -> Items,
                                                       @ViewBuilder label: () -> Glyph) -> some View {
        if live {
            label()
                .overlay {
                    Menu {
                        LazyMenuItems { items() }
                    } label: {
                        Color.clear.contentShape(Rectangle())
                    }
                }
        } else {
            label()
        }
    }

    @ViewBuilder
    private func dotsMenu(for song: Song, live: Bool = true) -> some View {
        if !song.pending {
            rowMenuHost(live: live) {
                rowActions(for: song)
            } label: {
                Image(icon: "ellipsis")
                    .font(.system(size: Design.TextSize.callout, weight: .medium))
                    .seeThrough(Palette.rowDots)
                    .frame(width: Design.Control.tap, height: Design.Control.tap)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("More actions for \(song.title)")
            // Reference dots ink ends at 363.00. The row was narrowed by the
            // 15pt section inset, so the inset that lands them there is 12.0
            // (27 put our dots at 348.33, i.e. 14.67 short).
            .padding(.trailing, Design.Space.l)
        }
    }

    /// Catalog popular block (trace 0175): dots on BOTH sides, no
    /// numbers, single-line titles on a 52pt pitch. Real rows when the
    /// owner passes songs; NOTHING when there are none — the three gray
    /// shell rows used to sit on top of the real tracklist and read as a
    /// broken list (the album's own first rows must start the list).
    @ViewBuilder
    private var popularBlock: some View {
        if let songs = popularSongs, !songs.isEmpty {
            let shown = shownByID(songs)
            VStack(spacing: 0) {
                ForEach(songs, id: \.id) { song in
                    popularRow(for: song, shown: song.sourceID.flatMap { shown[$0] })
                }
            }
        }
    }

    private func popularRow(for song: Song, shown: SongShown?) -> some View {
        VStack(spacing: 0) {
            ZStack(alignment: .trailing) {
                Button {
                    if let backendIndex = song.backendIndex {
                        onSelectSong?(backendIndex)
                    }
                } label: {
                    HStack(spacing: 0) {
                        Image(icon: "ellipsis")
                            .font(.system(size: Design.TextSize.callout, weight: .medium))
                            .seeThrough(Palette.rowDots)
                            .frame(width: Design.Control.tap, height: Design.Control.tap)
                        HStack(spacing: Design.Space.s) {
                            Text(song.pending ? "" : song.title)
                                .font(.system(size: Design.TextSize.callout))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            if let shown, shown.rating != .plain { ExplicitBadge.song(shown: shown) }
                        }
                        Spacer(minLength: 8)
                    }
                    .padding(.leading, Design.Space.m)
                    .padding(.top, Design.Album.relatedRowTop)
                    .padding(.bottom, Design.Space.xl)
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())
                .contextMenu {
                    if !song.pending {
                        LazyMenuItems { rowActions(for: song) }
                    }
                }
                HStack(spacing: 0) {
                    RowDownloadAccessory(song: song, shown: shown, tracked: tracksDownload(song), marksFavorite: marksFavorites)
                    dotsMenu(for: song)
                }
            }
            Rectangle()
                .fill(AlbumRowRule.color)
                .frame(height: Design.Line.hairline)
        }
    }

}

#Preview("Flat") {
    NavigationStack {
        AlbumDetailView(album: .sample)
    }
    .tint(nil)
    .preferredColorScheme(.dark)
}

#Preview("Multi-disc") {
    NavigationStack {
        AlbumDetailView(album: .multiDiscSample)
    }
    .tint(nil)
    .preferredColorScheme(.dark)
}

private extension View {
    func albumListRow() -> some View {
        listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
}
