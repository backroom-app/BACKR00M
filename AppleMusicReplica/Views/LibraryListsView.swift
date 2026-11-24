import Combine
import SwiftUI
import TipKit

enum MediaGrid {
    static let gap: CGFloat = 12
}

@MainActor
final class LibraryListsMemo {
    static let shared = LibraryListsMemo()

    struct Stamp: Equatable {
        let count: Int
        let first: String?
        let last: String?
    }

    struct ArtistRow: Identifiable {
        let name: String
        let count: Int
        var id: String { name }
    }

    private var songStamp: Stamp?
    private var songLists: [String: [MediaItem]] = [:]
    private var artistStamp: Stamp?
    private var artistRows: [ArtistRow] = []
    private(set) var songsGeneration = 0
    private var albumStamp: Stamp?
    private var albumList: [LocalAlbum] = []
    private var bag: [AnyCancellable] = []

    private init() {
        LocalSearchIndex.shared.$songs.sink { [weak self] _ in
            self?.songStamp = nil
            self?.artistStamp = nil
            self?.songsGeneration += 1
        }.store(in: &bag)
        MediaLibrary.shared.$albums.sink { [weak self] _ in
            self?.albumStamp = nil
        }.store(in: &bag)
    }

    func songs(from source: [MediaItem], artist: String?, sort: String,
               build: ([MediaItem]) -> [MediaItem]) -> [MediaItem] {
        let stamp = Stamp(count: source.count, first: source.first?.id, last: source.last?.id)
        if songStamp != stamp {
            songStamp = stamp
            songLists = [:]
        }
        let key = sort + "|" + (artist ?? "")
        if let hit = songLists[key] { return hit }
        let base = artist.map { name in source.filter { $0.artistName == name } } ?? source
        let built = build(base)
        songLists[key] = built
        return built
    }

    func artists(from source: [MediaItem]) -> [ArtistRow] {
        refreshArtists(from: source)
        return artistRows
    }

    private func refreshArtists(from source: [MediaItem]) {
        let stamp = Stamp(count: source.count, first: source.first?.id, last: source.last?.id)
        if artistStamp == stamp { return }
        var counts: [String: Int] = [:]
        for song in source {
            counts[song.libraryArtist, default: 0] += 1
        }
        artistRows = counts
            .map { ArtistRow(name: $0.key, count: $0.value) }
            .sorted {
                if $0.count != $1.count { return $0.count > $1.count }
                return $0.name.localizedStandardCompare($1.name) == .orderedAscending
            }
        artistStamp = stamp
    }

