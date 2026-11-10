import AVFoundation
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
    /// Live download jobs: the header ring's progress and the rows' offline
    /// discs both read this, so a download started anywhere updates here.
    @ObservedObject private var downloads = OfflineDownloadManager.shared
    @ObservedObject private var pins = AlbumPinStore.shared
    @State private var showQuality = false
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
    /// When set, row 3-dot / long-press menus gain "Add to Playlist…"
    /// (albums bound to the live library).
    var onAddSongToPlaylist: ((Song) -> Void)? = nil
    /// When set, row 3-dot menus gain "Download Offline" (online albums/playlists).
    var onDownloadSong: ((Song) -> Void)? = nil
    /// When set, row 3-dot menus gain "Edit Tags…" (local albums).
    var onEditSongTags: ((Song) -> Void)? = nil
    /// When set, row 3-dot menus gain "Track Info & Specs…".
    var onShowSongInfo: ((Song) -> Void)? = nil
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
    /// Add-to-library circle (catalog pages show + instead). Nil = hidden.
    /// Download takes precedence when both are set.
    var onAddAlbumToLibrary: (() -> Void)? = nil
    /// Toolbar share button (Apple's album header pairs share with the
    /// ... in one pill). Nil = no share button (playlists).
    var onShareAlbum: (() -> Void)? = nil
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
    // Deletable copy: swipe-to-delete removes rows from here (albums) or asks
    // the owner to (playlists). Resynced whenever the owner passes a new
    // `album` (see onChange below) so store-driven changes always land.
    @State private var songs: [Song]
    @State private var songPendingDeletion: Song?
    @State private var arrived = false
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
         onPlay: (() -> Void)? = nil,
         onShuffle: (() -> Void)? = nil,
         onPlayAfter: (() -> Void)? = nil,
         onSelectSong: ((Int) -> Void)? = nil,
         menuActions: [AlbumMenuAction] = [],
         onAddSongToPlaylist: ((Song) -> Void)? = nil,
         onDownloadSong: ((Song) -> Void)? = nil,
         onEditSongTags: ((Song) -> Void)? = nil,
         onShowSongInfo: ((Song) -> Void)? = nil,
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
         onAddAlbumToLibrary: (() -> Void)? = nil,
         onShareAlbum: (() -> Void)? = nil,
        moreByTitle: String? = nil,
        moreByAlbums: [RelatedAlbum] = [],
        otherVersions: [RelatedAlbum] = [],
        relatedDestination: ((RelatedAlbum) -> AnyView)? = nil,
        popularSongs: [Song]? = nil,
        musicVideos: [RelatedAlbum]? = nil,
        featuredOn: [RelatedAlbum]? = nil,
        youMightAlsoLike: [RelatedAlbum]? = nil) {
        self.album = album
        self.onPlay = onPlay
        self.onShuffle = onShuffle
        self.onPlayAfter = onPlayAfter
        self.onSelectSong = onSelectSong
        self.menuActions = menuActions
        self.onAddSongToPlaylist = onAddSongToPlaylist
        self.onDownloadSong = onDownloadSong
        self.onEditSongTags = onEditSongTags
        self.onShowSongInfo = onShowSongInfo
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
        self.onAddAlbumToLibrary = onAddAlbumToLibrary
        self.onShareAlbum = onShareAlbum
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
                            albumMenuContent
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
        let sections = AlbumSection.groups(of: songs)
        return ZStack {
            // ONE backdrop for every album-detail screen (albums, EPs,
            // playlists, Favorites): the cover's own tint, blurred under
            // the header and easing out toward black behind the rows. The
            // old split (flat #323232 for albums, tint for playlists) is
            // why two album screens side by side looked like different
            // apps; that flat sample came from a WHITE cover, and a
            // neutral cover still lands on a neutral backdrop by itself.
            ambientBackground
                .ignoresSafeArea()
            List {
            Section {
                header
            }                // 15/15, NOT 0: with an empty inset the plain list lays its
                // rows out 420pt wide at x = -15 (measured: the header
                // divider spanned 5.00-384.67 where the reference's is
                // 20.00-369.67), so every leading-aligned thing in the album
                // page — track numbers, dividers, the description indent —
                // sat exactly 15pt left. Trimming the row to the screen
                // restores both edges at once.
                .listRowInsets(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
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
                // 15/15, NOT 0: with an empty inset the plain list lays its
                // rows out 420pt wide at x = -15 (measured: the header
                // divider spanned 5.00-384.67 where the reference's is
                // 20.00-369.67), so every leading-aligned thing in the album
                // page — track numbers, dividers, the description indent —
                // sat exactly 15pt left. Trimming the row to the screen
                // restores both edges at once.
                .listRowInsets(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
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
            if relatedDestination != nil, !otherVersions.isEmpty {
                Section {
                    relatedRail(title: "Other Versions", albums: otherVersions)
                }
                // 15/15, NOT 0: with an empty inset the plain list lays its
                // rows out 420pt wide at x = -15 (measured: the header
                // divider spanned 5.00-384.67 where the reference's is
                // 20.00-369.67), so every leading-aligned thing in the album
                // page — track numbers, dividers, the description indent —
                // sat exactly 15pt left. Trimming the row to the screen
                // restores both edges at once.
                .listRowInsets(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }
            if let title = moreByTitle, relatedDestination != nil, !moreByAlbums.isEmpty {
                Section {
                    relatedRail(title: title, albums: moreByAlbums)
                }
                // 15/15, NOT 0: with an empty inset the plain list lays its
                // rows out 420pt wide at x = -15 (measured: the header
                // divider spanned 5.00-384.67 where the reference's is
                // 20.00-369.67), so every leading-aligned thing in the album
                // page — track numbers, dividers, the description indent —
                // sat exactly 15pt left. Trimming the row to the screen
                // restores both edges at once.
                .listRowInsets(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }

            // Catalog rails (traces 0177-79): real cards when the owner
            // has data, skeleton shells until then. Album mode only.
            if !isPlaylist {
                Section {
                    catalogRail(title: "Music Videos", albums: musicVideos)
                }
                // 15/15, NOT 0: with an empty inset the plain list lays its
                // rows out 420pt wide at x = -15 (measured: the header
                // divider spanned 5.00-384.67 where the reference's is
                // 20.00-369.67), so every leading-aligned thing in the album
                // page — track numbers, dividers, the description indent —
                // sat exactly 15pt left. Trimming the row to the screen
                // restores both edges at once.
                .listRowInsets(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                Section {
                    catalogRail(title: "Featured On", albums: featuredOn)
                }
                // 15/15, NOT 0: with an empty inset the plain list lays its
                // rows out 420pt wide at x = -15 (measured: the header
                // divider spanned 5.00-384.67 where the reference's is
                // 20.00-369.67), so every leading-aligned thing in the album
                // page — track numbers, dividers, the description indent —
                // sat exactly 15pt left. Trimming the row to the screen
                // restores both edges at once.
                .listRowInsets(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                Section {
                    catalogRail(title: "You Might Also Like", albums: youMightAlsoLike)
                }
                // 15/15, NOT 0: with an empty inset the plain list lays its
                // rows out 420pt wide at x = -15 (measured: the header
                // divider spanned 5.00-384.67 where the reference's is
                // 20.00-369.67), so every leading-aligned thing in the album
                // page — track numbers, dividers, the description indent —
                // sat exactly 15pt left. Trimming the row to the screen
                // restores both edges at once.
                .listRowInsets(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
            }

            Section {
                SongFooter(text: album.footerText)
                    // 15/15, NOT 0: with an empty inset the plain list lays its
                // rows out 420pt wide at x = -15 (measured: the header
                // divider spanned 5.00-384.67 where the reference's is
                // 20.00-369.67), so every leading-aligned thing in the album
                // page — track numbers, dividers, the description indent —
                // sat exactly 15pt left. Trimming the row to the screen
                // restores both edges at once.
                .listRowInsets(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
            .listSectionSpacing(0)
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
        .contentMargins(.top, 8.33, for: .scrollContent)
        .scrollBounceBehavior(.always, axes: .vertical)
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        // Apple's album page keeps the iOS 26 soft fade even on iOS 27.
        .scrollEdgeEffectStyle(.soft, for: .top)
        // The whole page ignores touches until the push/zoom has landed (taps
        // mid-flight hit Play/Shuffle or a row). Ends on UIKit's own transition
        // completion, not a guessed timer, and greys nothing.
        .allowsHitTesting(arrived)
        .background(TransitionEndProbe { arrived = true })
        // Store-driven changes (playlist delete/reorder from the owner) must
        // land: State survives param updates, so resync from the new album.
        .onChange(of: album.songs) { _, newSongs in
            songs = newSongs
        }
        .toolbar {
            if onReorderSongs != nil {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                        .foregroundStyle(Palette.pillIcon)
                }
            }
            // Debug snapshot button, commented out (the art triple-tap still snaps):
            // #if DEBUG
            // ToolbarItem(placement: .topBarTrailing) {
            //     Button { snapArtwork() } label: {
            //         Image(systemName: "camera")
            //     }
            // }
            // #endif
            headerTrailingMenu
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
                // Explicit system red: the monochrome menu tint would
                // otherwise whiten this (role alone doesn't survive tint).
                Text(deletePromptButton)
                    .foregroundStyle(.red)
            }
            Button("Cancel", role: .cancel) { songPendingDeletion = nil }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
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
                    Label("Download", systemImage: "arrow.down.circle")
                }
            }
            let favoriteIDs = songs.compactMap(\.sourceID)
            if !favoriteIDs.isEmpty {
                let allFavorite = favoriteIDs.allSatisfy { favorites.isFavorite(songID: $0) }
                Button {
                    // One tap marks (or clears) the whole album — Apple's
                    // album favorite is the album, not a single row.
                    let target = !allFavorite
                    for id in favoriteIDs where favorites.isFavorite(songID: id) != target {
                        favorites.toggle(songID: id)
                    }
                } label: {
                    Label("Favorite", systemImage: allFavorite ? "star.fill" : "star")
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

    /// Aggregate download progress (0...1) across the album's playable rows.
    /// This row's live download fraction, or nil when the track has no job
    /// running. Apple rings EVERY row while an album downloads (the 2026-10-28
    /// 4:38 capture), so the row accessory asks this before falling back to
    /// the offline disc.
    /// Offline as of right now: the snapshot flag, or a download job that
    /// just finished (the snapshot only refreshes when the whole batch ends,
    /// so each row's disc waited for the last song).
    private func isOfflineNow(_ song: Song) -> Bool {
        if song.isOffline { return true }
        guard let id = song.sourceID, let job = downloads.state(for: id) else { return false }
        return job.isCompleted && job.error == nil
    }

    private func rowDownloadProgress(_ song: Song) -> Double? {
        guard let id = song.sourceID, let job = downloads.state(for: id),
              !job.isCompleted, job.error == nil else { return nil }
        return job.progress
    }

    private var liveDownloadFraction: Double {
        let tracks = songs.filter { $0.sourceID != nil && !$0.pending }
        guard !tracks.isEmpty else { return 1 }
        var total = 0.0
        for song in tracks {
            if isOfflineNow(song) { total += 1; continue }
            guard let id = song.sourceID, let job = downloads.jobs[id] else { continue }
            total += job.isCompleted ? 1 : max(0.02, job.progress)
        }
        return min(1, total / Double(tracks.count))
    }

    /// What the header circle draws. Until the owner taps Download this is
    /// derived from what is actually on disk (an album whose files are all
    /// local is already downloaded), then the tapped sequence owns it.
    private var displayedDownloadPhase: AlbumDownloadPhase {
        if let downloadPhase { return downloadPhase }
        let running = songs.contains { song in
            guard let id = song.sourceID, let job = downloads.jobs[id] else { return false }
            return !job.isCompleted
        }
        if running { return .downloading }
        if songs.contains(where: { !$0.pending }),
           songs.allSatisfy({ $0.pending || isOfflineNow($0) }) {
            return .downloaded
        }
        return .idle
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
            withAnimation(.easeOut(duration: 0.2)) { downloadPhase = .idle }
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
        onDownloadAlbum?()
        downloadTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            if Task.isCancelled { return }
            withAnimation(.easeOut(duration: 0.15)) { downloadPhase = .downloading }
            var waited = 0.0
            while liveDownloadFraction < 1 && waited < 90 {
                try? await Task.sleep(nanoseconds: 100_000_000)
                if Task.isCancelled { return }
                waited += 0.1
            }
            // Hold the completed ring briefly before swapping to the tick.
            try? await Task.sleep(nanoseconds: 400_000_000)
            if Task.isCancelled { return }
            withAnimation(.easeOut(duration: 0.22)) { downloadPhase = .downloaded }
        }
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
        } else if let index = songs.firstIndex(where: { $0.id == pending.id }) {
            songs.remove(at: index)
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
    private func duplicateBadge(for song: Song) -> some View {
        if song.isDuplicate {
            Menu {
                // This album's own copy first, then every other album's:
                // the owner picks WHICH copy moves to Archive. Hidden
                // entirely for catalog/staged albums (no archive target).
                if onArchiveSong != nil {
                    Button(role: .destructive) {
                        archiveRow(song)
                    } label: {
                        // Destructive stays system red (explicit beats the
                        // monochrome menu tint; role alone whitens).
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

    private var header: some View {
        VStack(spacing: 0) {
            artwork
            if let trailing = headerTrailing {
                // Album name / artist VStack in an HStack with the trailing
                // download icon (owner: download lives here, under the art —
                // nowhere in the library rows). Balancer keeps text centered.
                HStack(spacing: 0) {
                    Color.clear.frame(width: 44)
                    VStack(spacing: 0) {
                        titleText
                        artistsText
                        subtitleLine
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    trailing.frame(width: 44)
                }
            } else {
                VStack(spacing: 0) {
                    titleText
                    artistsText
                    subtitleLine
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
    private var artistsText: some View {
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
            // Reference: title cap bottom 411.67 -> artist ink top 425.33 =
            // 13.67pt of air. Ours measured 8.67 (owner: "no gap … its
            // missing the 13.33 gap"). +6.34 hands back the title's own
            // upward move, -1.34 lifts the artist ink onto Apple's 425.33.
            .padding(.top, 15.2)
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
    private var subtitleLine: some View {
        Group {
            if isPlaylist {
                metadataText
            } else if album.genreLine?.isEmpty == false || album.quality != nil {
                genreLine(album.genreLine ?? "")
            } else {
                // No tags: empty text in the same box, so the layout below
                // doesn't shift.
                genreLine("")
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

    private func genreLine(_ line: String) -> some View {
        let color = Color(red: 196 / 255, green: 196 / 255, blue: 201 / 255)
        let quality = album.quality
        return HStack(alignment: .firstTextBaseline, spacing: 0) {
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

    private var pillsRow: some View {
        // Traced gaps (IMG_0231 + the 2026-10-27 reference): the two side
        // circles sit 14.33pt off the pill, not 25 — with 25 the row ran
        // 306pt wide and the side buttons drifted 20pt outward, and the
        // row's own 53pt side margins come out of that gap.
        HStack(spacing: 14.33) {
            CircleActionButton(icon: "shuffle") { onShuffle?() }
            ActionPill(icon: "play.fill", title: "Play") { onPlay?() }
            if justAddedToLibrary {
                // + -> checkmark ("it's in your Library") -> download arrow (owner).
                CircleActionButton(icon: "checkmark") {}
                    .transition(.blurReplace)
            } else if onDownloadAlbum != nil {
                // Apple's third circle is stateful: arrow -> spinning ring ->
                // ring + square (live progress) -> checkmark. Same 48pt
                // circle in every state, so the row never shifts.
                AlbumDownloadControl(phase: displayedDownloadPhase,
                                     fraction: liveDownloadFraction) {
                    // A downloaded album's check takes the opposite action,
                    // same as Apple: remove every offline copy and go back to
                    // streaming.
                    if displayedDownloadPhase == .downloaded {
                        // Never act on the tap alone: one circle stands for
                        // both "free the storage" and "lose the album", and
                        // deleting is irreversible.
                        confirmRemoveDownload = true
                    } else {
                        beginAlbumDownload()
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
                .confirmationDialog(
                    "Do you want to remove this album from your downloads or delete it from your library?",
                    isPresented: $confirmRemoveDownload,
                    titleVisibility: .visible
                ) {
                    Button("Only Remove Download", role: .destructive) {
                        removeAlbumDownloads()
                    }
                    if onDeleteAlbumFromLibrary != nil {
                        Button("Delete from Library", role: .destructive) {
                            onDeleteAlbumFromLibrary?()
                        }
                    }
                    Button("Cancel", role: .cancel) {}
                }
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
        // Buttons top at 478.0 in the reference, and they measure exactly
        // 478.00 on device — every correction above has to be handed back
        // here so the action row (and the description under it) stays put:
        // 16.33 + the 2.00 the title/artist/genre edits pulled the stack up.
        .padding(.top, 18.33)
        .padding(.horizontal, 20)
    }

    private var headerContent: some View {
        VStack(spacing: 0) {
            artwork
            titleText
            artistsText
            metadataText
            pillsRow
            descriptionBlock
            // The header's rule inks on 597.50 = Apple's exactly, 21.30 below
            // the description, while the header ROW itself has to end 14.80
            // below it (21.30 for the gap + 1.00 for the line itself - the
            // 7.50 the song block claims back) so the song cells start where
            // Apple's first rule wants them. The rule is therefore drawn into
            // that last 7.50 of the band instead of shortening the row with a
            // negative pad: the band reserves the height the song block needs
            // and carries the rule as an overlay, so the row height comes from
            // real spacing while the line still inks 21.30 down. An overlay
            // never clips its content and never sizes the parent, so the 7.50
            // it hangs past the band is simply drawn.
            Color.clear
                .frame(height: 14.80)
                .overlay(alignment: .top) {
                    fullDivider
                        .padding(.top, 21.30)
                }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    private var artwork: some View {
        Group {
            if let url = album.artworkURL {
                // real cover (local file or catalog URL)
                ArtworkView(url: url, size: 254, cornerRadius: 9)
            } else {
                // neutral placeholder (never the bundled debug art)
                RoundedRectangle(cornerRadius: 9)
                    .fill(Palette.controlBackground)
                    .frame(width: 254, height: 254)
                    .overlay(Image(systemName: "music.note")
                        .font(.system(size: 254 * 0.3))
                        .foregroundStyle(.white.opacity(0.4)))
                    .artworkOutline(size: 254, cornerRadius: 9)
            }
        }
        // Animated cover when Apple has one for this exact album (AnimatedCover.swift).
        .animatedCover(album: isPlaylist ? nil : album.title, artist: album.artists,
                       cornerRadius: 9, fetch: true)
        // trace 204,345 762x762 rx30 -> 254, rx 9
        // Same shadow as Now Playing's unpaused art (0.4, radius 30, y 10).
        .shadow(color: .black.opacity(0.4), radius: 30, y: 10)
        // DEBUG ONLY: triple-tap or long-press the art to snapshot the
        // window to Documents/snapshots/ (pulled over WiFi via devicectl).
        // Compiles out of Release; no gesture, no layout change there.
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

    // MARK: - sections

    /// One block of the song list (see AlbumSection.groups(of:)): headerless
    /// when flat, "Disc N" / "Unsorted" otherwise. Row dividers stop at the
    /// song-name edge; only the LAST divider of the LAST section stretches
    /// all the way to the left (trace note). Each SongRow carries its own
    /// bottom divider so the 19.67/19.33 gaps are exact.
    private func songSection(_ section: AlbumSection, isFirstSection: Bool = false, isLastSection: Bool) -> some View {
        Section {
            if let header = section.header {
                sectionHeader(header, songs: section.songs)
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
                    showSwipeTip: isFirstSection && index == 0)
            }
            .onMove(perform: onReorderSongs != nil
                ? { from, to in performMove(fromOffsets: from, toOffset: to) }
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
        .listRowInsets(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        // A section separator is drawn at the boundary between the album
        // header and this section even though every row here specifies its
        // own: on build 48 it inked a second rule 3.67 under the header's
        // (owner: "the top divider has 2"), carrying this section's row
        // separator geometry. Only the top edge is suppressed; the row
        // separators inside are the traced ones.
        .listSectionSeparator(.hidden, edges: .top)
    }
    /// the "Unsorted" section renders it identically). When a disc's rows
    /// mostly carry a DIFFERENT cover than the album header (multi-disc
    /// albums like 16*29 where each disc has its own art), the disc's own
    /// cover thumbnails next to its title — otherwise the header art is the
    /// disc's art and a second copy would just be noise.
    private func sectionHeader(_ title: String, songs: [Song]) -> some View {
        // gap divider(551) -> "Disc 1" box top(574) = 23
        HStack(spacing: 8) {
            if let discArt = Self.discThumbnail(for: songs, headerArt: album.artworkURL) {
                ArtworkView(url: discArt, size: 30)
                    .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
            }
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
            .listRowInsets(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden) // must be here too, or the SYSTEM
                                       // separator shows under "Disc N"
    }

    /// A disc's own cover for its section header: the modal artworkURL
    /// across the section's rows, when most rows agree on one AND it isn't
    /// the album header's art. Missing/deleted art reads as no art (nil),
    /// so the header falls back to text-only like everywhere else.
    private static func discThumbnail(for songs: [Song], headerArt: URL?) -> URL? {
        var counts: [URL: Int] = [:]
        for song in songs {
            guard let url = song.artworkURL else { continue }
            if url.isFileURL, !FileManager.default.fileExists(atPath: url.path) { continue }
            counts[url, default: 0] += 1
        }
        guard let (url, n) = counts.max(by: { $0.value < $1.value }),
              n * 2 >= max(songs.count, 1) else { return nil }
        if let headerArt, url == headerArt { return nil }
        return url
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
                     showSwipeTip: Bool = false) -> some View {
        // .titleLine, not .trailing: the dots ride the TITLE's centre line. A
        // two-line row used to be handled by a magic `lift` of 6.33 because its
        // cell is taller — the same arithmetic that breaks the moment a title
        // wraps, the text scales, or the cell height changes for any reason.
        // With the guide, the dots are placed from the title glyphs themselves.
        ZStack(alignment: Alignment(horizontal: .trailing, vertical: .titleLine)) {
            Button {
                if let backendIndex = song.backendIndex {
                    onSelectSong?(backendIndex)
                }
            } label: {
                SongRow(song: song, dividerStyle: dividerStyle,
                        isActive: isActive, isPlaying: activeIsPlaying,
                        trailingReserve: trailingReserve(for: song),
                        showSwipeTip: showSwipeTip)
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
                    rowActions(for: song)
                }
            }
            HStack(spacing: 0) {
                // Apple's offline disc: filled circle, arrow knocked out of
                // it, 12.5pt, left of the dots on the title's line.
                if isOfflineNow(song), !song.pending {
                    DownloadedTrackDisc()
                } else if !song.pending, let progress = rowDownloadProgress(song) {
                    RowDownloadRing(progress: progress)
                }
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
        .listRowInsets(EdgeInsets(top: 0, leading: 15, bottom: 0, trailing: 15))
        // The rule is the LIST's separator, tinted to the trace's #575656 and
        // inset to the title column: Apple's rule runs screen x=51.00-369.67.
        // BOTH guides resolve to a POSITION from the row's LEADING EDGE (which
        // here is the screen edge — the 15pt insets are inside it), not an
        // inset: returning 36 measured 36.00 on device, and `width - 5.33`
        // measured 384.67, i.e. 15pt wide of Apple's rule on both sides.
        // So: 51.00 and 369.67 for the indented rule, 0 and 390 for the last
        // row's full bleed.
        .listRowSeparator(.visible)
        .listRowSeparatorTint(Color(red: 87 / 255, green: 86 / 255, blue: 86 / 255))
        .alignmentGuide(.listRowSeparatorLeading) { _ in dividerStyle == .full ? 0 : 51 }
        .alignmentGuide(.listRowSeparatorTrailing) { d in
            dividerStyle == .full ? d.width : d.width - 20.33
        }
        .swipeToDelete(systemImage: "trash") {
            TrackSwipeTip().invalidate(reason: .actionPerformed)
            songPendingDeletion = song
        }
        // Monochrome row menus (setting-gated). Role-destructive entries
        // keep system red — role wins over tint.
        .plainMenuTint()
    }

    private func performMove(fromOffsets: IndexSet, toOffset: Int) {
        guard onReorderSongs != nil else { return }
        songs.move(fromOffsets: fromOffsets, toOffset: toOffset)
        let ids = songs.compactMap(\.sourceID)
        onReorderSongs?(ids)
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
            Button {
                favorites.toggle(songID: sourceID)
            } label: {
                Label(isFavorite ? "Unfavorite" : "Favorite",
                      systemImage: isFavorite ? "star.slash" : "star")
            }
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
                    Label("Download Offline", systemImage: "arrow.down.circle")
                }
            }
            if onEditSongTags != nil {
                Button {
                    onEditSongTags?(song)
                } label: {
                    Label("Edit Tags…", systemImage: "tag")
                }
            }
            if onShowSongInfo != nil {
                Button {
                    onShowSongInfo?(song)
                } label: {
                    Label("Track Info & Specs…", systemImage: "info.circle")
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
            Button {} label: { Label("Favorite", systemImage: "star") }.disabled(true)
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

    /// The album-detail backdrop: a neutral dark gray the cover only TINTS.
    ///
    /// Measured off the 2026-10-27 Apple Music reference (its cover is pure
    /// white): the page is 56,56,56 under the header easing to 45,45,45 from
    /// ~600pt down and holding there — flat and neutral, NOT black and NOT a
    /// colour wash. Two earlier attempts here got that wrong in opposite
    /// directions: blurring the artwork at full strength (0.55 over black)
    /// turned a white sleeve into a pale haze, and ramping the tint to solid
    /// black at 70% of the screen made the colour die exactly where the
    /// tracklist starts. So: base gray, the cover multiplied in dark and
    /// low so a white cover lands back on the base and a colourful one keeps
    /// its hue, then one gentle deepening toward the bottom with nothing
    /// that can read as an edge.
    private var ambientBackground: some View {
        ZStack {
            Color(red: 50 / 255, green: 50 / 255, blue: 50 / 255)
            if let url = album.artworkURL {
                ArtworkView(url: url, size: 420)
                    .blur(radius: 70)
                    // 1.8, not 1.4: a 70pt blur pulls most of the chroma out,
                    // so the tint needs the extra push to survive it.
                    .saturation(1.8)
                    // MULTIPLY, not a -0.55 brightness offset. The offset was
                    // absolute: it clamped every cover darker than 55% to
                    // pure black, which is why only a white cover (I AM
                    // MUSIC) ever showed a tint while MUSIC [V2] and Whole
                    // Lotta Red [V4] read as a black page. ×0.20 keeps the
                    // reference's own top-of-page 52 for white (255 → 51 at
                    // 0.45 over #323232) and lets a dark cover keep its
                    // colour as a ~#1E-#25 tint instead of dying at zero.
                    .colorMultiply(Color(white: 0.20))
                    .opacity(0.45)
                    // 420 * 2.6 = 1092pt: the blur has to over-scan the
                    // whole 852pt page. It used to be 420 * 1.4 = 588pt
                    // pinned to the TOP, so the tint ended exactly where
                    // the tracklist starts — the list looked like it was
                    // hiding the backdrop because the backdrop stopped
                    // there (owner device report, twice).
                    .scaleEffect(2.6)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
            } else {
                // Same 420pt floor the artwork gives this ZStack. An album
                // with NO cover had nothing that wide inside the page, so the
                // ZStack (and with it the list) collapsed to its content
                // width and centred: every row sat 15pt right and the first
                // rule ended 15pt short (004KT, 35.00-354.67 against
                // 20.00-369.67). Invisible; it only reserves the width.
                Color.clear
                    .frame(width: 420, height: 420)
            }
            // Deepening 52 -> 45, the reference's own ramp (flat from
            // ~600pt down, so the last stretch holds one value).
            LinearGradient(stops: [
                .init(color: .black.opacity(0.00), location: 0),
                .init(color: .black.opacity(0.10), location: 0.55),
                .init(color: .black.opacity(0.20), location: 1.0)
            ], startPoint: .top, endPoint: .bottom)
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

    private var fullDivider: some View {
        Rectangle()
            .fill(Color(red: 87 / 255, green: 86 / 255, blue: 86 / 255))
            .frame(height: 1)
            .padding(.horizontal, 20)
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
                        NavigationLink {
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
    private func trailingReserve(for song: Song) -> CGFloat {
        guard !song.pending else { return 0 }
        var w: CGFloat = 28
        if isOfflineNow(song) || rowDownloadProgress(song) != nil { w += 26 }
        if song.isDuplicate { w += 38 }
        return w
    }

    @ViewBuilder
    private func dotsMenu(for song: Song) -> some View {
        if !song.pending {
            Menu {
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
                        rowActions(for: song)
                    }
                }
                HStack(spacing: 0) {
                    if isOfflineNow(song), !song.pending {
                        DownloadedTrackDisc()
                    } else if !song.pending, let progress = rowDownloadProgress(song) {
                        RowDownloadRing(progress: progress)
                    }
                    dotsMenu(for: song)
                }
            }
            Rectangle()
                .fill(Color(red: 87 / 255, green: 86 / 255, blue: 86 / 255))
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

// MARK: - swipe action

/// Icon-only swipe action that is still a wide pill: iOS sizes the action from
/// its *title* (an image-only label collapses to a square / circle), so the
/// pill sizes from an invisible run of spaces with the glyph centred over
/// it (a Label hangs the icon off one side instead of centring it).
/// Watches the enclosing list cell's `isSwiped` flag — the same signal Apple
/// Music reads — so custom (hand-drawn) row content can react to a swipe. The
/// system fades its own separator layer during a swipe but not arbitrary row
/// content, so the trace divider needs this to fade like the real app.
private final class SwipeStateWatcher: @unchecked Sendable {
    static let shared = SwipeStateWatcher()
    private var entries: [UUID: (view: UIView, handler: (Bool) -> Void)] = [:]
    private var lastValue: [UUID: Bool] = [:]
    private var link: CADisplayLink?

    func add(_ view: UIView, handler: @escaping (Bool) -> Void) -> UUID {
        let id = UUID()
        entries[id] = (view, handler)
        if link == nil {
            let l = CADisplayLink(target: self, selector: #selector(tick))
            l.add(to: .main, forMode: .common)
            link = l
        }
        return id
    }

    func remove(_ id: UUID) {
        entries[id] = nil
        lastValue[id] = nil
        if entries.isEmpty { link?.invalidate(); link = nil }
    }

    @objc private func tick() {
        // CADisplayLink fires on the main run loop; hop onto the main actor for
        // the UIKit queries (indexPath(for:)/cellForItem(at:)).
        MainActor.assumeIsolated {
            for (id, entry) in entries {
                let swiped = SwipeStateWatcher.isSwipedContext(entry.view)
                if lastValue[id] != swiped {
                    lastValue[id] = swiped
                    entry.handler(swiped)
                }
            }
        }
    }

    /// True when this view's cell — or the cell directly below it — is swiped.
    /// Each row draws its own bottom divider, so the divider *above* a swiped
    /// row belongs to the previous row; both must fade for the row to read as
    /// a free-floating pill.
    @MainActor
    private static func isSwipedContext(_ view: UIView) -> Bool {
        guard let cell = view.enclosingListCell() else { return false }
        if cell.configurationState.isSwiped { return true }
        guard let collection = cell.enclosingCollectionView(),
              let indexPath = collection.indexPath(for: cell) else { return false }
        let below = IndexPath(item: indexPath.item + 1, section: indexPath.section)
        return collection.cellForItem(at: below)?.configurationState.isSwiped ?? false
    }
}

private extension UIView {
    func enclosingListCell() -> UICollectionViewCell? {
        var node: UIView? = self
        while let current = node {
            if let cell = current as? UICollectionViewCell { return cell }
            node = current.superview
        }
        return nil
    }

    func enclosingCollectionView() -> UICollectionView? {
        var node: UIView? = self
        while let current = node {
            if let collection = current as? UICollectionView { return collection }
            node = current.superview
        }
        return nil
    }
}

private struct SwipeStateReader: UIViewRepresentable {
    let onChange: (Bool) -> Void

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        context.coordinator.token = SwipeStateWatcher.shared.add(view, handler: onChange)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator {
        var token: UUID?
        deinit { if let token { SwipeStateWatcher.shared.remove(token) } }
    }
}

extension View {
    /// Native trailing swipe (default iOS 26 style): the row becomes a rounded
    /// pill and the action rides beside it. `allowsFullSwipe` stays default
    /// (true): a far swipe fires the handler, which raises the confirm
    /// dialog — the same flow playlists use — so nothing archives by
    /// accident. The glyph is always the trash can (albums move files to
    /// Documents/Archive, they never trash them — the icon is just the
    /// affordance).
    fileprivate func swipeToDelete(systemImage: String,
                                   _ handler: @escaping () -> Void) -> some View {
        swipeActions(edge: .trailing) {
            Button(role: .destructive, action: handler) {
                // Symmetric by construction: one glyph with even padding on
                // both sides, so the pill sizes from it and the trash sits
                // dead center (text-based spacers and Labels both hang the
                // icon off-center). Padding width ≈ the old half pill.
                Image(systemName: systemImage)
                    .padding(.horizontal, 14)
            }
        }
    }
}

// MARK: - subviews

private struct ActionPill: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            // Traced against the 2026-10-27 reference: the pill's whole ink
            // run (glyph + "Play") is 53pt wide and 16.67pt tall, which
            // lands at 18pt semibold — 20pt overshot it by ~2pt per glyph
            // (owner: "spacing and font size" on this row).
            // 17.5, not 18: the ink run measured 168.30-223.30 (55.00) against
            // the reference's 169.30-222.30 (53.00) — the glyph 13.70 vs
            // 13.40 and "Play" 33.00 vs 31.30 — so a centred 18pt block was
            // 1pt out on each side (owner: play button too far right).
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 17.3, weight: .semibold))
                Text(title)
                    .font(.system(size: 17.3, weight: .semibold))
            }
            .foregroundStyle(.black)
            .frame(width: 160, height: 48)
            .background(.white)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// The centre line of a row's TITLE, published by `SongRow` and consumed by
/// `row(for:)` so trailing controls ride the title instead of the cell. A
/// cell-centred control has to be told how much to move for a two-line row
/// (the old `lift`), which is exactly the assumption that breaks when the
/// title wraps or the text scales.
extension VerticalAlignment {
    private enum TitleLineID: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat {
            context[VerticalAlignment.center]
        }
    }
    static let titleLine = VerticalAlignment(TitleLineID.self)
}

private struct SongRow: View {
    let song: Song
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
                    if song.isMusicVideo {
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
                            // Publishes the title's centre so the row's dots can
                            // align to the line they belong to (see `row(for:)`).
                            // -0.34 is the line box vs INK centre: SF's line box
                            // sits half a pixel lower than the glyphs, and
                            // Apple centres its ellipsis on the ink. It is one
                            // font-metric constant for every row — unlike the
                            // per-row `lift` it replaced, it does not depend on
                            // whether the title wraps or how tall the cell is.
                            .alignmentGuide(.titleLine) {
                                $0[VerticalAlignment.center] - 0.34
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
                        .fill(ModSettings.themeRed)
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

/// Dark circular header action (shuffle / download / +): 48pt circle,
/// control-background fill, white glyph — the trace's side buttons.
private struct CircleActionButton: View {
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            // 19pt, not 17: the reference's shuffle glyph inks out at
            // 22.67 x 18.00pt against our 20.33 x 16.33pt at 17pt (same
            // 1.11x on both axes), so 17 left the glyph visibly small in
            // its 48pt circle.
            Image(systemName: icon)
                .font(.system(size: 19, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 48, height: 48)
                .background(Color(hex: 0x454545))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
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
                .presentationCompactAdaptation(.popover)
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
    .preferredColorScheme(.dark)
}

#Preview("Multi-disc") {
    NavigationStack {
        AlbumDetailView(album: .multiDiscSample)
    }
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
    }
}


/// Calls `onEnd` once the navigation transition that brought this view on
/// screen finishes (immediately when none is running). Reads the hosting
/// controller's `transitionCoordinator`, so it tracks the real animation,
/// interactive or not.
private struct TransitionEndProbe: UIViewRepresentable {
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
            // Next runloop turn: the push has begun by then, so its coordinator exists.
            DispatchQueue.main.async { [weak self] in
                guard let self, !self.fired else { return }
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

/// Track title as a plain UILabel: SF 16 white, up to 2 lines, with UIKit's
/// orphan "push-out" turned off so it wraps exactly like Apple Music's list.
private struct TrackTitleLabel: UIViewRepresentable {
    let text: String

    /// One line's height, measured the same way the label sizes itself.
    static let oneLineHeight: CGFloat = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
        label.text = "A"
        return label.sizeThatFits(CGSize(width: 1000, height: 1000)).height
    }()

    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16)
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

    func sizeThatFits(_ proposal: ProposedViewSize, uiView label: UILabel, context: Context) -> CGSize? {
        let width = proposal.width ?? .greatestFiniteMagnitude
        let fit = label.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude))
        return CGSize(width: min(fit.width, width), height: fit.height)
    }
}
