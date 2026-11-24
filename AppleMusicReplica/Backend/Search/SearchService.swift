import Combine
import Foundation
import os

/// Aggregated catalog search across every native provider.
///
/// Design rules — these are the "won't die easily" contract:
///
/// 1. **Fan out, never chain.** Providers are queried concurrently and a slow
///    one is abandoned at a hard timeout; it can never hold up the others.
/// 2. **No single point of failure.** One vendor having a bad day thins the
///    catalog. The Search tab still returns results.
/// 3. **Bench, don't hammer.** A provider that fails repeatedly is skipped for
///    a short window (then retried), so a dead vendor does not tax every
///    keystroke.
/// 4. **Cache last-known-good.** Repeating a query is instant, and if every
///    provider is down the last results still render instead of a blank tab.
/// 5. **Surface the failure.** Per-provider health is published so the UI can
///    say "Unavailable" rather than silently looking empty.
@MainActor
final class SearchService: ObservableObject {
    static let shared = SearchService()

    /// The query the current publish targets. `publish` is called twice per
    /// search (songs first, albums second) and needs the cache key the task
    /// body already computed; `store` refuses a stale one.
    private var lastQuery = ""

    /// One result section. Today there is exactly one — the merged catalog —
    /// but the shape is kept so a future provider that genuinely is its own
    /// world can get its own list without disturbing this one.
    struct Section: Identifiable, Sendable {
        let id: String
        let name: String
        /// Providers whose hits are in this section, best first.
        let providers: [SearchProviderID]
        let hits: [MediaItem]
    }

    @Published private(set) var sections: [Section] = []
    @Published private(set) var isSearching = false
    /// True when the shown sections came from cache because every live query
    /// failed — the UI shows a "showing last results" note.
    @Published private(set) var isShowingCached = false
    @Published private(set) var health: [SearchProviderID: ProviderHealth] = [:]

    /// Other sources carrying the same recording, keyed by the id of the row
    /// that leads the merged group. Populated by `CatalogMerge`.
    @Published private(set) var alternateSources: [String: [MediaItem]] = [:]

    /// Album rows for the current query. Albums come from the same providers as
    /// tracks and are de-duplicated and ranked by the same rules, but they
    /// carry no track list: a search page does not need one, and fetching it
    /// for every album would be dozens of requests per keystroke. The tracks
    /// are pulled on demand by `tracks(for:)` when an album is opened.
    @Published private(set) var albums: [OnlineAlbum] = []

    /// The one list the Search tab draws: songs, albums, singles, playlists,
    /// artists and music videos interleaved in Apple's own order.
    ///
    /// This replaced two sections — an "Albums" block and a separate results
    /// block — because the Music app shows one list, and `top-search-section`
    /// is already a single ranked order across all those kinds.
    @Published private(set) var rows: [SearchRow] = [] {
        // Covers reveal top to bottom; started here, before any row's own
        // loader, so the rows join these ordered downloads.
        didSet {
            guard rows != oldValue else { return }
            ArtworkCache.shared.loadInOrder(rows.compactMap(\.artworkURL),
                                            pixels: ArtworkCache.pixels(for: 56))
        }
    }

    /// Search suggestions — the terms Apple Music prints above the results.
    ///
    /// For a long time this stayed empty because every source probed was dead
    /// or unauthorised; `AppleSearchSuggestions` now reads them from the same
    /// API the web player uses, which needed its bearer token (see that file
    /// for the route and the two parameter traps). For `music` Apple returns
    /// "music videos", "musicals", "musica cristiana" — the trace's own three
    /// rows, which is how we know the design was drawn from this endpoint.
    /// Still empty when Apple is unreachable, and the strip draws nothing.
    @Published private(set) var suggestions: [String] = []

    /// Set when the snapshot rig has posed its own terms: live ones must not
    /// then replace them mid-capture. Never set outside Debug.
    private var suggestionsArePosed = false

    #if DEBUG
    /// Snapshot hook for the comparison rig: pose rows carrying the trace's own
    /// strings. Two different strings can't be compared glyph by glyph, so
    /// type and layout can only be tuned against it by borrowing its text.
    func setRowsForSnapshot(_ posed: [SearchRow]) { rows = posed }
    #endif

    #if DEBUG
    /// Snapshot hook for the comparison rig: pose the strip, for measuring its
    /// rows when the live terms are not the trace's. Called from the
    /// launch-argument block in `SearchView`.
    func setSuggestionsForSnapshot(_ terms: [String]) {
        suggestions = terms
        suggestionsArePosed = true
    }
    #endif

    /// One row in the unified list.
    enum SearchRow: Identifiable, Equatable {
        /// Playable. Tapping plays it and queues every other song in the list.
        case song(MediaItem)
        /// Navigable: opens the album screen, which fetches its track list.
        case album(OnlineAlbum)
        /// Descriptive only — an artist, playlist or music video Apple ranked.
        /// Its title, subtitle and artwork come from the page we already fetch,
        /// but we have nothing to play for it yet, so the row carries a menu
        /// rather than pretending to be tappable.
        case ranked(AppleSearchRanking.CatalogItem)

