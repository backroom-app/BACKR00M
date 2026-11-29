import SwiftUI

struct LibrarySeeAllHeader<Destination: View>: View {
    let title: String
    var showsLink = true
    @ViewBuilder let destination: () -> Destination

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.title2.bold())
                .foregroundStyle(.white)
            Spacer(minLength: 8)
            if showsLink {
                NavigationLink {
                    destination()
                } label: {
                    HStack(spacing: 4) {
                        Text("See All")
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                    }
                    .font(.subheadline)
                    .foregroundStyle(Palette.secondaryText)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 26)
        .padding(.bottom, 10)
    }
}

extension LibrarySeeAllHeader where Destination == EmptyView {
    init(title: String) {
        self.init(title: title, showsLink: false) { EmptyView() }
    }
}

enum LibraryHomeShelf {
    static let gridItems = 9
    static let songItems = 12
    static let gridColumns = 3
    static let pinColumns = 4
    static let sideInset: CGFloat = 20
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
    private let library = MediaLibrary.shared
    private let player = MusicBackend.shared.player
    @State private var width: CGFloat = 0

    private static let foldedRecent = VersionedMemo<[LocalAlbum]>()

    private var recentAlbums: [LocalAlbum] {
        Self.foldedRecent.value(version: state.contentVersion) { AlbumVersions.folded(library.recentAlbums) }
    }

    private var recentSongs: [MediaItem] {
        Array(recentAlbums.lazy.flatMap { AlbumPresentation.canonicalOrder($0.tracks) }.prefix(LibraryHomeShelf.songItems))
    }

    private var pinnedEntries: [LibraryPinnedEntry] {
        let artists = Set(LibraryListsMemo.shared.artists(state).map(\.name))
        return pins.pins.compactMap { pin in
            switch pin.kind {
            case .album:
                return library.albums.first { $0.id == pin.key }.map { LibraryPinnedEntry(pin: pin, item: .album($0)) }
            case .playlist:
                return state.playlistNames[pin.key] == nil ? nil : LibraryPinnedEntry(pin: pin, item: .playlist(pin.key))
            case .artist:
                return artists.contains(pin.key) ? LibraryPinnedEntry(pin: pin, item: .artist(pin.key)) : nil
            }
        }
    }

    private func cellWidth(_ columns: Int) -> CGFloat {
        let available = width > 1 ? width : UIScreen.main.bounds.width - LibraryHomeShelf.sideInset * 2
        return (available - MediaGrid.gap * CGFloat(columns - 1)) / CGFloat(columns)
    }

