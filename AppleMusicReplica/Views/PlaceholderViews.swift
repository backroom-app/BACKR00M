import SwiftUI
import TipKit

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
// the same reason it is on `PopupBarMinimizationWatch` (ContentView.swift).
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

    @Published private(set) var hidden = false

    func setHidden(_ newValue: Bool, duration: Double) {
        guard newValue != hidden else { return }
        withAnimation(.easeOut(duration: duration)) { hidden = newValue }
    }
}

/// Leading "Library" title. Isolated so the fade observation stops here
/// instead of reaching LibraryView.body.
private struct LibraryTitleItem: View {
    @ObservedObject var chrome: LibraryChromeState
    let fadeSeconds: Double

    var body: some View {
        Text("Library")
            .font(.system(size: 34, weight: .bold))
            .foregroundStyle(.white)
            .fixedSize()
            .opacity(chrome.hidden ? 0 : 1)
            // Not strictly needed now that setHidden opens the transaction,
            // but harmless and keeps the fade correct if the value ever
            // arrives from a non-animated path.
            .animation(.easeOut(duration: fadeSeconds), value: chrome.hidden)
    }
}

/// Trailing ellipsis. Same isolation as the title.
private struct LibraryTrailingItem: View {
    @ObservedObject var chrome: LibraryChromeState
    let fadeSeconds: Double
    let openSettings: () -> Void

    var body: some View {
        Button {
            openSettings()
        } label: {
            Image(systemName: "ellipsis")
        }
        .circularEllipsisChrome()
        .opacity(chrome.hidden ? 0 : 1)
        .animation(.easeOut(duration: fadeSeconds), value: chrome.hidden)
    }
}

struct LibraryView: View {
    // Music-style chrome: big leading "Library" + trailing buttons as plain
    // toolbar items; fixed-length fade fired by scroll start.
    @State private var showSettings = false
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
    private let fadeTriggerPts: CGFloat = 4
    private let fadeSeconds = 0.15
    @StateObject private var library = MediaLibrary.shared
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
    // GEOMETRY: library album → album view zoom transition. The grid cell is
    // the matched source; the pushed LocalAlbumView carries the zoom
    // navigation transition, so the tile grows into the album header instead
    // of a plain push slide.
    @Namespace private var zoomNS

