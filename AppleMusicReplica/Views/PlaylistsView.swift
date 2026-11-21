import SwiftUI

// Playlist scaffolding. The Playlists screen (Library → Playlists) is a
// simple tile grid for now — Apple's traced layout comes later. The playlist
// DETAIL screen is deliberately the existing AlbumDetailView fed through
// AlbumPresentation ("duplicate the album view") with playlist semantics:
// swipe-to-delete removes from the playlist (persisted), the … menu renames /
// deletes the playlist itself, and Play/Shuffle play the ordered items.

// MARK: - Library → Playlists

struct PlaylistsView: View {
    @ObservedObject private var store = PlaylistStore.shared
    @State private var creating = false
    @State private var draftName = ""

    private let columns: [GridItem] = [
        GridItem(.fixed(169), spacing: 12, alignment: .leading),
        GridItem(.fixed(169), spacing: 12, alignment: .leading),
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 0) {
                newPlaylistTile
                ForEach(store.playlists) { playlist in
                    NavigationLink {
                        PlaylistDetailView(playlistID: playlist.id)
                    } label: {
                        playlistCell(playlist)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 21.33)
            .padding(.top, 18.33)
        }
        .background(Color.black)
        .navigationTitle("Playlists")
        .navigationBarTitleDisplayMode(.large)
        .usesToolbarBackgroundSetting()
        .alert("New Playlist", isPresented: $creating) {
            TextField("Name", text: $draftName)
            Button("Create") {
                let name = draftName
                draftName = ""
                store.create(name: name)
            }
            Button("Cancel", role: .cancel) { draftName = "" }
        }
    }

    private var newPlaylistTile: some View {
        Button {
            creating = true
        } label: {
            VStack(spacing: 0) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Palette.controlBackground)
                    .frame(width: 169, height: 169)
                    .overlay(
                        Image(systemName: "plus")
                            .font(.system(size: 34, weight: .semibold))
                            .foregroundStyle(Palette.pillIcon)
                    )
                Text("New Playlist")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .padding(.top, 8)
                Text(" ")
                    .font(.system(size: 13))
                    .padding(.top, 2)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 18)
        }
        .buttonStyle(.plain)
    }

    private func playlistCell(_ playlist: UserPlaylist) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MosaicArtworkView(items: playlist.items, size: 169)
            Text(playlist.name)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.top, 8)
            Text(playlistSubtitle(playlist))
                .font(.system(size: 13))
                .foregroundStyle(Palette.gridSubtitle)
                .lineLimit(1)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 18)
    }

    private func playlistSubtitle(_ playlist: UserPlaylist) -> String {
        let count = playlist.items.count
        return count == 0 ? "No songs" : "\(count) \(count == 1 ? "song" : "songs")"
    }
}

// MARK: - Playlist detail (AlbumDetailView duplicated for playlists)

struct PlaylistDetailView: View {
    let playlistID: UUID
    @ObservedObject private var store = PlaylistStore.shared
    @ObservedObject private var player = MusicBackend.shared.player
    @Environment(\.dismiss) private var dismiss
    @State private var renaming = false
    @State private var draftName = ""
    @State private var confirmDelete = false

    private var playlist: UserPlaylist? {
        store.playlists.first { $0.id == playlistID }
    }

    var body: some View {
        Group {
            if let playlist {
                let items = playlist.items
                // Playlist rows are numbered by position and never show disc
                // headers — see AlbumPresentation.makePlaylistAlbum.
                let display = AlbumPresentation.makePlaylistAlbum(
                    name: playlist.name,
                    artworkURL: playlist.artworkURL,
                    tracks: items
                )
                AlbumDetailView(
                    album: display,
                    onPlay: { start(items, shuffled: false) },
                    onShuffle: { start(items, shuffled: true) },
                    onSelectSong: { index in playAt(items, index) },
                    menuActions: [
                        AlbumMenuAction(title: "Rename", systemImage: "pencil") {
                            draftName = playlist.name
                            renaming = true
                        },
                        AlbumMenuAction(title: "Delete Playlist",
                                        systemImage: "trash",
                                        role: .destructive) {
                            confirmDelete = true
                        }
                    ],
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
                    activeSourceID: player.currentTrack?.id,
                    activeIsPlaying: player.isPlaying
                )
            }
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
                store.delete(id: playlistID)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(playlist.map { "\"\($0.name)\" and its \($0.items.count) songs will be removed. Your music files stay untouched." } ?? "")
        }
    }

    private func start(_ items: [MediaItem], shuffled: Bool) {
        guard !items.isEmpty else { return }
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<items.count) : 0
        Task { try? await player.play(items[first], queue: items) }
    }

    private func playAt(_ items: [MediaItem], _ index: Int) {
        guard items.indices.contains(index) else { return }
        Task { try? await player.play(items[index], queue: items) }
    }
}

