import SwiftUI
import TipKit

// MARK: - Search (one big search: local library + all online sources together)

struct SearchView: View {
    @Binding var query: String
    @Binding var fieldActive: Bool
    @FocusState private var searchFocused: Bool
    @ObservedObject private var index = LocalSearchIndex.shared
    @ObservedObject private var modules = ModuleRegistry.shared
    @ObservedObject private var catalog = SearchService.shared
    @State private var songHits: [MediaItem] = []
    @State private var albumHits: [LocalAlbum] = []
    @State private var moduleSections: [ModuleSearchSection] = []
    @State private var moduleSearching = false
    @State private var resolvingItemID: String?
    @State private var playbackError: String?
    @State private var searchTask: Task<Void, Never>?
    @State private var openAlbum: OnlineAlbum?
    @State private var pendingAdd: PendingPlaylistAdd?
    @State private var showModules = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    if isLanding {
                        if !recentSearches.isEmpty { recentSearchesCard }
                    } else {
                        resultsCard
                    }
                }
                .padding(.horizontal, SearchMetrics.screenInset)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .top, spacing: 12) {
                SearchQueryCard(text: $query, focus: $searchFocused,
                                onSubmit: { rememberSearch(query) },
                                onClose: { fieldActive = false })
                    .padding(.horizontal, SearchMetrics.screenInset)
            }
            .safeAreaInset(edge: .bottom) {
                HStack {
                    Spacer()
                    Button("Modules", systemImage: "puzzlepiece.extension") { showModules = true }
                        .buttonStyle(.universalCompact)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 8)
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $openAlbum) { OnlineAlbumView(album: $0) }
            .navigationDestination(isPresented: $showModules) { ModulesScreen() }
            .onChange(of: query) { _, newValue in apply(newValue) }
            #if DEBUG
            .task {
                guard ProcessInfo.processInfo.environment["AMR_SHOW"] == "recents" else { return }
                if recentSearches.isEmpty { ["money trees", "blinding lights", "nights"].reversed().forEach(rememberSearch) }
            }
            #endif
            .task {
                #if DEBUG
                if let snapshot = UserDefaults.standard.string(forKey: "snapshotQuery"),
                   !snapshot.isEmpty {
                    query = snapshot
                }
                if let posed = UserDefaults.standard.string(forKey: "snapshotSuggestions") {
                    catalog.setSuggestionsForSnapshot(
                        posed.split(separator: ",").map(String.init))
                }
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
            .onChange(of: catalog.rows) { _, _ in dumpRowsIfAsked() }
            .onChange(of: catalog.rows) { _, _ in reposeSnapshotRowsIfPosed() }
            #endif
            .sheet(item: $pendingAdd) { add in AddToPlaylistSheet(items: add.items) }
        }
        .tint(nil)
        .onAppear {
            fieldActive = true
            searchFocused = true
        }
    }

    private var resultsCard: some View {
        SearchGlassCard {
            suggestionSection
            resultsSection
            librarySections
            moduleResultSections
            statusLines
        }
    }

    @ViewBuilder
    private var statusLines: some View {
        if moduleSearching || catalog.isSearching {
            statusText("Searching online…")
        }
        if let error = playbackError {
            Text(error).font(.footnote).foregroundStyle(.orange).padding(.vertical, 12)
        }
        if catalog.isShowingCached, !catalog.sections.isEmpty {
            statusText("Showing saved results — some sources are unavailable right now.")
        }
        if !moduleSearching, !catalog.isSearching, isEmpty {
            statusText("No results.")
        }
    }

    private func statusText(_ text: String) -> some View {
        Text(text)
            .font(SearchMetrics.subtitle)
            .foregroundStyle(Palette.secondaryText)
            .padding(.vertical, 14)
    }

    private var isEmpty: Bool {
        albumHits.isEmpty && songHits.isEmpty && catalog.rows.isEmpty
            && catalog.suggestions.isEmpty && moduleSections.isEmpty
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
            guard let collected = await modules.searchSections(query: trimmed, sources: sources) else { return }
            moduleSections = collected
            moduleSearching = false
        }
    }

    /// Last 50 searches, newest first (owner): shown while the field is up and empty.
    @FileStorage(RecentSearches.storageKey) private var recentSearchesRaw = ""
    private var recentSearches: [String] {
        RecentSearches.list(from: recentSearchesRaw)
    }
    private func rememberSearch(_ text: String) {
        if let updated = RecentSearches.remembering(text, in: recentSearchesRaw) {
            recentSearchesRaw = updated
        }
    }

    private var recentSearchesCard: some View {
        SearchGlassCard {
            SearchCardSection(title: "Recent Searches") {
                Button("Clear") { recentSearchesRaw = "" }
                    .buttonStyle(.plain)
                    .font(SearchMetrics.header)
                    .foregroundStyle(Palette.secondaryText)
            } content: {
                ForEach(recentSearches, id: \.self) { term in
                    suggestionRow(term)
                        .contextMenu {
                            Button("Remove", systemImage: "trash", role: .destructive) {
                                recentSearchesRaw = recentSearches.filter { $0 != term }.joined(separator: "\n")
                            }
                        }
                }
            }
        }
    }

    private var isLanding: Bool {
        query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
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
            query = term
            catalog.search(term)
            rememberSearch(term)
        } label: {
            HStack(spacing: SearchMetrics.artGap) {
                IconBox(systemName: "magnifyingglass", size: 22, font: .body)
                    .foregroundStyle(Palette.secondaryText)
                highlighted(term)
                    .font(.title3.weight(.medium))
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .frame(height: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
            onPlay: { openAlbum = album },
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
        .frame(width: 32, height: 44)
    }

    /// One row of the unified list.
    @ViewBuilder
    private func rowView(_ row: SearchService.SearchRow) -> some View {
        switch row {
        case .song(let song):
            // Sibling tap zones, never nested: the body plays, the dots open
            // their menu (or play, for singles). A Menu inside a Button label
            // never opens reliably — the parent swallows the tap — so the
            // dots sit beside the play button.
            HStack(spacing: 12) {
                Button { playCatalog(song, queue: playableSongs) } label: {
                    featureRow(artworkURL: song.artworkURL,
                               title: song.title,
                               subtitle: kindSubtitle("Song", artist: song.artistName)) { EmptyView() }
                }
                .buttonStyle(.plain)
                Spacer(minLength: 8)
                // Matching a catalog row to a full-length source costs one
                // upstream search, so show it rather than look frozen.
                if resolvingItemID == song.id {
                    Color.clear.frame(width: 20, height: 20)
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
                        downloadOffline: { Task { await OfflineDownloadManager.shared.download(song) } },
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
                        downloadOffline: { Task { await OfflineDownloadManager.shared.download(song) } },
                        shareItems: { ShareKit.items(for: song) }
                    )
                    .frame(width: 32, height: 44)
                }
            }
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
            HStack(spacing: 12) {
                Button { openAlbum = album } label: {
                    featureRow(artworkURL: album.artworkURL,
                               title: album.title,
                               subtitle: albumRowSubtitle(album),
                               isExplicit: album.isExplicit) {
                        chevron()
                    }
                }
                .buttonStyle(.plain)
                albumDotsMenu(album)
            }

        case .ranked(let item) where item.kind == "album":
            // Albums lead somewhere, so they get the chevron whichever surface
            // found them — Apple's ranked list or the album search.
            // Same sibling dots menu as plain album rows.
            HStack(spacing: 12) {
                Button { openAlbum = catalog.album(for: item) } label: {
                    featureRow(artworkURL: item.artworkURL,
                               title: item.title,
                               subtitle: item.subtitle,
                               isExplicit: item.isExplicit) {
                        chevron()
                    }
                }
                .buttonStyle(.plain)
                albumDotsMenu(catalog.album(for: item))
            }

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
            .buttonStyle(.plain)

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
        .plainMenuTint()
    }

    /// The Library half of search, extracted from `body` for the same reason as
    /// the Apple Music half below.
    @ViewBuilder
    private var librarySections: some View {
        if !albumHits.isEmpty || !songHits.isEmpty {
            SearchCardSection(title: "In Your Library") {
                SearchCardRows(items: albumHits) { album in
                    NavigationLink {
                        LocalAlbumView(album: album)
                    } label: {
                        resultRow(artworkURL: album.artworkURL,
                                  title: album.title,
                                  subtitle: kindSubtitle("Album", artist: album.artistName))
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        addToPlaylistButton(album.tracks)
                        Button {
                            ShareKit.present([ShareText.album(album.title, album.artistName,
                                                              trackTitles: AlbumPresentation.canonicalOrder(album.tracks).map(\.title))])
                        } label: {
                            Label("Share…", systemImage: "square.and.arrow.up")
                        }
                    }
                    .plainMenuTint()
                }
                SearchCardRows(items: songHits) { song in
                    Button { playLocal(song) } label: {
                        resultRow(artworkURL: song.artworkURL,
                                  title: song.title,
                                  subtitle: kindSubtitle("Song", artist: song.artistName))
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        addToPlaylistButton([song])
                        Button { ShareKit.present([ShareText.card(song.title, song.artistName)]) } label: {
                            Label("Share…", systemImage: "square.and.arrow.up")
                        }
                    }
                    .plainMenuTint()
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
        if !catalog.suggestions.isEmpty {
            SearchCardSection(title: "Suggestions") {
                ForEach(catalog.suggestions, id: \.self) { term in suggestionRow(term) }
            }
        }
    }

    @ViewBuilder
    private var resultsSection: some View {
        if !catalog.rows.isEmpty {
            SearchCardSection(title: "Top Results") {
                SearchCardRows(items: catalog.rows) { row in rowView(row) }
            }
        }
    }

    @ViewBuilder
    private var moduleResultSections: some View {
        ForEach(moduleSections) { section in
            SearchCardSection(title: section.name) {
                SearchCardRows(items: section.hits) { song in
                    Button { playModule(song, in: section) } label: {
                        resultRow(artworkURL: song.artworkURL,
                                  title: song.title,
                                  subtitle: kindSubtitle("Song", artist: song.artistName))
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        addToPlaylistButton([song])
                        Button { ShareKit.present([ShareText.card(song.title, song.artistName)]) } label: {
                            Label("Share…", systemImage: "square.and.arrow.up")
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

    private func featureRow<Trailing: View>(artworkURL: URL?,
                                            title: String,
                                            subtitle: String,
                                            isExplicit: Bool = false,
                                            circularArtwork: Bool = false,
                                            @ViewBuilder trailing: @escaping () -> Trailing) -> some View {
        SearchResultRow(artworkURL: artworkURL, title: highlighted(title), subtitle: subtitle,
                        circular: circularArtwork,
                        badge: isExplicit ? AnyView(explicitBadge()) : nil,
                        trailing: trailing)
    }

    private func resultRow(artworkURL: URL?, title: String, subtitle: String) -> some View {
        SearchResultRow(artworkURL: artworkURL, title: highlighted(title), subtitle: subtitle) { EmptyView() }
    }
}
