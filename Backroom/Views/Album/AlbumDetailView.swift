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
    @StateObject var rowAccessories = DownloadAccessoryIDs()
    #if DEBUG
    @State var drawGeneration = AlbumDrawClock.generation
    #else
    var drawGeneration: Int { 0 }
    #endif
    @State var showQuality = false
    @State var showArtists = false
    @State var artistPage: String?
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
    @Environment(\.pagerShowsPage) var shownInPager
    @Environment(\.pagerDrawsBackground) private var pagerDrawsBackground
    @Environment(\.pagerGate) private var pagerGate
    @Environment(\.pagerArrows) var pagerArrows
    @State var wheelDocked = false
    @State var dockLanded = false
    @State var flightLive = false
    @State var wheelFace = 0
    @State var dockFace = 0
    @State var flight: CGFloat = 0
    @State var homeRow = DockHomeRow()
    @State var dockFrames: [Int: CGRect] = [:]
    @State var topBarBottom: CGFloat = 0
    // Deletable copy: swipe-to-delete removes rows from here (albums) or asks
    // the owner to (playlists). Resynced whenever the owner passes a new
    // `album` (see onChange below) so store-driven changes always land.
    @State var songs: [Song]
    /// Screen-space top of each later disc's header (disc 2+), keyed by disc.
    /// The page background switches to that disc's cover from there down.
    @State var discBackdropTops = DiscBackdropTops()
    @State var songPendingDeletion: Song?
    @State var arrived = false
    @State var tallURL: URL?
    @State var wikiNote: String?
    @ObservedObject var modSettings = ModSettings.shared
    @State var listReady = false
    @Environment(\.albumOpensWithZoom) var opensWithZoom
    @Environment(\.albumBuiltBeforeOpen) var builtBeforeOpen
    @State var lightMatch = AlbumLightMatch()
    /// Download ring state. Nil = derive it from what is on disk; once the
    /// owner taps Download the sequence drives it to `.downloaded`.
    @State var downloadPhase: AlbumDownloadPhase? = nil
    @State var downloadTask: Task<Void, Never>? = nil
    /// The checkmark's confirmation (the reference app asks which of the two the owner
    /// means: drop the download, or the album too).
    @State var confirmRemoveDownload = false
    #if DEBUG
    /// Snapshot flash: dims the art briefly when a debug shot fires, so
    /// the tap is visibly acknowledged. Debug-only state.
    @State var snapFlash = false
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
    var playingBackdrop: URL? = nil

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
        marksFavorites: Bool = true,
        playingBackdrop: URL? = nil) {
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
        self.playingBackdrop = playingBackdrop
        _songs = State(initialValue: Song.rows(album.songs))
        _tallURL = State(initialValue: ModSettings.shared.animatedCovers && onDeleteSong == nil
            ? Covers.albumMotionNow(albumTitle: album.title, artist: album.artists, type: "tall") : nil)
    }

    /// Album vs playlist mode: playlists remove rows through the owner
    /// (persisted), albums only hide them from this screen.
    var isPlaylist: Bool { onDeleteSong != nil }

    var rowsSwipe: Bool { isPlaylist || onArchiveSong != nil }

    var body: some View {
        #if DEBUG
        let _ = AlbumDrawClock.mark("body", generation: drawGeneration)
        let _ = AlbumDrawClock.mark(landed ? "mode full" : "mode light list", generation: drawGeneration)
        let _ = AlbumDrawClock.watchCover(album.artworkURL, side: ArtworkView.albumHeaderSide, generation: drawGeneration)
        #endif
        return ZStack {
            if !pagerDrawsBackground {
                ZStack {
                    AlbumBackdrop(url: album.artworkURL)
                        .ignoresSafeArea()
                    if let playingBackdrop {
                        AlbumBackdrop(url: playingBackdrop)
                            .ignoresSafeArea()
                            .id(playingBackdrop)
                            .transition(.opacity)
                    }
                }
                .animation(.smooth(duration: 0.6), value: playingBackdrop)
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

    /// Shuffle circle, Play pill, download/+ circle — the trace's header
    /// action row. The third circle is download when the owner wired
    /// album-level offline (online), else + for add-to-library; local
    /// albums show neither (their files are already local).
    @State var justAddedToLibrary = false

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

extension View {
    func albumListRow() -> some View {
        listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
}
