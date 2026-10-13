import SwiftUI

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
struct LibraryView: View {
    // Music-style chrome: big leading "Library" + trailing buttons as plain
    // toolbar items; fixed-length fade fired by scroll start.
    @State private var showSettings = false
    // Timed chrome (matches Apple: fixed-length fade fired by scroll start —
    // a slow drag can't stretch it). Fast-attack easeOut so the fade reads
    // immediately (easeInOut's slow attack reads as holding then flipping).
    // Opacity-only, all elements share one curve. Layout never changes.
    @State private var headerHidden = false
    @State private var barHidden = false
    private let fadeTriggerPts: CGFloat = 4
    private let fadeSeconds = 0.15
    @StateObject private var library = MediaLibrary.shared
    @Environment(\.scenePhase) private var scenePhase
    // ALBUM MENU: the grid cells get Apple's long-press album menu (play /
    // play next / play last / shuffle / playlist / share), so the view needs
    // the live player and the same deferred playlist-add sheet SearchView
    // uses.
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var pendingAdd: PendingPlaylistAdd?
    // GEOMETRY: library album → album view zoom transition. The grid cell is
    // the matched source; the pushed LocalAlbumView carries the zoom
    // navigation transition, so the tile grows into the album header instead
    // of a plain push slide.
    @Namespace private var zoomNS

    var body: some View {
        NavigationStack {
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
            .usesToolbarBackgroundSetting()   // layer 2: the shared glass
            .onScrollGeometryChange(for: CGFloat.self) {
                $0.contentOffset.y + $0.contentInsets.top
            } action: { _, offset in
                let hidden = offset > fadeTriggerPts
                if hidden != headerHidden { headerHidden = hidden }
            }
            .onChange(of: headerHidden) { _, hidden in
                if hidden {
                    DispatchQueue.main.asyncAfter(deadline: .now() + fadeSeconds) {
                        if headerHidden { barHidden = true }
                    }
                } else {
                    barHidden = false
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("Library")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundStyle(.white)
                        .fixedSize()
                        .opacity(headerHidden ? 0 : 1)
                        .animation(
                            .easeOut(duration: fadeSeconds),
                            value: headerHidden
                        )
                }
                // Title keeps its own hidden background (unchanged).
                .sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: {
                        Image(systemName: "ellipsis")
                    }
                    .circularEllipsisChrome()
                    .opacity(headerHidden ? 0 : 1)
                    .animation(
                        .easeOut(duration: fadeSeconds),
                        value: headerHidden
                    )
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
            .sheet(item: $pendingAdd) { add in
                AddToPlaylistSheet(items: add.items)
            }
            .task { await library.refresh() }
        }
    }

    // MARK: - nav rows (Playlists / Artists / Albums / Songs / Favorites)

    private var navRows: some View {
        VStack(spacing: 0) {
            // Playlists pushes the user-playlist grid.
            NavigationLink {
                PlaylistsView()
            } label: {
                navRowContent(icon: "music.note.list", label: "Playlists")
            }
            .buttonStyle(.plain)
            // The three library lists were dead buttons — every row Apple
            // Music's Library tab owns now pushes a real list.
            NavigationLink {
                LibraryArtistsView()
            } label: {
                navRowContent(icon: "music.mic", label: "Artists") // mic-on-stand glyph
            }
            .buttonStyle(.plain)
            NavigationLink {
                LibraryAlbumsView()
            } label: {
                navRowContent(icon: "square.stack", label: "Albums")
            }
            .buttonStyle(.plain)
            NavigationLink {
                LibrarySongsView()
            } label: {
                navRowContent(icon: "music.note", label: "Songs")
            }
            .buttonStyle(.plain)
            // Favorites (star) pushes the favorited-songs list.
            NavigationLink {
                FavoritesView()
            } label: {
                navRowContent(icon: "star", label: "Favorites")
            }
            .buttonStyle(.plain)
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
                    .foregroundStyle(Palette.pillIcon)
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
                if library.isScanning {
                    ProgressView().controlSize(.small)
                }
            }
            .padding(.top, 25.0)
            .padding(.horizontal, 20.0)

            if library.albums.isEmpty {
                emptyAlbumsHint
            } else {
                LazyVGrid(columns: gridColumns, spacing: 0) {
                    ForEach(library.recentAlbums) { album in
                        NavigationLink {
                            LocalAlbumView(album: album)
                                .navigationTransition(.zoom(sourceID: album.id, in: zoomNS))
                        } label: {
                            albumCell(album)
                                .matchedTransitionSource(id: album.id, in: zoomNS)
                        }
                        .buttonStyle(.plain)
                        .contextMenu { albumMenu(album) }
                    }
                }
                .padding(.top, 13.0)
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

    private var gridColumns: [GridItem] {
        [
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
        ]
    }

    private func albumCell(_ album: LocalAlbum) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Grid tile: Apple's traced corner is +1pt rounder than the
            // proportional ratio at 169pt (measured 19px vs our 16px on the
            // top-left arc; user: "blue corner radius +1, peaks out behind pink").
            ArtworkView(url: album.artworkURL, size: 169, cornerRadius: 169 * 0.04 + 1)
            Text(album.title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.top, 7)
            Text(album.artistName)
                .font(.system(size: 13))
                .foregroundStyle(Palette.gridSubtitle)
                .lineLimit(1)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 18)
    }

    // MARK: - Album cell context menu (long-press)

    /// Apple's library-album long-press menu: Play / Play Next / Play Last /
    /// Shuffle on the album's tracks in order, then Add to Playlist… and
    /// Share. Play Next/Last run through PlaybackCoordinator's queue
    /// insertion (playNext inserts after the playing track, playLast
    /// appends); both fall back to starting the album when nothing plays.
    private func albumMenu(_ album: LocalAlbum) -> some View {
        Group {
            Button {
                start(album.tracks, shuffled: false)
            } label: {
                Label("Play", systemImage: "play.fill")
            }
            Button {
                player.playNext(album.tracks)
            } label: {
                Label("Play Next", systemImage: "text.line.first.and.arrowtriangle.forward")
            }
            Button {
                start(album.tracks, shuffled: true)
            } label: {
                Label("Shuffle", systemImage: "shuffle")
            }
            Divider()
            Button {
                presentAddToPlaylist(album.tracks)
            } label: {
                Label("Add to Playlist…", systemImage: "text.badge.plus")
            }
            Button {
                // No vendor link exists for a local album — share a text card
                // with the FULL numbered tracklist in canonical play order
                // (owner request: title line alone wasn't enough).
                let ordered = AlbumPresentation.canonicalOrder(album.tracks)
                let list = ordered.enumerated()
                    .map { "\($0.offset + 1). \($0.element.title)" }
                    .joined(separator: "\n")
                ShareKit.present(["\(album.title) — \(album.artistName)\n\n\(list)"])
            } label: {
                Label("Share Album", systemImage: "square.and.arrow.up")
            }
        }
    }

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

// MARK: - Home / Radio stay empty placeholders (per requirement)

struct HomeView: View {
    var body: some View {
        NavigationStack {
            Color.black.ignoresSafeArea()
                .navigationTitle("Home")
        }
    }
}

struct RadioView: View {
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            Color.black.ignoresSafeArea()
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Text("Radio")
                            .font(.system(size: 34, weight: .bold))
                            .foregroundStyle(.white)
                            .fixedSize()
                    }
                    .sharedBackgroundVisibility(.hidden)
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showSettings = true } label: {
                            Image(systemName: "ellipsis")
                        }
                        .circularEllipsisChrome()
                    }
                    // Circular chrome is drawn by us now, so the system
                    // shared (pill) background must not draw as well.
                    .sharedBackgroundVisibility(.hidden)
                }
                .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
                .usesToolbarBackgroundSetting()
                .sheet(isPresented: $showSettings) {
                    BackendSettingsView()
                }
        }
    }
}

