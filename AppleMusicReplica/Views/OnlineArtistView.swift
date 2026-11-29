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
/// Albums is editorial on Apple — approximated here as the two oldest
/// full-lengths, clearly marked. EPs whose iTunes type is Album stay in
/// Albums; only explicit Singles split out.
struct OnlineArtistView: View {
    let artist: OnlineArtist

    @State private var songs: [MediaItem] = []
    @State private var albums: [OnlineAlbum] = []
    @State private var videos: [OnlineVideo] = []
    @State private var bannerURL: URL?
    @State private var page: AppleArtistPage?
    @State private var showFullBio = false
    @State private var isLoading = true
    @State private var failure: String?
    @State private var pendingAdd: PendingPlaylistAdd?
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
    @State private var logoImage: UIImage?

    private static func logoKey(_ file: URL) -> ImageKey {
        ImageKey(source: ImageSource(file), pixels: 0, variant: .plain)
    }

    init(artist: OnlineArtist) {
        self.artist = artist
        let saved = SearchService.shared.cachedArtistContent(for: artist).value
        #if DEBUG
        TouchLog.log("artist init cached=\(saved != nil)")
        #endif
        guard let content = saved else { return }
        _songs = State(initialValue: content.songs)
        _albums = State(initialValue: content.albums)
        _videos = State(initialValue: content.videos)
        _bannerURL = State(initialValue: content.bannerURL)
        _page = State(initialValue: content.page)
        let cachedLogo = ArtistLogo.cachedFile(artistID: artist.artistID)
        _logoFile = State(initialValue: cachedLogo)
        _logoImage = State(initialValue: cachedLogo.flatMap { ImageStore.shared.image(Self.logoKey($0)) })
        _isLoading = State(initialValue: false)
    }

    // MARK: - Section data (page-first, iTunes fallback)

    /// Cards scraped from the named page shelf, if the fetch landed.
    private func pageCards(_ heading: String) -> [ApplePageCard] {
        page?.cards(for: heading) ?? []
    }

    /// Explicit Singles only; nil type lands in Albums.
    private func isSingle(_ album: OnlineAlbum) -> Bool {
        album.collectionType?.lowercased() == "single"
    }

    private var fullLengths: [OnlineAlbum] { albums.filter { !isSingle($0) } }
    private var singlesEPs: [OnlineAlbum] { albums.filter(isSingle) }

    /// Essential is Apple's own shelf now — never the old oldest-two
    /// heuristic, which put the wrong records on Uzi. Hidden when the page
    /// fetch misses rather than showing invented picks.
    private var essentialCards: [ApplePageCard] { pageCards("Essential Albums") }

    /// Albums rail: the page's Albums shelf when present (true release list
    /// incl. deluxe editions), else the iTunes lookup.
    private var albumCards: [ApplePageCard] { pageCards("Albums") }

    private var singleCards: [ApplePageCard] { pageCards("Singles & EPs") }

