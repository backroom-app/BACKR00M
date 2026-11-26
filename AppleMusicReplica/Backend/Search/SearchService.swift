import Combine
import Foundation
import os

@MainActor
final class SearchService: ObservableObject {
    static let shared = SearchService()

    private var lastQuery = ""

    struct Section: Identifiable, Sendable {
        let id: String
        let name: String
        let providers: [SearchProviderID]
        let hits: [MediaItem]
    }

    @Published private(set) var sections: [Section] = []
    @Published private(set) var isSearching = false
    @Published private(set) var isShowingCached = false
    @Published private(set) var health: [SearchProviderID: ProviderHealth] = [:]

    @Published private(set) var alternateSources: [String: [MediaItem]] = [:]

    @Published private(set) var albums: [OnlineAlbum] = []

    @Published private(set) var rows: [SearchRow] = [] {
        didSet {
            guard rows != oldValue else { return }
            ArtworkCache.shared.loadInOrder(rows.compactMap(\.artworkURL),
                                            pixels: ArtworkCache.pixels(for: 56))
        }
    }

    @Published private(set) var suggestions: [String] = []

    private var suggestionsArePosed = false

    #if DEBUG
    func setRowsForSnapshot(_ posed: [SearchRow]) { rows = posed }
    #endif

    #if DEBUG
    func setSuggestionsForSnapshot(_ terms: [String]) {
        suggestions = terms
        suggestionsArePosed = true
    }
    #endif

    enum SearchRow: Identifiable, Equatable {
        case song(MediaItem)
        case album(OnlineAlbum)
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

    static let allProviders: [SearchProviderID] = [.itunes, .youtube]

    private let providers: [any SearchProvider] = [
        ITunesProvider(),
    ]

    private struct Cached: Codable {
        var results: [SearchProviderID: [MediaItem]]
        var ranking: AppleSearchRanking.Order
        var albums: [OnlineAlbum] = []
        var ranked: [AppleSearchRanking.CatalogItem] = []
    }
    private let searches = Store<String, Cached>(StorePolicy(
        name: "SearchResults",
        version: 1,
        memoryLimit: 20,
        isFresh: { _, _ in true },
        shouldSave: { _ in false }
    ))
    private var searchTask: Task<Void, Never>?
    private var albumTask: Task<[OnlineAlbum], Never>?

    private init() {}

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
        self.albums = []

        if let cached = searches.cached(query).value {
            let built = Self.buildSections(from: cached.results,
                                           query: query,
                                           ranking: cached.ranking)
            sections = built.sections
            alternateSources = built.alternates
            rows = Self.buildRows(ranked: visible(cached.ranked),
                                  songs: built.songs,
                                  albums: cached.albums,
                                  query: query)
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

            let appleBox = AppleRankedBox()
            let appleTask = Task { () -> (AppleSearchRanking.Order, [MediaItem]) in
                let result = await Self.appleRanked(query)
                appleBox.done = true
                return result
            }
            async let spotifyOrder = SpotifyClient.shared.ranking(for: query, limit: limit)
            async let appleSuggestions = AppleSearchSuggestions.shared.suggestions(for: query)

            let t0 = CFAbsoluteTimeGetCurrent()
            func lap(_ step: String) { amrTimingLog("search \(step) at \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms") }
            var painted = false
            let outcomes = await self.fanOut(query: query, limit: limit) { outcome in
                guard !painted, !Task.isCancelled, let hits = outcome.hits, !hits.isEmpty else { return }
                painted = true
                let built = Self.buildSections(from: [outcome.id: hits], query: query,
                                               ranking: self.searches.cached(query).value?.ranking ?? AppleSearchRanking.Order())
                self.sections = built.sections
                self.alternateSources = built.alternates
                self.rows = Self.buildRows(ranked: [], songs: built.songs, albums: self.albums, query: query)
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
                    let built = Self.buildSections(from: quick, query: query,
                                                   ranking: self.searches.cached(query).value?.ranking ?? AppleSearchRanking.Order())
                    self.sections = built.sections
                    self.alternateSources = built.alternates
                    self.rows = Self.buildRows(ranked: [], songs: built.songs, albums: self.albums, query: query)
                    lap("early paint")
                }
            }
            let (apple, rankedAll) = await withTaskCancellationHandler {
                await appleTask.value
            } onCancel: { appleTask.cancel() }
            lap("appleOrder")
            let known = Set((outcomes.first { $0.id == .itunes }?.hits ?? []).compactMap(\.appleStoreID))
            guard !Task.isCancelled else { return }
            let albumLookup = Task { await self.albumFanOut(query: query, limit: limit) }
            self.albumTask = albumLookup
            let ranked = rankedAll.filter { !known.contains($0.appleStoreID ?? "") }
            lap("rankedRows")

