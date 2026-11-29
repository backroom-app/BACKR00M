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
    @ObservedObject private var favorites = FavoritesStore.shared
    @StateObject private var rowAccessories = DownloadAccessoryIDs()
    @ObservedObject private var pins = AlbumPinStore.shared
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
    /// "Play After": append this album to the END of the queue (Apple's own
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
    /// Toolbar share button (Apple's album header pairs share with the
    /// ... in one pill). Nil = no share button (playlists).
    var onShareAlbum: (() -> Void)? = nil
    var editCart: AlbumEditCart? = nil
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
    // Deletable copy: swipe-to-delete removes rows from here (albums) or asks
    // the owner to (playlists). Resynced whenever the owner passes a new
    // `album` (see onChange below) so store-driven changes always land.
    @State private var songs: [Song]
    @State private var songPendingDeletion: Song?
    @State private var arrived = false
    @State private var listReady = false
    @Environment(\.albumOpensWithZoom) private var opensWithZoom
    @Environment(\.albumBuiltBeforeOpen) private var builtBeforeOpen
    @State private var lightMatch = AlbumLightMatch()
    /// Download ring state. Nil = derive it from what is on disk; once the
    /// owner taps Download the sequence drives it to `.downloaded`.
    @State private var downloadPhase: AlbumDownloadPhase? = nil
    @State private var downloadTask: Task<Void, Never>? = nil
    /// The checkmark's confirmation (Apple asks which of the two the owner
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
    var musicVideos: [RelatedAlbum]? = nil
    var featuredOn: [RelatedAlbum]? = nil
    var youMightAlsoLike: [RelatedAlbum]? = nil

    init(album: Album,
         opensArtistPage: Bool = true,
         artistTarget: ((String) -> AlbumArtistTarget)? = nil,
         onPlay: (() -> Void)? = nil,
         onShuffle: (() -> Void)? = nil,
         onPlayAfter: (() -> Void)? = nil,
         onSelectSong: ((Int) -> Void)? = nil,
         menuActions: [AlbumMenuAction] = [],
         onAddSongToPlaylist: ((Song) -> Void)? = nil,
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
        moreByTitle: String? = nil,
        moreByAlbums: [RelatedAlbum] = [],
        otherVersions: [RelatedAlbum] = [],
        relatedDestination: ((RelatedAlbum) -> AnyView)? = nil,
        popularSongs: [Song]? = nil,
        musicVideos: [RelatedAlbum]? = nil,
        featuredOn: [RelatedAlbum]? = nil,
        youMightAlsoLike: [RelatedAlbum]? = nil) {
        self.album = album
        self.opensArtistPage = opensArtistPage
        self.artistTarget = artistTarget
        self.onPlay = onPlay
        self.onShuffle = onShuffle
        self.onPlayAfter = onPlayAfter
        self.onSelectSong = onSelectSong
        self.menuActions = menuActions
        self.onAddSongToPlaylist = onAddSongToPlaylist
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
        self.moreByTitle = moreByTitle
        self.moreByAlbums = moreByAlbums
        self.otherVersions = otherVersions
        self.relatedDestination = relatedDestination
        self.popularSongs = popularSongs
        self.musicVideos = musicVideos
        self.featuredOn = featuredOn
        self.youMightAlsoLike = youMightAlsoLike
        _songs = State(initialValue: album.songs)
    }

    /// Album vs playlist mode: playlists remove rows through the owner
    /// (persisted), albums only hide them from this screen.
    private var isPlaylist: Bool { onDeleteSong != nil }

    /// Header … button: nothing when the menu is empty (albums have no
    /// header menu yet), so there is never a dead ellipsis. A helper, not
    /// inline: this pushed the body past the solver limit (same lesson as
    /// the delete alert below).
    @ToolbarContentBuilder
    private var headerTrailingMenu: some ToolbarContent {
        // Apple's album header pairs share with the ... in ONE pill
        // (traces 0231/0232). Both buttons ride one capsule of glass;
        // each keeps its own 44pt tap zone.
        if onShareAlbum != nil || !menuActions.isEmpty {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 0) {
                    if let share = onShareAlbum {
                        Button {
                            share()
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .contentShape(Circle())
                    }
                    if !menuActions.isEmpty || deleteAlbumAction != nil || onDownloadAlbum != nil {
                        // A regular system menu: `albumMenuContent` puts a
                        // ControlGroup first, which is what renders the
                        // Download/Favorite/Share row horizontally.
                        Menu {
                            LazyMenuItems { albumMenuContent }
                        } label: {
                            ellipsisGlyph
                        }
                        .foregroundStyle(.white)
                        .font(.system(size: 17, weight: .semibold))
                        .frame(width: 44, height: 44)
                        .contentShape(Circle())
                        .plainMenuTint()
                    }
                }
                .glassEffect(.regular.interactive(), in: .capsule)
            }
            // The pill draws its own glass; the system shared background
            // here has no override, so it would double-draw.
            .sharedBackgroundVisibility(.hidden)
        }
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
        .albumDrawGeometryMark(generation: drawGeneration)
        .frame(maxWidth: .infinity)
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .onChange(of: album.songs) { _, newSongs in
            songs = newSongs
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
                // a fresh Apple capture (titles 619.33/669.67/732.33 against
                // 618.00/668.00/730.67), and the section's own spacing and the
                // header's negative pad both clamp before they reach it. This
                // is the header section's spacing, a different knob.
                .listSectionSpacing(-2.5)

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

            // Song sections per Apple's rules (see AlbumSection.groups(of:)):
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

            // Catalog rails (traces 0177-79): real cards when the owner
            // has data, skeleton shells until then. Album mode only.
            if !isPlaylist {
                Section {
                    catalogRail(title: "Music Videos", albums: musicVideos)
                }
                .albumListRow()
                Section {
                    catalogRail(title: "Featured On", albums: featuredOn)
                }
                .albumListRow()
                Section {
                    catalogRail(title: "You Might Also Like", albums: youMightAlsoLike)
                }
                .albumListRow()
            }

            Section {
                SongFooter(text: album.footerText)
                .albumListRow()
            }
            .listSectionSpacing(0)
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
        .contentMargins(.top, 8.33, for: .scrollContent)
        .scrollBounceBehavior(.always, axes: .vertical)
        .scrollEdgeEffectStyle(.soft, for: .top)
    }

    // MARK: - album 3-dot menu

    /// Apple's album menu. The trick for the top row inside a REGULAR
    /// (system) context menu is `ControlGroup`: it lays its buttons out in a
    /// horizontal strip of icon-over-label buttons, which is exactly the
    /// Download / Favorite / Share row. Everything under the divider is a
    /// plain vertical list, and each `Divider()` is one of Apple's four
    /// rules (above Pin Album, above Play Next, above Suggest Less, above
    /// Delete from Library).
    @ViewBuilder
    private var albumMenuContent: some View {
        ControlGroup {
            if onDownloadAlbum != nil {
                Button {
                    beginAlbumDownload()
                } label: {
                    Label("Download", systemImage: DownloadMenuSymbol.name)
                }
            }
            let favoriteItems = songs.compactMap(\.sourceID).compactMap { favorites.item(forSourceID: $0) }
            if !favoriteItems.isEmpty {
                let allFavorite = favoriteItems.allSatisfy { favorites.isFavorite(songID: $0.id) }
                Button {
                    // One tap marks (or clears) the whole album — Apple's
                    // album favorite is the album, not a single row.
                    let target = !allFavorite
                    for item in favoriteItems where favorites.isFavorite(songID: item.id) != target {
                        favorites.toggle(item)
                    }
                } label: {
                    Label(FavoriteSymbol.actionTitle(allFavorite), systemImage: FavoriteSymbol.action(allFavorite))
                }
            }
            if let share = onShareAlbum {
                Button {
                    share()
                } label: {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
        }

        Divider()

        let pinned = pins.isPinned(albumKey)
        Button {
            pins.toggle(albumKey)
        } label: {
            Label(pinned ? "Unpin Album" : "Pin Album",
                  systemImage: pinned ? "pin.fill" : "pin")
        }

        // Add to Playlist (and this app's own album actions) from the
        // owner's menu entries; Play Next and Share are placed below/top.
        ForEach(menuActions.filter {
            $0.title != "Play Next" && !($0.title == "Share Album" && onShareAlbum != nil)
        }) { action in
            Button(role: action.role) {
                action.action()
            } label: {
                Label(action.title.replacingOccurrences(of: "…", with: ""),
                      systemImage: action.systemImage)
            }
        }

        Divider()

        if let next = menuActions.first(where: { $0.title == "Play Next" }) {
            Button {
                next.action()
            } label: {
                Label("Play Next", systemImage: "text.line.first.and.arrowtriangle.forward")
            }
        }
        if let playAfter = onPlayAfter {
            Button {
                playAfter()
            } label: {
                Label("Play After", systemImage: "text.line.last.and.arrowtriangle.forward")
            }
        }

        Divider()

        // Apple's feedback entry: there is no recommendation backend to feed,
        // so it only closes the menu.
        Button {} label: {
            Label("Suggest Less", systemImage: "hand.thumbsdown")
        }

        if let del = deleteAlbumAction {
            Divider()
            Button(role: .destructive) {
                del.action()
            } label: {
                DeleteFromLibraryLabel()
            }
        }
    }

    private var albumKey: String {
        AlbumPinStore.key(title: album.title, artists: album.artists)
    }

    // MARK: - album download state

    private var downloadStatuses: [TrackDownloadStatus] {
        AlbumRowDownload.statuses(songs)
    }

    private var liveDownloadFraction: Double {
        AlbumDownloadSummary.fraction(downloadStatuses)
    }

    /// "Remove Download" behind the checkmark: delete this album's offline
    /// copies and forget their index entries so every row streams again.
    /// Only files the downloader made are touched — `isDownloadedCopy`
    /// refuses anything the owner put in the library, so a fully-local album
    /// is never erased by this button.
    private func removeAlbumDownloads() {
        let ids = songs.compactMap(\.sourceID)
        Task { @MainActor in
            // Shared with the Library's album menu (AlbumOfflineCopies), so
            // both routes delete exactly the same files and restore the same
            // retired stream rows.
            await AlbumOfflineCopies.remove(ids)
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
        if let onCancelAlbumDownload {
            onCancelAlbumDownload()
        } else {
            OfflineDownloadManager.shared.cancel(ids: Set(songs.compactMap(\.sourceID)))
        }
        endAlbumDownload()
    }

    private var ellipsisGlyph: some View {
        Image(systemName: "ellipsis")
            .font(.system(size: 17, weight: .semibold))
    }

    private var deletePromptTitle: String {
        let name = songPendingDeletion?.title ?? ""
        if isPlaylist {
            return "Remove \"\(name)\" from this playlist?"
        }
        return onArchiveSong != nil
            ? "Move \"\(name)\" to Archive?"
            : "Delete \"\(name)\" from this album?"
    }

    private var deletePromptButton: String {
        if isPlaylist { return "Remove" }
        return onArchiveSong != nil ? "Move to Archive" : "Delete Song"
    }

    /// Playlists route the confirmed deletion to the owner (persisted
    /// removal); albums with an archive owner move the file to Archive and
    /// hide the row at once, albums without one just hide the row here.
    private func confirmDelete() {
        guard let pending = songPendingDeletion else { return }
        if isPlaylist {
            onDeleteSong?(pending)
        } else if onArchiveSong != nil {
            archiveRow(pending)
        } else {
            if let sourceID = pending.sourceID {
                DatabaseStore.deleteFromDatabase(itemIDs: [sourceID])
                Task { await MediaLibrary.shared.refresh() }
            }
            if let index = songs.firstIndex(where: { $0.id == pending.id }) {
                songs.remove(at: index)
            }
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
                              systemImage: "archivebox")
                            .foregroundStyle(.red)
                    }
                }
                ForEach(duplicateCopies?(song) ?? []) { duplicate in
                    Button(role: .destructive) {
                        onArchiveDuplicate?(duplicate.sourceID)
                    } label: {
                        Label("Move to Archive from '\(duplicate.albumTitle)'",
                              systemImage: "archivebox")
                            .foregroundStyle(.red)
                    }
                }
            } label: {
                Image(systemName: "exclamationmark.triangle.fill")
                    // badge box 330,1206 30x28 -> 10x9.33pt at 12pt (symbolic)
                    .font(.system(size: 12))
                    .foregroundStyle(.yellow)
                    // Same 44pt tap zone as the row's dots, which is what the
                    // 12pt glyph alone was never giving: trailing alignment
                    // keeps the triangle's ink exactly where it was (the box
                    // grows leftwards, away from the dots).
                    .frame(width: 44, height: 44, alignment: .trailing)
                    .contentShape(Rectangle())
                    .accessibilityLabel("\(song.title) is also in another album — choose which copy to archive")
            }
        }
    }

    // MARK: - header (identical in both traces)

    private func header(light: Bool) -> some View {
        VStack(spacing: 0) {
            artwork(light: light)
                .albumDrawMark("artwork", generation: drawGeneration)
            if let trailing = headerTrailing {
                // Album name / artist VStack in an HStack with the trailing
                // download icon (owner: download lives here, under the art —
                // nowhere in the library rows). Balancer keeps text centered.
                HStack(spacing: 0) {
                    Color.clear.frame(width: 44)
                    VStack(spacing: 0) {
                        titleText
                        artistsText(light: light)
                        subtitleLine(light: light)
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    trailing.frame(width: 44)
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
            pillsRow
            descriptionBlock
            fullDivider
                // Reference divider 597.33; ours measured 598.67 with the
                // description block 1.49 taller after the body-size fix, so
                // 19.3 - (1.34 + 0.91).
                // 17.19: the block is 0.48 shorter at 15.1, so the divider
                // keeps its 597.33.
                .padding(.top, 17.19)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.bottom, 5.66)
    }

    private var titleText: some View {
        Text(album.title)
            .font(.system(size: 22, weight: .bold))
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
            .padding(.bottom, -(UIFont.systemFont(ofSize: 22, weight: .bold).lineHeight - 15.3))
            // Reference title cap top 396.33 (cap ink 15.33 tall at 22pt
            // bold — identical to ours); measured on device at 402.67, so
            // the whole text stack sat 6.34 low and squeezed the gap to
            // the artist line. 21.6 - 6.34.
            // 27.59 = 21.93 + 5.66: the calibrated screen was laid out in a header row 11.33
            // taller than its content (centred, so 5.66 above and below). The title box is
            // exact now, so the same 5.66 is spelled out here and on the header's bottom.
            .padding(.top, 27.59)   // 15.26 + the art's 6.67 + 5.66
    }

    // Word-wraps onto new lines (never "..." truncation) — the block
    // grows and the metadata/pills below flow down with it.
    /// The artist line under the title. 19pt, not 13: against today's Apple
    /// reference the SAME string ("Playboi Carti") inks 107.67pt wide there
    /// and 74pt here — 13 x 107.67/74 = 18.9 — and the crop makes it obvious
    /// (our red line sits visibly smaller and 4.3pt lower than Apple's blue).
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
                        LocalArtistCatalogView(artistName: name)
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
            .font(.system(size: 19.9))
            .tracking(0.05)
            .foregroundStyle(.white)
            .lineLimit(1)
            .frame(height: 18.0, alignment: .top)
            .contentShape(Rectangle())
            // Reference: title cap bottom 411.67 -> artist ink top 425.33 =
            // 13.67pt of air. Ours measured 8.67 (owner: "no gap … its
            // missing the 13.33 gap"). +6.34 hands back the title's own
            // upward move, -1.34 lifts the artist ink onto Apple's 425.33.
            .padding(.top, 15.2)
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
            .font(.system(size: 12))
            .foregroundStyle(Color(red: 196 / 255, green: 196 / 255, blue: 201 / 255))
            .lineLimit(1)
            .frame(height: 8.5, alignment: .top)
            .padding(.top, 10.9)
    }

    /// Album subtitle slot: Apple's "Genre · Year" when the files carry
    /// tags, a visible shell until then (never the counts line — counts
    /// live in the footer). Playlists keep the counts line: Apple's
    /// playlist header shows "39 Songs, 2 Hours" in this slot.
    private func subtitleLine(light: Bool) -> some View {
        Group {
            if isPlaylist {
                metadataText
            } else if album.genreLine?.isEmpty == false || album.quality != nil {
                genreLine(album.genreLine ?? "", light: light)
            } else {
                // No tags: empty text in the same box, so the layout below
                // doesn't shift.
                genreLine("", light: light)
            }
        }
    }

    /// "Genre · Year · Lossless" with Apple's hand-drawn Lossless squiggle
    /// before the word.
    ///
    /// Reference ink (IMG_0175, 1170x2532 @3x): the whole line runs
    /// 105.33 -> 286.00 (180.67), the glyph alone 222.33-236.67 (14.33) and
    /// "Lossless" 242.00-286.00 (44.00). Ours had no glyph at all and ran
    /// 169.00 wide from 111.00 — 5.67pt right of Apple's and 11.67 short,
    /// which is most of why the line read as a placeholder rather than the
    /// real metadata row.
    /// Pixel knobs for the metadata line. Everything here is measured off
    /// IMG_0175 (1170x2532 @3x) so a nudge is a one-number edit instead of a
    /// re-derivation: the 1:1 string widths solve the tracking, and the badge
    /// box comes from its own ink.
    private enum GenreLineMetrics {
        static let size: CGFloat = 11.6
        static let weight: Font.Weight = .semibold
        /// Reference word inks: "Hip-Hop/Rap" 69.00, "2025" 27.00,
        /// "Lossless" 45.33; at 12pt semibold those solve to -0.60 (we were at
        /// -0.70, which left the whole line 3.00 narrow).
        ///
        /// 11.6 / -0.235: the line's HEIGHT was the giveaway — our ink ran
        /// 451.67-460.33 (8.66) against the reference's 452.00-460.00 (8.00),
        /// i.e. 12pt glyphs drawn bigger than Apple's, and because the ink is
        /// narrower at that size the whole line was tracking tight enough to
        /// pull "2025" 2.00 LEFT (182.33 vs 184.33). 11.6 restores the height
        /// and -0.235 holds the reference's 75.33 "Hip-Hop/Rap".
        /// -0.44: at -0.235 the line measured 4.33 too wide (102.00-288.33
        /// against 104.00-286.00), which with centred text pushed the first
        /// token 2.00 left and the last 2.33 right. -0.205 per glyph across
        /// ~21 glyphs returns the reference's own token positions.
        /// -0.32: at -0.35 the word "Hip-Hop/Rap" inked 75.00 where the
        /// reference has 75.67, which left the dot, "2025" and the second dot
        /// 1.00 left of Apple's.
        /// -0.25, not -0.32: against the fresh capture the line was 1.33 narrow
        /// (ours 105.00-285.67 vs Apple 104.00-286.00) with each of the three
        /// pieces ~0.33 short — head 107.00 (ref 107.33), glyph 14.33 (14.67),
        /// "Lossless" 45.34 (45.66). The ink CENTRE was exact, so this is
        /// tracking, not position: +0.07 a glyph over ~21 glyphs ≈ +1.4.
        static let tracking: CGFloat = -0.30
        /// Gaps inside the line, measured ink to ink: the badge sits 4.33
        /// after the second dot and "Lossless" 3.67 after the badge. The
        /// dotted glyphs and the image carry their own advance, so the pads
        /// are the ink targets MINUS that slack (0.67 and 1.00 measured).
        static let badgeGap: CGFloat = 3.66
        static let losslessGap: CGFloat = 2.67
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
                    .popoverTip(quality != nil ? QualityTip() : nil, arrowEdge: .top)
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
        .frame(height: 10.33, alignment: .top)
        // Reference ink top 451.67; ours measured 453.67 on device. The 0.17
        // the ink needed to rise is taken off the top pad and handed back as a
        // bottom pad, so the line's total height (and everything under it)
        // stays where it was and no offset is involved.
        .padding(.top, 9.97)
        .padding(.bottom, 0.17)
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
                HStack(spacing: 14.33) {
                    ActionPill(icon: "xmark", title: "Cancel", transparent: true, action: editCart.onCancel)
                    ActionPill(icon: "checkmark", title: "Save", transparent: true, action: editCart.onSave)
                }
                .transition(.blurReplace)
            } else if let editCart, hasThirdButton {
                ActionWheel(carts: [
                    WheelCart(left: AnyView(CircleActionButton(icon: "shuffle") { onShuffle?() }),
                              center: AnyView(ActionPill(icon: "play.fill", title: "Play") { onPlay?() }),
                              right: AnyView(thirdButton)),
                    WheelCart(left: AnyView(CircleActionButton(icon: "photo", action: editCart.onArtwork)),
                              center: AnyView(ActionPill(icon: "pencil", title: "Edit", action: editCart.onEdit)),
                              right: AnyView(CircleActionButton(icon: "arrow.triangle.merge", action: editCart.onMerge)))
                ], startsOnSecond: editCart.startsOnEditSide)
                .transition(.blurReplace)
            } else {
                AlbumActionRow(hasThird: hasThirdButton, onPlay: { onPlay?() }, onShuffle: { onShuffle?() }) {
                    thirdButton
                }
            }
        }
        .padding(.top, 18.33)
        .padding(.horizontal, 20)
        .allowsHitTesting(arrived)
    }

    @ViewBuilder
    private var thirdButton: some View {
            if justAddedToLibrary {
                // + -> checkmark ("it's in your Library") -> download arrow (owner).
                CircleActionButton(icon: "checkmark") {}
                    .transition(.blurReplace)
            } else if onDownloadAlbum != nil {
                // Apple's third circle is stateful: arrow -> spinning ring ->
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
                // Apple's own wording, options in its order: remove just the offline
                // copies, or take the album out of the Library (destructive), with
                // the system Cancel at the bottom of the sheet.
                .removeDownloadsDialog(isPresented: $confirmRemoveDownload,
                                       onlyRemoveDownload: removeAlbumDownloads,
                                       deleteFromLibrary: onDeleteAlbumFromLibrary)
            } else if onAddAlbumToLibrary != nil {
                CircleActionButton(icon: "plus") {
                    withAnimation(.snappy) { justAddedToLibrary = true }
                    onAddAlbumToLibrary?()
                    Task {
                        try? await Task.sleep(for: .seconds(1.2))
                        withAnimation(.snappy) { justAddedToLibrary = false }
                    }
                }
                .transition(.blurReplace)
            }
    }

    private func artwork(light: Bool) -> some View {
        Group {
            if light {
                coverImage
            } else {
                coverImage
                    .animatedCover(album: isPlaylist ? nil : album.title, artist: album.artists,
                                   cornerRadius: 9, fetch: true)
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
        #endif
        .onTapGesture(count: 3) {
            #if DEBUG
            snapArtwork()
            #endif
        }
        .onLongPressGesture(minimumDuration: 0.8) {
            #if DEBUG
            snapArtwork()
            #endif
        }
    }

    private var coverImage: some View {
        Group {
            if let url = album.artworkURL {
                // real cover (local file or catalog URL)
                ArtworkView(url: url, size: ArtworkView.albumHeaderSide, cornerRadius: 9, showsAnyCachedSizeFirst: true)
            } else {
                // neutral placeholder (never the bundled debug art)
                RoundedRectangle(cornerRadius: 9)
                    .fill(Palette.controlBackground)
                    .frame(width: ArtworkView.albumHeaderSide, height: ArtworkView.albumHeaderSide)
                    .overlay(Image(systemName: "music.note")
                        .resizable()
                        .scaledToFit()
                        .frame(height: ArtworkView.albumHeaderSide * 0.3)
                        .foregroundStyle(.white.opacity(0.4)))
                    .artworkOutline(size: ArtworkView.albumHeaderSide, cornerRadius: 9)
            }
        }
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
            }
            // The header's bottom pad delivers the traced gap header box
            // bottom(586.33) -> first song box top(622.67) = 36.33; row
            // cells stay one uniform height (see sectionHeader).
            ForEach(Array(section.songs.enumerated()), id: \.element.id) { index, song in
                row(for: song,
                    // Reference separators are inset to the TITLE column,
                    // not full-bleed: measured 51.00-369.67 on device
                    // (ours ran 0.00-389.67). Only the final row of the
                    // final section stretches to the left edge.
                    dividerStyle: isLastSection && index == section.songs.count - 1
                        ? .full : .indented,
                    isActive: song.sourceID != nil && song.sourceID == activeSourceID,
                    showSwipeTip: arrived && isFirstSection && index == 0,
                    recordsFirstRow: isFirstSection && index == 0)
                .albumDrawMark("tracklist", generation: drawGeneration)
            }
            .onMove(perform: onReorderSongs != nil || editCart?.reordering == true
                ? { from, to in performMove(section: section, fromOffsets: from, toOffset: to) }
                : nil)
        }
        // -8.67, not 0: with 0 the plain list still left a 5.67 band between
        // the header's rule (which inks on Apple's 597.50) and the first song
        // row, and the rows' separators want 3.00 more than the old content
        // offset could give them (an offset does not move the cell a list
        // separator is drawn in — see `row(for:)`). Zero does not mean zero
        // here; the negative value hands both bands back and moves cells and
        // content together, so the text stays where build 49 had it.
        .listSectionSpacing(-8.67)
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
    }
    private func sectionHeader(_ title: String) -> some View {
        // gap divider(551) -> "Disc 1" box top(574) = 23
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .frame(height: 12.33, alignment: .top)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 20)
            // 23 to the trace's Disc ink box, minus the 4.46 line-box slack
            // (asc-cap at 17pt) so the GLYPH ink, not the line box, lands
            // at y=574. The 4/3 the ink reads inside its own box is folded
            // in here and handed back by the bottom pad below.
            .padding(.top, 19.87333)
            // The extra gap before a disc's first song lives on the HEADER,
            // not inside the song cell: otherwise that cell is taller than
            // its siblings, so its swipe pill / row background stretches up
            // to just below "Disc N". Keeping every song cell the same
            // height keeps every swipe pill the same height.
            // 16.66 gap + the 4.46 ink slack the Disc glyph gave back above,
            // less the 4/3 folded into the top pad.
            .padding(.bottom, 20.14)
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
    private func row(for song: Song, dividerStyle: SongRow.DividerStyle, isActive: Bool = false,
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
                SongRow(song: song, dividerStyle: dividerStyle,
                        isActive: isActive, isPlaying: activeIsPlaying,
                        trailingReserve: trailingReserve(for: song),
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
                // Apple's offline disc: filled circle, arrow knocked out of
                // it, 12.5pt, left of the dots on the title's line.
                SongVideoSwitchButton(song: song)
                RowDownloadAccessory(song: song, tracked: tracksDownload(song))
                // The badge is a TAPPABLE Menu (per-copy archive choices);
                // it still emits nothing on non-duplicate rows, so their
                // layout is untouched.
                duplicateBadge(for: song)
                // Trailing dots, same actions as long-press (shared
                // helper — popular rows use the same menu). The badge
                // (when present) sits leading of it and moves nothing.
                // 0.67 more than the traced 0 / 6.33: the dots measured
                // +1.00/+1.34/+1.33 against Apple's 622.33/672.33/735.00 while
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
        // inset to the title column: Apple's rule runs screen x=51.00-369.67.
        // BOTH guides resolve to a POSITION from the row's LEADING EDGE (which
        // here is the screen edge — the 15pt insets are inside it), not an
        // inset: returning 36 measured 36.00 on device, and `width - 5.33`
        // measured 384.67, i.e. 15pt wide of Apple's rule on both sides.
        // So: 51.00 and 369.67 for the indented rule, 0 and 390 for the last
        // row's full bleed.
        .listRowSeparator(.visible)
        .listRowSeparatorTint(AlbumRowRule.color)
        .alignmentGuide(.listRowSeparatorLeading) { _ in dividerStyle == .full ? 0 : 51 }
        .alignmentGuide(.listRowSeparatorTrailing) { d in
            dividerStyle == .full ? d.width : d.width - 20.33
        }
        .deleteSwipeAction(enabled: isPlaylist || onArchiveSong != nil) {
            TrackSwipeTip().invalidate(reason: .actionPerformed)
            songPendingDeletion = song
        }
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

    // MARK: - song row actions (long-press)

    /// Favorite toggle always; "Add to Playlist…" when an owner wired it up;
    /// duplicate-song entries ("Also in: …" + per-album "Move to Archive")
    /// when the owner supplied the copy map. Sample/preview songs (no
    /// backend id) get a disabled stub.
    @ViewBuilder
    private func rowActions(for song: Song) -> some View {
        if let sourceID = song.sourceID {
            let isFavorite = favorites.isFavorite(songID: sourceID)
            let item = favorites.item(forSourceID: sourceID)
            Button {
                if let item { favorites.toggle(item) }
            } label: {
                Label(FavoriteSymbol.actionTitle(isFavorite),
                      systemImage: FavoriteSymbol.action(isFavorite))
            }
            .disabled(item == nil)
            if onAddSongToPlaylist != nil {
                Button {
                    onAddSongToPlaylist?(song)
                } label: {
                    Label("Add to Playlist…", systemImage: "text.badge.plus")
                }
            }
            if onDownloadSong != nil {
                Button {
                    onDownloadSong?(song)
                } label: {
                    Label("Download Offline", systemImage: DownloadMenuSymbol.name)
                }
            }
            if onReportSong != nil {
                Button(role: .destructive) {
                    onReportSong?(song)
                } label: {
                    Label("Report…", systemImage: "flag")
                }
            }
            if onShowSongInfo != nil {
                Button {
                    onShowSongInfo?(song)
                } label: {
                    Label("Track Info…", systemImage: "info.circle")
                }
            }
            if let editCart, editCart.reordering, !editCart.moveTargets.isEmpty {
                Menu {
                    ForEach(editCart.moveTargets) { target in
                        Button(target.title) { editCart.onMoveSong(song, target.id) }
                    }
                } label: {
                    Label("Move to Album", systemImage: "arrow.right.circle")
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
                    Button("Also in: \(alsoIn)") {}
                        .disabled(true)
                    // This row's own copy — same path the swipe confirm uses.
                    Button(role: .destructive) {
                        archiveRow(song)
                    } label: {
                        Label("Move to Archive (from this album)",
                              systemImage: "archivebox")
                            .foregroundStyle(.red)
                    }
                    // One action per OTHER album's copy: the user picks
                    // which album's file moves to Archive.
                    ForEach(duplicates) { duplicate in
                        Button(role: .destructive) {
                            onArchiveDuplicate?(duplicate.sourceID)
                        } label: {
                            Label("Move to Archive (from \(duplicate.albumTitle))",
                                  systemImage: "archivebox")
                                .foregroundStyle(.red)
                        }
                    }
                }
            }
        } else {
            // Preview/sample songs have no backend id to favorite.
            Button {} label: { Label(FavoriteSymbol.actionTitle(false), systemImage: FavoriteSymbol.action(false)) }.disabled(true)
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
                .padding(.top, 22.3)
                .padding(.horizontal, 20)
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
            .frame(height: 1)
            .padding(.horizontal, 20)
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
                            lightRow(for: song, dividerStyle: item.dividerStyle, first: item.id == firstSongID)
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

    private func lightRow(for song: Song, dividerStyle: SongRow.DividerStyle, first: Bool) -> some View {
        ZStack(alignment: Alignment(horizontal: .trailing, vertical: .center)) {
            SongRow(song: song, dividerStyle: dividerStyle,
                    isActive: song.sourceID != nil && song.sourceID == activeSourceID,
                    isPlaying: activeIsPlaying,
                    trailingReserve: trailingReserve(for: song),
                    light: true)
            HStack(spacing: 0) {
                RowDownloadAccessory(song: song, tracked: tracksDownload(song))
                duplicateBadge(for: song, live: false)
                dotsMenu(for: song, live: false)
            }
        }
        .overlay(alignment: .bottom) {
            AlbumRowRule()
                .frame(height: 1)
                .padding(.leading, dividerStyle == .full ? 0 : AlbumLightLayout.ruleLeading)
                .padding(.trailing, dividerStyle == .full ? 0 : AlbumLightLayout.ruleTrailing)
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
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: 12) {
                    ForEach(albums) { related in
                        AlbumPageLink {
                            relatedDestination?(related)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                if let url = related.artworkURL {
                                    ArtworkView(url: url, size: 120)
                                        .clipShape(RoundedRectangle(cornerRadius: 8))
                                        .animatedCover(album: related.title, artist: related.artists, cornerRadius: 8)
                                } else {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Palette.controlBackground)
                                        .frame(width: 120, height: 120)
                                }
                                Text(related.title)
                                    .font(.system(size: 12))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                    .frame(width: 120, alignment: .leading)
                                Text(related.artists)
                                    .font(.system(size: 12))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                                    .frame(width: 120, alignment: .leading)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 8)
        }
        .padding(.top, 18)
    }

    /// The row's trailing 3-dot Menu: trace gray #BABAC0 in a 44pt zone
    /// with a 12.17pt trailing inset. Shared by numbered rows and the
    /// popular block so the two can never drift apart.
    private var dotsGray: Color {
        Color(red: 186 / 255, green: 186 / 255, blue: 192 / 255)
    }

    /// Mirrors the accessory HStack in `row(for:)`: dots ink (+28 past the
    /// row's 20pt pad), offline disc (+26) or progress ring (+36), duplicate
    /// badge (+38). Keep in step with that HStack.
    private func tracksDownload(_ song: Song) -> Bool {
        song.sourceID.map(rowAccessories.ids.contains) == true
    }

    private func trailingReserve(for song: Song) -> CGFloat {
        guard !song.pending else { return 0 }
        var w: CGFloat = 28
        if song.isOffline || tracksDownload(song) { w += 26 }
        if song.isDuplicate { w += 38 }
        if song.videoBackendIndex != nil { w += 40 }
        return w
    }

    @ViewBuilder
    private func rowMenuHost<Items: View, Glyph: View>(live: Bool,
                                                       @ViewBuilder items: @escaping () -> Items,
                                                       @ViewBuilder label: () -> Glyph) -> some View {
        if live {
            Menu {
                LazyMenuItems { items() }
            } label: {
                label()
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
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(dotsGray)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("More actions for \(song.title)")
            // Reference dots ink ends at 363.00. The row was narrowed by the
            // 15pt section inset, so the inset that lands them there is 12.0
            // (27 put our dots at 348.33, i.e. 14.67 short).
            .padding(.trailing, 12)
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
            VStack(spacing: 0) {
                ForEach(songs, id: \.id) { song in
                    popularRow(for: song)
                }
            }
        }
    }

    private func popularRow(for song: Song) -> some View {
        VStack(spacing: 0) {
            ZStack(alignment: .trailing) {
                Button {
                    if let backendIndex = song.backendIndex {
                        onSelectSong?(backendIndex)
                    }
                } label: {
                    HStack(spacing: 0) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(dotsGray)
                            .frame(width: 44, height: 44)
                        HStack(spacing: 6) {
                            Text(song.pending ? "" : song.title)
                                .font(.system(size: 16))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            if song.isExplicit { ExplicitBadge() }
                        }
                        Spacer(minLength: 8)
                    }
                    .padding(.leading, 8)
                    .padding(.top, 17)
                    .padding(.bottom, 16)
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())
                .contextMenu {
                    if !song.pending {
                        LazyMenuItems { rowActions(for: song) }
                    }
                }
                HStack(spacing: 0) {
                    RowDownloadAccessory(song: song, tracked: tracksDownload(song))
                    dotsMenu(for: song)
                }
            }
            Rectangle()
                .fill(AlbumRowRule.color)
                .frame(height: 1)
        }
    }

    /// Catalog rail shell: section title + gray placeholder cards.
    /// Renders whenever the owner has no data yet; the matching real
    /// rail replaces it the moment an array arrives with a destination.
    @ViewBuilder
    private func catalogRail(title: String, albums: [RelatedAlbum]?) -> some View {
        if let albums, !albums.isEmpty, relatedDestination != nil {
            relatedRail(title: title, albums: albums)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(0..<4, id: \.self) { _ in
                            VStack(alignment: .leading, spacing: 4) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(hex: 0x3A3A3C))
                                    .frame(width: 120, height: 120)
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(Color(hex: 0x3A3A3C))
                                    .frame(width: 100, height: 10)
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(Color(hex: 0x3A3A3C))
                                    .frame(width: 70, height: 10)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 8)
            }
            .padding(.top, 18)
        }
    }

}

// MARK: - subviews

private struct SongRow: View {
    let song: Song
    @ObservedObject private var videoChoice = SongVideoChoice.shared
    var dividerStyle: DividerStyle = .indented
    /// True when this row is the currently playing song: the number
    /// column becomes the wavetable.
    var isActive: Bool = false
    /// Animates the wavetable while playing; frozen low bars on pause.
    var isPlaying: Bool = true
    /// Width the trailing accessories (offline disc / ring, duplicate badge,
    /// dots) cover beyond the row's own 20pt pad. They are layered OVER the
    /// row, so the title must stop short of them or it runs underneath.
    var trailingReserve: CGFloat = 0
    /// Onboarding: this row's title carries the "swipe to remove" tip.
    var showSwipeTip: Bool = false
    var light: Bool = false
    /// Height a wrapped title adds over one line. The row grows by exactly
    /// this, so the gap under the text matches a one-line row.
    @State private var titleExtra: CGFloat = 0
    /// The measured extra title height, kept across row rebuilds: Song.id is a fresh
    /// UUID each time the list is rebuilt (every play), so @State reset to 0 and
    /// two-line rows jumped to one line and back (owner).
    @MainActor private static var extraCache: [String: CGFloat] = [:]
    private var extraKey: String { "\(song.title)|\(trailingReserve)" }
    private var shownExtra: CGFloat { Self.extraCache[extraKey] ?? titleExtra }
    private var showsExplicit: Bool { song.isExplicit }
    private var subtitle: String? { song.artists }

    enum DividerStyle { case indented, full }

    var body: some View {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer { AlbumDrawClock.addRow(since: started, counted: false) }
        #endif
        return content
    }

    private var content: some View {
        VStack(spacing: 0) {
            // 13.0: measured on build 20, our title column started at 53.67
            // against the reference's 52.33 (the number's own ink was already
            // within 0.33), so the gap between the number and the title is
            // 1.33 too wide.
            // .top, not .center: a two-line row (title + feature subtitle)
            // is 9.00 taller than a one-line one, and centring the number
            // against that block dropped it to 677.00 where the reference
            // keeps it on the title's line at 668.00. 0.6 puts a 15pt
            // digit's ink back where .center had it on a single-line row.
            HStack(alignment: .top, spacing: 13) {
                // Number column: a 14pt box at the trace's x24pt with the digit
                // CENTRED in it. Apple Music centres the track number, so each
                // digit sits on its own side bearing — the trace's "1" ink
                // starts at 85px and "2" at 83px, 2px to its left. (A leading
                // frame puts every digit on one origin, which is why "1"
                // matched while "2" read 3px right.) Column centre = 24 + 7 =
                // 31pt, so ink lands at 31 - advance/2 + inkX: 85.4px for "1",
                // 82.5px for "2". The 13pt stack gap puts the title column at
                // 24 + 14 + 13 = 51pt, exactly where it already measured.
                // Three overrides on the blank/number rule: the ACTIVE song's
                // number is replaced by the red/blue wavetable, a music-video
                // row draws the tv badge, and unnumbered rows stay blank.
                Group {
                    if song.isMusicVideo || videoChoice.wantsVideo(song) {
                        Image(systemName: "tv.music.note")
                            .font(.system(size: 15))
                            .foregroundStyle(Palette.trackNumber)
                    } else if isActive {
                        EqualizerBars(playing: isPlaying)
                    } else {
                        // 15.33: the digits inked 6.67 x 10.67 against the
                        // reference's 7.00 x 11.33 — a third narrow on both
                        // axes, i.e. the same glyph at a slightly larger size.
                        Text(song.unnumbered ? "" : "\(song.number)")
                            .font(.system(size: 15.33))
                            .foregroundStyle(Color(red: 202 / 255, green: 202 / 255, blue: 202 / 255))
                    }
                }
                // 0.1, not 0.6: the digits measured +1.00 against Apple's
                // 668.00/731.00 on rows 2 and 3 (x was exact), i.e. 0.33 low
                // inside the row on top of the block's own +0.5.
                .padding(.top, isActive ? 1.55 : 0.1)   // .center parity
                .frame(minWidth: 14, alignment: .center)
                // 1.67, not 2: CRUSH's feature line inked 688.67-700.33
                // against Apple's 688.00-699.67 — 0.67 low while the title in
                // the same row is only +0.33, so the gap between them was 0.33
                // too wide. The row's frame is pinned, so this moves the
                // subtitle only and leaves the 60.67 pitch alone.
                VStack(alignment: .leading, spacing: 1.67) {
                    // 5.66, not 6.0: at 5.33 the badge's left edge inked on
                    // 125.67 against the reference's 126.00.
                    HStack(spacing: 5.66) {
                        // Title at its natural line height so both glyphs centre on
                        // one line (the traced row note); a fixed-height top-aligned
                        // frame pushed the title visibly off the number's centre.
                        // Regular weight, not semibold: the reference's
                        // track titles ink 12.00pt tall at a 0.32-0.35
                        // fill ratio, ours 11.67pt at 0.38-0.41 — the same
                        // height at a clearly heavier stroke. Apple's
                        // tracklist has never been bold (owner).
                        // UILabel, not Text: SwiftUI's line breaking pushes a word
                        // down to avoid a one-word last line ("Bring Me" /
                        // "The Horizon)"); Apple's tracklist doesn't, and only
                        // UIKit exposes that switch (lineBreakStrategy).
                        if light {
                            Text(song.pending ? "" : song.title)
                                .font(Font(TrackTitleLabel.titleFont as CTFont))
                                .lineLimit(2)
                                .frame(minHeight: TrackTitleLabel.oneLineHeight, alignment: .topLeading)
                                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                                    titleExtra = max(0, $0 - TrackTitleLabel.oneLineHeight)
                                }
                        } else {
                        TrackTitleLabel(text: song.pending ? "" : song.title)
                            // A UIKit view takes the touch itself, so taps on the title
                            // never reached the row's Button (owner: track number plays,
                            // title doesn't). Let them fall through to the row.
                            .allowsHitTesting(false)
                            // The tip points at the title TEXT (an invisible copy at the
                            // label's 16pt), not the whole row or the label's full width.
                            .overlay(alignment: .topLeading) {
                                if showSwipeTip, !song.pending {
                                    Text(song.title)
                                        .font(.system(size: 16))
                                        .lineLimit(1)
                                        .fixedSize()
                                        .opacity(0)
                                        .allowsHitTesting(false)
                                        .popoverTip(TrackSwipeTip(), arrowEdge: .top)
                                }
                            }
                            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                                titleExtra = max(0, $0 - TrackTitleLabel.oneLineHeight)
                                Self.extraCache[extraKey] = titleExtra
                            }
                        }
                        if showsExplicit {
                            // Baseline-anchored, not line-box centred: in a
                            // two-line row the centred chip landed on 667.67
                            // against the reference's 668.33.
                            // No bottom pad: on the baseline the chip's ink
                            // lands 0.33 lower than the 0.33-padded version
                            // did, which splits the reference's own slack
                            // between a one-line row (0.34 low) and a
                            // two-line one (0.33 high) instead of 0.33/0.66.
                            ExplicitBadge()
                                // The 0.33 that used to be an offset on the
                                // badge itself, folded into the baseline the
                                // chip is anchored by — same ink, but the
                                // anchor now carries the correction, so the
                                // chip keeps it at any text size.
                                .alignmentGuide(.firstTextBaseline) { $0[.bottom] - 0.33 }
                        }
                    }
                    // Apple's feature rule: no subtitle for bare
                    // album-artist tracks; the track's own artists when it
                    // carries a feature.
                    if let artists = subtitle, !song.pending {
                        Text(artists)
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                // A pending row is a shell, not a song: its real title is
                // still on the wire. Trailing clearance is only for the
                // duplicate badge (a tappable Menu sibling).
                .padding(.trailing, trailingReserve)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .foregroundStyle(.white)
            // Trace gaps are measured to the text INK, but padding sits against
            // the LINE BOX: single-line rows centre the title in a 52pt cell,
            // two-line rows put the title ink at divider+18.7 with a 56.7pt
            // pitch (IMG_0175, 1170x2532 @3x).
            // Reference row geometry, ink-to-ink: divider -> title ink
            // 21.0 for a one-line row, title ink bottom -> next divider
            // 19.33 (52.0 pitch, divider to divider), and 62.67 pitch when
            // the row carries a subtitle. The old 16 / 4.5 bottoms made a
            // one-line row 53.33 and a two-line row far too short.
            // Measured on device after the 17.0 / 15.0 pass: the title ink
            // still sat 27.34 under the divider on a 58.00 pitch (reference:
            // 20.99 on 52.00), i.e. the text's own line box carries 10.34 of
            // slack above the caps and only 3.00 below — so the pads that land
            // the INK correctly are 10.65 / 15.35.
            // Build 21 at 5.53 / 14.44: the title ink landed at 20.67 under
            // the divider (reference 20.67) but measured 0.67 low overall,
            // and this time the pad moved the ink 1:1 — so -0.67 top, +0.67
            // bottom holds the 52.00 row and lifts the ink onto the line.
            // Two-line rows: the pair was 5.00 high (title ink 14.00 under
            // the divider against the reference's 19.00; its subtitle was
            // 4.67 high too, so the title->subtitle gap was already right).
            // +5 top, -5 bottom moves both and holds the row pitch.
            // 51.00 and TOP aligned, with the pads re-derived for it:
            // bottom alignment put every row's text 6.00 low, and plain top
            // alignment overshot the other way (one-line title ink 612.33
            // against the reference's 618.00, K POP 725.33 against 730.67 —
            // 5.67 and 5.34 high — while the dots, which hang off the row's
            // centre, stayed exact). +5.50 on the one-line top pad and +0.67
            // on the two-line one (row 2 measured 667.33 against 668.00)
            // lands the ink on Apple's lines and keeps every row height
            // pinned, so K POP cannot go short again.
            .padding(.top, subtitle == nil ? 16.36 : 14.20)
            .padding(.bottom, subtitle == nil ? 4.11 : 1.94)
            .padding(.leading, 24)
            .padding(.trailing, 20)
            // Pinned content height, bottom-aligned: row 3 (K POP) came out
            // 46.00 tall with its title 15.66 under the divider where every
            // other one-line row measures 51.67/21.00 — one row behaving
            // differently from its siblings with identical code. Forcing the
            // content box means a one-line row is always 51.67 + its 1pt
            // divider, and the extra height lands ABOVE the text, which is
            // where the reference has it.
            // 51.00 and TOP aligned. Bottom alignment put every row's text
            // 6.00 low (row 1 title 624.00 against the reference's 618.00,
            // rows 2 and 3 the same 6.00/6.33), because the fixed frame's
            // slack was landing above the text. Top alignment pins the text
            // to the frame's top, which is where the 4.86 pad + line-box
            // slack already measured 21.00 — and keeps the row's height
            // fixed regardless of how the row's own content sizes itself.
            .frame(height: (subtitle == nil ? 51.0 : 59.65) + shownExtra, alignment: .top)
            // The row's 1pt rule is no longer drawn here: it is the LIST's own
            // separator (see `row(for:)`), because UIKit paints separators
            // outside the cell. That is what keeps the long-press highlight
            // and the swipe pill from swallowing the rule and the dead band
            // under it. The 1pt that the old Rectangle occupied (and that
            // keeps the 52.00 / 60.67 pitch intact) is this bottom pad, so
            // every measured landmark stays where build 42 put it.
            .padding(.bottom, 1)
        }
    }

}

/// Apple's own Lossless wave, shipped as a template image (Assets.xcassets ›
/// LosslessGlyph) so the real artwork is what renders — no SF Symbol is that
/// glyph (`waveform` is a bar chart, `waveform.path` an angular ECG line) and
/// a hand-drawn stand-in overshot its 8pt frame by 2x, which is why our genre
/// row measured 15.33 tall against the reference's 10.33. The reference inks
/// the badge 14.33 wide; the artwork's own aspect (1.555) puts it at 9.21 high.
private struct LosslessGlyph: View {
    /// Apple's inline badge inks 14.33 x 7.67 (aspect 1.87); the shipped
    /// artwork's own aspect is 1.555, so it is FILLED into that box — the ink
    /// box is what has to line up with the reference (it measured 1.33 too
    /// tall and 0.67 low before).
    /// 14.67 x 8.00, from the fresh trace: Apple's glyph inks 14.67 x 7.67
    /// (222.33-237.00 / 452.00-459.67); at the old 14.33 x 7.67 box ours
    /// measured 14.33 x 7.33.
    static let inkWidth: CGFloat = 14.67
    static let inkHeight: CGFloat = 8.00

    var body: some View {
        Image("LosslessGlyph")
            .renderingMode(.template)
            .resizable()
            .frame(width: Self.inkWidth, height: Self.inkHeight)
            // Sits its own bottom on the text's baseline instead of being
            // nudged up 0.67 from a centre alignment. The baseline is a
            // property of the font, so this holds for any size or weight the
            // line is drawn at, and it is why the old `inkYOffset` is gone.
            .alignmentGuide(.firstTextBaseline) { $0[VerticalAlignment.bottom] }
            .accessibilityHidden(true)
    }
}

/// 11.33 x 11 rounded badge: a solid #AEAEAE square with the E KNOCKED OUT of
/// it, not a black letter painted on top.
///
/// The reference's E is a hole — its pixels are the row's own backdrop (46,46,46
/// behind our blurred cover, exactly the same value as the row beside the
/// badge) while the square itself is a flat 174 on every row. Painting black
/// only looked right because this album's backdrop is dark; on a light cover a
/// black E would read as a second, wrong glyph. `destinationOut` erases the
/// letter's alpha from the fill instead, so whatever is behind the row shows
/// through the way Apple's does.
struct ExplicitBadge: View {
    // 11.33 x 11.00: the reference badge's own ink. A 12pt frame
    // rasterised to 11.67 on both axes, so the chip read 0.67 tall.
    var width: CGFloat = 11.33
    var height: CGFloat = 11
    var cornerRadius: CGFloat = 2
    // 8.4, not 9.4: the reference's E inks 3.66 x 5.67, ours
    // 4.33 x 6.33 (0.67 over on both axes → 9.4 x 5.67/6.33).
    var fontSize: CGFloat = 8.4
    var fill = Color(red: 174 / 255, green: 174 / 255, blue: 174 / 255)

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .fill(fill)
            .frame(width: width, height: height)
            .overlay {
                Text("E")
                    .font(.system(size: fontSize, weight: .heavy))
                    .foregroundStyle(.black)
                    .blendMode(.destinationOut)
            }
            // Keeps the punch inside the badge: without its own group the
            // erase would reach the row behind it.
            .compositingGroup()
    }
}

/// The active song's number-column replacement: 5 theme-tint bars that
/// dance while playing and freeze as low dots while paused (the "....."
/// in trace 0175 — a paused song's wavetable, not a button).
private struct EqualizerBars: View {
    let playing: Bool
    var body: some View {
        TimelineView(.animation) { context in
            // 5 bars of 2 with 1pt gaps = 14.00, the number column's own
            // width. At 3/2 the bars measured 23 wide, so the column grew
            // and the ACTIVE row's title started at 61.33 instead of the
            // reference's 52.33 (owner: row 1 title not where Apple's is).
            // Apple keeps the title column fixed and swaps only the glyph.
            HStack(alignment: .center, spacing: 1) {
                ForEach(0..<5, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(ModSettings.accent)
                        .frame(width: 2, height: barHeight(i, at: context.date))
                }
            }
            .frame(width: 14, height: 16, alignment: .center)
        }
    }
    private func barHeight(_ i: Int, at date: Date) -> CGFloat {
        guard playing else { return 5 }
        let t = date.timeIntervalSinceReferenceDate * 6 + Double(i) * 1.4
        return 5 + 11 * CGFloat((sin(t) + 1) / 2)
    }
}

/// Left-aligned editorial paragraph; MORE (popover with the full text) shows
/// only when the copy is cut off at 2 lines.
private struct AlbumDescription: View {
    let text: String
    @State private var full: CGFloat = 0
    @State private var shown: CGFloat = 0
    @State private var showFull = false
    /// MORE only when the 2-line copy is shorter than the whole text.
    private var truncated: Bool { full > shown + 1 }

    /// The copy with inline markdown applied, so an emphasised album name
    /// ("since *Whole Lotta Red*, appearing" — the reference italicises the
    /// title inside the sentence) renders the way Apple shows it. Falls back
    /// to the plain string when the markdown cannot be parsed.
    private var attributed: AttributedString {
        (try? AttributedString(
            markdown: text,
            options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)))
            ?? AttributedString(text)
    }

    /// The paragraph exactly as drawn, optionally clamped. Used twice: the
    /// visible 2-line copy and an unclamped hidden copy whose height says
    /// whether anything is cut off.
    private func copy(lines: Int?, color: Color = Color(red: 202 / 255, green: 202 / 255, blue: 202 / 255)) -> some View {
        Text(attributed)
            // 15.1, not 15.5: at 15.5 the first word drifted right of the
            // reference and line 1 wrapped before "roughly" (ref 14.00pt ink).
            // Leading 1.97 holds the reference's own 20.00 line pitch.
            .font(.system(size: 15.1))
            .foregroundStyle(color)
            .lineSpacing(1.97)
            // -0.041: removes the accumulated rightward drift along line 1.
            .tracking(-0.041)
            .lineLimit(lines)
            .multilineTextAlignment(.leading)
    }

    var body: some View {
        // Preview + MORE are ONE target (system plain style = Apple's press
        // dim), opening the full notes in a popover whose arrow points at
        // the block's centre.
        if !truncated {
            preview // nothing more to show: plain text, never a greyed button
        } else {
            Button { showFull = true } label: { preview }
            .buttonStyle(.plain)
            .popover(isPresented: $showFull) {
                ScrollView {
                    copy(lines: nil, color: .white) // popover body is white, like Apple's
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(16)
                }
                .frame(idealWidth: 340, maxHeight: 420)
                .arrowPopoverStyle(padding: 0)
            }
        }
    }

    private var preview: some View {
        ZStack(alignment: .bottomTrailing) {
            copy(lines: 2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(alignment: .top) {
                    copy(lines: nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .hidden()
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { full = $0 }
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { shown = $0 }
                // Fade the text itself out into whatever is behind it (the
                // page background is a cover-tinted gradient, so a coloured
                // overlay can't match it): 40pt ramp to clear, then clear
                // under the chip. Reference ramp ends ~4pt before the chip.
                .mask {
                    VStack(spacing: 0) {
                        Color.black
                        if truncated {
                            HStack(spacing: 0) {
                                Color.black
                                LinearGradient(stops: [
                                    .init(color: .black, location: 0),
                                    .init(color: .clear, location: 0.9)
                                ], startPoint: .leading, endPoint: .trailing)
                                    .frame(width: 40)
                                // Chip-width gap, sized by the chip's own font.
                                Text("MORE").font(.system(size: 13, weight: .bold)).hidden()
                            }
                            .frame(height: 18)
                        }
                    }
                }
            if truncated {
                Text("MORE")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                    // 1.33 up puts the ink on the reference's 566.67-576.00
                    // (a bottom pad, not an offset, so re-wrapping can't drift it).
                    .padding(.bottom, 1.33)
            }
        }
    }
}

private struct SongFooter: View {
    let text: String

    var body: some View {
        Text(text)
            // 15.67 not 16: the overlay showed our footer glyphs 1px taller
            .font(.system(size: 15.67)) // footer box 356x34 px = 118.67x11.33
            .foregroundStyle(Palette.secondaryText)
            .frame(height: 11.33, alignment: .top)
            .frame(maxWidth: .infinity, alignment: .leading)
            // gap divider -> footer box = 20, minus 0.33 (1px high in overlay)
            .padding(.top, 19.67)
            .padding(.bottom, 8)
            .padding(.leading, 21)
    }
}

/// One entry in an album/playlist header … menu. Owners (LocalAlbumView,
/// PlaylistDetailView) pass these so the shared detail screen keeps its
/// ellipsis without the base view knowing about playlists.
///
/// `id` defaults to the title: owners build this array inline in `body`,
/// so a fresh `UUID()` per render would churn every entry's identity on
/// each render (notably every second while playing, from player ticks) and
/// collapse an open menu / eat its taps. Titles are unique within a menu,
/// so they are stable keys; pass an explicit id only if yours repeat.
struct AlbumMenuAction: Identifiable {
    let id: String
    let title: String
    let systemImage: String
    var role: ButtonRole? = nil
    let action: () -> Void

    init(id: String? = nil, title: String, systemImage: String,
         role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.id = id ?? title
        self.title = title
        self.systemImage = systemImage
        self.role = role
        self.action = action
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


/// Per-track quality of the album's own files (opens from the header quality).
private struct QualityPopover: View {
    let quality: AlbumQuality

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(quality.rows.enumerated()), id: \.offset) { _, row in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(row.title).font(.system(size: 15, weight: .semibold)).lineLimit(1)
                        Text(row.detail).font(.system(size: 13)).foregroundStyle(.secondary)
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: 300)
        .frame(maxHeight: 360)
        // Popover content inherits the genre line's gray and tracking (they're
        // applied after `.popover` there); this popover is white text.
        .foregroundStyle(.white)
        .tracking(0)
        .arrowPopoverStyle(padding: 0)
    }
}


@MainActor
private enum AlbumRowDownload {
    static func isOffline(_ song: Song) -> Bool {
        if song.isOffline { return true }
        guard let id = song.sourceID, let job = OfflineDownloadManager.shared.state(for: id) else { return false }
        return job.isCompleted && job.error == nil
    }

    static func progress(_ song: Song) -> Double? {
        guard let id = song.sourceID, let job = OfflineDownloadManager.shared.state(for: id),
              !job.isCompleted, job.error == nil else { return nil }
        return job.progress
    }

    static func statuses(_ songs: [Song]) -> [TrackDownloadStatus] {
        songs.map { song in
            let job = song.sourceID.flatMap { OfflineDownloadManager.shared.state(for: $0) }
            return TrackDownloadStatus.make(
                isOffline: isOffline(song),
                job: job.map { DownloadJobSnapshot(progress: $0.progress, isCompleted: $0.isCompleted, error: $0.error) },
                skipped: song.pending)
        }
    }
}

@MainActor
private final class DownloadAccessoryIDs: ObservableObject {
    @Published private(set) var ids: Set<String> = []
    private var subscription: AnyCancellable?

    init() {
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer {
            TouchLog.log(String(format: "album build accessory ids %.2f", (CFAbsoluteTimeGetCurrent() - started) * 1000))
        }
        #endif
        let manager = OfflineDownloadManager.shared
        ids = Self.ids(manager.jobs)
        subscription = manager.$jobs
            .map(Self.ids)
            .removeDuplicates()
            .sink { [weak self] in self?.ids = $0 }
    }

    private static func ids(_ jobs: [String: OfflineDownloadManager.JobProgress]) -> Set<String> {
        Set(jobs.filter { $0.value.error == nil }.keys)
    }
}

private struct AlbumDownloadHost: View {
    #if DEBUG
    private static func trace(phase: AlbumDownloadPhase?, shown: AlbumDownloadPhase, statuses: [TrackDownloadStatus], songs: [Song]) -> String {
        let offline = statuses.filter { $0 == .offline }.count
        let running = statuses.filter(\.isDownloading).count
        let missing = statuses.filter { $0 == .notDownloaded }.count
        let jobs = OfflineDownloadManager.shared.jobs
        let matched = songs.compactMap(\.sourceID).filter { jobs[$0] != nil }.count
        return "album download started=\(phase.map { "\($0)" } ?? "nil") shown=\(shown) offline=\(offline) running=\(running) missing=\(missing) songs=\(songs.count) jobs=\(jobs.count) matched=\(matched) first=\(songs.first?.sourceID ?? "nil")"
    }
    #endif

    @ObservedObject private var downloads = OfflineDownloadManager.shared
    let songs: [Song]
    let phase: AlbumDownloadPhase?
    let onSettled: () -> Void
    let action: (AlbumDownloadPhase) -> Void

    var body: some View {
        let statuses = AlbumRowDownload.statuses(songs)
        let shown = AlbumDownloadSummary.shown(started: phase, statuses)
        AlbumDownloadControl(phase: shown, fraction: AlbumDownloadSummary.fraction(statuses)) {
            action(shown)
        }
        .onChange(of: AlbumDownloadSummary.phase(statuses)) { old, new in
            if AlbumDownloadSummary.started(phase, from: old, to: new) == nil, phase != nil { onSettled() }
        }
        #if DEBUG
        .task(id: Self.trace(phase: phase, shown: shown, statuses: statuses, songs: songs)) {
            TouchLog.log(Self.trace(phase: phase, shown: shown, statuses: statuses, songs: songs))
        }
        #endif
    }
}

private struct LazyMenuItems<Content: View>: View {
    let build: () -> Content

    init(@ViewBuilder build: @escaping () -> Content) {
        self.build = build
    }

    var body: some View {
        build()
    }
}

private struct RowDownloadAccessory: View {
    let song: Song
    let tracked: Bool

    var body: some View {
        if !song.pending {
            if song.isOffline {
                DownloadedTrackDisc()
            } else if tracked {
                RowDownloadLive(song: song)
            }
        }
    }
}

private struct RowDownloadLive: View {
    @ObservedObject private var downloads = OfflineDownloadManager.shared
    let song: Song

    var body: some View {
        if !song.pending {
            if AlbumRowDownload.isOffline(song) {
                DownloadedTrackDisc()
            } else if let progress = AlbumRowDownload.progress(song) {
                RowDownloadRing(progress: progress)
            }
        }
    }
}

#if DEBUG
@MainActor
enum AlbumDrawClock {
    private static var tapped: CFAbsoluteTime?
    private static var logged: Set<String> = []
    private static var modelBuilds = 0
    private(set) static var generation = 0
    private static var lastGeneration = 0
    private static var rows = 0
    private static var rowSeconds: CFAbsoluteTime = 0
    private static var titles = 0
    private static var titleSeconds: CFAbsoluteTime = 0

    static func tileTapped(generation page: Int? = nil) {
        tapped = CFAbsoluteTimeGetCurrent()
        logged = []
        modelBuilds = 0
        lastGeneration += 1
        generation = page ?? lastGeneration
        rows = 0
        rowSeconds = 0
        titles = 0
        titleSeconds = 0
        FrameHitchMeter.shared.start()
    }

    static func cancel() {
        tapped = nil
        FrameHitchMeter.shared.cancel()
    }

    static func listReady(generation page: Int) {
        guard page == generation, let tapped, logged.insert("list ready").inserted else { return }
        TouchLog.log("album list ready +\(Int(((CFAbsoluteTimeGetCurrent() - tapped) * 1000).rounded()))")
        FrameHitchMeter.shared.note("list ready")
    }

    static func mark(_ part: String, generation page: Int) {
        guard page == generation else { return }
        mark(part)
        if part == "tracklist" || part == "arrived" { logRows(part) }
        if part == "arrived" { FrameHitchMeter.shared.finish() }
    }

    static func addRow(since started: CFAbsoluteTime, counted: Bool = true) {
        guard tapped != nil else { return }
        if counted { rows += 1 }
        rowSeconds += CFAbsoluteTimeGetCurrent() - started
    }

    static func addTitleMeasure(since started: CFAbsoluteTime) {
        guard tapped != nil else { return }
        titles += 1
        titleSeconds += CFAbsoluteTimeGetCurrent() - started
    }

    private static func logRows(_ part: String) {
        let ms = rowSeconds * 1000
        let perRow = rows > 0 ? ms / Double(rows) : 0
        TouchLog.log(String(format: "album row build %d rows %.2f ms (%.3f per row) title measure %d %.2f ms at %@",
                            rows, ms, perRow, titles, titleSeconds * 1000, part))
    }

    static func measureLanding(generation page: Int) {
        guard page == generation, tapped != nil else { return }
        AlbumLandingMeter.shared.start()
    }

    static func countModelBuild() -> Int {
        modelBuilds += 1
        return modelBuilds
    }

    static func mark(_ part: String) {
        guard let tapped, logged.insert(part).inserted else { return }
        TouchLog.log("album draw \(part) \(Int(((CFAbsoluteTimeGetCurrent() - tapped) * 1000).rounded()))")
        FrameHitchMeter.shared.note(part)
    }

    static func watchCover(_ url: URL?, side: CGFloat, generation page: Int) {
        guard page == generation, let url, url.isFileURL, logged.insert("cover watch").inserted else { return }
        let pixels = CGFloat(ArtworkCache.pixels(for: side))
        if ArtworkView.cachedFileImage(url, maxPixel: pixels) != nil {
            mark("cover cached at open")
        } else {
            FrameHitchMeter.shared.watch("cover ready") { ArtworkView.cachedFileImage(url, maxPixel: pixels) != nil }
        }
    }
}

@MainActor
final class AlbumLandingMeter: NSObject {
    static let shared = AlbumLandingMeter()
    private static let frameCount = 20

    private var link: CADisplayLink?
    private var lastAt: CFTimeInterval = 0
    private var frames = 0
    private var excess: CFTimeInterval = 0
    private var worst: CFTimeInterval = 0

    func start() {
        link?.invalidate()
        lastAt = CACurrentMediaTime()
        frames = 0
        excess = 0
        worst = 0
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    @objc private func tick(_ link: CADisplayLink) {
        let now = CACurrentMediaTime()
        let gap = now - lastAt
        let budget = max(link.targetTimestamp - link.timestamp, 1.0 / 120)
        excess += max(0, gap - budget)
        worst = max(worst, gap)
        lastAt = now
        frames += 1
        guard frames >= Self.frameCount else { return }
        link.invalidate()
        self.link = nil
        TouchLog.log(String(format: "album landing work %.0f ms worst frame %.1f over %d frames",
                            excess * 1000, worst * 1000, frames))
    }
}
#endif

@MainActor
func noteAlbumDraw(_ part: String) {
    #if DEBUG
    AlbumDrawClock.mark(part)
    #endif
}

@MainActor
func noteAlbumArrived(generation: Int) {
    #if DEBUG
    AlbumDrawClock.mark("arrived", generation: generation)
    AlbumDrawClock.measureLanding(generation: generation)
    #endif
}

private extension View {
    func albumListRow() -> some View {
        listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
}

extension View {
    @ViewBuilder
    func albumDrawMark(_ part: String, generation: Int) -> some View {
        #if DEBUG
        onAppear { AlbumDrawClock.mark(part, generation: generation) }
        #else
        self
        #endif
    }

    @ViewBuilder
    func albumDrawGeometryMark(generation: Int) -> some View {
        #if DEBUG
        onGeometryChange(for: CGSize.self) { $0.size } action: { _ in
            AlbumDrawClock.mark("geometry", generation: generation)
        }
        #else
        self
        #endif
    }
}

@MainActor
enum AlbumLightLayout {
    static let space = "albumPage"
    static let ruleLeading: CGFloat = 51
    static let ruleTrailing: CGFloat = 20.33
    static let rowPitch: CGFloat = 52

    private static let topKey = "albumLightTop"
    private static let gapKey = "albumLightGap"
    private static let headerKey = "albumLightMinHeader"

    private(set) static var top: CGFloat = stored(topKey) ?? 8.33
    private(set) static var gap: CGFloat = stored(gapKey) ?? -3
    private(set) static var minHeader: CGFloat = stored(headerKey) ?? 400

    static func rowBudget(height: CGFloat) -> Int {
        max(1, Int(((height - minHeader) / rowPitch).rounded(.up)) + 1)
    }

    static func correct(top dTop: CGFloat, gap dGap: CGFloat?, headerHeight: CGFloat) {
        top += dTop
        UserDefaults.standard.set(Double(top), forKey: topKey)
        if let dGap {
            gap += dGap
            UserDefaults.standard.set(Double(gap), forKey: gapKey)
        }
        if headerHeight > 0, headerHeight < minHeader {
            minHeader = headerHeight
            UserDefaults.standard.set(Double(minHeader), forKey: headerKey)
        }
    }

    private static func stored(_ key: String) -> CGFloat? {
        (UserDefaults.standard.object(forKey: key) as? Double).map { CGFloat($0) }
    }
}

@MainActor
final class AlbumLightMatch {
    var pageGlobalY: CGFloat = 0
    private var lightHeader: CGRect?
    private var lightRow: CGFloat?
    private var listHeader: CGRect?
    private var listRow: CGFloat?
    private var settled = false

    func recordLight(header: CGRect) {
        lightHeader = header
    }

    func recordLight(firstRow: CGFloat) {
        lightRow = firstRow
    }

    func recordList(header: CGRect) {
        guard listHeader == nil else { return }
        listHeader = header.offsetBy(dx: 0, dy: -pageGlobalY)
        settle()
    }

    func recordList(firstRow: CGFloat) {
        guard listRow == nil else { return }
        listRow = firstRow - pageGlobalY
        settle()
    }

    private func settle() {
        guard !settled, let lightHeader, let listHeader else { return }
        let rowsPending = lightRow != nil && listRow == nil
        guard !rowsPending else { return }
        settled = true
        let dTop = listHeader.minY - lightHeader.minY
        var dGap: CGFloat?
        if let lightRow, let listRow {
            dGap = (listRow - listHeader.maxY) - (lightRow - lightHeader.maxY)
        }
        AlbumLightLayout.correct(top: dTop, gap: dGap, headerHeight: listHeader.height)
        #if DEBUG
        TouchLog.log(String(format: "album light match top %.2f gap %.2f header list %.2f light %.2f width list %.2f light %.2f",
                            dTop, dGap ?? .nan, listHeader.height, lightHeader.height,
                            listHeader.width, lightHeader.width))
        #endif
    }
}

struct AlbumRowRule: UIViewRepresentable {
    static let color = Color(hex: 0x575656)

    func makeUIView(context: Context) -> RuleView { RuleView() }
    func updateUIView(_ view: RuleView, context: Context) {}

    final class RuleView: UIView {
        private let line = UIView()

        override var frame: CGRect {
            didSet { setNeedsLayout() }
        }

        override var center: CGPoint {
            didSet { setNeedsLayout() }
        }

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
            line.backgroundColor = UIColor(AlbumRowRule.color)
            addSubview(line)
        }

        required init?(coder: NSCoder) { fatalError() }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            setNeedsLayout()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            let scale = max(traitCollection.displayScale, 1)
            var root: UIView = self
            while !(root.next is UIViewController), let parent = root.superview { root = parent }
            let edges = convert(CGRect(x: bounds.minX, y: bounds.maxY, width: bounds.width, height: 0), to: root)
            func snap(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
            let pixel = 1 / scale
            let left = snap(edges.minX) - edges.minX
            let right = snap(edges.maxX) - edges.maxX
            let bottom = bounds.maxY + snap(edges.minY) - edges.minY
            UIView.performWithoutAnimation {
                line.frame = CGRect(x: bounds.minX + left, y: bottom - pixel,
                                    width: bounds.width + right - left, height: pixel)
            }
        }
    }
}

struct TransitionEndProbe: UIViewRepresentable {
    let onEnd: () -> Void
    func makeUIView(context: Context) -> ProbeView { ProbeView(onEnd: onEnd) }
    func updateUIView(_ uiView: ProbeView, context: Context) {}

    final class ProbeView: UIView {
        let onEnd: () -> Void
        private var fired = false
        init(onEnd: @escaping () -> Void) {
            self.onEnd = onEnd
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }
        required init?(coder: NSCoder) { fatalError() }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil, !fired else { return }
            DispatchQueue.main.async { [weak self] in
                guard let self, !self.fired, self.window != nil else { return }
                var responder: UIResponder? = self
                while let r = responder, !(r is UIViewController) { responder = r.next }
                let vc = responder as? UIViewController
                let coordinator = vc?.navigationController?.transitionCoordinator
                    ?? vc?.transitionCoordinator
                guard let coordinator else { return self.fire() }
                coordinator.animate(alongsideTransition: nil) { [weak self] _ in self?.fire() }
            }
        }

        private func fire() {
            guard !fired else { return }
            fired = true
            onEnd()
        }
    }
}

struct AlbumBackdrop: UIViewRepresentable {
    let url: URL?

    func makeUIView(context: Context) -> UIView {
        let container = UIView()
        container.isUserInteractionEnabled = false
        let hosted = configuration(context).makeContentView()
        hosted.frame = container.bounds
        hosted.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.addSubview(hosted)
        context.coordinator.url = url
        return container
    }

    func updateUIView(_ container: UIView, context: Context) {
        guard context.coordinator.url != url else { return }
        context.coordinator.url = url
        (container.subviews.first as? UIContentView)?.configuration = configuration(context)
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator {
        var url: URL?
    }

    private func configuration(_ context: Context) -> UIHostingConfiguration<some View, EmptyView> {
        UIHostingConfiguration {
            AlbumBackdropContent(url: url)
                .ignoresSafeArea()
                .environment(\.colorScheme, context.environment.colorScheme)
        }
        .margins(.all, 0)
    }
}

private struct AlbumBackdropContent: View {
    let url: URL?
    @State private var blurred: UIImage?

    init(url: URL?) {
        self.url = url
        _blurred = State(initialValue: AlbumBackdropBlur.cached(url))
    }

    var body: some View {
        ZStack {
            Color(hex: 0x323232)
            Color.clear
                .frame(width: 420, height: 420)
                .overlay {
                    if let blurred {
                        Image(uiImage: blurred)
                            .resizable()
                            .frame(width: 420 * AlbumBackdropBlur.canvasScale, height: 420 * AlbumBackdropBlur.canvasScale)
                            .transition(.opacity)
                    }
                }
                .saturation(2.2)
                .colorMultiply(Palette.albumArtworkMultiplier)
                .scaleEffect(2.6)
                .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                .clipped()
            LinearGradient(stops: [
                .init(color: .black.opacity(0.00), location: 0),
                .init(color: .black.opacity(0.10), location: 0.55),
                .init(color: .black.opacity(0.20), location: 1.0)
            ], startPoint: .top, endPoint: .bottom)
        }
        .task(id: url) {
            if let hit = AlbumBackdropBlur.cached(url) {
                blurred = hit
                noteAlbumDraw("backdrop at open")
                return
            }
            guard let url else {
                blurred = nil
                return
            }
            let image = await AlbumBackdropBlur.load(url)
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.25)) { blurred = image }
            noteAlbumDraw("backdrop ready")
        }
    }
}

@MainActor
enum AlbumBackdropBlur {
    nonisolated private static let content = 64
    nonisolated private static let margin = 32
    nonisolated private static let sigma = 70.0 * Double(content) / 420.0
    static let canvasScale = CGFloat(content + 2 * margin) / CGFloat(content)

    private struct Bitmap: @unchecked Sendable {
        let image: CGImage?
    }

    private static func key(_ url: URL) -> ImageKey {
        ImageKey(source: ImageSource(url), pixels: content + 2 * margin, variant: .blurredBackdrop)
    }

    private static func shownTile(_ url: URL) -> Bitmap {
        let shown = url.isFileURL ? ArtworkView.largestCachedFileImage(url) : ArtworkCache.shared.image(for: url)
        return Bitmap(image: shown?.cgImage)
    }

    static func cached(_ url: URL?) -> UIImage? {
        guard let url else { return nil }
        return ImageStore.shared.image(key(url))
    }

    static func prepare(_ url: URL?) {
        guard let url, cached(url) == nil, !ImageStore.shared.isLoading(key(url)) else { return }
        let tile = shownTile(url)
        ImageStore.shared.start(key(url)) { await render(url, tile: tile) }
    }

    static func load(_ url: URL) async -> UIImage? {
        if let hit = cached(url) { return hit }
        let tile = shownTile(url)
        return await ImageStore.shared.load(key(url)) { await render(url, tile: tile) }?.image
    }

    nonisolated private static func render(_ url: URL, tile: Bitmap) async -> ImageResult? {
        var source = tile.image
        if source == nil {
            if url.isFileURL {
                source = await ArtworkView.resolvedFileImage(url, maxPixel: CGFloat(content * 2))?.cgImage
            } else {
                await ArtworkCache.shared.remember(url, pixels: content * 2)
                source = await ArtworkCache.shared.image(for: url)?.cgImage
            }
        }
        guard let blurred = blur(source) else { return nil }
        return ImageResult(ImagePayload(UIImage(cgImage: blurred)), from: .decode)
    }

    nonisolated private static func blur(_ cgImage: CGImage?) -> CGImage? {
        guard let cgImage else { return nil }
        let side = content + 2 * margin
        let rowBytes = side * 4
        guard let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8,
                                      bytesPerRow: rowBytes, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
                                          | CGBitmapInfo.byteOrder32Little.rawValue),
              let pixels = context.data else { return nil }
        context.interpolationQuality = .medium
        context.draw(cgImage, in: CGRect(x: margin, y: margin, width: content, height: content))
        let passes = 4
        var box = Int((12 * sigma * sigma / Double(passes) + 1).squareRoot().rounded())
        if box.isMultiple(of: 2) { box += 1 }
        let scratch = UnsafeMutableRawPointer.allocate(byteCount: rowBytes * side, alignment: 16)
        defer { scratch.deallocate() }
        var front = vImage_Buffer(data: pixels, height: vImagePixelCount(side),
                                  width: vImagePixelCount(side), rowBytes: rowBytes)
        var back = vImage_Buffer(data: scratch, height: vImagePixelCount(side),
                                 width: vImagePixelCount(side), rowBytes: rowBytes)
        var clear: [UInt8] = [0, 0, 0, 0]
        for pass in 0..<passes {
            let error = pass.isMultiple(of: 2)
                ? vImageBoxConvolve_ARGB8888(&front, &back, nil, 0, 0, UInt32(box), UInt32(box),
                                             &clear, vImage_Flags(kvImageBackgroundColorFill))
                : vImageBoxConvolve_ARGB8888(&back, &front, nil, 0, 0, UInt32(box), UInt32(box),
                                             &clear, vImage_Flags(kvImageBackgroundColorFill))
            guard error == kvImageNoError else { return nil }
        }
        return context.makeImage()
    }
}

/// Track title as a plain UILabel: SF 16 white, up to 2 lines, with UIKit's
/// orphan "push-out" turned off so it wraps exactly like Apple Music's list.
private struct TrackTitleLabel: UIViewRepresentable {
    let text: String

    static let titleFont = UIFont.systemFont(ofSize: 16)

    /// One line's height, measured the same way the label sizes itself.
    static let oneLineHeight: CGFloat = {
        let label = UILabel()
        label.font = titleFont
        label.text = "A"
        return label.sizeThatFits(CGSize(width: 1000, height: 1000)).height
    }()

    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.font = Self.titleFont
        label.textColor = .white
        label.numberOfLines = 2
        label.lineBreakMode = .byTruncatingTail
        label.lineBreakStrategy = []
        label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return label
    }

    func updateUIView(_ label: UILabel, context: Context) {
        label.text = text
    }

    @MainActor private static var fits: [String: CGSize] = [:]

    func sizeThatFits(_ proposal: ProposedViewSize, uiView label: UILabel, context: Context) -> CGSize? {
        let width = proposal.width ?? .greatestFiniteMagnitude
        let key = "\(width)|\(text)"
        if let hit = Self.fits[key] { return hit }
        #if DEBUG
        let started = CFAbsoluteTimeGetCurrent()
        defer { AlbumDrawClock.addTitleMeasure(since: started) }
        #endif
        label.text = text
        let fit = label.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        let size = CGSize(width: min(fit.width, width), height: fit.height)
        if Self.fits.count > 4000 { Self.fits.removeAll() }
        Self.fits[key] = size
        return size
    }
}

