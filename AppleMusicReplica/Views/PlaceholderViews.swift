import SwiftUI

// Rebuilt from the Library tab trace (~/Downloads/Untitled.zip, 1170x2532 px
// @3x = 390x844 pt; pt = px / 3). System navigation bar (large title =
// the trace's "Libary Title (toolbar, default leading)" box); trailing
// ellipsis (plain, no circle) + profile are standard toolbar buttons. All five
// nav-row icons share ONE symbol size (22pt, fitted to their ~66px trace boxes)
// and are red; labels are white and left-aligned at x≈62pt (trace x=184-187px);
// each touch target is a 44pt square centered on the glyph.
//
// The "Albums" grid below the nav rows is LIVE: it shows the local library
// (files dropped in from the Files app, parsed from their real tags). Tap a
// tile to play the album; drag audio files onto the list to import them.
struct LibraryView: View {
    // iOS 26-style minimize: the top bar (large "Library" title + trailing
    // buttons) stays pinned while the user is at the top of the list, then
    // slides away as soon as the list scrolls down so content gets the full
    // viewport — exactly what Apple Music does. (toolbarMinimizeBehavior(.onScrollDown)
    // is an iOS 27 API and is absent from the 26.x SDK, so this is reproduced
    // from the scroll offset: bar hides after scrolling ~90pt, returns on any
    // upward scroll or when dragged back to the top.)
    @State private var navBarHidden = false
    @State private var baseOffset: CGFloat?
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
            .toolbar(navBarHidden ? .hidden : .visible, for: .navigationBar)
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.contentOffset.y
            } action: { old, new in
                guard let base = baseOffset else {
                    baseOffset = new
                    return
                }
                let delta = new - old
                if navBarHidden {
                    // any upward scroll — or an over-pull at the very top —
                    // brings the bar back
                    if delta < -0.5 {
                        navBarHidden = false
                    }
                } else {
                    // base keeps trailing the top-most offset reached, so the
                    // "distance scrolled" is inset-agnostic (the inset changes
                    // when the bar appears/disappears)
                    if new < base { baseOffset = new }
                    if delta > 0.5, new - base > 90 {
                        navBarHidden = true
                    }
                }
            }
            .animation(.easeOut(duration: 0.22), value: navBarHidden)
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
            .dropDestination(for: URL.self) { urls, _ in
                Task { await library.importFiles(at: urls) }
                return true
            }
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
                dropHint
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

    private var dropHint: some View {
        VStack(spacing: 12) {
            Image(systemName: "square.and.arrow.down.on.square")
                .font(.system(size: 34))
                .foregroundStyle(.white.opacity(0.4))
            Text("Drop audio files here from the Files app\nto build your album library")
                .font(.system(size: 15))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let error = library.lastImportError {
                Text(error).font(.footnote).foregroundStyle(.orange)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
        .padding(.horizontal, 30)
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

// MARK: - Search (Apple Music catalog via the backend)

struct SearchView: View {
    @State private var query = ""
    @State private var songs: [MediaItem] = []
    @State private var albums: [AlbumRecord] = []
    @State private var statusText = "Search Apple Music above."
    @State private var isSearching = false
    @ObservedObject private var session = MusicBackend.shared.session

    var body: some View {
        NavigationStack {
            List {
                if isSearching {
                    ProgressView().frame(maxWidth: .infinity)
                }
                if !songs.isEmpty {
                    Section("Songs") {
                        ForEach(songs) { song in
                            Button {
                                play(song)
                            } label: {
                                HStack(spacing: 12) {
                                    ArtworkView(url: song.artworkURL, size: 40)
                                    VStack(alignment: .leading) {
                                        Text(song.title).foregroundStyle(.white)
                                        Text(song.artistName)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "play")
                                        .foregroundStyle(.secondary)
                                }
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
                                HStack(spacing: 12) {
                                    ArtworkView(url: album.artworkURL, size: 40)
                                    VStack(alignment: .leading) {
                                        Text(album.title).foregroundStyle(.white)
                                        Text(album.artistName)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                }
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
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Search")
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic),
                        prompt: "Artists, Songs, Albums")
            .onSubmit(of: .search) { runSearch() }
        }
    }

    private func play(_ song: MediaItem) {
        Task {
            do {
                try await MusicBackend.shared.player.play(song)
            } catch {
                statusText = (error as? PlaybackCoordinator.PlaybackError)?.reason
                    ?? error.localizedDescription
            }
        }
    }

    private func runSearch() {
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
                    : "Authorize Apple Music access in Settings to search the catalog."
            }
        }
    }
}

/// Pushes the album's full track list once the catalog album is loaded.
private struct CatalogAlbumDetail: View {
    let albumID: String
    @State private var album: AlbumRecord?
    @State private var failed = false

    var body: some View {
        Group {
            if let album {
                AlbumSongsView(title: album.title,
                               artistName: album.artistName,
                               artworkURL: album.artworkURL,
                               tracks: album.tracks)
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
}
