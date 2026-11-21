import SwiftUI
import TipKit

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
    @State private var sortRaw = FileDefaults.shared.string(forKey: "AMRLibrarySongsSort") ?? Sort.recent.rawValue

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
        Task { try? await player.play(song, queue: items) }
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
        for song in index.songs { counts[song.libraryArtist, default: 0] += 1 }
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
                            LocalArtistCatalogView(artistName: row.name)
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
        .usesToolbarBackgroundSetting()
        .preferredColorScheme(.dark)
    }

    private func artwork(for artist: String) -> URL? {
        index.songs.first { $0.libraryArtist == artist }?.artworkURL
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
    @State private var tileFrames = TileFrames()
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
            repeating: GridItem(.flexible(), spacing: LibraryAlbumCell.gridGap, alignment: .leading),
            count: effectiveColumnCount
        )
    }
    private var cellWidth: CGFloat {
        let spacing = LibraryAlbumCell.gridGap * CGFloat(effectiveColumnCount - 1)
        let available = gridWidth > 1 ? gridWidth : (UIScreen.main.bounds.width - 40.0)
        return (available - spacing) / CGFloat(effectiveColumnCount)
    }

    var body: some View {
        Group {
            if library.albums.isEmpty {
                ContentUnavailableView("No Albums", systemImage: "square.stack",
                                       description: Text("Import music to see albums here."))
            } else {
                let firstAlbumID = library.albums.min {
                    $0.title.localizedStandardCompare($1.title) == .orderedAscending
                }?.id
                ScrollView {
                    LazyVGrid(columns: gridColumns, spacing: LibraryAlbumCell.gridGap) {
                        ForEach(library.albums.sorted {
                            $0.title.localizedStandardCompare($1.title) == .orderedAscending
                        }) { album in
                            NavigationLink {
                                LocalAlbumView(album: album)
                                    .navigationTransition(.zoom(sourceID: album.id, in: zoomNS))
                        } label: {
                            LibraryAlbumCell(album: album, width: cellWidth, showLabels: cellWidth >= 70)
                                .matchedTransitionSource(id: album.id, in: zoomNS)
                                .tileFrame(album.id, in: tileFrames)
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
                    .reopensTilesTappedDuringPop(library.albums, frames: tileFrames) { album in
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
    /// The one gap between album tiles, across and down, in every album grid.
    static let gridGap: CGFloat = 12
    /// Re-renders the cell as download jobs progress and finish.
    @ObservedObject private var downloader = OfflineDownloadManager.shared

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
                .padding(.top, tight ? 0 : 7)
            }
        }
        .frame(width: width, alignment: .leading)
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

struct LocalArtistCatalogView: View {
    let artistName: String

    @ObservedObject private var library = MediaLibrary.shared
    @ObservedObject private var index = LocalSearchIndex.shared
    @ObservedObject private var player = MusicBackend.shared.player
    @ObservedObject private var favorites = FavoritesStore.shared
    @State private var filter = ""
    @State private var pendingAdd: PendingPlaylistAdd?
    @State private var selected: ArtistAlbumGroup = .albums
    @State private var dragX: CGFloat = 0
    @State private var pageWidth: CGFloat = 390

    private struct EraSection: Identifiable {
        let id: String
        let name: String
        let subtitle: String
        let coverURL: URL?
        let tracks: [MediaItem]
        let group: ArtistAlbumGroup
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
            let group = index.albums
                .first { $0.title == key && $0.tracks.contains(where: isBy) }
                .map { ArtistAlbumGroup.of($0, artist: artistName) } ?? .albums
            return EraSection(id: key, name: key, subtitle: sub, coverURL: cover,
                              tracks: ordered, group: group)
        }
    }

    private var pageGroups: [ArtistAlbumGroup] {
        let present = Set(sections(from: artistTracks).map(\.group))
        return ArtistAlbumGroup.allCases.filter(present.contains)
    }

    private func swipeChanged(_ dx: CGFloat) {
        let pages = pageGroups
        let index = pages.firstIndex(of: selected) ?? 0
        let canMove = dx < 0 ? index < pages.count - 1 : index > 0
        dragX = canMove ? dx : dx / 4
    }

    private func swipeEnded() {
        let pages = pageGroups
        let index = pages.firstIndex(of: selected) ?? 0
        let step = dragX < -pageWidth * 0.15 ? 1 : (dragX > pageWidth * 0.15 ? -1 : 0)
        let target = index + step
        guard step != 0, pages.indices.contains(target) else {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { dragX = 0 }
            return
        }
        withAnimation(.spring(response: 0.2, dampingFraction: 0.9)) {
            dragX = CGFloat(-step) * pageWidth
        } completion: {
            var instant = Transaction()
            instant.disablesAnimations = true
            withTransaction(instant) {
                selected = pages[target]
                dragX = 0
            }
        }
    }

    private func pageScroll(_ group: ArtistAlbumGroup, _ all: [EraSection]) -> some View {
        let list = all.filter { $0.group == group }
        return ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(list) { section in
                    eraSectionView(section)
                }
                if list.isEmpty {
                    Text(filter.isEmpty ? "No songs for this artist." : "No tracks matched “\(filter)”.")
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .padding(20)
                }
            }
            .padding(.bottom, 60)
        }
        .id(group)
    }

    var body: some View {
        let pages = pageGroups
        let index = pages.firstIndex(of: selected) ?? 0
        let shown = pages.indices.contains(index) ? pages[index] : .albums
        let shownSections = sections(from: searchedTracks)
        let neighborIndex = index + (dragX < 0 ? 1 : -1)
        return ZStack {
            pageScroll(shown, shownSections)
                .offset(x: dragX)
            if dragX != 0, pages.indices.contains(neighborIndex) {
                pageScroll(pages[neighborIndex], shownSections)
                    .offset(x: dragX + (dragX < 0 ? pageWidth : -pageWidth))
                    .allowsHitTesting(false)
            }
        }
        .gesture(HorizontalPageSwipe(onChanged: swipeChanged, onEnded: swipeEnded))
        .overlay {
            if pages.count > 1 {
                StatsPageDots(count: pages.count, index: index)
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { pageWidth = $0 }
        .background(Color.black)
        .navigationTitle(pages.isEmpty ? artistName : shown.rawValue)
        .navigationBarTitleDisplayMode(.large)
        .usesToolbarBackgroundSetting()
        .searchable(text: $filter,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search \(artistName)")
        .sheet(item: $pendingAdd) { add in
            AddToPlaylistSheet(items: add.items)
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
        HStack(alignment: .firstTextBaseline) {
            Text(section.name)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color.white)
            Spacer()
            Button {
                guard let first = section.tracks.first else { return }
                Task { try? await player.play(first, queue: section.tracks) }
            } label: {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(Palette.pillIcon)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 26)

        if !section.subtitle.isEmpty {
            Text(section.subtitle)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Palette.secondaryText)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.top, 4)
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
                    Label(isFav ? "Unfavorite" : "Favorite",
                          systemImage: isFav ? "star.slash" : "star")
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
                    ShareKit.present(["\(track.title) — \(track.artistName)"])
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