    var body: some View {
        return NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    navRows
                    albumsSection
                }
            }
            .background(Color.black)
            // Files-app folder drops happen while the app is backgrounded or
            // the Files sheet is up — rescan every time we come back to the
            // foreground (cheap: reads tags of new files only when seen).
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    // Returning from Files: pick up anything newly dropped.
                    Task { await library.refresh(forceScan: true) }
                }
            }
            // "Open in Music" from Files/Share sheet:
            .onOpenURL { url in
                guard url.isFileURL else { return } // sideshow:// links are sign-in, handled in ContentView
                Task {
                    await library.importFiles(at: [url])
                    await library.refresh()
                }
            }
            // Fixed-length fade fired by scroll start: identical every time, at
            // any drag speed. Fast-attack easeOut reads from the first frame.
            // Opacity-only: Apple mid-fade ghosts stay crisp-edged (no blur).
            // No full-width bar ever (Apple: pure black behind title, glass
            // lives only in the two trailing circles). Trailing items use the
            // system default background (separate circles, fading with content).
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            // Constant, NOT `scrolledDown: headerHidden`: with hideScrollBlur
            // already true the first branch wins either way, so passing the
            // scroll state only changed the modifier's stored value — which
            // made SwiftUI tear down and re-apply toolbarBackgroundVisibility
            // and the scroll-edge effect on every hide/show flip. That was
            // one of the two chrome animations landing in the same frame.
            .usesToolbarBackgroundSetting(hideScrollBlur: true)   // layer 2: the shared glass
            .onScrollGeometryChange(for: CGFloat.self) {
                $0.contentOffset.y + $0.contentInsets.top
            } action: { _, offset in
                let hidden = offset > fadeTriggerPts
                // Animated (not just the chrome above): the title/3-dot
                // carry their own explicit animation, and this transaction
                // is what cross-fades the iOS 27 edge effect instead of
                // popping it.
                //
                // Assigning through the object invalidates only the two
                // toolbar item subviews that OBSERVE it. This body holds a
                // plain `let` reference, not a `@StateObject`: a `@StateObject`
                // owner is itself subscribed to `objectWillChange`, so every
                // fade flip re-ran this body and rebuilt all the album cells
                // (measured: one body eval + ~8 cell evals per threshold
                // crossing, 500-1200ms of main-thread stall in each
                // direction — the top-of-Library scroll lag).
                chrome.setHidden(hidden, duration: fadeSeconds)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    LibraryTitleItem(chrome: chrome, fadeSeconds: fadeSeconds)
                }
                // Title keeps its own hidden background (unchanged).
                .sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Edit") { showRowEditor = true }
                        .opacity(chrome.hidden ? 0 : 1)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    LibraryTrailingItem(chrome: chrome, fadeSeconds: fadeSeconds) {
                        showSettings = true
                    }
                }
                // The ellipsis draws its own circular glass (see
                // ToolbarChrome.swift), so the system shared background —
                // which is a pill — must always be off. The fade on scroll
                // is carried by the item's own opacity above.
                .sharedBackgroundVisibility(.hidden)
            }
            .sheet(isPresented: $showSettings) {
                BackendSettingsView()
            }
            .sheet(isPresented: $showRowEditor) {
                LibraryRowEditor(orderRaw: $rowOrderRaw)
            }
            #if DEBUG
            .task { if ProcessInfo.processInfo.environment["AMR_SHOW"] == "libedit" { showRowEditor = true } }
            #endif
            .albumDeleteAlerts($albumPendingDeletion)
            .sheet(item: $pendingAdd) { add in
                AddToPlaylistSheet(items: add.items)
            }
            .task { await library.refresh() }
        }
    }

    // MARK: - nav rows (Playlists / Artists / Albums / Songs / Favorites)

    /// The five rows in the owner's order (Edit in the toolbar reorders them).
    @AppStorage("amr.libraryRowOrder.v1") private var rowOrderRaw = LibraryRow.defaultOrder
    private var rowOrder: [LibraryRow] { LibraryRow.order(from: rowOrderRaw) }
    @State private var showRowEditor = false

    private var navRows: some View {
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

    private func navRowContent(icon: String, label: String, withDivider: Bool = true) -> some View {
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
                Image(systemName: "chevron.right")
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
            HStack {
                Text("Recently Added")
                    .font(.system(size: 22, weight: .semibold))
                    .tracking(0) // box 466x48 = 155.33x16
                    .foregroundStyle(.white)
                Spacer()
                // No scan spinner: the library is already on screen from the
                // cached snapshot, so a progress control in the header only
                // announced work nobody asked to watch (Apple shows none).
            }
            .padding(.top, 25.0)
            .padding(.horizontal, 20.0)

            if library.albums.isEmpty {
                emptyAlbumsHint
            } else {
                LazyVGrid(columns: gridColumns, spacing: 12) {
                    ForEach(library.recentAlbums) { album in
                        NavigationLink {
                            LocalAlbumView(album: album)
                                .navigationTransition(.zoom(sourceID: album.id, in: zoomNS))
                        } label: {
                            albumCell(album)
                                .matchedTransitionSource(id: album.id, in: zoomNS)
                        }
                        .buttonStyle(.plain)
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
            if let error = library.lastImportError {
                Text(error).font(.footnote).foregroundStyle(.orange)
            }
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
            repeating: GridItem(.flexible(), spacing: 12, alignment: .leading),
            count: effectiveColumnCount
        )
    }
    private var albumCellWidth: CGFloat {
        // Measure the grid, never the screen: the columns are `.flexible()`, so
        // the tile must be exactly the width SwiftUI hands the column. The
        // screen fallback only covers the first pass (gridWidth == 0).
        let spacing = 12.0 * CGFloat(effectiveColumnCount - 1)
        let available = gridWidth > 1 ? gridWidth : (UIScreen.main.bounds.width - 40.0)
        return (available - spacing) / CGFloat(effectiveColumnCount)
    }

    private func albumCell(_ album: LocalAlbum) -> some View {
        // 4-column portrait tiles (~78pt) keep mini names; hide only below 70pt.
        LibraryAlbumCell(album: album, width: albumCellWidth, showLabels: albumCellWidth >= 70)
    }

    // MARK: - Album cell context menu (long-press)

    /// Play (or shuffle-play) an album's tracks in order — same semantics as
    /// the album view's own start (shuffle reorders the queue, then a random
    /// first track lands).
    private func start(_ tracks: [MediaItem], shuffled: Bool) {
        guard !tracks.isEmpty else { return }
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<tracks.count) : 0
        Task { try? await player.play(tracks[first], queue: tracks) }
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

// MARK: - Home / stats.fm (RadioView hosts the in-app stats.fm Listening Stats dashboard)

/// Stats toolbar fade state — same pattern as `LibraryChromeState`: a shared
/// object only the toolbar observes (a parent @State doesn't reliably reach
/// toolbar content, which is why the fade never ran).
final class StatsChromeState: ObservableObject, @unchecked Sendable {
    static let shared = StatsChromeState()
    @Published private(set) var hidden = false
    func setHidden(_ newValue: Bool) {
        guard newValue != hidden else { return }
        withAnimation(.easeOut(duration: 0.15)) { hidden = newValue }
    }
}

/// Title swipe, Now Playing style: the current title rides the finger and
/// the incoming one follows beside it. Observed only by the title item, so a
/// drag never re-renders the toolbar.
final class StatsSwipeState: ObservableObject, @unchecked Sendable {
    static let shared = StatsSwipeState()
    /// -1...1: fraction of a full page swipe (negative = toward next).
    @Published var progress: CGFloat = 0
    @Published var neighborTitle: String?
    /// Screen width, so titles travel edge to edge like the pages do.
    var pageWidth: CGFloat = 390
}

/// Stats toolbar items, built exactly like Library's: each item is a small
/// VIEW that observes the fade state itself (a ToolbarContent observing it
/// never re-rendered the items, so nothing faded).
private struct StatsTitleItem: View {
    @ObservedObject var swipe = StatsSwipeState.shared
    let title: String
    let hidden: Bool
    /// The title's own screen x, so the edge fades sit on the screen edges.
    @State private var originX: CGFloat = 16
    private static let edgeFade: CGFloat = 28

    var body: some View {
        // Travel = from here to the right screen edge: the incoming title
        // enters from the edge (under the toolbar glass), not mid-screen.
        let travel = swipe.pageWidth - originX
        let x = swipe.progress * travel
        // The edge fades show only while swiping: at rest the left one dimmed the
        // title's first letters (owner). Full width, ramping in over 10% of a swipe.
        let edge = Color.black.opacity(1 - min(1, Double(abs(swipe.progress)) * 10))
        ZStack(alignment: .leading) {
            titleText(title)
                // Onboarding: points at the page title (on the page body it covered the bars).
                .popoverTip(hidden ? nil : StatsSwipeTip(), arrowEdge: .top)
                .offset(x: x)
            if let neighbor = swipe.neighborTitle, swipe.progress != 0 {
                titleText(neighbor).offset(x: x + (swipe.progress < 0 ? travel : -travel))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Soft fades at BOTH screen edges (Now Playing's text window), drawn
        // in screen space so text never hard-cuts at the item's bounds.
        .mask(alignment: .leading) {
            HStack(spacing: 0) {
                LinearGradient(colors: [edge, .black], startPoint: .leading, endPoint: .trailing)
                    .frame(width: Self.edgeFade)
                Color.black
                LinearGradient(colors: [.black, edge], startPoint: .leading, endPoint: .trailing)
                    .frame(width: Self.edgeFade)
            }
            .frame(width: swipe.pageWidth)
            .offset(x: -originX)
        }
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minX } action: { originX = $0 }
        .transaction(value: title) { $0.animation = nil } // page switch: instant
        .opacity(hidden ? 0 : 1)
        .animation(.easeOut(duration: 0.15), value: hidden)
    }

    private func titleText(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 34, weight: .bold))
            .foregroundStyle(.white)
            .fixedSize()
    }
}

/// System toolbar items (iOS groups share + more into its own pill with its
/// own spacing). `hidden` comes from RadioView, which observes the chrome, so
/// the pill's glass hides together with the icons.
private struct StatsToolbar: ToolbarContent {
    let title: String
    let hidden: Bool
    let share: () -> Void
    let openSettings: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            StatsTitleItem(title: title, hidden: hidden)
        }
        .sharedBackgroundVisibility(.hidden)
        ToolbarItemGroup(placement: .topBarTrailing) {
            // Plain symbols: iOS sizes and spaces them itself (custom label
            // views threw the pill's padding off).
            Button(action: share) { Image(systemName: "square.and.arrow.up").foregroundStyle(.white) }
                .accessibilityLabel("Share Stats")
                .tint(.white)
                .opacity(hidden ? 0 : 1)
            Button(action: openSettings) { Image(systemName: "ellipsis").foregroundStyle(.white) }
                .accessibilityLabel("Settings")
                .tint(.white)
                .opacity(hidden ? 0 : 1)
        }
        .sharedBackgroundVisibility(hidden ? .hidden : .visible)
        // Tab tint is red; these stay white.
    }
}

struct RadioView: View {
    @State private var showSettings = false
    @ObservedObject private var history = PlayHistoryStore.shared
    @ObservedObject private var library = MediaLibrary.shared
    /// Swipeable pages: totals + recent first, then artists / albums / songs.
    private enum Page: String, CaseIterable, Hashable {
        case overview, artists, albums, songs
    }
    /// The List ↔ Grid switcher on the ranked pages — the same plain
    /// segmented control the search scope switcher uses.
    private enum PageLayout: String, CaseIterable, Identifiable {
        case list = "List"
        case grid = "Grid"

        var id: String { rawValue }
    }

    @State private var page: Page = .overview
    @State private var window: PlayHistoryStore.StatsWindow = .months1
    @State private var artistsLayout: PageLayout = .grid
    @State private var albumsLayout: PageLayout = .grid
    @State private var songsLayout: PageLayout = .list
    @State private var pendingAdd: PendingPlaylistAdd?
    @State private var goToAlbum: LocalAlbum?
    @State private var showGoToAlbum = false
    /// Toolbar fade, shared by all four pages (only the visible page
    /// scrolls). Lives on StatsChromeState so only the toolbar re-renders.
    /// Observed here only so the system pill's glass can hide with the fade
    /// (toolbar items alone can't reach it). Stats is light enough for this.
    @ObservedObject private var chrome = StatsChromeState.shared
    private func setToolbarScrolled(_ down: Bool) {
        StatsChromeState.shared.setHidden(down)
    }
    @ObservedObject private var mod = ModSettings.shared
    /// Horizontal page swipe: the page follows the finger, then slides out
    /// and the neighbour slides in. Only clearly horizontal drags count, so
    /// vertical scrolling is untouched.
    @State private var dragX: CGFloat = 0
    @State private var pageWidth: CGFloat = 390
    @State private var swipeIsHorizontal: Bool?

    @State private var armed = false
    private let armHaptic = UIImpactFeedbackGenerator(style: .rigid)

    /// Publishes the drag to the title (fraction of a page) and its neighbour.
    private func syncTitle() {
        let swipe = StatsSwipeState.shared
        swipe.neighborTitle = neighborPage.map(title(of:))
        swipe.progress = pageWidth > 0 ? max(-1, min(1, dragX / pageWidth)) : 0
    }

    /// The page a finished swipe is sliding to, until its slide completes.
    @State private var pendingPage: Page?
    /// Where a caught slide was when the finger landed: the drag continues from
    /// there, so the page can be pushed on or pulled back (owner: "catch a swipe").
    @State private var dragBase: CGFloat = 0
    @State private var slideStart = Date.distantPast
    @State private var slideDirection: CGFloat = 0
    /// This drag caught a sliding page; its finger direction decides the landing.
    @State private var caught = false
    /// The neighbour kept on screen while a page slides back: dragX's target is
    /// already 0 then, which would drop it (it faded out instead of moving, owner).
    @State private var heldNeighbor: Page?
    @State private var heldSide: CGFloat = 0
    @State private var rawDx: CGFloat = 0

    private func swipeChanged(_ dx: CGFloat) {
        if swipeIsHorizontal == nil {
            swipeIsHorizontal = true
            armHaptic.prepare()
            dragBase = 0
            caught = pendingPage != nil
            heldNeighbor = nil
            // Caught mid-slide: stop the page where it is (estimated from the
            // spring's progress) and let this drag carry on from there, either way.
            if pendingPage != nil {
                pendingPage = nil   // its completion must not land the page now
                let t = Date().timeIntervalSince(slideStart)
                let travelled = 1 - exp(-t * 18)   // ~ the 0.2s spring's progress
                dragBase = slideDirection * pageWidth * CGFloat(min(1, travelled))
            }
        }
        rawDx = dx
        let dx = dragBase + dx
        let pages = Page.allCases
        let index = pages.firstIndex(of: page) ?? 0
        let canMove = dx < 0 ? index < pages.count - 1 : index > 0
        // Edge pages resist (rubber band) instead of moving freely.
        dragX = canMove ? dx : dx / 4
        // Now Playing's skip semantics: the haptic marks the point where
        // letting go commits; backing off below 60% disarms.
        // 15% of the width (was 25%: short swipes needed too much force).
        let armAt = pageWidth * 0.15
        if canMove, !armed, abs(dx) >= armAt {
            armed = true
            armHaptic.impactOccurred()
        } else if armed, abs(dx) < armAt * 0.6 {
            armed = false
        }
        syncTitle()
    }

    private func swipeEnded() {
        defer { swipeIsHorizontal = nil; armed = false; caught = false }
        if armed { StatsSwipeTip().invalidate(reason: .actionPerformed) }
        let pages = Page.allCases
        let index = pages.firstIndex(of: page) ?? 0
        // A caught page goes back if the finger moved against its slide
        // (owner: "cant pull it back"); otherwise it carries on.
        let target = caught
            ? (rawDx * slideDirection < -8 ? index : index + (slideDirection < 0 ? 1 : -1))
            : (armed ? index + (dragX < 0 ? 1 : -1) : index)
        guard target != index, pages.indices.contains(target) else {
            heldNeighbor = neighborPage
            heldSide = dragX < 0 ? 1 : -1
            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                dragX = 0
                StatsSwipeState.shared.progress = 0
            } completion: {
                if dragX == 0 { heldNeighbor = nil }
            }
            return
        }
        let direction: CGFloat = target > index ? -1 : 1
        pendingPage = pages[target]
        slideStart = Date()
        slideDirection = direction
        // Slide until the neighbour sits exactly in place, then make it the
        // page — no second slide-in.
        withAnimation(.spring(response: 0.2, dampingFraction: 0.9)) {
            dragX = direction * pageWidth
            StatsSwipeState.shared.progress = direction
        } completion: {
            // A newer swipe already landed this page (see swipeChanged).
            guard pendingPage == pages[target] else { return }
            pendingPage = nil
            var instant = Transaction(); instant.disablesAnimations = true
            withTransaction(instant) {
                page = pages[target]
                dragX = 0
                StatsSwipeState.shared.progress = 0
                StatsSwipeState.shared.neighborTitle = nil
            }
            StatsChromeState.shared.setHidden(false) // new page opens at its top
        }
    }

    /// The page beside the current one in the drag's direction, if any.
    private var neighborPage: Page? {
        guard dragX != 0 else { return nil }
        let pages = Page.allCases
        let index = (pages.firstIndex(of: page) ?? 0) + (dragX < 0 ? 1 : -1)
        return pages.indices.contains(index) ? pages[index] : nil
    }

    private func title(of page: Page) -> String {
        switch page {
        case .overview: "Stats"
        case .artists: "Artists"
        case .albums: "Albums"
        case .songs: "Songs"
        }
    }

    @ViewBuilder
    private func currentPage(_ summary: PlayHistoryStore.StatsSummary, _ page: Page) -> some View {
        switch page {
        case .overview: overviewPage(summary)
        case .artists: artistsPage(summary)
        case .albums: albumsPage(summary)
        case .songs: songsPage(summary)
        }
    }

    private var pageTitle: String {
        switch page {
        case .overview: "Stats"
        case .artists: "Artists"
        case .albums: "Albums"
        case .songs: "Songs"
        }
    }

    var body: some View {
        // Ranked pages always order by scrobbles (most-played first).
        let summary = history.stats(in: window, sortBy: .streams)
        return NavigationStack {
            // A REGULAR scroll view, like Library. The paged TabView hid
            // each page's scroll view from iOS (no tab-bar minimize, no
            // toolbar fade, safe-area hacks, black band under the bar). Now
            // one page shows at a time and a horizontal swipe changes it.
            ZStack {
                ScrollView(showsIndicators: false) {
                    currentPage(summary, page)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .id(page) // each page is its own scroll position, opening at the top
                // On the scroll view ITSELF: attached to a view inside it, this
                // watched nothing (that's why the toolbar never faded).
                .onScrollGeometryChange(for: CGFloat.self) {
                    $0.contentOffset.y + $0.contentInsets.top
                } action: { _, offset in setToolbarScrolled(offset > 4) }
                .offset(x: dragX)
                // The neighbour rides beside it during a drag (both lists
                // visible), at its own top — exactly where it lands.
                if let neighbor = neighborPage ?? heldNeighbor {
                    let side: CGFloat = dragX == 0 ? heldSide : (dragX < 0 ? 1 : -1)
                    ScrollView(showsIndicators: false) {
                        currentPage(summary, neighbor)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .id("neighbor-\(neighbor.rawValue)")
                    .scrollDisabled(true)
                    .allowsHitTesting(false)
                    .offset(x: dragX + side * pageWidth)
                    .transition(.identity)
                }
            }
            // UIKit pan, like Now Playing's skip swipe: begins only for a
            // horizontal drag and then CANCELS the touch in the rows (no
            // accidental taps); a vertical drag makes it fail at once, so the
            // scroll view keeps vertical scrolling.
            .gesture(HorizontalPageSwipe(onChanged: swipeChanged, onEnded: swipeEnded))
            .overlay { StatsPageDots(count: Page.allCases.count,
                                     index: Page.allCases.firstIndex(of: pendingPage ?? page) ?? 0) }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: {
                pageWidth = $0
                StatsSwipeState.shared.pageWidth = $0
            }
            .background(Color.black.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                StatsToolbar(title: pageTitle, hidden: chrome.hidden,
                             share: { exportStatsCard(summary) },
                             openSettings: { showSettings = true })
            }
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .usesToolbarBackgroundSetting(hideScrollBlur: true)
            .sheet(item: $pendingAdd) { add in
                AddToPlaylistSheet(items: add.items)
            }
            .navigationDestination(isPresented: $showGoToAlbum) {
                if let album = goToAlbum {
                    LocalAlbumView(album: album)
                }
            }
            .navigationDestination(for: String.self) { artistName in
                LocalArtistCatalogView(artistName: artistName)
            }
            .sheet(isPresented: $showSettings) {
                BackendSettingsView()
            }
        }
    }

    /// The period switcher trailing each ranked page's layout control: a
    /// compact pill showing the current range (7D…All) whose menu lists all
    /// six ranges with a checkmark on the active one.
    private var periodMenu: some View {
        Menu {
            Picker("Period", selection: $window) {
                ForEach(PlayHistoryStore.StatsWindow.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
        } label: {
            HStack(spacing: 4) {
                Text(window.shortLabel)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(ModSettings.storedAccent()) // pure accent, no opacity (owner)
            }
            .padding(.horizontal, 12)
            // Same height and fill as the List/Grid switcher beside it (measured: 32pt, 28,28,31).
            .frame(height: 32)
            .background(
                Capsule()   // a pill (owner), not a rounded rectangle
                    .fill(Color(uiColor: .tertiarySystemFill))
            )
        }
    }

    /// Ranked-page header: the two headline numbers (Scrobbles + the page's
    /// unit) above a row with the List/Grid segmented control and the
    /// period menu trailing it.
    private func rankedHeader(scrobbles: Int,
                              unitCount: Int,
                              unitName: String,
                              layout: Binding<PageLayout>) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 28) {
                headerStat(value: "\(scrobbles)", label: "Scrobbles")
                headerStat(value: "\(unitCount)", label: unitName)
            }
            HStack(spacing: 10) {
                Picker("Layout", selection: layout) {
                    ForEach(PageLayout.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                periodMenu
            }
        }
        .padding(.horizontal, 20)
    }

    private func headerStat(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
    }

    /// Search's row chevron, local copy — `chevron()` itself is private to
    /// SearchView.
    private func statsChevron() -> some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Color(white: 0.50))
    }

    /// Just the artist: Stats only ever lists songs here, so a "Song ·" kind
    /// prefix (Search's wording) said nothing (owner).
    private func songSubtitle(_ track: MediaItem) -> String {
        track.artistName.isEmpty ? "" : track.displayArtist
    }

    /// "35 mins ago" / "3 hours ago" / "13 Oct 5:14 PM" — relative while
    /// it is fresh, then a yearless stamp.
    private func relativePlayedString(_ date: Date) -> String {
        let minutes = max(0, Int(Date().timeIntervalSince(date) / 60))
        if minutes < 1 { return "Just now" }
        if minutes < 60 {
            return minutes == 1 ? "1 min ago" : "\(minutes) mins ago"
        }
        let hours = minutes / 60
        if hours < 24 {
            return hours == 1 ? "1 hour ago" : "\(hours) hours ago"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM h:mm a"
        return formatter.string(from: date)
    }

    /// The local album a history/cached track belongs to, if it is still in
    /// the library — drives the dots menu's Go to Album item.
    private func localAlbumTitled(_ title: String?) -> LocalAlbum? {
        guard let title, !title.isEmpty else { return nil }
        return library.albums.first {
            $0.title.caseInsensitiveCompare(title) == .orderedSame
        }
    }

    /// The shared white 3-dot menu from search rows (play / go to album /
    /// add to playlist), trailing every stats song row.
    private func trackDotsMenu(_ track: MediaItem) -> some View {
        NativeDotsMenu(
            hasAlbum: localAlbumTitled(track.albumTitle) != nil,
            onPlay: {
                Task { try? await MusicBackend.shared.player.play(track, queue: [track]) }
            },
            onGoToAlbum: {
                if let album = localAlbumTitled(track.albumTitle) {
                    goToAlbum = album
                    showGoToAlbum = true
                }
            },
            onAddToPlaylist: { presentAddToPlaylist([track]) }
        )
        // Same fixed cell as search rows (32×44): the representable has
        // no intrinsic size, so without this the dots collapse and the
        // played time/count sits at the edge with no trailing menu.
        .frame(width: 32, height: 44)
    }

    /// Same deferred presentation SearchView uses — presenting a sheet from
    /// inside a menu action on the same tick gets cancelled by the menu's
    /// own dismissal.
    private func presentAddToPlaylist(_ items: [MediaItem]) {
        DispatchQueue.main.async {
            pendingAdd = PendingPlaylistAdd(items: items)
        }
    }

    /// stats.fm linkage = a stored Last.fm session.
    private var isStatsAccountLinked: Bool {
        LastFMClient.storedSession() != nil
    }

    /// Page 1: the four totals, then every recently played song
    /// newest-first in the search-row format.
    private func overviewPage(_ summary: PlayHistoryStore.StatsSummary) -> some View {
            VStack(alignment: .leading, spacing: 22) {
                overviewHeader(summary)
                recentPlays
                // The only footer in the tab: on the main page, only
                // until a stats.fm account is linked.
                if !isStatsAccountLinked {
                    Text("Please connect a stats.fm account to start collecting your stats")
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 40)
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 60)
    }

    /// Page 1 totals in the ranked pages' compact header language — all
    /// four in one row.
    private func overviewHeader(_ summary: PlayHistoryStore.StatsSummary) -> some View {
        HStack(spacing: 12) {
            headerStat(value: "\(summary.totalStreams)", label: "Scrobbles")
                .frame(maxWidth: .infinity, alignment: .leading)
            headerStat(value: "\(summary.uniqueArtists)", label: "Artists")
                .frame(maxWidth: .infinity, alignment: .leading)
            headerStat(value: "\(summary.uniqueAlbums)", label: "Albums")
                .frame(maxWidth: .infinity, alignment: .leading)
            headerStat(value: "\(summary.uniqueSongs)", label: "Tracks")
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 20)
    }



    /// Page 2: artists ordered by scrobbles — the library-style grid by
    /// default, list on the switcher.
    @ViewBuilder
    private func artistsPage(_ summary: PlayHistoryStore.StatsSummary) -> some View {
            VStack(alignment: .leading, spacing: 14) {
                rankedHeader(scrobbles: summary.totalStreams,
                             unitCount: summary.uniqueArtists,
                             unitName: "Artists",
                             layout: $artistsLayout)
                if summary.topArtists.isEmpty {
                    emptyHint("Listen to songs to see your top artists.")
                } else if artistsLayout == .grid {
                    artistsGrid(top: summary.topArtists)
                } else {
                    artistsList(top: summary.topArtists)
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 60)
    }

    private func artistsGrid(top: [PlayHistoryStore.ArtistStats]) -> some View {
        let cell = (UIScreen.main.bounds.width - 64) / 3
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)
        return LazyVGrid(columns: columns, spacing: 16) {
            ForEach(Array(top.prefix(60))) { artist in
                NavigationLink(value: artist.artistName) {
                    VStack(spacing: 6) {
                        ArtworkView(url: artist.artworkURL, size: cell, circular: true)
                        Text(artist.artistName)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .frame(width: cell)
                        Text("\(artist.playCount) scrobbles")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .frame(width: cell)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
    }

    private func artistsList(top: [PlayHistoryStore.ArtistStats]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(top.prefix(60))) { artist in
                NavigationLink(value: artist.artistName) {
                    HStack(spacing: 12) {
                        ArtworkView(url: artist.artworkURL, size: 56, circular: true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(artist.artistName)
                                .font(.system(size: 15.0))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text("\(artist.playCount) scrobbles · \(artist.minutes) min")
                                .font(.system(size: 12.6))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 8)
                        statsChevron()
                    }
                    .padding(.vertical, 10)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
            }
        }
    }
    /// Page 3: identical treatment for albums (grid by default).
    @ViewBuilder
    private func albumsPage(_ summary: PlayHistoryStore.StatsSummary) -> some View {
            VStack(alignment: .leading, spacing: 14) {
                rankedHeader(scrobbles: summary.totalStreams,
                             unitCount: summary.uniqueAlbums,
                             unitName: "Albums",
                             layout: $albumsLayout)
                if summary.topAlbums.isEmpty {
                    emptyHint("Your most-played albums will rank here.")
                } else if albumsLayout == .grid {
                    albumsGrid(top: summary.topAlbums)
                } else {
                    albumsList(top: summary.topAlbums)
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 60)
    }

    private func albumsGrid(top: [PlayHistoryStore.AlbumStats]) -> some View {
        let cell = (UIScreen.main.bounds.width - 64) / 3
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)
        return LazyVGrid(columns: columns, spacing: 16) {
            ForEach(Array(top.prefix(60))) { stat in
                Group {
                    if let matched = localAlbumTitled(stat.albumTitle) {
                        NavigationLink {
                            LocalAlbumView(album: matched)
                        } label: {
                            albumGridTile(stat: stat, cell: cell)
                        }
                        .buttonStyle(.plain)
                    } else {
                        albumGridTile(stat: stat, cell: cell)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func albumGridTile(stat: PlayHistoryStore.AlbumStats, cell: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ArtworkView(url: stat.artworkURL, size: cell, cornerRadius: cell * 0.04 + 1)
            Text(stat.albumTitle)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.top, 6)
            Text("\(stat.playCount) scrobbles")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func albumsList(top: [PlayHistoryStore.AlbumStats]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(top.prefix(60))) { stat in
                Group {
                    if let matched = localAlbumTitled(stat.albumTitle) {
                        NavigationLink {
                            LocalAlbumView(album: matched)
                        } label: {
                            albumListRow(stat: stat, linked: true)
                        }
                        .buttonStyle(.plain)
                    } else {
                        albumListRow(stat: stat, linked: false)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    private func albumListRow(stat: PlayHistoryStore.AlbumStats, linked: Bool) -> some View {
        HStack(spacing: 12) {
            ArtworkView(url: stat.artworkURL, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(stat.albumTitle)
                    .font(.system(size: 15.0))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(stat.artistName.isEmpty ? "Album" : "Album · \(stat.artistName)")
                    .font(.system(size: 12.6))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Text("\(stat.playCount) scrobbles")
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
            if linked { statsChevron() }
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
    }

    /// Page 4: identical treatment for songs — but the list first.
    @ViewBuilder
    private func songsPage(_ summary: PlayHistoryStore.StatsSummary) -> some View {
            VStack(alignment: .leading, spacing: 14) {
                rankedHeader(scrobbles: summary.totalStreams,
                             unitCount: summary.uniqueSongs,
                             unitName: "Tracks",
                             layout: $songsLayout)
                if summary.topSongs.isEmpty {
                    emptyHint("Your most-played tracks will rank here.")
                } else if songsLayout == .grid {
                    songsGrid(top: summary.topSongs)
                } else {
                    songsList(top: summary.topSongs)
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 60)
    }

    private func songsList(top: [PlayHistoryStore.SongStats]) -> some View {
        let queue = Array(top.prefix(50)).map(\.track)
        return VStack(spacing: 0) {
            ForEach(Array(top.prefix(50))) { row in
                HStack(spacing: 12) {
                    Button {
                        Task { try? await MusicBackend.shared.player.play(row.track, queue: queue) }
                    } label: {
                        HStack(spacing: 12) {
                            ArtworkView(url: row.track.artworkURL, size: 56)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(row.track.displayTitle)
                                    .font(.system(size: 15.0))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                Text(songSubtitle(row.track))
                                    .font(.system(size: 12.6))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 8)
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(row.playCount)x")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundStyle(.white)
                                Text("\(row.minutes) min")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    trackDotsMenu(row.track)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 20)
            }
        }
    }

    private func songsGrid(top: [PlayHistoryStore.SongStats]) -> some View {
        let cell = (UIScreen.main.bounds.width - 64) / 3
        let queue = Array(top.prefix(60)).map(\.track)
        let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)
        return LazyVGrid(columns: columns, spacing: 16) {
            ForEach(Array(top.prefix(60))) { row in
                Button {
                    Task { try? await MusicBackend.shared.player.play(row.track, queue: queue) }
                } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        ArtworkView(url: row.track.artworkURL, size: cell, cornerRadius: cell * 0.04 + 1)
                        Text(row.track.displayTitle)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .padding(.top, 6)
                        Text("\(row.playCount) scrobbles")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
    }







    /// Newest-first recent plays under the overview totals — the search-row
    /// format (56 art, 15.0/12.6 texts, white dots), with the played time
    /// trailing ahead of the dots.
    private var recentPlays: some View {
        let recent = Array(history.entries.prefix(50))
        return VStack(alignment: .leading, spacing: 10) {
            Text("Recently Played")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 20)

            if recent.isEmpty {
                emptyHint("Songs you play will show up here.")
            } else {
                VStack(spacing: 0) {
                    ForEach(recent) { entry in
                        recentRow(entry)
                    }
                }
            }
        }
    }

    private func recentRow(_ entry: PlayHistoryEntry) -> some View {
        HStack(spacing: 12) {
            Button {
                Task { try? await MusicBackend.shared.player.play(entry.item, queue: [entry.item]) }
            } label: {
                HStack(spacing: 12) {
                    ArtworkView(url: entry.item.artworkURL, size: 56)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.item.displayTitle)
                            .font(.system(size: 15.0))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(songSubtitle(entry.item))
                            .font(.system(size: 12.6))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 8)
                    Text(relativePlayedString(entry.playedAt))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            trackDotsMenu(entry.item)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 20)
    }


    private func emptyHint(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 20)
    }

    private func exportStatsCard(_ summary: PlayHistoryStore.StatsSummary) {
        let topArtistsText = summary.topArtists.prefix(5).enumerated()
            .map { "\($0.offset + 1). \($0.element.artistName) (\($0.element.minutes)m / \($0.element.playCount)x)" }
            .joined(separator: "\n")
        let topSongsText = summary.topSongs.prefix(5).enumerated()
            .map { "\($0.offset + 1). \($0.element.track.title) — \($0.element.track.artistName) (\($0.element.playCount)x)" }
            .joined(separator: "\n")
        let card = """
        Listening Stats (\(window.rawValue))
        • \(summary.totalMinutes) minutes (\(summary.totalStreams) streams)
        • \(summary.uniqueSongs) songs · \(summary.uniqueArtists) artists · \(summary.streakDays)d-day streak

        Top Artists:
        \(topArtistsText.isEmpty ? "—" : topArtistsText)

        Top Songs:
        \(topSongsText.isEmpty ? "—" : topSongsText)
        """
        ShareKit.present([card])
    }
}

/// Share-sheet presentation for menu actions. Menus run as UIKit actions, so
/// a SwiftUI ShareLink can't live inside them — present the system activity
/// controller from the attached scene's root instead.
enum ShareKit {
    // [any Sendable], not [Any]: every payload we share is a URL or a String,
    // and the Sendable constraint is what lets Swift 6 prove the handoff into
    // the MainActor-isolated UIActivityViewController is race-free (a bare
    // [Any] erases that proof and trips the data-race check at activityItems:).
    static func present(_ items: [any Sendable]) {
        guard !items.isEmpty else { return }
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first
        guard let root = scene?.keyWindow?.rootViewController else { return }
        let sheet = UIActivityViewController(
            activityItems: items.map { $0 as Any },
            applicationActivities: nil)
        // iPad requires a popover anchor; center on the root view.
        if let view = root.view {
            sheet.popoverPresentationController?.sourceView = view
            sheet.popoverPresentationController?.sourceRect =
                CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
        }
        root.present(sheet, animated: true)
    }

    /// Share payload for a catalog row: the vendor's own URL when the
    /// provider maps to one, falling back to a "Title — Artist" text card.
    static func items(for item: MediaItem) -> [any Sendable] {
        var link: URL?
        if case .catalogTrack(let provider, let trackID, _) = item.source {
            switch provider {
            case SearchProviderID.itunes.rawValue:
                link = URL(string: "https://music.apple.com/us/song/\(trackID)")
            case SearchProviderID.deezer.rawValue:
                link = URL(string: "https://www.deezer.com/track/\(trackID)")
            default:
                break
            }
        }
        if let link { return [link] }
        return ["\(item.title) — \(item.artistName)"]
    }
}

/// Native 3-dot context menu: a real UIButton showing a real UIMenu on tap
/// (`showsMenuAsPrimaryAction`). The platform context menu, anchored at the
/// dots — no SwiftUI Menu, no sheet, no custom bubble, no title. Shared by
/// search rows and artist Popular rows.
struct NativeDotsMenu: UIViewRepresentable {
    let hasAlbum: Bool
    let onPlay: () -> Void
    let onGoToAlbum: () -> Void
    let onAddToPlaylist: () -> Void
    /// Search-catalog rows: when set, the menu follows the catalog spec —
    /// [Add to Library | Share] inline strip at top, then Go to Album —
    /// replacing the legacy Play-first menu (the row body already plays).
    var addToLibrary: (() -> Void)? = nil
    var downloadOffline: (() -> Void)? = nil
    var shareItems: (() -> [any Sendable])? = nil

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UIButton {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        button.tintColor = amrPlainMenusOn() ? .white : nil
        button.showsMenuAsPrimaryAction = true
        button.menu = makeMenu(context: context)
        return button
    }

    func updateUIView(_ button: UIButton, context: Context) {
        context.coordinator.parent = self
        button.menu = makeMenu(context: context)
    }

    private func makeMenu(context: Context) -> UIMenu {
        // Catalog spec (search rows): [Add to Library | Share] side by side —
        // a .displayInline section is how UIKit renders the horizontal strip
        // Apple's own menus use — then Go to Album.
        if let addToLibrary, let shareItems {
            var inlineChildren: [UIMenuElement] = [
                UIAction(title: "Add to Library",
                         image: UIImage(systemName: "plus.square")) { _ in
                    addToLibrary()
                }
            ]
            if let downloadOffline {
                inlineChildren.append(
                    UIAction(title: "Download Offline",
                             image: UIImage(systemName: "arrow.down.circle")) { _ in
                        downloadOffline()
                    }
                )
            }
            inlineChildren.append(
                UIAction(title: "Share", image: UIImage(systemName: "square.and.arrow.up")) { _ in
                    ShareKit.present(shareItems())
                }
            )
            var children: [UIMenuElement] = [
                UIMenu(options: .displayInline, children: inlineChildren)
            ]
            if hasAlbum {
                children.append(
                    UIAction(title: "Go to Album", image: UIImage(systemName: "square.stack")) { _ in
                        context.coordinator.parent.onGoToAlbum()
                    }
                )
            }
            return UIMenu(children: children)
        }
        // Legacy (artist Popular rows): play first — the row body seeks.
        var children = [
            UIAction(title: "Play", image: UIImage(systemName: "play.fill")) { _ in
                context.coordinator.parent.onPlay()
            }
        ]
        if hasAlbum {
            children.append(
                UIAction(title: "Go to Album", image: UIImage(systemName: "square.stack")) { _ in
                    context.coordinator.parent.onGoToAlbum()
                }
            )
        }
        children.append(
            UIAction(title: "Add to Playlist…", image: UIImage(systemName: "text.badge.plus")) { _ in
                context.coordinator.parent.onAddToPlaylist()
            }
        )
        return UIMenu(children: children)
    }

    final class Coordinator: NSObject {
        var parent: NativeDotsMenu
        init(_ parent: NativeDotsMenu) { self.parent = parent }
    }
}

/// Horizontal-only page swipe as a real UIKit pan (Now Playing's skip swipe
/// works the same way). It begins only when the drag is clearly horizontal,
/// and `cancelsTouchesInView` then cancels the touch in whatever row the
/// finger started on, so a swipe never ends as a tap. Vertical drags fail it
/// immediately and the scroll view scrolls as usual.
private struct HorizontalPageSwipe: UIGestureRecognizerRepresentable {
    let onChanged: (CGFloat) -> Void
    let onEnded: () -> Void

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Coordinator { Coordinator() }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.cancelsTouchesInView = true
        pan.delegate = context.coordinator
        return pan
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        switch pan.state {
        case .began, .changed: onChanged(pan.translation(in: pan.view).x)
        case .ended, .cancelled, .failed: onEnded()
        default: break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool {
            guard let pan = gesture as? UIPanGestureRecognizer else { return true }
            let v = pan.velocity(in: pan.view)
            return abs(v.x) > abs(v.y) * 1.3
        }
    }
}


/// Which Stats page is showing: Liquid Glass dots resting just above the music
/// bar (owner), following it down into the tab bar and back up.
private struct StatsPageDots: View {
    let count: Int
    let index: Int
    @ObservedObject private var bar = MiniBarFrame.shared

    var body: some View {
        GeometryReader { geo in
            let origin = geo.frame(in: .global).origin
            // Above the bar when it shows; otherwise above where the tab bar sits.
            // 8pt gap: the same as between the bar and the tab bar (measured); 23 = pill height.
            let anchorY = bar.frame.isNull ? geo.size.height - 96 : bar.frame.minY - origin.y - 8 - 23 / 2
            HStack(spacing: 7) {
                ForEach(0..<count, id: \.self) { i in
                    Circle()
                        .fill(.white.opacity(i == index ? 0.95 : 0.35))
                        .frame(width: 7, height: 7)
                }
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 8)
            .glassEffect(.regular, in: .capsule)
            .position(x: geo.size.width / 2, y: anchorY)
            // Always visible; rides down and up with the bar (owner).
            .animation(.smooth(duration: 0.35), value: anchorY)
            .animation(.snappy(duration: 0.2), value: index)
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityLabel("Page \(index + 1) of \(count)")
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

private struct LibraryRowEditor: View {
    @Binding var orderRaw: String
    @Environment(\.dismiss) private var dismiss
    @State private var rows: [LibraryRow] = []

    var body: some View {
        NavigationStack {
            List {
                ForEach(rows) { row in
                    Label(row.title, systemImage: row.icon)
                }
                .onMove { rows.move(fromOffsets: $0, toOffset: $1) }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        orderRaw = rows.map(\.rawValue).joined(separator: ",")
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Reset") { rows = LibraryRow.allCases }
                }
            }
            .onAppear { rows = LibraryRow.order(from: orderRaw) }
        }
        .presentationDetents([.medium])
    }
}