// MARK: - Search (one big search: local library + all online sources together)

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
    var shareItems: (() -> [any Sendable])? = nil

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> UIButton {
        let button = UIButton(type: .custom)
        button.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        button.tintColor = .white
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
            var children: [UIMenuElement] = [
                UIMenu(options: .displayInline, children: [
                    UIAction(title: "Add to Library",
                             image: UIImage(systemName: "plus.square")) { _ in
                        addToLibrary()
                    },
                    UIAction(title: "Share", image: UIImage(systemName: "square.and.arrow.up")) { _ in
                        ShareKit.present(shareItems())
                    },
                ])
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

struct SearchView: View {
    /// Which half of search you are looking at. A plain SwiftUI segmented
    /// control switches between them — the online catalog and the device's own
    /// library are different worlds and mixing them into one list made both
    /// harder to read.
    enum SearchScope: String, CaseIterable, Identifiable {
        case appleMusic
        case library

        var id: String { rawValue }

        var title: String {
            switch self {
            case .appleMusic: return "Apple Music"
            case .library: return "Library"
            }
        }
    }

    @State private var scope: SearchScope = .appleMusic
    @State private var query = ""
    @ObservedObject private var index = LocalSearchIndex.shared
    @ObservedObject private var modules = ModuleRegistry.shared
    /// Native, key-free catalog providers (Apple/Deezer/Audius) — searched on
    /// every keystroke regardless of which modules are installed.
    @ObservedObject private var catalog = SearchService.shared
    @State private var songHits: [MediaItem] = []
    @State private var albumHits: [LocalAlbum] = []
    @State private var moduleSections: [ModuleSection] = []
    @State private var moduleSearching = false
    /// Catalog row currently being matched to a full-length source.
    @State private var resolvingItemID: String?
    @State private var playbackError: String?
    @State private var showModuleManager = false
    @State private var searchTask: Task<Void, Never>?
    /// Set by an album row's Button; the destination itself hangs off the List
    /// (see `navigationDestination` there) rather than off the row, which is
    /// where SwiftUI wants it.
    @State private var openAlbum: OnlineAlbum?
    @State private var pendingAdd: PendingPlaylistAdd?

    /// Scope switcher: the plain SwiftUI segmented control, floating over the
    /// results via the List's top safe-area inset — rows scroll underneath it
    /// and the inset draws no background, so it reads like Apple Music's
    /// glass. Same 350×48 footprint, 20 pt side margins, 10 pt gap below.
    ///
    /// Nothing is layered on top of it. iOS 26/27's segmented control IS the
    /// Liquid Glass switcher; the earlier version added a second
    /// `.glassEffect(.regular, in: .capsule)` plus a `glassEffectUnion`, and
    /// that hand-built track is exactly the non-Apple look the owner flagged.
    /// A basic glass switcher does not need a second glass layer.
    private var scopeSwitcher: some View {
        Picker("Scope", selection: $scope) {
            ForEach(SearchScope.allCases) { option in
                Text(option.title).font(.system(size: 20)).tag(option)
            }
        }
        .pickerStyle(.segmented)
        .controlSize(.large)
        .padding(.horizontal, 20)
    }

    private struct ModuleSection: Identifiable {
        var id: String { moduleID }
        let moduleID: String
        let name: String
        let hits: [MediaItem]
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLanding {
                    genreLanding
                } else {
                    List {
                if scope == .library { librarySections }
                if scope == .appleMusic {
                    // Suggestions, above the results, the way the trace has
                    // them: a 49 px magnifier at x=66 (16.3 pt at 22 pt), text
                    // starting at x=137 (45.7 pt), one row per 156 px (52 pt)
                    // with a divider on the row boundary.
                    if !catalog.suggestions.isEmpty { suggestionSection }
                    // One list, every kind, in Apple's own order — songs,
                    // albums, singles, playlists, artists and music videos
                    // interleaved, the way the Music app draws a search. This
                    // was two blocks (an "Albums" section above a separate
                    // results section) until the ranked page showed that Apple
                    // orders all of those kinds in one list, and that order is
                    // the screen.
                    resultsSection
                    // One section per online source that actually returned hits.
                    // Failing sources are silently omitted (no error banner —
                    // most community sources are flaky without keys).
                    moduleResultSections
                }
                if moduleSearching || catalog.isSearching {
                    Section {
                        HStack {
                            ProgressView()
                            Text("Searching online…")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
                if let error = playbackError {
                    Section { Text(error).font(.footnote).foregroundStyle(.orange) }
                }
                if scope == .appleMusic, catalog.isShowingCached, !catalog.sections.isEmpty {
                    Section {
                        Text("Showing saved results — some sources are unavailable right now.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
                // Empty state — only when we actually queried
                if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                   !moduleSearching, !catalog.isSearching,
                   isScopeEmpty {
                    Section {
                        Text("No results.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
                }
                // A plain list: no grouped grey container behind the rows. The
                // rows themselves already draw no background, so this is what
                // makes the results read like a library list on black rather
                // than like a settings screen.
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                // A drag moves the keyboard with the list instead of
                // dismissing it outright (Apple Music's behaviour), so the
                // field cannot silently lose focus on a small scroll.
                .scrollDismissesKeyboard(.interactively)
                // Where an album row's Button sends you. Attached to the List
                // rather than to the row: a destination inside a lazy container
                // is not supported.
                .navigationDestination(item: $openAlbum) { OnlineAlbumView(album: $0) }
                // The scope switcher floats over the results in Liquid Glass:
                // a safe-area inset keeps it pinned while rows scroll
                // underneath it, blurring behind the glass like Apple Music.
                // The 10 pt bottom padding preserves the measured gap between
                // the switcher and the first row below it.
                .safeAreaInset(edge: .top, spacing: 0) {
                    scopeSwitcher
                        .padding(.bottom, 10)
                }
                }
            }
            // The bar itself has to stay. The trace's topmost element is the
            // scope switcher at the top of the safe area (47 pt), and a bar
            // with a title in it pushed the switcher down by the bar's full
            // height — so this used to be `.toolbar(.hidden, for:
            // .navigationBar)`.
            //
            // That hiding is what killed the search field. `.searchable`
            // places it with `.navigationBarDrawer`, i.e. INSIDE the
            // navigation bar: iOS 26 still drew it at the top, but a field in
            // a hidden bar takes no taps — tapping it did nothing, no keyboard
            // and no clear button. Keeping the bar and hiding only its
            // BACKGROUND gives the same look (no bar chrome behind the field)
            // with a field that is actually interactive.
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .searchable(text: $query,
                        // `.automatic`: the field starts docked at the top of
                        // the content and pins itself to the top edge once the
                        // results scroll under it, the way Apple's does.
                        // `.always` would hold it pinned from the first frame.
                        placement: .navigationBarDrawer(displayMode: .automatic),
                        prompt: "Search your library and online")
            // No `isPresented`, no `.searchFocused` — SwiftUI owns the field's
            // focus, so tapping it focuses it and a stale binding can't
            // swallow the next tap. Two clicks in total, which is what Apple
            // Music does: one to switch to Search, one to open the keyboard.
            // (Auto-raising it on tab selection is possible —
            // `tabViewSearchActivation(.searchTabSelection)` — and was tried,
            // but that is one click and not the behaviour we want.)
            .onChange(of: query) { _, newValue in apply(newValue) }
            .task {
                #if DEBUG
                // Snapshot hook: `-snapshotQuery "music"` types a query for us,
                // so the comparison rig can capture a results screen.
                if let snapshot = UserDefaults.standard.string(forKey: "snapshotQuery"),
                   !snapshot.isEmpty {
                    query = snapshot
                }
                // `-snapshotSuggestions "a,b,c"` poses the suggestion rows,
                // which have no data source yet (see SearchService.suggestions).
                if let posed = UserDefaults.standard.string(forKey: "snapshotSuggestions") {
                    catalog.setSuggestionsForSnapshot(
                        posed.split(separator: ",").map(String.init))
                }
                // `-snapshotHideKinds "playlist"`: leave ranked kinds out so the
                // capture lines up with the trace, which starts at the album
                // rather than at Apple's own #1 for the query.
                if let hidden = UserDefaults.standard.string(forKey: "snapshotHideKinds") {
                    catalog.setHiddenKindsForSnapshot(Set(
                        hidden.split(separator: ",").map {
                            $0.trimmingCharacters(in: .whitespaces)
                        }))
                }
                #endif
                modules.warmUp()
                apply(query)
            }
            #if DEBUG
            // `-dumpRows 1`: print what the list is actually made of — kind,
            // title and explicitness per row. Written after a badge failed to
            // appear with no way to tell whether the row was an album at all.
            .onChange(of: catalog.rows) { _, _ in dumpRowsIfAsked() }
            // Re-pose the rig's rows whenever the live search writes its own.
            // Timing this instead does not work: a later pass (module search,
            // cached paint) can land seconds afterwards and win. The work is in
            // a method because the guard inlined here made the body too big for
            // the type checker.
            .onChange(of: catalog.rows) { _, _ in reposeSnapshotRowsIfPosed() }
            #endif
            .sheet(isPresented: $showModuleManager) { ModulesView() }
            .sheet(item: $pendingAdd) { add in AddToPlaylistSheet(items: add.items) }
        }
    }

    /// True when the current scope has nothing to show, so the list can say so
    /// rather than looking broken.
    private var isScopeEmpty: Bool {
        switch scope {
        case .library:
            return albumHits.isEmpty && songHits.isEmpty
        case .appleMusic:
            return catalog.albums.isEmpty && catalog.sections.isEmpty && moduleSections.isEmpty
        }
    }

    private func addToPlaylistButton(_ items: [MediaItem]) -> some View {
        Button {
            presentAddToPlaylist(items)
        } label: {
            Label("Add to Playlist…", systemImage: "text.badge.plus")
        }
    }

    /// Presenting a sheet from inside a `.contextMenu`/`Menu` action is
    /// unreliable on iOS — the menu's own dismissal cancels the presentation
    /// (the sheet never appears, or flashes and disappears). Deferring to the
    /// next runloop lets the menu finish dismissing first, so the sheet
    /// presents normally.
    private func presentAddToPlaylist(_ items: [MediaItem]) {
        DispatchQueue.main.async {
            pendingAdd = PendingPlaylistAdd(items: items)
        }
    }

    private func apply(_ text: String) {
        // Local is instant and synchronous.
        let hits = index.search(text)
        albumHits = hits.albums
        songHits = hits.songs

        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // Native catalog providers run unconditionally — they need no module
        // installed, so Search returns results out of the box.
        catalog.search(trimmed)

        // Full-length sources are already merged into the one catalog list by
        // SearchService, so they are skipped here — otherwise YouTube Music
        // shows up twice, as its own section and inside the results. This
        // covers every YouTube-shaped module, not just the one being used.
        let sources = modules.searchSources.filter { !modules.isPlaybackSource(moduleID: $0.moduleID) }
        guard !trimmed.isEmpty, !sources.isEmpty else {
            searchTask?.cancel()
            moduleSections = []
            moduleSearching = false
            return
        }
        searchTask?.cancel()
        moduleSearching = true
        // Keep previous sections visible while the new query flies.
        searchTask = Task {
            // Fan-out concurrently; each source is isolated — one failing
            // (Qobuz/TorBox/Cerberus without keys, etc.) never blocks the
            // others and never shows an error. Timeout 12s per source.
            var collected: [ModuleSection] = []
            await withTaskGroup(of: ModuleSection?.self) { group in
                for module in sources {
                    group.addTask {
                        // Per-module timeout race
                        await withTaskGroup(of: [MediaItem]?.self) { inner in
                            inner.addTask {
                                do { return try await modules.search(query: trimmed, module: module) }
                                catch { return nil }
                            }
                            inner.addTask {
                                try? await Task.sleep(nanoseconds: 12_000_000_000)
                                return nil as [MediaItem]? // sentinel for timeout
                            }
                            var result: [MediaItem]? = nil
                            var gotReal = false
                            for await value in inner {
                                if !gotReal {
                                    // First completion: if it's an array it's the real search;
                                    // if the sleep won first, treat as timeout (nil).
                                    // We detect by checking if task that completed was sleep's nil
                                    // vs search's nil-on-error. Both are nil here, so we need
                                    // a different signal — use isCancelled trick: prefer non-nil,
                                    // but on timeout we return nil and cancel.
                                    result = value
                                    gotReal = true
                                    inner.cancelAll()
                                }
                            }
                            guard let hits = result, !hits.isEmpty else { return nil }
                            return ModuleSection(moduleID: module.moduleID, name: module.name, hits: hits)
                        }
                    }
                }
                for await section in group {
                    if Task.isCancelled { break }
                    if let section { collected.append(section) }
                }
            }
            guard !Task.isCancelled else { return }
            // Keep catalog order
            let order = sources.map(\.moduleID)
            collected.sort { (order.firstIndex(of: $0.moduleID) ?? 999) < (order.firstIndex(of: $1.moduleID) ?? 999) }
            moduleSections = collected
            moduleSearching = false
        }
    }

    // Landing (empty query) = genre category boxes only: no text, no
    // navigation — boxes until titles/taps land. Trace SearchView.svg
    // (1170 @3x): 169x95 tiles, rx14, 12pt gaps, 20pt margins, fills below
    // in trace order. Tiles carry their own traced 10%-white 1px stroke
    // (rx41.5 on rx42 = centered hairline -> 1/3pt).
    private var isLanding: Bool {
        query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var genreColumns: [GridItem] {
        [
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
        ]
    }

    private var genreColors: [Color] {
        [
            Color(hex: 0x000000), Color(hex: 0xECB200),
            Color(hex: 0xFF4C8A), Color(hex: 0x558DF6),
            Color(hex: 0xEB7F00), Color(hex: 0x00C170),
            Color(hex: 0xFF4F2B), Color(hex: 0xFF1384),
            Color(hex: 0x9972E6), Color(hex: 0xFF8702),
            Color(hex: 0x584256), Color(hex: 0xFF0036),
        ]
    }

    private var genreLanding: some View {
        ScrollView {
            LazyVGrid(columns: genreColumns, spacing: 12) {
                ForEach(genreColors.indices, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 14)
                        .fill(genreColors[i])
                        .frame(width: 169, height: 95)
                        .overlay(
                            // Inner stroke like the trace (rx41.5 on rx42).
                            RoundedRectangle(cornerRadius: 14 - 1.0 / 6.0)
                                .stroke(.white.opacity(0.1), lineWidth: 1.0 / 3.0)
                                .padding(1.0 / 6.0)
                        )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .background(Color.black.ignoresSafeArea())
    }

    private func playLocal(_ song: MediaItem) {
        playbackError = nil
        let albumTracks = index.albums.first { $0.tracks.contains { $0.id == song.id } }?.tracks
        play(song, queue: albumTracks ?? [song], errorSink: { playbackError = $0 })
    }

    private func playModule(_ song: MediaItem, in section: ModuleSection) {
        playbackError = nil
        // Queue the whole result page for that source so next/previous flows
        // through those search results (stream URLs resolve lazily per track).
        play(song, queue: section.hits, errorSink: { playbackError = $0 })
    }

    private func playCatalog(_ song: MediaItem, queue: [MediaItem]) {
        playbackError = nil
        // Resolution happens inside the player (see PlaybackCoordinator), so
        // the queue keeps the catalog rows and every skip resolves the same
        // way this tap does.
        resolvingItemID = song.id
        Task {
            defer { resolvingItemID = nil }
            do {
                try await MusicBackend.shared.player.play(song, queue: queue)
            } catch {
                playbackError = (error as? PlaybackCoordinator.PlaybackError)?.reason
                    ?? error.localizedDescription
            }
        }
    }

    /// The merge picks the best source for each recording and hides the rest;
    /// this is how the user overrides that choice. The picked row leads the
    /// queue so the rest of the list still plays on afterwards.
    @ViewBuilder
    private func playFromMenu(for song: MediaItem, queue: [MediaItem]) -> some View {
        let others = catalog.alternates(for: song)
        if !others.isEmpty {
            Section("Play from") {
                ForEach(others) { other in
                    Button {
                        playCatalog(other, queue: [other] + queue.filter { $0.id != other.id })
                    } label: {
                        Label(other.sourceLabel, systemImage: "music.note")
                    }
                }
            }
        }
    }

    private func play(_ song: MediaItem, queue: [MediaItem],
                      errorSink: @escaping (String?) -> Void) {
        Task {
            do { try await MusicBackend.shared.player.play(song, queue: queue) }
            catch { errorSink((error as? PlaybackCoordinator.PlaybackError)?.reason ?? error.localizedDescription) }
        }
    }

    #if DEBUG
    /// Print every row's kind, title and explicitness to stderr.
    private func dumpRowsIfAsked() {
        guard UserDefaults.standard.bool(forKey: "dumpRows") else { return }
        var lines = ["[ROWS] \(catalog.rows.count) rows, suggestions \(catalog.suggestions):"]
        for (index, row) in catalog.rows.enumerated() {
            switch row {
            case .song(let item):
                lines.append("  \(index): song \(item.title) — \(item.artistName)")
            case .album(let album):
                lines.append("  \(index): album \(album.title) explicit=\(album.isExplicit) id=\(album.albumID)")
            case .ranked(let item):
                lines.append("  \(index): ranked kind=\(item.kind) explicit=\(item.isExplicit) \(item.title) — \(item.subtitle)")
            }
        }
        FileHandle.standardError.write(Data((lines.joined(separator: "\n") + "\n").utf8))
    }
    #endif

    #if DEBUG
    /// Keep the rig's posed rows in place. Comparing ids stops it looping: once
    /// the posed set is what `rows` already holds, this does nothing.
    private func reposeSnapshotRowsIfPosed() {
        guard let posed = UserDefaults.standard.string(forKey: "snapshotRows"),
              !posed.isEmpty else { return }
        let target = snapshotRows(from: posed)
        if catalog.rows.map(\.id) != target.map(\.id) {
            catalog.setRowsForSnapshot(target)
        }
    }
    #endif

    /// Parse `-snapshotRows "title|subtitle|E;title|subtitle"` into posed rows,
    /// so the rig can put the trace's own strings in our rows. Debug only.
    private func snapshotRows(from spec: String) -> [SearchService.SearchRow] {
        spec.split(separator: ";").compactMap { row -> SearchService.SearchRow? in
            let fields = row.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard let title = fields.first, !title.isEmpty else { return nil }
            return .album(OnlineAlbum(
                provider: .itunes,
                albumID: "posed.\(title)",
                title: title,
                artistName: "",
                artworkURL: nil,
                trackCount: nil,
                year: nil,
                isExplicit: fields.count > 2 && fields[2].uppercased() == "E"
            ))
        }
    }

    /// One suggestion row: magnifier, term, 52 pt tall so the list's own
    /// separator lands on the row boundary the trace draws it on.
    private func suggestionRow(_ term: String) -> some View {
        Button {
            // A tapped suggestion is a SEARCH, not a text edit.
            // Setting `query` alone only moves the text into the field: while
            // the search field is first responder, SwiftUI's searchable just
            // updates its value, so nothing re-runs and the user is left
            // pressing Return to make anything happen. Copy AND commit.
            //
            // The keyboard is deliberately NOT dismissed: Apple Music keeps
            // the field focused when a suggestion is tapped, and dropping it
            // here slammed the keyboard shut on every tap.
            query = term
            catalog.search(term)
        } label: {
            HStack(spacing: 9) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(.secondary)
                    .frame(width: 16.3)
                    // Net +6 px right of its original spot: 11 px left as asked,
                    // 12 px right, then 5 px right more.
                    .offset(x: 6.0 / 3)
                highlighted(term)
                    // 17 pt: the trace's "music videos" runs 97 pt wide from
                    // x=45.7; 19 pt drew it 109 pt.
                    .font(.system(size: 17))
                    .lineLimit(1)
                    // 3 px left, independent of the icon's 11.
                    .offset(x: -3.0 / 3)
                Spacer(minLength: 0)
            }
            .frame(height: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
        // Without this a plain list insets the separator to the row's text
        // (x=45.3 here); the trace's dividers start at the row's own leading
        // inset, x=20.
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
    }

    /// The songs in the unified list, in list order — what a tap queues.
    private var playableSongs: [MediaItem] {
        catalog.rows.compactMap { row -> MediaItem? in
            if case .song(let song) = row { return song }
            return nil
        }
    }

    /// One row of the unified list.
    @ViewBuilder
    private func rowView(_ row: SearchService.SearchRow) -> some View {
        switch row {
        case .song(let song):
            // Sibling tap zones, never nested: the body plays, the dots open
            // their menu (or play, for singles). A Menu inside a Button label
            // never opens reliably — the parent swallows the tap — so the
            // dots sit beside the play button. Same 56 art, 15.0/12.6 type
            // and 76 pt pitch as featureRow via the shared featureTexts.
            HStack(spacing: 12) {
                Button { playCatalog(song, queue: playableSongs) } label: {
                    HStack(spacing: 12) {
                        ArtworkView(url: song.artworkURL, size: 56)
                        featureTexts(title: song.title,
                                     subtitle: kindSubtitle("Song", artist: song.artistName))
                    }
                }
                .buttonStyle(.plain)
                Spacer(minLength: 8)
                // Matching a catalog row to a full-length source costs one
                // upstream search, so show it rather than look frozen.
                if resolvingItemID == song.id {
                    ProgressView().controlSize(.small)
                }
                // MENU OVERHAUL: search rows follow the catalog spec —
                // [Add to Library | Share] strip, then Go to Album. Add to
                // Library persists the row to the metadata DB (idempotent);
                // the library rescan keeps catalog rows (see planScan).
                if let dotsAlbum = albumForSong(song) {
                    NativeDotsMenu(
                        hasAlbum: true,
                        onPlay: { playCatalog(song, queue: playableSongs) },
                        onGoToAlbum: { openAlbum = dotsAlbum },
                        onAddToPlaylist: { pendingAdd = PendingPlaylistAdd(items: [song]) },
                        addToLibrary: { DatabaseStore.addToLibrary([song]) },
                        shareItems: { ShareKit.items(for: song) }
                    )
                    .frame(width: 32, height: 44)
                } else {
                    NativeDotsMenu(
                        hasAlbum: false,
                        onPlay: { playCatalog(song, queue: playableSongs) },
                        onGoToAlbum: {},
                        onAddToPlaylist: { pendingAdd = PendingPlaylistAdd(items: [song]) },
                        addToLibrary: { DatabaseStore.addToLibrary([song]) },
                        shareItems: { ShareKit.items(for: song) }
                    )
                    .frame(width: 32, height: 44)
                }
            }
            .padding(.vertical, 10)
            .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
            .contentShape(Rectangle())

        case .album(let album):
            // The chevron is drawn here rather than left to the NavigationLink.
            // A list's own disclosure indicator cannot be nudged at all. Measured
            // against the trace after drawing our own: the glyph lands 2 px left
            // of the trace's at the row's trailing edge and level with it, so the
            // correction is +2 px in x and nothing in y — 2/3 pt, which at 3×
            // still lands on a whole pixel.
            Button { openAlbum = album } label: {
                featureRow(artworkURL: album.artworkURL,
                           title: album.title,
                           subtitle: albumRowSubtitle(album),
                           isExplicit: album.isExplicit) {
                    chevron()
                }
            }
            .buttonStyle(.plain)

        case .ranked(let item) where item.kind == "album":
            // Albums lead somewhere, so they get the chevron whichever surface
            // found them — Apple's ranked list or the album search.
            Button { openAlbum = catalog.album(for: item) } label: {
                featureRow(artworkURL: item.artworkURL,
                           title: item.title,
                           subtitle: item.subtitle,
                           isExplicit: item.isExplicit) {
                    chevron()
                }
            }
            .buttonStyle(.plain)

        case .ranked(let item) where item.kind == "artist":
            // Direct destination link: opens the artist screen. The system
            // chevron is the row's only chevron.
            NavigationLink {
                OnlineArtistView(artist: OnlineArtist(provider: .itunes,
                                                      artistID: item.id,
                                                      name: item.title,
                                                      artworkURL: item.artworkURL,
                                                      subtitle: item.subtitle))
            } label: {
                featureRow(artworkURL: item.artworkURL,
                           title: item.title,
                           subtitle: item.subtitle,
                           circularArtwork: true) {
                    EmptyView()
                }
            }

        case .ranked(let item) where item.kind == "playlist":
            // Playlists open the playlist screen: the row's own id (Apple's
            // `pl.…`) is what the page and its track list key on, and the
            // tracks are the ordinary catalog rows, so a playlist is as
            // playable as an album. It used to be a dead tap with a chevron.
            NavigationLink {
                OnlinePlaylistView(playlist: OnlinePlaylist(id: item.id,
                                                            title: item.title,
                                                            curator: AppleSearchRanking.artist(from: item.subtitle),
                                                            subtitle: item.subtitle,
                                                            artworkURL: item.artworkURL,
                                                            url: item.url,
                                                            isExplicit: item.isExplicit))
            } label: {
                featureRow(artworkURL: item.artworkURL,
                           title: item.title,
                           subtitle: item.subtitle,
                           isExplicit: item.isExplicit) {
                    chevron()
                }
            }
            .buttonStyle(.plain)

        case .ranked(let item):
            // Leftover kinds (music videos): Apple ranked them and we can
            // describe them, but we cannot play them. White 3-dot, fixed at
            // the trailing edge, offering Apple Music rather than a dead end.
            featureRow(artworkURL: item.artworkURL,
                       title: item.title,
                       subtitle: item.subtitle) {
                rowMenu {
                    if let url = item.url {
                        Link(destination: url) {
                            Label("Open in Apple Music", systemImage: "arrow.up.right.square")
                        }
                    }
                }
            }
        }
    }

    /// The 3-dot glyph: white, in a fixed 32×44 frame so its x never moves
    /// with the title length. The Spacer inside featureRow pins it trailing.
    /// contentShape is load-bearing: an Image only hit-tests its drawn glyph
    /// pixels, which makes the dots feel dead — this makes the whole 32×44
    /// frame tappable.
    private var dotsGlyph: some View {
        Image(systemName: "ellipsis")
            .foregroundStyle(.white)
            .frame(width: 32, height: 44)
            .contentShape(Rectangle())
    }

    /// Apple-style kind subtitle: "Song · Kanye West", "Album · Playboi Carti".
    /// The row says what the hit *is*, not just who made it.
    private func kindSubtitle(_ kind: String, artist: String) -> String {
        artist.isEmpty ? kind : "\(kind) · \(artist)"
    }

    /// Query highlight: the letters typed so far render full white, the rest
    /// at 50% — Apple's search-result treatment. Every match lights up, not
    /// just the first; with no query (or no match) the text keeps `base`.
    private func highlighted(_ text: String, base: Color = .white) -> Text {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return Text(text).foregroundStyle(base) }
        var out = Text("")
        var rest = text[...]
        var found = false
        while let r = rest.range(of: q, options: [.caseInsensitive, .diacriticInsensitive]) {
            found = true
            out = out
                + Text(String(rest[..<r.lowerBound])).foregroundStyle(base.opacity(0.5))
                + Text(String(rest[r])).foregroundStyle(.white)
            rest = rest[r.upperBound...]
        }
        guard found else { return Text(text).foregroundStyle(base) }
        return out + Text(String(rest)).foregroundStyle(base.opacity(0.5))
    }

    /// The album in the current results this song belongs to, if any.
    private func albumForSong(_ song: MediaItem) -> OnlineAlbum? {
        guard let albumTitle = song.albumTitle, !albumTitle.isEmpty else { return nil }
        let key = CatalogMerge.matchKey(title: albumTitle, artist: song.artistName)
        return catalog.albums.first {
            CatalogMerge.matchKey(title: $0.title, artist: $0.artistName) == key
        }
    }

    /// The 3-dot menu for rows that cannot play. Songs use `songDots`.
    private func rowMenu<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        Menu {
            content()
        } label: {
            dotsGlyph
        }
    }

    /// The Library half of search, extracted from `body` for the same reason as
    /// the Apple Music half below.
    @ViewBuilder
    private var librarySections: some View {
        // Library albums
        if !albumHits.isEmpty {
            Section("Library — Albums") {
                ForEach(albumHits) { album in
                    NavigationLink {
                        LocalAlbumView(album: album)
                    } label: {
                        resultRow(artworkURL: album.artworkURL,
                                  title: album.title,
                                  subtitle: kindSubtitle("Album", artist: album.artistName))
                    }
                    .contextMenu {
                        addToPlaylistButton(album.tracks)
                        // Same text card the album screen shares (title line
                        // + full numbered tracklist in canonical order).
                        Button {
                            let ordered = AlbumPresentation.canonicalOrder(album.tracks)
                            let list = ordered.enumerated()
                                .map { "\($0.offset + 1). \($0.element.title)" }
                                .joined(separator: "\n")
                            ShareKit.present(["\(album.title) — \(album.artistName)\n\n\(list)"])
                        } label: {
                            Label("Share…", systemImage: "square.and.arrow.up")
                        }
                    }
                    .listRowBackground(Color.clear)
                }
            }
        }
        // Library songs
        if !songHits.isEmpty {
            Section("Library — Songs") {
                ForEach(songHits) { song in
                    Button { playLocal(song) } label: {
                        resultRow(artworkURL: song.artworkURL,
                                  title: song.title,
                                  subtitle: kindSubtitle("Song", artist: song.artistName))
                    }
                    .buttonStyle(.plain)
                    .contentShape(Rectangle())
                    .contextMenu {
                        addToPlaylistButton([song])
                        Button { ShareKit.present(["\(song.title) — \(song.artistName)"]) } label: {
                            Label("Share…", systemImage: "square.and.arrow.up")
                        }
                    }
                    .listRowBackground(Color.clear)
                }
            }
        }
    }

    /// The Apple Music half of the list, in pieces. These were inline in
    /// `SearchView.body` until that body outgrew what the type checker will
    /// build in reasonable time — it failed outright once the suggestion rows
    /// and the explicit badge were added, with no line to point at beyond
    /// `var body`.
    @ViewBuilder
    private var suggestionSection: some View {
        Section {
            ForEach(catalog.suggestions, id: \.self) { term in
                suggestionRow(term)
            }
        }
    }

    @ViewBuilder
    private var resultsSection: some View {
        Section {
            ForEach(catalog.rows) { row in
                rowView(row)
                    .listRowBackground(Color.clear)
                    // The trace has rows starting at 20 pt (artwork at x=60 px);
                    // a plain list insets to 16.
                    .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
            }
        }
    }

    @ViewBuilder
    private var moduleResultSections: some View {
        ForEach(moduleSections) { section in
            Section(section.name) {
                ForEach(section.hits) { song in
                    Button { playModule(song, in: section) } label: {
                        resultRow(artworkURL: song.artworkURL,
                                  title: song.title,
                                  subtitle: kindSubtitle("Song", artist: song.artistName))
                    }
                    .buttonStyle(.plain)
                    .contentShape(Rectangle())
                    .contextMenu {
                        addToPlaylistButton([song])
                        Button { ShareKit.present(["\(song.title) — \(song.artistName)"]) } label: {
                            Label("Share…", systemImage: "square.and.arrow.up")
                        }
                    }
                    .listRowBackground(Color.clear)
                }
            }
        }
    }

    /// The explicit badge: a 12 × 12 pt rounded square, radius 2 pt, filled
    /// #8E8E8E with the E knocked out to the background.
    ///
    /// Measured off the trace (36 × 36 px, rx=6, fill 142), then measured again in
    /// our own capture, which is where the offsets come from: our badge was 5 px
    /// right of the trace's with a 25 px gap where the trace has 20, so it came
    /// back 5 px, and its centre sat 0.5 px below the title's ink centre where the
    /// trace's sits 3 px above, so it rose 3.5 px. That landed the gap and the top
    /// edge exactly, and then off by 4 px in absolute x — our "MUSIC" renders 4 px
    /// wider than the trace's, and the badge follows the text, so it takes the 4 px
    /// itself to sit where the trace draws it — plus 1 px up of centre.
    ///
    /// Thirds of a point throughout: the trace is a 3× capture, so at 3× these land
    /// on whole pixels.
    private func explicitBadge() -> some View {
        Text("E")
            .font(.system(size: 9.4, weight: .heavy))
            .foregroundStyle(.black)
            .frame(width: 12, height: 12)
            .background(Color(red: 142 / 255, green: 142 / 255, blue: 142 / 255),
                        in: RoundedRectangle(cornerRadius: 2))
            .offset(x: -4.0 / 3, y: -2.5 / 3)
    }

    /// The subtitle a search-list album row carries: **Apple's own wording for
    /// this list**, `Album · Artist`. That is what its ranked payload sends for
    /// an album — and what the trace draws, "Album · Playboi Carti".
    ///
    /// Deliberately not `OnlineAlbum.subtitle`, whose "Artist · Year · N songs"
    /// is the album *screen's* summary: borrowed into the list it read
    /// "Playboi Carti · 30 songs", 424 px of ink against the trace's 362. The
    /// model keeps its summary; only the list stops using it.
    private func albumRowSubtitle(_ album: OnlineAlbum) -> String {
        album.artistName.isEmpty ? "Album" : "Album · \(album.artistName)"
    }

    /// The row's disclosure chevron. Drawn rather than left to the
    /// `NavigationLink`, because a list's own indicator cannot be nudged at all.
    ///
    /// Colour and weight, not size — but sized up 2 px on request. The trace's
    /// chevron measures 20 × 35 px at every threshold, exactly what our 14 pt
    /// glyph measured; what differed was its ink: 229 px at grey 117 where ours
    /// was 307 at grey 59, a bolder, dimmer chevron. `.tertiary` → white 0.50 and
    /// `.semibold` → `.medium` brought that to 265 px at grey 110. The extra 2 px
    /// of height is vertical-only so the exact x and width are untouched.
    ///
    /// Shared, so an album row and a ranked *album* row are the same glyph in the
    /// same place.
    private func chevron() -> some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Color(white: 0.50))
            .scaleEffect(y: 39.0 / 37.0)
            .offset(x: 2.0 / 3, y: 0)
    }

    /// The text half of a feature row — 15.0 title + E badge, 12.6 subtitle.
    /// Shared by featureRow and the song row so the two can never drift.
    /// (15.5 → 15.2 → 15.0: trace "MUSIC" 135 px wide, 32 px cap; 13 → 12.6:
    /// 13 × 362/373 = 12.62 against the trace's "Album · Playboi Carti".)
    private func featureTexts(title: String, subtitle: String, isExplicit: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 7) {
                Text(title).font(.system(size: 15.0)).foregroundStyle(.white).lineLimit(1)
                if isExplicit { explicitBadge() }
            }
            Text(subtitle).font(.system(size: 12.6)).foregroundStyle(.secondary).lineLimit(1)
        }
    }

    /// A 56 pt feature row — albums, songs, singles, playlists, artists and
    /// music videos all share one row: 168 px artwork on a 76 pt pitch.
    /// Albums keep exactly this (correct, untouched); songs were on a smaller
    /// row before and now match the artist size. `circularArtwork` gives
    /// artist rows Apple's circle crop.
    private func featureRow<Trailing: View>(artworkURL: URL?,
                                            title: String,
                                            subtitle: String,
                                            isExplicit: Bool = false,
                                            circularArtwork: Bool = false,
                                            @ViewBuilder trailing: () -> Trailing) -> some View {
        HStack(spacing: 12) {
            ArtworkView(url: artworkURL, size: 56, circular: circularArtwork)
            featureTexts(title: title, subtitle: subtitle, isExplicit: isExplicit)
            Spacer(minLength: 8)
            trailing()
        }
        // The trace's rows are 228 px apart with 168 px artwork: 56 pt of art on
        // a 76 pt pitch, i.e. 20 pt of clear space between rows. Without this
        // the rows sat edge to edge on the rows' own 56 pt.
        // The trace's row dividers span the full width from the 20 pt inset,
        // not the text-inset default a plain list uses.
        .padding(.vertical, 10)
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
        .contentShape(Rectangle())
    }

    /// Library and module rows in this tab: same 56 art as the feature rows so
    /// every result in Search shares one artwork size.
    private func resultRow(artworkURL: URL?, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            ArtworkView(url: artworkURL, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).foregroundStyle(.white).lineLimit(1)
                Text(subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
        }
        .contentShape(Rectangle())
    }
}

// MARK: - Favorites (favorited SONGS — the star is per-track, like Apple Music)

/// The Favorites screen IS the full album-detail view, built from the
/// favorited songs: album-style header (Favorites/Mixed, first cover), play +
/// shuffle pills, tap-to-play rows, per-track Add to Playlist…, and
/// swipe-to-Remove (deletes the favorite, same as unstarring). Empty state
/// keeps the old illustration.
struct FavoritesView: View {
    @ObservedObject private var favorites = FavoritesStore.shared
    @ObservedObject private var index = LocalSearchIndex.shared
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var pendingAdd: PendingPlaylistAdd?

    private var items: [MediaItem] {
        index.songs.filter { favorites.isFavorite(songID: $0.id) }
    }

    /// The favorites list rendered as an ordered playlist-style album: rows
    /// numbered 1…n, flat (no disc headers), swipe-to-remove.
    private var favoritesAlbum: Album {
        let songs = items.enumerated().map { index, track in
            Song(number: index + 1,
                 title: track.title,
                 durationSeconds: Int((track.duration ?? 0).rounded()),
                 backendIndex: index,
                 sourceID: track.id,
                 discNumber: nil)
        }
        let totalMinutes = Int(items.compactMap(\.duration).reduce(0, +) / 60)
        let label = songs.count == 1 ? "song" : "songs"
        return Album(title: "Favorites",
                     artists: "Mixed",
                     metadata: "\(songs.count) \(label), \(totalMinutes) minutes",
                     songs: songs,
                     artworkURL: items.first?.artworkURL)
    }

    var body: some View {
        Group {
            if items.isEmpty {
                emptyList
            } else {
                AlbumDetailView(
                    album: favoritesAlbum,
                    onPlay: { start(shuffled: false) },
                    onShuffle: { start(shuffled: true) },
                    onSelectSong: { index in playAt(index) },
                    onAddSongToPlaylist: { song in
                        guard let track = items.first(where: { $0.id == song.sourceID }) else { return }
                        pendingAdd = PendingPlaylistAdd(items: [track])
                    },
                    onDeleteSong: { song in
                        // Swipe-to-remove = unfavorite the song.
                        if let id = song.sourceID { favorites.toggle(songID: id) }
                    }
                )
                .sheet(item: $pendingAdd) { add in
                    AddToPlaylistSheet(items: add.items)
                }
            }
        }
    }

    private var emptyList: some View {
        VStack(spacing: 10) {
            Image(systemName: "star")
                .font(.system(size: 34))
                .foregroundStyle(.white.opacity(0.4))
            Text("No favorites yet")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white.opacity(0.55))
            Text("Star a song from its album or the Now Playing screen and it lands here.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 40)
    }

    private func start(shuffled: Bool) {
        guard !items.isEmpty else { return }
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<items.count) : 0
        Task { try? await player.play(items[first], queue: items) }
    }

    private func playAt(_ index: Int) {
        guard items.indices.contains(index) else { return }
        Task { try? await player.play(items[index], queue: items) }
    }
}
