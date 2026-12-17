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
    private var home = HomeChrome()

    var hidden: Bool { scrolledAway }

    func setSearchCovering(_ newValue: Bool) {
        guard newValue != searchCovering else { return }
        withAnimation(.easeOut(duration: 0.2)) { searchCovering = newValue }
    }

    func setHidden(_ newValue: Bool, on place: HomeScroll, duration: Double) {
        home.scrolled(place, away: newValue)
        publish(duration)
    }

    func show(_ place: HomeScroll, duration: Double) {
        home.show(place)
        publish(duration)
    }

    private func publish(_ duration: Double) {
        let newValue = home.hidden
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
    let fadesChanges: Bool
    let fadeSeconds: Double
    let zoomGrid: AlbumZoomGrid

    var body: some View {
        SlidingPageTitle(swipe: .library, title: title, fadesChanges: fadesChanges,
                         holdsWidthOf: HomePage.shown.map(\.title) + ["Inbox"])
            .albumZoomAnchor(id: Self.zoomID, in: zoomGrid)
            .opacity(chrome.hidden ? 0 : 1)
            .opacity(chrome.searchCovering ? 0 : 1)
            // Not strictly needed now that setHidden opens the transaction,
            // but harmless and keeps the fade correct if the value ever
            // arrives from a non-animated path.
            .animation(.easeOut(duration: fadeSeconds), value: chrome.hidden)
    }
}

private struct LibraryToastBar: View {
    @ObservedObject var chrome: LibraryChromeState

    var body: some View {
        Color.clear.toastTopBarHidden(chrome.hidden)
    }
}

struct HomeScrollFade: ViewModifier {
    let place: HomeScroll
    static let trigger = Design.Library.homeFadeTrigger
    static let seconds = 0.15

    func body(content: Content) -> some View {
        content.onScrollGeometryChange(for: CGFloat.self) {
            $0.contentOffset.y + $0.contentInsets.top
        } action: { _, offset in
            LibraryChromeState.shared.setHidden(offset > Self.trigger, on: place, duration: Self.seconds)
        }
    }
}

private struct LibraryTrailingToolbar: ToolbarContent {
    let page: Int
    @ObservedObject var chrome: LibraryChromeState
    @Binding var editing: Bool
    let open: (HomePage.TopButton) -> Void

    private var finishing: Bool {
        HomePage.topBarButtons(on: HomePage.shown[page], editingPins: editing, scrolledAway: chrome.hidden,
                               covered: chrome.searchCovering).contains(.finishEditing)
    }

    var body: some ToolbarContent {
        if finishing {
            ToolbarItem(placement: .topBarTrailing) {
                TopBarCheckmark(label: HomePage.TopButton.finishEditing.label) {
                    withAnimation(.smooth(duration: 0.3)) { editing = false }
                    TouchLog.log("library pins edit ended")
                }
            }
        } else {
            ToolbarItem(placement: .topBarTrailing) {
                SlidingTopBarButtons(swipe: .library, page: page, slots: HomePage.topBarSlots) { index in
                    HomeTopBarButtons(page: HomePage.shown[index], chrome: chrome, open: open)
                }
            }
            .sharedBackgroundVisibility(.hidden)
        }
    }
}

private struct HomeTopBarButtons: View {
    let page: HomePage
    @ObservedObject var chrome: LibraryChromeState
    #if DEBUG
    @ObservedObject private var inbox = SocialInboxState.shared
    #endif
    let open: (HomePage.TopButton) -> Void

    var body: some View {
        let buttons = HomePage.topBarButtons(on: page, editingPins: false, scrolledAway: chrome.hidden, covered: chrome.searchCovering)
        ForEach(buttons, id: \.self) { button in
            shown(button).transition(.opacity)
        }
    }

    @ViewBuilder
    private func shown(_ button: HomePage.TopButton) -> some View {
        switch button {
        case .settings:
            SettingsTopBarButton(look: .sliding) { open(button) }
        case .favorites:
            TopBarButton(systemName: button.symbol(favorites: LibraryState.shared.favorites.count) ?? "",
                         label: button.label, look: .sliding) { open(button) }
        #if DEBUG
        case .inbox:
            TopBarButton(systemName: SocialInboxState.shared.open ? "chevron.down" : "chevron.up",
                         label: button.label, look: .sliding) { open(button) }
        case .findFriends:
            SocialFindButton()
        case .profile:
            SocialMeButton()
        #endif
        default:
            EmptyView()
        }
    }
}