struct AlbumEditCart {
    let onEdit: () -> Void
    let onArtwork: () -> Void
    let onMerge: () -> Void
    var editingCover = false
    var onChoosePhoto: () -> Void = {}
    var onPasteCover: () -> Void = {}
    var reordering = false
    var onSave: () -> Void = {}
    var onCancel: () -> Void = {}
    var startsOnEditSide = false
    var onReorder: ([String]) -> Void = { _ in }
    var moveTargets: [AlbumMoveTarget] = []
    var onMoveSong: (Song, String) -> Void = { _, _ in }
}

struct AlbumMoveTarget: Identifiable, Hashable {
    let id: String
    let title: String
}

struct CoverEditButtons: View {
    let onChoosePhoto: () -> Void
    let onPaste: () -> Void
    let onClose: () -> Void

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9)
                .fill(.ultraThinMaterial)
                .contentShape(Rectangle())
                .onTapGesture(perform: onClose)
            VStack(spacing: 10) {
                pill("Choose Photo", "photo.on.rectangle", onChoosePhoto)
                pill("Paste Image", "doc.on.clipboard", onPaste)
            }
        }
    }

    private func pill(_ title: String, _ icon: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: icon)
                .labelStyle(.titleAndIcon)
                .font(.callout.weight(.semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 11)
                .fixedSize()
                .glassEffect(.clear.interactive(), in: .capsule)
        }
        .buttonStyle(.plain)
    }
}
