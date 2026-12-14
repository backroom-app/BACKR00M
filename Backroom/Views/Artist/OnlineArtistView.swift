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

    @State private var songs: [MediaItem] = []
    @State private var albums: [OnlineAlbum] = []
    @State private var albumIndex = ArtistAlbumIndex()
    @State private var warmedPage = false
    @State private var videos: [OnlineVideo] = []
    @State private var bannerURL: URL?
    @State private var page: AppleArtistPage?
    @State private var showFullBio = false
    @State private var photoCredit: String?
    @State private var wikiBio: String?

    private var shownBio: String? {
        if let bio = page?.bio, !bio.isEmpty { return bio }
        return wikiBio
    }

    private func bioText(_ bio: String) -> Text {
        guard wikiBio != nil, page?.bio?.isEmpty != false,
              let attributed = try? AttributedString(markdown: bio, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace))
        else { return Text(bio) }
        return Text(attributed)
    }
    @State private var similarExpanded = false
    @State private var pendingDelete: LocalAlbum?
    @State private var isLoading = true
    @State private var failure: String?
    @State private var openAlbum: OnlineAlbum?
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
    @State private var logoImage: CoverPicture?
    @ObservedObject private var shelves = ArtistSectionStore.shared
    @ObservedObject private var customStore = ArtistCustomGroups.shared
    @State private var library: LocalArtistSections?
    @State private var editingSections = false
    @State private var showsAll = false
    private let state = LibraryState.shared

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
    private func pageCards(_ heading: String) -> [ApplePageCard] {
        page?.cards(for: heading) ?? []
    }

    /// Explicit Singles only; nil type lands in Albums.
    private func isSingle(_ album: OnlineAlbum) -> Bool {
        ArtistAlbumIndex.isSingle(album)
    }

    private var fullLengths: [OnlineAlbum] { albums.filter { !isSingle($0) } }
    private var singlesEPs: [OnlineAlbum] { albums.filter(isSingle) }

    /// Essential is the store page's own shelf now — never the old oldest-two
    /// heuristic, which put the wrong records on Uzi. Hidden when the page
    /// fetch misses rather than showing invented picks.
    private var essentialCards: [ApplePageCard] { releasedCards(pageCards("Essential Albums")) }

    /// Albums rail: the page's Albums shelf when present (true release list
    /// incl. deluxe editions), else the iTunes lookup.
    private var albumCards: [ApplePageCard] { releasedCards(pageCards("Albums")) }

    private var singleCards: [ApplePageCard] { releasedCards(pageCards("Singles & EPs")) }

    /// A page card carrying an album store ID becomes a real album row, so
    /// the tap opens tracks through the existing lookup.
    private func album(for card: ApplePageCard) -> OnlineAlbum? {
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

    /// The header picture, from the **site's own** artist background when the
    /// scrape landed: the payload's `colorBackdropArtwork` — literally the asset
    /// the store paints an artist page's header with (2400×2400 measured on Playboi
    /// Carti, filled to 1200 here) — else the store page's og:image crop, else the
    /// catalog thumb.
    private var headerArtworkURL: URL? {
        page?.backdropURL ?? bannerURL ?? artist.artworkURL
    }

    /// Square 390 banner: the motion HLS when the artist has one (same stream
    /// the site's ambient player uses, muted loop, poster behind), still art
    /// otherwise. Name inside at ~26pt, red 44pt play FAB trailing 20pt
    /// floating 22pt above the banner's bottom edge. Bleeds under status bar.
    @ViewBuilder
    private var header: some View {
        if showsAvatarHeader { avatarHeader } else { bannerHeader }
    }

    private var showsAvatarHeader: Bool {
        artist.isLibraryOnly || (!isLoading && page?.headerVideoURL == nil && headerArtworkURL == nil)
    }

    private var avatarHeader: some View {
        VStack(spacing: Design.Space.l) {
            ArtistPhotoView(name: artist.name, size: Design.Artist.avatarSide)
            Text(artist.name)
                .font(.title.bold())
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            if canPlay {
                ArtistPlayButton { playFirst() }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Design.Page.side)
        .padding(.top, Design.Artist.avatarTop)
    }

    private var bannerHeader: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .bottomLeading) {
                if let videoURL = page?.headerVideoURL {
                    ArtistMotionHeader(url: videoURL,
                                       posterURL: page?.headerVideoPoster ?? headerArtworkURL,
                                       size: width)
                } else {
                    // The site's backdrop, SHARP. This used to be drawn twice —
                    // once blurred 30 pt behind, once masked on top — which is
                    // how a square og:image crop was made to fill 390 pt. The
                    // scraped artwork is the artist page's own background
                    // asset, so it is drawn once, at its own size, and only the
                    // scrim sits over it (the name and the play button still
                    // have to read against a photograph).
                    ArtworkView(url: headerArtworkURL, size: width)
                    LinearGradient(stops: [
                        .init(color: .clear, location: 0.4),
                        .init(color: .black.opacity(0.8), location: 1),
                    ], startPoint: .top, endPoint: .bottom)
                }
                // Always on (owner decision): the artist's own lettering is
                // not a feature you can switch off, so the only condition
                // left is whether we HAVE a logo file.
                if let logo = logoImage?.uiImage {
                    // The artist's own lettering (same asset the reference app
                    // shows). Cap the visual width at the trace text slot so
                    // a wide wordmark never collides with the play FAB; the
                    // lettering itself keeps its true aspect. Crossfades in —
                    // the plain name below never disappears first.
                    Image(uiImage: logo)
                        .resizable()
                        .scaledToFit()
                        .frame(height: Design.Artist.logoHeight)
                        .frame(maxWidth: Design.Artist.logoMaxWidth, alignment: .leading)
                        .frame(height: Design.Artist.logoBoxHeight, alignment: .leading)
                        .accessibilityLabel(artist.name)
                        .padding(.leading, Design.Artist.heroTitleInset)
                        .padding(.bottom, Design.Artist.heroTitleBottom)
                        .transition(.opacity)
                } else {
                    Text(artist.name)
                        .font(.system(size: Design.Artist.heroNameSize, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, Design.Artist.heroTitleInset)
                        .padding(.bottom, Design.Artist.heroTitleBottom)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if canPlay {
                    ArtistPlayButton { playFirst() }
                    .padding(.trailing, Design.Page.side)
                    .padding(.bottom, Design.Artist.playButtonBottom)
                }
            }
        }
        // Logo arrival crossfade (downloads land after the page paints).
        .animation(.easeInOut(duration: 0.3), value: logoImage?.uiImage)
        .frame(height: Design.Artist.heroHeight)
        .clipped()
        .ignoresSafeArea(edges: .top)
        .padding(.top, -Design.Artist.heroTopBleed)
    }

    /// Section header, plain. A chevron'd header is a real destination now —
    /// see `sectionHeaderLink`; it used to be a dead `Button {}` that promised
    /// a See All and did nothing.
    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: Design.TextSize.title2, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, Design.Page.side)
            .padding(.top, Design.Page.sectionTop)
    }

    @ViewBuilder
    private func shelfTitle(_ text: String, seeAll: ArtistPage?) -> some View {
        if let seeAll {
            sectionHeaderLink(text) { LocalArtistCatalogView(artistName: artist.name, start: seeAll, apple: appleReleases) }
        } else {
            sectionHeader(text)
        }
    }

    /// Section header with the trace's chevron, and somewhere to go: the same
    /// title, the same 8 pt gap to a 14 pt semibold chevron, wrapped in a
    /// `NavigationLink` instead of a dead tap.
    private func sectionHeaderLink<Destination: View>(_ text: String,
                                                     @ViewBuilder destination: () -> Destination) -> some View {
        NavigationLink {
            destination()
        } label: {
            sectionHeaderLabel(text, turned: false)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Design.Page.side)
        .padding(.top, Design.Page.sectionTop)
    }

    private func sectionHeaderButton(_ text: String, turned: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            sectionHeaderLabel(text, turned: turned)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Design.Page.side)
        .padding(.top, Design.Page.sectionTop)
    }

    private func sectionHeaderLabel(_ text: String, turned: Bool) -> some View {
        HStack(spacing: Design.Space.m) {
            Text(text)
                .font(.system(size: Design.TextSize.title2, weight: .bold))
                .foregroundStyle(.white)
            Image(icon: "chevron.right")
                .font(.system(size: Design.Artist.seeAllChevronSize, weight: .semibold))
                .foregroundStyle(.secondary)
                .rotationEffect(.degrees(turned ? 90 : 0))
        }
    }

    // MARK: Latest Release

    /// The page's Latest Release shelf, if present: art + title + tap.
    @ViewBuilder
    private var latestReleaseBlock: some View {
        if let card = pageCards("Latest Release").first {
            let row = HStack(spacing: Design.Space.l) {
                ArtworkView(url: card.artworkURL, size: 56)
                VStack(alignment: .leading, spacing: Design.Space.xxs) {
                    Text("Latest Release")
                        .font(.system(size: Design.TextSize.caption))
                        .foregroundStyle(.secondary)
                    Text(card.title)
                        .font(.system(size: Design.TextSize.subheadline, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }
                Spacer(minLength: 8)
            }
            .padding(.horizontal, Design.Page.side)
            .padding(.top, Design.Artist.latestReleaseTop)
            .contentShape(Rectangle())
            // Closure links, NOT `NavigationLink(value:)`. A value link needs a
            // `navigationDestination(for: OnlineAlbum.self)` registered
            // upstream — and registering that on this screen (which is itself
            // pushed) makes iOS 18+ push this screen again a beat after the
            // album, so the stack read [artist, album, artist]. The playlist
            // cards on this page are closure links and have always navigated
            // correctly; the album cards now do the same.
            if let a = album(for: card) {
                NavigationLink { OnlineAlbumVersionsPage(album: a) } label: { row }.buttonStyle(.plain)
                    .albumHoldMenu(a)
            } else if let url = card.url, AddressCheck.isAppleMusicPage(url) {
                Link(destination: url) { row }.buttonStyle(.plain)
            }
        }
    }

    // MARK: Top Songs

    /// 4 rows per page, swipe left for the next 4 — matches the app. Art 48
    /// on a 56 pitch, title with inline E, fixed 12pt album subtitle, dots.
    private var topSongsSection: some View {
        Group {
            if !songs.isEmpty {
                sectionHeaderLink("Top Songs") {
                    TopSongsSeeAllView(artistName: artist.name, songs: songs, albumIndex: albumIndex)
                }
                let top = Array(songs.prefix(10))
                let shown = Dictionary(LibraryState.shared.shown(top).map { ($0.id, $0) },
                                       uniquingKeysWith: { first, _ in first })
                SongPages(items: top) { song in
                    Button { play(song) } label: {
                        topSongRow(song, shown: shown[song.id] ?? LibraryState.shared.shown(song))
                    }
                    .buttonStyle(.plain)
                    .songMenu(song)
                }
            }
        }
    }

    private func topSongRow(_ song: MediaItem, shown: SongShown) -> some View {
        HStack(spacing: Design.Space.l) {
            ArtworkView(url: song.artworkURL, size: 48)
                .songLoading(song.id)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                HStack(spacing: Design.Artist.songBadgeGap) {
                    Text(song.title).foregroundStyle(.white).lineLimit(1)
                    if shown.rating != .plain { ExplicitBadge.list(shown: shown) }
                }
                Text(song.displayAlbum)
                    .font(.system(size: Design.TextSize.caption))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            NativeDotsMenu(
                hasAlbum: albumForSong(song) != nil,
                onPlay: { play(song) },
                onGoToAlbum: { if let album = albumForSong(song) { openAlbum = album } },
                onAddToPlaylist: { AddToPlaylist.present([song]) }
            )
            .frame(width: Design.Control.small, height: Design.Control.tap)
        }
        .padding(.vertical, Design.Space.xs)
        .contentShape(Rectangle())
    }

    /// 12×12 rounded badge, fill #8E8E8E with knocked-out E.

    /// The album in the loaded releases this song belongs to, if any.
    private func albumForSong(_ song: MediaItem) -> OnlineAlbum? {
        albumIndex.album(of: song)
    }

    // MARK: Essential Albums

    /// The store page's own Essential shelf, giant 322 cards, title with inline E.
    /// Settles on one album per release — never parked between two.
    private var essentialSection: some View {
        Group {
            if !essentialCards.isEmpty {
                sectionHeader("Essential Albums")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: Design.Space.l) {
                        let shelf = shelfItems(essentialCards)
                        ForEach(essentialCards, id: \.self) { card in
                            pageAlbumCell(card, shelf: shelf, art: 322, titleSize: 15)
                        }
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.vertical, Design.Space.xs)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    // MARK: Rails (Albums / Singles & EPs / page shelves)

    /// Page Albums shelf when the fetch landed, else the iTunes lookup.
    /// No chevron — the app chevrons Top Songs + Music Videos only.
    private var albumsSection: some View {
        Group {
            if !albumCards.isEmpty {
                shelfTitle("Albums", seeAll: seeAllPage(.albums))
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: Design.Space.l) {
                        let shelf = shelfItems(albumCards)
                        ForEach(albumCards, id: \.self) { card in
                            pageAlbumCell(card, shelf: shelf, art: 155, titleSize: 12)
                        }
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.vertical, Design.Space.xs)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            } else if !fullLengths.isEmpty {
                railSection(title: "Albums", albums: fullLengths, seeAll: seeAllPage(.albums))
            } else {
                libraryRail(title: "Albums", sections: libraryAlbums([.albums]), seeAll: seeAllPage(.albums))
            }
        }
    }

    /// 155 cards, rx ~7, one-line title with inline E, year below. Release
    /// settles on the closest card, never parked between two.
    private func railSection(title: String, albums: [OnlineAlbum], seeAll: ArtistPage? = nil) -> some View {
        Group {
            if !albums.isEmpty {
                shelfTitle(title, seeAll: seeAll)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: Design.Space.l) {
                        let shown = OnlineAlbum.releases(albums)
                        let shelf = shown.map(ShelfItem.album)
                        ForEach(shown) { album in
                            NavigationLink { ShelfPager.opening(.album(album), in: shelf) } label: {
                                railCard(album)
                            }
                            .buttonStyle(.plain)
                            .albumHoldMenu(album)
                        }
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.vertical, Design.Space.xs)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    private var singlesSection: some View {
        Group {
            if !singleCards.isEmpty {
                pageRailSection(title: "Singles & EPs", cards: singleCards, seeAll: seeAllPage(.singles))
            } else if !singlesEPs.isEmpty {
                railSection(title: "Singles & EPs", albums: singlesEPs, seeAll: seeAllPage(.singles))
            } else {
                libraryRail(title: "Singles & EPs", sections: libraryAlbums([.singles]), seeAll: seeAllPage(.singles))
            }
        }
    }

    private var appearsOnSection: some View {
        Group {
            if !pageCards("Appears On").isEmpty {
                pageRailSection(title: "Appears On", cards: pageCards("Appears On"), seeAll: seeAllPage(.appearsOn))
            } else {
                libraryRail(title: "Appears On", sections: libraryAlbums([.featured, .compilations]),
                            seeAll: seeAllPage(.appearsOn))
            }
        }
    }

    private var groupsSection: some View {
        ForEach(customStore.groups(for: artist.name)) { group in
            let ids = Set(group.albumIDs)
            libraryRail(title: group.name,
                        sections: (library?.sections ?? []).filter { $0.albumID.map(ids.contains) ?? false },
                        seeAll: .custom(group.id))
        }
    }

    @ViewBuilder
    private func shelfSection(_ shelf: ArtistShelf) -> some View {
        switch shelf {
        case .topSongs: topSongsSection
        case .essentials: essentialSection
        case .albums: albumsSection
        case .groups: groupsSection
        case .videos: videosSection
        case .playlists: pageRailSection(title: "Artist Playlists", cards: pageCards("Artist Playlists"))
        case .singles: singlesSection
        case .appearsOn: appearsOnSection
        case .moreToHear: pageRailSection(title: "More To Hear", cards: pageCards("More To Hear"))
        case .about: aboutFooter
        case .similar: similarSection
        }
    }

    private var appleReleases: ArtistAppleReleases {
        let pageAlbums = albumCards.compactMap { album(for: $0) }
        let pageSingles = singleCards.compactMap { album(for: $0) }
        return ArtistAppleReleases(albums: pageAlbums.isEmpty ? OnlineAlbum.releases(fullLengths) : pageAlbums,
                                   singles: pageSingles.isEmpty ? OnlineAlbum.releases(singlesEPs) : pageSingles,
                                   featured: pageCards("Appears On").compactMap { album(for: $0) })
    }

    private var hasLibrary: Bool {
        !(library?.sections.isEmpty ?? true)
    }

    private var canPlay: Bool {
        !songs.isEmpty || !(library?.tracks.isEmpty ?? true)
    }

    private func libraryAlbums(_ groups: Set<ArtistAlbumGroup>) -> [LocalArtistSection] {
        (library?.sections ?? []).filter { $0.albumID != nil && groups.contains($0.group) }
    }

    private func seeAllPage(_ shelf: ArtistShelf) -> ArtistPage? {
        let present = Set(libraryAlbums(Set(ArtistAlbumGroup.allCases)).map(\.group)).union(appleReleases.groups)
        switch ArtistSectionOrder.libraryPage(for: shelf) {
        case .albums: return present.contains(.albums) ? .group(.albums) : nil
        case .singles: return present.contains(.singles) ? .group(.singles) : nil
        case .featured:
            if present.contains(.featured) { return .group(.featured) }
            return present.contains(.compilations) ? .group(.compilations) : nil
        case .groups, .compilations, nil: return nil
        }
    }

    private func libraryRail(title: String, sections: [LocalArtistSection], seeAll: ArtistPage?) -> some View {
        Group {
            if !sections.isEmpty {
                shelfTitle(title, seeAll: seeAll)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: Design.Space.l) {
                        let shelf = sections.compactMap { section in section.albumID.flatMap { state.album($0) } }.map(ShelfItem.library)
                        ForEach(sections) { section in
                            libraryCard(section, shelf: shelf)
                        }
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.vertical, Design.Space.xs)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    @ViewBuilder
    private func libraryCard(_ section: LocalArtistSection, shelf: [ShelfItem]) -> some View {
        let card = VStack(alignment: .leading, spacing: Design.Space.xs) {
            ArtworkView(url: section.coverURL, size: Design.Artist.cardWidth)
            Text(section.name)
                .font(.caption)
                .foregroundStyle(.white)
                .lineLimit(1)
                .frame(width: Design.Artist.cardWidth, alignment: .leading)
            if let year = section.tracks.compactMap(\.year).first {
                Text(String(year))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(Rectangle())
        if let id = section.albumID, let album = state.album(id) {
            NavigationLink { ShelfPager.opening(.library(album), in: shelf) } label: { card }
                .buttonStyle(.plain)
                .albumHoldMenu(album, deleting: $pendingDelete)
        } else {
            card
        }
    }

    /// Generic page-shelf rail (Artist Playlists styled like Albums, Appears
    /// On, More To Hear): album-ID cards open in-app, the rest open the store page.
    private func pageRailSection(title: String, cards: [ApplePageCard], seeAll: ArtistPage? = nil) -> some View {
        Group {
            if !cards.isEmpty {
                shelfTitle(title, seeAll: seeAll)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: Design.Space.l) {
                        let shelf = shelfItems(cards)
                        ForEach(cards, id: \.self) { card in
                            pageAlbumCell(card, shelf: shelf, art: 155, titleSize: 12)
                        }
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.vertical, Design.Space.xs)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    /// One album/playlist/appears card: in-app album when the URL carries an
    /// album store ID, plain store-page link otherwise.
    @ViewBuilder
    private func pageAlbumCell(_ card: ApplePageCard, shelf: [ShelfItem], art: CGFloat, titleSize: CGFloat) -> some View {
        let artView = VStack(alignment: .leading, spacing: titleSize > 13 ? 6 : 4) {
            ArtworkView(url: card.artworkURL, size: art)
            HStack(spacing: Design.Space.s) {
                Text(card.title)
                    .font(.system(size: titleSize))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                if card.isExplicit { ExplicitBadge.list() }
            }
            .frame(width: art, alignment: .leading)
            if let sub = card.subtitle {
                Text(sub)
                    .font(.system(size: titleSize > 13 ? 13 : 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(width: art, alignment: .leading)
            }
        }
        .contentShape(Rectangle())
        if let item = shelfItem(card) {
            NavigationLink { ShelfPager.opening(item, in: shelf) } label: { artView }.buttonStyle(.plain)
                .albumHoldMenu(item, deleting: $pendingDelete)
        } else if let url = card.url, AddressCheck.isAppleMusicPage(url) {
            Link(destination: url) { artView }.buttonStyle(.plain)
        } else {
            artView
        }
    }

    private func shelfItem(_ card: ApplePageCard) -> ShelfItem? {
        if card.url?.absoluteString.contains("/playlist/") == true, let url = card.url, let id = card.storeID {
            return .playlist(OnlinePlaylist(id: id, title: card.title, curator: card.subtitle,
                                            subtitle: card.subtitle, artworkURL: card.artworkURL, url: url))
        }
        return album(for: card).map(ShelfItem.album)
    }

    private func shelfItems(_ cards: [ApplePageCard]) -> [ShelfItem] {
        cards.compactMap(shelfItem)
    }

    private func railCard(_ album: OnlineAlbum) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.xs) {
            ArtworkView(url: album.artworkURL, size: 155)
                .animatedCover(album: album.title, artist: album.artistName, side: 155)
            HStack(spacing: Design.Space.s) {
                Text(album.title)
                    .font(.system(size: Design.TextSize.caption))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                if album.isExplicit { ExplicitBadge.list() }
            }
            .frame(width: Design.Artist.cardWidth, alignment: .leading)
            if let year = album.year {
                Text(String(year))
                    .font(.system(size: Design.TextSize.caption2))
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(Rectangle())
    }

    // MARK: Music Videos

    /// Page video shelf first (true titles/art, `?/music-video/` links that
    /// open the store page — video playback is out of scope), iTunes lookup behind.
    /// One of only two chevron'd sections. Settles on the closest card.
    private var videosSection: some View {
        Group {
            if !pageCards("Music Videos").isEmpty {
                sectionHeaderLink("Music Videos") {
                    AppleCardsSeeAllView(title: "Music Videos", artist: artist.name,
                                         cards: pageCards("Music Videos"))
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: Design.Space.l) {
                        ForEach(pageCards("Music Videos"), id: \.self) { card in
                            pageVideoCell(card)
                        }
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.vertical, Design.Space.xs)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            } else if !videos.isEmpty {
                sectionHeaderLink("Music Videos") {
                    AppleCardsSeeAllView(title: "Music Videos", artist: artist.name,
                                         cards: videos.map {
                                             ApplePageCard(title: $0.title,
                                                           subtitle: $0.year.map(String.init),
                                                           artworkURL: $0.artworkURL,
                                                           url: $0.url,
                                                           storeID: $0.videoID)
                                         })
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: Design.Space.l) {
                        ForEach(videos) { video in
                            videoCard(video)
                        }
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.vertical, Design.Space.xs)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    @ViewBuilder
    private func pageVideoCell(_ card: ApplePageCard) -> some View {
        let art = VStack(alignment: .leading, spacing: Design.Space.xs) {
            ArtworkView(url: card.artworkURL, size: Design.Artist.cardWidth, fit: .cell)
                .picture(width: Design.Artist.cardWidth, height: Design.Artist.videoArtHeight)
            Text(card.title)
                .font(.system(size: Design.TextSize.caption))
                .foregroundStyle(.white)
                .lineLimit(1)
                .frame(width: Design.Artist.cardWidth, alignment: .leading)
            if let sub = card.subtitle {
                Text(sub)
                    .font(.system(size: Design.TextSize.caption2))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(width: Design.Artist.cardWidth, alignment: .leading)
            }
        }
        .contentShape(Rectangle())
        // Playable now: the iTunes lookup hands out the whole video (see
        // `MusicVideoPlayer`), so the thumb plays it in the app's own player
        // instead of leaving for the store page. A card without an id still can't
        // be resolved, so it keeps the link.
        if let id = card.storeID {
            Button { Task { await MusicVideoPlayer.play(id: id) } } label: { art }
                .buttonStyle(.plain)
                .videoHoldMenu(id: id, title: card.title, artist: artist.name)
        } else {
            art
                .videoHoldMenu(id: nil, title: card.title, artist: artist.name)
        }
    }

    @ViewBuilder
    private func videoCard(_ video: OnlineVideo) -> some View {
        let card = VStack(alignment: .leading, spacing: Design.Space.xs) {
            ArtworkView(url: video.artworkURL, size: Design.Artist.cardWidth, fit: .cell)
                .picture(width: Design.Artist.cardWidth, height: Design.Artist.videoArtHeight)
            Text(video.title)
                .font(.system(size: Design.TextSize.caption))
                .foregroundStyle(.white)
                .lineLimit(1)
                .frame(width: Design.Artist.cardWidth, alignment: .leading)
            if let year = video.year {
                Text(String(year))
                    .font(.system(size: Design.TextSize.caption2))
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(Rectangle())
        // Same as the page's own video cards: resolve and play in-app.
        Button { Task { await MusicVideoPlayer.play(id: video.videoID) } } label: { card }
            .buttonStyle(.plain)
            .videoHoldMenu(id: video.videoID, title: video.title, artist: artist.name)
    }

    // MARK: Similar Artists + About footer

    private var similarCards: [ApplePageCard] { pageCards("Similar Artists") }

    private var similarSection: some View {
        Group {
            if !similarCards.isEmpty {
                sectionHeaderButton("Similar Artists", turned: similarExpanded) {
                    withAnimation(.snappy) { similarExpanded.toggle() }
                }
                if similarExpanded {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Design.Space.l, alignment: .top),
                                             count: 3),
                              alignment: .leading, spacing: Design.Space.xxl) {
                        ForEach(similarCards, id: \.self) { card in
                            similarCell(card)
                        }
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.vertical, Design.Space.l)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(alignment: .top, spacing: Design.Space.l) {
                            ForEach(similarCards, id: \.self) { card in
                                similarCell(card)
                            }
                        }
                        .padding(.horizontal, Design.Page.side)
                        .padding(.vertical, Design.Space.xs)
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.viewAligned)
                }
            }
        }
    }

    private func similarCell(_ card: ApplePageCard) -> some View {
        NavigationLink {
            if let id = card.storeID {
                OnlineArtistView(artist: OnlineArtist(
                    provider: .itunes,
                    artistID: id,
                    name: card.title,
                    artworkURL: card.artworkURL,
                    subtitle: "Artist"))
            }
        } label: {
            VStack(alignment: .center, spacing: Design.Space.m) {
                ArtistPhotoView(name: card.title, size: Design.Artist.circleCardWidth, known: card.artworkURL)
                Text(card.title)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .frame(width: Design.Artist.circleCardWidth)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(card.storeID == nil)
    }

    /// Footer per the trace: About title + 3-line bio + MORE expander, then
    /// From / Born / Genre fact rows, then Similar Artists below. Born/From
    /// come from the ⓘ panel's own amp-api facts (`bornOrFormed`/`origin`),
    /// bio-opener parse behind that; the rows render whenever any of them
    /// has real data, bio or not.
    private var aboutFooter: some View {
        ZStack {
            if hasFooterContent {
                VStack(alignment: .leading, spacing: Design.Space.m) {
                    if let bio = shownBio {
                        HStack {
                            Text("About \(artist.name)")
                                .font(.system(size: Design.TextSize.title3, weight: .bold))
                                .foregroundStyle(.white)
                            Spacer()
                            Text(showFullBio ? "LESS" : "MORE")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(ModSettings.themePink)
                        }
                        .padding(.horizontal, Design.Page.side)
                        .padding(.top, Design.Page.sectionTop)
                        bioText(bio)
                            .font(.system(size: Design.TextSize.footnote))
                            .foregroundStyle(.secondary)
                            .lineLimit(showFullBio ? nil : 3)
                            .padding(.horizontal, Design.Page.side)
                    } else {
                        // No bio: the fact rows open the footer, so they carry
                        // the top padding the About title normally provides.
                        Spacer().frame(height: Design.Page.sectionTop)
                    }
                    if let from = page?.bornFacts.from {
                        factRow(label: "From", value: from)
                    }
                    if let born = page?.bornFacts.born {
                        factRow(label: "Born", value: born)
                    }
                    if let genre = topGenre {
                        factRow(label: "Genre", value: genre)
                    }
                    if let photoCredit {
                        factRow(label: "Photo", value: photoCredit)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
                .onTapGesture { withAnimation(.snappy) { showFullBio.toggle() } }
            }
        }
        .task(id: artist.name) {
            _ = await ArtistPhotos.photo(artist.name)
            photoCredit = ArtistPhotos.credit(artist.name)
        }
        .task(id: "\(artist.name)|\(page?.bio?.isEmpty == false)") {
            guard page?.bio?.isEmpty != false else { wikiBio = nil; return }
            wikiBio = await DescriptionLookup.artist(artist.name, apple: nil)?.text
        }
    }

    /// Footer renders when the page has a bio or any fact row to show.
    private var hasFooterContent: Bool {
        if shownBio != nil { return true }
        if page?.bornFacts.born != nil || page?.bornFacts.from != nil { return true }
        return topGenre != nil || photoCredit != nil
    }

    /// Page `"genre"` first (the ⓘ facts' own value), lookup tags behind.
    private var topGenre: String? {
        if let g = page?.genres.first { return g }
        let genres = songs.compactMap { $0.genre }
        guard !genres.isEmpty else { return nil }
        var counts: [String: Int] = [:]
        for g in genres { counts[g, default: 0] += 1 }
        return counts.max { $0.value < $1.value }?.key
    }

    private func factRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: Design.Space.xxs) {
            Text(label)
                .font(.system(size: Design.TextSize.caption))
                .foregroundStyle(.tertiary)
            Text(value)
                .font(.system(size: Design.TextSize.callout))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, Design.Page.side)
        .padding(.top, Design.Space.l)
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

    private func play(_ song: MediaItem) {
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

    private func playFirst() {
        if let first = songs.first {
            StartPlayback.song(first, in: songs)
        } else if let tracks = library?.tracks, !tracks.isEmpty {
            StartPlayback.album(tracks, shuffled: false)
        }
    }
}

import AVKit


/// Muted looping motion header: the page's own square HLS stream, poster
/// behind until frames land. Silent by design — ambient, like the site.
struct ArtistMotionHeader: View {
    let url: URL
    let posterURL: URL?
    let size: CGFloat

    @State private var player: AVPlayer?
    @State private var endObserver: NSObjectProtocol?

    var body: some View {
        ZStack {
            ArtworkView(url: posterURL, size: size)
            if let player {
                VideoPlayer(player: player)
                    .disabled(true)
                    .onAppear { player.play() }
                    .onDisappear { player.pause() }
            }
        }
        .frame(width: size, height: size)
        .clipped()
        .onAppear {
            if player == nil {
                let item = AVPlayerItem(url: url)
                let p = AVPlayer(playerItem: item)
                p.isMuted = true
                p.actionAtItemEnd = .none
                // FIX(airplay): an active video player makes the system route
                // picker offer Macs as an AirPlay VIDEO destination, so picking
                // one opened QuickTime fullscreen instead of streaming audio.
                // The loop is decoration — it must never leave the device.
                p.allowsExternalPlayback = false
                p.usesExternalPlaybackWhileExternalScreenIsActive = false
                endObserver = loopObserver(item: item, player: p)
                player = p
                p.play()
            } else if let p = player {
                if endObserver == nil, let item = p.currentItem {
                    endObserver = loopObserver(item: item, player: p)
                }
                p.play()
            }
        }
        .onDisappear {
            player?.pause()
            // The loop token must go with the view: every artist page visit
            // used to leave one behind forever.
            if let endObserver {
                NotificationCenter.default.removeObserver(endObserver)
            }
            endObserver = nil
        }
    }

    private func loopObserver(item: AVPlayerItem, player p: AVPlayer) -> NSObjectProtocol {
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime, object: item,
            queue: .main) { _ in
                p.seek(to: .zero)
                p.play()
            }
    }
}
