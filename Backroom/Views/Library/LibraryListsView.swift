import SwiftUI
import TipKit

enum MediaGrid {
    static let gap: CGFloat = Design.Space.l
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
    private let foldedRecent = VersionedMemo<[LocalAlbum]>()
    private let artistLookups = VersionedMemo<LibraryArtistLookup>()
    private let artistIndexes = VersionedMemo<ArtistSongIndex>()
    private let recentQueue = VersionedMemo<[MediaItem]>()

    private init() {}

    func recentAlbums(_ state: LibraryState) -> [LocalAlbum] {
        foldedRecent.value(version: state.contentVersion) {
            AlbumVersions.folded(MediaLibrary.shared.recentAlbums)
        }
    }

    func recentSongs(_ state: LibraryState) -> [MediaItem] {
        recentQueue.value(version: state.contentVersion) {
            recentAlbums(state).flatMap { AlbumPresentation.canonicalOrder($0.tracks) }
        }
    }

    func libraryTracks(_ state: LibraryState) -> [MediaItem] {
        allIDs.value(version: state.contentVersion) {
            state.albumIDs.flatMap { id in state.album(id)?.tracks.map(\.id) ?? [] }
        }
        .compactMap { state.song($0) }
    }

    func songIDs(_ state: LibraryState, sort: String,
                 build: ([MediaItem]) -> [MediaItem]) -> [String] {
        songLists.value(version: state.contentVersion, key: sort) {
            build(libraryTracks(state)).map(\.id)
        }
    }

    func artistLookup(_ state: LibraryState) -> LibraryArtistLookup {
        artistLookups.value(version: state.contentVersion) { LibraryArtistLookup.make(state) }
    }

    func artistIndex(_ state: LibraryState) -> ArtistSongIndex {
        artistIndexes.value(version: state.contentVersion) { artistLookup(state).matchIndex() }
    }

    func artists(_ state: LibraryState) -> [ArtistRow] {
        artistRows.value(version: state.contentVersion) {
            artistLookup(state).named
                .map { ArtistRow(name: $0.key, count: $0.value.count) }
                .sorted {
                    if $0.count != $1.count { return $0.count > $1.count }
                    return $0.name.localizedStandardCompare($1.name) == .orderedAscending
                }
        }
    }
}

// The three Library nav lists (Artists / Albums / Songs) — pushed from
// LibraryView's nav rows, which were dead buttons. The reference app's Library tab
// owns these lists; every one here is the real library view of its section,
// not a placeholder. Rows reuse the established row menus (Add to Playlist…,
// Share…) so a library row behaves exactly like its Search twin.

// MARK: - Songs (with the persisted sort menu)

