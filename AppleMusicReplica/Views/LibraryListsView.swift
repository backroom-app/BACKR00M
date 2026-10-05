import SwiftUI

// The three Library nav lists (Artists / Albums / Songs) — pushed from
// LibraryView's nav rows, which were dead buttons. Apple Music's Library tab
// owns these lists; every one here is the real library view of its section,
// not a placeholder. Rows reuse the established row menus (Add to Playlist…,
// Share…) so a library row behaves exactly like its Search twin.

// MARK: - Songs (with the persisted sort menu)

/// Every local track, sortable by title / artist / album / recently-added.
/// The choice persists (`AMRLibrarySongsSort`) so the list opens the way the
/// user left it — Apple's own behavior for this screen.
struct LibrarySongsView: View {
    @ObservedObject private var index = LocalSearchIndex.shared
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var pendingAdd: PendingPlaylistAdd?
    /// When set (pushed from the Artists list), only that artist's tracks
    /// show — the artist drill-down of the same list.
    var artistFilter: String? = nil

    private enum Sort: String, CaseIterable, Identifiable {
        case recent, title, artist, album
        var id: String { rawValue }
        var label: String {
            switch self {
            case .recent: return "Recently Added"
            case .title: return "Title"
            case .artist: return "Artist"
            case .album: return "Album"
            }
        }
    }

    /// Sort is a plain UserDefaults string (no @AppStorage: the binding below
    /// wants a non-optional enum and @AppStorage's string bridging would
    /// store the enum raw value anyway — same key, same effect).
    @State private var sortRaw = UserDefaults.standard.string(forKey: "AMRLibrarySongsSort") ?? Sort.recent.rawValue

    private var sort: Sort {
        Sort(rawValue: sortRaw) ?? .recent
    }

    private var items: [MediaItem] {
        let all = artistFilter.map { artist in
            index.songs.filter { $0.artistName == artist }
        } ?? index.songs
        switch sort {
        case .recent:
            return all.sorted {
                let l = $0.dateAdded ?? .distantPast
                let r = $1.dateAdded ?? .distantPast
                if l != r { return l > r }
                return $0.title.localizedStandardCompare($1.title) == .orderedAscending
            }
        case .title:
            return all.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
        case .artist:
            return all.sorted {
                if $0.artistName.localizedStandardCompare($1.artistName) != .orderedSame {
                    return $0.artistName.localizedStandardCompare($1.artistName) == .orderedAscending
                }
                return $0.albumTitle ?? "" < $1.albumTitle ?? ""
            }
        case .album:
            return all.sorted {
                if $0.albumTitle ?? "" != $1.albumTitle ?? "" {
                    return $0.albumTitle ?? "" < $1.albumTitle ?? ""
                }
                // Album grouping: disc/track order inside the same album —
                // the same canonical rule the album screen uses.
                let l = ($0.discNumber ?? 1, $0.trackNumber ?? 9999)
                let r = ($1.discNumber ?? 1, $1.trackNumber ?? 9999)
                return l < r
            }
        }
    }

    var body: some View {
        Group {
            if items.isEmpty {
                ContentUnavailableView("No Songs", systemImage: "music.note",
                                       description: Text("Import music into the Music folder to see it here."))
            } else {
                List {
                    ForEach(items) { song in
                        Button { play(song) } label: {
                            songRow(song)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button { pendingAdd = PendingPlaylistAdd(items: [song]) } label: {
                                Label("Add to Playlist…", systemImage: "text.badge.plus")
                            }
                            Button { ShareKit.present(["\(song.title) — \(song.artistName)"]) } label: {
                                Label("Share…", systemImage: "square.and.arrow.up")
                            }
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Picker("Sort By", selection: $sortRaw) {
                                ForEach(Sort.allCases) { option in
                                    Text(option.label).tag(option.rawValue)
                                }
                            }
                        } label: {
                            Image(systemName: "arrow.up.arrow.down")
                        }
                    }
                }
                .onChange(of: sortRaw) { _, newValue in
                    UserDefaults.standard.set(newValue, forKey: "AMRLibrarySongsSort")
                }
            }
        }
        .background(Color.black)
        // Pushed from an artist row, the title IS the artist (Apple does the
        // same for its artist→songs drill-down).
        .navigationTitle(artistFilter ?? "Songs")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $pendingAdd) { add in AddToPlaylistSheet(items: add.items) }
        .preferredColorScheme(.dark)
    }

    private func play(_ song: MediaItem) {
        // The queue is the SORTED list, so next/previous follow the sort the
        // user is looking at.
        Task { try? await player.play(song, queue: items) }
    }

    private func songRow(_ song: MediaItem) -> some View {
        HStack(spacing: 12) {
            ArtworkView(url: song.artworkURL, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 7) {
                    Text(song.title).foregroundStyle(.white).lineLimit(1)
                    if song.isExplicit {
                        Text("E")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.white.opacity(0.55))
                            .padding(2)
                            .background(RoundedRectangle(cornerRadius: 2.5).fill(.white.opacity(0.16)))
                    }
                }
                Text(song.artistName)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            if let duration = song.duration {
                Text(duration == 0 ? "" : String(format: "%d:%02d", Int(duration) / 60, Int(duration) % 60))
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 3)
        .contentShape(Rectangle())
    }
}

