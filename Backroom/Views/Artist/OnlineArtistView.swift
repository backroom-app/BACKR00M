import SwiftUI

/// Artist screen, opened from artist rows in Search. Built to the artist
/// trace (square 390 banner, name inside it, red circular play FAB, Latest
/// Release block, Top Songs, Essential Albums, Albums, Music Videos rails)
/// in this exact section order:
///
/// Top Songs → Essential Albums → Albums → Music Videos → Artist Playlists →
/// Singles & EPs → Appears On → More to Hear → footer.
///
/// Sections with no data source stay out via gates (Artist Playlists, Appears
/// On, More to Hear, footer/About) rather than rendering dead UI. Essential
/// Albums is editorial on the store page — approximated here as the two oldest
/// full-lengths, clearly marked. EPs whose iTunes type is Album stay in
/// Albums; only explicit Singles split out.
struct OnlineArtistView: View {
    let artist: OnlineArtist

    @State var songs: [MediaItem] = []
    @State var albums: [OnlineAlbum] = []
    @State var albumIndex = ArtistAlbumIndex()
    @State private var warmedPage = false
    @State var videos: [OnlineVideo] = []
    @State var bannerURL: URL?
    @State var page: AppleArtistPage?
    @State var showFullBio = false
    @State var photoCredit: String?
    @State var wikiBio: String?

    var shownBio: String? {
        DescriptionText.about(apple: page?.bio, wikipedia: wikiBio)
    }

