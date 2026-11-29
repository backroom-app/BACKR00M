import Combine
import SwiftUI
import TipKit
import UniformTypeIdentifiers

// Rebuilt from the Library tab trace (~/Downloads/Untitled.zip, 1170x2532 px
// @3x = 390x844 pt; pt = px / 3). System navigation bar (large title =
// the trace's "Libary Title (toolbar, default leading)" box); trailing
// ellipsis (plain, no circle). Profile picture removed — it opened the
// same Settings as the ellipsis. All tabs share this chrome (leading
// 34-bold title + trailing ellipsis); Search keeps its own search-drawer
// chrome per the trace instead.
// nav-row icons share ONE symbol size (22pt, fitted to their ~66px trace boxes)
// and are red; labels are white and left-aligned at x≈62pt (trace x=184-187px);
// each touch target is a 44pt square centered on the glyph.
//
// The "Albums" grid below the nav rows is LIVE: it shows the local library,
// populated from audio files the user drags into the app's own folder in the
// Files app (On My iPhone → Music), parsed from their real tags. Tap a tile
// to play the album.
// Carries the scroll-driven toolbar fade for the Library tab.
//
// Why an object instead of `@State var headerHidden` on LibraryView: a
// `@State` read inside `LibraryView.body` puts the whole body in the
// invalidation graph of the fade. Every flip (drag past the 4pt trigger and
// back) then re-evaluated `ForEach(library.recentAlbums)` and rebuilt every
// visible albumCell — a main-thread hitch right when the user is dragging.
// Nothing in the grid depends on the fade, so only the two toolbar items
// observe this object and only they re-render.
//
// `withAnimation` lives in `setHidden` so the transaction is created once,
// where the change originates, and the observing items inherit it.
//
// Main-actor only: every read and write happens from SwiftUI's main-thread
// body evaluation and scroll action, so `@unchecked Sendable` is sound for
// the same reason it is on `PopupBarMinimizationWatch` (PopupBar.swift).
final class LibraryChromeState: ObservableObject, @unchecked Sendable {
    /// ONE instance for the app, not a `@StateObject` owned by LibraryView.
    ///
    /// This is the difference between a fade and a stutter. `@StateObject`
    /// makes its OWNER subscribe to `objectWillChange`, so every chrome flip
    /// re-evaluated `LibraryView.body` — re-running `ForEach(recentAlbums)`
    /// and rebuilding every visible album cell. Measured on device: exactly
    /// one body eval + ~8 cell evals per threshold crossing, 500-1200ms of
    /// main-thread stall each, in both directions (scroll down past the top,
    /// scroll back up to it). Only the two toolbar items may observe this.
    ///
    /// A plain `let` to a shared instance gives the view stable identity
    /// without putting it in the invalidation graph.
    static let shared = LibraryChromeState()

    @Published private(set) var scrolledAway = false
    @Published private(set) var searchCovering = false

    var hidden: Bool { scrolledAway }

    func setSearchCovering(_ newValue: Bool) {
        guard newValue != searchCovering else { return }
        withAnimation(.easeOut(duration: 0.2)) { searchCovering = newValue }
    }

    func setHidden(_ newValue: Bool, duration: Double) {
        guard newValue != scrolledAway else { return }
        withAnimation(.easeOut(duration: duration)) { scrolledAway = newValue }
    }
}

/// Leading "Library" title. Isolated so the fade observation stops here
/// instead of reaching LibraryView.body.
private struct LibraryTitleItem: View {
    static let zoomID = "library-title"

    @ObservedObject var chrome: LibraryChromeState
    let title: String
    let fadeSeconds: Double
    let zoomGrid: AlbumZoomGrid

    var body: some View {
        SlidingPageTitle(swipe: .library, title: title)
            .albumZoomAnchor(id: Self.zoomID, in: zoomGrid)
            .opacity(chrome.hidden ? 0 : 1)
            .opacity(chrome.searchCovering ? 0 : 1)
            // Not strictly needed now that setHidden opens the transaction,
            // but harmless and keeps the fade correct if the value ever
            // arrives from a non-animated path.
            .animation(.easeOut(duration: fadeSeconds), value: chrome.hidden)
    }
}

