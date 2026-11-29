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
    @State private var dropTargeted = false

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

    var body: some View {
        let pinned = pinnedEntries
        VStack(alignment: .leading, spacing: 0) {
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
                        pinLink(entry, side: side)
                    }
                }
            }
        }
    }

    private var pinDropBox: some View {
        let shape = RoundedRectangle(cornerRadius: TileGrid.corner(TileGrid.side()) * 2)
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
    private func pinLink(_ entry: LibraryPinnedEntry, side: CGFloat) -> some View {
        switch entry.item {
        case .album(let album):
            albumTile(album, side: side, zoom: zoomGrid, titleOnly: true)
        case .playlist(let id):
            playlistLink(id, side: side, titleOnly: true)
        case .artist(let name):
            artistLink(name, side: side)
        }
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
                .padding(8)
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
        NavigationLink { LocalArtistCatalogView(artistName: name) } label: {
            LibraryArtistTile(name: name, side: side)
        }
        .buttonStyle(.plain)
        .contextMenu { ArtistMenu(name: name) }
        .plainMenuTint()
    }

    private var playlistsSection: some View {
        let ids = Array(state.playlistIDs.prefix(LibraryHomeShelf.gridItems))
        let side = TileGrid.side()
        return VStack(alignment: .leading, spacing: 0) {
            LibrarySeeAllHeader(title: "Playlists") { PlaylistsView() }
            if ids.isEmpty {
                Text("Playlists you make show here.")
                    .font(.footnote)
                    .foregroundStyle(Palette.secondaryText)
                    .padding(.horizontal, TileGrid.inset)
            } else {
                TileGridView {
                    ForEach(ids, id: \.self) { id in
                        pinDrag(playlistLink(id, side: side), LibraryPin(kind: .playlist, key: id))
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var recentSection: some View {
        let albums = Array(recentAlbums.prefix(LibraryHomeShelf.gridItems))
        let side = TileGrid.side()
        if !albums.isEmpty {
            LibrarySeeAllHeader(title: "Recently Added") { LibraryAlbumsView() }
            TileGridView {
                ForEach(albums) { album in
                    pinDrag(albumTile(album, side: side, zoom: editing ? nil : zoomGrid), LibraryPin(kind: .album, key: album.id))
                }
            }
        }
    }

    @ViewBuilder
    private var artistsSection: some View {
        let rows = Array(LibraryListsMemo.shared.artists(state).prefix(LibraryHomeShelf.gridItems))
        let side = TileGrid.side()
        if !rows.isEmpty {
            LibrarySeeAllHeader(title: "Artists") { LibraryArtistsView() }
            TileGridView {
                ForEach(rows) { row in
                    pinDrag(artistLink(row.name, side: side), LibraryPin(kind: .artist, key: row.name))
                }
            }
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

struct LibraryAlbumTile: View {
    let album: LocalAlbum
    let side: CGFloat
    let zoom: AlbumZoomGrid?
    var titleOnly = false

    var body: some View {
        let corner = TileGrid.corner(side)
        GridTile(title: album.title, subtitle: titleOnly ? nil : album.artistName, side: side,
                 badgeWidth: AlbumDownloadIcon.side) {
            ArtworkView(url: album.artworkURL, size: side, cornerRadius: corner)
                .animatedCover(album: album.title, artist: album.artistName, cornerRadius: corner)
                .albumZoomSource(album, in: zoom, side: side)
        } badge: {
            AlbumDownloadIcon(tracks: album.tracks, label: album.title)
        }
        .frame(width: side, alignment: .leading)
        .albumZoomTap(album, in: zoom)
    }
}

struct LibraryPlaylistTile: View {
    let id: String
    let side: CGFloat
    var titleOnly = false
    private let state = LibraryState.shared

    var body: some View {
        let songs = state.playlistSongs(id)
        GridTile(title: state.playlistNames[id] ?? "",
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

    var body: some View {
        ArtworkGridTile(url: nil, title: name, subtitle: nil, side: side, round: true)
            .frame(width: side)
    }
}

struct LibrarySongRow: View {
    let song: MediaItem

    private static var titleSize: CGFloat { UIFont.preferredFont(forTextStyle: .body).pointSize }
    private static var artistSize: CGFloat { UIFont.preferredFont(forTextStyle: .caption1).pointSize }

    var body: some View {
        HStack(spacing: 12) {
            ArtworkView(url: song.artworkURL, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    FittedMarquee(text: song.displayTitle, size: Self.titleSize, weight: .regular, color: .white)
                    if song.isExplicit { ExplicitBadge() }
                }
                FittedMarquee(text: song.displayArtist, size: Self.artistSize, weight: .regular, color: Palette.secondaryText)
            }
            Spacer(minLength: 8)
            if let length = SongLength.text(song.duration) {
                Text(length).font(.caption).foregroundStyle(Palette.secondaryText)
            }
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
    }
}

enum SongLength {
    static func text(_ seconds: TimeInterval?) -> String? {
        guard let seconds, seconds > 0 else { return nil }
        let total = Int(seconds.rounded())
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}
