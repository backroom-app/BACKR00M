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
        .floatingNoticeRow { UndoBar() }
        .navigationTitle("Playlists")
        .navigationBarTitleDisplayMode(.large)
        .hidesToolbarBackground()
    }

    private var newPlaylistTile: some View {
        Button {
            AddToPlaylist.presentNew()
        } label: {
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: Design.Corner.card)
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

    private func playlistCell(_ id: UUID) -> some View {
        let items = state.playlistSongs(id.uuidString)
        return VStack(alignment: .leading, spacing: 0) {
            MosaicArtworkView(items: items, size: 169)
            Text(state.playlistNames[id.uuidString] ?? "")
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
    private let store = PlaylistStore.shared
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
                    artworkURL: items.first(where: { $0.artworkURL != nil })?.artworkURL,
                    tracks: items
                )
                PlayingMark { activeSourceID, activeIsPlaying in
                    AlbumDetailView(
                        album: display,
                        onPlay: { start(items, shuffled: false) },
                        onShuffle: { start(items, shuffled: true) },
                        onSelectSong: { index in playAt(items, index) },
                        menuActions: [
                            AlbumMenuAction(title: "Rename", systemImage: "pencil") {
                                draftName = playlistName
                                renaming = true
                            },
                            AlbumMenuAction(title: "History", systemImage: "clock.arrow.circlepath") {
                                showHistory = true
                            },
                            AlbumMenuAction(title: "Delete Playlist",
                                            systemImage: "trash",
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
                                store.remove(itemID: sourceID, from: playlistID)
                            }
                        },
                        onReorderSongs: { ids in
                            store.reorder(id: playlistID, orderedItemIDs: ids)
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
        .floatingNoticeRow { UndoBar() }
        .navigationDestination(isPresented: $showHistory) {
            PlaylistHistoryView(playlistID: playlistID)
        }
        .alert("Rename Playlist", isPresented: $renaming) {
            TextField("Name", text: $draftName)
            Button("Rename") {
                store.rename(id: playlistID, name: draftName)
                draftName = ""
            }
            Button("Cancel", role: .cancel) { draftName = "" }
        }
        .alert("Delete Playlist?", isPresented: $confirmDelete) {
            Button("Delete", role: .destructive) {
                LibraryPins.shared.unpin(LibraryPin(kind: .playlist, key: playlistID.uuidString))
                store.delete(id: playlistID)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(playlistName.map { "\"\($0)\" and its \(state.playlistSongs(playlistID.uuidString).count) songs will be removed. Your music files stay untouched, and you can bring the playlist back from History." } ?? "")
        }
    }

    private func start(_ items: [MediaItem], shuffled: Bool) {
        StartPlayback.album(items, shuffled: shuffled)
    }

    private func playAt(_ items: [MediaItem], _ index: Int) {
        guard items.indices.contains(index) else { return }
        Task { try? await MusicBackend.shared.player.play(items[index], queue: items) }
    }
}

@MainActor
enum AddToPlaylist {
    static func present(_ items: [MediaItem], moveFrom: UUID? = nil) {
        HostedSheet.present(AddToPlaylistSheet(items: items, moveFrom: moveFrom,
                                               naming: LibraryState.shared.playlistIDs.isEmpty))
    }

    static func presentNew() {
        HostedSheet.present(AddToPlaylistSheet(items: [], naming: true))
    }
}

/// Reference-app-style playlist cover: a mosaic of the playlist's first up-to-four
/// DISTINCT album covers. Layout follows the artwork count — 2 = two halves,
/// 3 = one large + a stacked pair, 4 = a 2×2 grid — and everything falls back
/// to the plain single-art placeholder tile otherwise.
struct MosaicArtworkView: View {
    let items: [MediaItem]
    let size: CGFloat

    /// First four unique artwork URLs (preserving order).
    private var distinctURLs: [URL] {
        var seen = Set<String>()
        var out: [URL] = []
        for item in items {
            guard let url = item.artworkURL else { continue }
            if seen.insert(url.absoluteString).inserted { out.append(url) }
            if out.count == 4 { break }
        }
        return out
    }

    var body: some View {
        let urls = distinctURLs
        Group {
            switch urls.count {
            case 0, 1:
                ArtworkView(url: urls.first, size: size)
            case 2:
                HStack(spacing: 0) {
                    cell(urls[0], w: size / 2, h: size)
                    cell(urls[1], w: size / 2, h: size)
                }
            case 3:
                HStack(spacing: 0) {
                    cell(urls[0], w: size / 2, h: size)
                    VStack(spacing: 0) {
                        cell(urls[1], w: size / 2, h: size / 2)
                        cell(urls[2], w: size / 2, h: size / 2)
                    }
                }
            default:
                VStack(spacing: 0) {
                    HStack(spacing: 0) {
                        cell(urls[0], w: size / 2, h: size / 2)
                        cell(urls[1], w: size / 2, h: size / 2)
                    }
                    HStack(spacing: 0) {
                        cell(urls[2], w: size / 2, h: size / 2)
                        cell(urls[3], w: size / 2, h: size / 2)
                    }
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.04))
    }

    /// A cover cropped to a w×h quadrant of the tile.
    private func cell(_ url: URL, w: CGFloat, h: CGFloat) -> some View {
        ArtworkView(url: url, size: max(w, h))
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
    private let store = PlaylistStore.shared
    @State private var naming: Bool
    @State private var draftName = ""
    @State private var query = ""
    @FocusState private var nameFocused: Bool

    init(items: [MediaItem], moveFrom: UUID? = nil, naming: Bool = false) {
        self.items = items
        self.moveFrom = moveFrom
        _naming = State(initialValue: naming)
    }

    private var picking: Bool { !items.isEmpty }

    private var filtered: [UUID] {
        let ids = state.playlistIDs.compactMap(UUID.init(uuidString:)).filter { $0 != moveFrom }
        guard !query.isEmpty else { return ids }
        return ids.filter { (state.playlistNames[$0.uuidString] ?? "").localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        NavigationStack {
            List {
                if naming {
                    Section {
                        nameRow
                    }
                }
                if picking, !state.playlistIDs.isEmpty {
                    Section("All Playlists") {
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
                if picking, !naming {
                    if state.playlistIDs.isEmpty {
                        ContentUnavailableView("No Playlists", icon: "music.note.list", description: Text(items.count == 1 ? "Create one to add this song." : "Create one to add \(items.count) songs."))
                    } else if filtered.isEmpty {
                        ContentUnavailableView.search(text: query)
                    }
                }
            }
            .navigationTitle(addTitle)
            .navigationBarTitleDisplayMode(.inline)
            .playlistSearch(picking, text: $query)
            .hidesToolbarBackground()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if naming {
                        TopBarCheckmark(label: "Create Playlist", action: create)
                    } else {
                        TopBarButton(systemName: "plus", label: "New Playlist") { naming = true }
                    }
                }
            }
            .onChange(of: nameFocused) { _, focused in
                if !focused, picking, draftName.isEmpty { naming = false }
            }
        }
        .tint(nil)
        .glassPresentationBackground()
        .preferredColorScheme(.dark)
    }

    private var nameRow: some View {
        HStack(spacing: Design.Library.addPlaylistRowGap) {
            RoundedRectangle(cornerRadius: Design.Library.addPlaylistArtCorner, style: .continuous)
                .fill(Palette.controlBackground)
                .frame(width: Design.Library.addPlaylistArt, height: Design.Library.addPlaylistArt)
                .overlay {
                    Image(icon: "plus")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Palette.pillIcon)
                }
            TextField("Playlist Name", text: $draftName)
                .font(.body)
                .focused($nameFocused)
                .submitLabel(.done)
                .onSubmit(create)
                .onAppear { nameFocused = true }
        }
    }

    private func create() {
        let playlist = store.create(name: draftName)
        draftName = ""
        if let moveFrom {
            store.move(itemIDs: items.map(\.id), from: moveFrom, to: playlist.id)
        } else if picking {
            store.add(items, to: playlist.id)
        }
        dismiss()
    }

    private var addTitle: String {
        if !picking { return "New Playlist" }
        if moveFrom != nil { return items.count == 1 ? "Move to Playlist" : "Move \(items.count) Songs to Playlist" }
        return items.count == 1 ? "Add to Playlist" : "Add \(items.count) Songs to Playlist"
    }

    private func add(to id: UUID) {
        if let moveFrom {
            store.move(itemIDs: items.map(\.id), from: moveFrom, to: id)
        } else {
            store.add(items, to: id)
        }
        dismiss()
    }

    private func playlistRow(_ id: UUID) -> some View {
        let songs = state.playlistSongs(id.uuidString)
        return HStack(spacing: Design.Library.addPlaylistRowGap) {
            MosaicArtworkView(items: songs, size: Design.Library.addPlaylistArt)
                .clipShape(RoundedRectangle(cornerRadius: Design.Library.addPlaylistArtCorner, style: .continuous))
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

private extension View {
    @ViewBuilder
    func playlistSearch(_ shown: Bool, text: Binding<String>) -> some View {
        if shown {
            searchable(text: text, placement: .navigationBarDrawer(displayMode: .always), prompt: "Find in Playlists")
        } else {
            self
        }
    }
}