/// Identifiable wrapper so `.sheet(item:)` can present an "add these tracks to
/// a playlist" flow with a non-Identifiable payload (used by album row menus,
/// search result rows, and playlist screens).
///
/// Every screen that offers "Add to Playlist…" keeps its own
/// `@State pendingAdd: PendingPlaylistAdd?` and its own
/// `.sheet(item: $pendingAdd) { AddToPlaylistSheet(items: $0.items) }`.
/// `id` is a fresh UUID per value, so each request is its own sheet item.
///
/// When the trigger is a menu action, set it one main-queue turn later (see
/// `presentAddToPlaylist` in LibraryView / SearchView / RadioView):
/// presenting on the same tick is cancelled by the menu's own dismissal.
struct PendingPlaylistAdd: Identifiable {
    let id = UUID()
    let items: [MediaItem]
}

/// Apple-style playlist cover: a mosaic of the playlist's first up-to-four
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

/// Sheet listing every playlist; tapping one appends `items` (dedup) and
/// dismisses. \"New Playlist…\" creates one and adds to it in one step.
struct AddToPlaylistSheet: View {
    let items: [MediaItem]
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = PlaylistStore.shared
    @State private var creating = false
    @State private var draftName = ""
    @State private var query = ""
    @State private var showingNewMenu = false

    private var filtered: [UserPlaylist] {
        query.isEmpty ? store.playlists : store.playlists.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            searchField
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if store.playlists.isEmpty {
                        Text("No playlists yet. Create one to save these songs.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(16)
                    } else {
                        Text("All Playlists")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.bottom, 8)
                        ForEach(Array(filtered.enumerated()), id: \.element.id) { index, playlist in
                            if index > 0 {
                                Rectangle()
                                    .fill(Color(.separator))
                                    .frame(height: 0.5)
                                    .padding(.leading, 61)
                            }
                            Button {
                                add(to: playlist)
                            } label: {
                                playlistRow(playlist)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.bottom, 100)
            }
        }
        .safeAreaInset(edge: .bottom) {
            HStack {
                Spacer()
                Button {
                    withAnimation(.easeOut(duration: 0.15)) { showingNewMenu.toggle() }
                } label: {
                    Image(systemName: showingNewMenu ? "xmark" : "plus")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(.white)
                        .frame(width: 49, height: 49)
                        .background(Circle().fill(Color(.systemGray4)))
                }
                .accessibilityLabel("New")
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .overlay(alignment: .bottomLeading) {
            if showingNewMenu {
                newMenu
                    .padding(.leading, 27)
                    .padding(.bottom, 72)
                    .transition(.scale(scale: 0.9, anchor: .bottomLeading).combined(with: .opacity))
            }
        }
        .background(Color(.secondarySystemBackground))
        .alert("New Playlist", isPresented: $creating) {
            TextField("Name", text: $draftName)
            Button("Create") {
                let playlist = store.create(name: draftName)
                draftName = ""
                store.add(items, to: playlist.id)
                dismiss()
            }
            Button("Cancel", role: .cancel) { draftName = "" }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
        .presentationCornerRadius(38)
        .presentationBackground(Color(.secondarySystemBackground))
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        ZStack {
            Text(addTitle)
                .font(.headline)
                .foregroundStyle(.white)
                .lineLimit(1)
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(Color(.systemGray4)))
                }
                .accessibilityLabel("Close")
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.body.weight(.medium))
                .foregroundStyle(.secondary)
            TextField("Find in Playlists", text: $query)
                .font(.body)
                .foregroundStyle(.white)
                .autocorrectionDisabled()
        }
        .padding(.horizontal, 12)
        .frame(height: 44)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Color(.systemGray5)))
    }

    private var newMenu: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                showingNewMenu = false
                creating = true
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "text.badge.plus")
                        .font(.title3)
                        .frame(width: 26)
                    Text("New Playlist")
                        .font(.body)
                    Spacer(minLength: 0)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .frame(height: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .frame(width: 251, alignment: .leading)
        .padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 30, style: .continuous).fill(Color(.systemGray4)))
    }

    private var addTitle: String {
        items.count == 1 ? "Add to Playlist" : "Add \(items.count) Songs to Playlist"
    }

    private func add(to playlist: UserPlaylist) {
        store.add(items, to: playlist.id)
        dismiss()
    }

    private func playlistRow(_ playlist: UserPlaylist) -> some View {
        HStack(spacing: 13) {
            MosaicArtworkView(items: playlist.items, size: 48)
                .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(playlist.name)
                    .font(.body)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                Text(rowSubtitle(playlist))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }

    private func rowSubtitle(_ playlist: UserPlaylist) -> String {
        if playlistContainsAll(playlist) {
            return "Songs already in playlist"
        }
        let count = playlist.items.count
        return count == 0 ? "No songs" : "\(count) \(count == 1 ? "song" : "songs")"
    }

    /// True when every item is already in the playlist (nothing more to add).
    private func playlistContainsAll(_ playlist: UserPlaylist) -> Bool {
        guard !items.isEmpty else { return true }
        let ids = Set(playlist.items.map(\.id))
        return items.allSatisfy { ids.contains($0.id) }
    }
}
