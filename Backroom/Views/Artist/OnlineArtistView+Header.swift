import SwiftUI

extension OnlineArtistView {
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
    var header: some View {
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
    func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: Design.TextSize.title2, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, Design.Page.side)
            .padding(.top, Design.Page.sectionTop)
    }

    @ViewBuilder
    func shelfTitle(_ text: String, seeAll: ArtistPage?) -> some View {
        if let seeAll {
            sectionHeaderLink(text) { LocalArtistCatalogView(artistName: artist.name, start: seeAll, apple: appleReleases) }
        } else {
            sectionHeader(text)
        }
    }

    /// Section header with the trace's chevron, and somewhere to go: the same
    /// title, the same 8 pt gap to a 14 pt semibold chevron, wrapped in a
    /// `NavigationLink` instead of a dead tap.
    func sectionHeaderLink<Destination: View>(_ text: String,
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

    func sectionHeaderButton(_ text: String, turned: Bool, action: @escaping () -> Void) -> some View {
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
}
