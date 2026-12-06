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
        .hidesToolbarBackground()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                TopBarButton(systemName: "plus", label: "New Group") { showNewGroup = true }
            }
            ToolbarItem(placement: .topBarTrailing) {
                TopBarMenu(systemName: "ellipsis", label: "More") {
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
                }
                .plainMenuTint()
            }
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
                        if let length = SongLength.text(track.duration) {
                            Text(length)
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
