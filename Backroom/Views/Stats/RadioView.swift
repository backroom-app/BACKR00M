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

private struct StatsTitleItem: View {
    let title: String
    let hidden: Bool

    var body: some View {
        SlidingPageTitle(swipe: .stats, title: title, tip: hidden ? nil : StatsSwipeTip())
            .opacity(hidden ? 0 : 1)
            .animation(.easeOut(duration: 0.15), value: hidden)
    }
}

/// System toolbar items (iOS groups share + more into its own pill with its
/// own spacing). `hidden` comes from RadioView, which observes the chrome, so
/// the pill's glass hides together with the icons.
private struct StatsToolbar: ToolbarContent {
    let title: String
    let hidden: Bool
    let openHistory: () -> Void
    let openMap: () -> Void
    let share: () -> Void
    let openSettings: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            StatsTitleItem(title: title, hidden: hidden)
        }
        .sharedBackgroundVisibility(.hidden)
        ToolbarItemGroup(placement: .topBarTrailing) {
            TopBarButton(systemName: "location.fill", label: "Map", action: openMap)
                .opacity(hidden ? 0 : 1)
            TopBarButton(systemName: "clock.arrow.circlepath", label: "Library Changes", action: openHistory)
                .opacity(hidden ? 0 : 1)
            TopBarButton(systemName: "square.and.arrow.up", label: "Share History", action: share)
                .opacity(hidden ? 0 : 1)
            SettingsTopBarButton(action: openSettings)
                .opacity(hidden ? 0 : 1)
        }
        .sharedBackgroundVisibility(hidden ? .hidden : .visible)
    }
}

struct RadioView: View {
    @ObservedObject private var mod = ModSettings.shared
    @State private var askingPlaceLookup = false
    @State private var showSettings = false
    @State private var showHistory = false
    @State private var showMap = false
    @State private var askingMapTiles = false
    private let history = PlayHistory.shared
    /// Swipeable pages: totals + recent first, then artists / albums / songs.
    private enum Page: String, CaseIterable, Hashable {
        case overview, artists, albums, songs

        var ranked: Bool { self != .overview }
    }
    /// The List ↔ Grid switcher on the ranked pages — the same plain
    /// segmented control the search scope switcher uses.
    private enum PageLayout: String, CaseIterable, Identifiable {
        case list = "List"
        case grid = "Grid"

        var id: String { rawValue }
    }

    @State private var page: Page = .overview
    @State private var summary = StatsSummary.empty
    @State private var talliedWindow: StatsWindow?
    @State private var summaryVersion = 0
    @State private var days: [StatsDay] = []
    @State private var window: StatsWindow = .months1
    @State private var artistsLayout: PageLayout = .grid
    @State private var albumsLayout: PageLayout = .grid
    @State private var songsLayout: PageLayout = .list
    @State private var playError: Notice?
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
    /// Horizontal page swipe: the page follows the finger, then slides out
    /// and the neighbour slides in. Only clearly horizontal drags count, so
    /// vertical scrolling is untouched.
    @State private var swipe = PageSwipeState()
    @State private var scrolls = StatsPageScrolls()

    private var pageIndex: Int { Page.allCases.firstIndex(of: page) ?? 0 }

    private func syncTitle() {
        PageTitleSwipe.stats.follow(.init(neighbor: swipe.neighbor, drag: swipe.drag)) { title(of: Page.allCases[$0]) }
    }

    private func swipeChanged(_ dx: CGFloat) {
        if !swipe.dragging { PageSwipeHaptic.prepare() }
        if swipe.grab(dx: dx, index: pageIndex, count: Page.allCases.count, onLand: land) { PageSwipeHaptic.fire() }
        syncTitle()
    }

    private func land(_ target: Int) {
        page = Page.allCases[target]
        StatsChromeState.shared.setHidden(false)
    }

    private func swipeEnded(_ velocity: CGFloat) {
        let pages = Page.allCases
        let index = pageIndex
        let dx = swipe.drag.dragX
        let (target, haptic) = swipe.release(velocity: velocity, index: index, count: pages.count,
                                             onFrame: syncTitle, onLand: land)
        TouchLog.log("stats swipe ended dx=\(Int(dx)) v=\(Int(velocity)) \(index)->\(target)")
        guard target != index else { return }
        StatsSwipeTip().invalidate(reason: .actionPerformed)
        if haptic { PageSwipeHaptic.fire() }
    }

