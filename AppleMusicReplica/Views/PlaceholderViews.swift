import SwiftUI

// Rebuilt from the Library tab trace (~/Downloads/Untitled.zip, 1170x2532 px
// @3x = 390x844 pt; pt = px / 3). System navigation bar (large title =
// the trace's "Libary Title (toolbar, default leading)" box); trailing
// ellipsis (plain, no circle) + profile are standard toolbar buttons. All five
// nav-row icons share ONE symbol size (22pt, fitted to their ~66px trace boxes)
// and are red; labels are white and left-aligned at x≈62pt (trace x=184-187px);
// each touch target is a 44pt square centered on the glyph.
//
// The "Albums" grid below the nav rows is LIVE: it shows the local library,
// populated from audio files the user drags into the app's own folder in the
// Files app (On My iPhone → Music), parsed from their real tags. Tap a tile
// to play the album.
struct LibraryView: View {
    // The large "Library" title + trailing buttons stay pinned permanently
    // (no scroll-triggered hiding/fading — kept always visible by design).
    @State private var showSettings = false
    @StateObject private var library = MediaLibrary.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    navRows
                    albumsSection
                }
            }
            .background(Color.black)
            // Files-app folder drops happen while the app is backgrounded or
            // the Files sheet is up — rescan every time we come back to the
            // foreground (cheap: reads tags of new files only when seen).
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    Task { await library.refresh() }
                }
            }
            // "Open in Music" from Files/Share sheet:
            .onOpenURL { url in
                Task {
                    await library.importFiles(at: [url])
                    await library.refresh()
                }
            }
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    // plain 3-dot glyph — NO circle (trace shows bare ellipsis)
                    Button { showSettings = true } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 17, weight: .semibold))
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: {
                        Image(systemName: "person.crop.circle")
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                }
            }
            .sheet(isPresented: $showSettings) {
                BackendSettingsView()
            }
            .task { await library.refresh() }
        }
    }

    // MARK: - nav rows (Playlists / Artists / Albums / Songs / Downloaded)

    private var navRows: some View {
        VStack(spacing: 0) {
            navRow(icon: "music.note.list", label: "Playlists")
            navRow(icon: "music.mic", label: "Artists")   // mic-on-stand glyph
            navRow(icon: "square.stack", label: "Albums")
            navRow(icon: "music.note", label: "Songs")
            navRow(icon: "arrow.down.circle", label: "Downloaded",
                   withDivider: false)  // real app: NO line under the last row
        }
    }

    private func navRow(icon: String, label: String, withDivider: Bool = true) -> some View {
        Button(action: {}) {
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    // ALL FIVE icons: 22pt regular (trace boxes ~66px @3x);
                    // 44pt touch zone centered on the glyph
                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundStyle(Palette.pillIcon)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                        .padding(.leading, 10) // glyph left edge lands x21
                    // label LEFT-ALIGNED right after the icon (trace x62.33),
                    // vertically CENTERED against the icon glyph: the label
                    // box is a full 44pt-tall box (like the icon), so both
                    // glyphs sit on the row's vertical center line
                    Text(label)
                        .font(.system(size: 18))
                        .foregroundStyle(Color.white)
                        .frame(width: 160, height: 44, alignment: .leading)
                        .padding(.leading, 8.33)
                    Spacer(minLength: 0)
                    // arrow box 21x36 px = 7x12
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13.66, weight: .semibold))
                        .foregroundStyle(Palette.secondaryText)
                        .frame(width: 7, height: 12)
                        .padding(.trailing, 22.67) // arrow right edge 367.33pt
                }
                .frame(height: 51) // 52pt row pitch incl. 1pt divider
                if withDivider {
                    // divider: 1pt (42,42,43)=#2A2A2B, x61 -> 374 (w313)
                    Rectangle()
                        .fill(Palette.separator)
                        .frame(height: 1)
                        .padding(.leading, 61)
                        .padding(.trailing, 16)
                }
            }
        }
        .buttonStyle(.plain)
        .contentShape(Rectangle())
    }

    // MARK: - Albums (local library)

    private var albumsSection: some View {
        VStack(spacing: 0) {
            // gap Downloads divider(361) -> header box top(391) = 30
            HStack {
                Text("Albums")
                    .font(.system(size: 22, weight: .bold)) // box 466x48 = 155.33x16
                    .foregroundStyle(.white)
                    .frame(height: 16, alignment: .top)
                Spacer()
                if library.isScanning {
                    ProgressView().controlSize(.small)
                }
            }
            .padding(.top, 30)
            .padding(.horizontal, 21.33)

            if library.albums.isEmpty {
                emptyAlbumsHint
            } else {
                LazyVGrid(columns: gridColumns, spacing: 0) {
                    ForEach(library.albums) { album in
                        NavigationLink { LocalAlbumView(album: album) } label: {
                            albumCell(album)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 18.33)
            }
        }
    }

    private var emptyAlbumsHint: some View {
        VStack(spacing: 6) {
            Text("No music yet")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white.opacity(0.55))
            Text("In the Files app, open On My iPhone → Music and drag your audio files into that folder.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let error = library.lastImportError {
                Text(error).font(.footnote).foregroundStyle(.orange)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
        .padding(.horizontal, 32)
    }

    private var gridColumns: [GridItem] {
        [
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
        ]
    }

    private func albumCell(_ album: LocalAlbum) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ArtworkView(url: album.artworkURL, size: 169)
            Text(album.title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.top, 8)
            Text(album.artistName)
                .font(.system(size: 13))
                .foregroundStyle(Palette.gridSubtitle)
                .lineLimit(1)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 18)
    }
}

