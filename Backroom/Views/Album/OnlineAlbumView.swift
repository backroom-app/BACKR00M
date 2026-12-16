import SwiftUI

/// An online album, opened from a Search result.
///
/// The traced `AlbumDetailView` is reused exactly as the local library uses it:
/// the fetched tracks go through the same `AlbumPresentation.makeAlbum`, so the
/// layout, numbering and metadata line are identical to a local album's. Only
/// the source of the tracks differs — these are catalog rows, so playback goes
/// through the full-length resolver the same way a search hit does.
struct OnlineAlbumView: View {
    @State private var album: OnlineAlbum
    private let deluxeExtras: [MediaItem]?

    init(album: OnlineAlbum, deluxeExtras: [MediaItem]? = nil) {
        _album = State(initialValue: album)
        self.deluxeExtras = deluxeExtras
    }

    private var allTracks: [MediaItem] {
        tracks.isEmpty ? [] : tracks + AlbumPresentation.canonicalOrder(deluxeExtras ?? [])
    }

    @ObservedObject private var player = MusicBackend.shared.player
    @State private var tracks: [MediaItem] = []
    /// Every track is in the library (as a row or a download). Drives
    /// the reference app's flow: + until added, then the download circle.
    @State private var inLibrary = false
    @State private var libraryAlbum: LocalAlbum?
    /// Nil while the tracklist has not been asked for yet; a non-nil value
    /// means "the list is settled" (success or failure).
    @State private var status: LoadStatus = .pending
    @State private var foundArtistID: String?

    private var artistID: String? { album.artistID ?? foundArtistID }
    @Environment(\.albumVersionsShown) private var shownVersions
    private var versionPartners: [OnlineAlbum] { shownVersions.filter { $0.id != album.id } }

    /// The album's fetch state, kept separate from `tracks` on purpose.
    ///
    /// The view paints from the album row we were handed — title, artist,
    /// artwork, year, explicit badge — and those are all we have on first
    /// paint. Only the SONG NAMES are missing, so the page shows immediately
    /// with its header, its track count, and the rows filling in as the
    /// provider answers. The old `isLoading` bool forced a full-screen
    /// spinner first, which made an album open feel like a network request
    /// even when the cover was already on screen.
    private enum LoadStatus: Equatable {
        case pending
        case loaded
        case failed(String)
    }

    /// The iTunes catalog's own header line + editorial notes, when the amp-api answers.
    @State private var facts: AppleSearchSuggestions.AlbumFacts?
    private var cachedFacts: AppleSearchSuggestions.AlbumFacts? {
        facts ?? AlbumFactsStore.facts(title: album.title, artist: album.artistName)
    }

    private var displayAlbum: Album {
        var display = AlbumPresentation.makeAlbum(
            title: album.title,
            // Prefer the album row's own artist: the fetched tracks
            // may credit a per-track featured artist, and the album
            // header should name the album's artist.
            artists: album.artistName,
            artworkURL: cachedFacts?.artworkURL.flatMap(URL.init(string:)) ?? album.artworkURL ?? Covers.listCover(tracks),
            tracks: tracks,
            deluxeExtras: tracks.isEmpty ? [] : deluxeExtras ?? [],
            // While the tracklist loads, keep the row count honest
            // to what the album says it has (search payloads carry
            // it) instead of dropping the rows entirely.
            placeholderCount: album.trackCount,
            fallbackGenreYear: cachedFacts?.headerLine
        )
        display.description = cachedFacts?.notes
        return display
    }

    private func refreshInLibrary() {
        let held = LibraryState.shared.libraryAlbum(holding: tracks)
        inLibrary = held.inLibrary
        libraryAlbum = held.album
        guard held.inLibrary else { return }
        TouchLog.log("online album \(album.title) in library, library page found=\(libraryAlbum != nil)")
    }

    private var menuActions: [AlbumMenuAction] {
        guard !tracks.isEmpty else { return [] }
        var actions: [AlbumMenuAction] = []
        if !inLibrary {
            actions.append(AlbumMenuAction(title: "Add to Library", icon: "plus.square") {
                LibraryState.shared.apply(.addedToLibrary(allTracks))
            })
        }
        actions.append(AlbumMenuAction(title: "Download Offline", icon: DownloadMenuSymbol.name) {
            let items = allTracks
            let title = album.title
            Task { await AlbumDownloads.download(items, label: title) }
        })
        actions.append(AlbumMenuAction(title: "Add to Playlist…", icon: "text.badge.plus") {
            AddToPlaylist.present(allTracks)
        })
        return actions
    }