    private func title(of page: Page) -> String {
        switch page {
        case .overview: "History"
        case .artists: "Artists"
        case .albums: "Albums"
        case .songs: "Songs"
        }
    }

    @ViewBuilder
    private func currentPage(_ summary: StatsSummary, _ page: Page) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            switch page {
            case .overview: overviewPage(summary)
            case .artists: artistsPage(summary)
            case .albums: albumsPage(summary)
            case .songs: songsPage(summary)
            }
        }
    }

    private func graphBlock(_ page: Page) -> some View {
        StatsGraphView(days: days, kind: graphKind(of: page), window: window,
                       onHold: page == .overview ? { (day: StatsDay) in HistoryJump.shared.range = day.range } : nil)
    }

    private func graphKind(of page: Page) -> StatsGraphKind {
        switch page {
        case .overview: .overview
        case .artists: .artists
        case .albums: .albums
        case .songs: .songs
        }
    }

    private func playStatsSong(_ track: MediaItem, queue: [MediaItem]) {
        playError = nil
        StartPlayback.song(track, in: queue) { error in
            guard let reason = Notice.error(error) else { return }
            Self.playLog.error("title=\(track.title, privacy: .private) artist=\(track.artistName, privacy: .private) error=\(SafeLog.error(error), privacy: .public) reason=\(reason.text, privacy: .private)")
            playError = reason
        }
    }

    var body: some View {
                return statsStack
            .onReceive(AppRouter.shared.$tab.removeDuplicates()) { tab in if tab == .radio, mod.statsOpened() { askingPlaceLookup = true } }
            .alert("Send your location to Apple for more accurate place names?", isPresented: $askingPlaceLookup) {
                Button("Don't Allow", role: .cancel) { mod.answerPlaceLookup(false) }
                Button("Allow") { mod.answerPlaceLookup(true) }
            } message: {
                Text("Backroom names your listening sessions after the town you were in. Apple's names are more exact than the list kept in the app. You can change this in Settings.")
            }
    }

    private var statsStack: some View {
        NavigationStack {
            // A REGULAR scroll view, like Library. The paged TabView hid
            // each page's scroll view from iOS (no tab-bar minimize, no
            // toolbar fade, safe-area hacks, black band under the bar). Now
            // one page shows at a time and a horizontal swipe changes it.
            ZStack {
                ForEach(Page.allCases, id: \.self) { shown in
                    let isCurrent = shown == page
                    let side = CGFloat((Page.allCases.firstIndex(of: shown) ?? 0) - pageIndex)
                    VStack(spacing: Design.Stats.historyRowGap) {
                        ScrollView(showsIndicators: false) {
                            StatsPageBody(key: pageKey(shown)) {
                                currentPage(summary, shown)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .equatable()
                        }
                        .onScrollGeometryChange(for: CGFloat.self) {
                            $0.contentOffset.y + $0.contentInsets.top
                        } action: { _, offset in
                            scrolls.set(offset, for: Page.allCases.firstIndex(of: shown) ?? 0)
                            if isCurrent { setToolbarScrolled(offset > 4) }
                        }
                        .scrollDisabled(!isCurrent)
                    }
                    .allowsHitTesting(isCurrent)
                    .pageSwipeShift(swipe, side: side)
                    .transition(.identity)
                }
            }
            .overlay(alignment: .top) {
                StatsSharedControls(swipe: swipe, scrolls: scrolls, shown: pageIndex,
                                    ranked: { Page.allCases[$0].ranked }) {
                    rankedHeader(layout: shownLayout)
                }
                .padding(.top, Design.Space.m)
            }
            // UIKit pan, like Now Playing's skip swipe: begins only for a
            // horizontal drag and then CANCELS the touch in the rows (no
            // accidental taps); a vertical drag makes it fail at once, so the
            // scroll view keeps vertical scrolling.
            .tabBarFollowsShownPage(pageIndex)
            .pageSwipe(pageCount: Page.allCases.count, onChanged: swipeChanged, onEnded: swipeEnded)
            .overlay { StatsPageDots(count: Page.allCases.count, index: pageIndex, swipe: swipe) }
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: {
                swipe.drag.pageWidth = $0
                PageTitleSwipe.stats.pageWidth = $0
            }
            .background(Color.black.ignoresSafeArea())
            .toastTopBarHidden(chrome.hidden)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                StatsToolbar(title: title(of: page), hidden: chrome.hidden,
                             openHistory: { showHistory = true },
                             openMap: { if mod.mapTilesAllowed { showMap = true } else { askingMapTiles = true } },
                             share: { exportStatsCard(summary) },
                             openSettings: { showSettings = true })
            }
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .hidesToolbarBackground()
            .pageDestination(isPresented: $showHistory) {
                LibraryChangesView()
            }
            .pageDestination(isPresented: $showMap) {
                HistoryMapView()
            }
            .alert("Maps Load from Apple", isPresented: $askingMapTiles) {
                Button("Show Map") {
                    mod.mapTilesAllowed = true
                    showMap = true
                }
                Button("Not Now", role: .cancel) {}
            } message: {
                Text("To draw your path, Backroom loads map pictures of the area on screen from Apple. Your path itself stays on this iPhone.")
            }
            .pageDestination(isPresented: $showGoToAlbum) {
                if let album = goToAlbum {
                    LocalAlbumView(album: album)
                }
            }
            .pageDestination(for: String.self) { artistName in
                ArtistPageView(name: artistName)
            }
            .pageDestination(isPresented: $showSettings) {
                BackendSettingsView()
            }
            .task(id: StatsKey(window: window, revision: history.playsVersion)) {
                await refreshSummary()
            }
        }
        .tint(nil)
        .toast($playError)
    }

    private func pageKey(_ shown: Page) -> StatsPageKey {
        let layout: PageLayout? = switch shown {
        case .overview: nil
        case .artists: artistsLayout
        case .albums: albumsLayout
        case .songs: songsLayout
        }
        return StatsPageKey(page: shown.rawValue, layout: layout?.rawValue, window: window.rawValue,
                            summary: summaryVersion, history: history.playsVersion,
                            library: LibraryState.shared.contentVersion,
                            linked: shown == .overview && isStatsAccountLinked)
    }

    private struct StatsKey: Equatable {
        let window: StatsWindow
        let revision: Int
    }

    private func refreshSummary() async {
        if talliedWindow == window {
            try? await Task.sleep(nanoseconds: 600_000_000)
            guard !Task.isCancelled else { return }
        }
        let window = window
        let stats = await history.playStats(window)
        guard !Task.isCancelled else { return }
        summary = stats.summary
        days = stats.days
        talliedWindow = window
        summaryVersion += 1
    }

    /// The period switcher trailing each ranked page's layout control: a
    /// compact pill showing the current range (7D…All) whose menu lists all
    /// six ranges with a checkmark on the active one.
    private var periodMenu: some View {
        Menu {
            Picker("Period", selection: $window) {
                ForEach(StatsWindow.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
        } label: {
            HStack(spacing: Design.Space.xs) {
                Text(window.shortLabel)
                    .font(.system(size: Design.TextSize.footnote, weight: .semibold))
                    .foregroundStyle(.white)
                Image(icon: "chevron.up.chevron.down")
                    .font(.system(size: Design.Stats.periodChevronSize, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, Design.Stats.periodPillPadX)
            // Same height and fill as the List/Grid switcher beside it (measured: 32pt, 28,28,31).
            .frame(height: Design.Stats.periodPillHeight)
            .background(
                Capsule()   // a pill (owner), not a rounded rectangle
                    .fill(Color(uiColor: .tertiarySystemFill))
            )
        }
    }

    private var shownLayout: Binding<PageLayout> {
        switch page {
        case .overview, .artists: $artistsLayout
        case .albums: $albumsLayout
        case .songs: $songsLayout
        }
    }

    private var rankedHeaderRoom: some View {
        Color.clear.frame(height: Design.Stats.periodPillHeight)
    }

    private func rankedHeader(layout: Binding<PageLayout>) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.l) {
            HStack(spacing: Design.Space.ml) {
                Picker("Layout", selection: layout) {
                    ForEach(PageLayout.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                periodMenu
            }
        }
        .frame(height: Design.Stats.periodPillHeight)
        .padding(.horizontal, Design.Page.side)
    }

    /// Search's row chevron, local copy — `chevron()` itself is private to
    /// SearchView.
    private func statsChevron() -> some View {
        Image(icon: "chevron.right")
            .font(.system(size: Design.Stats.chevronSize, weight: .medium))
            .foregroundStyle(Color(white: 0.50))
    }

    /// Just the artist: Stats only ever lists songs here, so a "Song ·" kind
    /// prefix (Search's wording) said nothing (owner).
    private func songSubtitle(_ track: MediaItem) -> String {
        track.artistName.isEmpty ? "" : track.displayArtist
    }

    /// "35 mins ago" / "3 hours ago" / "13 Oct 5:14 PM" — relative while
    /// it is fresh, then a yearless stamp.
    private func relativePlayedString(_ date: Date, now: Date) -> String {
        let minutes = max(0, Int(now.timeIntervalSince(date) / 60))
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
    private func libraryAlbum(of track: MediaItem) -> LocalAlbum? {
        guard HistoryStore.isAvailable(track) else { return nil }
        return localAlbum(titled: track.albumTitle, artist: track.libraryArtist)
    }

    private func localAlbum(titled title: String?, artist: String) -> LocalAlbum? {
        guard let title, !title.isEmpty else { return nil }
        let state = LibraryState.shared
        let named = state.albumIDs.compactMap(state.album).filter { $0.title.caseInsensitiveCompare(title) == .orderedSame }
        guard named.count > 1 else { return named.first }
        let same: (String) -> Bool = { $0.caseInsensitiveCompare(artist) == .orderedSame }
        return named.first { same($0.artistName) } ?? named.first { $0.tracks.contains { same($0.libraryArtist) } }
    }

    /// The shared white 3-dot menu from search rows (play / go to album /
    /// add to playlist), trailing every stats song row.
    private func trackDotsMenu(_ track: MediaItem) -> some View {
        NativeDotsMenu(
            hasAlbum: libraryAlbum(of: track) != nil,
            onPlay: {
                StartPlayback.song(track)
            },
            onGoToAlbum: {
                if let album = libraryAlbum(of: track) {
                    goToAlbum = album
                    showGoToAlbum = true
                }
            },
            onAddToPlaylist: { AddToPlaylist.present([track]) }
        )
        // Same fixed cell as search rows (32×44): the representable has
        // no intrinsic size, so without this the dots collapse and the
        // played time/count sits at the edge with no trailing menu.
        .frame(width: Design.Stats.dotsCellWidth, height: Design.Control.tap)
    }

    /// stats.fm linkage = a stored Last.fm session.
    private var isStatsAccountLinked: Bool {
        LastFMClient.storedSession() != nil
    }

    /// Page 1: the four totals, then every recently played song
    /// newest-first in the search-row format.
    private func overviewPage(_ summary: StatsSummary) -> some View {
            VStack(alignment: .leading, spacing: Design.Stats.historyRowGap) {
                overviewHeader(summary)
                graphBlock(.overview)
                if history.isEmpty {
                    emptyHint("Songs you play will show up here.")
                } else {
                    HistorySessionPlays { recentRow($0) }
                }
                if !isStatsAccountLinked {
                    Text("Please connect a stats.fm account to start collecting your stats")
                        .font(.system(size: Design.TextSize.footnote))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, Design.Stats.connectHintSide)
                        .padding(.top, Design.Stats.historyRowGap)
                }
            }
            .padding(.top, Design.Space.m)
            .padding(.bottom, Design.Page.barRoom)
    }

    /// Page 1 totals in the ranked pages' compact header language — all
    /// four in one row.
    private func overviewHeader(_ summary: StatsSummary) -> some View {
        StatNumberRow(numbers: [("\(summary.totalStreams)", "Listens"), ("\(summary.uniqueArtists)", "Artists"),
                                ("\(summary.uniqueAlbums)", "Albums"), ("\(summary.uniqueSongs)", "Tracks")], big: true)
            .padding(.horizontal, Design.Page.side)
    }



    /// Page 2: artists ordered by scrobbles — the library-style grid by
    /// default, list on the switcher.
    @ViewBuilder
    private func artistsPage(_ summary: StatsSummary) -> some View {
            VStack(alignment: .leading, spacing: Design.Stats.rankedPageGap) {
                rankedHeaderRoom
                graphBlock(.artists)
                if summary.topArtists.isEmpty {
                    emptyHint("Listen to songs to see your top artists.")
                } else if artistsLayout == .grid {
                    artistsGrid(top: summary.topArtists)
                } else {
                    artistsList(top: summary.topArtists)
                }
            }
            .padding(.top, Design.Space.m)
            .padding(.bottom, Design.Page.barRoom)
    }

    private func artistsGrid(top: [ArtistStats]) -> some View {
        let cell = TileGrid.side()
        return TileGridView {
            ForEach(Array(top.prefix(60))) { artist in
                NavigationLink(value: artist.artistName) {
                    ArtworkGridTile(url: artist.artworkURL, title: artist.artistName,
                                    subtitle: "\(artist.playCount) listens", side: cell, artist: true)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func artistsList(top: [ArtistStats]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(top.prefix(60))) { artist in
                NavigationLink(value: artist.artistName) {
                    HStack(spacing: Design.Space.l) {
                        ArtistPhotoView(name: artist.artistName, size: 56, fallback: artist.artworkURL)
                        VStack(alignment: .leading, spacing: Design.Space.xxs) {
                            Text(artist.artistName)
                                .font(.system(size: Design.TextSize.subheadline))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                            Text("\(artist.playCount) listens · \(artist.minutes) min")
                                .font(.system(size: Design.Stats.keyRowSubtitle))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                        Spacer(minLength: 8)
                        statsChevron()
                    }
                    .padding(.vertical, Design.Space.ml)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, Design.Page.side)
            }
        }
    }
    /// Page 3: identical treatment for albums (grid by default).
    @ViewBuilder
    private func albumsPage(_ summary: StatsSummary) -> some View {
            VStack(alignment: .leading, spacing: Design.Stats.rankedPageGap) {
                rankedHeaderRoom
                graphBlock(.albums)
                if summary.topAlbums.isEmpty {
                    emptyHint("Your most-played albums will rank here.")
                } else if albumsLayout == .grid {
                    albumsGrid(top: summary.topAlbums)
                } else {
                    albumsList(top: summary.topAlbums)
                }
            }
            .padding(.top, Design.Space.m)
            .padding(.bottom, Design.Page.barRoom)
    }

    private func albumsGrid(top: [AlbumStats]) -> some View {
        let cell = TileGrid.side()
        return TileGridView {
            ForEach(Array(top.prefix(60))) { stat in
                Group {
                    if let matched = localAlbum(titled: stat.albumTitle, artist: stat.artistName) {
                        PageLink {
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
    }

    private func albumGridTile(stat: AlbumStats, cell: CGFloat) -> some View {
        ArtworkGridTile(url: stat.artworkURL, title: stat.albumTitle, subtitle: "\(stat.playCount) listens", side: cell)
    }

    private func albumsList(top: [AlbumStats]) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(top.prefix(60))) { stat in
                Group {
                    if let matched = localAlbum(titled: stat.albumTitle, artist: stat.artistName) {
                        PageLink {
                            LocalAlbumView(album: matched)
                        } label: {
                            albumListRow(stat: stat, linked: true)
                        }
                        .buttonStyle(.plain)
                    } else {
                        albumListRow(stat: stat, linked: false)
                    }
                }
                .padding(.horizontal, Design.Page.side)
            }
        }
    }

    private func albumListRow(stat: AlbumStats, linked: Bool) -> some View {
        HStack(spacing: Design.Space.l) {
            ArtworkView(url: stat.artworkURL, size: 56)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(stat.albumTitle)
                    .font(.system(size: Design.TextSize.subheadline))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(stat.artistName.isEmpty ? "Album" : "Album · \(stat.artistName)")
                    .font(.system(size: Design.Stats.keyRowSubtitle))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Text("\(stat.playCount) listens")
                .font(.system(size: Design.TextSize.caption2))
                .foregroundStyle(.secondary)
            if linked { statsChevron() }
        }
        .padding(.vertical, Design.Space.ml)
        .contentShape(Rectangle())
    }

    /// Page 4: identical treatment for songs — but the list first.
    @ViewBuilder
    private func songsPage(_ summary: StatsSummary) -> some View {
            VStack(alignment: .leading, spacing: Design.Stats.rankedPageGap) {
                rankedHeaderRoom
                graphBlock(.songs)
                if summary.topSongs.isEmpty {
                    emptyHint("Your most-played tracks will rank here.")
                } else if songsLayout == .grid {
                    songsGrid(top: summary.topSongs)
                } else {
                    songsList(top: summary.topSongs)
                }
            }
            .padding(.top, Design.Space.m)
            .padding(.bottom, Design.Page.barRoom)
    }

    private func songsList(top: [SongStats]) -> some View {
        let queue = Array(top.prefix(50)).map(\.track)
        return VStack(spacing: 0) {
            ForEach(Array(top.prefix(50))) { row in
                HStack(spacing: Design.Space.l) {
                    Button {
                        playStatsSong(row.track, queue: queue)
                    } label: {
                        HStack(spacing: Design.Space.l) {
                            ArtworkView(url: row.track.artworkURL, size: 56)
                                .songLoading(row.track.id)
                            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                                Text(row.track.displayTitle)
                                    .font(.system(size: Design.TextSize.subheadline))
                                    .foregroundStyle(.white)
                                    .lineLimit(1)
                                Text(songSubtitle(row.track))
                                    .font(.system(size: Design.Stats.keyRowSubtitle))
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer(minLength: 8)
                            VStack(alignment: .trailing, spacing: Design.Space.xxs) {
                                Text("\(row.playCount)x")
                                    .font(.system(size: Design.TextSize.footnote, weight: .bold))
                                    .foregroundStyle(.white)
                                Text("\(row.minutes) min")
                                    .font(.system(size: Design.TextSize.caption2))
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    trackDotsMenu(row.track)
                }
                .padding(.vertical, Design.Space.ml)
                .padding(.horizontal, Design.Page.side)
            }
        }
    }

    private func songsGrid(top: [SongStats]) -> some View {
        let cell = TileGrid.side()
        let queue = Array(top.prefix(60)).map(\.track)
        return TileGridView {
            ForEach(Array(top.prefix(60))) { row in
                Button {
                    playStatsSong(row.track, queue: queue)
                } label: {
                    ArtworkGridTile(url: row.track.artworkURL, title: row.track.displayTitle,
                                    subtitle: "\(row.playCount) listens", side: cell, loadingID: row.track.id)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func recentRow(_ entry: PlayHistoryEntry) -> some View {
        HStack(spacing: Design.Space.l) {
            Button {
                StartPlayback.song(entry.item)
            } label: {
                HStack(spacing: Design.Space.l) {
                    ArtworkView(url: entry.item.artworkURL, size: Design.Stats.sessionArt)
                        .animatedCover(album: mod.animatedCovers ? PlayArt.motionAlbum(entry.item) : nil, artist: entry.item.coverArtist,
                                       side: Design.Stats.sessionArt)
                        .songLoading(entry.item.id)
                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                        Text(entry.item.displayTitle)
                            .font(.system(size: Design.TextSize.subheadline))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Text(songSubtitle(entry.item))
                            .font(.system(size: Design.Stats.keyRowSubtitle))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 8)
                    if !entry.isCounted { NotCountedMark() }
                    TimelineView(.everyMinute) { context in
                        Text(relativePlayedString(entry.playedAt, now: context.date))
                            .font(.system(size: Design.TextSize.caption2))
                            .foregroundStyle(.secondary)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            trackDotsMenu(entry.item)
        }
        .padding(.vertical, Design.Space.s)
        .padding(.horizontal, Design.Page.side)
    }


    private func emptyHint(_ text: String) -> some View {
        Text(text)
            .font(.system(size: Design.TextSize.footnote))
            .foregroundStyle(.secondary)
            .padding(.horizontal, Design.Page.side)
    }

    private func exportStatsCard(_ summary: StatsSummary) {
        let topArtistsText = summary.topArtists.prefix(5).enumerated()
            .map { "\($0.offset + 1). \($0.element.artistName) (\($0.element.minutes)m / \($0.element.playCount)x)" }
            .joined(separator: "\n")
        let topSongsText = summary.topSongs.prefix(5).enumerated()
            .map { "\($0.offset + 1). \(ShareText.card($0.element.track.title, $0.element.track.artistName)) (\($0.element.playCount)x)" }
            .joined(separator: "\n")
        let card = """
        Listening Stats (\(window.rawValue))
        • \(summary.totalMinutes) minutes (\(summary.totalStreams) streams)
        • \(summary.uniqueSongs) songs · \(summary.uniqueArtists) artists · \(summary.streakDays)-day streak

        Top Artists:
        \(topArtistsText.isEmpty ? "—" : topArtistsText)

        Top Songs:
        \(topSongsText.isEmpty ? "—" : topSongsText)
        """
        ShareKit.present([card])
    }
}

nonisolated private struct StatsPageKey: Equatable, Sendable {
    let page: String
    let layout: String?
    let window: String
    let summary: Int
    let history: Int
    let library: Int
    let linked: Bool
}

private struct StatsPageBody<Content: View>: View, Equatable {
    let key: StatsPageKey
    @ViewBuilder let content: () -> Content

    nonisolated static func == (lhs: Self, rhs: Self) -> Bool { lhs.key == rhs.key }

    var body: some View { content() }
}
