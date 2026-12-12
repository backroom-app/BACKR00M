import SwiftUI

struct LibrarySectionHeader<Destination: View>: View {
    let title: String
    private let destination: (() -> Destination)?
    private let onAdd: (() -> Void)?

    init(title: String, @ViewBuilder destination: @escaping () -> Destination) {
        self.title = title
        self.destination = destination
        onAdd = nil
    }

    fileprivate init(title: String, adding: (() -> Void)?) {
        self.title = title
        destination = nil
        onAdd = adding
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            if let destination {
                NavigationLink { destination() } label: { titleText }
                    .buttonStyle(.plain)
            } else {
                titleText
            }
            Spacer(minLength: 8)
            if let onAdd {
                Button(action: onAdd) { glyph("plus") }
                    .buttonStyle(.plain)
                    .accessibilityLabel("New Playlist")
            } else if let destination {
                NavigationLink { destination() } label: { glyph("chevron.right") }
                    .buttonStyle(.plain)
                    .accessibilityLabel("See All")
            }
        }
        .padding(.horizontal, Design.Page.side)
        .padding(.top, Design.Page.sectionTop)
        .padding(.bottom, Design.Space.ml)
    }

    private var titleText: some View {
        Text(title)
            .font(.title2.bold())
            .foregroundStyle(.white)
    }

    private func glyph(_ name: String) -> some View {
        Image(icon: name)
            .font(.title3.weight(.semibold))
            .foregroundStyle(Palette.secondaryText)
            .frame(minWidth: Design.Control.tap, alignment: .trailing)
            .contentShape(Rectangle())
    }
}

extension LibrarySectionHeader where Destination == EmptyView {
    init(title: String) {
        self.init(title: title, adding: nil)
    }

    init(title: String, onAdd: @escaping () -> Void) {
        self.init(title: title, adding: onAdd)
    }
}

enum LibraryHomeShelf {
    static let gridItems = 9
    static let songItems = 12
    static let pinColumns = 4
}

struct LibraryPinnedEntry: Identifiable {
    enum Item {
        case album(LocalAlbum)
        case playlist(String)
        case artist(String)
    }

    let pin: LibraryPin
    let item: Item
    var id: String { pin.id }
}

struct LibraryHome: View {
    let editing: Bool
    let zoomGrid: AlbumZoomGrid
    let onAddToPlaylist: ([MediaItem]) -> Void
    let onDelete: (LocalAlbum) -> Void

    @ObservedObject private var pins = LibraryPins.shared
    private let state = LibraryState.shared
    private let player = MusicBackend.shared.player
    @State private var dropTargeted = false

    private var pinnedEntries: [LibraryPinnedEntry] {
        let artists = Set(LibraryListsMemo.shared.artists(state).map(\.name))
        return pins.pins.compactMap { pin in
            switch pin.kind {
            case .album:
                return state.albums[pin.key].map { LibraryPinnedEntry(pin: pin, item: .album($0)) }
            case .playlist:
                return state.playlistNames[pin.key] == nil ? nil : LibraryPinnedEntry(pin: pin, item: .playlist(pin.key))
            case .artist:
                return artists.contains(pin.key) ? LibraryPinnedEntry(pin: pin, item: .artist(pin.key)) : nil
            }
        }
    }

    private struct Shelves {
        let playlistsHeader: LibraryHomeShelves.PlaylistsHeader
        let playlists: [String]
        let albums: [LocalAlbum]
        let artists: [String]
        let songs: [MediaItem]
    }

    private func shelves(_ pinned: [LibraryPinnedEntry]) -> Shelves {
        let memo = LibraryListsMemo.shared
        let lookup = memo.artistLookup(state)
        var rule = LibraryHomeShelves(pins: pinned.map(\.pin), pinnedSongs: pinned.map { songIDs($0, lookup) })
        let playlists = rule.playlists(state.playlistIDs, limit: LibraryHomeShelf.gridItems)
        let albums = rule.pick(memo.recentAlbums(state).lazy.map {
            LibraryHomeShelves.Entry(key: $0.id, songs: $0.tracks.map(\.id), value: $0)
        }, pinnedAs: .album, limit: LibraryHomeShelf.gridItems)
        let artists = rule.pick(memo.artists(state).lazy.map {
            LibraryHomeShelves.Entry(key: $0.name, songs: lookup.songs(named: $0.name).map(\.id), value: $0.name)
        }, pinnedAs: .artist, limit: LibraryHomeShelves.artistItems)
        let songs = rule.pick(memo.recentSongs(state).lazy.map {
            LibraryHomeShelves.Entry(key: $0.id, songs: [$0.id], value: $0)
        }, pinnedAs: nil, limit: LibraryHomeShelf.songItems)
        return Shelves(playlistsHeader: playlists.header, playlists: playlists.ids,
                       albums: albums, artists: artists, songs: songs)
    }