    func albumsByTitle(_ source: [LocalAlbum]) -> [LocalAlbum] {
        let stamp = Stamp(count: source.count, first: source.first?.id, last: source.last?.id)
        if albumStamp == stamp { return albumList }
        albumList = source.sorted {
            $0.title.localizedStandardCompare($1.title) == .orderedAscending
        }
        albumStamp = stamp
        return albumList
    }
}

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
    private var player: PlaybackCoordinator { MusicBackend.shared.player }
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
    @State private var sortRaw = FileDefaults.shared.string(forKey: "AMRLibrarySongsSort") ?? Sort.recent.rawValue

    private var sort: Sort {
        Sort(rawValue: sortRaw) ?? .recent
    }

    private var items: [MediaItem] {
        LibraryListsMemo.shared.songs(from: index.songs, artist: artistFilter, sort: sortRaw) { all in
            ordered(all)
        }
    }

    private func ordered(_ all: [MediaItem]) -> [MediaItem] {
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
        let items = self.items
        return Group {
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
                            Button { ShareKit.present([ShareText.card(song.title, song.artistName)]) } label: {
                                Label("Share…", systemImage: "square.and.arrow.up")
                            }
                        }
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                // Monochrome row menus (setting-gated). The toolbar sort
                // button rides along — also monochrome, as intended.
                .plainMenuTint()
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
                    FileDefaults.shared.set(newValue, forKey: "AMRLibrarySongsSort")
                }
            }
        }
        .background(Color.black)
        // Pushed from an artist row, the title IS the artist (Apple does the
        // same for its artist→songs drill-down).
        .navigationTitle(artistFilter ?? "Songs")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .sheet(item: $pendingAdd) { add in AddToPlaylistSheet(items: add.items) }
        .preferredColorScheme(.dark)
    }

    private func play(_ song: MediaItem) {
        // The queue is the SORTED list, so next/previous follow the sort the
        // user is looking at.
        let queue = items
        Task { try? await player.play(song, queue: queue) }
    }

    private func songRow(_ song: MediaItem) -> some View {
        HStack(spacing: 12) {
            ArtworkView(url: song.artworkURL, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 7) {
                    Text(song.displayTitle).foregroundStyle(.white).lineLimit(1)
                    if song.isExplicit {
                        Text("E")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.white.opacity(0.55))
                            .padding(2)
                            .background(RoundedRectangle(cornerRadius: 2.5).fill(.white.opacity(0.16)))
                    }
                }
                Text(song.displayArtist)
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

struct ArtistAvatar: View {
    let name: String
    @ObservedObject private var index = LocalSearchIndex.shared

    @MainActor
    private final class Memo {
        var generation = -1
        var urls: [String: URL?] = [:]
    }
    private static let memo = Memo()

    private var artworkURL: URL? {
        let memo = Self.memo
        let generation = LibraryListsMemo.shared.songsGeneration
        if memo.generation != generation {
            memo.generation = generation
            memo.urls = [:]
        }
        if let hit = memo.urls[name] { return hit }
        let found = index.songs.first { $0.libraryArtist == name }?.artworkURL
        memo.urls[name] = .some(found)
        return found
    }

    var body: some View {
        ArtworkView(url: artworkURL, size: 44, circular: true)
    }
}

/// One row per artist name across the local library, most tracks first —
/// opening it filters the Songs list to that artist.
struct LibraryArtistsView: View {
    @ObservedObject private var index = LocalSearchIndex.shared

    private var rows: [LibraryListsMemo.ArtistRow] {
        LibraryListsMemo.shared.artists(from: index.songs)
    }

    var body: some View {
        let rows = self.rows
        return Group {
            if rows.isEmpty {
                ContentUnavailableView("No Artists", systemImage: "music.mic",
                                       description: Text("Import music to see artists here."))
            } else {
                List {
                    ForEach(rows) { row in
                        NavigationLink {
                            LocalArtistCatalogView(artistName: row.name)
                        } label: {
                            HStack(spacing: 12) {
                                // Circle-cropped artist art like the app's
                                // artist rows, falling back to the first
                                // track's cover.
                                ArtistAvatar(name: row.name)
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
        .usesToolbarBackgroundSetting()
        .preferredColorScheme(.dark)
    }

}

// MARK: - Albums

/// The full album grid (Library's "Recently Added" shows a subset, newest
/// first) — this view is ALL albums, alphabetized, zooming into the same
/// LocalAlbumView the grid does.
struct LibraryAlbumsView: View {
    @ObservedObject private var library = MediaLibrary.shared
    @ObservedObject private var mod = ModSettings.shared
    @Namespace private var zoomNS
    @State private var catchGrid = AlbumCatchGrid()
    @Environment(\.verticalSizeClass) private var vSize
    /// REAL grid content width (see LibraryView): the screen is not the grid —
    /// landscape safe-area insets shave ~94pt off, and a screen-derived tile
    /// overflowed its flexible column (the overlapping albums).
    @State private var gridWidth: CGFloat = 0
    @State private var removeSaved: LocalAlbum?
    @State private var pendingAdd: PendingPlaylistAdd?

    /// Landscape (compact height) doubles the portrait column setting
    /// (cap 6) — the wide screen fits twice the tiles at the same size.
    /// Labels follow tile size, not count: a landscape 4-wide tile is
    /// ~190pt and keeps its names; a portrait 4-wide tile is ~78pt and
    /// keeps mini names.
    private var effectiveColumnCount: Int {
        vSize == .compact ? min(gridColumnCount * 2, 6) : gridColumnCount
    }

    /// Albums grid density from Settings (2, 3 or 4 columns) — the same
    /// setting Library's Recently Added grid reads. Was hardcoded 2.
    private var gridColumnCount: Int { [2, 3, 4].contains(mod.libraryGridColumns) ? mod.libraryGridColumns : 2 }
    private var gridColumns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: MediaGrid.gap, alignment: .leading),
            count: effectiveColumnCount
        )
    }
    private var cellWidth: CGFloat {
        let spacing = MediaGrid.gap * CGFloat(effectiveColumnCount - 1)
        let available = gridWidth > 1 ? gridWidth : (UIScreen.main.bounds.width - 40.0)
        return (available - spacing) / CGFloat(effectiveColumnCount)
    }

    var body: some View {
        let sortedAlbums = LibraryListsMemo.shared.albumsByTitle(library.albums)
        return Group {
            if sortedAlbums.isEmpty {
                ContentUnavailableView("No Albums", systemImage: "square.stack",
                                       description: Text("Import music to see albums here."))
            } else {
                let firstAlbumID = sortedAlbums.first?.id
                ScrollView {
                    LazyVGrid(columns: gridColumns, spacing: MediaGrid.gap) {
                        ForEach(sortedAlbums) { album in
                            NavigationLink {
                                LocalAlbumView(album: album)
                                    .navigationTransition(.zoom(sourceID: album.id, in: zoomNS))
                                    .catchablePage(album.id, in: catchGrid)
                        } label: {
                            LibraryAlbumCell(album: album, width: cellWidth, showLabels: cellWidth >= 70)
                                .matchedTransitionSource(id: album.id, in: zoomNS)
                                .catchTileFrame(album.id, in: catchGrid)
                        }
                        .buttonStyle(.plain)
                        // UI lift, not an image card: no custom preview (the
                        // platter rounds it like a photo). The lift silhouette
                        // is squared so the art's top corners read square.
                        .contentShape(.contextMenuPreview, Rectangle())
                        .popoverTip(album.id == firstAlbumID ? LongPressTip() : nil, arrowEdge: .top)
                        .contextMenu {
                            LocalAlbumMenu(album: album,
                                           onAddToPlaylist: { items in
                                               // Defer: the menu's own dismissal cancels a same-tick sheet.
                                               DispatchQueue.main.async { pendingAdd = PendingPlaylistAdd(items: items) }
                                           },
                                           onDelete: { removeSaved = $0 })
                            // The tip retires when the menu opens. (A simultaneous long-press
                            // on the tile did it before and swallowed taps, owner.)
                            .onAppear { LongPressTip().invalidate(reason: .actionPerformed) }
                        }
                        .plainMenuTint()
                        }
                    }
                    .catchesClosingAlbums(sortedAlbums, grid: catchGrid, title: \.title) { album in
                        LocalAlbumView(album: album)
                            .navigationTransition(.zoom(sourceID: album.id, in: zoomNS))
                    }
                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { gridWidth = $0 }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                }
            }
        }
        .background(Color.black)
        .albumDeleteAlerts($removeSaved)
        .sheet(item: $pendingAdd) { AddToPlaylistSheet(items: $0.items) }
        .navigationTitle("Albums")
        .navigationBarTitleDisplayMode(.inline)
        .usesToolbarBackgroundSetting()
        .preferredColorScheme(.dark)
    }
}

/// The one Library album tile (Library tab grid + Albums list), traced from
/// Apple's: title 13pt medium white, artist 13pt `Palette.gridSubtitle`.
struct LibraryAlbumCell: View {
    let album: LocalAlbum
    /// Tile width (the grid column's exact width) + whether names show.
    var width: CGFloat = 169
    var showLabels: Bool = true

    var body: some View {
        let tight = width < 100
        // Labels shrink with the tile but not without limit: a 3-column tile
        // keeps ~9.8pt names instead of the raw ratio's 8.4pt.
        let labelScale = max(0.75, width / 169.0)
        // Apple's traced corner is +1pt rounder than the proportional ratio
        // at 169pt (measured 19px vs our 16px on the top-left arc).
        let corner = width * 0.04 + 1
        VStack(alignment: .leading, spacing: tight ? 4 : 0) {
            ArtworkView(url: album.artworkURL, size: width, cornerRadius: corner)
                .animatedCover(album: album.title, artist: album.artistName, cornerRadius: corner)
            if showLabels {
                // Library is where download lives (not the album screen);
                // the icon's three states live in AlbumDownloadIcon.
                LibraryAlbumLabels(album: album, labelScale: labelScale)
                    .padding(.top, tight ? 0 : 7)
            }
        }
        .frame(width: width, alignment: .leading)
    }
}

/// Name/artist labels plus the download state. This is the only part of an
/// album tile that watches download progress, so a tick redraws these
/// labels and not the artwork.
struct LibraryAlbumLabels: View {
    let album: LocalAlbum
    let labelScale: CGFloat
    @ObservedObject private var downloader = OfflineDownloadManager.shared

    var body: some View {
                HStack(alignment: .top, spacing: 6) {
                    if let progress = meanDownloadProgress(for: album.tracks) {
                        // Downloading: a progress slider stands in for the
                        // names until the tracks land. Names never truncate.
                        Slider(value: .constant(progress), in: 0...1)
                            .tint(Palette.pillIcon)
                            .disabled(true)
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(album.title)
                                .font(.system(size: 13 * labelScale, weight: .medium))
                                .foregroundStyle(.white)
                            Text(album.artistName)
                                .font(.system(size: 13 * labelScale))
                                .foregroundStyle(Palette.gridSubtitle)
                                .padding(.top, 2)
                        }
                    }
                    Spacer(minLength: 0)
                    AlbumDownloadIcon(tracks: album.tracks, label: album.title)
                }
    }
}

// MARK: - Rich Local Artist Catalog View (1:1 Tracker layout for local artists)

/// Local artist screen modeled 1:1 on `ArtistCatalogView` (HomeExploreView.swift):
/// pinned top search bar, era/album sections with a 320pt centered square
/// cover banner, 22pt bold white section headers, centered subtitle metadata,
/// and traced AlbumDetailView song rows.
enum ArtistAlbumGroup: String, CaseIterable, Identifiable {
    case albums = "Albums"
    case singles = "Singles and EPs"
    case compilations = "Compilations"
    case featured = "Featured on"

    var id: String { rawValue }

    static let epTrackLimit = 6

    static func of(_ album: LocalAlbum, artist: String) -> ArtistAlbumGroup {
        let owner = ArtistCredits.primary(album.artistName).trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let target = ArtistCredits.primary(artist).trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if owner == "various artists" { return .compilations }
        guard owner == target else { return .featured }
        return album.tracks.count <= epTrackLimit ? .singles : .albums
    }
}

struct ArtistCustomGroup: Codable, Identifiable, Equatable {
    let id: String
    var name: String
    var albumIDs: [String]
}

enum ArtistPagePlaceholders {
    #if DEBUG
    static let count = 2
    #else
    static let count = 0
    #endif
}

enum ArtistPage: Hashable {
    case group(ArtistAlbumGroup)
    case custom(String)
    case placeholder(Int)

    var customID: String? {
        if case .custom(let id) = self { return id }
        return nil
    }
}

@MainActor
final class ArtistCustomGroups: ObservableObject {
    static let shared = ArtistCustomGroups()
    private static let storageKey = "artist.groups.v1"
    @Published private var byArtist: [String: [ArtistCustomGroup]]

    init() {
        let data = UserDefaults.standard.data(forKey: Self.storageKey) ?? Data()
        byArtist = (try? JSONDecoder().decode([String: [ArtistCustomGroup]].self, from: data)) ?? [:]
    }

    func groups(for artist: String) -> [ArtistCustomGroup] {
        byArtist[Self.key(artist)] ?? []
    }

    @discardableResult
    func add(name: String, albumIDs: [String], for artist: String) -> String {
        let id = UUID().uuidString
        byArtist[Self.key(artist), default: []].append(ArtistCustomGroup(id: id, name: name, albumIDs: albumIDs))
        save()
        return id
    }

    func remove(id: String, for artist: String) {
        byArtist[Self.key(artist)]?.removeAll { $0.id == id }
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(byArtist) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    private static func key(_ artist: String) -> String {
        ArtistCredits.primary(artist).trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}

struct ArtistGroupAlbumChoice: Identifiable {
    let id: String
    let title: String
    let subtitle: String
}

private struct NewArtistGroupSheet: View {
    let choices: [ArtistGroupAlbumChoice]
    let onSave: (String, [String]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var picked: Set<String> = []

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !picked.isEmpty
    }

    var body: some View {
        NavigationStack {
            List(selection: $picked) {
                Section {
                    TextField("Group name", text: $name)
                }
                Section("Albums") {
                    ForEach(choices) { choice in
                        VStack(alignment: .leading) {
                            Text(choice.title)
                            Text(choice.subtitle)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .tag(choice.id)
                    }
                }
            }
            .environment(\.editMode, .constant(.active))
            .controlAccent()
            .navigationTitle("New Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        onSave(name.trimmingCharacters(in: .whitespacesAndNewlines),
                               choices.map(\.id).filter(picked.contains))
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
        .tint(nil)
        .preferredColorScheme(.dark)
    }
}

struct LocalArtistCatalogView: View {
    let artistName: String

    @ObservedObject private var library = MediaLibrary.shared
    @ObservedObject private var index = LocalSearchIndex.shared
    private var player: PlaybackCoordinator { MusicBackend.shared.player }
    @ObservedObject private var favorites = FavoritesStore.shared
    @ObservedObject private var customStore = ArtistCustomGroups.shared
    @State private var filter = ""
    @State private var pendingAdd: PendingPlaylistAdd?
    @State private var selected: ArtistPage = .group(.albums)
    @State private var showNewGroup = false
    @State private var drag = PageSwipeDrag()

    private struct EraSection: Identifiable {
        let id: String
        let name: String
        let subtitle: String
        let coverURL: URL?
        let tracks: [MediaItem]
        let group: ArtistAlbumGroup
        let albumID: String?
    }

    private func isBy(_ track: MediaItem) -> Bool {
        let target = artistName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let primary = ArtistCredits.primary(artistName).lowercased()
        return track.libraryArtist.lowercased() == primary
            || track.artistName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == target
            || (track.albumArtistName?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == target)
    }

    private var artistTracks: [MediaItem] {
        index.songs.filter(isBy)
    }

    private var searchedTracks: [MediaItem] {
        let needle = filter.trimmingCharacters(in: .whitespacesAndNewlines)
        return artistTracks.filter { track in
            guard !needle.isEmpty else { return true }
            return track.title.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
                || (track.albumTitle?.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil)
        }
    }

    private func sections(from tracks: [MediaItem]) -> [EraSection] {
        let grouped = Dictionary(grouping: tracks) { track -> String in
            let trimmed = track.albumTitle?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return trimmed.isEmpty ? "Singles & Unsorted" : trimmed
        }
        let sortedKeys = grouped.keys.sorted { a, b in
            if a == "Singles & Unsorted" { return false }
            if b == "Singles & Unsorted" { return true }
            let yearA = grouped[a]?.compactMap(\.year).first ?? 9999
            let yearB = grouped[b]?.compactMap(\.year).first ?? 9999
            if yearA != yearB { return yearA < yearB }
            return a.localizedStandardCompare(b) == .orderedAscending
        }
        return sortedKeys.compactMap { key in
            guard let rawTracks = grouped[key], !rawTracks.isEmpty else { return nil }
            let ordered = AlbumPresentation.canonicalOrder(rawTracks)
            let cover = ordered.compactMap(\.artworkURL).first
            let genre = ordered.compactMap(\.genre).first { !$0.isEmpty }
            let year = ordered.compactMap(\.year).first.map(String.init)
            let countLabel = "\(ordered.count) \(ordered.count == 1 ? "song" : "songs")"
            let sub = [genre, year, countLabel].compactMap { $0 }.joined(separator: " · ")
            let album = index.albums.first { $0.title == key && $0.tracks.contains(where: isBy) }
            return EraSection(id: key, name: key, subtitle: sub, coverURL: cover, tracks: ordered,
                              group: album.map { ArtistAlbumGroup.of($0, artist: artistName) } ?? .albums,
                              albumID: album?.id)
        }
    }

    private var pages: [ArtistPage] {
        let present = Set(sections(from: artistTracks).map(\.group))
        return ArtistAlbumGroup.allCases.filter(present.contains).map(ArtistPage.group)
            + customStore.groups(for: artistName).map { ArtistPage.custom($0.id) }
            + (0..<ArtistPagePlaceholders.count).map(ArtistPage.placeholder)
    }

    private func sections(for page: ArtistPage, in all: [EraSection]) -> [EraSection] {
        switch page {
        case .group(let group):
            return all.filter { $0.group == group }
        case .custom(let id):
            let ids = Set(customStore.groups(for: artistName).first { $0.id == id }?.albumIDs ?? [])
            return all.filter { $0.albumID.map(ids.contains) ?? false }
        case .placeholder:
            return []
        }
    }

    private var albumChoices: [ArtistGroupAlbumChoice] {
        sections(from: artistTracks).compactMap { section in
            section.albumID.map { ArtistGroupAlbumChoice(id: $0, title: section.name, subtitle: section.subtitle) }
        }
    }

    private func swipeChanged(_ dx: CGFloat) {
        let list = pages
        _ = drag.changed(dx, index: list.firstIndex(of: selected) ?? 0, count: list.count)
    }

    private func swipeEnded(_ velocity: CGFloat) {
        let list = pages
        let index = list.firstIndex(of: selected) ?? 0
        let target = drag.ended(velocity: velocity, index: index, count: list.count).target
        guard target != index else {
            withAnimation(PageSwipeLanding.settle) {
                drag.dragX = 0
            } completion: {
                drag.settled()
            }
            return
        }
        withAnimation(PageSwipeLanding.slide) {
            drag.dragX = drag.restingX
        } completion: {
            var instant = Transaction()
            instant.disablesAnimations = true
            withTransaction(instant) {
                guard drag.landed(target) else { return }
                selected = list[target]
            }
        }
    }

    private func pageScroll(_ page: ArtistPage, _ all: [EraSection]) -> some View {
        let list = sections(for: page, in: all)
        return ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(list) { section in
                    eraSectionView(section)
                }
                if case .placeholder(let n) = page {
                    Text("Placeholder page \(n + 1)")
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .padding(20)
                } else if list.isEmpty {
                    Text(filter.isEmpty ? "No songs for this artist." : "No tracks matched “\(filter)”.")
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .padding(20)
                }
            }
            .padding(.bottom, 60)
        }
        .id(page)
    }

    var body: some View {
        let list = pages
        let index = list.firstIndex(of: selected) ?? 0
        let shown: ArtistPage? = list.indices.contains(index) ? list[index] : nil
        let shownSections = sections(from: searchedTracks)
        let neighborIndex = drag.neighbor(of: index, count: list.count)
        return ZStack {
            pageScroll(shown ?? .group(.albums), shownSections)
                .offset(x: drag.dragX)
            if let neighborIndex {
                pageScroll(list[neighborIndex], shownSections)
                    .offset(x: drag.dragX + (neighborIndex > index ? 1 : -1) * drag.pageWidth)
                    .allowsHitTesting(false)
            }
        }
        .gesture(HorizontalPageSwipe(pageCount: list.count, onChanged: swipeChanged, onEnded: swipeEnded))
        .overlay {
            if list.count > 1 {
                StatsPageDots(count: list.count, index: index)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { drag.pageWidth = $0 }
        .background(Color.black)
        .navigationTitle(artistName)
        .navigationBarTitleDisplayMode(.large)
        .usesToolbarBackgroundSetting()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button { showNewGroup = true } label: {
                    Image(systemName: "plus")
                }
                .circularEllipsisChrome()
                .accessibilityLabel("New Group")
            }
            .usesToolbarBackgroundSetting()
            if let customID = shown?.customID {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button(role: .destructive) {
                            customStore.remove(id: customID, for: artistName)
                            selected = .group(.albums)
                        } label: {
                            Label("Delete Group", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .circularEllipsisChrome()
                    }
                    .plainMenuTint()
                }
                .usesToolbarBackgroundSetting()
            }
        }
        .searchable(text: $filter,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search \(artistName)")
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
        }
        .sheet(isPresented: $showNewGroup) {
            NewArtistGroupSheet(choices: albumChoices) { name, ids in
                let id = customStore.add(name: name, albumIDs: ids, for: artistName)
                selected = .custom(id)
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func eraSectionView(_ section: EraSection) -> some View {
        if let cover = section.coverURL {
            ArtworkView(url: cover, size: 320)
                .frame(width: 320, height: 320)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .artworkOutline(size: 320, cornerRadius: 10)
                .shadow(color: .black.opacity(0.5), radius: 20, y: 8)
                .frame(maxWidth: .infinity)
                .padding(.top, 26)
        }
        ArtistSectionHeader(title: section.name, subtitle: section.subtitle) {
            EraActionRow(items: section.tracks,
                         downloadItems: section.tracks,
                         onDownload: {
                             let streams = section.tracks.filter(AlbumDownloads.isStream)
                             Task { await OfflineDownloadManager.shared.downloadBatch(streams, label: section.name) }
                         })
        }

        ForEach(Array(section.tracks.enumerated()), id: \.element.id) { idx, track in
            trackRow(track: track, indexInEra: idx, sectionTracks: section.tracks)
        }
    }

    private func trackRow(track: MediaItem, indexInEra: Int, sectionTracks: [MediaItem]) -> some View {
        ZStack(alignment: .trailing) {
            Button {
                Task { try? await player.play(track, queue: sectionTracks) }
            } label: {
                VStack(spacing: 0) {
                    HStack(spacing: 13) {
                        Text("\(track.trackNumber ?? (indexInEra + 1))")
                            .font(.system(size: 16))
                            .foregroundStyle(Palette.trackNumber)
                            .frame(minWidth: 14, alignment: .center)
                        Text(track.displayTitle)
                            .font(.system(size: 17))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if let duration = track.duration, duration > 0 {
                            Text(String(format: "%d:%02d", Int(duration) / 60, Int(duration) % 60))
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .padding(.trailing, 28)
                        }
                    }
                    .padding(.top, 15.21)
                    .padding(.bottom, 15.43667)
                    .padding(.leading, 24)
                    .padding(.trailing, 26.67)

                    Rectangle()
                        .fill(Palette.separator)
                        .frame(height: 1)
                        .padding(.leading, 51)
                        .padding(.trailing, 20)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Menu {
                let isFav = favorites.isFavorite(songID: track.id)
                Button {
                    favorites.toggle(track)
                } label: {
                    Label(FavoriteSymbol.actionTitle(isFav),
                          systemImage: FavoriteSymbol.action(isFav))
                }
                Button {
                    player.playNext([track])
                } label: {
                    Label("Play Next", systemImage: "text.line.first.and.arrowtriangle.forward")
                }
                Button {
                    pendingAdd = PendingPlaylistAdd(items: [track])
                } label: {
                    Label("Add to Playlist…", systemImage: "text.badge.plus")
                }
                Button {
                    ShareKit.present([ShareText.card(track.title, track.artistName)])
                } label: {
                    Label("Share…", systemImage: "square.and.arrow.up")
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .plainMenuTint()
            .padding(.trailing, 12.17)
        }
    }
}