    private func columns(_ count: Int) -> [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: MediaGrid.gap, alignment: .topLeading), count: count)
    }

    var body: some View {
        let pinned = pinnedEntries
        VStack(alignment: .leading, spacing: 0) {
            Color.clear.frame(height: 0)
                .padding(.horizontal, LibraryHomeShelf.sideInset)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            if !pinned.isEmpty || editing {
                pinnedSection(pinned)
            }
            playlistsSection
            recentSection
            artistsSection
            songsSection
        }
        .albumZoomProbe(zoomGrid)
    }

    private func pinnedSection(_ pinned: [LibraryPinnedEntry]) -> some View {
        let side = cellWidth(LibraryHomeShelf.pinColumns)
        return VStack(alignment: .leading, spacing: 0) {
            LibrarySeeAllHeader(title: "Pinned")
            if editing {
                Text(pinned.isEmpty ? "Drag albums, playlists or artists here to pin them." : "Drag to reorder. Up to \(LibraryPinList.limit).")
                    .font(.footnote)
                    .foregroundStyle(Palette.secondaryText)
                    .padding(.horizontal, LibraryHomeShelf.sideInset)
                    .padding(.bottom, 10)
                ZStack(alignment: .topLeading) {
                    LazyVGrid(columns: columns(LibraryHomeShelf.pinColumns), spacing: MediaGrid.gap) {
                        ForEach(0..<LibraryPinList.limit, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: side * 0.04 + 1)
                                .strokeBorder(Palette.secondaryText.opacity(0.5), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                                .frame(width: side, height: side)
                        }
                    }
                    ReorderGrid(items: pinned, columns: columns(LibraryHomeShelf.pinColumns), spacing: MediaGrid.gap,
                                onReorder: { pins.reorder($0) }) { entry in
                        pinTile(entry, side: side)
                            .background(Color.black)
                    }
                }
                .padding(.horizontal, LibraryHomeShelf.sideInset)
                .dropDestination(for: String.self) { ids, location in
                    guard let pin = ids.first.flatMap(LibraryPin.init(id:)) else { return false }
                    pins.pin(pin, at: dropIndex(location, side: side))
                    return true
                }
            } else {
                LazyVGrid(columns: columns(LibraryHomeShelf.pinColumns), spacing: MediaGrid.gap) {
                    ForEach(pinned) { entry in
                        pinLink(entry, side: side)
                    }
                }
                .padding(.horizontal, LibraryHomeShelf.sideInset)
            }
        }
    }

    private func dropIndex(_ location: CGPoint, side: CGFloat) -> Int {
        let pitch = side + MediaGrid.gap
        let column = min(LibraryHomeShelf.pinColumns - 1, max(0, Int(location.x / pitch)))
        let row = max(0, Int(location.y / pitch))
        return row * LibraryHomeShelf.pinColumns + column
    }

    @ViewBuilder
    private func pinLink(_ entry: LibraryPinnedEntry, side: CGFloat) -> some View {
        switch entry.item {
        case .album(let album):
            albumTile(album, side: side, zoom: zoomGrid)
        case .playlist(let id):
            playlistLink(id, side: side)
        case .artist(let name):
            artistLink(name, side: side)
        }
    }

    @ViewBuilder
    private func pinTile(_ entry: LibraryPinnedEntry, side: CGFloat) -> some View {
        switch entry.item {
        case .album(let album): LibraryAlbumCell(album: album, width: side, showLabels: side >= 70)
        case .playlist(let id): LibraryPlaylistTile(id: id, side: side)
        case .artist(let name): LibraryArtistTile(name: name, side: side)
        }
    }

    private func albumTile(_ album: LocalAlbum, side: CGFloat, zoom: AlbumZoomGrid?) -> some View {
        LibraryAlbumCell(album: album, width: side, showLabels: side >= 70, zoom: zoom)
            .contentShape(.contextMenuPreview, Rectangle())
            .contextMenu { LocalAlbumMenu(album: album, onAddToPlaylist: onAddToPlaylist, onDelete: onDelete) }
            .plainMenuTint()
    }

    private func playlistLink(_ id: String, side: CGFloat) -> some View {
        NavigationLink { PlaylistDetailView(playlistID: UUID(uuidString: id) ?? UUID()) } label: {
            LibraryPlaylistTile(id: id, side: side)
        }
        .buttonStyle(.plain)
        .contextMenu { PlaylistMenu(id: id) }
        .plainMenuTint()
    }

    private func artistLink(_ name: String, side: CGFloat) -> some View {
        NavigationLink { LocalArtistCatalogView(artistName: name) } label: {
            LibraryArtistTile(name: name, side: side)
        }
        .buttonStyle(.plain)
        .contextMenu { ArtistMenu(name: name) }
        .plainMenuTint()
    }

    private var playlistsSection: some View {
        let ids = Array(state.playlistIDs.prefix(LibraryHomeShelf.gridItems))
        let side = cellWidth(LibraryHomeShelf.gridColumns)
        return VStack(alignment: .leading, spacing: 0) {
            LibrarySeeAllHeader(title: "Playlists") { PlaylistsView() }
            if ids.isEmpty {
                Text("Playlists you make show here.")
                    .font(.footnote)
                    .foregroundStyle(Palette.secondaryText)
                    .padding(.horizontal, LibraryHomeShelf.sideInset)
            } else {
                LazyVGrid(columns: columns(LibraryHomeShelf.gridColumns), spacing: MediaGrid.gap) {
                    ForEach(ids, id: \.self) { id in
                        playlistLink(id, side: side)
                            .draggable(LibraryPin(kind: .playlist, key: id).id)
                    }
                }
                .padding(.horizontal, LibraryHomeShelf.sideInset)
            }
        }
    }

    @ViewBuilder
    private var recentSection: some View {
        let albums = Array(recentAlbums.prefix(LibraryHomeShelf.gridItems))
        let side = cellWidth(LibraryHomeShelf.gridColumns)
        if !albums.isEmpty {
            LibrarySeeAllHeader(title: "Recently Added") { LibraryAlbumsView() }
            LazyVGrid(columns: columns(LibraryHomeShelf.gridColumns), spacing: MediaGrid.gap) {
                ForEach(albums) { album in
                    albumTile(album, side: side, zoom: editing ? nil : zoomGrid)
                        .draggable(LibraryPin(kind: .album, key: album.id).id)
                }
            }
            .padding(.horizontal, LibraryHomeShelf.sideInset)
        }
    }

    @ViewBuilder
    private var artistsSection: some View {
        let rows = Array(LibraryListsMemo.shared.artists(state).prefix(LibraryHomeShelf.gridItems))
        let side = cellWidth(LibraryHomeShelf.gridColumns)
        if !rows.isEmpty {
            LibrarySeeAllHeader(title: "Artists") { LibraryArtistsView() }
            LazyVGrid(columns: columns(LibraryHomeShelf.gridColumns), spacing: MediaGrid.gap) {
                ForEach(rows) { row in
                    artistLink(row.name, side: side)
                        .draggable(LibraryPin(kind: .artist, key: row.name).id)
                }
            }
            .padding(.horizontal, LibraryHomeShelf.sideInset)
        }
    }

    @ViewBuilder
    private var songsSection: some View {
        let songs = recentSongs
        if !songs.isEmpty {
            LibrarySeeAllHeader(title: "Songs") { LibrarySongsView() }
            SongPages(items: songs) { song in
                Button {
                    Task { try? await player.play(song, queue: songs) }
                } label: {
                    LibrarySongRow(song: song)
                }
                .buttonStyle(.plain)
                .contextMenu {
                    Button { onAddToPlaylist([song]) } label: {
                        Label("Add to Playlist…", systemImage: "text.badge.plus")
                    }
                    Button { ShareKit.present([ShareText.card(song.title, song.artistName)]) } label: {
                        Label("Share…", systemImage: "square.and.arrow.up")
                    }
                }
                .plainMenuTint()
            }
        }
    }
}

