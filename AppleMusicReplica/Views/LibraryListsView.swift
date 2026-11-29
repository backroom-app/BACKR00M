import SwiftUI
import TipKit

enum MediaGrid {
    static let gap: CGFloat = 12
}

@MainActor
final class LibraryListsMemo {
    static let shared = LibraryListsMemo()

    struct ArtistRow: Identifiable {
        let name: String
        let count: Int
        var id: String { name }
    }

    private let allIDs = VersionedMemo<[String]>()
    private let songLists = VersionedMemo<[String]>()
    private let artistRows = VersionedMemo<[ArtistRow]>()
    private let albumList = VersionedMemo<[String]>()

    private init() {}

    func libraryTracks(_ state: LibraryState) -> [MediaItem] {
        allIDs.value(version: state.contentVersion) {
            state.albumIDs.flatMap { id in state.album(id)?.tracks.map(\.id) ?? [] }
        }
        .compactMap { state.song($0) }
    }

    func songIDs(_ state: LibraryState, artist: String?, sort: String,
                 build: ([MediaItem]) -> [MediaItem]) -> [String] {
        songLists.value(version: state.contentVersion, key: sort + "|" + (artist ?? "")) {
            let all = libraryTracks(state)
            return build(artist.map { name in all.filter { $0.artistName == name } } ?? all).map(\.id)
        }
    }

    func artists(_ state: LibraryState) -> [ArtistRow] {
        artistRows.value(version: state.contentVersion) {
            var counts: [String: Int] = [:]
            for song in libraryTracks(state) {
                counts[song.libraryArtist, default: 0] += 1
            }
            return counts
                .map { ArtistRow(name: $0.key, count: $0.value) }
                .sorted {
                    if $0.count != $1.count { return $0.count > $1.count }
                    return $0.name.localizedStandardCompare($1.name) == .orderedAscending
                }
        }
    }

    func albumIDsByTitle(_ state: LibraryState) -> [String] {
        albumList.value(version: state.contentVersion) {
            state.albumIDs
                .compactMap { state.album($0) }
                .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
                .map(\.id)
        }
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
    private let state = LibraryState.shared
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
        LibraryListsMemo.shared.songIDs(state, artist: artistFilter, sort: sortRaw) { all in
            ordered(all)
        }
        .compactMap { state.song($0) }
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
    private let state = LibraryState.shared

    private static let memo = VersionedMemo<URL?>()

    private var artworkURL: URL? {
        Self.memo.value(version: state.contentVersion, key: name) {
            LibraryListsMemo.shared.libraryTracks(state).first { $0.libraryArtist == name }?.artworkURL
        }
    }

    var body: some View {
        ArtworkView(url: artworkURL, size: 44, circular: true)
    }
}

/// One row per artist name across the local library, most tracks first —
/// opening it filters the Songs list to that artist.
struct LibraryArtistsView: View {
    private let state = LibraryState.shared

