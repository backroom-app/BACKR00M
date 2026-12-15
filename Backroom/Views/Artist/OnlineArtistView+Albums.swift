import SwiftUI

extension OnlineArtistView {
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
    func shelfSection(_ shelf: ArtistShelf) -> some View {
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

    var appleReleases: ArtistAppleReleases {
        let pageAlbums = albumCards.compactMap { album(for: $0) }
        let pageSingles = singleCards.compactMap { album(for: $0) }
        return ArtistAppleReleases(albums: pageAlbums.isEmpty ? OnlineAlbum.releases(fullLengths) : pageAlbums,
                                   singles: pageSingles.isEmpty ? OnlineAlbum.releases(singlesEPs) : pageSingles,
                                   featured: pageCards("Appears On").compactMap { album(for: $0) })
    }

    var hasLibrary: Bool {
        !(library?.sections.isEmpty ?? true)
    }

    var canPlay: Bool {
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
}
