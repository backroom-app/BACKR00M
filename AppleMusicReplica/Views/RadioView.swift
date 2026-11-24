import SwiftUI
import os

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
                .opacity(hidden ? 0 : 1)
            Button(action: openSettings) { Image(systemName: "ellipsis").foregroundStyle(.white) }
                .accessibilityLabel("Settings")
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
    @State private var summary = PlayHistoryStore.StatsSummary.empty
    @State private var summaryLoaded = false
    @State private var window: PlayHistoryStore.StatsWindow = .months1
    @State private var artistsLayout: PageLayout = .grid
    @State private var albumsLayout: PageLayout = .grid
    @State private var songsLayout: PageLayout = .list
    @State private var pendingAdd: PendingPlaylistAdd?
    @State private var playError: String?
    private static let playLog = Logger(subsystem: "backroom", category: "stats-play")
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
    @State private var hapticFired = false
    private static let armHaptic = UIImpactFeedbackGenerator(style: .soft)

    private func fireArmHaptic() {
        guard !hapticFired else { return }
        hapticFired = true
        Self.armHaptic.impactOccurred(intensity: 0.5)
        Self.armHaptic.prepare()
    }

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
    @State private var openingDx: CGFloat = 0

    private func swipeChanged(_ dx: CGFloat) {
        if swipeIsHorizontal == nil {
            swipeIsHorizontal = true
            hapticFired = false
            Self.armHaptic.prepare()
            dragBase = 0
            caught = pendingPage != nil
            heldNeighbor = nil
            // Caught mid-slide: stop the page where it is (estimated from the
            // spring's progress) and let this drag carry on from there, either way.
            if pendingPage != nil {
                pendingPage = nil   // its completion must not land the page now
                dragBase = slideDirection * pageWidth * PageSwipeLanding.slideProgress(since: slideStart)
            }
        }
        rawDx = dx
        if openingDx == 0 { openingDx = dx }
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
            fireArmHaptic()
        } else if armed, abs(dx) < armAt * 0.6 {
            armed = false
        }
        syncTitle()
    }

    private func swipeEnded(_ velocity: CGFloat) {
        defer { swipeIsHorizontal = nil; armed = false; caught = false; hapticFired = false }
        let pages = Page.allCases
        let index = pages.firstIndex(of: page) ?? 0
        let target = PageSwipeLanding.target(index: index, count: pages.count, dragX: dragX, velocity: velocity,
                                             armed: armed, caught: caught, rawDx: rawDx, slideDirection: slideDirection,
                                             openingDx: openingDx)
        openingDx = 0
        TouchLog.log("stats swipe ended dx=\(Int(dragX)) v=\(Int(velocity)) armed=\(armed) caught=\(caught) \(index)->\(target)")
        if target != index { StatsSwipeTip().invalidate(reason: .actionPerformed) }
        guard target != index else {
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
        fireArmHaptic()
        let direction: CGFloat = target > index ? -1 : 1
        pendingPage = pages[target]
        slideStart = Date()
        slideDirection = direction
        // Slide until the neighbour sits exactly in place, then make it the
        // page — no second slide-in.
        withAnimation(PageSwipeLanding.slide) {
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
        VStack(alignment: .leading, spacing: 0) {
            if let playError {
                Text(playError)
                    .font(.footnote).foregroundStyle(.orange)
                    .padding(.horizontal, 20)
            }
            switch page {
            case .overview: overviewPage(summary)
            case .artists: artistsPage(summary)
            case .albums: albumsPage(summary)
            case .songs: songsPage(summary)
            }
        }
    }

    private func playStatsSong(_ track: MediaItem, queue: [MediaItem]) {
        playError = nil
        Task {
            do { try await MusicBackend.shared.player.play(track, queue: queue) }
            catch {
                let reason = (error as? PlaybackCoordinator.PlaybackError)?.reason
                    ?? error.localizedDescription
                Self.playLog.error("title=\(track.title, privacy: .public) artist=\(track.artistName, privacy: .public) reason=\(reason, privacy: .public)")
                playError = reason
            }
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
            .usesToolbarBackgroundSetting()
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
            .task(id: StatsKey(window: window, revision: history.statsRevision)) {
                await refreshSummary()
            }
        }
        .tint(nil)
    }

    private struct StatsKey: Equatable {
        let window: PlayHistoryStore.StatsWindow
        let revision: Int
    }

    private func refreshSummary() async {
        if summaryLoaded {
            try? await Task.sleep(nanoseconds: 600_000_000)
            guard !Task.isCancelled else { return }
        }
        let entries = history.entries
        let window = window
        let result = await Task.detached(priority: .userInitiated) {
            PlayHistoryStore.tally(entries: entries, window: window, sortBy: .streams)
        }.value
        guard !Task.isCancelled else { return }
        summary = result
        summaryLoaded = true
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
                    .foregroundStyle(.white)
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
                playStatsSong(track, queue: [track])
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
                        playStatsSong(row.track, queue: queue)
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
                    playStatsSong(row.track, queue: queue)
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
                playStatsSong(entry.item, queue: [entry.item])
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
            .map { "\($0.offset + 1). \(ShareText.card($0.element.track.title, $0.element.track.artistName)) (\($0.element.playCount)x)" }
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

/// Horizontal-only page swipe as a real UIKit pan (Now Playing's skip swipe
/// works the same way). It begins only when the drag is clearly horizontal,
/// and `cancelsTouchesInView` then cancels the touch in whatever row the
/// finger started on, so a swipe never ends as a tap. Vertical drags fail it
/// immediately and the scroll view scrolls as usual.
struct HorizontalPageSwipe: UIGestureRecognizerRepresentable {
    let onChanged: (CGFloat) -> Void
    let onEnded: (CGFloat) -> Void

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
        case .ended: onEnded(pan.velocity(in: pan.view).x)
        case .cancelled, .failed:
            TouchLog.log("page swipe \(pan.state == .failed ? "failed" : "cancelled")")
            onEnded(0)
        default: break
        }
    }

    final class Coordinator: NSObject, UIGestureRecognizerDelegate {
        func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool {
            guard let pan = gesture as? UIPanGestureRecognizer else { return true }
            let v = pan.velocity(in: pan.view)
            let began = abs(v.x) > abs(v.y)
            TouchLog.log("page swipe \(began ? "began" : "refused (vertical)") vx=\(Int(v.x)) vy=\(Int(v.y))")
            return began
        }

        func gestureRecognizer(_ gesture: UIGestureRecognizer,
                               shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool {
            other.view is UIScrollView && other is UIPanGestureRecognizer
        }
    }
}


/// Which Stats page is showing: Liquid Glass dots resting just above the music
/// bar (owner), following it down into the tab bar and back up.
struct StatsPageDots: View {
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