    var shownBioText: AttributedString {
        let text = shownBio ?? ""
        return (try? AttributedString(markdown: text, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)))
            ?? AttributedString(text)
    }

    @State var similarExpanded = false
    @State var pendingDelete: LocalAlbum?
    @State var isLoading = true
    @State private var failure: String?
    @State var openAlbum: OnlineAlbum?
    /// The artist's own text logo, resolved from the page's `artistLogo`
    /// asset (big names only; nil = render the plain name — the same
    /// fallback the feature spec requires). Cached on disk per artist ID.
    /// Always drawn when present — the artist-logo toggle was removed at the
    /// owner's request, so nothing gates this any more.
    /// Artist-logo warming task. Held so it isn't cancelled the moment `load`
    /// returns — the page is long painted by the time it lands.
    @State private var logoFetcher: Task<Void, Never>?
    /// Artist's own text logo, resolved from the page's `artistLogo` asset
    /// and cached on disk per artist ID. Always drawn when present — the
    /// artist-logo toggle was removed at the owner's request, so nothing
    /// gates this any more; a miss keeps the plain name (the feature spec's
    /// fallback). Cached on disk per artist ID.
    @State private var logoFile: URL?
    @State var logoImage: CoverPicture?
    @ObservedObject private var shelves = ArtistSectionStore.shared
    @ObservedObject var customStore = ArtistCustomGroups.shared
    @State var library: LocalArtistSections?
    @State private var editingSections = false
    @State private var showsAll = false
    let state = LibraryState.shared

    init(artist: OnlineArtist) {
        self.artist = artist
        _library = State(initialValue: LocalArtistSectionsCache.peek(artist: artist.name, state: LibraryState.shared))
        if artist.isLibraryOnly { _isLoading = State(initialValue: false) }
        let saved = artist.isLibraryOnly ? nil : SearchService.shared.cachedArtistContent(for: artist).value
        #if DEBUG
        TouchLog.log("artist init cached=\(saved != nil)")
        #endif
        guard let content = saved else { return }
        _songs = State(initialValue: content.songs)
        _albums = State(initialValue: content.albums)
        _albumIndex = State(initialValue: ArtistAlbumIndex(content.albums))
        _videos = State(initialValue: content.videos)
        _bannerURL = State(initialValue: content.bannerURL)
        _page = State(initialValue: content.page)
        let logoURL = ArtistLogo.address(template: content.page?.artistLogoTemplate,
                                         sourceHeight: content.page?.artistLogoHeight)
        let shownLogo = logoURL.flatMap { Covers.image($0, pixels: ArtistLogo.pixels) }
        _logoFile = State(initialValue: shownLogo == nil ? nil : logoURL)
        _logoImage = State(initialValue: shownLogo)
        _isLoading = State(initialValue: false)
    }

    // MARK: - Section data (page-first, iTunes fallback)

    /// Cards scraped from the named page shelf, if the fetch landed.
    func pageCards(_ heading: String) -> [ApplePageCard] {
        page?.cards(for: heading) ?? []
    }

    /// Explicit Singles only; nil type lands in Albums.
    private func isSingle(_ album: OnlineAlbum) -> Bool {
        ArtistAlbumIndex.isSingle(album)
    }

    var fullLengths: [OnlineAlbum] { albums.filter { !isSingle($0) } }
    var singlesEPs: [OnlineAlbum] { albums.filter(isSingle) }

    /// Essential is the store page's own shelf now — never the old oldest-two
    /// heuristic, which put the wrong records on Uzi. Hidden when the page
    /// fetch misses rather than showing invented picks.
    var essentialCards: [ApplePageCard] { releasedCards(pageCards("Essential Albums")) }

    /// Albums rail: the page's Albums shelf when present (true release list
    /// incl. deluxe editions), else the iTunes lookup.
    var albumCards: [ApplePageCard] { releasedCards(pageCards("Albums")) }

    var singleCards: [ApplePageCard] { releasedCards(pageCards("Singles & EPs")) }

    /// A page card carrying an album store ID becomes a real album row, so
    /// the tap opens tracks through the existing lookup.
    func album(for card: ApplePageCard) -> OnlineAlbum? {
        guard card.url?.absoluteString.contains("/album/") == true,
              let id = card.storeID, id.allSatisfy({ $0.isNumber }) else { return nil }
        var shown = OnlineAlbum(provider: .itunes,
                            albumID: id,
                            title: card.title,
                            artistName: artist.name,
                            artworkURL: card.artworkURL,
                            trackCount: nil,
                            year: year(from: card.subtitle),
                            isExplicit: card.isExplicit)
        if let versions = albumIndex.group(storeID: id, title: card.title)?.versions {
            shown.versions = versions.contains { $0.id == shown.id } ? versions : versions + [shown]
        }
        return shown
    }

    private func releasedCards(_ cards: [ApplePageCard]) -> [ApplePageCard] {
        let released = AlbumShelfOrder.releases(cards, id: { $0.storeID ?? $0.title }) { card in
            guard let id = card.storeID, let versions = albumIndex.group(storeID: id, title: card.title)?.versions,
                  versions.contains(where: { $0.albumID == id }) else { return [card] }
            return versions.map { version in
                version.albumID == id ? card : ApplePageCard(
                    title: version.title,
                    subtitle: version.year.map(String.init),
                    artworkURL: version.artworkURL,
                    url: URL(string: "https://music.apple.com/\(AppleStorefront.code)/album/\(version.albumID)"),
                    isExplicit: version.isExplicit,
                    storeID: version.albumID)
            }
        }
        return AlbumShelfOrder.oneEach(released, keeping: Set(cards.map { $0.storeID ?? $0.title }),
                                       id: { $0.storeID ?? $0.title },
                                       name: { CatalogMerge.folded($0.title).lowercased() },
                                       isExplicit: \.isExplicit)
    }

    private func year(from subtitle: String?) -> Int? {
        guard let subtitle else { return nil }
        for token in subtitle.split(separator: " ") {
            if token.count == 4, let y = Int(token), (1900..<2100).contains(y) { return y }
        }
        return nil
    }

    // MARK: - Body

    var body: some View {
        Group {
            if isLoading && !hasLibrary {
                // No spinner: the page fills in when the payload lands.
                Color.clear.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let failure, !hasLibrary {
                ContentUnavailableView("Artist unavailable",
                                        icon: "exclamationmark.triangle",
                                        description: Text(failure))
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        header
                        latestReleaseBlock
                        ForEach(shelves.order, id: \.self) { shelf in
                            shelfSection(shelf)
                        }
                        Spacer(minLength: 40)
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.black.ignoresSafeArea())
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                TopBarMenu(systemName: "ellipsis", label: "More") {
                    if hasLibrary || !appleReleases.groups.isEmpty {
                        Button { showsAll = true } label: { Label("See All", menuIcon: "square.stack") }
                    }
                    Button { editingSections = true } label: { Label("Edit Sections", menuIcon: "arrow.up.arrow.down") }
                }
                .plainMenuTint()
            }
        }
        .navigationDestination(isPresented: $showsAll) { LocalArtistCatalogView(artistName: artist.name, apple: appleReleases) }
        .sheet(isPresented: $editingSections) { ArtistSectionsSheet() }
        .albumDeleteAlerts($pendingDelete)
        .task(id: "\(state.contentVersion)|\(artist.name)") {
            let name = artist.name
            library = await LocalArtistSectionsCache.load(artist: name, state: state)
        }
        // The `item:` form serves the `openAlbum` state — the row menus set
        // it, and the search list's rows do too. Album cards push through
        // closure links instead (see `pageAlbumCell`): a `navigationDestination`
        // declared on this pushed screen duplicates it on iOS 18+.
        .navigationDestination(item: $openAlbum) { OnlineAlbumVersionsPage(album: $0) }
        .task { await load() }
        .task(id: logoFile) { await loadLogoImage() }
        .hidesToolbarBackground()
    }

    // MARK: - Loading & playback

    private func load() async {
        guard !artist.isLibraryOnly else { isLoading = false; return }
        if songs.isEmpty, albums.isEmpty, videos.isEmpty, page == nil { isLoading = true }
        failure = nil
        do {
            let content = try await SearchService.shared.artistContent(for: artist) { apply($0) }
            apply(content, final: true)
            let hasShelves = !(content.page?.shelves.isEmpty ?? true)
            if songs.isEmpty, albums.isEmpty, videos.isEmpty, !hasShelves {
                failure = "Nothing found for this artist."
            }
        } catch {
            if songs.isEmpty, albums.isEmpty, videos.isEmpty, page == nil {
                failure = ErrorNotice.text(error)
            }
        }
        isLoading = false
    }

    private func apply(_ content: SearchService.ArtistContent, final: Bool = false) {
        songs = content.songs
        if albumIndex.albums != content.albums { albumIndex = ArtistAlbumIndex(content.albums) }
        albums = content.albums
        videos = content.videos
        bannerURL = content.bannerURL
        page = content.page
        isLoading = false
        if final || (content.page != nil && !warmedPage) {
            warmedPage = warmedPage || content.page != nil
            warmArtwork(content)
        }
    }

    private func warmArtwork(_ content: SearchService.ArtistContent) {
        Work.later(.utility) {
            await preloadArtwork(
                page: content.page,
                songs: content.songs,
                albums: content.albums,
                videos: content.videos,
                banner: content.bannerURL
            )
        }
        guard let apple = content.page, logoFile == nil else { return }
        logoFetcher?.cancel()
        logoFetcher = Work.later(.utility) {
            let url = await ArtistLogo.load(
                template: apple.artistLogoTemplate,
                sourceHeight: apple.artistLogoHeight,
                artistID: artist.artistID
            )
            if let url { await MainActor.run { logoFile = url } }
        }
    }

    private func loadLogoImage() async {
        guard let file = logoFile else {
            logoImage = nil
            return
        }
        if Covers.has(file, pixels: ArtistLogo.pixels), let hit = Covers.image(file, pixels: ArtistLogo.pixels) {
            logoImage = hit
            return
        }
        let loaded = await Covers.load(file, pixels: ArtistLogo.pixels, keepsOnDisk: true)
        guard !Task.isCancelled else { return }
        logoImage = loaded
    }

    func play(_ song: MediaItem) {
        StartPlayback.song(song, in: songs)
    }

    /// Fetch every image this screen is about to draw, while its payload is
    /// still landing — so the page renders complete instead of assembling
    /// itself. Two sizes cover the whole layout:
    ///
    /// * **1200 px** (400 pt) for what is drawn big: the header photograph, the
    ///   322 pt Essential cards, the logo band.
    /// * **600 px** (200 pt) for everything else: rail covers, video thumbs,
    ///   similar-artist avatars, song rows. Comfortably above what they draw at
    ///   (155 / 99 / 48 pt) at a third of the memory of the big bucket.
    ///
    /// A URL that appears in both buckets is fetched once, at the larger size:
    /// `ArtworkCache` claims URLs, and a later request for fewer pixels is
    /// answered from the bigger image (SwiftUI scales down for free).
    private func preloadArtwork(page: AppleArtistPage?,
                                songs: [MediaItem],
                                albums: [OnlineAlbum],
                                videos: [OnlineVideo],
                                banner: URL?) async {
        var large: [URL?] = [banner, page?.backdropURL, page?.headerVideoPoster]
        var medium: [URL?] = []
        for shelf in page?.shelves ?? [] {
            // Similar Artists are avatars and Essentials are 322 pt cards; the
            // rest of the shelves are 155 pt covers — all of them the same
            // bucket, only Essentials (and the header) are drawn large.
            let big = shelf.heading == "Essential Albums"
            for card in shelf.cards {
                if big { large.append(card.artworkURL) } else { medium.append(card.artworkURL) }
            }
        }
        medium.append(contentsOf: songs.map(\.artworkURL))
        medium.append(contentsOf: ArtistAlbumIndex.drawn(albums, page: page).map(\.artworkURL))
        medium.append(contentsOf: videos.map(\.artworkURL))

        // Both buckets at once: the deadline is a single 2.5 s window, not one
        // per bucket, so a slow rail can never delay the header.
        async let small: Void = Covers.prefetch(medium.compactMap { $0 }, pixels: Covers.pixels(points: 200))
        async let big: Void = Covers.prefetch(large.compactMap { $0 }, pixels: Covers.pixels(points: 400))
        _ = await (small, big)
    }

    func playFirst() {
        if let first = songs.first {
            StartPlayback.song(first, in: songs)
        } else if let tracks = library?.tracks, !tracks.isEmpty {
            StartPlayback.album(tracks, shuffled: false)
        }
    }
}
