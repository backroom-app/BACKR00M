import LNPopupController
import SwiftUI
import TipKit

// MARK: - Search (one big search: local library + all online sources together)

@MainActor
enum SearchSession {
    static var query = ""
    static var closedByTap = false
    static var moduleRepeat = SearchRepeat()
    static var moduleSections: [ModuleSearchSection] = []

    static func takeCloseReason() -> String {
        defer { closedByTap = false }
        return closedByTap ? "other" : "system pop"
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
        case lyrics

        var id: String { rawValue }

        var title: String {
            switch self {
            case .appleMusic: return "Search"
            case .library: return "Library"
            case .lyrics: return "Lyrics"
            }
        }
    }

    @State var scope: SearchScope = .appleMusic
    @State var pickedScope: SearchScope = .appleMusic
    @State var switchingScope = false
    @State var scopeSwitches = Newest()
    @State var query = SearchSession.query
    @AlbumPageDismiss var close
    /// Pinned top search (drawer, always visible): bottom placement crowds
    /// the tab bar + mini-player stack, so Search uses the reference app's top
    /// pattern instead.
    @FocusState var searchFocused: Bool
    @ObservedObject var modules = ModuleRegistry.shared
    @ObservedObject var catalog = SearchService.shared
    @State var libraryHits: [LibraryHit<LocalAlbum>] = []
    @State var moduleSections: [ModuleSearchSection] = SearchSession.moduleSections
    @State var moduleSearching = false
    @State private var moduleQuery: String?
    @State var playbackError: Notice?
    @State private var searchTask: Task<Void, Never>?
    @State var zoomGrid = AlbumZoomGrid()
    @State var glassBottom: Double = 0
    @State var resultsAtTop = true
    @State var fieldShown = true
    @State var swipeModel = SearchSwipeModel()
    @State var pullOffset: CGFloat = 0
    @State var pullStart: CGPoint?
    @State var pulling: SearchPullKind?
    @State var edgeOffset: CGFloat = 0
    @State var tapGuardBox = SearchTapGuardBox()
    @State var dissolving = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State var keyboardUpBeforeEdge = false
    @State var edgeHeldGlass: SearchGlassInput?
    @State var resultsAtBottom = true
    @State var miniBarTop: Double = .infinity
    @State var contentTop: Double = 0
    @State var scopeDrag = PageSwipeDrag()
    let fieldHeight = Double(GlassField.barHeight)
    static let rowInsets = EdgeInsets(top: 0, leading: GlassField.inset * Design.Search.searchScopeInset, bottom: 0, trailing: GlassField.inset * Design.Search.searchScopeInset)
    @State var keyboardTop: Double = .infinity
    @State var lyricIndex: LyricIndex?
    @State private var lyricBuild = 0
    @State var lyricHits: [LyricHit] = []
    @State var typingPaused = false
    @State var availableWidth: CGFloat = 0
    @State var shownPhase: SearchGlassPhase = .hidden
    @State var switcherHeight: Double = 0
    @State var morphing = false
    @State var queryIsNew = false
    @State var availableHeight: CGFloat = 0