        var artworkURL: URL? {
            switch self {
            case .song(let item): return item.artworkURL
            case .album(let album): return album.artworkURL
            case .ranked(let item): return item.artworkURL
            }
        }

        var id: String {
            switch self {
            case .song(let item): return "row.song:\(item.id)"
            case .album(let album): return "row.album:\(album.id)"
            case .ranked(let item): return "row.\(item.kind):\(item.id)"
            }
        }
    }

    /// Everything the Settings → Sources list renders. `.youtube` is in here
    /// because the bundled playback module is a first-class source, not a
    /// private implementation detail of the resolver.
    static let allProviders: [SearchProviderID] = [.itunes, .youtube]

    private let providers: [any SearchProvider] = [
        ITunesProvider(),
    ]

    /// Last-known-good results per query, so the tab survives an outage.
    private struct Cached {
        var results: [SearchProviderID: [MediaItem]]
        /// The ordering authority's verdict for this query, cached alongside so
        /// the instant cached paint keeps the same ranking as the fresh one.
        var ranking: AppleSearchRanking.Order
        /// Albums and the ranked list travel with the results, so a cached
        /// paint rebuilds the same one list rather than only the song half.
        var albums: [OnlineAlbum] = []
        var ranked: [AppleSearchRanking.CatalogItem] = []
    }
    private var cache = LRUCache<String, Cached>(limit: 20)
    private var searchTask: Task<Void, Never>?
    private var albumTask: Task<[OnlineAlbum], Never>?

    private init() {}

    // MARK: - Search

    /// Run a search. Cancels any in-flight one (typing is a stream of these).
    @MainActor private final class AppleRankedBox { var done = false }

