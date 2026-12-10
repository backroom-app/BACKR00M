import PhotosUI
import SwiftUI

// MARK: - Artwork manager (pushed, not inline)

/// Album artwork choices, out of the main Settings screen. Reloads on
/// open, so covers changed or deleted elsewhere show current state — and
/// a cover file that's gone on disk reads as gone here (no art = the
/// album falls back to its next cover everywhere).
struct ArtworkManagerView: View {
    @State private var artworkAlbums: [ArtworkStore.AlbumArtworkOptions] = []
    @State private var loaded = false
    /// Every expanded album stays expanded — several dropdowns open at
    /// once, each toggling independently.
    @State private var expandedArtworkAlbums: Set<String> = []

    var body: some View {
        Group {
            if artworkAlbums.isEmpty {
                if loaded {
                    ContentUnavailableView("No artwork choices", icon: "photo.on.rectangle.angled",
                        description: Text("Albums with more than one cover show up here."))
                } else {
                    Color.clear
                }
            } else {
                List {
                    Section {
                    ForEach(artworkAlbums) { album in
                        VStack(alignment: .leading, spacing: 0) {
                            Button {
                                if expandedArtworkAlbums.contains(album.key) {
                                    expandedArtworkAlbums.remove(album.key)
                                } else {
                                    expandedArtworkAlbums.insert(album.key)
                                }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: Design.Space.xxs) {
                                        Text(album.title)
                                            .foregroundStyle(.white)
                                            .lineLimit(1)
                                        Text(artworkSubtitle(album))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 4)
                                    Image(icon: "chevron.up.chevron.down")
                                        .font(.footnote.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            if expandedArtworkAlbums.contains(album.key) {
                                AlbumArtworkEditor(
                                    albumKey: album.key,
                                    album: album,
                                    onChanged: { reloadArtworkOptions() }
                                )
                                .padding(.top, Design.Space.ml)
                            }
                        }
                    }
                    } footer: {
                        Text("Each album shows the cover from one of its discs. Pick Disc 1 or Disc 2 to choose which cover is the big banner in the album view. If a disc has several covers, you can choose which one it uses.")
                    }
                }
                .listBoxGap()
            }
        }
        .navigationTitle("Album artwork")
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .task { reloadArtworkOptions() }
    }

    private func artworkSubtitle(_ album: ArtworkStore.AlbumArtworkOptions) -> String {
        let covers = album.discs.reduce(0) { $0 + $1.options.count }
        let live = album.discs.reduce(0) { $0 + $1.options.filter { $0.fileURL != nil }.count }
        let discLabel = album.discs.count == 1 ? "disc" : "discs"
        let gone = covers - live
        var s = "\(covers) cover\(covers == 1 ? "" : "s") across \(album.discs.count) \(discLabel)"
        if gone > 0 { s += " (\(gone) missing)" }
        return s
    }

    private func reloadArtworkOptions() {
        Task {
            let options = await Work.background(.userInitiated) {
                ArtworkStore.artworkChoicesModel().filter { $0.hasChoices }
            }
            artworkAlbums = options
            loaded = true
            if options.count < 2 { expandedArtworkAlbums.formUnion(options.map(\.key)) }
        }
    }
}

// MARK: - Per-album artwork picker (Settings)

/// Pick which disc's cover an album shows and assign the covers its discs
/// use. Unassigned discs keep the cover most of their songs carry (set at
/// scan time). Every change re-points the affected disc's rows and refreshes
/// the library, so the grid/header/Now Playing update immediately.
/// The inline per-album cover editor (expanded inside the artwork
/// section — no pushed view). Same pickers the old sheet had: display
/// disc + per-disc cover grids. Everything applies instantly.
private struct AlbumArtworkEditor: View {
    private let albumKey: String
    @State private var album: ArtworkStore.AlbumArtworkOptions
    @ObservedObject private var library = MediaLibrary.shared
    @State private var pickedDisc: Int?
    var onChanged: () -> Void = {}

