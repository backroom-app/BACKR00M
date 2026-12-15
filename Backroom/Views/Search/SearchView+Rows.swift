import LNPopupController
import SwiftUI
import TipKit

extension SearchView {
    func addToPlaylistButton(_ items: [MediaItem]) -> some View {
        Button {
            AddToPlaylist.present(items)
        } label: {
            Label("Add to Playlist…", icon: "text.badge.plus")
        }
    }

    /// One suggestion row: magnifier, term, 52 pt tall so the list's own
    /// separator lands on the row boundary the trace draws it on.
    func suggestionRow(_ term: String) -> some View {
        Button {
            // A tapped suggestion is a SEARCH, not a text edit.
            // Setting `query` alone only moves the text into the field: while
            // the search field is first responder, SwiftUI's searchable just
            // updates its value, so nothing re-runs and the user is left
            // pressing Return to make anything happen. Copy AND commit.
            //
            // The keyboard is deliberately NOT dismissed: the reference app keeps
            // the field focused when a suggestion is tapped, and dropping it
            // here slammed the keyboard shut on every tap.
            press {
                query = term
                catalog.search(term)
                rememberSearch(term)
            }
        } label: {
            HStack(spacing: Design.Search.rowIconGap) {
                Image(icon: "magnifyingglass")
                    .font(.system(size: Design.Search.searchIconSize, weight: .regular))
                    .foregroundStyle(.secondary)
                    .frame(width: Design.Search.searchIconWidth)
                    // Net +6 px right of its original spot: 11 px left as asked,
                    // 12 px right, then 5 px right more.
                    .offset(x: 6.0 / 3)
                highlighted(term)
                    // 17 pt: the trace's "music videos" runs 97 pt wide from
                    // x=45.7; 19 pt drew it 109 pt.
                    .font(.system(size: Design.TextSize.body))
                    .lineLimit(1)
                    // 3 px left, independent of the icon's 11.
                    .offset(x: -3.0 / 3)
                Spacer(minLength: 0)
            }
            .frame(height: Design.Search.suggestionRowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Without this a plain list insets the separator to the row's text
        // (x=45.3 here); the trace's dividers start at the row's own leading
        // inset, x=20.
        .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
    }

    /// 3-dot menu for album rows (search + ranked): the row body opens the
    /// album, so the menu is Add to Library / Download / Share — the same
    /// catalog-spec strip as song rows. Track fetches happen inside each
    /// action (user-initiated, infrequent); album rows carry no tracks.
    private func albumDotsMenu(_ album: OnlineAlbum) -> some View {
        NativeDotsMenu(
            hasAlbum: false,
            onPlay: {},
            onGoToAlbum: {},
            onAddToPlaylist: {},
            addToLibrary: {
                Task {
                    guard let tracks = try? await SearchService.shared.tracks(for: album) else { return }
                    LibraryState.shared.apply(.addedToLibrary(tracks))
                }
            },
            downloadOffline: {
                Task {
                    guard let tracks = try? await SearchService.shared.tracks(for: album) else { return }
                    await AlbumDownloads.download(tracks, label: album.title)
                }
            },
            shareItems: { [ShareText.card(album.title, album.artistName)] }
        )
        .frame(width: Design.Control.small, height: Design.Control.tap)
    }

    /// One row of the unified list.
    @ViewBuilder
    func rowView(_ row: SearchService.SearchRow, shown: [String: SongShown]) -> some View {
        switch row {
        case .song(let song):
            // Sibling tap zones, never nested: the body plays, the dots open
            // their menu (or play, for singles). A Menu inside a Button label
            // never opens reliably — the parent swallows the tap — so the
            // dots sit beside the play button. Same 56 art, 15.0/12.6 type
            // and 76 pt pitch as featureRow via the shared featureTexts.
            HStack(spacing: Design.Space.l) {
                Button { press { playCatalog(song, queue: playableSongs) } } label: {
                    HStack(spacing: Design.Space.l) {
                        ArtworkView(url: song.artworkURL, size: 56)
                            .songLoading(song.id)
                        featureTexts(title: song.title,
                                     subtitle: kindSubtitle("Song", artist: song.artistName),
                                     shown: shown[song.id] ?? LibraryState.shared.shown(song))
                    }
                }
                .buttonStyle(.plain)
                Spacer(minLength: 8)
                // MENU OVERHAUL: search rows follow the catalog spec —
                // [Add to Library | Share] strip, then Go to Album. Add to
                // Library persists the row to the metadata DB (idempotent);
                // the library rescan keeps catalog rows (see planScan).
                NativeDotsMenu(
                    hasAlbum: albumForSong(song) != nil,
                    onPlay: {},
                    onGoToAlbum: {
                        if let album = albumForSong(song) { openOnline(album, zoomID: album.id) }
                    },
                    onAddToPlaylist: {},
                    addToLibrary: { LibraryState.shared.apply(.addedToLibrary([song])) },
                    downloadOffline: { Task { await AlbumDownloads.downloadSong(song) } },
                    shareItems: { ShareKit.items(for: song) },
                    shareSong: song
                )
                .frame(width: Design.Control.small, height: Design.Control.tap)
            }
            .padding(.vertical, Design.Space.ml)
            .alignmentGuide(.listRowSeparatorLeading) { _ in 0 }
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
            HStack(spacing: Design.Space.l) {
                Button { press { openOnline(album, zoomID: "album:\(album.id)") } } label: {
                    featureRow(artworkURL: album.artworkURL,
                               title: album.title,
                               subtitle: albumRowSubtitle(album),
                               isExplicit: album.isExplicit,
                               zoomID: "album:\(album.id)") {
                        chevron()
                    }
                }
                .buttonStyle(.plain)
                albumDotsMenu(album)
            }

        case .ranked(let item) where item.kind == "album":
            // Albums lead somewhere, so they get the chevron whichever surface
            // found them — the store's ranked list or the album search.
            // Same sibling dots menu as plain album rows.
            HStack(spacing: Design.Space.l) {
                Button { press { openOnline(catalog.album(for: item), zoomID: "ranked:\(item.id)") } } label: {
                    featureRow(artworkURL: item.artworkURL,
                               title: item.title,
                               subtitle: item.subtitle,
                               isExplicit: item.isExplicit,
                               zoomID: "ranked:\(item.id)") {
                        chevron()
                    }
                }
                .buttonStyle(.plain)
                albumDotsMenu(catalog.album(for: item))
            }

        case .ranked(let item) where item.kind == "artist":
            Button { press { openOnlineArtist(item) } } label: {
                featureRow(artworkURL: item.artworkURL,
                           title: item.title,
                           subtitle: item.subtitle,
                           isArtist: true) {
                    chevron()
                }
            }
            .buttonStyle(.plain)
            .contextMenu { ArtistMenu(name: item.title, from: .search) }
            .plainMenuTint()

        case .ranked(let item) where item.kind == "playlist":
            Button { press { openOnlinePlaylist(item) } } label: {
                featureRow(artworkURL: item.artworkURL,
                           title: item.title,
                           subtitle: item.subtitle,
                           isExplicit: item.isExplicit,
                           zoomID: "ranked:\(item.id)") {
                    chevron()
                }
            }
            .buttonStyle(.plain)

        case .ranked(let item):
            // Leftover kinds (music videos): the store ranked them and we can
            // describe them, but we cannot play them. White 3-dot, fixed at
            // the trailing edge, offering the store page rather than a dead end.
            featureRow(artworkURL: item.artworkURL,
                       title: item.title,
                       subtitle: item.subtitle) {
                rowMenu {
                    if let url = item.url, AddressCheck.isAppleMusicPage(url) {
                        Link(destination: url) {
                            Label("Open in Apple Music", icon: "arrow.up.right.square")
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
        Image(icon: "ellipsis")
            .foregroundStyle(.white)
            .frame(width: Design.Control.small, height: Design.Control.tap)
            .contentShape(Rectangle())
    }

    /// Reference-app kind subtitle: "Song · Kanye West", "Album · Playboi Carti".
    /// The row says what the hit *is*, not just who made it.
    func kindSubtitle(_ kind: String, artist: String) -> String {
        artist.isEmpty ? kind : "\(kind) · \(artist)"
    }

    /// Query highlight: the letters typed so far render full white, the rest
    /// at 50% — the reference app's search-result treatment. Every match lights up, not
    /// just the first; with no query (or no match) the text keeps `base`.
    func highlighted(_ text: String, base: Color = .white) -> Text {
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
        catalog.songAlbums[song.id]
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
}