// MARK: - Home / Radio stay empty placeholders (per requirement)

struct HomeView: View {
    var body: some View {
        NavigationStack {
            Color.black.ignoresSafeArea()
                .navigationTitle("Home")
        }
    }
}

struct RadioView: View {
    var body: some View {
        NavigationStack {
            Color.black.ignoresSafeArea()
                .navigationTitle("Radio")
        }
    }
}

// MARK: - Search (local library DB + Apple Music catalog)

struct SearchView: View {
    private enum Scope: String, CaseIterable, Identifiable {
        case library = "Library"
        case appleMusic = "Apple Music"
        var id: String { rawValue }
    }

    @State private var scope: Scope = .library
    @State private var query = ""

    // Catalog (Apple Music scope) state
    @State private var songs: [MediaItem] = []
    @State private var albums: [AlbumRecord] = []
    @State private var statusText = ""
    @State private var isSearching = false
    @ObservedObject private var session = MusicBackend.shared.session
    // Local-library search state (results computed live from the DB)
    @ObservedObject private var index = LocalSearchIndex.shared
    @State private var localSongs: [MediaItem] = []
    @State private var localAlbums: [LocalAlbum] = []

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Search in", selection: $scope) {
                        ForEach(Scope.allCases) { scope in
                            Text(scope.rawValue).tag(scope)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                }
                .listRowBackground(Color.clear)