private struct LibraryImportToasts: View {
    @Binding var notice: Notice?

    var body: some View {
        Color.clear.toast($notice)
    }
}

@MainActor
final class HomeUnread: ObservableObject {
    static let shared = HomeUnread()
    @Published private(set) var count = 0
    #if DEBUG
    private var account: AnyCancellable?
    private var reader: String??
    #endif

    private init() {
        #if DEBUG
        SocialInboxState.shared.$unread.assign(to: &$count)
        account = CreateService.shared.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in self?.follow() }
        follow()
        #endif
    }

    #if DEBUG
    private func follow() {
        let now = CreateService.shared.socialUserID
        guard reader != .some(now) else { return }
        reader = .some(now)
        Task { await SocialInboxState.shared.refresh() }
    }
    #endif
}

struct LibraryView: View {
    // Music-style chrome: big leading "Library" + trailing buttons as plain
    // toolbar items; fixed-length fade fired by scroll start.
    @State private var askingToShare = false
    @State private var libraryPage = HomePage.shown.firstIndex { "\($0)" == LaunchHooks.homePage } ?? 0
    // Timed chrome (matches the reference app: fixed-length fade fired by scroll start —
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
    @State private var importNotice: Notice?
    private let fadeSeconds = HomeScrollFade.seconds
    private let pullSearchDistance: CGFloat = 60
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject private var pinEdit = PinEditMode.shared
    @State private var zoomGrid = AlbumZoomGrid()
    @State private var showSettings = LaunchHooks.screen?.pushesSettings ?? false
    #if DEBUG
    @ObservedObject private var socialInbox = SocialInboxState.shared
    #endif