/// Every local track, sortable by title / artist / album / recently-added.
/// The choice persists (`AMRLibrarySongsSort`) so the list opens the way the
/// user left it — the reference app's own behavior for this screen.
struct LibrarySongsView: View {
    private let state = LibraryState.shared
    private var player: PlaybackCoordinator { MusicBackend.shared.player }
    @State private var pendingAdd: PendingPlaylistAdd?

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
        LibraryListsMemo.shared.songIDs(state, sort: sortRaw) { all in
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
            let place = albumPlace()
            return all.sorted {
                let artist = $0.artistName.localizedStandardCompare($1.artistName)
                if artist != .orderedSame { return artist == .orderedAscending }
                return Self.albumOrder($0, $1, place)
            }
        case .album:
            let place = albumPlace()
            return all.sorted { Self.albumOrder($0, $1, place) }
        }
    }

    private func albumPlace() -> [String: Int] {
        var place: [String: Int] = [:]
        for (index, id) in state.albumIDs.enumerated() {
            for track in state.album(id)?.tracks ?? [] where place[track.id] == nil { place[track.id] = index }
        }
        return place
    }

    private static func albumOrder(_ a: MediaItem, _ b: MediaItem, _ place: [String: Int]) -> Bool {
        let title = (a.albumTitle ?? "").localizedStandardCompare(b.albumTitle ?? "")
        if title != .orderedSame { return title == .orderedAscending }
        return (place[a.id] ?? 0, a.discNumber ?? 1, a.trackNumber ?? 9999)
            < (place[b.id] ?? 0, b.discNumber ?? 1, b.trackNumber ?? 9999)
    }

    var body: some View {
        let items = self.items
        return Group {
            if items.isEmpty {
                ContentUnavailableView("No Songs", icon: "music.note",
                                       description: Text("Import music into the Music folder to see it here."))
            } else {
                List {
                    ForEach(items) { song in
                        Button { play(song) } label: {
                            LibrarySongRow(song: song)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button { pendingAdd = PendingPlaylistAdd(items: [song]) } label: {
                                Label("Add to Playlist…", icon: "text.badge.plus")
                            }
                            Button { ShareKit.song(song) } label: {
                                Label("Share…", icon: "square.and.arrow.up")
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
                        TopBarMenu(systemName: "arrow.up.arrow.down", label: "Sort") {
                            Picker("Sort By", selection: $sortRaw) {
                                ForEach(Sort.allCases) { option in
                                    Text(option.label).tag(option.rawValue)
                                }
                            }
                        }
                    }
                }
                .onChange(of: sortRaw) { _, newValue in
                    FileDefaults.shared.set(newValue, forKey: "AMRLibrarySongsSort")
                }
            }
        }
        .background(Color.black)
        .navigationTitle("Songs")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .sheet(item: $pendingAdd) { add in AddToPlaylistSheet(items: add.items) }
        .preferredColorScheme(.dark)
    }

    private func play(_ song: MediaItem) {
        // The queue is the SORTED list, so next/previous follow the sort the
        // user is looking at.
        let queue = items
        Task { try? await player.play(song, queue: queue) }
    }
}

// MARK: - Artists

struct LibraryArtistsView: View {
    private let state = LibraryState.shared

    private var rows: [LibraryListsMemo.ArtistRow] {
        LibraryListsMemo.shared.artists(state)
    }

    var body: some View {
        let rows = self.rows
        return Group {
            if rows.isEmpty {
                ContentUnavailableView("No Artists", icon: "music.mic",
                                       description: Text("Import music to see artists here."))
            } else {
                List {
                    ForEach(rows) { row in
                        NavigationLink {
                            LocalArtistCatalogView(artistName: row.name)
                        } label: {
                            HStack(spacing: Design.Space.l) {
                                ArtistPhotoView(name: row.name, size: 44)
                                Text(row.name).foregroundStyle(.white).lineLimit(1)
                                Spacer(minLength: 8)
                                Text("\(row.count)")
                                    .font(.system(size: Design.TextSize.footnote))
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
        .hidesToolbarBackground()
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
    @ObservedObject private var historyLanding = PlayHistoryStore.shared.landing
    private var albumSort: Binding<AlbumSortChoice> {
        Binding(get: { AlbumSortChoice(raw: albumSortRaw) }, set: { albumSortRaw = $0.raw })
    }
    private var foldedAlbums: [LocalAlbum] {
        LibraryListsMemo.shared.recentAlbums(state)
    }
    private var shownAlbums: [LocalAlbum] {
        let choice = albumSort.wrappedValue
        let saved = choice.sort == .custom ? AlbumOrder.decode(albumOrderRaw) : []
        return AlbumOrder.arrange(foldedAlbums, choice: choice, saved: saved)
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
                ContentUnavailableView("No Albums", icon: "square.stack",
                                       description: Text("Import music to see albums here."))
            } else if editing {
                ScrollView {
                    ReorderGrid(items: sortedAlbums, columns: gridColumns, spacing: MediaGrid.gap,
                                onReorder: { albumOrderRaw = AlbumOrder.encode($0) },
                                onMerge: { dragged, into in pendingMerge = PendingAlbumMerge(dragged: dragged, into: into) }) { album in
                        LibraryAlbumCell(album: album, width: cellWidth, showLabels: cellWidth >= 70)
                    }
                    .padding(.horizontal, Design.Page.side)
                    .padding(.top, Design.Space.l)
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
                    .padding(.horizontal, Design.Page.side)
                    .padding(.top, Design.Space.l)
                }
            }
        }
        .background(Color.black)
        .albumDeleteAlerts($removeSaved)
        .albumMergeAlert($pendingMerge)
        .sheet(item: $pendingAdd) { AddToPlaylistSheet(items: $0.items) }
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                LibraryAlbumsTools(choice: albumSort, editing: $editing, onBeginEditing: {
                    albumOrderRaw = AlbumOrder.encode(shownAlbums.map(\.id))
                    albumSortRaw = AlbumSort.custom.rawValue
                })
            }
        }
        .task(id: state.contentVersion) { coverColors.warm(foldedAlbums.map(\.artworkURL)) }
        .navigationTitle("Albums")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .preferredColorScheme(.dark)
    }
}

/// The one Library album tile (Library tab grid + Albums list), traced from
/// the reference app's: title 13pt medium white, artist 13pt `Palette.gridSubtitle`.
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
        // The reference app's traced corner is +1pt rounder than the proportional ratio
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
                    .padding(.top, tight ? 0 : Design.Library.albumCellLabelTop)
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
                HStack(alignment: .top, spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        TileLabel(text: album.title, font: .footnote.weight(.medium).scaled(by: labelScale), color: .white)
                        TileLabel(text: album.artistName, font: .footnote.scaled(by: labelScale), color: Palette.gridSubtitle)
                            .padding(.top, Design.Space.xxs)
                    }
                    AlbumDownloadIcon(tracks: album.tracks, label: album.title)
                }
    }
}

struct FittedMarquee: View {
    let text: String
    let size: CGFloat
    let weight: Font.Weight
    let color: Color
    var hugs = false
    @State private var width: CGFloat = 0
    @State private var natural: CGFloat = 0

    var body: some View {
        MarqueeText(text: text, size: size, weight: weight, color: color, visibleWidth: width, repeatDelay: 40, edgeFade: 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .clipped()
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            .onPreferenceChange(MarqueeWidthKey.self) { natural = $0 }
            .frame(maxWidth: hugs && natural > 0 ? natural + 2 : .infinity, alignment: .leading)
    }
}