    var body: some View {
        // `.pending` no longer means "spinner": it means "the header is ready,
        // the tracklist is still in flight" (see the row-level placeholder).
        Group {
            if let libraryAlbum, deluxeExtras != nil {
                AlbumVersionsPage(album: libraryAlbum)
            } else if let libraryAlbum {
                LocalAlbumView(album: libraryAlbum)
            } else if case .failed(let message) = status {
                ContentUnavailableView("Album unavailable",
                                       icon: "exclamationmark.triangle",
                                       description: Text(message))
            } else {
                AlbumDetailView(
                    album: displayAlbum,
                    artistTarget: { name in
                        AlbumArtistTarget.resolve(tapped: name,
                                                  credits: ArtistCredits.names(album.artistName),
                                                  artistID: artistID) { inLibrary in
                            LibraryState.shared.artists()
                                .contains { $0.name.caseInsensitiveCompare(inLibrary) == .orderedSame }
                        }
                    },
                    onPlay: { start(shuffled: false) },
                    onShuffle: { start(shuffled: true) },
                    onSelectSong: { index in play(at: index) },
                    menuActions: menuActions,
                    onAddSongToPlaylist: { song in
                        guard let track = allTracks.first(where: { $0.id == song.sourceID }) else { return }
                        AddToPlaylist.present([track])
                    },
                    onDownloadSong: { song in
                        guard let track = allTracks.first(where: { $0.id == song.sourceID }) else { return }
                        Task { await AlbumDownloads.downloadSong(track) }
                    },
                    activeSourceID: player.currentTrack?.id,
                    activeIsPlaying: player.isPlaying,
                    onDownloadAlbum: inLibrary ? {
                        let items = allTracks
                        let title = album.title
                        let partners = versionPartners
                        Task {
                            let all = await items + OnlineAlbumVersionsPage.tracks(of: partners)
                            await AlbumDownloads.download(all, label: title)
                        }
                    } : nil,
                    onCancelAlbumDownload: {
                        AlbumDownloads.cancel(allTracks)
                        let partners = versionPartners
                        Task { AlbumDownloads.cancel(await OnlineAlbumVersionsPage.tracks(of: partners)) }
                    },
                    onAddAlbumToLibrary: inLibrary ? nil : {
                        LibraryState.shared.apply(.addedToLibrary(allTracks))
                        let partners = versionPartners
                        Task { LibraryState.shared.apply(.addedToLibrary(await OnlineAlbumVersionsPage.tracks(of: partners))) }
                    },
                    onShareAlbum: {
                        ShareKit.present([sharePayload])
                    },
                )
            }
        }
        // No title in the toolbar: the album name is already the header, and
        // a second copy in the bar is not what the reference app shows. The
        // inline mode stays, so the back chevron keeps its bar.
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .task { await load() }
        .onChange(of: tracks) {
            refreshInLibrary()
            LibraryState.shared.apply(.remember(allTracks))
        }
        .onChange(of: LibraryState.shared.contentVersion) { refreshInLibrary() }
        .task {
            // amp-api ids are the catalog's collection ids, i.e. the iTunes provider's.
            guard album.provider == .itunes, AlbumFactsStore.needsFetch(title: album.title, artist: album.artistName) else { return }
            guard let fetched = await AppleSearchSuggestions.shared.albumFacts(albumID: album.albumID),
                  !Task.isCancelled else { return }
            facts = fetched
            AlbumFactsStore.save(fetched, title: album.title, artist: album.artistName)
        }
    }

    private func load() async {
        // Don't refetch a list we already hold: `task` re-runs on identity
        // changes (and NavigationLink can re-evaluate it) and one request
        // per open is the point.
        guard tracks.isEmpty, status != .loaded else { return }
        status = .pending
        do {
            let list = try await SearchService.shared.trackList(for: album)
            let fetched = list.tracks
            TouchLog.log("online album tracks landed \(album.title) id=\(album.albumID) art=\(album.artworkURL?.lastPathComponent ?? "nil") first=\(fetched.first?.albumTitle ?? "nil")")
            // ONE canonical order everywhere (disc → track# → title,
            // unnumbered last): this array feeds both makeAlbum's display AND
            // play(at:)'s index, so the two can never disagree. The old
            // inline sort differed on unnumbered rows (it put them FIRST),
            // which would have desynced row taps from the displayed order.
            let ordered = AlbumPresentation.canonicalOrder(fetched)
            await MainActor.run {
                if album.artistID == nil { foundArtistID = list.artistID }
                tracks = ordered
                status = ordered.isEmpty
                    ? .failed("This album has no playable tracks.")
                    : .loaded
            }
        } catch {
            await MainActor.run {
                if let text = ErrorNotice.text(error) { status = .failed(text) }
            }
        }
    }

    private func start(shuffled: Bool) {
        StartPlayback.album(allTracks, shuffled: shuffled)
    }

    private func play(at index: Int) {
        let plan = SongVideoChoice.shared.queue(allTracks, tapped: index)
        guard let start = plan.tapped, plan.items.indices.contains(start) else { return }
        StartPlayback.song(plan.items[start], in: plan.items)
    }

    /// Share payload: the vendor's own album URL when the provider maps to
    /// one, else a "Title — Artist" text card. `any Sendable` (not `Any`) so
    /// handing it to ShareKit's activity sheet survives Swift 6's data-race
    /// check — both shapes are URL/String underneath.
    private var sharePayload: any Sendable {
        switch album.provider {
        case .itunes:
            if let url = URL(string: "https://music.apple.com/us/album/\(album.albumID)") {
                return url
            }
        default:
            break
        }
        return ShareText.card(album.title, album.artistName)
    }
}

