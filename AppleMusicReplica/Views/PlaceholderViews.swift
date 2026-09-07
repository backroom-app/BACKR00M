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

// MARK: - Search (local library — instant results from the launch-built DB)

struct SearchView: View {
    @State private var query = ""
    @ObservedObject private var index = LocalSearchIndex.shared
    @ObservedObject private var modules = ModuleRegistry.shared
    @State private var songHits: [MediaItem] = []
    @State private var albumHits: [LocalAlbum] = []
    @State private var moduleHits: [MediaItem] = []
    /// "" = local Library, otherwise an installed module id.
    @State private var sourceID = ""
    @State private var moduleSearching = false
    @State private var playbackError: String?
    @State private var moduleError: String?
    @State private var showModuleManager = false
    @State private var searchTask: Task<Void, Never>?
    @State private var pendingAdd: PendingPlaylistAdd?

    private var selectedModule: ModuleInfo? {
        modules.installed.first { $0.moduleID == sourceID }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                sourcePicker
                List {
                    if sourceID.isEmpty {
                        if !albumHits.isEmpty {
                            Section("Albums") {
                                ForEach(albumHits) { album in
                                    NavigationLink {
                                        LocalAlbumView(album: album)
                                    } label: {
                                        resultRow(artworkURL: album.artworkURL,
                                                  title: album.title,
                                                  subtitle: album.artistName)
                                    }
                                    .contextMenu {
                                        addToPlaylistButton(album.tracks)
                                    }
                                }
                            }
                        }
                        if !songHits.isEmpty {
                            Section("Songs") {
                                ForEach(songHits) { song in
                                    // Whole-row button: tap anywhere on the row plays.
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
                                    .contentShape(Rectangle())
                                    .contextMenu {
                                        addToPlaylistButton([song])
                                    }
                                }
                            }
                        }
                        if let error = playbackError {
                            Section {
                                Text(error)
                                    .font(.footnote)
                                    .foregroundStyle(.orange)
                            }
                        }
                    } else {
                        // Module source results.
                        if moduleSearching && moduleHits.isEmpty {
                            Section {
                                HStack {
                                    ProgressView()
                                    Text("Searching \(selectedModule?.name ?? "source")…")
                                        .font(.footnote)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        if !moduleHits.isEmpty {
                            Section("\(selectedModule?.name ?? "Source") results") {
                                ForEach(moduleHits) { song in
                                    Button {
                                        playModule(song)
                                    } label: {
                                        resultRow(artworkURL: song.artworkURL,
                                                  title: song.title,
                                                  subtitle: [song.artistName, song.albumTitle]
                                                    .compactMap { $0 }
                                                    .filter { !$0.isEmpty }
                                                    .joined(separator: " — "))
                                    }
                                    .buttonStyle(.plain)
                                    .contentShape(Rectangle())
                                    .contextMenu {
                                        addToPlaylistButton([song])
                                    }
                                }
                            }
                        }
                        if let error = moduleError {
                            Section {
                                Text(error)
                                    .font(.footnote)
                                    .foregroundStyle(.orange)
                            }
                        }
                        if !moduleSearching, moduleHits.isEmpty, moduleError == nil,
                           !query.isEmpty {
                            Section {
                                Text("No results from \(selectedModule?.name ?? "this source").")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Search")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showModuleManager = true
                    } label: {
                        Image(systemName: "shippingbox")
                    }
                }
            }
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic),
                        prompt: "Music")
            .onChange(of: query) { _, newValue in
                apply(newValue)
            }
            .onChange(of: sourceID) { _, _ in
                moduleHits = []
                moduleError = nil
                apply(query)
            }
            .task {
                modules.warmUp()
                apply(query)
            }
            .sheet(isPresented: $showModuleManager) {
                ModulesView()
            }
            .sheet(item: $pendingAdd) { add in
                AddToPlaylistSheet(items: add.items)
            }
        }
    }

    private func addToPlaylistButton(_ items: [MediaItem]) -> some View {
        Button {
            pendingAdd = PendingPlaylistAdd(items: items)
        } label: {
            Label("Add to Playlist…", systemImage: "text.badge.plus")
        }
    }

    /// Row of source chips: Library + every installed source module.
    private var sourcePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                chip(title: "Library", id: "", icon: "square.stack")
                ForEach(modules.searchSources) { module in
                    chip(title: module.name, id: module.moduleID, icon: "globe")
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }

    private func chip(title: String, id: String, icon: String) -> some View {
        Button {
            sourceID = id
        } label: {
            HStack(spacing: 5) {
                Image(systemName: sourceID == id ? "checkmark" : icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(title)
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundStyle(sourceID == id ? .white : .secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Capsule().fill(sourceID == id ? Palette.controlBackground : Color.clear))
            .overlay(Capsule().stroke(.white.opacity(0.12), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func apply(_ text: String) {
        if sourceID.isEmpty {
            searchTask?.cancel()
            moduleSearching = false
            let hits = index.search(text)
            albumHits = hits.albums
            songHits = hits.songs
            return
        }
        // Module search: async, cancellable, needs a real query.
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let module = selectedModule, !trimmed.isEmpty else {
            moduleHits = []
            moduleError = nil
            moduleSearching = false
            return
        }
        searchTask?.cancel()
        moduleHits = []
        moduleError = nil
        moduleSearching = true
        searchTask = Task {
            do {
                let hits = try await modules.search(query: trimmed, module: module)
                guard !Task.isCancelled else { return }
                moduleHits = hits
                moduleSearching = false
            } catch {
                guard !Task.isCancelled else { return }
                moduleError = (error as? ModuleError)?.errorDescription
                    ?? error.localizedDescription
                moduleSearching = false
            }
        }
    }

    private func playLocal(_ song: MediaItem) {
        playbackError = nil
        // Queue the whole album so next/previous flow through it.
        let albumTracks = index.albums
            .first { $0.tracks.contains { $0.id == song.id } }?.tracks
        play(song, queue: albumTracks ?? [song], errorSink: { playbackError = $0 })
    }

    private func playModule(_ song: MediaItem) {
        playbackError = nil
        // Queue the whole result page so next/previous flows through the
        // search results (stream URLs resolve lazily per track).
        play(song, queue: moduleHits, errorSink: { playbackError = $0 })
    }

    private func play(_ song: MediaItem, queue: [MediaItem],
                      errorSink: @escaping (String?) -> Void) {
        Task {
            do {
                try await MusicBackend.shared.player.play(song, queue: queue)
            } catch {
                errorSink((error as? PlaybackCoordinator.PlaybackError)?.reason
                    ?? error.localizedDescription)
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
        .contentShape(Rectangle())
    }
}

// MARK: - Favorites (favorited SONGS — the star is per-track, like Apple Music)

struct FavoritesView: View {
    @ObservedObject private var favorites = FavoritesStore.shared
    @ObservedObject private var index = LocalSearchIndex.shared
    @State private var playbackError: String?

    private var items: [MediaItem] {
        index.songs.filter { favorites.isFavorite(songID: $0.id) }
    }

    var body: some View {
        List {
            if items.isEmpty {
                Section {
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
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                }
                .listRowBackground(Color.clear)
            } else {
                ForEach(items) { song in
                    HStack(spacing: 12) {
                        // Play button: whole leading area is tappable.
                        Button {
                            play(song)
                        } label: {
                            HStack(spacing: 12) {
                                ArtworkView(url: song.artworkURL, size: 40)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(song.title)
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    Text(song.artistName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                Spacer(minLength: 4)
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        // Star toggles favorite off.
                        Button {
                            favorites.toggle(songID: song.id)
                        } label: {
                            Image(systemName: "star.fill")
                                .foregroundStyle(Palette.pillIcon)
                                .frame(width: 40, height: 40)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                if let error = playbackError {
                    Section {
                        Text(error).font(.footnote).foregroundStyle(.orange)
                    }
                    .listRowBackground(Color.clear)
                }
            }
        }
        .scrollContentBackground(.hidden)
        .navigationTitle("Favorites")
        .navigationBarTitleDisplayMode(.large)
    }

    private func play(_ song: MediaItem) {
        playbackError = nil
        let albumTracks = index.albums
            .first { $0.tracks.contains { $0.id == song.id } }?.tracks
        Task {
            do {
                try await MusicBackend.shared.player.play(song, queue: albumTracks ?? [song])
            } catch {
                playbackError = (error as? PlaybackCoordinator.PlaybackError)?.reason
                    ?? error.localizedDescription
            }
        }
    }
}