private struct LibraryTitleScrollFade: ViewModifier {
    let chrome: LibraryChromeState
    let trigger: CGFloat
    let seconds: Double

    func body(content: Content) -> some View {
        content.onScrollGeometryChange(for: CGFloat.self) {
            $0.contentOffset.y + $0.contentInsets.top
        } action: { _, offset in
            chrome.setHidden(offset > trigger, duration: seconds)
        }
    }
}

@MainActor
final class LibraryAlbumsFeed: ObservableObject {
    private var subscription: AnyCancellable?

    init(library: MediaLibrary = .shared) {
        subscription = library.$albums
            .dropFirst()
            .sink { [weak self] _ in self?.objectWillChange.send() }
    }
}

private struct LibraryImportErrorText: View {
    @ObservedObject private var library = MediaLibrary.shared

    var body: some View {
        if let error = library.lastImportError {
            Text(error).font(.footnote).foregroundStyle(.orange)
        }
    }
}

struct LibraryView: View {
    // Music-style chrome: big leading "Library" + trailing buttons as plain
    // toolbar items; fixed-length fade fired by scroll start.
    @State private var libraryPage = 0
    @ObservedObject private var mod = ModSettings.shared
    // Timed chrome (matches Apple: fixed-length fade fired by scroll start —
    // a slow drag can't stretch it). Fast-attack easeOut so the fade reads
    // immediately (easeInOut's slow attack reads as holding then flipping).
    // Opacity-only, all elements share one curve. Layout never changes.
    //
    // This lives on `chrome`, NOT in `@State` here. It used to be
    // `@State var headerHidden`, read inside this body — so every scroll
    // flip (drag past the 4pt trigger, drag back) re-evaluated the whole
    // LibraryView body, which re-ran `ForEach(library.recentAlbums)` and
    // rebuilt every visible albumCell. That is the mid-scroll hitch the
    // toolbar show/hide caused: the hitches tracked the flip, not the
    // scroll. Only the two toolbar items observe `chrome`, so the grid is
    // now out of the invalidation graph entirely.
    /// NOT `@StateObject`: see `LibraryChromeState.shared`. A `@StateObject`
    /// here subscribes LibraryView to every fade flip, which is the stall.
    private let chrome = LibraryChromeState.shared
    @State private var albumPendingDeletion: LocalAlbum?
    @State private var pendingMerge: PendingAlbumMerge?
    private let fadeTriggerPts: CGFloat = 4
    private let fadeSeconds = 0.15
    private let pullSearchDistance: CGFloat = 60
    private let library = MediaLibrary.shared
    @StateObject private var albumsFeed = LibraryAlbumsFeed()
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.verticalSizeClass) private var vSize
    // ALBUM MENU: the grid cells get Apple's long-press album menu (play /
    // play next / play last / shuffle / playlist / share), so the view needs
    // the live player and the same deferred playlist-add sheet SearchView
    // uses.
    /// NOT observed: the Library body reads neither the player's published
    /// state nor the download jobs — the cells observe what they draw
    /// themselves (AlbumDownloadIcon). Observing them here rebuilt the whole
    /// grid and every tile on each playback/download change, which is exactly
    /// the scroll hitch that made the Library feel heavy.
    private let player = MusicBackend.shared.player
    private let downloader = OfflineDownloadManager.shared
    @State private var pendingAdd: PendingPlaylistAdd?
    /// REAL grid content width, measured on the LazyVGrid itself. UIScreen
    /// width is not it: landscape safe-area insets (~47pt/side) shrink the
    /// grid below the screen, and a screen-derived tile then overflowed its
    /// flexible column — the "albums overlap" in landscape. Zero until the
    /// first layout pass.
    @State private var gridWidth: CGFloat = 0
    @State private var zoomGrid = AlbumZoomGrid()

    var body: some View {
        return NavigationStack {
            SwipePager(count: 2, page: $libraryPage, dots: true, onSlide: { slide in
                PageTitleSwipe.library.follow(slide, title: Self.pageTitle)
            }) { index in
                if index == 0 {
                    libraryScroll
                } else {
                    BackendSettingsView(embedded: true)
                        .modifier(fadesTitle)
                }
            }
            .background(Color.black)
            .onChange(of: libraryPage) { chrome.setHidden(false, duration: fadeSeconds) }
            .modifier(LibraryJumpDestination())
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    Task { await library.refresh(forceScan: true) }
                }
            }
            .onOpenURL { url in
                guard url.isFileURL else { return }
                Task {
                    await library.importFiles(at: [url])
                    await library.refresh()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .usesToolbarBackgroundSetting()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    LibraryTitleItem(chrome: chrome, title: Self.pageTitle(libraryPage), fadeSeconds: fadeSeconds, zoomGrid: zoomGrid)
                }
                .sharedBackgroundVisibility(.hidden)
            }
            .albumDeleteAlerts($albumPendingDeletion)
            .albumMergeAlert($pendingMerge)
            .sheet(item: $pendingAdd) { add in
                AddToPlaylistSheet(items: add.items)
            }
            .task { await library.refresh() }
        }
        .tint(nil)
    }

    private static func pageTitle(_ index: Int) -> String { index == 0 ? "Library" : "Settings" }

    private var libraryScroll: some View {
        ScrollView {
            VStack(spacing: 0) {
                navRows
                albumsSection
            }
            .pullDownToOpen(distance: pullSearchDistance) { openSearch() }
        }
        .background(Color.black)
        .ignoresSafeArea(.keyboard)
        .modifier(fadesTitle)
    }

    private var fadesTitle: LibraryTitleScrollFade {
        LibraryTitleScrollFade(chrome: chrome, trigger: fadeTriggerPts, seconds: fadeSeconds)
    }

    // MARK: - nav rows (Playlists / Artists / Albums / Songs / Favorites)

    /// The five rows in the owner's order (Edit in the toolbar reorders them).
    @FileStorage("amr.libraryRowOrder.v1") private var rowOrderRaw = LibraryRow.defaultOrder
    @FileStorage("amr.albumSort.v1") private var albumSortRaw = AlbumSort.recentlyAdded.rawValue
    @FileStorage("amr.albumCustomOrder.v1") private var albumOrderRaw = "[]"
    @State private var editingAlbums = false
    @ObservedObject private var coverColors = CoverColors.shared
    private var albumSort: Binding<AlbumSortChoice> {
        Binding(get: { AlbumSortChoice(raw: albumSortRaw) }, set: { albumSortRaw = $0.raw })
    }
    private static let foldedAlbums = VersionedMemo<[LocalAlbum]>()
    private var shownAlbums: [LocalAlbum] {
        let folded = Self.foldedAlbums.value(version: LibraryState.shared.contentVersion) {
            AlbumVersions.folded(library.recentAlbums)
        }
        return AlbumOrder.arrange(folded, choice: albumSort.wrappedValue, saved: AlbumOrder.decode(albumOrderRaw))
    }
    private var rowOrder: [LibraryRow] { LibraryRow.order(from: rowOrderRaw) }

    private func openSearch() {
        let page = NavigationStack { SearchView().toolbar(.hidden, for: .navigationBar) }
            .tint(nil)
            .ignoresSafeArea(.keyboard)
        chrome.setSearchCovering(true)
        let found = zoomGrid.cover(id: LibraryTitleItem.zoomID, page: page, onClosing: {
            LibraryChromeState.shared.setSearchCovering(false)
        }) {
            LibraryChromeState.shared.setSearchCovering(false)
            TouchLog.log("search closed by \(SearchSession.takeCloseReason())")
        }
        TouchLog.log("search open zoom source found=\(found)")
        if !zoomGrid.canCover {
            chrome.setSearchCovering(false)
            KeyboardPeek.shared.cancel()
        }
    }

    @ViewBuilder
    private var navRows: some View {
        if editingAlbums {
            ReorderGrid(items: rowOrder, columns: [GridItem(.flexible(), spacing: 0)], spacing: 0,
                        onReorder: { rowOrderRaw = $0.joined(separator: ",") }) { row in
                navRowContent(icon: row.icon, label: row.title, reordering: true)
                    .background(Color.black)
            }
        } else {
            navLinks
        }
    }

    private var navLinks: some View {
        VStack(spacing: 0) {
            ForEach(rowOrder) { row in
                // Every row Apple Music's Library tab owns pushes a real list.
                NavigationLink {
                    switch row {
                    case .playlists: PlaylistsView()
                    case .artists: LibraryArtistsView()
                    case .albums: LibraryAlbumsView()
                    case .songs: LibrarySongsView()
                    case .favorites: FavoritesView()
                    }
                } label: {
                    navRowContent(icon: row.icon, label: row.title)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func navButton(icon: String, label: String) -> some View {
        Button(action: {}) {
            navRowContent(icon: icon, label: label)
        }
        .buttonStyle(.plain)
    }

    private func navRowContent(icon: String, label: String, withDivider: Bool = true, reordering: Bool = false) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                // ALL FIVE icons: 22pt regular (trace boxes ~66px @3x);
                // 44pt touch zone centered on the glyph
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundStyle(mod.accentColor)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                    .padding(.leading, 10) // glyph left edge lands x21
                // label LEFT-ALIGNED right after the icon (trace x62.33),
                // vertically CENTERED against the icon glyph: the label
                // box is a full 44pt-tall box (like the icon), so both
                // glyphs sit on the row's vertical center line
                Text(label)
                    .font(.system(size: 17))
                    .foregroundStyle(Color.white)
                    .frame(width: 160, height: 44, alignment: .leading)
                    .padding(.leading, 7)
                Spacer(minLength: 0)
                // arrow box 21x36 px = 7x12
                Image(systemName: reordering ? "line.3.horizontal" : "chevron.right")
                    .font(.system(size: 13.66, weight: .semibold))
                    .foregroundStyle(Palette.secondaryText)
                    .frame(width: 7, height: 12)
                    .offset(y: 1.0 / 3.0) // trace: glyph sits 1px (1/3pt) below the 12pt box centre
                    .padding(.trailing, 23.67) // arrow right edge 367.33pt
            }
            .frame(height: 51) // 52pt row pitch incl. 1pt divider
            if withDivider {
                // divider: 1pt (42,42,43)=#2A2A2B, x61 -> 374 (w313)
                Rectangle()
                    .fill(Palette.separator)
                    .frame(height: 1)
                    .padding(.leading, 61)
                    .padding(.trailing, 16)
            }
        }
    }

    // MARK: - Albums (local library)

    private var albumsSection: some View {
        VStack(spacing: 0) {
            // gap Downloads divider(361) -> header box top(391) = 30
            LibraryAlbumsHeader(choice: albumSort, editing: $editingAlbums,
                                onBeginEditing: { albumOrderRaw = AlbumOrder.encode(shownAlbums.map(\.id)); albumSortRaw = AlbumSort.custom.rawValue },
                                onReload: { Task { await library.refresh(forceScan: true) } })
            .padding(.top, 25.0)
            .padding(.horizontal, 20.0)

            if library.albums.isEmpty {
                emptyAlbumsHint
            } else if editingAlbums {
                ReorderGrid(items: shownAlbums, columns: gridColumns, spacing: MediaGrid.gap,
                                 onReorder: { albumOrderRaw = AlbumOrder.encode($0) },
                                 onMerge: { dragged, into in pendingMerge = PendingAlbumMerge(dragged: dragged, into: into) }) { album in
                    albumCell(album)
                }
                .padding(.top, 13.0)
                .padding(.horizontal, 20.0)
            } else {
                LazyVGrid(columns: gridColumns, spacing: MediaGrid.gap) {
                    ForEach(shownAlbums) { album in
                        albumCell(album, zoom: zoomGrid)
                            .logsTileLifecycle(album.title)
                        // UI lift, not an image card: no custom preview (the
                        // platter rounds it like a photo). The lift silhouette
                        // is squared so the art's top corners read square.
                        .contentShape(.contextMenuPreview, Rectangle())
                        .contextMenu {
                            LocalAlbumMenu(album: album, onAddToPlaylist: presentAddToPlaylist,
                                           onDelete: { albumPendingDeletion = $0 })
                        }
                        .plainMenuTint()
                    }
                }
                // Measured BEFORE the padding modifiers: this reports the grid
                // content width the flexible columns actually divide up.
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { gridWidth = $0 }
                .padding(.top, 13.0)
                .padding(.horizontal, 20.0)
            }
        }
        .albumZoomProbe(zoomGrid)
        .task(id: LibraryState.shared.contentVersion) { coverColors.warm(shownAlbums.map(\.artworkURL)) }
    }

    private var emptyAlbumsHint: some View {
        VStack(spacing: 6) {
            Text("No music yet")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white.opacity(0.55))
            Text("In the Files app, open On My iPhone → Music and drag your audio files into that folder.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            LibraryImportErrorText()
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
        .padding(.horizontal, 32)
    }

    /// Albums grid density from Settings (2, 3 or 4 columns). Landscape
    /// (compact height) doubles it (cap 6). Labels follow tile size:
    /// landscape 4-wide tiles are ~190pt and keep names; portrait 4-wide
    /// ~78pt tiles keep mini names too.
    private var gridColumnCount: Int { [2, 3, 4].contains(mod.libraryGridColumns) ? mod.libraryGridColumns : 2 }
    private var effectiveColumnCount: Int {
        vSize == .compact ? min(gridColumnCount * 2, 6) : gridColumnCount
    }
    private var gridColumns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: MediaGrid.gap, alignment: .topLeading),
            count: effectiveColumnCount
        )
    }
    private var albumCellWidth: CGFloat {
        // Measure the grid, never the screen: the columns are `.flexible()`, so
        // the tile must be exactly the width SwiftUI hands the column. The
        // screen fallback only covers the first pass (gridWidth == 0).
        let spacing = MediaGrid.gap * CGFloat(effectiveColumnCount - 1)
        let available = gridWidth > 1 ? gridWidth : (UIScreen.main.bounds.width - 40.0)
        return (available - spacing) / CGFloat(effectiveColumnCount)
    }

    private func albumCell(_ album: LocalAlbum, zoom: AlbumZoomGrid? = nil) -> some View {
        // 4-column portrait tiles (~78pt) keep mini names; hide only below 70pt.
        LibraryAlbumCell(album: album, width: albumCellWidth, showLabels: albumCellWidth >= 70, zoom: zoom)
    }

    // MARK: - Album cell context menu (long-press)

    /// Play (or shuffle-play) an album's tracks in order — same semantics as
    /// the album view's own start (shuffle reorders the queue, then a random
    /// first track lands).
    private func start(_ tracks: [MediaItem], shuffled: Bool) {
        StartPlayback.album(tracks, shuffled: shuffled)
    }

    /// Presenting a sheet from inside a `.contextMenu` action is unreliable
    /// on iOS — the menu's own dismissal cancels same-tick presentation.
    /// Deferring to the next runloop lets the menu finish dismissing first
    /// (same workaround as SearchView.presentAddToPlaylist).
    private func presentAddToPlaylist(_ items: [MediaItem]) {
        DispatchQueue.main.async {
            pendingAdd = PendingPlaylistAdd(items: items)
        }
    }
}


/// The Library tab's five rows (owner: reorderable from the toolbar's Edit).
enum LibraryRow: String, CaseIterable, Identifiable {
    case playlists, artists, albums, songs, favorites
    var id: String { rawValue }
    static let defaultOrder = allCases.map(\.rawValue).joined(separator: ",")
    /// Stored order, healed: unknown keys dropped, missing rows appended.
    static func order(from raw: String) -> [LibraryRow] {
        var rows: [LibraryRow] = []
        for key in raw.split(separator: ",") {
            if let row = LibraryRow(rawValue: String(key)), !rows.contains(row) { rows.append(row) }
        }
        return rows + allCases.filter { !rows.contains($0) }
    }
    var title: String {
        switch self {
        case .playlists: "Playlists"
        case .artists: "Artists"
        case .albums: "Albums"
        case .songs: "Songs"
        case .favorites: "Favorites"
        }
    }
    var icon: String {
        switch self {
        case .playlists: "music.note.list"
        case .artists: "music.mic"
        case .albums: "square.stack"
        case .songs: "music.note"
        case .favorites: "star"
        }
    }
}