struct LibraryPlaylistTile: View {
    let id: String
    let side: CGFloat
    private let state = LibraryState.shared

    var body: some View {
        let songs = state.playlistSongs(id)
        VStack(alignment: .leading, spacing: 0) {
            MosaicArtworkView(items: songs, size: side)
            LibraryTileLabels(title: state.playlistNames[id] ?? "",
                              subtitle: songs.isEmpty ? "No songs" : "\(songs.count) \(songs.count == 1 ? "song" : "songs")",
                              side: side)
        }
        .frame(width: side, alignment: .leading)
        .contentShape(Rectangle())
    }
}

struct LibraryArtistTile: View {
    let name: String
    let side: CGFloat
    private let state = LibraryState.shared
    private static let memo = VersionedMemo<URL?>()

    var body: some View {
        let art = Self.memo.value(version: state.contentVersion, key: name) {
            LibraryListsMemo.shared.libraryTracks(state).first { $0.libraryArtist == name }?.artworkURL
        }
        VStack(spacing: 6) {
            ArtworkView(url: art, size: side, circular: true)
            Text(name)
                .font(.caption.weight(.medium))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
        .frame(width: side)
        .contentShape(Rectangle())
    }
}

struct LibraryTileLabels: View {
    let title: String
    let subtitle: String
    let side: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption.weight(.medium)).foregroundStyle(.white).lineLimit(1)
            Text(subtitle).font(.caption).foregroundStyle(Palette.gridSubtitle).lineLimit(1)
        }
        .padding(.top, 7)
    }
}

struct LibrarySongRow: View {
    let song: MediaItem

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(url: song.artworkURL, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text(song.displayTitle).foregroundStyle(.white).lineLimit(1)
                Text(song.displayArtist)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}
