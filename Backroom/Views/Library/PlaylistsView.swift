import SwiftUI

// Playlist scaffolding. The Playlists screen (Library → Playlists) is a
// simple tile grid for now — the reference app's traced layout comes later. The playlist
// DETAIL screen is deliberately the existing AlbumDetailView fed through
// AlbumPresentation ("duplicate the album view") with playlist semantics:
// swipe-to-delete removes from the playlist (persisted), the … menu renames /
// deletes the playlist itself, and Play/Shuffle play the ordered items.

// MARK: - Library → Playlists

struct PlaylistsView: View {
    private let state = LibraryState.shared

    private let columns: [GridItem] = [
        GridItem(.fixed(169), spacing: Design.Space.l, alignment: .leading),
        GridItem(.fixed(169), spacing: Design.Space.l, alignment: .leading),
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 0) {
                favoritesTile
                newPlaylistTile
                ForEach(state.playlistIDs.compactMap(UUID.init(uuidString:)), id: \.self) { id in
                    NavigationLink {
                        PlaylistDetailView(playlistID: id)
                    } label: {
                        playlistCell(id)
                    }
                    .buttonStyle(.plain)
                    .contextMenu { PlaylistMenu(id: id.uuidString) }
                    .plainMenuTint()
                }
            }
            .padding(.horizontal, Design.Library.playlistsSide)
            .padding(.top, Design.Library.playlistsTop)
        }
        .background(Color.black)
        .navigationTitle("Playlists")
        .navigationBarTitleDisplayMode(.large)
        .hidesToolbarBackground()
    }

    private var newPlaylistTile: some View {
        Button {
            AddToPlaylist.presentNew()
        } label: {
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: Design.Corner.card, style: .continuous)
                    .fill(Palette.controlBackground)
                    .frame(width: Design.Library.playlistTileSide, height: Design.Library.playlistTileSide)
                    .overlay(
                        Image(icon: "plus")
                            .font(.system(size: Design.Library.newPlaylistIcon, weight: .semibold))
                            .foregroundStyle(Palette.pillIcon)
                    )
                Text("New Playlist")
                    .font(.system(size: Design.TextSize.footnote, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .padding(.top, Design.Space.m)
                Text(" ")
                    .font(.system(size: Design.TextSize.footnote))
                    .padding(.top, Design.Space.xxs)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, Design.Library.playlistTileBottom)
        }
        .buttonStyle(.plain)
    }

    private var favoritesTile: some View {
        NavigationLink {
            FavoritesView()
        } label: {
            tileCell(name: "Favorites", items: state.favoriteSongs)
        }
        .buttonStyle(.plain)
    }

    private func playlistCell(_ id: UUID) -> some View {
        tileCell(name: state.playlistNames[id.uuidString] ?? "", items: state.playlistSongs(id.uuidString))
    }

    private func tileCell(name: String, items: [MediaItem]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MosaicArtworkView(items: items, size: 169)
            Text(name)
                .font(.system(size: Design.TextSize.footnote, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.top, Design.Space.m)
            Text(playlistSubtitle(items.count))
                .font(.system(size: Design.TextSize.footnote))
                .foregroundStyle(Palette.gridSubtitle)
                .lineLimit(1)
                .padding(.top, Design.Space.xxs)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, Design.Library.playlistTileBottom)
    }

    private func playlistSubtitle(_ count: Int) -> String {
        count == 0 ? "No songs" : "\(count) \(count == 1 ? "song" : "songs")"
    }
}

// MARK: - Playlist detail (AlbumDetailView duplicated for playlists)

struct PlaylistDetailView: View {
    let playlistID: UUID
    private let state = LibraryState.shared
    @Environment(\.dismiss) private var dismiss
    @State private var renaming = false
    @State private var draftName = ""
    @State private var confirmDelete = false
    @State private var showHistory = false

    private var playlistName: String? {
        state.playlistNames[playlistID.uuidString]
    }