    private func songIDs(_ entry: LibraryPinnedEntry, _ lookup: LibraryArtistLookup) -> [String] {
        switch entry.item {
        case .album(let album): album.tracks.map(\.id)
        case .artist(let name): lookup.songs(named: name).map(\.id)
        case .playlist: []
        }
    }

    var body: some View {
        let pinned = pinnedEntries
        let lists = shelves(pinned)
        let shown = LibraryHomeShelves.home(recentlyAdded: LibraryListsMemo.shared.recentAlbums(state).count)
        VStack(alignment: .leading, spacing: 0) {
            if !pinned.isEmpty || editing {
                pinnedSection(pinned)
            }
            playlistsSection(lists.playlistsHeader, lists.playlists)
            recentSection(lists.albums)
            if shown.contains(.artists) { artistsSection(lists.artists) }
            if shown.contains(.songs) { songsSection(lists.songs) }
        }
    }

    private func pinnedSection(_ pinned: [LibraryPinnedEntry]) -> some View {
        let side = TileGrid.side(columns: LibraryHomeShelf.pinColumns)
        return VStack(alignment: .leading, spacing: 0) {
            if editing {
                if !pinned.isEmpty {
                    ReorderGrid(items: pinned, columns: TileGrid.columns(LibraryHomeShelf.pinColumns), spacing: TileGrid.rowGap,
                                onReorder: { pins.reorder($0) }) { entry in
                        pinTile(entry, side: side)
                            .background(Color.black)
                    }
                    .padding(.horizontal, TileGrid.inset)
                }
                if pins.canPin {
                    pinDropBox
                }
            } else {
                TileGridView(columns: LibraryHomeShelf.pinColumns) {
                    ForEach(pinned) { entry in
                        PinnedTile(entry: entry, side: side, zoomGrid: zoomGrid,
                                   onAddToPlaylist: onAddToPlaylist, onDelete: onDelete)
                    }
                }
            }
        }
    }