    private static func appleRanked(_ query: String) async -> (AppleSearchRanking.Order, [MediaItem]) {
        let t0 = CFAbsoluteTimeGetCurrent()
        let order = await AppleSearchRanking.shared.order(for: query)
        amrTimingLog("search apple order alone \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
        return (order, await AppleStoreLookup.shared.rows(for: order.appleIDs))
    }

    func search(_ rawQuery: String, limit: Int = 25) {
        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        searchTask?.cancel()
        albumTask?.cancel()
        albumTask = nil

        guard query.count >= 2 else {
            sections = []
            alternateSources = [:]
            albums = []
            rows = []
            lastQuery = ""
            if !suggestionsArePosed { suggestions = [] }
            isSearching = false
            isShowingCached = false
            return
        }
        lastQuery = query
        // A new query starts with NO albums: the first paint below must
        // never show the previous query's rows (the cached branch refills
        // this when it has that query's albums).
        self.albums = []
        sections = []
        alternateSources = [:]
        rows = []

        // Paint cached results immediately if we have them; the fresh pass
        // below replaces them when it lands.
        if let cached = cache.value(for: query) {
            let built = Self.buildSections(from: cached.results,
                                           query: query,
                                           ranking: cached.ranking)
            sections = built.sections
            alternateSources = built.alternates
            rows = Self.buildRows(ranked: visible(cached.ranked),
                                  songs: built.songs,
                                  albums: cached.albums)
            self.albums = cached.albums
            isShowingCached = true
        }
        isSearching = true

        searchTask = Task { [weak self] in
            guard let self else { return }
            // Debounce: typing is a stream of changes, and the public APIs
            // have real budgets (iTunes allows roughly 20 requests/minute).
            // Cancellation from the next keystroke ends this sleep, so only
            // the last query in a burst actually hits the network.
            try? await Task.sleep(nanoseconds: 200_000_000)
            guard !Task.isCancelled else { return }

            // The ordering authority is fetched alongside the catalog rather
            // than before it, so ranking never delays the results themselves.
            // It supplies no rows — only the order they appear in.
            // Apple's order AND the lookup of its ranked rows run as one chain,
            // started now: the lookup used to wait for the provider search as
            // well, which put ~0.5-1s of serial wait before the first paint.
            let appleBox = AppleRankedBox()
            let appleTask = Task { () -> (AppleSearchRanking.Order, [MediaItem]) in
                let result = await Self.appleRanked(query)
                appleBox.done = true
                return result
            }
            async let spotifyOrder = SpotifyClient.shared.ranking(for: query, limit: limit)
            // Suggestions are the terms printed above the results, so they are
            // fetched alongside everything else and replaced when they land —
            // never awaited before the results, which must not wait on them.
            async let appleSuggestions = AppleSearchSuggestions.shared.suggestions(for: query)

            let t0 = CFAbsoluteTimeGetCurrent()
            func lap(_ step: String) { amrTimingLog("search \(step) at \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms") }
            var painted = false
            let outcomes = await self.fanOut(query: query, limit: limit) { outcome in
                guard !painted, !Task.isCancelled, let hits = outcome.hits, !hits.isEmpty else { return }
                painted = true
                let built = Self.buildSections(from: [outcome.id: hits], query: query,
                                               ranking: self.cache.peek(query)?.ranking ?? AppleSearchRanking.Order())
                self.sections = built.sections
                self.alternateSources = built.alternates
                self.rows = Self.buildRows(ranked: [], songs: built.songs, albums: self.albums)
                lap("first paint \(outcome.id)")
            }
            lap("providers")
            guard !Task.isCancelled else { return }

            // Apple's order is a page scrape (1-2s measured) and usually lands after
            // the songs (0.8-1.4s). Give it 0.25s; if it is still out, paint the
            // songs now and reorder when it lands (owner: search results faster).
            // Polled, not raced: awaiting a Task's value can't be cancelled, so a
            // task-group race waited for the scrape anyway (measured).
            for _ in 0..<5 where !appleBox.done { try? await Task.sleep(nanoseconds: 50_000_000) }
            if !appleBox.done, !Task.isCancelled {
                var quick: [SearchProviderID: [MediaItem]] = [:]
                for outcome in outcomes { if let hits = outcome.hits, !hits.isEmpty { quick[outcome.id] = hits } }
                if !quick.isEmpty {
                    // Not stored: the cache keeps only the fully ranked round.
                    let built = Self.buildSections(from: quick, query: query,
                                                   ranking: self.cache.peek(query)?.ranking ?? AppleSearchRanking.Order())
                    self.sections = built.sections
                    self.alternateSources = built.alternates
                    self.rows = Self.buildRows(ranked: [], songs: built.songs, albums: self.albums)
                    lap("early paint")
                }
            }
            let (apple, rankedAll) = await withTaskCancellationHandler {
                await appleTask.value
            } onCancel: { appleTask.cancel() }
            lap("appleOrder")
            // Every id Apple's *search* API already returned is a row we already
            // have, byte for byte (same `ITunesProvider.item` mapping): drop those.
            let known = Set((outcomes.first { $0.id == .itunes }?.hits ?? []).compactMap(\.appleStoreID))
            guard !Task.isCancelled else { return }
            let albumLookup = Task { await self.albumFanOut(query: query, limit: limit) }
            self.albumTask = albumLookup
            let ranked = rankedAll.filter { !known.contains($0.appleStoreID ?? "") }
            lap("rankedRows")

            // Spotify wins when it is configured, because setting it up was a
            // deliberate act; otherwise Apple's own app ordering leads.
            let spotify = await spotifyOrder
            lap("spotify")
            var ranking = apple
            if !spotify.isEmpty {
                // Apple's ids still ride along: they are what the rows are
                // resolved from, while Spotify supplies the order.
                ranking = AppleSearchRanking.Order(appleIDs: apple.appleIDs, keys: spotify)
            }

            // Superseded while the ordering awaits ran: stop here. A stale
            // round must not write the newer query's state — and its
            // cancellation-induced provider failures must not bench those
            // providers for the round that replaced it.
            guard !Task.isCancelled else { return }

            var fresh: [SearchProviderID: [MediaItem]] = [:]
            for outcome in outcomes {
                if let hits = outcome.hits {
                    self.record(success: outcome.id)
                    if !hits.isEmpty { fresh[outcome.id] = hits }
                } else {
                    self.record(failure: outcome.id, error: outcome.error ?? "error")
                }
            }

            // Merge with cached results for providers that are benched/failed
            // this round, so one bad vendor does not blank part of the list.
            // A genuine use of the query — touches recency.
            var merged = fresh
            if let cached = self.cache.value(for: query) {
                for (id, hits) in cached.results where merged[id] == nil { merged[id] = hits }
            }

            // Apple ranked these songs, so they belong in the results with
            // Apple's own metadata even when Apple's search API never returned
            // them — and they go *first*, because `CatalogMerge` keeps the first
            // best-metadata row per recording, so the ranked release rather than
            // some other pressing becomes the row.
            if !ranked.isEmpty {
                // Plain before mixed/remix cuts: the merge keeps the FIRST row per
                // recording, and Apple's ranked page can name the "(Mixed)" one,
                // which then hid the original (owner: "Pink + White (Mixed)").
                merged[.itunes] = Self.demoteVariants(ranked + (merged[.itunes] ?? []))
            }

            guard !merged.isEmpty else {
                // Nothing at all: keep whatever was on screen, flag it.
                self.isShowingCached = !self.sections.isEmpty
                self.isSearching = false
                return
            }

            // A missing ranking (offline, unconfigured, markup moved) must not
            // downgrade the cached one. Peek, don't touch: this is a fallback
            // read, not a use of the query.
            let order = ranking.isEmpty ? (self.cache.peek(query)?.ranking ?? ranking) : ranking

            let rankedList = await AppleSearchRanking.shared.list(for: query)
            lap("rankedList")
            amrTimingLog("search merged \(merged.values.reduce(0) { $0 + $1.count }) rows for \(query)")
            // Cancelled during the ranked-list fetch: the newer query owns the
            // screen — never publish over it.
            guard !Task.isCancelled else { return }

            // PAINT NOW: the song half is complete and it is what fills the
            // screen. The album half (the slowest pass in the chain) is NOT
            // awaited before this — it arrives through `albumTask` above and
            // republishes when it lands, so every album row still shows
            // without making the user wait for the slowest provider. This is
            // the "search takes forever to load" fix.
            self.publish(merged, ranking: order, rankedList: rankedList,
                         albums: self.albums, isShowingCached: fresh.isEmpty,
                         stillSearching: true)

            // Album pass finished: merge and repaint.
            let albums = await withTaskCancellationHandler {
                await albumLookup.value
            } onCancel: { albumLookup.cancel() }
            guard !Task.isCancelled else { return }
            self.publish(merged, ranking: order, rankedList: rankedList,
                         albums: albums, isShowingCached: fresh.isEmpty,
                         stillSearching: false)
            self.albums = albums
            self.isSearching = false

            // Last, because nothing on screen depends on it: the strip simply
            // fills in when Apple answers. A posed set (the snapshot rig) is
            // never overwritten, or a capture would show live terms where the
            // trace's own were asked for.
            let terms = await appleSuggestions
            // Superseded: the newer query's own terms land later; stale ones
            // must not overwrite the strip in between.
            guard !Task.isCancelled else { return }
            if !self.suggestionsArePosed { self.suggestions = terms }
        }
    }

    /// Store + rebuild + push to the UI in one step. Called twice per search:
    /// once as soon as the songs are ready, once when the albums land.
    @MainActor
    private func publish(_ merged: [SearchProviderID: [MediaItem]],
                         ranking: AppleSearchRanking.Order,
                         rankedList: [AppleSearchRanking.CatalogItem],
                         albums: [OnlineAlbum],
                         isShowingCached: Bool,
                         stillSearching: Bool) {
        self.store(merged, ranking: ranking, albums: albums,
                   ranked: rankedList, for: lastQuery)
        let built = Self.buildSections(from: merged, query: lastQuery, ranking: ranking)
        self.sections = built.sections
        self.alternateSources = built.alternates
        self.rows = Self.buildRows(ranked: visible(rankedList),
                                   songs: built.songs, albums: albums)
        self.isShowingCached = isShowingCached
        // Rows are on screen but the album pass is still running: keep the
        // "Searching online…" line so the UI is honest, while the list itself
        // is already usable. Cleared when the second publish lands.
        self.isSearching = stillSearching
    }

    /// An album row's destination when the row came from Apple's *ranked* list
    /// rather than the album search. The ranked payload carries the store id,
    /// title, artist and artwork but not a track count or year, so the detail
    /// screen fills those in when it loads.
    func album(for item: AppleSearchRanking.CatalogItem) -> OnlineAlbum {
        OnlineAlbum(provider: .itunes,
                    albumID: item.id,
                    title: item.title,
                    artistName: CatalogMerge.leadingArtist(item.subtitle),
                    artworkURL: item.artworkURL,
                    trackCount: nil,
                    year: nil,
                    isExplicit: item.isExplicit)
    }

    #if DEBUG
    /// Snapshot hook: ranked kinds to leave out of the list. Apple's #1 for
    /// `music` is the playlist "Today's Hits", which puts every row one position
    /// below the trace — and the trace starts at the album. Dropping the kind
    /// lets a capture line up row-for-row with it. Debug only.
    private var hiddenSnapshotKinds: Set<String> = []

    func setHiddenKindsForSnapshot(_ kinds: Set<String>) { hiddenSnapshotKinds = kinds }
    #endif

    /// The ranked list as the list should draw it — unchanged in Release.
    private func visible(_ ranked: [AppleSearchRanking.CatalogItem]) -> [AppleSearchRanking.CatalogItem] {
        #if DEBUG
        if !hiddenSnapshotKinds.isEmpty {
            return ranked.filter { !hiddenSnapshotKinds.contains($0.kind) }
        }
        #endif
        return ranked
    }

    /// Other sources carrying the same recording as this row, best audio
    /// first — empty when only one source has it. Lets the UI offer
    /// "Play from …" without the row list showing duplicates.
    func alternates(for item: MediaItem) -> [MediaItem] {
        alternateSources[item.id] ?? []
    }

    /// Every source for this recording in **playback order** — the row itself
    /// plus its alternates, best audio first. This is what the resolver walks,
    /// so the audio comes from the best source available even though the row
    /// on screen is whichever source describes the song best.
    func playbackCandidates(for item: MediaItem) -> [MediaItem] {
        let alternates = alternateSources[item.id] ?? []
        guard !alternates.isEmpty else { return [item] }
        return CatalogMerge.audioOrder([item] + alternates)
    }

    /// The track list behind an album row, fetched only when the album is
    /// actually opened.
    func tracks(for album: OnlineAlbum) async throws -> [MediaItem] {
        guard let provider = providers.first(where: { $0.id == album.provider }) else {
            throw SearchError.unavailable(album.provider.displayName)
        }
        return try await provider.albumTracks(album)
    }

    struct ArtistContent: Codable, Sendable {
        static let freshSeconds: TimeInterval = 30 * 60

        var songs: [MediaItem] = []
        var albums: [OnlineAlbum] = []
        var videos: [OnlineVideo] = []
        var page: AppleArtistPage?
        var fetched: Date

        var bannerURL: URL? { page?.bannerURL }
        var hasData: Bool { !songs.isEmpty || !albums.isEmpty || !videos.isEmpty || page != nil }
        var isFresh: Bool { page != nil && Date().timeIntervalSince(fetched) < Self.freshSeconds }
    }

    private final class ArtistLoad {
        var partial: ArtistContent
        var listeners: [UUID: @MainActor (ArtistContent) -> Void] = [:]
        var task: Task<ArtistContent, Error>?
        init(partial: ArtistContent) { self.partial = partial }
    }

    private var artistCache = LRUCache<String, ArtistContent>(limit: 30)
    private var artistLoads: [String: ArtistLoad] = [:]

    private static func artistKey(_ artist: OnlineArtist) -> String {
        "\(artist.provider.rawValue)|\(artist.artistID)"
    }

    private func storedArtistContent(_ key: String) -> ArtistContent? {
        if let hit = artistCache.value(for: key) { return hit }
        guard let saved = ArtistPageStore.read(key: key) else { return nil }
        artistCache.set(saved, for: key)
        return saved
    }

    func cachedArtistContent(for artist: OnlineArtist) -> ArtistContent? {
        let key = Self.artistKey(artist)
        if let partial = artistLoads[key]?.partial, partial.hasData { return partial }
        return storedArtistContent(key)
    }

    @discardableResult
    func artistContent(for artist: OnlineArtist,
                       progress: (@MainActor (ArtistContent) -> Void)? = nil) async throws -> ArtistContent {
        let key = Self.artistKey(artist)
        if artistLoads[key] == nil, let hit = storedArtistContent(key), hit.isFresh { return hit }
        let load: ArtistLoad
        if let running = artistLoads[key] {
            load = running
        } else {
            load = ArtistLoad(partial: storedArtistContent(key) ?? ArtistContent(fetched: .distantPast))
            artistLoads[key] = load
            load.task = Task { try await fetchArtistContent(for: artist, key: key, load: load) }
        }
        let token = UUID()
        if let progress {
            load.listeners[token] = progress
            if load.partial.hasData { progress(load.partial) }
        }
        defer { load.listeners[token] = nil }
        guard let task = load.task else { throw SearchError.unavailable(artist.provider.displayName) }
        return try await task.value
    }

    private func publishArtist(_ load: ArtistLoad, _ content: ArtistContent) {
        load.partial = content
        for listener in load.listeners.values { listener(content) }
    }

    private func fetchArtistContent(for artist: OnlineArtist, key: String, load: ArtistLoad) async throws -> ArtistContent {
        defer { artistLoads[key] = nil }
        guard let provider = providers.first(where: { $0.id == artist.provider }) else {
            throw SearchError.unavailable(artist.provider.displayName)
        }
        let t0 = CFAbsoluteTimeGetCurrent()
        let since: @Sendable () -> Int = { Int((CFAbsoluteTimeGetCurrent() - t0) * 1000) }
        async let page = { () async -> AppleArtistPage in
            defer { NSLog("[AMR-PERF] artist call apple page done at %dms", since()) }
            return await AppleArtistPageFetch.fetch(artistID: artist.artistID, artistName: artist.name)
        }()
        async let songs = { () async throws -> [MediaItem] in
            defer { NSLog("[AMR-PERF] artist call songs done at %dms", since()) }
            return try await provider.artistSongs(artist.artistID)
        }()
        async let albums = { () async throws -> [OnlineAlbum] in
            defer { NSLog("[AMR-PERF] artist call albums done at %dms", since()) }
            return try await provider.artistAlbums(artist.artistID)
        }()
        async let videos = { () async throws -> [OnlineVideo] in
            defer { NSLog("[AMR-PERF] artist call videos done at %dms", since()) }
            return try await provider.artistVideos(artist.artistID)
        }()
        let (s, a, v) = try await (songs, albums, videos)
        var content = load.partial
        content.songs = reorder(songs: s, to: content.page?.topSongOrder ?? [])
        content.albums = a
        content.videos = v
        publishArtist(load, content)
        NSLog("[AMR-PERF] artist call first paint published at %dms", since())

        let applePage = await page
        let landed = applePage.bannerURL != nil || !applePage.shelves.isEmpty || applePage.bio != nil
        if landed || content.page == nil { content.page = applePage }
        content.songs = reorder(songs: s, to: content.page?.topSongOrder ?? [])
        content.fetched = Date()
        artistCache.set(content, for: key)
        publishArtist(load, content)
        if landed { ArtistPageStore.write(content, key: key) }
        return content
    }

    /// iTunes lookup returns session order, not chart order. The page's Top
    /// Songs shelf is Apple's ranking — re-sort matched titles into it.
    /// Unmatched songs keep lookup order at the tail.
    func reorder(songs: [MediaItem], to order: [String]) -> [MediaItem] {
        guard !order.isEmpty else { return songs }
        func key(_ s: String) -> String {
            s.lowercased().filter { $0.isLetter || $0.isNumber }
        }
        var byKey: [String: [MediaItem]] = [:]
        for song in songs { byKey[key(song.title), default: []].append(song) }
        var out: [MediaItem] = []
        for title in order {
            if var bucket = byKey.removeValue(forKey: key(title)), !bucket.isEmpty {
                out.append(bucket.removeFirst())
                if !bucket.isEmpty { byKey[key(title)] = bucket }
            }
        }
        out += songs.filter { s in !out.contains(where: { $0.id == s.id }) }
        return out
    }

    func clear() {
        searchTask?.cancel()
        albumTask?.cancel()
        albumTask = nil
        sections = []
        alternateSources = [:]
        albums = []
        isSearching = false
        isShowingCached = false
    }

    // MARK: - Fan-out

    private struct Outcome: Sendable {
        let id: SearchProviderID
        let hits: [MediaItem]?
        let error: String?
    }

    /// Query every non-benched provider concurrently, each behind a hard
    /// timeout. Results are left in the provider's own order and de-duped; see
    /// `SearchRelevance` for why we no longer re-sort them here.
    private func fanOut(query: String, limit: Int, onEach: (Outcome) -> Void = { _ in }) async -> [Outcome] {
        let active = providers.filter { !(health[$0.id]?.isBenched ?? false) }

        return await withTaskGroup(of: Outcome.self) { group in
            for provider in active {
                group.addTask {
                    do {
                        let hits = try await Self.withTimeout(seconds: 10) {
                            try await provider.search(query, limit: limit)
                        }
                        return Outcome(
                            id: provider.id,
                            // Left in the provider's own order. Apple's API and
                            // Deezer's both rank by a real relevance model;
                            // ours is a string comparison. Ordering them here
                            // was us overruling a search engine with a
                            // `.contains` check — and getting it wrong on
                            // punctuation, where "1-2-3-4-5-6" should still
                            // match the query "1 2 3 4 5 6".
                            hits: SearchRelevance.deduped(hits),
                            error: nil
                        )
                    } catch {
                        return Outcome(id: provider.id, hits: nil, error: Self.describe(error))
                    }
                }
            }

            // The full-length module runs alongside the native providers and
            // reports as `.youtube`, so its rows merge into the one catalog
            // instead of forming a second list of the same songs. It gets a
            // longer budget than a plain HTTP call: it is a JS search plus a
            // network round trip inside the module.
            group.addTask {
                do {
                    let hits = try await Self.withTimeout(seconds: 15) {
                        try await Self.moduleHits(query: query, limit: limit)
                    }
                    return Outcome(
                        id: .youtube,
                        hits: SearchRelevance.deduped(hits),
                        error: nil
                    )
                } catch {
                    return Outcome(id: .youtube, hits: nil, error: Self.describe(error))
                }
            }

            let started = CFAbsoluteTimeGetCurrent()
            var collected: [Outcome] = []
            for await outcome in group {
                amrTimingLog("search provider \(outcome.id) \(Int((CFAbsoluteTimeGetCurrent() - started) * 1000))ms \(outcome.hits.map { "\($0.count) hits" } ?? outcome.error ?? "failed")")
                onEach(outcome)
                collected.append(outcome)
            }
            return collected
        }
    }

    /// Full-length search through the bundled source module. Exposed as the
    /// `.youtube` provider so it is merged, cached and health-tracked exactly
    /// like a native provider.
    private static func moduleHits(query: String, limit: Int) async throws -> [MediaItem] {
        let registry = ModuleRegistry.shared
        registry.warmUp()
        guard let module = registry.playbackSource else {
            throw SearchError.unavailable("No full-length source")
        }
        do {
            let result = try await ModuleEngine.shared.searchTracks(moduleID: module.moduleID,
                                                                    query: query,
                                                                    limit: limit)
            return result.tracks.map { registry.mediaItem(from: $0, moduleID: module.moduleID) }
        } catch {
            throw SearchError.unavailable(module.name)
        }
    }

    /// Race the work against a sleep so a hung socket cannot stall Search.
    /// `nonisolated`: it is called from the off-actor provider tasks.
    nonisolated private static func withTimeout<T: Sendable>(
        seconds: TimeInterval,
        _ work: @escaping @Sendable () async throws -> T
    ) async throws -> T {
        try await withThrowingTaskGroup(of: T.self) { group in
            group.addTask { try await work() }
            group.addTask {
                try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
                throw SearchError.timedOut
            }
            guard let first = try await group.next() else { throw SearchError.timedOut }
            group.cancelAll()
            return first
        }
    }

    /// Album search across the providers that have albums. Failures are
    /// silent: an album shelf is a bonus, and one provider having a bad day
    /// must not affect the track results at all.
    private func albumFanOut(query: String, limit: Int) async -> [OnlineAlbum] {
        let active = providers.filter { !(health[$0.id]?.isBenched ?? false) }
        guard !active.isEmpty else { return [] }

        return await withTaskGroup(of: [OnlineAlbum].self) { group in
            for provider in active {
                group.addTask {
                    (try? await Self.withTimeout(seconds: 8) {
                        try await provider.searchAlbums(query, limit: limit)
                    }) ?? []
                }
            }
            var collected: [OnlineAlbum] = []
            for await hits in group { collected.append(contentsOf: hits) }
            return Self.mergeAlbums(collected, query: query)
        }
    }

    /// Rank albums against the query, then keep one row per release. Better
    /// metadata wins ties, so Apple's real track count and release year are
    /// what the row shows when both providers have the album.
    private static func mergeAlbums(_ albums: [OnlineAlbum], query: String) -> [OnlineAlbum] {
        let needle = query.lowercased()
        let ranked = albums.enumerated().sorted { lhs, rhs in
            let left = albumScore(lhs.element, needle: needle)
            let right = albumScore(rhs.element, needle: needle)
            if left != right { return left > right }
            if lhs.element.metadataPriority != rhs.element.metadataPriority {
                return lhs.element.metadataPriority < rhs.element.metadataPriority
            }
            return lhs.offset < rhs.offset
        }.map(\.element)

        var seen = Set<String>()
        var output: [OnlineAlbum] = []
        for album in ranked {
            let key = CatalogMerge.matchKey(title: album.title, artist: album.artistName)
            if seen.insert(key).inserted { output.append(album) }
        }
        return output
    }

    private static func albumScore(_ album: OnlineAlbum, needle: String) -> Int {
        let title = album.title.lowercased()
        let artist = album.artistName.lowercased()
        var score = 0
        if title == needle { score += 100 } else if title.hasPrefix(needle) { score += 40 }
        else if title.contains(needle) { score += 20 }
        if artist == needle { score += 60 } else if artist.contains(needle) { score += 15 }
        return score
    }

    // MARK: - Health

    private static func buildSections(
        from results: [SearchProviderID: [MediaItem]],
        query: String,
        ranking: AppleSearchRanking.Order = AppleSearchRanking.Order()
    ) -> (sections: [Section], alternates: [String: [MediaItem]], songs: [MediaItem]) {
        let order: [SearchProviderID] = [.itunes, .deezer, .youtube]
        let combined = order.flatMap { results[$0] ?? [] }
        guard !combined.isEmpty else { return ([], [:], []) }

        let merged = CatalogMerge.merge(combined, query: query)
        let contributing = order.filter { !(results[$0]?.isEmpty ?? true) }
        let songs = demoteVariants(rank(merged.rows, query: query, ranking: ranking))

        let section = Section(
            id: "catalog",
            name: "Results",
            providers: contributing,
            hits: songs
        )
        return ([section], merged.alternates, songs)
    }

    /// A "(Mixed)" / remix / sped-up / live cut goes below its plain twin when the
    /// plain one is in the results too: the top row is what a tap plays, and it
    /// was a DJ-mix version for several hits (owner: "it's playing remixes").
    static func demoteVariants(_ songs: [MediaItem]) -> [MediaItem] {
        let plain = Set(songs.filter { !isVariant($0) }.map(variantKey))
        let demote = { (s: MediaItem) in isVariant(s) && plain.contains(variantKey(s)) }
        return songs.filter { !demote($0) } + songs.filter(demote)
    }

    /// Title without bracketed parts or a " - …" suffix, plus the artist.
    static func variantKey(_ song: MediaItem) -> String {
        var t = song.title.lowercased()
        t = t.replacingOccurrences(of: #"\s*[\(\[][^\)\]]*[\)\]]"#, with: "", options: .regularExpression)
        if let dash = t.range(of: " - ") { t = String(t[..<dash.lowerBound]) }
        return t.trimmingCharacters(in: .whitespaces) + "|" + song.artistName.lowercased()
    }

    static func isVariant(_ song: MediaItem) -> Bool {
        song.title.range(of: #"(?i)[\(\[\-][^\)\]]*\b(mixed|remix|sped up|slowed|live|instrumental|acapella|a cappella|edit)\b"#,
                         options: .regularExpression) != nil
    }

    /// Assemble the one list.
    ///
    /// Apple's ranked page is the spine, because it is the only source that
    /// puts songs, albums, playlists, artists and videos in a single order —
    /// and that order is what the app's screen *is*. Our own rows are matched
    /// onto it by store id first (exact) and identity key second, so a ranked
    /// slot is filled by something we can actually act on whenever we have it.
    ///
    /// A ranked song we cannot play is dropped rather than shown: Apple may
    /// rank a pressing we have no row for, and a dead song row in the middle of
    /// a list of playable ones is worse than a gap.
    ///
    /// Whatever the spine did not cover follows in provider order, because a
    /// playable row of ours should never be hidden merely because Apple's page
    /// stops at 21 items.
    static func buildRows(ranked: [AppleSearchRanking.CatalogItem],
                          songs: [MediaItem],
                          albums: [OnlineAlbum]) -> [SearchRow] {
        var songsByStore: [String: MediaItem] = [:]
        var songsByKey: [String: MediaItem] = [:]
        for song in songs {
            if let store = song.appleStoreID { songsByStore[store] = song }
            songsByKey[CatalogMerge.matchKey(song)] = song
        }
        var albumsByID: [String: OnlineAlbum] = [:]
        var albumsByKey: [String: OnlineAlbum] = [:]
        for album in albums {
            albumsByID[album.albumID] = album
            albumsByKey[CatalogMerge.matchKey(title: album.title, artist: album.artistName)] = album
        }

        var rows: [SearchRow] = []
        var usedSongs = Set<String>()
        var usedAlbums = Set<String>()

        for item in ranked {
            switch item.kind {
            case "song":
                guard var song = songsByStore[item.id] ?? songsByKey[item.key] else { continue }
                // Apple's slot names a mixed/remix cut while the plain song is in
                // our rows: the slot gets the plain one (owner: remixes played).
                if isVariant(song), let twin = songs.first(where: {
                    !isVariant($0) && variantKey($0) == variantKey(song) && !usedSongs.contains($0.id)
                }) { song = twin }
                guard usedSongs.insert(song.id).inserted else { continue }
                rows.append(.song(song))
            case "album":
                guard let album = albumsByID[item.id] ?? albumsByKey[item.key],
                      usedAlbums.insert(album.id).inserted else { continue }
                // The E badge is a property of the *release*, and one recording
                // has several. For "music" the album search returns MUSIC at
                // 727466171 with no advisory while Apple's ranked page lists the
                // same album at 1804427542 with `showExplicitBadge: true`. The
                // screen is drawn in the ranked page's order, so its verdict wins
                // here instead of being dropped when the two are merged — which is
                // exactly why the badge never appeared on this row.
                var resolved = album
                if item.isExplicit { resolved.isExplicit = true }
                rows.append(.album(resolved))
            default:
                rows.append(.ranked(item))
            }
        }

        for song in songs where !usedSongs.contains(song.id) { rows.append(.song(song)) }
        for album in albums where !usedAlbums.contains(album.id) { rows.append(.album(album)) }
        return rows
    }

    /// Reorder the merged rows by the ordering authority's verdict.
    ///
    /// Every row survives — this only decides the order they appear in, because
    /// the rows are exactly the recordings our own providers can play. A track
    /// only the authority knows about is a track this app cannot play, so it is
    /// never added.
    ///
    /// Rows the authority didn't return keep their own relevance order and
    /// follow the matched ones: it is better at ordering songs it knows than at
    /// judging ones it has never heard of, and a local or obscure recording
    /// should not be demoted for being unknown to it.
    static func rank(_ rows: [MediaItem],
                     query: String,
                     ranking: AppleSearchRanking.Order) -> [MediaItem] {
        guard !ranking.isEmpty, rows.count > 1 else { return rows }

        let ordered = rows.enumerated().sorted { lhs, rhs in
            let left = ranking.position(appleID: lhs.element.appleStoreID,
                                        key: CatalogMerge.matchKey(lhs.element))
            let right = ranking.position(appleID: rhs.element.appleStoreID,
                                         key: CatalogMerge.matchKey(rhs.element))
            switch (left, right) {
            case let (l?, r?):
                if l != r { return l < r }
            case (_?, nil):
                return true
            case (nil, _?):
                return false
            case (nil, nil):
                break
            }
            // Both unmatched (or the same ranking position): keep the order
            // `SearchRelevance` already established.
            let leftScore = SearchRelevance.score(lhs.element, query: query)
            let rightScore = SearchRelevance.score(rhs.element, query: query)
            if leftScore != rightScore { return leftScore > rightScore }
            return lhs.offset < rhs.offset
        }.map(\.element)

        return ordered
    }

    private func record(success id: SearchProviderID) {
        var entry = health[id] ?? .healthy
        entry.lastSuccess = Date()
        entry.consecutiveFailures = 0
        entry.lastError = nil
        entry.benchedUntil = nil
        health[id] = entry
    }

    private func record(failure id: SearchProviderID, error: String) {
        var entry = health[id] ?? .healthy
        entry.lastFailure = Date()
        entry.consecutiveFailures += 1
        entry.lastError = error
        if entry.consecutiveFailures >= 3 {
            entry.benchedUntil = Date().addingTimeInterval(60)
        }
        health[id] = entry
        os_log(.info, "[Search] %{public}@ failed (%{public}@), failures=%d",
               id.rawValue, error, entry.consecutiveFailures)
    }

    nonisolated private static func describe(_ error: Error) -> String {
        if error is CancellationError { return "cancelled" }
        if let searchError = error as? SearchError {
            return searchError.errorDescription ?? "error"
        }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain { return "network" }
        return "error"
    }

    // MARK: - Cache

    private func store(_ results: [SearchProviderID: [MediaItem]],
                       ranking: AppleSearchRanking.Order,
                       albums: [OnlineAlbum],
                       ranked: [AppleSearchRanking.CatalogItem],
                       for query: String) {
        cache.set(Cached(results: results, ranking: ranking, albums: albums, ranked: ranked), for: query)
    }
}

enum ArtistPageStore {
    private static let queue = DispatchQueue(label: "amr.artist-pages", qos: .utility)
    private static let directory: URL = {
        let dir = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("ArtistPages", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }()

    private static func fileURL(_ key: String) -> URL {
        let name = String(key.map { $0.isLetter || $0.isNumber ? $0 : "_" })
        return directory.appendingPathComponent(name + ".json")
    }

    static func read(key: String) -> SearchService.ArtistContent? {
        let url = fileURL(key)
        return queue.sync {
            guard let data = try? Data(contentsOf: url) else { return nil }
            return try? JSONDecoder().decode(SearchService.ArtistContent.self, from: data)
        }
    }

    static func write(_ content: SearchService.ArtistContent, key: String) {
        let url = fileURL(key)
        queue.async {
            guard let data = try? JSONEncoder().encode(content) else { return }
            try? data.write(to: url, options: .atomic)
        }
    }
}