    var body: some View {
        Group {
            if let playlistName {
                let items = state.playlistSongs(playlistID.uuidString)
                // Playlist rows are numbered by position and never show disc
                // headers — see AlbumPresentation.makePlaylistAlbum.
                let display = AlbumPresentation.makePlaylistAlbum(
                    name: playlistName,
                    artworkURL: Covers.listCover(items),
                    tracks: items
                )
                PlayingMark { activeSourceID, activeIsPlaying in
                    AlbumDetailView(
                        album: display,
                        onPlay: { start(items, shuffled: false) },
                        onShuffle: { start(items, shuffled: true) },
                        onSelectSong: { index in playAt(items, index) },
                        menuActions: [
                            AlbumMenuAction(title: "Rename", icon: "pencil") {
                                draftName = playlistName
                                renaming = true
                            },
                            AlbumMenuAction(title: "History", icon: "clock.arrow.circlepath") {
                                showHistory = true
                            },
                            AlbumMenuAction(title: "Delete Playlist",
                                            icon: "trash",
                                            role: .destructive) {
                                confirmDelete = true
                            }
                        ],
                        onMoveSongToPlaylist: { song in
                            guard let sourceID = song.sourceID, let item = state.song(sourceID) else { return }
                            AddToPlaylist.present([item], moveFrom: playlistID)
                        },
                        onDeleteSong: { song in
                            if let sourceID = song.sourceID {
                                state.apply(.playlistItemRemoved(itemID: sourceID, playlistID: playlistID), reported: false)
                            }
                        },
                        onReorderSongs: { ids in
                            state.apply(.playlistReordered(id: playlistID, itemIDs: ids))
                        },
                        // Playlists are ordered lists, not tagged albums: rows
                        // never carry the duplicate warning or its archive
                        // actions (an album screen owns file moves) — the
                        // duplicate closures stay at their default nil.
                        activeSourceID: activeSourceID,
                        activeIsPlaying: activeIsPlaying,
                        libraryPin: LibraryPin(kind: .playlist, key: playlistID.uuidString)
                    )
                }
            }
        }
        .navigationDestination(isPresented: $showHistory) {
            PlaylistHistoryView(playlistID: playlistID)
        }
        .alert("Rename Playlist", isPresented: $renaming) {
            TextField("Name", text: $draftName)
            Button("Rename") {
                state.apply(.playlistRenamed(id: playlistID, name: draftName))
                draftName = ""
            }
            Button("Cancel", role: .cancel) { draftName = "" }
        }
        .alert("Delete Playlist?", isPresented: $confirmDelete) {
            Button("Delete", role: .destructive) {
                LibraryPins.shared.unpin(LibraryPin(kind: .playlist, key: playlistID.uuidString))
                state.apply(.playlistDeleted(id: playlistID))
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(playlistName.map { "\"\($0)\" and its \(state.playlistSongs(playlistID.uuidString).count) songs will be removed. Your music files stay untouched, and you can bring the playlist back from Library Changes." } ?? "")
        }
    }

    private func start(_ items: [MediaItem], shuffled: Bool) {
        StartPlayback.album(items, shuffled: shuffled)
    }

    private func playAt(_ items: [MediaItem], _ index: Int) {
        guard items.indices.contains(index) else { return }
        StartPlayback.song(items[index], in: items)
    }
}

@MainActor
enum AddToPlaylist {
    static func present(_ items: [MediaItem], moveFrom: UUID? = nil) {
        HostedSheet.present(AddToPlaylistSheet(items: items, moveFrom: moveFrom))
    }

    static func presentNew() {
        askName([])
    }