    private var pinDropBox: some View {
        let shape = RoundedRectangle(cornerRadius: Picture.corner(TileGrid.side()) * 2, style: .continuous)
        return Text(pins.pins.isEmpty ? "Drag albums, playlists or artists here to pin them" : "Drag here to pin. Up to \(LibraryPinList.limit).")
            .font(.footnote)
            .foregroundStyle(dropTargeted ? Color.white : Palette.secondaryText)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: TileGrid.side(columns: LibraryHomeShelf.pinColumns))
            .background(shape.fill(dropTargeted ? ModSettings.accent.opacity(0.25) : Color.clear))
            .overlay(shape.strokeBorder(dropTargeted ? ModSettings.accent : Palette.secondaryText.opacity(0.5),
                                        style: StrokeStyle(lineWidth: 1.5, dash: [5, 4])))
            .contentShape(shape)
            .padding(.horizontal, TileGrid.inset)
            .padding(.top, pins.pins.isEmpty ? 0 : TileGrid.rowGap)
            .dropDestination(for: String.self) { payloads, _ in
                TouchLog.log("library pins drop \(payloads)")
                return pins.drop(payloads)
            } isTargeted: { now in
                if now != dropTargeted { TouchLog.log("library pins drop box \(now ? "entered" : "left")") }
                withAnimation(.easeOut(duration: 0.15)) { dropTargeted = now }
            }
            .animation(.easeOut(duration: 0.15), value: dropTargeted)
    }

    @ViewBuilder
    private func pinTile(_ entry: LibraryPinnedEntry, side: CGFloat) -> some View {
        switch entry.item {
        case .album(let album): LibraryAlbumTile(album: album, side: side, zoom: nil, titleOnly: true)
        case .playlist(let id): LibraryPlaylistTile(id: id, side: side, titleOnly: true)
        case .artist(let name): LibraryArtistTile(name: name, side: side)
        }
    }

    private func pinDrag<V: View>(_ view: V, _ pin: LibraryPin) -> some View {
        view.draggable(pin.id) {
            Text(pin.key)
                .padding(Design.Space.m)
                .onAppear { TouchLog.log("library pins drag began \(pin.id)") }
        }
    }

    private func albumTile(_ album: LocalAlbum, side: CGFloat, zoom: AlbumZoomGrid?, titleOnly: Bool = false) -> some View {
        LibraryAlbumTile(album: album, side: side, zoom: zoom, titleOnly: titleOnly)
            .contentShape(.contextMenuPreview, Rectangle())
            .contextMenu { LocalAlbumMenu(album: album, onAddToPlaylist: onAddToPlaylist, onDelete: onDelete) }
            .plainMenuTint()
    }

    private func playlistLink(_ id: String, side: CGFloat, titleOnly: Bool = false) -> some View {
        NavigationLink { PlaylistDetailView(playlistID: UUID(uuidString: id) ?? UUID()) } label: {
            LibraryPlaylistTile(id: id, side: side, titleOnly: titleOnly)
        }
        .buttonStyle(.plain)
        .contextMenu { PlaylistMenu(id: id) }
        .plainMenuTint()
    }

    private func artistLink(_ name: String, side: CGFloat) -> some View {
        NavigationLink { ArtistPageView(name: name) } label: {
            ArtistPhotoView(name: name, size: side)
                .accessibilityLabel(name)
        }
        .buttonStyle(.plain)
        .contextMenu { ArtistMenu(name: name) }
        .plainMenuTint()
    }

    @ViewBuilder
    private func playlistsSection(_ header: LibraryHomeShelves.PlaylistsHeader, _ ids: [String]) -> some View {
        let side = TileGrid.side()
        switch header {
        case .add:
            LibrarySectionHeader(title: "Playlists", onAdd: { AddToPlaylist.presentNew() })
        case .seeAll:
            LibrarySectionHeader(title: "Playlists") { PlaylistsView() }
        }
        TileGridView {
            ForEach(ids, id: \.self) { id in
                if id == LibraryHomeShelves.favorites {
                    favoritesLink(side: side)
                } else {
                    pinDrag(playlistLink(id, side: side), LibraryPin(kind: .playlist, key: id))
                }
            }
        }
    }

    private func favoritesLink(side: CGFloat) -> some View {
        NavigationLink { FavoritesView() } label: {
            LibraryFavoritesTile(side: side)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func recentSection(_ albums: [LocalAlbum]) -> some View {
        let side = TileGrid.side()
        if !albums.isEmpty {
            LibrarySectionHeader(title: "Recently Added") { LibraryAlbumsView() }
            TileGridView {
                ForEach(albums) { album in
                    pinDrag(albumTile(album, side: side, zoom: editing ? nil : zoomGrid), LibraryPin(kind: .album, key: album.id))
                }
            }
        }
    }

    @ViewBuilder
    private func artistsSection(_ names: [String]) -> some View {
        let side = TileGrid.side(columns: LibraryHomeShelves.artistColumns)
        if !names.isEmpty {
            LibrarySectionHeader(title: "Artists") { LibraryArtistsView() }
            TileGridView(columns: LibraryHomeShelves.artistColumns, labels: false) {
                ForEach(names, id: \.self) { name in
                    pinDrag(artistLink(name, side: side), LibraryPin(kind: .artist, key: name))
                }
            }
        }
    }

    @ViewBuilder
    private func songsSection(_ songs: [MediaItem]) -> some View {
        if !songs.isEmpty {
            LibrarySectionHeader(title: "Songs") { LibrarySongsView() }
            let shown = Dictionary(state.shown(songs).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
            SongPages(items: songs) { song in
                Button {
                    let queue = LibraryListsMemo.shared.recentSongs(state)
                    StartPlayback.song(song, in: queue)
                } label: {
                    LibrarySongRow(song: song, shown: shown[song.id] ?? state.shown(song))
                }
                .buttonStyle(.plain)
                .songMenu(song)
            }
        }
    }
}

struct PinnedTile: View {
    let entry: LibraryPinnedEntry
    let side: CGFloat
    let zoomGrid: AlbumZoomGrid
    let onAddToPlaylist: ([MediaItem]) -> Void
    let onDelete: (LocalAlbum) -> Void

    @ObservedObject private var player = MusicBackend.shared.player
    @State private var opened = false
    private let state = LibraryState.shared

    private var songs: [MediaItem] {
        switch entry.item {
        case .album(let album): album.tracks
        case .playlist(let id): state.playlistSongs(id)
        case .artist(let name): LibraryListsMemo.shared.artistLookup(state).songs(named: name)
        }
    }

    private var nowPlaying: Bool? {
        guard let current = state.nowPlaying, songs.contains(where: { $0.id == current.id }) else { return nil }
        switch state.shown(current).playback {
        case .idle: return nil
        case .paused: return false
        case .playing: return true
        case .loading(let showsPlaying): return showsPlaying
        }
    }

    private func tapped() {
        guard nowPlaying == nil else {
            open()
            return
        }
        StartPlayback.album(songs, shuffled: false)
    }

    private func open() {
        if case .album(let album) = entry.item {
            zoomGrid.open(album)
        } else {
            opened = true
        }
    }

    var body: some View {
        tile
            .contentShape(Rectangle())
            .onTapGesture { tapped() }
            .contextMenu { menu }
            .plainMenuTint()
            .navigationDestination(isPresented: $opened) { destination }
    }

    @ViewBuilder
    private var tile: some View {
        switch entry.item {
        case .album(let album):
            LibraryAlbumTile(album: album, side: side, zoom: zoomGrid, titleOnly: true, nowPlaying: nowPlaying, opensOnTap: false)
                .contentShape(.contextMenuPreview, Rectangle())
        case .playlist(let id):
            LibraryPlaylistTile(id: id, side: side, titleOnly: true, nowPlaying: nowPlaying)
        case .artist(let name):
            LibraryArtistTile(name: name, side: side, nowPlaying: nowPlaying)
        }
    }

    @ViewBuilder
    private var menu: some View {
        switch entry.item {
        case .album(let album): LocalAlbumMenu(album: album, onAddToPlaylist: onAddToPlaylist, onDelete: onDelete, managesPins: true)
        case .playlist(let id): PlaylistMenu(id: id, managesPins: true)
        case .artist(let name): ArtistMenu(name: name, managesPins: true)
        }
    }

    @ViewBuilder
    private var destination: some View {
        switch entry.item {
        case .album: EmptyView()
        case .playlist(let id): PlaylistDetailView(playlistID: UUID(uuidString: id) ?? UUID())
        case .artist(let name): ArtistPageView(name: name)
        }
    }
}

struct LibraryAlbumTile: View {
    let album: LocalAlbum
    let side: CGFloat
    let zoom: AlbumZoomGrid?
    var titleOnly = false
    var nowPlaying: Bool?
    var opensOnTap = true

    var body: some View {
        GridTile(title: album.title, subtitle: titleOnly ? nil : album.artistName, side: side, nowPlaying: nowPlaying) {
            ArtworkView(url: album.artworkURL, size: side)
                .animatedCover(album: album.title, artist: album.artistName, side: side)
                .albumCoverBeforeOpen(album)
                .albumZoomSource(album, in: zoom, side: side)
        } badge: {
            AlbumDownloadIcon(tracks: album.tracks, label: album.title)
        }
        .frame(width: side, alignment: .leading)
        .albumZoomTap(album, in: opensOnTap ? zoom : nil)
    }
}

extension View {
    func albumCoverBeforeOpen(_ album: LocalAlbum) -> some View {
        task(id: album.artworkURL == nil ? album.id : nil) { await AlbumFactsStore.fillCover(of: album) }
    }
}

struct LibraryPlaylistTile: View {
    let id: String
    let side: CGFloat
    var titleOnly = false
    var nowPlaying: Bool?
    private let state = LibraryState.shared

    var body: some View {
        let songs = state.playlistSongs(id)
        GridTile(title: state.playlistNames[id] ?? "",
                 subtitle: titleOnly ? nil : songs.isEmpty ? "No songs" : "\(songs.count) \(songs.count == 1 ? "song" : "songs")",
                 side: side, nowPlaying: nowPlaying) {
            MosaicArtworkView(items: songs, size: side)
        }
        .frame(width: side, alignment: .leading)
    }
}

struct LibraryFavoritesTile: View {
    let side: CGFloat
    var titleOnly = false
    private let state = LibraryState.shared

    var body: some View {
        let songs = state.favoriteSongs
        GridTile(title: "Favorites",
                 subtitle: titleOnly ? nil : songs.isEmpty ? "No songs" : "\(songs.count) \(songs.count == 1 ? "song" : "songs")",
                 side: side) {
            MosaicArtworkView(items: songs, size: side)
        }
        .frame(width: side, alignment: .leading)
    }
}

struct LibraryArtistTile: View {
    let name: String
    let side: CGFloat
    var nowPlaying: Bool?

    var body: some View {
        ArtworkGridTile(url: nil, title: name, subtitle: nil, side: side, artist: true, nowPlaying: nowPlaying)
            .frame(width: side)
    }
}

struct LibrarySongRow: View {
    let song: MediaItem
    let shown: SongShown

    private static var titleSize: CGFloat { UIFont.preferredFont(forTextStyle: .body).pointSize }
    private static var artistSize: CGFloat { UIFont.preferredFont(forTextStyle: .caption1).pointSize }

    var body: some View {
        HStack(spacing: Design.Space.l) {
            ArtworkView(url: song.artworkURL, size: 48)
                .songLoading(song.id)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                HStack(spacing: Design.Space.s) {
                    FittedMarquee(text: song.displayTitle, size: Self.titleSize, weight: .regular, color: .white, hugs: true)
                    if shown.rating != .plain { ExplicitBadge.song(shown: shown) }
                }
                FittedMarquee(text: song.displayArtist, size: Self.artistSize, weight: .regular, color: Palette.secondaryText)
            }
            Spacer(minLength: 8)
            if let length = SongLength.text(shown.length) {
                Text(length).font(.caption).foregroundStyle(Palette.secondaryText)
            }
        }
        .padding(.vertical, Design.Space.xs)
        .contentShape(Rectangle())
    }
}
