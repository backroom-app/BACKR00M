import Combine
import Foundation
import os

@MainActor
final class SearchService: ObservableObject {
    static let shared = SearchService()


    struct Section: Identifiable, Sendable {
        let id: String
        let name: String
        let providers: [SearchProviderID]
        let hits: [MediaItem]
    }

    @Published private(set) var sections: [Section] = []
    @Published private(set) var isSearching = false
    @Published private(set) var isShowingCached = false
    private var providerStatus: [SearchProviderID: ProviderHealth] = [:]
    private var bench = ProviderHealth.bench()

    @Published private(set) var alternateSources: [String: [MediaItem]] = [:]

    @Published private(set) var albums: [OnlineAlbum] = []
    @Published private(set) var songAlbums: [String: OnlineAlbum] = [:]

    @Published private(set) var rows: [SearchRow] = [] {
        didSet {
            guard rows != oldValue else { return }
            let covers = rows.compactMap(\.artworkURL)
            Task { await Covers.prefetch(covers, pixels: Covers.pixels(points: 56), inOrder: true) }
        }
    }

    @Published private(set) var suggestions: [String] = []
    @Published private(set) var settledQuery: String?

    private var suggestionsArePosed = false

    #if DEBUG
    func setRowsForSnapshot(_ posed: [SearchRow]) {
        rows = posed
        songAlbums = Self.songAlbums(in: posed, albums: albums)
    }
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


    private let providers: [any SearchProvider] = [
        ITunesProvider(),
    ]

    struct SearchSnapshot: Codable, Sendable {
        var results: [SearchProviderID: [MediaItem]]
        var ranking = AppleSearchRanking.Order()
        var albums: [OnlineAlbum]?
        var ranked: [AppleSearchRanking.CatalogItem] = []
        var finished = false
        var module: String?

        func filling(from saved: SearchSnapshot?) -> SearchSnapshot {
            guard let saved else { return self }
            var out = self
            for (id, hits) in saved.results where out.results[id] == nil { out.results[id] = hits }
            if out.ranking.isEmpty { out.ranking = saved.ranking }
            if out.albums == nil { out.albums = saved.albums }
            if out.ranked.isEmpty { out.ranked = saved.ranked }
            return out
        }
    }

    static func showsSavedNote(roundFinished: Bool, liveIsEmpty: Bool, usedSaved: Bool) -> Bool {
        roundFinished && liveIsEmpty && usedSaved
    }

    private let searches = Store<String, SearchSnapshot>(StorePolicy(
        name: "SearchResults",
        version: 1,
        memoryLimit: 20,
        isFresh: { snapshot, age in SearchRepeat.reuses(finished: snapshot.finished, age: age) },
        persistence: .memory
    ))
    private var searchTask: Task<Void, Never>?

    private init() {}