            let spotify = await spotifyOrder
            lap("spotify")
            var ranking = apple
            if !spotify.isEmpty {
                ranking = AppleSearchRanking.Order(appleIDs: apple.appleIDs, keys: spotify)
            }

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

            var merged = fresh
            if let cached = self.searches.cached(query).value {
                for (id, hits) in cached.results where merged[id] == nil { merged[id] = hits }
            }

            if !ranked.isEmpty {
                merged[.itunes] = Self.demoteVariants(ranked + (merged[.itunes] ?? []), query: query)
            }

            guard !merged.isEmpty else {
                self.sections = []
                self.alternateSources = [:]
                self.rows = []
                self.isShowingCached = false
                self.isSearching = false
                return
            }

            let order = ranking.isEmpty ? (self.searches.cached(query).value?.ranking ?? ranking) : ranking

            let rankedList = await AppleSearchRanking.shared.list(for: query)
            lap("rankedList")
            amrTimingLog("search merged \(merged.values.reduce(0) { $0 + $1.count }) rows for \(query)")
            guard !Task.isCancelled else { return }

            self.publish(merged, ranking: order, rankedList: rankedList,
                         albums: self.albums, isShowingCached: fresh.isEmpty,
                         stillSearching: true)

            let albums = await withTaskCancellationHandler {
                await albumLookup.value
            } onCancel: { albumLookup.cancel() }
            guard !Task.isCancelled else { return }
            self.publish(merged, ranking: order, rankedList: rankedList,
                         albums: albums, isShowingCached: fresh.isEmpty,
                         stillSearching: false)
            self.albums = albums
            self.isSearching = false