    private var rows: [LibraryListsMemo.ArtistRow] {
        LibraryListsMemo.shared.artists(state)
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
                        .contextMenu { ArtistMenu(name: row.name) }
                        .plainMenuTint()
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

struct LibraryAlbumsView: View {
    private let state = LibraryState.shared
    @FileStorage("amr.albumSort.v1") private var albumSortRaw = AlbumSort.recentlyAdded.rawValue
    @FileStorage("amr.albumCustomOrder.v1") private var albumOrderRaw = "[]"
    @State private var editing = false
    @State private var pendingMerge: PendingAlbumMerge?
    @ObservedObject private var coverColors = CoverColors.shared
    private static let foldedAlbums = VersionedMemo<[LocalAlbum]>()
    private var albumSort: Binding<AlbumSortChoice> {
        Binding(get: { AlbumSortChoice(raw: albumSortRaw) }, set: { albumSortRaw = $0.raw })
    }
    private var shownAlbums: [LocalAlbum] {
        let folded = Self.foldedAlbums.value(version: state.contentVersion) {
            AlbumVersions.folded(MediaLibrary.shared.recentAlbums)
        }
        return AlbumOrder.arrange(folded, choice: albumSort.wrappedValue, saved: AlbumOrder.decode(albumOrderRaw))
    }
    @ObservedObject private var mod = ModSettings.shared
    @State private var zoomGrid = AlbumZoomGrid()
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
        let sortedAlbums = shownAlbums
        return Group {
            if sortedAlbums.isEmpty {
                ContentUnavailableView("No Albums", systemImage: "square.stack",
                                       description: Text("Import music to see albums here."))
            } else if editing {
                ScrollView {
                    ReorderGrid(items: sortedAlbums, columns: gridColumns, spacing: MediaGrid.gap,
                                onReorder: { albumOrderRaw = AlbumOrder.encode($0) },
                                onMerge: { dragged, into in pendingMerge = PendingAlbumMerge(dragged: dragged, into: into) }) { album in
                        LibraryAlbumCell(album: album, width: cellWidth, showLabels: cellWidth >= 70)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                }
            } else {
                let firstAlbumID = sortedAlbums.first?.id
                ScrollView {
                    LazyVGrid(columns: gridColumns, spacing: MediaGrid.gap) {
                        ForEach(sortedAlbums) { album in
                            LibraryAlbumCell(album: album, width: cellWidth, showLabels: cellWidth >= 70,
                                             zoom: zoomGrid)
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
                    .albumZoomProbe(zoomGrid)
                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { gridWidth = $0 }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                }
            }
        }
        .background(Color.black)
        .albumDeleteAlerts($removeSaved)
        .albumMergeAlert($pendingMerge)
        .sheet(item: $pendingAdd) { AddToPlaylistSheet(items: $0.items) }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                LibraryAlbumsTools(choice: albumSort, editing: $editing, onBeginEditing: {
                    albumOrderRaw = AlbumOrder.encode(shownAlbums.map(\.id))
                    albumSortRaw = AlbumSort.custom.rawValue
                })
            }
        }
        .task(id: state.contentVersion) { coverColors.warm(shownAlbums.map(\.artworkURL)) }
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
    var zoom: AlbumZoomGrid?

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
                .albumZoomSource(album, in: zoom, side: width)
            if showLabels {
                // Library is where download lives (not the album screen);
                // the icon's three states live in AlbumDownloadIcon.
                LibraryAlbumLabels(album: album, labelScale: labelScale)
                    .padding(.top, tight ? 0 : 7)
            }
        }
        .frame(width: width, alignment: .leading)
        .albumZoomTap(album, in: zoom)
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
                    VStack(alignment: .leading, spacing: 0) {
                        FittedMarquee(text: album.title, size: 13 * labelScale, weight: .medium, color: .white)
                        FittedMarquee(text: album.artistName, size: 13 * labelScale, weight: .regular, color: Palette.gridSubtitle)
                            .padding(.top, 2)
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

    static func sections(page: Int, artist: String, cover: URL?) -> [LocalArtistSection] {
        (0..<2).map { album in
            let name = "Placeholder Album \(page * 2 + album + 1)"
            let tracks = (0..<(album == 0 ? 8 : 4)).map { song in
                MediaItem(id: "placeholder.\(page).\(album).\(song)", title: "Placeholder Song \(song + 1)",
                          artistName: artist, albumTitle: name, albumArtistName: artist,
                          duration: TimeInterval(150 + song * 17), artworkURL: cover,
                          source: .moduleTrack(moduleID: "placeholder", trackID: "\(page).\(album).\(song)"))
            }
            return LocalArtistSection(id: "placeholder.\(page).\(album)", name: name,
                                      subtitle: "\(2020 + album) · \(tracks.count) songs", coverURL: cover,
                                      tracks: tracks, group: .albums, albumID: nil)
        }
    }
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
            .listBoxGap()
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

    private let state = LibraryState.shared
    private var player: PlaybackCoordinator { MusicBackend.shared.player }
    @ObservedObject private var favorites = FavoritesStore.shared
    @ObservedObject private var customStore = ArtistCustomGroups.shared
    @State private var filter = ""
    @State private var pendingAdd: PendingPlaylistAdd?
    @State private var selected: ArtistPage = .group(.albums)
    @State private var linkedArtist: OnlineArtist?
    @State private var openArtistPage: OnlineArtist?
    @State private var showNewGroup = false
    @State private var swipe = PageSwipeState()

    @State private var model: (artist: String, sections: LocalArtistSections)?

    private typealias EraSection = LocalArtistSection

    private var all: LocalArtistSections {
        guard let model, model.artist == artistName, model.sections.version == state.contentVersion else {
            return LocalArtistSectionsCache.now(artist: artistName, state: state)
        }
        return model.sections
    }

    private var pages: [ArtistPage] {
        let present = Set(all.sections.map(\.group))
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
        case .placeholder(let n):
            return ArtistPagePlaceholders.sections(page: n, artist: artistName, cover: all.first?.coverURL)
        }
    }

    private var albumChoices: [ArtistGroupAlbumChoice] {
        all.sections.compactMap { section in
            section.albumID.map { ArtistGroupAlbumChoice(id: $0, title: section.name, subtitle: section.subtitle) }
        }
    }

    private func swipeChanged(_ dx: CGFloat) {
        let list = pages
        _ = swipe.grab(dx: dx, index: list.firstIndex(of: selected) ?? 0, count: list.count) { target in
            selected = list[target]
        }
    }

    private func swipeEnded(_ velocity: CGFloat) {
        let list = pages
        let index = list.firstIndex(of: selected) ?? 0
        _ = swipe.release(velocity: velocity, index: index, count: list.count) { target in
            selected = list[target]
        }
    }

    private func pageScroll(_ page: ArtistPage, _ all: [EraSection]) -> some View {
        let list = sections(for: page, in: all)
        return ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(list) { section in
                    eraSectionView(section)
                }
                if list.isEmpty {
                    Text(filter.isEmpty ? "No songs for this artist." : "No tracks matched “\(filter)”.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(20)
                }
            }
            .padding(.bottom, 60)
        }
    }

    var body: some View {
        let list = pages
        let index = list.firstIndex(of: selected) ?? 0
        let shown: ArtistPage? = list.indices.contains(index) ? list[index] : nil
        let shownSections = LocalArtistSectionsCache.searched(all, artist: artistName, search: filter).sections
        return ZStack {
            if list.isEmpty {
                pageScroll(.group(.albums), shownSections)
            }
            ForEach(Array(list.enumerated()), id: \.element) { position, page in
                pageScroll(page, shownSections)
                    .scrollDisabled(position != index)
                    .allowsHitTesting(position == index)
                    .pageSwipeShift(swipe, side: CGFloat(position - index))
            }
        }
        .pageSwipe(pageCount: list.count, onChanged: swipeChanged, onEnded: swipeEnded)
        .tabBarFollowsShownPage(index)
        .overlay {
            if list.count > 1 {
                StatsPageDots(count: list.count, index: index)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { swipe.drag.pageWidth = $0 }
        .task(id: "\(state.contentVersion)|\(artistName)") {
            let artist = artistName
            model = (artist, await LocalArtistSectionsCache.load(artist: artist, state: state))
        }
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
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        openArtistPage = linkedArtist
                    } label: {
                        Label("Open Artist Page", systemImage: "music.mic")
                    }
                    .disabled(linkedArtist == nil)
                    if let customID = shown?.customID {
                        Button(role: .destructive) {
                            customStore.remove(id: customID, for: artistName)
                            selected = .group(.albums)
                        } label: {
                            Label("Delete Group", systemImage: "trash")
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .circularEllipsisChrome()
                }
                .plainMenuTint()
            }
            .usesToolbarBackgroundSetting()
        }
        .navigationDestination(item: $openArtistPage) { OnlineArtistView(artist: $0) }
        .task(id: artistName) {
            linkedArtist = ArtistPageLink.cached(artistName)
            let name = artistName
            linkedArtist = await ArtistPageLink.find(name) ?? linkedArtist
            await ArtistPageLink.warm(name)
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

struct FittedMarquee: View {
    let text: String
    let size: CGFloat
    let weight: Font.Weight
    let color: Color
    @State private var width: CGFloat = 0

    var body: some View {
        MarqueeText(text: text, size: size, weight: weight, color: color, visibleWidth: width, repeatDelay: 40, edgeFade: 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .clipped()
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
    }
}