    /// A page card carrying an album store ID becomes a real album row, so
    /// the tap opens tracks through the existing lookup.
    private func album(for card: ApplePageCard) -> OnlineAlbum? {
        guard let id = card.storeID, id.allSatisfy({ $0.isNumber }) else { return nil }
        var shown = OnlineAlbum(provider: .itunes,
                            albumID: id,
                            title: card.title,
                            artistName: artist.name,
                            artworkURL: card.artworkURL,
                            trackCount: nil,
                            year: year(from: card.subtitle),
                            isExplicit: card.isExplicit)
        let edition = AlbumEditionKey.key(card.title)
        let group = albums.first { row in
            (row.versions ?? [row]).contains { $0.provider == .itunes && $0.albumID == id }
        } ?? albums.first { !edition.isEmpty && AlbumEditionKey.key($0.title) == edition }
        if let versions = group?.versions {
            shown.versions = versions.contains { $0.id == shown.id } ? versions : versions + [shown]
        }
        return shown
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
            if isLoading {
                // No spinner: the page fills in when the payload lands.
                Color.clear.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let failure {
                ContentUnavailableView("Artist unavailable",
                                        systemImage: "exclamationmark.triangle",
                                        description: Text(failure))
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        header
                        latestReleaseBlock
                        topSongsSection
                        essentialSection
                        albumsSection
                        videosSection
                        pageRailSection(title: "Artist Playlists", cards: pageCards("Artist Playlists"))
                        singlesSection
                        pageRailSection(title: "Appears On", cards: pageCards("Appears On"))
                        pageRailSection(title: "More To Hear", cards: pageCards("More To Hear"))
                        aboutFooter
                        similarSection
                        Spacer(minLength: 40)
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.black.ignoresSafeArea())
            }
        }
        // The `item:` form serves the `openAlbum` state — the row menus set
        // it, and the search list's rows do too. Album cards push through
        // closure links instead (see `pageAlbumCell`): a `navigationDestination`
        // declared on this pushed screen duplicates it on iOS 18+.
        .navigationDestination(item: $openAlbum) { OnlineAlbumVersionsPage(album: $0) }
        .task { await load() }
        .task(id: logoFile) { await loadLogoImage() }
        .sheet(item: $pendingAdd) { add in AddToPlaylistSheet(items: add.items) }
        .usesToolbarBackgroundSetting()
    }

    /// The header picture, from the **site's own** artist background when the
    /// scrape landed: the payload's `colorBackdropArtwork` — literally the asset
    /// Apple paints an artist page's header with (2400×2400 measured on Playboi
    /// Carti, filled to 1200 here) — else Apple's og:image crop, else the
    /// catalog thumb.
    private var headerArtworkURL: URL? {
        page?.backdropURL ?? bannerURL ?? artist.artworkURL
    }

    /// Square 390 banner: the motion HLS when the artist has one (same stream
    /// the site's ambient player uses, muted loop, poster behind), still art
    /// otherwise. Name inside at ~26pt, red 44pt play FAB trailing 20pt
    /// floating 22pt above the banner's bottom edge. Bleeds under status bar.
    private var header: some View {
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
                if let logoImage {
                    // The artist's own lettering (same asset Apple Music
                    // shows). Cap the visual width at the trace text slot so
                    // a wide wordmark never collides with the play FAB; the
                    // lettering itself keeps its true aspect. Crossfades in —
                    // the plain name below never disappears first.
                    Image(uiImage: logoImage)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 44)
                        .frame(maxWidth: 210, alignment: .leading)
                        .frame(height: 48, alignment: .leading)
                        .accessibilityLabel(artist.name)
                        .padding(.leading, 22)
                        .padding(.bottom, 14)
                        .transition(.opacity)
                } else if let logo = ArtistLogo.imageName(for: artist.name) {
                    Image(logo)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 44)
                        .accessibilityLabel(artist.name)
                        .padding(.horizontal, 22)
                        .padding(.bottom, 14)
                } else {
                    Text(artist.name)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 22)
                        .padding(.bottom, 14)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                ArtistPlayButton { playFirst() }
                .padding(.trailing, 20)
                .padding(.bottom, 22)
            }
        }
        // Logo arrival crossfade (downloads land after the page paints).
        .animation(.easeInOut(duration: 0.3), value: logoImage)
        .frame(height: 390)
        .clipped()
        .ignoresSafeArea(edges: .top)
        .padding(.top, -60)
    }

    /// Section header, plain. A chevron'd header is a real destination now —
    /// see `sectionHeaderLink`; it used to be a dead `Button {}` that promised
    /// a See All and did nothing.
    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 22, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
            .padding(.top, 26)
    }

    /// Section header with the trace's chevron, and somewhere to go: the same
    /// title, the same 8 pt gap to a 14 pt semibold chevron, wrapped in a
    /// `NavigationLink` instead of a dead tap.
    private func sectionHeaderLink<Destination: View>(_ text: String,
                                                     @ViewBuilder destination: () -> Destination) -> some View {
        NavigationLink {
            destination()
        } label: {
            HStack(spacing: 8) {
                Text(text)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 20)
        .padding(.top, 26)
    }

    // MARK: Latest Release

    /// The page's Latest Release shelf, if present: art + title + tap.
    @ViewBuilder
    private var latestReleaseBlock: some View {
        if let card = pageCards("Latest Release").first {
            let row = HStack(spacing: 12) {
                ArtworkView(url: card.artworkURL, size: 56)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Latest Release")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    Text(card.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                }
                Spacer(minLength: 8)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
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
            } else if let url = card.url {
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
                    TopSongsSeeAllView(artistName: artist.name, songs: songs)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 0) {
                        ForEach(topSongPages, id: \.self) { songPage in
                            VStack(alignment: .leading, spacing: 0) {
                        ForEach(songPage, id: \.id) { song in
                            Button { play(song) } label: {
                                topSongRow(song)
                            }
                            .buttonStyle(.plain)
                            // Same row menu the album screen's song rows
                            // carry — a top-song row is a song.
                            .contextMenu {
                                Button { pendingAdd = PendingPlaylistAdd(items: [song]) } label: {
                                    Label("Add to Playlist…", systemImage: "text.badge.plus")
                                }
                                Button { ShareKit.present([ShareText.card(song.title, song.artistName)]) } label: {
                                    Label("Share…", systemImage: "square.and.arrow.up")
                                }
                            }
                            .plainMenuTint()
                        }
                            }
                            .frame(width: UIScreen.main.bounds.width - 40)
                            .padding(.trailing, 20)
                        }
                    }
                    .padding(.horizontal, 20)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
            }
        }
    }

    /// Top-10 chunked into pages of 4: [4, 4, 2].
    private var topSongPages: [[MediaItem]] {
        let top = Array(songs.prefix(10))
        return stride(from: 0, to: top.count, by: 4).map {
            Array(top[$0..<min($0 + 4, top.count)])
        }
    }

    private func topSongRow(_ song: MediaItem) -> some View {
        HStack(spacing: 12) {
            ArtworkView(url: song.artworkURL, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 7) {
                    Text(song.title).foregroundStyle(.white).lineLimit(1)
                    if song.isExplicit { explicitBadge() }
                }
                Text(song.displayAlbum)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            NativeDotsMenu(
                hasAlbum: albumForSong(song) != nil,
                onPlay: { play(song) },
                onGoToAlbum: { if let album = albumForSong(song) { openAlbum = album } },
                onAddToPlaylist: { pendingAdd = PendingPlaylistAdd(items: [song]) }
            )
            .frame(width: 32, height: 44)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }

    /// 12×12 rounded badge, fill #8E8E8E with knocked-out E.
    private func explicitBadge() -> some View {
        Text("E")
            .font(.system(size: 9.4, weight: .heavy))
            .foregroundStyle(.black)
            .frame(width: 12, height: 12)
            .background(Color(red: 142 / 255, green: 142 / 255, blue: 142 / 255),
                        in: RoundedRectangle(cornerRadius: 2))
    }

    /// The album in the loaded releases this song belongs to, if any.
    private func albumForSong(_ song: MediaItem) -> OnlineAlbum? {
        guard let albumTitle = song.albumTitle, !albumTitle.isEmpty else { return nil }
        let key = CatalogMerge.matchKey(title: albumTitle, artist: song.artistName)
        return albums.first {
            CatalogMerge.matchKey(title: $0.title, artist: $0.artistName) == key
        }
    }

    // MARK: Essential Albums

    /// Apple's own Essential shelf, giant 322 cards, title with inline E.
    /// Settles on one album per release — never parked between two.
    private var essentialSection: some View {
        Group {
            if !essentialCards.isEmpty {
                sectionHeader("Essential Albums")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(essentialCards, id: \.self) { card in
                            pageAlbumCell(card, art: 322, titleSize: 15)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    private func essentialCard(_ album: OnlineAlbum) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            ArtworkView(url: album.artworkURL, size: 322)
                .animatedCover(album: album.title, artist: album.artistName, cornerRadius: 322 * 0.04)
            HStack(spacing: 6) {
                Text(album.title)
                    .font(.system(size: 15))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                if album.isExplicit { explicitBadge() }
            }
            .frame(width: 322, alignment: .leading)
        }
        .contentShape(Rectangle())
    }

    // MARK: Rails (Albums / Singles & EPs / page shelves)

    /// Page Albums shelf when the fetch landed, else the iTunes lookup.
    /// No chevron — the app chevrons Top Songs + Music Videos only.
    private var albumsSection: some View {
        Group {
            if !albumCards.isEmpty {
                sectionHeader("Albums")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(albumCards, id: \.self) { card in
                            pageAlbumCell(card, art: 155, titleSize: 12)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            } else if !fullLengths.isEmpty {
                railSection(title: "Albums", albums: fullLengths)
            }
        }
    }

    /// 155 cards, rx ~7, one-line title with inline E, year below. Release
    /// settles on the closest card, never parked between two.
    private func railSection(title: String, albums: [OnlineAlbum]) -> some View {
        Group {
            if !albums.isEmpty {
                sectionHeader(title)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(albums) { album in
                            NavigationLink { OnlineAlbumVersionsPage(album: album) } label: {
                                railCard(album)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    private var singlesSection: some View {
        Group {
            if !singleCards.isEmpty {
                pageRailSection(title: "Singles & EPs", cards: singleCards)
            } else if !singlesEPs.isEmpty {
                railSection(title: "Singles & EPs", albums: singlesEPs)
            }
        }
    }

    /// Generic page-shelf rail (Artist Playlists styled like Albums, Appears
    /// On, More To Hear): album-ID cards open in-app, the rest open Apple.
    private func pageRailSection(title: String, cards: [ApplePageCard]) -> some View {
        Group {
            if !cards.isEmpty {
                sectionHeader(title)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(cards, id: \.self) { card in
                            pageAlbumCell(card, art: 155, titleSize: 12)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    /// One album/playlist/appears card: in-app album when the URL carries an
    /// album store ID, plain Apple link otherwise.
    @ViewBuilder
    private func pageAlbumCell(_ card: ApplePageCard, art: CGFloat, titleSize: CGFloat) -> some View {
        let artView = VStack(alignment: .leading, spacing: titleSize > 13 ? 6 : 4) {
            ArtworkView(url: card.artworkURL, size: art)
            HStack(spacing: 6) {
                Text(card.title)
                    .font(.system(size: titleSize))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                if card.isExplicit { explicitBadge() }
            }
            .frame(width: art, alignment: .leading)
            if let sub = card.subtitle ?? yearText(card) {
                Text(sub)
                    .font(.system(size: titleSize > 13 ? 13 : 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(width: art, alignment: .leading)
            }
        }
        .contentShape(Rectangle())
        if card.url?.absoluteString.contains("/playlist/") == true,
           let url = card.url, let id = card.storeID {
            // Playlists open in-app now: the id in the card's own URL is the
            // same `pl.…` the playlist page and its track list key on, so the
            // rail's cards land on the real playlist instead of kicking the
            // user out to Safari.
            NavigationLink {
                OnlinePlaylistView(playlist: OnlinePlaylist(id: id,
                                                            title: card.title,
                                                            curator: card.subtitle,
                                                            subtitle: card.subtitle,
                                                            artworkURL: card.artworkURL,
                                                            url: url))
            } label: {
                artView
            }
            .buttonStyle(.plain)
        } else if let a = album(for: card) {
            NavigationLink { OnlineAlbumVersionsPage(album: a) } label: { artView }.buttonStyle(.plain)
        } else if let url = card.url {
            Link(destination: url) { artView }.buttonStyle(.plain)
        } else {
            artView
        }
    }

    private func yearText(_ card: ApplePageCard) -> String? {
        guard let y = year(from: card.subtitle) else { return nil }
        return String(y)
    }

    private func railCard(_ album: OnlineAlbum) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ArtworkView(url: album.artworkURL, size: 155)
                .animatedCover(album: album.title, artist: album.artistName, cornerRadius: 155 * 0.04)
            HStack(spacing: 6) {
                Text(album.title)
                    .font(.system(size: 12))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                if album.isExplicit { explicitBadge() }
            }
            .frame(width: 155, alignment: .leading)
            if let year = album.year {
                Text(String(year))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(Rectangle())
    }

    // MARK: Music Videos

    /// Page video shelf first (true titles/art, `?/music-video/` links that
    /// open Apple — video playback is out of scope), iTunes lookup behind.
    /// One of only two chevron'd sections. Settles on the closest card.
    private var videosSection: some View {
        Group {
            if !pageCards("Music Videos").isEmpty {
                sectionHeaderLink("Music Videos") {
                    AppleCardsSeeAllView(title: "Music Videos",
                                         artistName: artist.name,
                                         cards: pageCards("Music Videos"),
                                         style: .video)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(pageCards("Music Videos"), id: \.self) { card in
                            pageVideoCell(card)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            } else if !videos.isEmpty {
                sectionHeaderLink("Music Videos") {
                    // iTunes-backed videos, seen all: the card carries the year
                    // as its subtitle, exactly as the rail's `videoCard` draws
                    // it. Video playback is out of scope, so these still open
                    // Apple — the same place the rail's cards go.
                    AppleCardsSeeAllView(title: "Music Videos",
                                         artistName: artist.name,
                                         cards: videos.map {
                                             ApplePageCard(title: $0.title,
                                                           subtitle: $0.year.map(String.init),
                                                           artworkURL: $0.artworkURL,
                                                           url: $0.url)
                                         },
                                         style: .video)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(videos) { video in
                            videoCard(video)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    @ViewBuilder
    private func pageVideoCell(_ card: ApplePageCard) -> some View {
        let art = VStack(alignment: .leading, spacing: 4) {
            ArtworkView(url: card.artworkURL, size: 155)
                .frame(width: 155, height: 87)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 7))
            Text(card.title)
                .font(.system(size: 12))
                .foregroundStyle(.white)
                .lineLimit(1)
                .frame(width: 155, alignment: .leading)
            if let sub = card.subtitle {
                Text(sub)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .frame(width: 155, alignment: .leading)
            }
        }
        .contentShape(Rectangle())
        // Playable now: Apple's lookup hands out the whole video (see
        // `MusicVideoPlayer`), so the thumb plays it in the app's own player
        // instead of leaving for Apple Music. A card without an id still can't
        // be resolved, so it keeps the link.
        if let id = card.storeID {
            Button { Task { await MusicVideoPlayer.play(id: id) } } label: { art }
                .buttonStyle(.plain)
        } else {
            art
        }
    }

    @ViewBuilder
    private func videoCard(_ video: OnlineVideo) -> some View {
        let card = VStack(alignment: .leading, spacing: 4) {
            ArtworkView(url: video.artworkURL, size: 155)
                .frame(width: 155, height: 87)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 7))
            Text(video.title)
                .font(.system(size: 12))
                .foregroundStyle(.white)
                .lineLimit(1)
                .frame(width: 155, alignment: .leading)
            if let year = video.year {
                Text(String(year))
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(Rectangle())
        // Same as the page's own video cards: resolve and play in-app.
        Button { Task { await MusicVideoPlayer.play(id: video.videoID) } } label: { card }
            .buttonStyle(.plain)
    }

    // MARK: Similar Artists + About footer

    private var similarCards: [ApplePageCard] { pageCards("Similar Artists") }

    /// Circle-artist rail from the page's Similar Artists shelf. Taps push a
    /// fresh artist screen through the same view — no dead ends. Lives
    /// inside the footer after the fact rows, per the trace.
    private var similarSection: some View {
        Group {
            if !similarCards.isEmpty {
                sectionHeaderLink("Similar Artists") {
                    AppleCardsSeeAllView(title: "Similar Artists",
                                         artistName: artist.name,
                                         cards: similarCards,
                                         style: .circle)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 12) {
                        ForEach(similarCards, id: \.self) { card in
                            NavigationLink {
                                OnlineArtistView(artist: OnlineArtist(
                                    provider: .itunes,
                                    artistID: card.storeID ?? card.title,
                                    name: card.title,
                                    artworkURL: card.artworkURL,
                                    subtitle: "Artist"))
                            } label: {
                                VStack(alignment: .center, spacing: 8) {
                                    ArtworkView(url: card.artworkURL, size: 99)
                                        .clipShape(Circle())
                                    Text(card.title)
                                        .font(.system(size: 15))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                        .frame(width: 99)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 4)
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
            }
        }
    }

    /// Footer per the trace: About title + 3-line bio + MORE expander, then
    /// From / Born / Genre fact rows, then Similar Artists below. Born/From
    /// come from the ⓘ panel's own amp-api facts (`bornOrFormed`/`origin`),
    /// bio-opener parse behind that; the rows render whenever any of them
    /// has real data, bio or not.
    private var aboutFooter: some View {
        Group {
            if hasFooterContent {
                VStack(alignment: .leading, spacing: 8) {
                    if let bio = page?.bio, !bio.isEmpty {
                        HStack {
                            Text("About \(artist.name)")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundStyle(.white)
                            Spacer()
                            Button { showFullBio.toggle() } label: {
                                Text(showFullBio ? "LESS" : "MORE")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(ModSettings.themePink)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 26)
                        Text(bio)
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                            .lineLimit(showFullBio ? nil : 3)
                            .padding(.horizontal, 20)
                    } else {
                        // No bio: the fact rows open the footer, so they carry
                        // the top padding the About title normally provides.
                        Spacer().frame(height: 26)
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
                }
            }
        }
    }

    /// Footer renders when the page has a bio or any fact row to show.
    private var hasFooterContent: Bool {
        if let bio = page?.bio, !bio.isEmpty { return true }
        if page?.bornFacts.born != nil || page?.bornFacts.from != nil { return true }
        return topGenre != nil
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
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 12))
                .foregroundStyle(.tertiary)
            Text(value)
                .font(.system(size: 16))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    // MARK: - Loading & playback

    private func load() async {
        if songs.isEmpty, albums.isEmpty, videos.isEmpty, page == nil { isLoading = true }
        failure = nil
        do {
            let content = try await SearchService.shared.artistContent(for: artist) { apply($0) }
            apply(content)
            let hasShelves = !(content.page?.shelves.isEmpty ?? true)
            if songs.isEmpty, albums.isEmpty, videos.isEmpty, !hasShelves {
                failure = "Nothing found for this artist."
            }
        } catch {
            if songs.isEmpty, albums.isEmpty, videos.isEmpty, page == nil {
                failure = error.localizedDescription
            }
        }
        isLoading = false
    }

    private func apply(_ content: SearchService.ArtistContent) {
        songs = content.songs
        albums = content.albums
        videos = content.videos
        bannerURL = content.bannerURL
        page = content.page
        isLoading = false
        warmArtwork(content)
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
            if let cached = ArtistLogo.cachedFile(artistID: artist.artistID) {
                await MainActor.run { logoFile = cached }
                return
            }
            guard let template = apple.artistLogoTemplate else { return }
            let url = await ArtistLogo.fetchPNG(
                from: template,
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
        let key = Self.logoKey(file)
        if let hit = ImageStore.shared.image(key) {
            logoImage = hit
            return
        }
        let payload = await ImageStore.shared.load(key) {
            guard let image = UIImage(contentsOfFile: file.path) else { return nil }
            return ImageResult(ImagePayload(image), from: .disk)
        }
        guard !Task.isCancelled else { return }
        logoImage = payload?.image
    }

    private func play(_ song: MediaItem) {
        Task { try? await MusicBackend.shared.player.play(song, queue: songs) }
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
        var large: [URL?] = [banner, page?.backdropURL, page?.artistLogoTemplate,
                             page?.headerVideoPoster]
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
        medium.append(contentsOf: albums.map(\.artworkURL))
        medium.append(contentsOf: videos.map(\.artworkURL))

        // Both buckets at once: the deadline is a single 2.5 s window, not one
        // per bucket, so a slow rail can never delay the header.
        async let small = ArtworkCache.shared.prefetch(medium.compactMap { $0 },
                                                       pixels: ArtworkCache.pixels(for: 200))
        async let big = ArtworkCache.shared.prefetch(large.compactMap { $0 },
                                                     pixels: ArtworkCache.pixels(for: 400))
        _ = await (small, big)
    }

    private func playFirst() {
        guard let first = songs.first else { return }
        Task { try? await MusicBackend.shared.player.play(first, queue: songs) }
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
                endObserver = NotificationCenter.default.addObserver(
                    forName: .AVPlayerItemDidPlayToEndTime, object: item,
                    queue: .main) { _ in
                        p.seek(to: .zero)
                        p.play()
                    }
                player = p
                p.play()
            } else {
                player?.play()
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
}