    static func askName(_ items: [MediaItem], moveFrom: UUID? = nil, then done: @escaping @MainActor () -> Void = {}) {
        guard let top = TopController.shown else { return }
        let alert = UIAlertController(title: "New Playlist", message: nil, preferredStyle: .alert)
        let create = UIAlertAction(title: "Create", style: .default) { [weak alert] _ in
            let name = (alert?.textFields?.first?.text ?? "").trimmingCharacters(in: .whitespaces)
            guard !name.isEmpty else { return }
            make(name, with: items, moveFrom: moveFrom)
            done()
        }
        create.isEnabled = false
        alert.addTextField { field in
            field.placeholder = "Playlist Name"
            field.autocapitalizationType = .words
            field.returnKeyType = .done
            field.addAction(UIAction { [weak field] _ in
                create.isEnabled = !(field?.text ?? "").trimmingCharacters(in: .whitespaces).isEmpty
            }, for: .editingChanged)
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(create)
        alert.preferredAction = create
        top.present(alert, animated: true)
    }

    private static func make(_ name: String, with items: [MediaItem], moveFrom: UUID?) {
        let id = UUID()
        LibraryState.shared.apply(.playlistCreated(id: id, name: name))
        if let moveFrom {
            LibraryState.shared.apply(.playlistItemsMoved(itemIDs: items.map(\.id), from: moveFrom, to: id))
        } else if !items.isEmpty {
            LibraryState.shared.apply(.playlistItemsAdded(items, playlistID: id))
        }
    }
}

/// Reference-app-style playlist cover: a mosaic of the playlist's first up-to-four
/// DISTINCT album covers. Layout follows the artwork count — 2 = two halves,
/// 3 = one large + a stacked pair, 4 = a 2×2 grid — and everything falls back
/// to the plain single-art placeholder tile otherwise.
struct MosaicArtworkView: View {
    let items: [MediaItem]
    let size: CGFloat
    @ObservedObject private var mod = ModSettings.shared

    /// The first song of each of the first four unique artwork URLs (preserving order).
    private var distinct: [MediaItem] {
        var seen = Set<String>()
        var out: [MediaItem] = []
        for item in items {
            guard let url = item.artworkURL else { continue }
            if seen.insert(url.absoluteString).inserted { out.append(item) }
            if out.count == 4 { break }
        }
        return out
    }

    private var animates: Bool { mod.animatedCovers }

    var body: some View {
        let covers = distinct
        Group {
            switch covers.count {
            case 0, 1:
                if let item = covers.first {
                    cell(item, w: size, h: size)
                } else {
                    ArtworkView(url: nil, size: size, fit: .cell)
                }
            case 2:
                HStack(spacing: 0) {
                    cell(covers[0], w: size / 2, h: size)
                    cell(covers[1], w: size / 2, h: size)
                }
            case 3:
                HStack(spacing: 0) {
                    cell(covers[0], w: size / 2, h: size)
                    VStack(spacing: 0) {
                        cell(covers[1], w: size / 2, h: size / 2)
                        cell(covers[2], w: size / 2, h: size / 2)
                    }
                }
            default:
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        cell(covers[0], w: size / 2, h: size / 2)
                        cell(covers[1], w: size / 2, h: size / 2)
                    }
                    HStack(spacing: 0) {
                        cell(covers[2], w: size / 2, h: size / 2)
                        cell(covers[3], w: size / 2, h: size / 2)
                    }
                }
            }
        }
        .picture(size)
    }

    /// A cover cropped to a w×h part of the tile, with its album's moving cover when it has one.
    private func cell(_ item: MediaItem, w: CGFloat, h: CGFloat) -> some View {
        let side = max(w, h)
        return ArtworkView(url: item.artworkURL, size: side, fit: .cell)
            .animatedCover(album: animates ? item.albumTitle : nil, artist: item.coverArtist, side: side, fit: .cell)
            .frame(width: w, height: h)
            .clipped()
    }
}

// MARK: - Add to Playlist (shared by album/playlist row menus + search rows)

struct AddToPlaylistSheet: View {
    let items: [MediaItem]
    let moveFrom: UUID?
    @Environment(\.dismiss) private var dismiss
    private let state = LibraryState.shared
    @State private var query = ""

    init(items: [MediaItem], moveFrom: UUID? = nil) {
        self.items = items
        self.moveFrom = moveFrom
    }