    var body: some View {
        return NavigationStack {
            SwipePager(count: HomePage.shown.count, page: $libraryPage, dots: true, onSlide: { slide in
                PageTitleSwipe.library.follow(slide, title: Self.pageTitle)
            }) { index in
                switch HomePage.shown[index] {
                case .library:
                    libraryScroll
                case .social:
                    #if DEBUG
                    SocialView()
                    #endif
                }
            }
            .onAppear { atRoot = true }
            .onDisappear { atRoot = false }
            .modifier(AudioImportPicker(isPresented: $importing))
            .background(LibraryImportToasts(notice: $importNotice))
            .background(LibraryToastBar(chrome: chrome))
            .background(Color.black)
            .onChange(of: libraryPage, initial: true) {
                #if DEBUG
                TouchLog.log("library page \(HomePage.shown[libraryPage])")
                #endif
                showChrome()
                #if DEBUG
                if SharePromptMemory.socialOpened(HomePage.shown[libraryPage]) { askingToShare = true }
                #endif
            }
            #if DEBUG
            .modifier(SharePromptAlert(asking: $askingToShare))
            #endif
            .onReceive(AppRouter.shared.$recapPending) { pending in
                if pending, let social = HomePage.shown.firstIndex(of: .social) { libraryPage = social }
            }
            #if DEBUG
            .onChange(of: socialInbox.open) { showChrome() }
            #endif
            .onReceive(AppRouter.shared.tappedAgain.filter { $0 == .library }) { _ in tappedAgain() }
            .modifier(LibraryJumpDestination())
            #if DEBUG
            .modifier(SocialRouteDestination())
            #endif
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
                    importNotice = await LibraryState.shared.importFiles([url]).failureNotice
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .hidesToolbarBackground()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    LibraryTitleItem(chrome: chrome, title: Self.pageTitle(libraryPage),
                                     fadesChanges: HomePage.shown[libraryPage] == .social,
                                     fadeSeconds: fadeSeconds, zoomGrid: zoomGrid)
                }
                .sharedBackgroundVisibility(.hidden)
                LibraryTrailingToolbar(page: libraryPage, chrome: chrome, editing: $pinEdit.editing, open: openTopButton)
            }
            .pageDestination(isPresented: $showSettings) { BackendSettingsView() }
            .pageDestination(isPresented: $showFavorites) { FavoritesView() }
            .sheet(isPresented: $showLibraryImport) { ImportLibrarySheet() }
            .pageDestination(isPresented: $pinEdit.showingHistory) { PinHistoryView() }
            .albumDeleteAlerts($albumPendingDeletion)
            #if DEBUG
            .environment(\.socialZoom, zoomGrid)
            #endif
        }
        .tint(nil)
    }

    private func showChrome() {
        #if DEBUG
        let inboxOpen = SocialInboxState.shared.open
        #else
        let inboxOpen = false
        #endif
        chrome.show(HomeScroll.shown(HomePage.shown[libraryPage], inboxOpen: inboxOpen), duration: fadeSeconds)
    }

    private static func pageTitle(_ index: Int) -> String {
        #if DEBUG
        if HomePage.shown[index] == .social, SocialInboxState.shared.open { return "Inbox" }
        #endif
        return HomePage.shown[index].title
    }

    private func openTopButton(_ button: HomePage.TopButton) {
        switch button {
        case .favorites: showFavorites = true
        case .settings: showSettings = true
        case .inbox:
            #if DEBUG
            SocialInboxState.shared.toggle()
            #endif
        case .finishEditing, .findFriends, .profile: break
        }
    }

    private func tappedAgain() {
        switch HomePage.tapAgain(on: HomePage.shown[libraryPage], atRoot: atRoot, searchOpen: chrome.searchCovering) {
        case .openSearch:
            openSearch()
        case .toggleInbox:
            #if DEBUG
            SocialInboxState.shared.toggle()
            #endif
        case .nothing:
            break
        }
    }

    private var libraryScroll: some View {
        ScrollView {
            VStack(spacing: 0) {
                if LibraryEmpty.shows(loaded: LibraryState.shared.isLoaded, albums: LibraryState.shared.albumIDs.count,
                                      playlists: LibraryState.shared.playlistIDs.count,
                                      favorites: LibraryState.shared.favorites.count) {
                    emptyAlbumsHint
                } else {
                    LibraryHome(editing: pinEdit.editing, zoomGrid: zoomGrid, onAddToPlaylist: { AddToPlaylist.present($0) },
                                onDelete: { albumPendingDeletion = $0 })
                }
            }
            .pullDownToOpen(distance: pullSearchDistance) { openSearch() }
            .albumZoomProbe(zoomGrid)
        }
        .scrollBounceBehavior(.always, axes: .vertical)
        .background(Color.black)
        .ignoresSafeArea(.keyboard)
        .modifier(HomeScrollFade(place: .library))
        .screenMark(.libraryHome)
    }

    @State private var showFavorites = false
    @State private var importing = false
    @State private var showLibraryImport = false
    @State private var atRoot = true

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
        VStack(spacing: Design.Space.s) {
            Image(icon: "music.note")
                .font(.system(size: Design.Library.emptyAlbumsIcon))
                .foregroundStyle(Palette.secondaryText)
                .padding(.bottom, Design.Space.m)
            Text("No music yet")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
            Text("Import songs, or put them in Files → On My iPhone → Music. Swipe down to open Search.")
                .font(.footnote)
                .foregroundStyle(Palette.secondaryText)
                .multilineTextAlignment(.center)
            HStack(spacing: Design.Library.importButtonGap) {
                Button { importing = true } label: {
                    Label("Import Audio", icon: "square.and.arrow.down")
                        .frame(width: Design.Library.emptyButtonWidth, height: Design.Library.emptyButtonHeight)
                }
                .buttonStyle(.universal)
                Button { showLibraryImport = true } label: {
                    Label("Import Library", icon: "music.note.list")
                        .frame(width: Design.Library.emptyButtonWidth, height: Design.Library.emptyButtonHeight)
                }
                .buttonStyle(.universal)
            }
            .fixedSize()
            .padding(.top, Design.Library.emptyButtonsTop)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Design.Library.emptyStateTop)
        .padding(.horizontal, Design.Page.messageSide)
    }
}
