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

/// The top-right buttons for the current page. The first slot is shared
/// (checkmark while editing pins on Library, search on Social) so its glass stays and its icon
/// crossfades; Social's picture splits off into its own glass. The slot
/// observes the chrome itself, so its glass hides with the button on scroll
/// without re-running LibraryView.body.
private struct LibraryTrailingToolbar: ToolbarContent {
    let page: HomePage
    @ObservedObject var chrome: LibraryChromeState
    @ObservedObject var shown: FloatingMorph
    @Binding var editing: Bool
    let fadeSeconds: Double

    private var firstGlass: Visibility {
        switch page {
        case .library: !editing || chrome.searchCovering || shown.pill < 0.5 ? .hidden : .visible
        case .social: chrome.searchCovering ? .hidden : .visible
        case .settings: .hidden
        }
    }

    var body: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            ZStack {
                #if DEBUG
                if page == .social {
                    SocialFindButton().transition(.opacity)
                }
                #endif
                if page != .social {
                    LibraryEditItem(chrome: chrome, shown: shown, editing: $editing, fadeSeconds: fadeSeconds)
                        .transition(.opacity)
                }
            }
        }
        .sharedBackgroundVisibility(firstGlass)
        #if DEBUG
        if page == .social {
            ToolbarSpacer(.fixed, placement: .topBarTrailing)
            ToolbarItem(placement: .topBarTrailing) { SocialMeButton() }
                .sharedBackgroundVisibility(.hidden)
        }
        #endif
    }
}

private struct LibraryEditItem: View {
    @ObservedObject var chrome: LibraryChromeState
    @ObservedObject var shown: FloatingMorph
    @Binding var editing: Bool
    let fadeSeconds: Double

    var body: some View {
        if editing {
            TopBarButton(systemName: "checkmark", label: "Finish Editing") {
                withAnimation(.smooth(duration: 0.3)) { editing = false }
                TouchLog.log("library pins edit ended")
            }
            .opacity(chrome.searchCovering ? 0 : 1)
            .opacity(shown.pill)
            .disabled(shown.pill < 0.5)
            .animation(.easeOut(duration: fadeSeconds), value: chrome.hidden)
        }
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

@MainActor
private final class HomeCircleSwipe: ObservableObject {
    @Published private(set) var fade = FloatingCircleFade(from: .library, to: .library, share: 0)

    func follow(_ page: Int, _ progress: PagerProgress) {
        let next = HomePage.floatingFade(on: HomePage.shown[page], toward: progress.neighbor.map { HomePage.shown[$0] },
                                         fraction: Double(progress.fraction))
        if fade != next { fade = next }
    }
}

@MainActor
final class HomeUnread: ObservableObject {
    static let shared = HomeUnread()
    @Published private(set) var count = 0

    private init() {
        #if DEBUG
        SocialInboxState.shared.$unread.assign(to: &$count)
        #endif
    }
}

private struct HomeCircleIcon: View {
    @ObservedObject var swipe: HomeCircleSwipe
    @ObservedObject private var unread = HomeUnread.shared

    var body: some View {
        ZStack {
            face(swipe.fade.from).opacity(1 - swipe.fade.share)
            face(swipe.fade.to).opacity(swipe.fade.share)
        }
    }

    private func face(_ page: HomePage) -> some View {
        let circle = HomePage.floatingCircle(on: page, favorites: LibraryState.shared.favorites.count, unread: unread.count)
        return HStack(spacing: 1) {
            Image(systemName: circle.symbol)
            if let count = circle.countText {
                Text(count)
                    .font(.caption2.weight(.bold))
                    .monospacedDigit()
            }
        }
    }
}

struct LibraryView: View {
    // Music-style chrome: big leading "Library" + trailing buttons as plain
    // toolbar items; fixed-length fade fired by scroll start.
    @State private var libraryPage = HomePage.shown.firstIndex { "\($0)" == LaunchHooks.homePage } ?? 0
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
    private let pullSearchDistance: CGFloat = 60
    private let library = MediaLibrary.shared
    @StateObject private var albumsFeed = LibraryAlbumsFeed()
    @Environment(\.scenePhase) private var scenePhase
    @State private var pendingAdd: PendingPlaylistAdd?
    @ObservedObject private var pinEdit = PinEditMode.shared
    private let store = PlaylistStore.shared
    @State private var creatingPlaylist = false
    @State private var draftPlaylistName = ""
    @State private var zoomGrid = AlbumZoomGrid()
    #if DEBUG
    @ObservedObject private var socialInbox = SocialInboxState.shared
    #endif

    var body: some View {
        return NavigationStack {
            SwipePager(count: HomePage.shown.count, page: $libraryPage, dots: true, onProgress: { progress in
                morph.set(Self.pill(libraryPage, progress))
                circle.follow(libraryPage, progress)
                pencil.set(Self.pencilShown(libraryPage, progress))
            }, onSlide: { slide in
                PageTitleSwipe.library.follow(slide, title: Self.pageTitle)
            }) { index in
                switch HomePage.shown[index] {
                case .library:
                    libraryScroll
                case .social:
                    #if DEBUG
                    SocialView().modifier(fadesTitle)
                    #endif
                case .settings:
                    BackendSettingsView(embedded: true, importing: $importing)
                        .modifier(fadesTitle)
                }
            }
            .floatingMorphButton(morph, label: HomePage.floatingCircle(on: HomePage.shown[libraryPage], favorites: 0, unread: 0).label,
                                 title: "Import Audio", onCircle: tapCircle, onPill: { importing = true }) {
                HomeCircleIcon(swipe: circle)
            }
            .modifier(AudioImportPicker(isPresented: $importing))
            .background(Color.black)
            .onChange(of: libraryPage, initial: true) {
                #if DEBUG
                TouchLog.log("library page \(HomePage.shown[libraryPage])")
                SocialInboxState.shared.close()
                #endif
                chrome.setHidden(false, duration: fadeSeconds)
                withAnimation(.smooth(duration: 0.35)) { toolbarPage = HomePage.shown[libraryPage] }
                morph.set(Self.pill(libraryPage, PagerProgress()))
                circle.follow(libraryPage, PagerProgress())
                pencil.set(Self.pencilShown(libraryPage, PagerProgress()))
            }
            .modifier(LibraryJumpDestination())
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    MusicFolderWatch.shared.resume()
                } else if phase == .background {
                    MusicFolderWatch.shared.stop()
                }
            }
            .task { MusicFolderWatch.shared.resume() }
            .onOpenURL { url in
                guard url.isFileURL else { return }
                Task {
                    await library.importFiles(at: [url])
                    await library.refresh()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .hidesToolbarBackground()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    LibraryTitleItem(chrome: chrome, title: Self.pageTitle(libraryPage), fadeSeconds: fadeSeconds, zoomGrid: zoomGrid)
                }
                .sharedBackgroundVisibility(.hidden)
                LibraryTrailingToolbar(page: toolbarPage, chrome: chrome, shown: pencil, editing: $pinEdit.editing, fadeSeconds: fadeSeconds)
            }
            .navigationDestination(isPresented: $showFavorites) { FavoritesView() }
            .navigationDestination(isPresented: $pinEdit.showingHistory) { PinHistoryView() }
            .alert("New Playlist", isPresented: $creatingPlaylist) {
                TextField("Name", text: $draftPlaylistName)
                Button("Create") {
                    let name = draftPlaylistName
                    draftPlaylistName = ""
                    store.create(name: name)
                }
                Button("Cancel", role: .cancel) { draftPlaylistName = "" }
            }
            .albumDeleteAlerts($albumPendingDeletion)
            .sheet(item: $pendingAdd) { add in
                AddToPlaylistSheet(items: add.items)
            }
            .task { if !library.hasScannedOnce { await library.refresh() } }
        }
        .tint(nil)
    }