            let terms = await appleSuggestions
            guard !Task.isCancelled else { return }
            if !self.suggestionsArePosed { self.suggestions = terms }
        }
    }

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
                                   songs: built.songs, albums: albums, query: lastQuery)
        self.isShowingCached = isShowingCached
        self.isSearching = stillSearching
    }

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
    private var hiddenSnapshotKinds: Set<String> = []

    func setHiddenKindsForSnapshot(_ kinds: Set<String>) { hiddenSnapshotKinds = kinds }
    #endif

    private func visible(_ ranked: [AppleSearchRanking.CatalogItem]) -> [AppleSearchRanking.CatalogItem] {
        #if DEBUG
        if !hiddenSnapshotKinds.isEmpty {
            return ranked.filter { !hiddenSnapshotKinds.contains($0.kind) }
        }
        #endif
        return ranked
    }

    func alternates(for item: MediaItem) -> [MediaItem] {
        alternateSources[item.id] ?? []
    }

    func playbackCandidates(for item: MediaItem) -> [MediaItem] {
        let alternates = alternateSources[item.id] ?? []
        guard !alternates.isEmpty else { return [item] }
        return CatalogMerge.audioOrder([item] + alternates)
    }

    func tracks(for album: OnlineAlbum) async throws -> [MediaItem] {
        guard let provider = providers.first(where: { $0.id == album.provider }) else {
            throw SearchError.unavailable(album.provider.displayName)
        }
        return try await provider.albumTracks(album)
    }

    struct ArtistContent: Codable, Sendable {
        var songs: [MediaItem] = []
        var albums: [OnlineAlbum] = []
        var videos: [OnlineVideo] = []
        var page: AppleArtistPage?
        var partial: Bool?

        var bannerURL: URL? { page?.bannerURL }
        var hasData: Bool { !songs.isEmpty || !albums.isEmpty || !videos.isEmpty || page != nil }
    }

    private let artistPages = Store<String, ArtistContent>(StorePolicy(
        name: "ArtistPages",
        version: 1,
        memoryLimit: 30,
        isFresh: { content, age in content.page != nil && content.partial != true && age < 30 * 60 },
        shouldSave: { content in content.hasData }
    ))

    private static func artistKey(_ artist: OnlineArtist) -> String {
        "\(artist.provider.rawValue)|\(artist.artistID)"
    }

    func cachedArtistContent(for artist: OnlineArtist) -> StoreLookup<ArtistContent> {
        artistPages.cached(Self.artistKey(artist))
    }

    @discardableResult
    func artistContent(for artist: OnlineArtist,
                       progress: (@MainActor (ArtistContent) -> Void)? = nil) async throws -> ArtistContent {
        try await artistPages.value(Self.artistKey(artist), onUpdate: progress) { load in
            try await self.fetchArtistContent(for: artist, load: load)
        }
    }

    private func fetchArtistContent(for artist: OnlineArtist, load: StoreLoad<ArtistContent>) async throws -> ArtistContent {
        guard let provider = providers.first(where: { $0.id == artist.provider }) else {
            throw SearchError.unavailable(artist.provider.displayName)
        }
        let t0 = CFAbsoluteTimeGetCurrent()
        let since: @Sendable () -> Int = { Int((CFAbsoluteTimeGetCurrent() - t0) * 1000) }
        var content = load.current ?? ArtistContent()
        var songList = content.songs
        var failed = false
        var firstError: Error?
        var landedParts = 0
        var firstPaint = false

        func publish(_ part: String) {
            #if DEBUG
            TouchLog.log("artist part \(part) \(since())ms")
            #endif
            content.songs = reorder(songs: songList, to: content.page?.topSongOrder ?? [])
            load.publish(content)
            if !firstPaint {
                firstPaint = true
                NSLog("[AMR-PERF] artist call first paint published at %dms", since())
                #if DEBUG
                TouchLog.log("artist first paint \(since())ms")
                #endif
            }
        }

        let artistID = artist.artistID
        let artistName = artist.name
        await withTaskGroup(of: ArtistPart.self) { group in
            group.addTask { .page(await AppleArtistPageFetch.fetch(artistID: artistID, artistName: artistName)) }
            group.addTask { .songs(await Self.settle { try await provider.artistSongs(artistID) }) }
            group.addTask { .albums(await Self.settle { try await provider.artistAlbums(artistID) }) }
            group.addTask { .videos(await Self.settle { try await provider.artistVideos(artistID) }) }
            for await part in group {
                switch part {
                case .songs(.success(let value)):
                    songList = value
                    landedParts += 1
                    publish("songs")
                case .albums(.success(let value)):
                    content.albums = value
                    landedParts += 1
                    publish("albums")
                case .videos(.success(let value)):
                    content.videos = value
                    landedParts += 1
                    publish("videos")
                case .songs(.failure(let error)), .albums(.failure(let error)), .videos(.failure(let error)):
                    failed = true
                    firstError = firstError ?? error
                case .page(let applePage):
                    let landed = applePage.bannerURL != nil || !applePage.shelves.isEmpty || applePage.bio != nil
                    if landed || content.page == nil { content.page = applePage }
                    publish("page")
                }
            }
        }
        if landedParts == 0, let firstError { throw firstError }
        content.songs = reorder(songs: songList, to: content.page?.topSongOrder ?? [])
        content.partial = failed ? true : nil
        return content
    }

    private static func settle<T: Sendable>(_ work: @Sendable () async throws -> T) async -> Result<T, Error> {
        do { return .success(try await work()) } catch { return .failure(error) }
    }

    private enum ArtistPart: Sendable {
        case songs(Result<[MediaItem], Error>)
        case albums(Result<[OnlineAlbum], Error>)
        case videos(Result<[OnlineVideo], Error>)
        case page(AppleArtistPage)
    }

    func prefetchArtist(_ artist: OnlineArtist) {
        guard !artistPages.isLoading(Self.artistKey(artist)) else { return }
        if case .fresh = cachedArtistContent(for: artist) { return }
        Task { _ = try? await artistContent(for: artist) }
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

    private struct Outcome: Sendable {
        let id: SearchProviderID
        let hits: [MediaItem]?
        let error: String?
    }

    private func fanOut(query: String, limit: Int, onEach: (Outcome) -> Void = { _ in }) async -> [Outcome] {
        let active = providers.filter { !(health[$0.id]?.isBenched ?? false) }

        return await withTaskGroup(of: Outcome.self) { group in
            for provider in active {
                group.addTask {
                    do {
                        let hits = try await Work.deadline(.seconds(10)) {
                            try await provider.search(query, limit: limit)
                        }
                        return Outcome(
                            id: provider.id,
                            hits: SearchRelevance.deduped(hits),
                            error: nil
                        )
                    } catch {
                        return Outcome(id: provider.id, hits: nil, error: Self.describe(error))
                    }
                }
            }

            group.addTask {
                do {
                    let hits = try await Work.deadline(.seconds(15)) {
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

    private static func moduleHits(query: String, limit: Int) async throws -> [MediaItem] {
        let registry = ModuleRegistry.shared
        registry.warmUp()
        guard let module = registry.playbackSource else {
            throw SearchError.unavailable("No full-length source")
        }
        do {
            let tracks = try await ModuleEngine.shared.searchTracks(moduleID: module.moduleID,
                                                                    query: query,
                                                                    limit: limit)
            return tracks.map { registry.mediaItem(from: $0, moduleID: module.moduleID) }
        } catch {
            throw SearchError.unavailable(module.name)
        }
    }

    private func albumFanOut(query: String, limit: Int) async -> [OnlineAlbum] {
        let active = providers.filter { !(health[$0.id]?.isBenched ?? false) }
        guard !active.isEmpty else { return [] }

        return await withTaskGroup(of: [OnlineAlbum].self) { group in
            for provider in active {
                group.addTask {
                    (try? await Work.deadline(.seconds(8)) {
                        try await provider.searchAlbums(query, limit: limit)
                    }) ?? []
                }
            }
            var collected: [OnlineAlbum] = []
            for await hits in group { collected.append(contentsOf: hits) }
            return Self.mergeAlbums(collected, query: query)
        }
    }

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
        let songs = demoteVariants(rank(merged.rows, query: query, ranking: ranking), query: query)

        let section = Section(
            id: "catalog",
            name: "Results",
            providers: contributing,
            hits: songs
        )
        return ([section], merged.alternates, songs)
    }

    static func demoteVariants(_ songs: [MediaItem], query: String = "") -> [MediaItem] {
        let asked = versionWords(in: query)
        if !asked.isEmpty {
            let wanted = { (s: MediaItem) in isVariant(s) && !versionWords(in: s.title).isDisjoint(with: asked) }
            return songs.filter(wanted) + songs.filter { !wanted($0) }
        }
        let plain = Set(songs.filter { !isVariant($0) }.map(variantKey))
        let demote = { (s: MediaItem) in isVariant(s) && plain.contains(variantKey(s)) }
        return songs.filter { !demote($0) } + songs.filter(demote)
    }

    static func variantKey(_ song: MediaItem) -> String {
        var t = song.title.lowercased()
        t = t.replacingOccurrences(of: #"\s*[\(\[][^\)\]]*[\)\]]"#, with: "", options: .regularExpression)
        if let dash = t.range(of: " - ") { t = String(t[..<dash.lowerBound]) }
        return t.trimmingCharacters(in: .whitespaces) + "|" + song.artistName.lowercased()
    }

    private static let variantWords = ["mixed", "remix", "sped up", "slowed", "live", "instrumental",
                                       "acapella", "a cappella", "edit", "acoustic"]

    static func isVariant(_ song: MediaItem) -> Bool {
        song.title.range(of: #"(?i)[\(\[\-][^\)\]]*\b("# + variantWords.joined(separator: "|") + #")\b"#,
                         options: .regularExpression) != nil
    }

    static func versionWords(in text: String) -> Set<String> {
        Set(variantWords.filter {
            text.range(of: #"(?i)\b"# + $0 + #"\b"#, options: .regularExpression) != nil
        })
    }

    static func buildRows(ranked: [AppleSearchRanking.CatalogItem],
                          songs: [MediaItem],
                          albums: [OnlineAlbum],
                          query: String = "") -> [SearchRow] {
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
                if isVariant(song), versionWords(in: query).isEmpty, let twin = songs.first(where: {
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
        if error is Work.DeadlinePassed { return SearchError.timedOut.errorDescription ?? "error" }
        if let searchError = error as? SearchError {
            return searchError.errorDescription ?? "error"
        }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain { return "network" }
        return "error"
    }

    private func store(_ results: [SearchProviderID: [MediaItem]],
                       ranking: AppleSearchRanking.Order,
                       albums: [OnlineAlbum],
                       ranked: [AppleSearchRanking.CatalogItem],
                       for query: String) {
        searches.put(Cached(results: results, ranking: ranking, albums: albums, ranked: ranked), for: query)
    }
}