struct OnlineAlbumVersionsPage: View {
    let album: OnlineAlbum
    @State private var deluxeExtras: [MediaItem]?

    var body: some View {
        let versions = album.versions.flatMap { $0.count > 1 ? $0 : nil } ?? [album]
        Group {
            if let deluxeExtras, versions.count == 2 {
                OnlineAlbumView(album: versions[0], deluxeExtras: deluxeExtras)
            } else {
                ShelfPager(AlbumShelf(versions.map(ShelfItem.album), opening: album.id, by: \.id)
                           ?? AlbumShelf([.album(album)], at: 0),
                           arrows: false)
                    .environment(\.albumVersionsShown, versions.count > 1 ? versions : [])
            }
        }
        .task(id: versions.map(\.id)) {
            guard versions.count == 2,
                  let standard = try? await SearchService.shared.tracks(for: versions[0]),
                  let deluxe = try? await SearchService.shared.tracks(for: versions[1]),
                  !Task.isCancelled,
                  case .oneAlbum(let extras) = AlbumVersions.catalogFold(standard: standard, deluxe: deluxe) else { return }
            let keep = Set(extras)
            deluxeExtras = deluxe.filter { keep.contains($0.id) }
        }
    }

    static func tracks(of versions: [OnlineAlbum]) async -> [MediaItem] {
        var all: [MediaItem] = []
        for version in versions {
            if let fetched = try? await SearchService.shared.tracks(for: version) { all += fetched }
        }
        return all
    }
}

enum ShelfItem: Identifiable, Equatable {
    case album(OnlineAlbum)
    case playlist(OnlinePlaylist)
    case library(LocalAlbum)

    var id: String {
        switch self {
        case .album(let album): album.id
        case .playlist(let playlist): "playlist.\(playlist.id)"
        case .library(let album): "library.\(album.id)"
        }
    }

    var artworkURL: URL? {
        switch self {
        case .album(let album): album.artworkURL
        case .playlist(let playlist): playlist.artworkURL
        case .library(let album): album.artworkURL
        }
    }

    static func shelf(_ items: [ShelfItem]) -> [ShelfItem] {
        AlbumShelfOrder.releases(items.map(\.plain), id: \.id) { [$0] }
    }

    var plain: ShelfItem {
        guard case .album(var album) = self else { return self }
        album.versions = nil
        return .album(album)
    }
}

struct ShelfPager: View {
    let items: [ShelfItem]
    let arrows: Bool
    @State private var page: Int
    @State private var neighborsReady = false

    init(_ shelf: AlbumShelf<ShelfItem>, arrows: Bool) {
        items = shelf.entries
        self.arrows = arrows
        _page = State(initialValue: shelf.index)
    }

    static func opening(_ item: ShelfItem, in items: [ShelfItem]) -> ShelfPager {
        let shelf = ShelfItem.shelf(items)
        return ShelfPager(AlbumShelf(shelf, opening: item.plain.id, by: \.id) ?? AlbumShelf([item], at: 0),
                          arrows: true)
    }

    var body: some View {
        if items.count > 1 {
            SwipePager(count: items.count, page: $page, cards: true,
                       background: { AnyView(AlbumBackdrop(url: items[$0].artworkURL)) },
                       onProgress: { if $0.neighbor != nil, !neighborsReady { neighborsReady = true } }) { index in
                if index == page || neighborsReady {
                    ShelfItemPage(item: items[index])
                        .environment(\.pagerArrows, arrows ? PagerArrows.at(index, count: items.count) : PagerArrows.none)
                } else {
                    Color.clear
                }
            }
            .background(TransitionEndProbe { neighborsReady = true })
        } else if let only = items.first {
            ShelfItemPage(item: only)
        }
    }
}

private struct ShelfItemPage: View {
    let item: ShelfItem

    var body: some View {
        switch item {
        case .album(let album): OnlineAlbumView(album: album)
        case .playlist(let playlist): OnlinePlaylistView(playlist: playlist)
        case .library(let album): LocalAlbumView(album: album)
        }
    }
}

extension OnlineAlbum {
    static func releases(_ albums: [OnlineAlbum]) -> [OnlineAlbum] {
        let released = AlbumShelfOrder.releases(albums, id: \.id) { album in
            (album.versions.flatMap { $0.count > 1 ? $0 : nil } ?? [album]).map { version in
                var plain = version
                plain.versions = nil
                return plain
            }
        }
        return AlbumShelfOrder.oneEach(released, keeping: Set(albums.map(\.id)), id: \.id,
                                       name: { CatalogMerge.folded($0.title).lowercased() },
                                       isExplicit: \.isExplicit)
    }
}

extension EnvironmentValues {
    @Entry var albumVersionsShown: [OnlineAlbum] = []
    @Entry var pagerArrows = PagerArrows.none
}
