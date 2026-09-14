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
                    // Returning from Files: pick up anything newly dropped.
                    Task { await library.refresh(forceScan: true) }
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

    // MARK: - nav rows (Playlists / Artists / Albums / Songs / Favorites)

    private var navRows: some View {
        VStack(spacing: 0) {
            // Playlists pushes the user-playlist grid.
            NavigationLink {
                PlaylistsView()
            } label: {
                navRowContent(icon: "music.note.list", label: "Playlists")
            }
            .buttonStyle(.plain)
            navButton(icon: "music.mic", label: "Artists")   // mic-on-stand glyph
            navButton(icon: "square.stack", label: "Albums")
            navButton(icon: "music.note", label: "Songs")
            // Favorites (star) pushes the favorited-songs list.
            NavigationLink {
                FavoritesView()
            } label: {
                navRowContent(icon: "star", label: "Favorites", withDivider: false)
            }
            .buttonStyle(.plain)
        }
    }

    private func navButton(icon: String, label: String) -> some View {
        Button(action: {}) {
            navRowContent(icon: icon, label: label)
        }
        .buttonStyle(.plain)
    }

    private func navRowContent(icon: String, label: String, withDivider: Bool = true) -> some View {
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

// MARK: - Search (one big search: local library + all online sources together)

struct SearchView: View {
    @State private var query = ""
    @ObservedObject private var index = LocalSearchIndex.shared
    @ObservedObject private var modules = ModuleRegistry.shared
    @State private var songHits: [MediaItem] = []
    @State private var albumHits: [LocalAlbum] = []
    @State private var moduleSections: [ModuleSection] = []
    @State private var moduleSearching = false
    @State private var playbackError: String?
    @State private var showModuleManager = false
    @State private var searchTask: Task<Void, Never>?
    @State private var pendingAdd: PendingPlaylistAdd?

    private struct ModuleSection: Identifiable {
        var id: String { moduleID }
        let moduleID: String
        let name: String
        let hits: [MediaItem]
    }

    var body: some View {
        NavigationStack {
            List {
                // Library albums
                if !albumHits.isEmpty {
                    Section("Library — Albums") {
                        ForEach(albumHits) { album in
                            NavigationLink {
                                LocalAlbumView(album: album)
                            } label: {
                                resultRow(artworkURL: album.artworkURL,
                                          title: album.title,
                                          subtitle: album.artistName)
                            }
                            .contextMenu { addToPlaylistButton(album.tracks) }
                        }
                    }
                }
                // Library songs
                if !songHits.isEmpty {
                    Section("Library — Songs") {
                        ForEach(songHits) { song in
                            Button { playLocal(song) } label: {
                                resultRow(artworkURL: song.artworkURL,
                                          title: song.title,
                                          subtitle: [song.artistName, song.albumTitle]
                                            .compactMap { $0 }.filter { !$0.isEmpty }
                                            .joined(separator: " — "))
                            }
                            .buttonStyle(.plain)
                            .contentShape(Rectangle())
                            .contextMenu { addToPlaylistButton([song]) }
                        }
                    }
                }
                // One section per online source that actually returned hits.
                // Failing sources are silently omitted (no error banner —
                // most community sources are flaky without keys).
                ForEach(moduleSections) { section in
                    Section(section.name) {
                        ForEach(section.hits) { song in
                            Button { playModule(song, in: section) } label: {
                                resultRow(artworkURL: song.artworkURL,
                                          title: song.title,
                                          subtitle: [song.artistName, song.albumTitle]
                                            .compactMap { $0 }.filter { !$0.isEmpty }
                                            .joined(separator: " — "))
                            }
                            .buttonStyle(.plain)
                            .contentShape(Rectangle())
                            .contextMenu { addToPlaylistButton([song]) }
                        }
                    }
                }
                if moduleSearching {
                    Section {
                        HStack {
                            ProgressView()
                            Text("Searching online…")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
                if let error = playbackError {
                    Section { Text(error).font(.footnote).foregroundStyle(.orange) }
                }
                // Empty state — only when we actually queried
                if !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                   !moduleSearching,
                   albumHits.isEmpty, songHits.isEmpty, moduleSections.isEmpty {
                    Section {
                        Text("No results.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .navigationTitle("Search")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showModuleManager = true } label: {
                        Image(systemName: "shippingbox")
                    }
                }
            }
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic),
                        prompt: "Search your library and online")
            .onChange(of: query) { _, newValue in apply(newValue) }
            .task {
                modules.warmUp()
                apply(query)
            }
            .sheet(isPresented: $showModuleManager) { ModulesView() }
            .sheet(item: $pendingAdd) { add in AddToPlaylistSheet(items: add.items) }
        }
    }

    private func addToPlaylistButton(_ items: [MediaItem]) -> some View {
        Button {
            presentAddToPlaylist(items)
        } label: {
            Label("Add to Playlist…", systemImage: "text.badge.plus")
        }
    }

    /// Presenting a sheet from inside a `.contextMenu`/`Menu` action is
    /// unreliable on iOS — the menu's own dismissal cancels the presentation
    /// (the sheet never appears, or flashes and disappears). Deferring to the
    /// next runloop lets the menu finish dismissing first, so the sheet
    /// presents normally.
    private func presentAddToPlaylist(_ items: [MediaItem]) {
        DispatchQueue.main.async {
            pendingAdd = PendingPlaylistAdd(items: items)
        }
    }

    private func apply(_ text: String) {
        // Local is instant and synchronous.
        let hits = index.search(text)
        albumHits = hits.albums
        songHits = hits.songs

        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let sources = modules.searchSources
        guard !trimmed.isEmpty, !sources.isEmpty else {
            searchTask?.cancel()
            moduleSections = []
            moduleSearching = false
            return
        }
        searchTask?.cancel()
        moduleSearching = true
        // Keep previous sections visible while the new query flies.
        searchTask = Task {
            // Fan-out concurrently; each source is isolated — one failing
            // (Qobuz/TorBox/Cerberus without keys, etc.) never blocks the
            // others and never shows an error. Timeout 12s per source.
            var collected: [ModuleSection] = []
            await withTaskGroup(of: ModuleSection?.self) { group in
                for module in sources {
                    group.addTask {
                        // Per-module timeout race
                        await withTaskGroup(of: [MediaItem]?.self) { inner in
                            inner.addTask {
                                do { return try await modules.search(query: trimmed, module: module) }
                                catch { return nil }
                            }
                            inner.addTask {
                                try? await Task.sleep(nanoseconds: 12_000_000_000)
                                return nil as [MediaItem]? // sentinel for timeout
                            }
                            var result: [MediaItem]? = nil
                            var gotReal = false
                            for await value in inner {
                                if !gotReal {
                                    // First completion: if it's an array it's the real search;
                                    // if the sleep won first, treat as timeout (nil).
                                    // We detect by checking if task that completed was sleep's nil
                                    // vs search's nil-on-error. Both are nil here, so we need
                                    // a different signal — use isCancelled trick: prefer non-nil,
                                    // but on timeout we return nil and cancel.
                                    result = value
                                    gotReal = true
                                    inner.cancelAll()
                                }
                            }
                            guard let hits = result, !hits.isEmpty else { return nil }
                            return ModuleSection(moduleID: module.moduleID, name: module.name, hits: hits)
                        }
                    }
                }
                for await section in group {
                    if Task.isCancelled { break }
                    if let section { collected.append(section) }
                }
            }
            guard !Task.isCancelled else { return }
            // Keep catalog order
            let order = sources.map(\.moduleID)
            collected.sort { (order.firstIndex(of: $0.moduleID) ?? 999) < (order.firstIndex(of: $1.moduleID) ?? 999) }
            moduleSections = collected
            moduleSearching = false
        }
    }

    private func playLocal(_ song: MediaItem) {
        playbackError = nil
        let albumTracks = index.albums.first { $0.tracks.contains { $0.id == song.id } }?.tracks
        play(song, queue: albumTracks ?? [song], errorSink: { playbackError = $0 })
    }

    private func playModule(_ song: MediaItem, in section: ModuleSection) {
        playbackError = nil
        // Queue the whole result page for that source so next/previous flows
        // through those search results (stream URLs resolve lazily per track).
        play(song, queue: section.hits, errorSink: { playbackError = $0 })
    }

    private func play(_ song: MediaItem, queue: [MediaItem],
                      errorSink: @escaping (String?) -> Void) {
        Task {
            do { try await MusicBackend.shared.player.play(song, queue: queue) }
            catch { errorSink((error as? PlaybackCoordinator.PlaybackError)?.reason ?? error.localizedDescription) }
        }
    }

    private func resultRow(artworkURL: URL?, title: String, subtitle: String) -> some View {
        HStack(spacing: 12) {
            ArtworkView(url: artworkURL, size: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).foregroundStyle(.white).lineLimit(1)
                Text(subtitle).font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
        }
        .contentShape(Rectangle())
    }
}

// MARK: - Favorites (favorited SONGS — the star is per-track, like Apple Music)

/// The Favorites screen IS the full album-detail view, built from the
/// favorited songs: album-style header (Favorites/Mixed, first cover), play +
/// shuffle pills, tap-to-play rows, per-track Add to Playlist…, and
/// swipe-to-Remove (deletes the favorite, same as unstarring). Empty state
/// keeps the old illustration.
struct FavoritesView: View {
    @ObservedObject private var favorites = FavoritesStore.shared
    @ObservedObject private var index = LocalSearchIndex.shared
    @ObservedObject private var player = MusicBackend.shared.player
    @State private var pendingAdd: PendingPlaylistAdd?

    private var items: [MediaItem] {
        index.songs.filter { favorites.isFavorite(songID: $0.id) }
    }

    /// The favorites list rendered as an ordered playlist-style album: rows
    /// numbered 1…n, flat (no disc headers), swipe-to-remove.
    private var favoritesAlbum: Album {
        let songs = items.enumerated().map { index, track in
            Song(number: index + 1,
                 title: track.title,
                 durationSeconds: Int((track.duration ?? 0).rounded()),
                 backendIndex: index,
                 sourceID: track.id,
                 discNumber: nil)
        }
        let totalMinutes = Int(items.compactMap(\.duration).reduce(0, +) / 60)
        let label = songs.count == 1 ? "song" : "songs"
        return Album(title: "Favorites",
                     artists: "Mixed",
                     metadata: "\(songs.count) \(label), \(totalMinutes) minutes",
                     songs: songs,
                     artworkURL: items.first?.artworkURL)
    }

    var body: some View {
        Group {
            if items.isEmpty {
                emptyList
            } else {
                AlbumDetailView(
                    album: favoritesAlbum,
                    onPlay: { start(shuffled: false) },
                    onShuffle: { start(shuffled: true) },
                    onSelectSong: { index in playAt(index) },
                    onAddSongToPlaylist: { song in
                        guard let track = items.first(where: { $0.id == song.sourceID }) else { return }
                        pendingAdd = PendingPlaylistAdd(items: [track])
                    },
                    onDeleteSong: { song in
                        // Swipe-to-remove = unfavorite the song.
                        if let id = song.sourceID { favorites.toggle(songID: id) }
                    }
                )
                .sheet(item: $pendingAdd) { add in
                    AddToPlaylistSheet(items: add.items)
                }
            }
        }
    }

    private var emptyList: some View {
        VStack(spacing: 10) {
            Image(systemName: "star")
                .font(.system(size: 34))
                .foregroundStyle(.white.opacity(0.4))
            Text("No favorites yet")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white.opacity(0.55))
            Text("Star a song from its album or the Now Playing screen and it lands here.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 40)
    }

    private func start(shuffled: Bool) {
        guard !items.isEmpty else { return }
        if shuffled && !player.isShuffled { player.toggleShuffle() }
        let first = shuffled ? Int.random(in: 0..<items.count) : 0
        Task { try? await player.play(items[first], queue: items) }
    }

    private func playAt(_ index: Int) {
        guard items.indices.contains(index) else { return }
        Task { try? await player.play(items[index], queue: items) }
    }
}