    private static func appleRanked(_ query: String) async -> (AppleSearchRanking.Snapshot, [MediaItem]) {
        let t0 = CFAbsoluteTimeGetCurrent()
        let snapshot = await AppleSearchRanking.shared.snapshot(for: query)
        amrTimingLog("search apple order alone \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
        return (snapshot, await AppleStoreLookup.shared.rows(for: snapshot.order.appleIDs))
    }

    private var repeatGuard = SearchRepeat()

    func search(_ rawQuery: String, limit: Int = 25) {
        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard repeatGuard.begin(query) else { return }
        searchTask?.cancel()
        settledQuery = nil

        guard query.count >= SearchQuery.minimumLength else {
            sections = []
            alternateSources = [:]
            albums = []
            songAlbums = [:]
            rows = []
            if !suggestionsArePosed { suggestions = [] }
            isSearching = false
            isShowingCached = false
            return
        }
        self.albums = []
        songAlbums = [:]
        let cached = searches.cached(query)
        let saved = cached.value
        if let saved { paint(saved, query: query) }
        isShowingCached = false
        if case .fresh(let kept) = cached, kept.module == ModuleRegistry.shared.playbackSource?.moduleID {
            isSearching = false
            settledQuery = query
            repeatGuard.finish(query, answered: true)
            searchTask = Task { [weak self] in await self?.showSuggestions(for: query) }
            return
        }
        isSearching = true

        searchTask = Task { [weak self] in
            guard let self else { return }
            try? await Task.sleep(nanoseconds: 200_000_000)
            guard !Task.isCancelled else { return }
            self.settledQuery = query

            let appleTask = Task { await Self.appleRanked(query) }
            defer { appleTask.cancel() }
            async let spotifyOrder = SpotifyClient.shared.ranking(for: query, limit: limit)
            async let strip: Void = self.showSuggestions(for: query)
            async let albumHits = self.albumFanOut(query: query, limit: limit)

            let t0 = CFAbsoluteTimeGetCurrent()
            func lap(_ step: String) { amrTimingLog("search \(step) at \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms") }
            var painted = false
            let outcomes = await self.fanOut(query: query, limit: limit) { outcome in
                guard !painted, !Task.isCancelled, let hits = outcome.hits, !hits.isEmpty else { return }
                painted = true
                self.paint(SearchSnapshot(results: [outcome.id: hits]).filling(from: saved), query: query)
                lap("first paint \(outcome.id)")
            }
            lap("providers")
            guard !Task.isCancelled else { return }

            let landed = await Work.value(of: appleTask, within: .milliseconds(250)) != nil
            if !landed, !Task.isCancelled {
                var quick: [SearchProviderID: [MediaItem]] = [:]
                for outcome in outcomes { if let hits = outcome.hits, !hits.isEmpty { quick[outcome.id] = hits } }
                if !quick.isEmpty {
                    self.paint(SearchSnapshot(results: quick).filling(from: saved), query: query)
                    lap("early paint")
                }
            }
            let (appleSnapshot, rankedAll) = await withTaskCancellationHandler {
                await appleTask.value
            } onCancel: { appleTask.cancel() }
            lap("appleOrder")
            guard !Task.isCancelled else { return }

            let ranking = appleSnapshot.order

            let answered = outcomes.contains { $0.hits != nil }
            var fresh: [SearchProviderID: [MediaItem]] = [:]
            for outcome in outcomes {
                if let hits = outcome.hits {
                    self.record(success: outcome.id)
                    if !hits.isEmpty { fresh[outcome.id] = hits }
                } else {
                    self.record(failure: outcome.id, error: outcome.error ?? "error")
                }
            }

            var full = SearchSnapshot(results: fresh, ranking: ranking, ranked: appleSnapshot.items).filling(from: saved)
            let usedSaved = full.results.keys.contains { fresh[$0] == nil }
            let complete = !usedSaved && !appleSnapshot.isEmpty && outcomes.allSatisfy { $0.hits != nil }
            let searched = full.results[.itunes] ?? []
            func ordered(_ order: AppleSearchRanking.Order) -> [MediaItem]? {
                rankedAll.isEmpty ? nil : Self.demoteVariants(Self.appleFirst(rankedAll, searched),
                                                              query: query, spotifyOrdered: order.spotifyWins)
            }
            if let rows = ordered(full.ranking) { full.results[.itunes] = rows }

            guard !full.results.isEmpty else {
                self.sections = []
                self.alternateSources = [:]
                self.rows = []
                self.isShowingCached = false
                self.isSearching = false
                self.repeatGuard.finish(query, answered: answered)
                await strip
                return
            }

            amrTimingLog("search merged \(full.results.values.reduce(0) { $0 + $1.count }) rows for \(query)")
            self.publish(full, query: query, roundFinished: false, liveIsEmpty: fresh.isEmpty, usedSaved: usedSaved)

            let albums = await albumHits
            guard !Task.isCancelled else { return }
            full.albums = albums ?? full.albums
            full.ranked = await Self.leading(full, shelf: appleSnapshot.shelf, query: query)
            guard !Task.isCancelled else { return }
            self.publish(full, query: query, roundFinished: true, liveIsEmpty: fresh.isEmpty, usedSaved: usedSaved)

            let spotify = await spotifyOrder
            lap("spotify")
            if !Task.isCancelled {
                full.finished = SearchRepeat.finished(complete: complete, albums: albums != nil,
                                                      spotifyWanted: SpotifySettings.shared.isConfigured,
                                                      spotifyAnswered: !spotify.isEmpty)
                full.module = ModuleRegistry.shared.playbackSource?.moduleID
                if !spotify.isEmpty {
                    full.ranking = appleSnapshot.order.preferring(spotify)
                    if let rows = ordered(full.ranking) { full.results[.itunes] = rows }
                    self.publish(full, query: query, roundFinished: true, liveIsEmpty: fresh.isEmpty, usedSaved: usedSaved)
                } else {
                    self.searches.put(full, for: query)
                }
                self.repeatGuard.finish(query, answered: answered)
            }

            await strip
        }
    }

    private static func leading(_ snapshot: SearchSnapshot,
                                shelf: [AppleSearchRanking.CatalogItem],
                                query: String) async -> [AppleSearchRanking.CatalogItem] {
        let ranked = snapshot.ranked
        let songs = snapshot.results.values.flatMap { $0 }
        let albums = snapshot.albums ?? []
        var artist: AppleSearchRanking.CatalogItem?
        if !ranked.contains(where: { $0.kind == "artist" }),
           let name = SearchLead.artistName(songArtists: songs.map(\.artistName), query: query),
           let id = await ArtistPageLink.id(name), !id.isEmpty {
            artist = AppleSearchRanking.CatalogItem(kind: "artist", id: id, title: name, subtitle: "Artist",
                                                    artworkURL: nil, url: nil,
                                                    key: CatalogMerge.matchKey(title: name, artist: "Artist"),
                                                    isExplicit: false)
        }
        var candidates = shelf + albums.map(rankedItem)
        let titles = ranked.filter { $0.kind == "album" }.map(\.title) + candidates.map(\.title)
        if SearchLead.needsAlbum(titles: titles, query: query),
           let name = SearchLead.albumArtist(songs: songs.map { ($0.artistName, $0.albumTitle ?? "") }, query: query),
           let id = await ArtistPageLink.id(name), !id.isEmpty,
           let found = try? await Work.deadline(.seconds(8), { try await ITunesProvider().artistAlbums(id) }) {
            candidates += found.map(rankedItem)
        }
        return SearchLead.lead(ranked, artist: artist, albums: candidates, query: query,
                               kind: \.kind, title: \.title, id: \.id)
    }

    private static func rankedItem(_ album: OnlineAlbum) -> AppleSearchRanking.CatalogItem {
        AppleSearchRanking.CatalogItem(kind: "album", id: album.albumID, title: album.title,
                                       subtitle: "Album · \(album.artistName)", artworkURL: album.artworkURL,
                                       url: nil, key: CatalogMerge.matchKey(album), isExplicit: album.isExplicit)
    }

    private func showSuggestions(for query: String) async {
        let terms = await AppleSearchSuggestions.shared.suggestions(for: query)
        guard !Task.isCancelled, !suggestionsArePosed else { return }
        suggestions = terms
    }

    private func publish(_ snapshot: SearchSnapshot, query: String,
                         roundFinished: Bool, liveIsEmpty: Bool, usedSaved: Bool) {
        searches.put(snapshot, for: query)
        paint(snapshot, query: query)
        isShowingCached = Self.showsSavedNote(roundFinished: roundFinished, liveIsEmpty: liveIsEmpty, usedSaved: usedSaved)
        isSearching = !roundFinished
    }

    private func paint(_ snapshot: SearchSnapshot, query: String) {
        let built = Self.buildSections(from: snapshot.results, query: query, ranking: snapshot.ranking)
        let albums = snapshot.albums ?? []
        sections = built.sections
        alternateSources = built.alternates
        rows = Self.buildRows(ranked: visible(snapshot.ranked), songs: built.songs, albums: albums, query: query)
        songAlbums = Self.songAlbums(in: rows, albums: albums)
        self.albums = albums
    }

    func album(for item: AppleSearchRanking.CatalogItem) -> OnlineAlbum {
        Self.rankedAlbum(item)
    }

    static func rankedAlbum(_ item: AppleSearchRanking.CatalogItem) -> OnlineAlbum {
        OnlineAlbum(provider: .itunes,
                    albumID: item.id,
                    title: item.title,
                    artistName: AppleSearchRanking.artist(from: item.subtitle),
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
        let alternates = self.alternates(for: item)
        guard !alternates.isEmpty else { return [item] }
        return CatalogMerge.audioOrder([item] + alternates)
    }

    private let albumTrackLists = Store<String, AlbumTrackList>(StorePolicy(
        name: "AlbumTracks",
        version: 1,
        memoryLimit: 50,
        isFresh: { list, age in !list.tracks.isEmpty && age < 24 * 60 * 60 },
        shouldSave: { !$0.tracks.isEmpty }
    ))

    func tracks(for album: OnlineAlbum) async throws -> [MediaItem] {
        try await trackList(for: album).tracks
    }

    private let shownAlbumTracks = Store<String, [MediaItem]>(StorePolicy(
        name: "ShownAlbumTracks",
        version: 1,
        memoryLimit: 500,
        isFresh: { tracks, age in !tracks.isEmpty && age < 24 * 60 * 60 },
        persistence: .memory
    ))

    func shownTracks(for album: OnlineAlbum) -> [MediaItem]? {
        shownAlbumTracks.peek(album.id).value
    }

    func loadShownTracks(for album: OnlineAlbum, order: ([MediaItem]) -> [MediaItem]) async -> Bool {
        if case .fresh = shownAlbumTracks.peek(album.id) { return false }
        guard let tracks = try? await tracks(for: album) else { return false }
        shownAlbumTracks.put(order(tracks), for: album.id)
        return true
    }

    func trackList(for album: OnlineAlbum) async throws -> AlbumTrackList {
        guard let provider = providers.first(where: { $0.id == album.provider }) else {
            throw SearchError.unavailable(album.provider.displayName)
        }
        return try await albumTrackLists.value("\(album.provider.rawValue)|\(album.albumID)") { _ in
            try await provider.albumTracks(album)
        }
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
        var pageDone = false
        let savedPage = content.page

        func publishPart(_ part: String) {
            amrTimingLog("artist part \(part) \(since())ms")
            content.songs = Self.reorder(songs: songList, to: content.page?.topSongOrder ?? [])
            load.publish(content)
            if !firstPaint {
                firstPaint = true
                amrTimingLog("artist first paint \(since())ms")
            }
        }

        let artistID = artist.artistID
        let artistName = artist.name
        let (early, earlyPage) = AsyncStream<AppleArtistPage>.makeStream()
        await withTaskGroup(of: ArtistPart.self) { group in
            group.addTask {
                let fetched = await AppleArtistPageFetch.fetch(artistID: artistID, artistName: artistName) { earlyPage.yield($0) }
                earlyPage.finish()
                return .page(fetched.page, scraped: fetched.scraped)
            }
            group.addTask {
                for await page in early { return .parsedPage(page) }
                return .noParsedPage
            }
            group.addTask { .songs(await Self.settle { try await provider.artistSongs(artistID) }) }
            group.addTask { .albums(await Self.settle { OnlineAlbum.editions(try await provider.artistAlbums(artistID)) }) }
            group.addTask { .videos(await Self.settle { try await provider.artistVideos(artistID) }) }
            for await part in group {
                switch part {
                case .songs(.success(let value)):
                    songList = value
                    landedParts += 1
                    publishPart("songs")
                case .albums(.success(let value)):
                    content.albums = value
                    landedParts += 1
                    publishPart("albums")
                case .videos(.success(let value)):
                    content.videos = value
                    landedParts += 1
                    publishPart("videos")
                case .songs(.failure(let error)), .albums(.failure(let error)), .videos(.failure(let error)):
                    failed = true
                    firstError = firstError ?? error
                case .parsedPage(let applePage):
                    guard !pageDone else { break }
                    content.page = AppleArtistPage.kept(old: savedPage, new: applePage, scraped: true)
                    publishPart("page early")
                case .noParsedPage:
                    break
                case .page(let applePage, let scraped):
                    pageDone = true
                    content.page = AppleArtistPage.kept(old: savedPage, new: applePage, scraped: scraped)
                    if !scraped { failed = true }
                    publishPart("page")
                }
            }
        }
        if AppleArtistPage.isTotalFailure(landedParts: landedParts, page: content.page), let firstError { throw firstError }
        content.songs = Self.reorder(songs: songList, to: content.page?.topSongOrder ?? [])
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
        case page(AppleArtistPage, scraped: Bool)
        case parsedPage(AppleArtistPage)
        case noParsedPage
    }

    static func reorder(songs: [MediaItem], to order: [String]) -> [MediaItem] {
        guard !order.isEmpty else { return songs }
        let key = CatalogMerge.normalizedTitle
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

    private struct Outcome: Sendable {
        let id: SearchProviderID
        let hits: [MediaItem]?
        let error: String?
    }

    private func fanOut(query: String, limit: Int, onEach: (Outcome) -> Void = { _ in }) async -> [Outcome] {
        return await withTaskGroup(of: Outcome.self) { group in
            for provider in activeProviders {
                group.addTask {
                    await Self.outcome(provider.id, within: .seconds(10)) { try await provider.search(query, limit: limit) }
                }
            }
            if !isBenched(.youtube) {
                group.addTask {
                    await Self.outcome(.youtube, within: .seconds(15)) { try await Self.moduleHits(query: query, limit: limit) }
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
            throw SearchError.unavailable("A full-length source")
        }
        do {
            return try await registry.search(query: query, module: module, limit: limit)
        } catch let error where error.isCancellation {
            throw error
        } catch {
            throw SearchError.unavailable(module.name)
        }
    }

    private func isBenched(_ id: SearchProviderID) -> Bool {
        !bench.mayTry(id.rawValue, now: Date())
    }

    private var activeProviders: [any SearchProvider] {
        providers.filter { !isBenched($0.id) }
    }

    nonisolated private static func outcome(_ id: SearchProviderID, within limit: Duration,
                                            _ work: @escaping @Sendable () async throws -> [MediaItem]) async -> Outcome {
        do {
            let hits = try await Work.deadline(limit, work)
            return Outcome(id: id, hits: hits, error: nil)
        } catch {
            return Outcome(id: id, hits: nil, error: describe(error))
        }
    }

    private func albumFanOut(query: String, limit: Int) async -> [OnlineAlbum]? {
        let active = activeProviders
        guard !active.isEmpty else { return nil }

        return await withTaskGroup(of: [OnlineAlbum]?.self) { group in
            for provider in active {
                group.addTask {
                    try? await Work.deadline(.seconds(8)) {
                        try await provider.searchAlbums(query, limit: limit)
                    }
                }
            }
            var collected: [OnlineAlbum]?
            for await hits in group {
                guard let hits else { continue }
                collected = (collected ?? []) + hits
            }
            return collected.map { Self.mergeAlbums($0, query: query) }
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

        return OnlineAlbum.editions(ranked)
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
        let order = SearchProviderID.allCases
        let combined = order.flatMap { results[$0] ?? [] }
        guard !combined.isEmpty else { return ([], [:], []) }

        let merged = CatalogMerge.merge(combined)
        let contributing = order.filter { !(results[$0]?.isEmpty ?? true) }
        let songs = demoteVariants(rank(merged.rows, query: query, ranking: ranking), query: query,
                                   spotifyOrdered: ranking.spotifyWins)

        let section = Section(
            id: "catalog",
            name: "Results",
            providers: contributing,
            hits: songs
        )
        return ([section], merged.alternates, songs)
    }

    nonisolated static func appleFirst(_ ranked: [MediaItem], _ searched: [MediaItem]) -> [MediaItem] {
        let ids = Set(ranked.map(\.id))
        return ranked + searched.filter { !ids.contains($0.id) }
    }

    nonisolated static func demoteVariants(_ songs: [MediaItem], query: String = "", spotifyOrdered: Bool = false) -> [MediaItem] {
        guard !spotifyOrdered else { return songs }
        let variant = songs.map(isVariant)
        guard variant.contains(true) else { return songs }
        let asked = versionWords(in: query)
        let first: [Bool]
        if !asked.isEmpty {
            first = songs.indices.map { variant[$0] && !versionWords(in: songs[$0].title).isDisjoint(with: asked) }
        } else {
            let keys = songs.map(variantKey)
            let plain = Set(songs.indices.filter { !variant[$0] }.map { keys[$0] })
            first = songs.indices.map { !(variant[$0] && plain.contains(keys[$0])) }
        }
        return songs.indices.filter { first[$0] }.map { songs[$0] } + songs.indices.filter { !first[$0] }.map { songs[$0] }
    }

    nonisolated static func variantKey(_ song: MediaItem) -> String {
        var t = song.title.lowercased()
        t = t.replacingOccurrences(of: #"\s*[\(\[][^\)\]]*[\)\]]"#, with: "", options: .regularExpression)
        if let dash = t.range(of: " - ") { t = String(t[..<dash.lowerBound]) }
        return t.trimmingCharacters(in: .whitespaces) + "|" + song.artistName.lowercased()
    }

    private nonisolated static let variantWords = CatalogMerge.otherVersionWords.union(["edit"]).sorted()
    private nonisolated static let variantPattern = #"(?i)[\(\[\-][^\)\]]*\b("# + variantWords.joined(separator: "|") + #")\b"#

    nonisolated static func isVariant(_ song: MediaItem) -> Bool {
        song.title.range(of: variantPattern, options: .regularExpression) != nil
    }

    nonisolated static func versionWords(in text: String) -> Set<String> {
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
            albumsByKey[CatalogMerge.matchKey(album)] = album
        }

        var rows: [SearchRow] = []
        var usedSongs = Set<String>()
        var usedAlbums = Set<String>()
        var keepsVariants: Bool?
        var plainTwins: [String: [MediaItem]]?
        func twin(of song: MediaItem) -> MediaItem? {
            let keeps = keepsVariants ?? !versionWords(in: query).isEmpty
            keepsVariants = keeps
            guard !keeps else { return nil }
            let twins = plainTwins ?? Dictionary(grouping: songs.filter { !isVariant($0) }, by: variantKey)
            plainTwins = twins
            return twins[variantKey(song)]?.first { !usedSongs.contains($0.id) }
        }

        for item in ranked {
            switch item.kind {
            case "song":
                guard var song = songsByStore[item.id] ?? songsByKey[item.key] else { continue }
                if isVariant(song), let twin = twin(of: song) { song = twin }
                guard usedSongs.insert(song.id).inserted else { continue }
                rows.append(.song(song))
            case "album":
                let byKey = albumsByKey[item.key]
                let album: OnlineAlbum
                if let byID = albumsByID[item.id] {
                    album = byID
                } else if let byKey, byKey.isExplicit || !item.isExplicit {
                    album = byKey
                } else {
                    album = rankedAlbum(item)
                    if let byKey { usedAlbums.insert(byKey.id) }
                }
                guard usedAlbums.insert(album.id).inserted else { continue }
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

        let positions = ranking.positions
        let place = rows.map { positions.position(appleID: $0.appleStoreID, key: CatalogMerge.matchKey($0)) }
        let score = rows.map { SearchRelevance.score($0, query: query) }
        return rows.indices.sorted { lhs, rhs in
            switch (place[lhs], place[rhs]) {
            case let (l?, r?):
                if l != r { return l < r }
            case (_?, nil):
                return true
            case (nil, _?):
                return false
            case (nil, nil):
                break
            }
            if score[lhs] != score[rhs] { return score[lhs] > score[rhs] }
            return lhs < rhs
        }.map { rows[$0] }
    }

    static func songAlbums(in rows: [SearchRow], albums: [OnlineAlbum]) -> [String: OnlineAlbum] {
        guard !albums.isEmpty else { return [:] }
        var byKey: [String: OnlineAlbum] = [:]
        for album in albums {
            let key = CatalogMerge.matchKey(album)
            if byKey[key] == nil { byKey[key] = album }
        }
        var found: [String: OnlineAlbum] = [:]
        for row in rows {
            guard case .song(let song) = row, let title = song.albumTitle, !title.isEmpty,
                  let album = byKey[CatalogMerge.matchKey(title: title, artist: song.artistName)] else { continue }
            found[song.id] = album
        }
        return found
    }

    private func record(success id: SearchProviderID) {
        var entry = providerStatus[id] ?? .healthy
        entry.lastSuccess = Date()
        entry.lastError = nil
        providerStatus[id] = entry
        bench.found(id.rawValue)
    }

    private func record(failure id: SearchProviderID, error: String) {
        let now = Date()
        var entry = providerStatus[id] ?? .healthy
        entry.lastFailure = now
        entry.lastError = error
        providerStatus[id] = entry
        bench.missed(id.rawValue, now: now)
        os_log(.info, "[Search] %{public}@ failed (%{public}@), failures=%d",
               id.rawValue, error, bench.count(id.rawValue))
    }

    nonisolated private static func describe(_ error: Error) -> String {
        if error.isCancellation { return "cancelled" }
        if error is Work.DeadlinePassed { return SearchError.timedOut.logDetail }
        if let searchError = error as? SearchError { return searchError.logDetail }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain { return "network" }
        return "error"
    }
}

@MainActor
enum ArtistPageLink {
    private static let ids = Store<String, String>(StorePolicy(
        name: "ArtistPageIDs",
        version: 1,
        memoryLimit: 200,
        isFresh: { id, age in ArtistPhotoRules.idIsFresh(id, age: age) }
    ))

    private static func key(_ name: String) -> String {
        CatalogMerge.folded(name).trimmingCharacters(in: .whitespaces)
    }

    private static func artist(id: String, name: String) -> OnlineArtist {
        OnlineArtist(provider: .itunes, artistID: id, name: name, artworkURL: nil, subtitle: "Artist")
    }

    static func cached(_ name: String) -> OnlineArtist? {
        ids.cached(key(name)).value.flatMap { $0.isEmpty ? nil : artist(id: $0, name: name) }
    }

    static func knownMissing(_ name: String) -> Bool {
        if case .fresh(let id) = ids.peek(key(name)) { return id.isEmpty }
        return false
    }

    static func id(_ name: String) async -> String? {
        let wanted = key(name)
        guard let id = try? await ids.value(wanted, load: { _ in try await ITunesProvider.artistID(named: name) }) else { return nil }
        if id.isEmpty, case .stale = ids.peek(wanted) { return nil }
        return id
    }

    static func find(_ name: String) async -> OnlineArtist? {
        guard let id = await id(name), !id.isEmpty else { return nil }
        return artist(id: id, name: name)
    }

    static func warm(_ name: String) async {
        guard let artist = await find(name) else { return }
        _ = try? await SearchService.shared.artistContent(for: artist)
    }
}