    private var filtered: [UUID] {
        let ids = state.playlistIDs.compactMap(UUID.init(uuidString:)).filter { $0 != moveFrom }
        guard !query.isEmpty else { return ids }
        return ids.filter { (state.playlistNames[$0.uuidString] ?? "").localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            List {
                if showsFavorites || !filtered.isEmpty {
                    Section("All Playlists") {
                        if showsFavorites {
                            Button {
                                toggleFavorites()
                            } label: {
                                favoritesRow()
                            }
                        }
                        ForEach(filtered, id: \.self) { id in
                            Button {
                                add(to: id)
                            } label: {
                                playlistRow(id)
                            }
                            .contextMenu {
                                if moveFrom == nil {
                                    Button("Add to Playlist", icon: "text.badge.plus") { add(to: id) }
                                } else {
                                    Button("Move to Playlist", icon: "arrow.right.circle") { add(to: id) }
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .fittedSheetHeights()
            .overlay {
                if !showsFavorites && filtered.isEmpty {
                    ContentUnavailableView.search(text: query)
                }
            }
            .navigationTitle(addTitle)
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Find in Playlists")
            .hidesToolbarBackground()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    TopBarButton(systemName: "plus", label: "New Playlist") {
                        AddToPlaylist.askName(items, moveFrom: moveFrom) { dismiss() }
                    }
                }
            }
        }
        .tint(nil)
        .glassPresentationBackground()
        .preferredColorScheme(.dark)
    }

    private var addTitle: String {
        if moveFrom != nil { return items.count == 1 ? "Move to Playlist" : "Move \(items.count) Songs to Playlist" }
        return items.count == 1 ? "Add to Playlist" : "Add \(items.count) Songs to Playlist"
    }

    private var showsFavorites: Bool {
        moveFrom == nil && !items.isEmpty && (query.isEmpty || "Favorites".localizedCaseInsensitiveContains(query))
    }

    private var allFavorite: Bool {
        !items.isEmpty && state.shown(items).allSatisfy(\.isFavorite)
    }

    private func toggleFavorites() {
        let target = !allFavorite
        for item in items where state.shown(item).isFavorite != target {
            state.apply(.favorite(item, target))
        }
        dismiss()
    }

    private func favoritesRow() -> some View {
        let songs = state.favoriteSongs
        let count = songs.count
        return HStack(spacing: Design.Library.addPlaylistRowGap) {
            MosaicArtworkView(items: songs, size: Design.Library.addPlaylistArt)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text("Favorites")
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Text(allFavorite ? "Already in Favorites" : count == 0 ? "No songs" : "\(count) \(count == 1 ? "song" : "songs")")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            Image(icon: FavoriteSymbol.state(allFavorite))
                .foregroundStyle(.secondary)
        }
        .contentShape(Rectangle())
    }

    private func add(to id: UUID) {
        if let moveFrom {
            state.apply(.playlistItemsMoved(itemIDs: items.map(\.id), from: moveFrom, to: id))
        } else {
            state.apply(.playlistItemsAdded(items, playlistID: id))
        }
        dismiss()
    }

    private func playlistRow(_ id: UUID) -> some View {
        let songs = state.playlistSongs(id.uuidString)
        return HStack(spacing: Design.Library.addPlaylistRowGap) {
            MosaicArtworkView(items: songs, size: Design.Library.addPlaylistArt)
            VStack(alignment: .leading, spacing: Design.Space.xxs) {
                Text(state.playlistNames[id.uuidString] ?? "")
                    .font(.body)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Text(rowSubtitle(songs))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
    }

    private func rowSubtitle(_ songs: [MediaItem]) -> String {
        if playlistContainsAll(songs) {
            return "Songs already in playlist"
        }
        let count = songs.count
        return count == 0 ? "No songs" : "\(count) \(count == 1 ? "song" : "songs")"
    }

    /// True when every item is already in the playlist (nothing more to add).
    private func playlistContainsAll(_ songs: [MediaItem]) -> Bool {
        guard !items.isEmpty else { return true }
        let ids = Set(songs.map(\.id))
        return items.allSatisfy { ids.contains($0.id) }
    }
}
