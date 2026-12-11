import SwiftUI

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

struct ArtistAppleReleases: Equatable {
    var albums: [OnlineAlbum] = []
    var singles: [OnlineAlbum] = []
    var featured: [OnlineAlbum] = []

    var groups: Set<ArtistAlbumGroup> {
        var found: Set<ArtistAlbumGroup> = []
        if !albums.isEmpty { found.insert(.albums) }
        if !singles.isEmpty { found.insert(.singles) }
        if !featured.isEmpty { found.insert(.featured) }
        return found
    }

    func releases(in group: ArtistAlbumGroup?) -> [(album: OnlineAlbum, group: ArtistAlbumGroup)] {
        let all: [(album: OnlineAlbum, group: ArtistAlbumGroup)] = albums.map { (album: $0, group: ArtistAlbumGroup.albums) }
            + singles.map { (album: $0, group: ArtistAlbumGroup.singles) }
            + featured.map { (album: $0, group: ArtistAlbumGroup.featured) }
        return all.filter { group == nil || $0.group == group }
    }
}

enum ArtistPage: Hashable {
    case all
    case group(ArtistAlbumGroup)
    case custom(String)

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
            .fittedSheetHeights()
            .environment(\.editMode, .constant(.active))
            .controlAccent()
            .navigationTitle("New Group")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    TopBarCheckmark(label: "Save") {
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

struct ArtistTabBar: View {
    let titles: [String]
    let index: Int
    var deletable: Set<Int> = []
    var onDelete: (Int) -> Void = { _ in }
    let onSelect: (Int) -> Void
    @Namespace private var chips

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                GlassEffectContainer(spacing: Design.Space.m) {
                    HStack(spacing: Design.Space.m) {
                        ForEach(titles.indices, id: \.self) { i in
                            Text(titles[i])
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(i == index ? Color.black : Color.white)
                                .padding(.horizontal, Design.Library.artistTabHPad)
                                .padding(.vertical, Design.Library.artistTabVPad)
                                .background {
                                    if i == index {
                                        Capsule()
                                            .fill(Color.white)
                                            .matchedGeometryEffect(id: "selected", in: chips)
                                    }
                                }
                                .glassEffect(.regular.interactive(), in: .capsule)
                                .contentShape(Capsule())
                                .onTapGesture { onSelect(i) }
                                .contextMenu {
                                    if deletable.contains(i) {
                                        Button(role: .destructive) { onDelete(i) } label: {
                                            Label("Delete Group", icon: "trash")
                                        }
                                    }
                                }
                                .accessibilityAddTraits(i == index ? [.isButton, .isSelected] : .isButton)
                                .id(i)
                        }
                    }
                }
                .padding(.horizontal, Design.Space.xl)
                .padding(.vertical, Design.Space.s)
            }
            .animation(.snappy, value: index)
            .onChange(of: index) { _, new in
                withAnimation(.snappy) { proxy.scrollTo(new, anchor: .center) }
            }
        }
    }
}

struct ArtistYearIndex: View {
    let years: [Int]
    let onJump: (Int) -> Void
    @State private var current: Int?
    private let rowHeight: CGFloat = Design.Library.yearIndexRowHeight
    private let inset: CGFloat = Design.Space.s

    var body: some View {
        VStack(spacing: 0) {
            ForEach(years, id: \.self) { y in
                Text(String(y))
                    .font(.system(size: Design.Library.yearIndexFont, weight: .semibold))
                    .foregroundStyle(current == y ? Color.white : Palette.secondaryText)
                    .frame(height: rowHeight)
            }
        }
        .padding(.horizontal, Design.Space.s)
        .padding(.vertical, inset)
        .glassEffect(.regular, in: .capsule)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let row = min(max(Int((value.location.y - inset) / rowHeight), 0), years.count - 1)
                    guard years[row] != current else { return }
                    current = years[row]
                    onJump(years[row])
                    PageSwipeHaptic.tick()
                }
                .onEnded { _ in current = nil }
        )
        .padding(.trailing, Design.Space.xs)
        .accessibilityLabel("Jump to year")
    }
}

struct LocalArtistCatalogView: View {
    let artistName: String

    private let state = LibraryState.shared
    private var player: PlaybackCoordinator { MusicBackend.shared.player }
    @ObservedObject private var favorites = FavoritesStore.shared
    @ObservedObject private var customStore = ArtistCustomGroups.shared
    @ObservedObject private var shelves = ArtistSectionStore.shared
    @State private var filter = ""
    @State private var selected: ArtistPage
    @State private var showNewGroup = false
    @State private var editingSections = false
    @State private var swipe = PageSwipeState()
    @State private var appleTracks: [String: [MediaItem]] = [:]
    @State private var pendingDelete: LocalAlbum?
    private let apple: ArtistAppleReleases

