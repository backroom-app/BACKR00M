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