    private var scopeSwitcher: some View {
        GlassSwitcher(options: SearchScope.allCases, selection: pickedScope, title: \.title, onSelect: switchScope(to:))
            .pageSwipe(pageCount: SearchScope.allCases.count, onChanged: { swipeScope(-$0) }, onEnded: { endScopeSwipe(-$0) })
            .padding(.horizontal, Design.Page.side)
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { closeByTap() }
                .albumZoomProbe(zoomGrid)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: {
                    guard pulling != .edge else { return }
                    availableHeight = $0.height
                    availableWidth = $0.width
                    contentTop = $0.minY
                    if !dissolving { readMiniBarTop() }
                }
                .overlay(alignment: .top) {
            searchGlass
                .padding(.horizontal, Design.Search.searchBarSide)
                .onGeometryChange(for: Int.self) { Int($0.frame(in: .global).minY) } action: { top in
                    guard pulling != .edge, !dissolving else { return }
                    TouchLog.log("search glass top \(top) content top \(Int(contentTop)) focused \(searchFocused) keyboard top \(Int(min(keyboardTop, 9999)))")
                }
            .frame(maxWidth: .infinity, alignment: .top)
            .offset(x: edgeOffset, y: pullOffset)
            .dissolved(dissolving, reduceMotion: reduceMotion)
                }
                .overlay(alignment: .top) {
            scopeSwitcher
                .onGeometryChange(for: Double.self) { $0.size.height } action: { switcherHeight = $0 }
                .offset(x: edgeOffset, y: max(0, switcherBottom - switcherHeight))
                .animation(.spring(duration: 0.35, bounce: 0), value: switcherBottom)
                .opacity(dissolving || !keyboardShown ? 0 : 1)
                .allowsHitTesting(keyboardShown)
                .animation(.easeOut(duration: 0.2), value: keyboardShown)
                .blur(radius: dissolving ? 24 : 0)
                }
        }
        .simultaneousGesture(DragGesture(minimumDistance: 12, coordinateSpace: .global).onChanged(pullChanged).onEnded(pullEnded))
        .toast($playbackError)
        .onChange(of: scope) { _, _ in editingRecents = false }
        .containerBackground(.clear, for: .navigation)
        .pageSwipe(pageCount: SearchScope.allCases.count, onChanged: swipeScope, onEnded: endScopeSwipe)
        .ignoresSafeArea(.keyboard)
        .onChange(of: query) { _, newValue in
            SearchSession.query = newValue
            queryIsNew = true
            typingPaused = false
            apply(newValue)
        }
        .onChange(of: catalog.settledQuery) { _, settled in
            let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let settled, settled == trimmed else { return }
            searchModules(trimmed, settled: true)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { note in
            guard edgeHeldGlass == nil, let frame = note.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            keyboardTop = frame.minY
        }
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
            #if DEBUG
            FrameHitchMeter.shared.note("keyboard will hide")
            #endif
            guard edgeHeldGlass == nil else { return }
            keyboardTop = .infinity
        }
        #if DEBUG
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in
            FrameHitchMeter.shared.note("keyboard did hide")
        }
        #endif
        .onChange(of: LibraryState.shared.contentVersion) {
            lyricIndex = nil
            lyricBuild += 1
            if scope == .library { libraryHits = LibraryState.shared.search(query) }
        }
        .task(id: "\(scope.rawValue) \(lyricIndex == nil) \(lyricBuild)") {
            guard scope == .lyrics, lyricIndex == nil else { return }
            let built = await LyricsService.libraryLyricsIndex()
            let search = await Work.background(.userInitiated) {
                LyricSearchIndex(songs: built.map { (name: "\($0.track.title) \($0.track.artistName)", lines: $0.lines) })
            }
            guard !Task.isCancelled else { return }
            TouchLog.log("lyrics index \(built.count) songs")
            lyricIndex = LyricIndex(tracks: built.map(\.track), search: search)
        }
        .task(id: "\(scope.rawValue) \(query) \(lyricIndex?.tracks.count ?? -1)") {
            guard scope == .lyrics, let index = lyricIndex else { lyricHits = []; return }
            let q = query
            let started = Date()
            let found = await Work.background(.userInitiated) { index.search.matches(q) }
            guard !Task.isCancelled else { return }
            lyricHits = found.map { LyricHit(track: index.tracks[$0.song], line: $0.line) }
            TouchLog.log("lyrics search \(found.count) hits in \(Int(Date().timeIntervalSince(started) * 1000))ms")
        }
        .task(id: query) {
            try? await Task.sleep(for: .milliseconds(500))
            if !Task.isCancelled { typingPaused = true }
        }
        .task(id: LibraryState.shared.contentVersion) {
            let cards = await SearchGenres.load(Array(LibraryState.shared.songs.values), version: LibraryState.shared.contentVersion)
            if !Task.isCancelled { genreCards = cards }
        }
        #if DEBUG
        .task {
            guard ProcessInfo.processInfo.environment["AMR_SHOW"] == "recents" else { return }
            if recentSearches.isEmpty { ["money trees", "blinding lights", "nights"].reversed().forEach(rememberSearch) }
            try? await Task.sleep(for: .seconds(1))
            searchFocused = true
        }
        #endif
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
            // rather than at the reference app's own #1 for the query.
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
        .tint(nil)
        .ignoresSafeArea(.keyboard)
        .onDisappear { TouchLog.log("search view disappear") }
        .onAppear {
            TouchLog.log("search view appear first=\(dissolving)")
            readMiniBarTop()
            guard dissolving else { return }
            withAnimation(.dissolve) { dissolving = false }
            if let top = KeyboardPeek.shared.keyboardTop { keyboardTop = top }
            searchFocused = true
            Work.onMain { searchFocused = true }
        }
    }

    private func apply(_ text: String) {
        if scope == .library { libraryHits = LibraryState.shared.search(text) }

        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)

        // Native catalog providers run unconditionally — they need no module
        // installed, so Search returns results out of the box.
        catalog.search(trimmed)
        searchModules(trimmed, settled: catalog.settledQuery == trimmed)
    }

    private func searchModules(_ trimmed: String, settled: Bool) {
        // Full-length sources are already merged into the one catalog list by
        // SearchService, so they are skipped here — otherwise YouTube Music
        // shows up twice, as its own section and inside the results. This
        // covers every YouTube-shaped module, not just the one being used.
        let sources = modules.searchSources.filter { !modules.isPlaybackSource(moduleID: $0.moduleID) }
        guard trimmed.count >= SearchQuery.minimumLength, !sources.isEmpty else {
            _ = SearchSession.moduleRepeat.begin("")
            searchTask?.cancel()
            moduleQuery = nil
            moduleSections = []
            SearchSession.moduleSections = []
            moduleSearching = false
            return
        }
        guard settled else {
            searchTask?.cancel()
            moduleQuery = nil
            moduleSearching = false
            return
        }
        guard moduleQuery != trimmed else { return }
        guard SearchSession.moduleRepeat.begin(trimmed) else {
            moduleSearching = false
            return
        }
        searchTask?.cancel()
        moduleQuery = trimmed
        moduleSearching = true
        // Keep previous sections visible while the new query flies.
        searchTask = Task {
            guard let collected = await modules.searchSections(query: trimmed, sources: sources) else { return }
            moduleSections = collected.sections
            SearchSession.moduleSections = collected.sections
            SearchSession.moduleRepeat.finish(trimmed, answered: collected.answered)
            if moduleQuery == trimmed { moduleQuery = nil }
            moduleSearching = false
        }
    }

    /// Last 50 searches, newest first (owner): shown while the field is up and empty.
    @FileStorage(RecentSearches.storageKey) var recentOnlineRaw = ""
    @FileStorage(RecentSearches.libraryStorageKey) var recentLibraryRaw = ""
    @FileStorage(RecentSearches.lyricsStorageKey) var recentLyricsRaw = ""
    @State var editingRecents = false
    @State var genreCards: [SearchGenres.Card] = SearchGenres.peek(version: LibraryState.shared.contentVersion)
}
