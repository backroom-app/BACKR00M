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
    private var health: [SearchProviderID: ProviderHealth] = [:]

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


    private let providers: [any SearchProvider] = [
        ITunesProvider(),
    ]

    struct SearchSnapshot: Codable, Sendable {
        var results: [SearchProviderID: [MediaItem]]
        var ranking = AppleSearchRanking.Order()
        var albums: [OnlineAlbum]?
        var ranked: [AppleSearchRanking.CatalogItem] = []

        func filling(from saved: SearchSnapshot?) -> SearchSnapshot {
            guard let saved else { return self }
            var out = self
            for (id, hits) in saved.results where out.results[id] == nil { out.results[id] = hits }
            if out.ranking.isEmpty { out.ranking = saved.ranking }
            return out
        }
    }

    static func showsSavedNote(roundFinished: Bool, liveIsEmpty: Bool, usedSaved: Bool) -> Bool {
        roundFinished ? liveIsEmpty : usedSaved
    }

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

    private init() {}

    private static func appleRanked(_ query: String) async -> (AppleSearchRanking.Snapshot, [MediaItem]) {
        let t0 = CFAbsoluteTimeGetCurrent()
        let snapshot = await AppleSearchRanking.shared.snapshot(for: query)
        amrTimingLog("search apple order alone \(Int((CFAbsoluteTimeGetCurrent() - t0) * 1000))ms")
        return (snapshot, await AppleStoreLookup.shared.rows(for: snapshot.order.appleIDs))
    }

    func search(_ rawQuery: String, limit: Int = 25) {
        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        searchTask?.cancel()

        guard query.count >= SearchQuery.minimumLength else {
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
                let built = Self.buildSections(from: [outcome.id: hits], query: query,
                                               ranking: self.searches.cached(query).value?.ranking ?? AppleSearchRanking.Order())
                self.sections = built.sections
                self.alternateSources = built.alternates
                self.rows = Self.buildRows(ranked: [], songs: built.songs, albums: self.albums, query: query)
                lap("first paint \(outcome.id)")
            }
            lap("providers")
            guard !Task.isCancelled else { return }

            let landed = await Work.value(of: appleTask, within: .milliseconds(250)) != nil
            if !landed, !Task.isCancelled {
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
            let (appleSnapshot, rankedAll) = await withTaskCancellationHandler {
                await appleTask.value
            } onCancel: { appleTask.cancel() }
            lap("appleOrder")
            guard !Task.isCancelled else { return }
            lap("rankedRows")

            let spotify = await spotifyOrder
            lap("spotify")
            let ranking = appleSnapshot.order.preferring(spotify)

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

            if !rankedAll.isEmpty {
                merged[.itunes] = Self.demoteVariants(Self.appleFirst(rankedAll, merged[.itunes] ?? []), query: query,
                                                      spotifyOrdered: ranking.spotifyWins)
            }

            guard !merged.isEmpty else {
                self.sections = []
                self.alternateSources = [:]
                self.rows = []
                self.isShowingCached = false
                self.isSearching = false
                await strip
                return
            }

            let order = ranking.isEmpty ? (self.searches.cached(query).value?.ranking ?? ranking) : ranking

            let rankedList = appleSnapshot.items
            amrTimingLog("search merged \(merged.values.reduce(0) { $0 + $1.count }) rows for \(query)")
            guard !Task.isCancelled else { return }

            self.publish(merged, ranking: order, rankedList: rankedList,
                         albums: self.albums, isShowingCached: fresh.isEmpty,
                         stillSearching: true)

            let albums = await albumHits
            guard !Task.isCancelled else { return }
            self.publish(merged, ranking: order, rankedList: rankedList,
                         albums: albums, isShowingCached: fresh.isEmpty,
                         stillSearching: false)
            self.albums = albums
            self.isSearching = false

            await strip
        }
    }

    private func showSuggestions(for query: String) async {
        let terms = await AppleSearchSuggestions.shared.suggestions(for: query)
        guard !Task.isCancelled, !suggestionsArePosed else { return }
        suggestions = terms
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
        await withTaskGroup(of: ArtistPart.self) { group in
            group.addTask {
                let fetched = await AppleArtistPageFetch.fetch(artistID: artistID, artistName: artistName)
                return .page(fetched.page, scraped: fetched.scraped)
            }
            group.addTask { .songs(await Self.settle { try await provider.artistSongs(artistID) }) }
            group.addTask { .albums(await Self.settle { try await provider.artistAlbums(artistID) }) }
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
                case .page(let applePage, let scraped):
                    content.page = AppleArtistPageFetch.kept(old: content.page, new: applePage, scraped: scraped)
                    if !scraped { failed = true }
                    publishPart("page")
                }
            }
        }
        if landedParts == 0, let firstError { throw firstError }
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

            if !(health[.youtube]?.isBenched ?? false) {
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

    static func mergeAlbums(_ albums: [OnlineAlbum], query: String) -> [OnlineAlbum] {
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

        var seenNames = Set<String>()
        var keyOwners: [String: SearchProviderID] = [:]
        var output: [OnlineAlbum] = []
        for album in ranked {
            let name = "\(album.provider.rawValue)|\(album.title.lowercased())|\(album.artistName.lowercased())"
            let key = CatalogMerge.matchKey(album)
            guard seenNames.insert(name).inserted, keyOwners[key, default: album.provider] == album.provider else { continue }
            keyOwners[key] = album.provider
            output.append(album)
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

    static func appleFirst(_ ranked: [MediaItem], _ searched: [MediaItem]) -> [MediaItem] {
        let ids = Set(ranked.map(\.id))
        return ranked + searched.filter { !ids.contains($0.id) }
    }

    static func demoteVariants(_ songs: [MediaItem], query: String = "", spotifyOrdered: Bool = false) -> [MediaItem] {
        guard !spotifyOrdered else { return songs }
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

    private static let variantWords = CatalogMerge.otherVersionWords.union(["edit"]).sorted()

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
            albumsByKey[CatalogMerge.matchKey(album)] = album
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
        entry.recordFailure(error, at: Date())
        health[id] = entry
        os_log(.info, "[Search] %{public}@ failed (%{public}@), failures=%d",
               id.rawValue, error, entry.consecutiveFailures)
    }

    nonisolated private static func describe(_ error: Error) -> String {
        if error.isCancellation { return "cancelled" }
        if error is Work.DeadlinePassed { return SearchError.timedOut.logDetail }
        if let searchError = error as? SearchError { return searchError.logDetail }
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