    private static func pageTitle(_ index: Int) -> String {
        #if DEBUG
        if HomePage.shown[index] == .social, SocialInboxState.shared.open { return "Inbox" }
        #endif
        return HomePage.shown[index].title
    }

    private func tapCircle() {
        #if DEBUG
        if HomePage.shown[libraryPage] == .social {
            SocialInboxState.shared.toggle()
            return
        }
        #endif
        showFavorites = true
    }

    private var libraryScroll: some View {
        ScrollView {
            VStack(spacing: 0) {
                if library.albums.isEmpty, library.isFullyLoaded {
                    emptyAlbumsHint
                } else {
                    LibraryImportErrorText()
                        .padding(.horizontal, TileGrid.inset)
                    LibraryHome(editing: pinEdit.editing, zoomGrid: zoomGrid, onAddToPlaylist: presentAddToPlaylist,
                                onDelete: { albumPendingDeletion = $0 })
                }
            }
            .pullDownToOpen(distance: pullSearchDistance) { openSearch() }
        }
        .scrollBounceBehavior(.always, axes: .vertical)
        .background(Color.black)
        .ignoresSafeArea(.keyboard)
        .modifier(fadesTitle)
    }

    private var fadesTitle: LibraryTitleScrollFade {
        LibraryTitleScrollFade(chrome: chrome, trigger: fadeTriggerPts, seconds: fadeSeconds)
    }

    /// The page the top-right buttons show; set inside an animation so the
    /// icons crossfade and the glass splits or merges on a page change.
    @State private var toolbarPage: HomePage = .library
    @State private var showFavorites = false
    @State private var importing = false
    @StateObject private var morph = FloatingMorph()
    @StateObject private var circle = HomeCircleSwipe()

    @StateObject private var pencil = FloatingMorph(1)

    private static func pill(_ page: Int, _ progress: PagerProgress) -> CGFloat {
        progress.blend(on: page) { CGFloat(HomePage.floatingPill(on: HomePage.shown[$0])) }
    }

    private static func pencilShown(_ page: Int, _ progress: PagerProgress) -> CGFloat {
        1 - progress.blend(on: page) { HomePage.shown[$0] == .library ? 0 : 1 }
    }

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

    private var emptyAlbumsHint: some View {
        VStack(spacing: 6) {
            Image(systemName: "music.note")
                .font(.system(size: 44))
                .foregroundStyle(Palette.secondaryText)
                .padding(.bottom, 8)
            Text("No music yet")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
            Text("Import songs, or put them in Files → On My iPhone → Music. Swipe down to open Search.")
                .font(.footnote)
                .foregroundStyle(Palette.secondaryText)
                .multilineTextAlignment(.center)
            HStack(spacing: 14.33) {
                Button { importing = true } label: {
                    Label("Import Audio", systemImage: "square.and.arrow.down")
                        .frame(width: 132, height: 20)
                }
                .buttonStyle(.universal)
                Button { creatingPlaylist = true } label: {
                    Label("New Playlist", systemImage: "text.badge.plus")
                        .frame(width: 132, height: 20)
                }
                .buttonStyle(.universal)
            }
            .fixedSize()
            .padding(.top, 18)
            LibraryImportErrorText()
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 120)
        .padding(.horizontal, 32)
    }

    // MARK: - Album cell context menu (long-press)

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