    init(albumKey: String, album: ArtworkStore.AlbumArtworkOptions,
         onChanged: @escaping () -> Void = {}) {
        self.albumKey = albumKey
        _album = State(initialValue: album)
        self.onChanged = onChanged
    }

    private var shownDisc: Int { pickedDisc ?? album.albumViewDisc }

    private var viewDiscCoverURL: URL? {
        guard let disc = album.discs.first(where: { $0.disc == shownDisc }),
              let contentID = disc.currentContentID else { return nil }
        return disc.options.first(where: { $0.contentID == contentID })?.fileURL
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Design.Space.ml) {
            if album.discs.count > 1 {
                ArtworkView(url: viewDiscCoverURL, size: 120, cornerRadius: Design.Settings.artworkDiscCorner)
                Picker("Show in album view", selection: Binding(
                    get: { shownDisc },
                    set: { disc in
                        pickedDisc = disc
                        refresh { ArtworkStore.setAlbumViewDisc(albumKey: albumKey, disc: disc) }
                    }
                )) {
                    ForEach(album.discs, id: \.disc) { disc in
                        Text("Disc \(disc.disc)").tag(disc.disc)
                    }
                }
                .pickerStyle(.segmented)
            }

            ForEach(album.discs.filter { $0.options.count > 1 }, id: \.disc) { disc in
                VStack(alignment: .leading, spacing: Design.Space.s) {
                    Text("Disc \(disc.disc)")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    coverChoices(for: disc)
                    if disc.assignedContentID != nil {
                        Button {
                            apply(contentID: nil, disc: disc.disc)
                        } label: {
                            Label("Use automatic (most common)", icon: "wand.and.stars")
                        }
                        .buttonStyle(.universalCompact)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func coverChoices(for disc: ArtworkStore.DiscArtworkOptions) -> some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: Design.Space.l)], spacing: Design.Space.l) {
            ForEach(disc.options) { option in
                let selected = option.contentID == disc.currentContentID
                Button {
                    apply(contentID: option.contentID, disc: disc.disc)
                } label: {
                    VStack(spacing: Design.Space.s) {
                        ZStack(alignment: .topTrailing) {
                            ArtworkView(url: option.fileURL, size: 100)
                                .clipShape(RoundedRectangle(cornerRadius: Design.Corner.medium))
                            RoundedRectangle(cornerRadius: Design.Corner.medium)
                                .strokeBorder(selected ? ModSettings.shared.accentColor : Color.clear, lineWidth: 3)
                                .frame(width: Design.Settings.artworkTileSize, height: Design.Settings.artworkTileSize)
                            if selected {
                                Image(icon: "checkmark.circle.fill")
                                    .font(.system(size: Design.Settings.artworkCheckSize))
                                    .foregroundStyle(ModSettings.shared.accentColor)
                                    .background(Circle().fill(.black.opacity(0.65)))
                                    .padding(Design.Space.xs)
                            }
                        }
                        Text("\(option.rows) \(option.rows == 1 ? "song" : "songs")")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .listRowBackground(Color.clear)
    }

    private func apply(contentID: String?, disc: Int) {
        Task { @MainActor in
            let key = albumKey
            await Work.background(.userInitiated) {
                ArtworkStore.chooseDiscArtwork(albumKey: key, disc: disc, contentID: contentID)
            }
            await library.refresh()
            await reload()
            onChanged()
        }
    }

    private func refresh(_ change: @escaping @Sendable () -> Void) {
        Task { @MainActor in
            await Work.background(.userInitiated) { change() }
            await library.refresh()
            await reload()
            if pickedDisc == album.albumViewDisc { pickedDisc = nil }
            onChanged()
        }
    }

    private func reload() async {
        let key = albumKey
        let fresh = await Work.background(.userInitiated) {
            ArtworkStore.artworkChoicesModel().first(where: { $0.key == key })
        }
        if let fresh { album = fresh }
    }
}