// MARK: - Artists

/// One row per artist name across the local library, most tracks first —
/// opening it filters the Songs list to that artist.
struct LibraryArtistsView: View {
    @ObservedObject private var index = LocalSearchIndex.shared

    private struct ArtistRow: Identifiable {
        let name: String
        let count: Int
        var id: String { name }
    }

    private var rows: [ArtistRow] {
        var counts: [String: Int] = [:]
        for song in index.songs { counts[song.artistName, default: 0] += 1 }
        return counts
            .map { ArtistRow(name: $0.key, count: $0.value) }
            .sorted {
                if $0.count != $1.count { return $0.count > $1.count }
                return $0.name.localizedStandardCompare($1.name) == .orderedAscending
            }
    }

    var body: some View {
        Group {
            if rows.isEmpty {
                ContentUnavailableView("No Artists", systemImage: "music.mic",
                                       description: Text("Import music to see artists here."))
            } else {
                List {
                    ForEach(rows) { row in
                        NavigationLink {
                            LibrarySongsView(artistFilter: row.name)
                        } label: {
                            HStack(spacing: 12) {
                                // Circle-cropped artist art like the app's
                                // artist rows, falling back to the first
                                // track's cover.
                                ArtworkView(url: artwork(for: row.name), size: 44, circular: true)
                                Text(row.name).foregroundStyle(.white).lineLimit(1)
                                Spacer(minLength: 8)
                                Text("\(row.count)")
                                    .font(.system(size: 13))
                                    .foregroundStyle(.secondary)
                            }
                            .contentShape(Rectangle())
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .background(Color.black)
        .navigationTitle("Artists")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
    }

    private func artwork(for artist: String) -> URL? {
        index.songs.first { $0.artistName == artist }?.artworkURL
    }
}

// MARK: - Albums

/// The full album grid (Library's "Recently Added" shows a subset, newest
/// first) — this view is ALL albums, alphabetized, zooming into the same
/// LocalAlbumView the grid does.
struct LibraryAlbumsView: View {
    @ObservedObject private var library = MediaLibrary.shared
    @Namespace private var zoomNS

    private var gridColumns: [GridItem] {
        [
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
        ]
    }

    var body: some View {
        Group {
            if library.albums.isEmpty {
                ContentUnavailableView("No Albums", systemImage: "square.stack",
                                       description: Text("Import music to see albums here."))
            } else {
                ScrollView {
                    LazyVGrid(columns: gridColumns, spacing: 0) {
                        ForEach(library.albums.sorted {
                            $0.title.localizedStandardCompare($1.title) == .orderedAscending
                        }) { album in
                            NavigationLink {
                                LocalAlbumView(album: album)
                                    .navigationTransition(.zoom(sourceID: album.id, in: zoomNS))
                            } label: {
                                LibraryAlbumCell(album: album)
                                    .matchedTransitionSource(id: album.id, in: zoomNS)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                }
            }
        }
        .background(Color.black)
        .navigationTitle("Albums")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
    }
}

/// Grid cell matching LibraryView's traced tile (same artwork ratio, title
/// + artist below) extracted so both grids share it.
struct LibraryAlbumCell: View {
    let album: LocalAlbum

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ArtworkView(url: album.artworkURL, size: 169, cornerRadius: 8)
            VStack(alignment: .leading, spacing: 2) {
                Text(album.title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(album.artistName)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .frame(width: 169, alignment: .leading)
        .padding(.bottom, 12)
    }
}
