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

    @State private var scope: SearchScope = .appleMusic
    @State private var pickedScope: SearchScope = .appleMusic
    @State private var switchingScope = false
    @State private var scopeSwitch = 0
    @State private var query = SearchSession.query
    @AlbumPageDismiss private var close
    /// Pinned top search (drawer, always visible): bottom placement crowds
    /// the tab bar + mini-player stack, so Search uses the reference app's top
    /// pattern instead.
    @FocusState private var searchFocused: Bool
    @ObservedObject private var index = LocalSearchIndex.shared
    @ObservedObject private var modules = ModuleRegistry.shared
    @ObservedObject private var catalog = SearchService.shared
    @State private var libraryHits: [LocalSearchIndex.Hit] = []
    @State private var moduleSections: [ModuleSearchSection] = SearchSession.moduleSections
    @State private var moduleSearching = false
    @State private var moduleQuery: String?
    @State private var playbackError: String?
    @State private var searchTask: Task<Void, Never>?
    @State private var zoomGrid = AlbumZoomGrid()
    @State private var pendingAdd: PendingPlaylistAdd?
    @State private var glassBottom: Double = 0
    @State private var resultsAtTop = true
    @State private var fieldShown = true
    @State private var swipeModel = SearchSwipeModel()
    @State private var pullOffset: CGFloat = 0
    @State private var pullStart: CGPoint?
    @State private var pulling: SearchPullKind?
    @State private var edgeOffset: CGFloat = 0
    @State private var tapGuardBox = SearchTapGuardBox()
    @State private var dissolving = true
    @State private var keyboardUpBeforeEdge = false
    @State private var edgeHeldGlass: SearchGlassInput?
    @State private var resultsAtBottom = true
    @State private var miniBarTop: Double = .infinity
    @State private var contentTop: Double = 0
    @State private var scopeDrag = PageSwipeDrag()
    private let fieldHeight = Double(GlassField.barHeight)
    private static let rowInsets = EdgeInsets(top: 0, leading: GlassField.inset * Design.Search.searchScopeInset, bottom: 0, trailing: GlassField.inset * Design.Search.searchScopeInset)
    @State private var keyboardTop: Double = .infinity
    @State private var lyricIndex: LyricIndex?
    @State private var lyricBuild = 0
    @State private var lyricHits: [LyricHit] = []
    @State private var typingPaused = false
    @State private var availableWidth: CGFloat = 0
    @State private var shownPhase: SearchGlassPhase = .hidden
    @State private var switcherHeight: Double = 0
    @State private var morphing = false
    @State private var queryIsNew = false
    @State private var availableHeight: CGFloat = 0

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
                    availableHeight = $0.height
                    availableWidth = $0.width
                    contentTop = $0.minY
                    if pulling != .edge, !dissolving { readMiniBarTop() }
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
            .opacity(dissolving ? 0 : 1)
            .scaleEffect(dissolving ? 1.25 : 1)
            .blur(radius: dissolving ? 24 : 0)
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
        .simultaneousGesture(DragGesture(minimumDistance: 12).onChanged(pullChanged).onEnded(pullEnded))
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
        .onReceive(MediaLibrary.shared.$albums.dropFirst()) { _ in lyricIndex = nil; lyricBuild += 1 }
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
            genreCards = Self.genreCounts(in: index.songs)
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
        .sheet(item: $pendingAdd) { add in AddToPlaylistSheet(items: add.items) }
        .tint(nil)
        .ignoresSafeArea(.keyboard)
        .onDisappear { TouchLog.log("search view disappear") }
        .onAppear {
            TouchLog.log("search view appear first=\(dissolving)")
            readMiniBarTop()
            guard dissolving else { return }
            withAnimation(.easeOut(duration: 0.4)) { dissolving = false }
            if let top = KeyboardPeek.shared.keyboardTop { keyboardTop = top }
            searchFocused = true
            DispatchQueue.main.async { searchFocused = true }
        }
    }


    private func addToPlaylistButton(_ items: [MediaItem]) -> some View {
        Button {
            presentAddToPlaylist(items)
        } label: {
            Label("Add to Playlist…", icon: "text.badge.plus")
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
        if scope == .library { libraryHits = index.ranked(text) }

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
    @FileStorage(RecentSearches.storageKey) private var recentOnlineRaw = ""
    @FileStorage(RecentSearches.libraryStorageKey) private var recentLibraryRaw = ""
    @FileStorage(RecentSearches.lyricsStorageKey) private var recentLyricsRaw = ""
    @State private var editingRecents = false
    @State private var genreCards: [(name: String, count: Int)] = []

    private static func genreCounts(in songs: [MediaItem]) -> [(name: String, count: Int)] {
        var counts: [String: Int] = [:]
        for song in songs {
            guard let genre = song.genre?.trimmingCharacters(in: .whitespacesAndNewlines), !genre.isEmpty else { continue }
            counts[genre, default: 0] += 1
        }
        return counts.map { (name: $0.key, count: $0.value) }
            .sorted { $0.count != $1.count ? $0.count > $1.count : $0.name < $1.name }
            .prefix(12)
            .map { $0 }
    }

    @ViewBuilder
    private var genreSection: some View {
        if !genreCards.isEmpty {
            Section {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Design.Search.genreGridGap), count: 3), spacing: Design.Search.genreGridGap) {
                    ForEach(Array(genreCards.enumerated()), id: \.element.name) { index, card in
                        let colors = Palette.genreCards[index % Palette.genreCards.count]
                        Button {
                            press {
                                query = card.name
                                catalog.search(card.name)
                                rememberSearch(card.name)
                            }
                        } label: {
                            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                                Text(card.name)
                                    .font(.system(size: Design.TextSize.footnote, weight: .bold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                Text(card.count == 1 ? "1 song" : "\(card.count) songs")
                                    .font(.system(size: Design.Search.genreCountSize, weight: .semibold))
                                    .opacity(0.75)
                            }
                            .foregroundStyle(.white)
                            .padding(Design.Space.m)
                            .frame(maxWidth: .infinity, minHeight: Design.Search.genreCardHeight, alignment: .topLeading)
                            .background(
                                LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing),
                                in: RoundedRectangle(cornerRadius: Design.Corner.card)
                            )
                            .contentShape(RoundedRectangle(cornerRadius: Design.Corner.card))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .listRowInsets(Self.rowInsets)
            } header: {
                Text("Your Genres")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.primary)
                    .listRowInsets(Self.rowInsets)
            }
        }
    }
    private var recentSearchesRaw: String {
        get {
            switch scope {
            case .library: recentLibraryRaw
            case .lyrics: recentLyricsRaw
            case .appleMusic: recentOnlineRaw
            }
        }
        nonmutating set {
            switch scope {
            case .library: recentLibraryRaw = newValue
            case .lyrics: recentLyricsRaw = newValue
            case .appleMusic: recentOnlineRaw = newValue
            }
        }
    }
    private var recentSearches: [String] {
        RecentSearches.list(from: recentSearchesRaw)
    }
    private func rememberSearch(_ text: String) {
        if let updated = RecentSearches.remembering(text, in: recentSearchesRaw) {
            recentSearchesRaw = updated
        }
    }

    @ViewBuilder
    private var recentSection: some View {
        Section {
            ForEach(recentSearches, id: \.self) { term in
                Button {
                    TouchLog.log("search history tap \(term) moved \(Int(tapGuardBox.guard.moved(of: LastTouch.global)))")
                    press {
                        query = term
                        catalog.search(term)
                        rememberSearch(term)
                    }
                } label: {
                    HStack(spacing: Design.Search.rowIconGap) {
                        Image(icon: "clock.arrow.circlepath")
                            .font(.body)
                            .foregroundStyle(.secondary)
                        Text(term).font(.body).lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(editingRecents)
                .overlay(alignment: .trailing) {
                    if editingRecents {
                        TopBarButton(systemName: "xmark", label: "Remove", look: .clearGlass) {
                            recentSearchesRaw = RecentSearches.removing(term, from: recentSearchesRaw)
                            if recentSearches.isEmpty { editingRecents = false }
                        }
                    }
                }
            }
        } header: {
            HStack {
                Text("Recent Searches")
                Spacer()
                TopBarButton(systemName: editingRecents ? "checkmark" : "pencil", label: editingRecents ? "Finish Editing" : "Edit", look: .blueGlass) {
                    editingRecents.toggle()
                    TouchLog.log("search recents edit \(editingRecents ? "began" : "ended")")
                }
            }
            .listRowInsets(Self.rowInsets)
        }
    }

    private var fieldPrompt: String {
        switch scope {
        case .appleMusic: "Search online"
        case .library: "Search your library"
        case .lyrics: "Search your lyrics"
        }
    }

    private var searchBar: some View {
        GlassFieldBox(filled: fieldShown) {
            TextField(fieldPrompt, text: $query)
                .focused($searchFocused)
                .submitLabel(.search)
                .onSubmit { rememberSearch(query) }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .fixedSize(horizontal: !fieldShown, vertical: false)
                .frame(maxWidth: .infinity, alignment: fieldShown ? .leading : .center)
                .opacity(fieldShown ? 1 : 0)
                .pageSwipe(pageCount: SearchScope.allCases.count, onChanged: swipeScope, onEnded: endScopeSwipe)
        }
        .padding(GlassField.inset)
        .frame(height: fieldHeight)
    }

    private var glassInput: SearchGlassInput {
        let suggestions = scope == .appleMusic ? catalog.suggestions.count : 0
        return SearchGlassInput(
            shown: true,
            typing: !typingPaused,
            loading: !isLanding && (catalog.isSearching || moduleSearching),
            keyboardUp: searchFocused,
            suggestionRows: isLanding ? (recentSearches.isEmpty ? 0 : 1) : suggestions,
            resultRows: isLanding ? recentSearches.count : (nothingFound ? 1 : resultRowCount - suggestions),
            barHeight: fieldHeight,
            resultRowHeight: isLanding ? 52 : (nothingFound ? noResultsHeight : 76),
            keyboardOverlap: keyboardOverlap,
            availableHeight: glassRoom
        )
    }

    private var layoutFocused: Bool { edgeHeldGlass?.keyboardUp ?? searchFocused }

    private var glassRoom: Double {
        max(0, layoutFocused ? availableHeight : min(availableHeight, miniBarTop - contentTop - 12))
    }

    private var noResultsHeight: Double {
        let bottom = keyboardShown ? switcherBottom - switcherHeight - 10 : glassRoom
        return max(76, bottom - fieldHeight)
    }

    private var keyboardShown: Bool { layoutFocused && keyboardTop.isFinite }

    private var switcherBottom: Double {
        keyboardShown ? keyboardTop - contentTop - 8 : glassRoom
    }

    private static func visiblePopupBar() -> UIView? {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap(\.windows)
        func find(_ view: UIView) -> UIView? {
            if view is LNPopupBar, view.window != nil, !view.isHidden, view.alpha > 0.01 { return view }
            for sub in view.subviews { if let hit = find(sub) { return hit } }
            return nil
        }
        return windows.lazy.compactMap { find($0) }.first
    }

    private func readMiniBarTop() {
        let started = CACurrentMediaTime()
        let found = Self.visiblePopupBar()
        let cost = Int((CACurrentMediaTime() - started) * 1000)
        guard let bar = found else {
            miniBarTop = .infinity
            TouchLog.log("search mini bar none (\(cost) ms)")
            return
        }
        miniBarTop = bar.convert(bar.bounds, to: nil).minY
        TouchLog.log("search mini bar top \(Int(miniBarTop)) content top \(Int(contentTop)) (\(cost) ms)")
    }

    private func press(_ action: () -> Void) {
        let touch = LastTouch.global
        guard tapGuardBox.guard.allows(touch: touch) else {
            TouchLog.log("search press ignored moved \(Int(tapGuardBox.guard.moved(of: touch)))")
            return
        }
        action()
    }

    private func swipeStartKind(at point: CGPoint) -> String {
        var view = UIApplication.shared.appKeyWindow?.hitTest(point, with: nil)
        while let current = view {
            if current is UITextField || current is UITextView { return "field" }
            if current is UIControl { return "button" }
            if current is UICollectionViewCell || current is UITableViewCell { return "row" }
            view = current.superview
        }
        return "gap"
    }

    private func swipeScope(_ dx: CGFloat) {
        let start = LastTouch.global
        let first = swipeModel.kind == nil
        let kind = swipeModel.classify(startX: start.x)
        tapGuardBox.guard.note(touch: start, moved: abs(dx))
        if first {
            TouchLog.log("search swipe kind \(kind) from x \(Int(start.x))")
            TouchLog.log("search swipe start over \(swipeStartKind(at: start))")
        }
        guard kind == .tabs else {
            if first { TouchLog.log("search swipe ignored, edge swipe") }
            return
        }
        let all = SearchScope.allCases
        guard let index = all.firstIndex(of: pickedScope) else { return }
        #if DEBUG
        if first { FrameHitchMeter.shared.start(label: "search tab swipe") }
        #endif
        _ = scopeDrag.changed(dx, index: index, count: all.count)
    }

    private func endScopeSwipe(_ velocity: CGFloat) {
        swipeModel.end()
        #if DEBUG
        FrameHitchMeter.shared.finish()
        #endif
        let all = SearchScope.allCases
        guard scopeDrag.dragging, let index = all.firstIndex(of: pickedScope) else { return }
        let (target, _) = scopeDrag.ended(velocity: velocity, index: index, count: all.count)
        scopeDrag.dragX = 0
        _ = scopeDrag.landed(target)
        scopeDrag.settled()
        guard target != index else { return }
        TouchLog.log("search scope swipe \(all[index].rawValue) -> \(all[target].rawValue)")
        switchScope(to: all[target])
    }

    private func switchScope(to next: SearchScope) {
        let leaving = pickedScope
        pickedScope = next
        guard next != leaving else { return }
        scopeSwitch += 1
        let ticket = scopeSwitch
        let finish = {
            guard ticket == scopeSwitch else { return }
            switchingScope = false
            if pickedScope != scope {
                shownPhase = .bar
                if pickedScope == .library { libraryHits = index.ranked(query) }
                scope = pickedScope
            }
            morph(toward: glassPhase, using: SearchGlassModel.scopeGrow)
        }
        if next == scope {
            switchingScope = false
            morphing = false
            morph(toward: glassPhase, using: SearchGlassModel.scopeGrow)
            return
        }
        switchingScope = true
        if shownPhase.isResults {
            withAnimation(SearchGlassModel.scopeShrink) { shownPhase = .bar } completion: { finish() }
        } else {
            finish()
        }
    }

    private var glassPhase: SearchGlassPhase { SearchGlassModel.phase(for: edgeHeldGlass ?? glassInput) }

    private func morph(toward target: SearchGlassPhase, using spring: Animation = .spring(duration: 0.5, bounce: 0.18)) {
        guard !morphing, !switchingScope, target != shownPhase else { return }
        morphing = true
        let step = SearchGlassModel.nextStep(from: shownPhase, toward: target, newQuery: queryIsNew)
        if step.isResults { queryIsNew = false }
        if step == .loadingCircle {
            withAnimation(.spring(duration: 0.5, bounce: 0.18)) { fieldShown = false }
        }
        withAnimation(spring) {
            shownPhase = step
        } completion: {
            if step != .loadingCircle {
                withAnimation(.easeOut(duration: 0.2)) { fieldShown = true }
            }
            morphing = false
            TouchLog.log("search morph landed \(step) field \(fieldShown)")
            morph(toward: glassPhase)
        }
    }

    private var searchGlass: some View {
        let full = max(fieldHeight, availableWidth - 24)
        let width: CGFloat
        let height: CGFloat
        let radius: CGFloat
        switch shownPhase {
        case .hidden, .bar:
            width = full
            height = fieldHeight
            radius = fieldHeight / 2
        case .loadingCircle:
            width = fieldHeight
            height = fieldHeight
            radius = fieldHeight / 2
        case .results(let list, _):
            width = full
            height = fieldHeight + list
            radius = 34
        }
        return VStack(spacing: 0) {
            searchBar
            if case .results(let list, let scrolls) = glassPhase {
                resultsList(height: list, scrolls: scrolls)
                    .opacity(fieldShown ? 1 : 0)
            }
        }
        .frame(width: width, height: height, alignment: .top)
        .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        .overlay { if shownPhase == .loadingCircle { ProgressView() } }
        .glassCardSurface(cornerRadius: radius)
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: Double.self) { $0.frame(in: .global).maxY } action: { glassBottom = $0 }
        .onChange(of: glassPhase, initial: true) { _, phase in
            TouchLog.log("search glass \(phase) room \(Int(glassRoom)) keyboard over \(Int(keyboardOverlap)) shown \(shownPhase) field \(fieldShown) morphing \(morphing) switching \(switchingScope) scope \(scope.rawValue) rows \(catalog.rows.count) suggestions \(catalog.suggestions.count) modules \(moduleSections.count)")
            morph(toward: phase)
        }
    }

    private var keyboardOverlap: Double {
        layoutFocused ? max(0, glassBottom - (keyboardTop - switcherHeight - 10)) : 0
    }

    private func resultsList(height: Double, scrolls: Bool) -> some View {
                    List {
                Group {
                if isLanding { recentSection }
                if isLanding { genreSection }
                if !isLanding, scope == .library { librarySections }
                if !isLanding, scope == .lyrics { lyricSection }
                if !isLanding, scope == .appleMusic {
                    // Suggestions, above the results, the way the trace has
                    // them: a 49 px magnifier at x=66 (16.3 pt at 22 pt), text
                    // starting at x=137 (45.7 pt), one row per 156 px (52 pt)
                    // with a divider on the row boundary.
                    if !catalog.suggestions.isEmpty { suggestionSection }
                    // One list, every kind, in the store's own order — songs,
                    // albums, singles, playlists, artists and music videos
                    // interleaved, the way the Music app draws a search. This
                    // was two blocks (an "Albums" section above a separate
                    // results section) until the ranked page showed that the store
                    // orders all of those kinds in one list, and that order is
                    // the screen.
                    resultsSection
                    // One section per online source that actually returned hits.
                    // Failing sources are silently omitted (no error banner —
                    // most community sources are flaky without keys).
                    moduleResultSections
                }
                if nothingFound {
                    Section {
                        Text("No results")
                            .font(.body)
                            .foregroundStyle(Palette.secondaryText)
                            .frame(maxWidth: .infinity, minHeight: noResultsHeight)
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
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(Self.rowInsets)
                }
                // A plain list: no grouped grey container behind the rows. The
                // rows themselves already draw no background, so this is what
                // makes the results read like a library list on black rather
                // than like a settings screen.
                .listStyle(.plain)
                .pageSwipe(pageCount: SearchScope.allCases.count, onChanged: swipeScope, onEnded: endScopeSwipe)
                .scrollContentBackground(.hidden)
                // A drag moves the keyboard with the list instead of
                // dismissing it outright (the reference app's behaviour), so the
                // field cannot silently lose focus on a small scroll.
                .scrollDismissesKeyboard(.immediately)
                .ignoresSafeArea(.keyboard)
                // The scope switcher floats over the results in Liquid Glass:
                // a safe-area inset keeps it pinned while rows scroll
                // underneath it, blurring behind the glass like the reference app.
                // The 10 pt bottom padding preserves the measured gap between
                // the switcher and the first row below it.
                .contentMargins(.top, 0, for: .scrollContent)
                .scrollDisabled(!scrolls)
                .contentMargins(.bottom, keyboardOverlap, for: .scrollContent)
                .onScrollGeometryChange(for: [Bool].self) { geo in
                    [geo.contentOffset.y + geo.contentInsets.top <= 1,
                     geo.contentOffset.y + geo.containerSize.height >= geo.contentSize.height + geo.contentInsets.bottom - 1]
                } action: { _, edges in
                    resultsAtTop = edges[0]
                    resultsAtBottom = edges[1]
                }
                .mask(ListFadeMask(atTop: resultsAtTop, atBottom: resultsAtBottom || !scrolls))
                .frame(height: height)
    }

    private enum SearchPullKind { case down, edge, other }

    private func pullChanged(_ value: DragGesture.Value) {
        let dx = value.translation.width
        let dy = value.translation.height
        if pullStart != value.startLocation {
            pullStart = value.startLocation
            pulling = nil
        }
        tapGuardBox.guard.note(touch: LastTouch.global, moved: hypot(dx, dy))
        if pulling == nil {
            let fromEdge = value.startLocation.x < SearchSwipeModel.edgeZone
            if fromEdge, dx > abs(dy) {
                pulling = .edge
                #if DEBUG
                FrameHitchMeter.shared.start(label: "search edge swipe")
                #endif
                edgeHeldGlass = glassInput
                keyboardUpBeforeEdge = keyboardTop.isFinite
                if keyboardUpBeforeEdge {
                    hideKeyboard()
                    #if DEBUG
                    FrameHitchMeter.shared.note("keyboard hide returned")
                    #endif
                }
            } else if dy > abs(dx), !fromEdge || dy > abs(dx) * 2, resultsAtTop {
                pulling = .down
            } else {
                pulling = .other
            }
            TouchLog.log("search pull \(pulling.map { "\($0)" } ?? "") from x \(Int(value.startLocation.x)) keyboard up=\(keyboardTop.isFinite)")
        }
        switch pulling {
        case .down: pullOffset = SearchSwipeModel.pullOffset(dragged: dy)
        case .edge:
            if close.follows { close.follow(value.translation) } else { edgeOffset = max(0, dx) }
        default: break
        }
    }

    private func pullEnded(_ value: DragGesture.Value) {
        let kind = pulling
        pulling = nil
        pullStart = nil
        let spring = Animation.spring(duration: 0.35, bounce: 0.2)
        switch kind {
        case .edge:
            let closes = SearchSwipeModel.edgeCloses(pulled: value.translation.width, predicted: value.predictedEndTranslation.width)
            TouchLog.log("search edge swipe ended closes=\(closes) pulled \(Int(value.translation.width))")
            #if DEBUG
            FrameHitchMeter.shared.finish()
            #endif
            if !closes { edgeHeldGlass = nil }
            if SearchSwipeModel.keyboardAfterEdgeSwipe(wasUp: keyboardUpBeforeEdge, closed: closes) { searchFocused = true }
            if close.follows {
                if closes {
                    searchFocused = false
                    SearchSession.closedByTap = true
                    withAnimation(.easeIn(duration: 0.36)) { dissolving = true }
                }
                close.release(closes: closes)
            } else if closes {
                closeByTap()
            } else {
                withAnimation(spring) { edgeOffset = 0 }
            }
        case .down:
            let outcome = SearchSwipeModel.pullOutcome(pulled: value.translation.height)
            TouchLog.log("search pull ended \(outcome) pulled \(Int(value.translation.height))")
            switch outcome {
            case .toggleKeyboard:
                toggleKeyboard()
                withAnimation(spring) { pullOffset = 0 }
            case .stay:
                withAnimation(spring) { pullOffset = 0 }
            }
        default:
            break
        }
    }

    private func hideKeyboard() {
        searchFocused = false
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }

    private func toggleKeyboard() {
        if keyboardTop.isFinite {
            hideKeyboard()
        } else {
            searchFocused = true
        }
    }

    private func closeByTap() {
        guard !dissolving else { return }
        searchFocused = false
        SearchSession.closedByTap = true
        withAnimation(.easeIn(duration: 0.4)) {
            dissolving = true
        } completion: {
            close()
        }
    }

    private var nothingFound: Bool {
        !isLanding && typingPaused && resultRowCount == 0 && !(scope == .lyrics && lyricIndex == nil) && !catalog.isSearching && !moduleSearching
    }

    private var isLanding: Bool {
        query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.secondaryText)
            .padding(.top, Design.Space.m)
    }

    private var resultRowCount: Int {
        switch scope {
        case .library:
            return libraryHits.count
        case .appleMusic:
            return catalog.suggestions.count + catalog.rows.count
                + moduleSections.reduce(0) { $0 + $1.hits.count }
        case .lyrics:
            return lyricHits.count
        }
    }

    private struct LyricHit: Identifiable {
        let track: MediaItem
        let line: String
        var id: String { track.id }
    }

    private struct LyricIndex: Sendable {
        let tracks: [MediaItem]
        let search: LyricSearchIndex
    }

    @ViewBuilder
    private var lyricSection: some View {
        Section {
            ForEach(lyricHits) { hit in
                Button { press { playLocal(hit.track) } } label: {
                    HStack(spacing: Design.Space.l) {
                        ArtworkView(url: hit.track.artworkURL, size: 56)
                        VStack(alignment: .leading, spacing: Design.Space.xxs) {
                            Text(kindSubtitle(hit.track.title, artist: hit.track.artistName))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                            highlighted(hit.line)
                                .lineLimit(2)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, Design.Space.ml)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func playLocal(_ song: MediaItem) {
        playbackError = nil
        let albumTracks = index.albums.first { $0.tracks.contains { $0.id == song.id } }?.tracks
        play(song, queue: albumTracks ?? [song], errorSink: { playbackError = $0 })
    }

    private func playModule(_ song: MediaItem, in section: ModuleSearchSection) {
        playbackError = nil
        // Queue the whole result page for that source so next/previous flows
        // through those search results (stream URLs resolve lazily per track).
        play(song, queue: section.hits, errorSink: { playbackError = $0 })
    }

    private func playCatalog(_ song: MediaItem, queue: [MediaItem]) {
        playbackError = nil
        rememberSearch(query)
        // Resolution happens inside the player (see PlaybackCoordinator), so
        // the queue keeps the catalog rows and every skip resolves the same
        // way this tap does.
        Task {
            do {
                try await MusicBackend.shared.player.play(song, queue: queue)
            } catch {
                playbackError = (error as? PlaybackCoordinator.PlaybackError)?.reason
                    ?? error.localizedDescription
            }
        }
    }

    private func play(_ song: MediaItem, queue: [MediaItem],
                      errorSink: @escaping (String?) -> Void) {
        rememberSearch(query)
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
    #endif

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
            // The keyboard is deliberately NOT dismissed: the reference app keeps
            // the field focused when a suggestion is tapped, and dropping it
            // here slammed the keyboard shut on every tap.
            press {
                query = term
                catalog.search(term)
                rememberSearch(term)
            }
        } label: {
            HStack(spacing: Design.Search.rowIconGap) {
                Image(icon: "magnifyingglass")
                    .font(.system(size: Design.Search.searchIconSize, weight: .regular))
                    .foregroundStyle(.secondary)
                    .frame(width: Design.Search.searchIconWidth)
                    // Net +6 px right of its original spot: 11 px left as asked,
                    // 12 px right, then 5 px right more.
                    .offset(x: 6.0 / 3)
                highlighted(term)
                    // 17 pt: the trace's "music videos" runs 97 pt wide from
                    // x=45.7; 19 pt drew it 109 pt.
                    .font(.system(size: Design.TextSize.body))
                    .lineLimit(1)
                    // 3 px left, independent of the icon's 11.
                    .offset(x: -3.0 / 3)
                Spacer(minLength: 0)
            }
            .frame(height: Design.Search.suggestionRowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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

    /// 3-dot menu for album rows (search + ranked): the row body opens the
    /// album, so the menu is Add to Library / Download / Share — the same
    /// catalog-spec strip as song rows. Track fetches happen inside each
    /// action (user-initiated, infrequent); album rows carry no tracks.
    private func albumDotsMenu(_ album: OnlineAlbum) -> some View {
        NativeDotsMenu(
            hasAlbum: false,
            onPlay: {},
            onGoToAlbum: {},
            onAddToPlaylist: {},
            addToLibrary: {
                Task {
                    guard let tracks = try? await SearchService.shared.tracks(for: album) else { return }
                    DatabaseStore.addToLibrary(tracks)
                }
            },
            downloadOffline: {
                Task {
                    guard let tracks = try? await SearchService.shared.tracks(for: album) else { return }
                    await OfflineDownloadManager.shared.downloadBatch(tracks, label: album.title)
                }
            },
            shareItems: { [ShareText.card(album.title, album.artistName)] }
        )
        .frame(width: Design.Control.small, height: Design.Control.tap)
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
            HStack(spacing: Design.Space.l) {
                Button { press { playCatalog(song, queue: playableSongs) } } label: {
                    HStack(spacing: Design.Space.l) {
                        ArtworkView(url: song.artworkURL, size: 56)
                        featureTexts(title: song.title,
                                     subtitle: kindSubtitle("Song", artist: song.artistName),
                                     isExplicit: song.isExplicit, songID: song.id)
                    }
                }
                .buttonStyle(.plain)
                Spacer(minLength: 8)
                // MENU OVERHAUL: search rows follow the catalog spec —
                // [Add to Library | Share] strip, then Go to Album. Add to
                // Library persists the row to the metadata DB (idempotent);
                // the library rescan keeps catalog rows (see planScan).
                NativeDotsMenu(
                    hasAlbum: albumForSong(song) != nil,
                    onPlay: {},
                    onGoToAlbum: {
                        if let album = albumForSong(song) { openOnline(album, zoomID: album.id) }
                    },
                    onAddToPlaylist: {},
                    addToLibrary: { DatabaseStore.addToLibrary([song]) },
                    downloadOffline: { Task { await OfflineDownloadManager.shared.download(song) } },
                    shareItems: { ShareKit.items(for: song) },
                    shareSong: song
                )
                .frame(width: Design.Control.small, height: Design.Control.tap)
            }
            .padding(.vertical, Design.Space.ml)
            .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
            .contentShape(Rectangle())

        case .album(let album):
            // The chevron is drawn here rather than left to the NavigationLink.
            // A list's own disclosure indicator cannot be nudged at all. Measured
            // against the trace after drawing our own: the glyph lands 2 px left
            // of the trace's at the row's trailing edge and level with it, so the
            // correction is +2 px in x and nothing in y — 2/3 pt, which at 3×
            // still lands on a whole pixel.
            // Sibling tap zones, never nested (see .song above): the dots sit
            // beside the open-album button, matching song rows.
            HStack(spacing: Design.Space.l) {
                Button { press { openOnline(album, zoomID: "album:\(album.id)") } } label: {
                    featureRow(artworkURL: album.artworkURL,
                               title: album.title,
                               subtitle: albumRowSubtitle(album),
                               isExplicit: album.isExplicit,
                               zoomID: "album:\(album.id)") {
                        chevron()
                    }
                }
                .buttonStyle(.plain)
                albumDotsMenu(album)
            }

        case .ranked(let item) where item.kind == "album":
            // Albums lead somewhere, so they get the chevron whichever surface
            // found them — the store's ranked list or the album search.
            // Same sibling dots menu as plain album rows.
            HStack(spacing: Design.Space.l) {
                Button { press { openOnline(catalog.album(for: item), zoomID: "ranked:\(item.id)") } } label: {
                    featureRow(artworkURL: item.artworkURL,
                               title: item.title,
                               subtitle: item.subtitle,
                               isExplicit: item.isExplicit,
                               zoomID: "ranked:\(item.id)") {
                        chevron()
                    }
                }
                .buttonStyle(.plain)
                albumDotsMenu(catalog.album(for: item))
            }

        case .ranked(let item) where item.kind == "artist":
            Button { press { openOnlineArtist(item) } } label: {
                featureRow(artworkURL: item.artworkURL,
                           title: item.title,
                           subtitle: item.subtitle,
                           isArtist: true) {
                    chevron()
                }
            }
            .buttonStyle(.plain)

        case .ranked(let item) where item.kind == "playlist":
            Button { press { openOnlinePlaylist(item) } } label: {
                featureRow(artworkURL: item.artworkURL,
                           title: item.title,
                           subtitle: item.subtitle,
                           isExplicit: item.isExplicit,
                           zoomID: "ranked:\(item.id)") {
                    chevron()
                }
            }
            .buttonStyle(.plain)

        case .ranked(let item):
            // Leftover kinds (music videos): the store ranked them and we can
            // describe them, but we cannot play them. White 3-dot, fixed at
            // the trailing edge, offering the store page rather than a dead end.
            featureRow(artworkURL: item.artworkURL,
                       title: item.title,
                       subtitle: item.subtitle) {
                rowMenu {
                    if let url = item.url, AddressCheck.isAppleMusicPage(url) {
                        Link(destination: url) {
                            Label("Open in Apple Music", icon: "arrow.up.right.square")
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
        Image(icon: "ellipsis")
            .foregroundStyle(.white)
            .frame(width: Design.Control.small, height: Design.Control.tap)
            .contentShape(Rectangle())
    }

    /// Reference-app kind subtitle: "Song · Kanye West", "Album · Playboi Carti".
    /// The row says what the hit *is*, not just who made it.
    private func kindSubtitle(_ kind: String, artist: String) -> String {
        artist.isEmpty ? kind : "\(kind) · \(artist)"
    }

    /// Query highlight: the letters typed so far render full white, the rest
    /// at 50% — the reference app's search-result treatment. Every match lights up, not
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
        catalog.songAlbums[song.id]
    }

    /// The 3-dot menu for rows that cannot play. Songs use `songDots`.
    private func rowMenu<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        Menu {
            content()
        } label: {
            dotsGlyph
        }
        .plainMenuTint()
    }

    /// The Library half of search, extracted from `body` for the same reason as
    /// the catalog half below.
    @ViewBuilder
    private var librarySections: some View {
        Section {
            ForEach(libraryHits) { hit in
                switch hit {
                case .album(let album): libraryAlbumRow(album)
                case .song(let song): librarySongRow(song)
                }
            }
        }
    }

    private func libraryAlbumRow(_ album: LocalAlbum) -> some View {
        Button { press { zoomGrid.open(album) } } label: {
            featureRow(artworkURL: album.artworkURL,
                       title: album.title,
                       subtitle: kindSubtitle("Album", artist: album.artistName),
                       zoomID: album.id) {
                chevron()
            }
        }
        .buttonStyle(.plain)
        .contextMenu {
            addToPlaylistButton(album.tracks)
            // Same text card the album screen shares (title line
            // + full numbered tracklist in canonical order).
            Button {
                ShareKit.present([ShareText.album(album.title, album.artistName,
                                                  trackTitles: AlbumPresentation.canonicalOrder(album.tracks).map(\.title))])
            } label: {
                Label("Share…", icon: "square.and.arrow.up")
            }
        }
        .plainMenuTint()
    }

    private func librarySongRow(_ song: MediaItem) -> some View {
        Button { press { playLocal(song) } } label: {
            featureRow(artworkURL: song.artworkURL,
                       title: song.title,
                       subtitle: kindSubtitle("Song", artist: song.artistName),
                       isExplicit: song.isExplicit, songID: song.id) {}
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
        .contextMenu {
            addToPlaylistButton([song])
            Button { ShareKit.song(song) } label: {
                Label("Share…", icon: "square.and.arrow.up")
            }
        }
        .plainMenuTint()
    }

    /// The catalog half of the list, in pieces. These were inline in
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
                    // The trace has rows starting at 20 pt (artwork at x=60 px);
                    // a plain list insets to 16.
                }
        }
    }

    @ViewBuilder
    private var moduleResultSections: some View {
        ForEach(moduleSections) { section in
            Section {
                sectionTitle(section.name)
                ForEach(section.hits) { song in
                    Button { press { playModule(song, in: section) } } label: {
                        featureRow(artworkURL: song.artworkURL,
                                   title: song.title,
                                   subtitle: kindSubtitle("Song", artist: song.artistName),
                                   isExplicit: song.isExplicit, songID: song.id) {}
                    }
                    .buttonStyle(.plain)
                    .contentShape(Rectangle())
                    .contextMenu {
                        addToPlaylistButton([song])
                        Button { ShareKit.song(song) } label: {
                            Label("Share…", icon: "square.and.arrow.up")
                        }
                    }
                    .plainMenuTint()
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

    /// The subtitle a search-list album row carries: **the store's own wording for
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
    private func openOnline(_ album: OnlineAlbum, zoomID: String) {
        zoomGrid.open(id: zoomID, title: album.title, page: OnlineAlbumVersionsPage(album: album))
    }

    private func openOnlineArtist(_ item: AppleSearchRanking.CatalogItem) {
        let artist = OnlineArtist(provider: .itunes,
                                  artistID: item.id,
                                  name: item.title,
                                  artworkURL: item.artworkURL,
                                  subtitle: item.subtitle)
        zoomGrid.open(id: "artist:\(item.id)", title: item.title, page: OnlineArtistView(artist: artist))
    }

    private func openOnlinePlaylist(_ item: AppleSearchRanking.CatalogItem) {
        let playlist = OnlinePlaylist(id: item.id,
                                      title: item.title,
                                      curator: AppleSearchRanking.artist(from: item.subtitle),
                                      subtitle: item.subtitle,
                                      artworkURL: item.artworkURL,
                                      url: item.url,
                                      isExplicit: item.isExplicit)
        zoomGrid.open(id: "ranked:\(item.id)", title: item.title, page: OnlinePlaylistView(playlist: playlist))
    }

    private func chevron() -> some View {
        Image(icon: "chevron.right")
            .font(.system(size: Design.Search.chevronSize, weight: .medium))
            .foregroundStyle(Color(white: 0.50))
            .scaleEffect(y: 39.0 / 37.0)
            .offset(x: 2.0 / 3, y: 0)
    }

    /// The text half of a feature row — 15.0 title + E badge, 12.6 subtitle.
    /// Shared by featureRow and the song row so the two can never drift.
    /// (15.5 → 15.2 → 15.0: trace "MUSIC" 135 px wide, 32 px cap; 13 → 12.6:
    /// 13 × 362/373 = 12.62 against the trace's "Album · Playboi Carti".)
    private func featureTexts(title: String, subtitle: String, isExplicit: Bool = false, songID: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.xxs) {
            HStack(spacing: Design.Search.featureTitleGap) {
                Text(title).font(.system(size: Design.TextSize.subheadline)).foregroundStyle(.white).lineLimit(1)
                if isExplicit { ExplicitBadge.list(songID) }
            }
            Text(subtitle).font(.system(size: Design.Search.featureSubtitleSize)).foregroundStyle(.secondary).lineLimit(1)
        }
    }

    /// A 56 pt feature row — albums, songs, singles, playlists, artists and
    /// music videos all share one row: 168 px artwork on a 76 pt pitch.
    /// Albums keep exactly this (correct, untouched); songs were on a smaller
    /// row before and now match the artist size. `isArtist` gives
    /// artist rows the reference app's circle crop.
    private func featureRow<Trailing: View>(artworkURL: URL?,
                                            title: String,
                                            subtitle: String,
                                            isExplicit: Bool = false,
                                            songID: String? = nil,
                                            isArtist: Bool = false,
                                            zoomID: String? = nil,
                                            @ViewBuilder trailing: () -> Trailing) -> some View {
        HStack(spacing: Design.Space.l) {
            if isArtist {
                ArtistPhotoView(name: title, size: 56, known: artworkURL)
            } else {
                ArtworkView(url: artworkURL, size: 56)
                    .albumZoomAnchor(id: zoomID ?? "", in: zoomID == nil ? nil : zoomGrid, side: 56)
            }
            featureTexts(title: title, subtitle: subtitle, isExplicit: isExplicit, songID: songID)
            Spacer(minLength: 8)
            trailing()
        }
        // The trace's rows are 228 px apart with 168 px artwork: 56 pt of art on
        // a 76 pt pitch, i.e. 20 pt of clear space between rows. Without this
        // the rows sat edge to edge on the rows' own 56 pt.
        // The trace's row dividers span the full width from the 20 pt inset,
        // not the text-inset default a plain list uses.
        .padding(.vertical, Design.Space.ml)
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
        .contentShape(Rectangle())
    }
}