    @State private var model: (artist: String, sections: LocalArtistSections)?

    private typealias EraSection = LocalArtistSection

    init(artistName: String, start: ArtistPage = .all, apple: ArtistAppleReleases = ArtistAppleReleases()) {
        self.artistName = artistName
        self.apple = apple
        _selected = State(initialValue: start)
    }

    private var all: LocalArtistSections {
        guard let model, model.artist == artistName, model.sections.version == state.contentVersion else {
            return LocalArtistSectionsCache.now(artist: artistName, state: state)
        }
        return model.sections
    }

    private var pages: [ArtistPage] {
        let present = Set(all.sections.map(\.group)).union(apple.groups)
        let ordered = ArtistSectionOrder.libraryPages(shelves.order).flatMap { page -> [ArtistPage] in
            switch page {
            case .albums: present.contains(.albums) ? [.group(.albums)] : []
            case .singles: present.contains(.singles) ? [.group(.singles)] : []
            case .compilations: present.contains(.compilations) ? [.group(.compilations)] : []
            case .featured: present.contains(.featured) ? [.group(.featured)] : []
            case .groups: customStore.groups(for: artistName).map { ArtistPage.custom($0.id) }
            }
        }
        return [ArtistPage.all] + ordered
    }

    private func sections(for page: ArtistPage, in all: [EraSection]) -> [EraSection] {
        switch page {
        case .all:
            return releases(library: all, apple: appleSections(nil))
        case .group(let group):
            return releases(library: all.filter { $0.group == group }, apple: appleSections(group))
        case .custom(let id):
            let ids = Set(customStore.groups(for: artistName).first { $0.id == id }?.albumIDs ?? [])
            return releases(library: all.filter { $0.albumID.map(ids.contains) ?? false }, apple: [])
        }
    }

    private func year(of section: EraSection) -> Int? {
        section.online?.year ?? section.tracks.compactMap(\.year).first
    }

    private func releases(library: [EraSection], apple: [EraSection]) -> [EraSection] {
        let entry = { (section: EraSection) in ArtistReleaseList.Entry(title: section.name, year: year(of: section), item: section) }
        return ArtistReleaseList.merged(library: library.map(entry), apple: apple.map(entry))
    }

    private func appleSections(_ group: ArtistAlbumGroup?) -> [EraSection] {
        let needle = filter.trimmingCharacters(in: .whitespacesAndNewlines)
        return apple.releases(in: group).compactMap { release -> EraSection? in
            let album = release.album
            guard needle.isEmpty || album.title.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil else { return nil }
            let tracks = appleTracks[album.id] ?? []
            let count = tracks.isEmpty ? album.trackCount : tracks.count
            let sub = [album.year.map(String.init), count.map { "\($0) \($0 == 1 ? "song" : "songs")" }]
                .compactMap { $0 }.joined(separator: " · ")
            return EraSection(id: "apple.\(album.id)", name: album.title, subtitle: sub, coverURL: album.artworkURL,
                              tracks: tracks, group: release.group, albumID: nil, online: album)
        }
    }

    private func loadTracks(of section: EraSection) async {
        guard let album = section.online, appleTracks[album.id] == nil else { return }
        guard let tracks = try? await SearchService.shared.tracks(for: album) else { return }
        appleTracks[album.id] = AlbumPresentation.canonicalOrder(tracks)
    }

    private func title(of page: ArtistPage) -> String {
        switch page {
        case .all: return "All"
        case .group(let group):
            switch group {
            case .albums: return "Albums"
            case .singles: return "Singles & EPs"
            case .compilations: return "Compilations"
            case .featured: return "Features"
            }
        case .custom(let id): return customStore.groups(for: artistName).first { $0.id == id }?.name ?? "Group"
        }
    }

    private func deleteGroup(_ page: ArtistPage) {
        guard let id = page.customID else { return }
        customStore.remove(id: id, for: artistName)
        if selected == page { selected = .all }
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
        var firstOfYear: [Int: String] = [:]
        for section in list {
            if let y = year(of: section), firstOfYear[y] == nil { firstOfYear[y] = section.id }
        }
        let years = list.compactMap { year(of: $0) }.reduce(into: [Int]()) { if !$0.contains($1) { $0.append($1) } }
        return ScrollViewReader { proxy in
          ScrollView(showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(list) { section in
                    if let y = year(of: section), firstOfYear[y] == section.id {
                        Text(String(y))
                            .font(.title2.bold())
                            .foregroundStyle(.white)
                            .padding(.leading, Design.Page.side)
                            .padding(.top, Design.Page.sectionTop)
                            .id("year-\(y)")
                    }
                    eraSectionView(section)
                }
                if list.isEmpty {
                    Text(filter.isEmpty ? "No songs for this artist." : "No tracks matched “\(filter)”.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .padding(Design.Page.side)
                }
            }
            .padding(.bottom, Design.Page.barRoom)
          }
          .overlay(alignment: .trailing) {
              if years.count > 1 {
                  ArtistYearIndex(years: years) { y in proxy.scrollTo("year-\(y)", anchor: .top) }
              }
          }
        }
    }