                switch scope {
                case .library: localContent
                case .appleMusic: catalogContent
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Search")
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic),
                        prompt: scope == .library ? "Your Library" : "Artists, Songs, Albums")
            .onChange(of: query) { _, newValue in
                if scope == .library { updateLocalResults(newValue) }
            }
            .onChange(of: scope) { _, newScope in
                if newScope == .library { updateLocalResults(query) }
            }
            .onSubmit(of: .search) {
                if scope == .appleMusic { runCatalogSearch() }
            }
        }
    }

    // MARK: Library scope — instant results from the launch-built DB

    @ViewBuilder
    private var localContent: some View {
        if query.trimmingCharacters(in: .whitespaces).isEmpty {
            Section {
                Text(index.songs.isEmpty
                     ? "Your library is empty — drop music into the app folder in the Files app."
                     : "Start typing — \(index.albums.count) album(s), \(index.songs.count) song(s) indexed.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } else {
            if !localAlbums.isEmpty {
                Section("Albums") {
                    ForEach(localAlbums) { album in
                        NavigationLink {
                            LocalAlbumView(album: album)
                        } label: {
                            resultRow(artworkURL: album.artworkURL,
                                      title: album.title,
                                      subtitle: album.artistName)
                        }
                    }
                }
            }
            if !localSongs.isEmpty {
                Section("Songs") {
                    ForEach(localSongs) { song in
                        Button {
                            playLocal(song)
                        } label: {
                            resultRow(artworkURL: song.artworkURL,
                                      title: song.title,
                                      subtitle: [song.artistName, song.albumTitle]
                                        .compactMap { $0 }
                                        .filter { !$0.isEmpty }
                                        .joined(separator: " — "))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            if localSongs.isEmpty && localAlbums.isEmpty {
                Section {
                    Text("No matches in your library.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func updateLocalResults(_ text: String) {
        let hits = index.search(text)
        localAlbums = hits.albums
        localSongs = hits.songs
    }

    private func playLocal(_ song: MediaItem) {
        let albumTracks = index.albums
            .first { $0.tracks.contains { $0.id == song.id } }?.tracks
        Task {
            do {
                try await MusicBackend.shared.player.play(song, queue: albumTracks ?? [song])
            } catch {
                statusText = (error as? PlaybackCoordinator.PlaybackError)?.reason
                    ?? error.localizedDescription
            }
        }
    }

    // MARK: Apple Music scope

    @ViewBuilder
    private var catalogContent: some View {
        if isSearching {
            ProgressView().frame(maxWidth: .infinity)
        }
        if !songs.isEmpty {
            Section("Songs") {
                ForEach(songs) { song in
                    Button {
                        playCatalog(song)
                    } label: {
                        resultRow(artworkURL: song.artworkURL,
                                  title: song.title,
                                  subtitle: song.artistName)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        if !albums.isEmpty {
            Section("Albums") {
                ForEach(albums) { album in
                    NavigationLink {
                        CatalogAlbumDetail(albumID: album.id)
                    } label: {
                        resultRow(artworkURL: album.artworkURL,
                                  title: album.title,
                                  subtitle: album.artistName)
                    }
                }
            }
        }
        if !statusText.isEmpty {
            Section {
                Text(statusText)
                    .font(.footnote)
                    .foregroundStyle(session.state == .authorized ? Color.secondary : Color.orange)
            }
        }
        if !isSearching && songs.isEmpty && albums.isEmpty && statusText.isEmpty {
            Section {
                Text("Search Apple Music for artists, songs and albums.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func resultRow(artworkURL: URL?, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            ArtworkView(url: artworkURL, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }

    private func playCatalog(_ song: MediaItem) {
        Task {
            do {
                try await MusicBackend.shared.player.play(song)
            } catch {
                statusText = (error as? PlaybackCoordinator.PlaybackError)?.reason
                    ?? error.localizedDescription
            }
        }
    }

    private func runCatalogSearch() {
        guard !query.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        Task {
            isSearching = true
            defer { isSearching = false }
            do {
                let result = try await CatalogService.search(query)
                songs = result.songs
                albums = result.albums
                statusText = ""
            } catch {
                songs = []
                albums = []
                statusText = session.state == .authorized
                    ? "Search failed: \(error.localizedDescription)"
                    : "Apple Music search needs the MusicKit entitlement (paid Apple Developer account)."
            }
        }
    }
}

/// Pushes the traced album detail once the catalog album is loaded.
private struct CatalogAlbumDetail: View {
    let albumID: String
    @State private var album: AlbumRecord?
    @State private var failed = false
    @ObservedObject private var player = MusicBackend.shared.player

    var body: some View {
        Group {
            if let album, !album.tracks.isEmpty {
                let display = AlbumPresentation.makeAlbum(title: album.title,
                                                          artists: album.artistName,
                                                          artworkURL: album.artworkURL,
                                                          tracks: album.tracks)
                AlbumDetailView(
                    album: display,
                    onPlay: { start(album.tracks, shuffled: false) },
                    onShuffle: { start(album.tracks, shuffled: true) },
                    onSelectSong: { index in playAt(album.tracks, index) }
                )
            } else if failed {
                ContentUnavailableView("Couldn't load album", systemImage: "exclamationmark.triangle")
            } else {
                ProgressView()
            }
        }
        .task {
            do {
                album = try await CatalogService.album(withID: albumID)
            } catch {
                failed = true
            }
        }
    }

    private func start(_ tracks: [MediaItem], shuffled: Bool) {
        guard !tracks.isEmpty else { return }
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<tracks.count) : 0
        Task { try? await player.play(tracks[first], queue: tracks) }
    }

    private func playAt(_ tracks: [MediaItem], _ index: Int) {
        guard tracks.indices.contains(index) else { return }
        Task { try? await player.play(tracks[index], queue: tracks) }
    }
}