    var body: some View {
        let list = pages
        let index = list.firstIndex(of: selected) ?? 0
        let shownSections = LocalArtistSectionsCache.searched(all, artist: artistName, search: filter).sections
        let pagesStack = ZStack {
            if list.isEmpty {
                pageScroll(.all, shownSections)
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
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { swipe.drag.pageWidth = $0 }
        return pagesStack
        .safeAreaInset(edge: .top, spacing: 0) {
            if list.count > 1 {
                ArtistTabBar(titles: list.map(title(of:)),
                             index: index,
                             deletable: Set(list.indices.filter { list[$0].customID != nil }),
                             onDelete: { deleteGroup(list[$0]) },
                             onSelect: { selected = list[$0] })
            }
        }
        .task(id: "\(state.contentVersion)|\(artistName)") {
            let artist = artistName
            model = (artist, await LocalArtistSectionsCache.load(artist: artist, state: state))
        }
        .background(Color.black)
        .navigationTitle(artistName)
        .navigationBarTitleDisplayMode(.large)
        .hidesToolbarBackground()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                TopBarButton(systemName: "plus", label: "New Group") { showNewGroup = true }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") { editingSections = true }
            }
        }
        .sheet(isPresented: $editingSections) { ArtistSectionsSheet() }
        .albumDeleteAlerts($pendingDelete)
        .searchable(text: $filter,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search \(artistName)")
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
            let art = ArtworkView(url: cover, size: 320)
                .frame(width: Design.Library.eraCoverSide, height: Design.Library.eraCoverSide)
                .clipShape(RoundedRectangle(cornerRadius: Design.Corner.large))
                .artworkOutline(size: 320, cornerRadius: Design.Corner.large)
                .shadow(color: .black.opacity(0.5), radius: 20, y: 8)
            Group {
                if let online = section.online {
                    art.albumHoldMenu(online)
                } else if let id = section.albumID, let album = state.album(id) {
                    art.albumHoldMenu(album, deleting: $pendingDelete)
                } else {
                    art
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.top, Design.Page.sectionTop)
        }
        ArtistSectionHeader(title: section.name, subtitle: section.subtitle) {
            EraActionRow(items: section.tracks,
                         downloadItems: section.tracks,
                         onDownload: {
                             let streams = section.tracks.filter(AlbumDownloads.isStream)
                             Task { await OfflineDownloadManager.shared.downloadBatch(streams, label: section.name) }
                         })
        }
        .task(id: section.id) { await loadTracks(of: section) }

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
                    HStack(spacing: Design.Library.artistTrackGap) {
                        Text("\(track.trackNumber ?? (indexInEra + 1))")
                            .font(.system(size: Design.TextSize.callout))
                            .foregroundStyle(Palette.trackNumber)
                            .frame(minWidth: Design.Library.artistTrackNumberWidth, alignment: .center)
                        Text(track.displayTitle)
                            .font(.system(size: Design.TextSize.body))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if let length = SongLength.text(track.duration) {
                            Text(length)
                                .font(.system(size: Design.TextSize.caption))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .padding(.trailing, Design.Library.artistTrackTrailingPad)
                        }
                    }
                    .padding(.top, Design.Library.artistTrackTop)
                    .padding(.bottom, Design.Library.artistTrackBottom)
                    .padding(.leading, Design.Space.xxxl)
                    .padding(.trailing, Design.Library.artistTrackTrailing)

                    Rectangle()
                        .fill(Palette.separator)
                        .frame(height: Design.Line.hairline)
                        .padding(.leading, Design.Library.artistTrackRuleLeading)
                        .padding(.trailing, Design.Page.side)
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
                          icon: FavoriteSymbol.action(isFav))
                }
                Button {
                    player.playNext([track])
                } label: {
                    Label("Play Next", icon: "text.line.first.and.arrowtriangle.forward")
                }
                Button {
                    AddToPlaylist.present([track])
                } label: {
                    Label("Add to Playlist…", icon: "text.badge.plus")
                }
                Button {
                    ShareKit.song(track)
                } label: {
                    Label("Share…", icon: "square.and.arrow.up")
                }
            } label: {
                Image(icon: "ellipsis")
                    .font(.system(size: Design.Library.artistMenuIcon, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: Design.Control.tap, height: Design.Control.tap)
                    .contentShape(Rectangle())
            }
            .plainMenuTint()
            .padding(.trailing, Design.Library.artistMenuTrailing)
        }
    }
}
