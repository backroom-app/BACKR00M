import SwiftUI

// Rebuilt from the two Album View traces (~/Downloads/Untitled.zip, 1170x2532
// px @3x = 390x844 pt; pt = px / 3). Every text sits in a fixed glyph-box
// frame (alignment .top) and every vertical gap is the exact distance between
// adjacent trace boxes — same discipline as NowPlayingView. Text boxes reach
// the tallest letter (baseline-ish), not descenders, so paddings are stable
// regardless of the string displayed.
struct AlbumDetailView: View {
    let album: Album
    @ObservedObject private var favorites = FavoritesStore.shared
    /// Called by the Play/Shuffle pills and on row taps — bound to the
    /// backend player by the presenting screen. Row taps pass the tapped
    /// song's `backendIndex` (its position in the source track list).
    var onPlay: (() -> Void)? = nil
    var onShuffle: (() -> Void)? = nil
    var onSelectSong: ((Int) -> Void)? = nil
    /// Header … menu entries. When empty the ellipsis stays a dead button
    /// (albums have no header menu yet); playlists pass Rename/Delete here.
    var menuActions: [AlbumMenuAction] = []
    /// When set, row 3-dot / long-press menus gain "Add to Playlist…"
    /// (albums bound to the live library).
    var onAddSongToPlaylist: ((Song) -> Void)? = nil
    /// When set this view is a playlist: confirming a swipe-delete removes the
    /// song from the playlist via this callback instead of only hiding it.
    var onDeleteSong: ((Song) -> Void)? = nil
    /// When set, rows are drag-reorderable (playlists): the toolbar gains an
    /// Edit button, and after a move this receives the NEW full row order as
    /// source ids so the owner can persist it.
    var onReorderSongs: (([String]) -> Void)? = nil
    @Environment(\.editMode) private var editMode
    // Deletable copy: swipe-to-delete removes rows from here (albums) or asks
    // the owner to (playlists). Resynced whenever the owner passes a new
    // `album` (see onChange below) so store-driven changes always land.
    @State private var songs: [Song]
    @State private var songPendingDeletion: Song?
    /// Art sits compact (0.6× ≈ 152pt) at rest — the REGULAR small size it
    /// shows at the top once the overscroll settles AND while scrolling down
    /// — and only grows while the user over-pulls past the top (offset below
    /// the resting offset). When the overscroll settles it returns to the
    /// small size; it never lingers anywhere in between.
    /// Layout box stays 254pt; the scale is visual only (see `artwork`).
    private static let artRestScale: CGFloat = 0.6
    /// Expanded cap: while over-pulling, the art grows in h/w — square, x ==
    /// y — until it's as wide as the Play/Shuffle pill row (390pt screen −
    /// 20pt side padding = 350pt), i.e. 350 / 254 ≈ 1.378× of the 254pt box.
    private static let artFullScale: CGFloat = 350 / 254
    @State private var artScale: CGFloat = AlbumDetailView.artRestScale
    @State private var artRestOffset: CGFloat?

    init(album: Album,
         onPlay: (() -> Void)? = nil,
         onShuffle: (() -> Void)? = nil,
         onSelectSong: ((Int) -> Void)? = nil,
         menuActions: [AlbumMenuAction] = [],
         onAddSongToPlaylist: ((Song) -> Void)? = nil,
         onDeleteSong: ((Song) -> Void)? = nil,
         onReorderSongs: (([String]) -> Void)? = nil) {
        self.album = album
        self.onPlay = onPlay
        self.onShuffle = onShuffle
        self.onSelectSong = onSelectSong
        self.menuActions = menuActions
        self.onAddSongToPlaylist = onAddSongToPlaylist
        self.onDeleteSong = onDeleteSong
        self.onReorderSongs = onReorderSongs
        _songs = State(initialValue: album.songs)
    }

    /// Album vs playlist mode: playlists remove rows through the owner
    /// (persisted), albums only hide them from this screen.
    private var isPlaylist: Bool { onDeleteSong != nil }

    var body: some View {
        List {
            Section {
                header
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            if album.hasDiscs {
                ForEach(album.discGroups, id: \.disc) { group in
                    discSection(group)
                }
            } else {
                flatSection
            }

            Section {
                SongFooter(text: album.footerText)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        // Art top lands at trace y=115pt (345px).
        .contentMargins(.top, 56, for: .scrollContent)
        .scrollBounceBehavior(.always, axes: .vertical)
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.contentOffset.y
        } action: { _, offsetY in
            // contentOffset at rest is negative (content inset), so the naive
            // `-offsetY` math treated the resting offset as over-scroll — the
            // art sat permanently at its max expanded size and never came back
            // down. Baseline = the first (resting) offset; only pull-beyond-
            // top (offset below baseline) grows the art.
            if artRestOffset == nil { artRestOffset = offsetY }
            let overscroll = max(0, (artRestOffset ?? offsetY) - offsetY)
            // Small 152pt at rest; maximized 350pt after ~194pt of pull.
            // 1:1 tracking (no .animation): when the overscroll settles the
            // art lands EXACTLY back on the regular small size.
            artScale = min(Self.artFullScale, Self.artRestScale + overscroll / 250)
        }
        .navigationBarTitleDisplayMode(.inline)
        // Store-driven changes (playlist delete/reorder from the owner) must
        // land: State survives param updates, so resync from the new album.
        .onChange(of: album.songs) { _, newSongs in
            songs = newSongs
        }
        .toolbar {
            if onReorderSongs != nil {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                        .foregroundStyle(Palette.pillIcon)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                if menuActions.isEmpty {
                    Button(action: {}) {
                        ellipsisGlyph
                    }
                    .foregroundStyle(.white)
                } else {
                    Menu {
                        ForEach(menuActions) { action in
                            Button(action.title, systemImage: action.systemImage,
                                   role: action.role) {
                                action.action()
                            }
                        }
                    } label: {
                        ellipsisGlyph
                    }
                    .foregroundStyle(.white)
                }
            }
        }
        .confirmationDialog(
            deletePromptTitle,
            isPresented: Binding(
                get: { songPendingDeletion != nil },
                set: { if !$0 { songPendingDeletion = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button(deletePromptButton, role: .destructive) {
                confirmDelete()
            }
            Button("Cancel", role: .cancel) { songPendingDeletion = nil }
        }
    }

    private var ellipsisGlyph: some View {
        Image(systemName: "ellipsis")
            .font(.system(size: 17, weight: .semibold))
    }

    private var deletePromptTitle: String {
        let name = songPendingDeletion?.title ?? ""
        return isPlaylist
            ? "Remove \"\(name)\" from this playlist?"
            : "Delete \"\(name)\" from this album?"
    }

    private var deletePromptButton: String {
        isPlaylist ? "Remove" : "Delete Song"
    }

    /// Playlists route the confirmed deletion to the owner (persisted removal);
    /// albums just hide the row on this screen.
    private func confirmDelete() {
        guard let pending = songPendingDeletion else { return }
        if isPlaylist {
            onDeleteSong?(pending)
        } else if let idx = songs.firstIndex(where: { $0.id == pending.id }) {
            songs.remove(at: idx)
        }
        songPendingDeletion = nil
    }

    // MARK: - per-row 3-dot menu

    /// REAL 44pt MENU overlaid on the row's trailing ellipsis. It renders the
    /// ellipsis glyph itself as its label (visible, tappable) so tapping the
    /// dots opens Favorite / Add to Playlist instead of playing the row.
    /// Previously this was an invisible `Color.clear` label and the row ALSO
    /// had a `.contextMenu` — a `.contextMenu` on a view containing an
    /// interactive `Menu` breaks the inner menu's tap handling, so the items
    /// never responded. Now the ellipsis IS the Menu (no contextMenu conflict).
    private func rowMenu(for song: Song) -> some View {
        Menu {
            rowActions(for: song)
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 17))
                .foregroundStyle(Palette.secondaryText)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
                .accessibilityLabel("More actions for \(song.title)")
        }
        .padding(.trailing, 12.17) // centers the 44pt zone over the … glyph
    }

    // MARK: - header (identical in both traces)

    private var header: some View {
        VStack(spacing: 0) {
            artwork

            // gap art.bottom(369) -> title box top(397) = 28
            // title box 494,1191 183x48 -> 61x16 pt @ 22pt bold
            Text(album.title)
                .font(.system(size: 22, weight: .bold))
                .frame(height: 16, alignment: .top)
                .padding(.top, 28)

            // gap title box bottom(413) -> artists box top(426.33) = 13.33
            // artists box h 44px = 14.67pt @ 21pt regular
            Text(album.artists)
                .font(.system(size: 21))
                .foregroundStyle(Palette.secondaryText)
                .frame(height: 14.67, alignment: .top)
                .padding(.top, 13.33)

            // gap artists box bottom(441) -> metadata box top(452.67) = 11.67
            // metadata box h 25px = 8.33pt @ 12pt semibold
            Text(album.metadata)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Palette.secondaryText)
                .frame(height: 8.33, alignment: .top)
                .padding(.top, 11.67)

            // gap metadata box bottom(461) -> pill top(479) = 18
            HStack(spacing: 16) {
                ActionPill(icon: "play.fill", title: "Play") { onPlay?() }
                ActionPill(icon: "shuffle", title: "Shuffle") { onShuffle?() }
            }
            .padding(.top, 18)
            .padding(.horizontal, 20)

            // gap pill bottom(527) -> divider top(550) = 23
            fullDivider
                .padding(.top, 23)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    private var artwork: some View {
        Group {
            if let url = album.artworkURL {
                // real cover (local file or catalog URL)
                ArtworkView(url: url, size: 254)
            } else {
                // bundled sample art (previews only)
                Image("CoverArt")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 254, height: 254)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        // trace 204,345 762x762 rx30 -> 254, rx 10
        .shadow(color: .black.opacity(0.5), radius: 20, y: 8)
        // Bottom-anchored growth: the art stretches UP out of its 254pt layout
        // box into the space above, so it never dips into the album name /
        // pills below it and the bottom edge stays put.
        // NO .animation here: artScale tracks the scroll geometry 1:1, so once
        // the overscroll settles it lands EXACTLY on the regular small size
        // (a spring made it settle a hair off after scrolling back up) and the
        // maximized overscroll size shows only while actually pulling.
        .scaleEffect(x: artScale, y: artScale, anchor: .bottom)
    }

    // MARK: - sections

    /// Flat list: no song carries a disc tag — no "Disc N" headers. Row
    /// dividers stop at the song-name edge; only the LAST divider stretches
    /// all the way to the left (trace note). Each SongRow carries its own
    /// bottom divider so the 19.67/19.33 gaps are exact.
    private var flatSection: some View {
        Section {
            ForEach(Array(songs.enumerated()), id: \.element.id) { index, song in
                Button {
                    if let backendIndex = song.backendIndex {
                        onSelectSong?(backendIndex)
                    }
                } label: {
                    SongRow(
                        song: song,
                        dividerStyle: index == songs.count - 1 ? .full : .indented
                    )
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())
                .overlay(alignment: .trailing) { rowMenu(for: song) }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .swipeToDelete {
                    songPendingDeletion = song
                }
            }
            .onMove { from, to in
                performMove(fromOffsets: from, toOffset: to)
            }
        }
        .listSectionSpacing(0)
    }

    private func performMove(fromOffsets: IndexSet, toOffset: Int) {
        guard onReorderSongs != nil else { return }
        songs.move(fromOffsets: fromOffsets, toOffset: toOffset)
        let ids = songs.compactMap(\.sourceID)
        onReorderSongs?(ids)
    }

    /// Disc variant: "Disc N" header above each group (only when the files
    /// carry the tag — guaranteed by hasDiscs), inter-song and disc-bottom
    /// dividers stop at the song-name edge; the LAST row's divider is the
    /// only one stretching full width.
    private func discSection(_ group: (disc: Int, songs: [Song])) -> some View {
        Section {
            // gap divider(551) -> "Disc 1" box top(574) = 23
            Text("Disc \(group.disc)")
                .font(.system(size: 17))
                .frame(height: 12.33, alignment: .top)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 21.33)
                .padding(.top, 23)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden) // must be here too, or the SYSTEM
                                           // separator shows under "Disc N"

            ForEach(Array(group.songs.enumerated()), id: \.element.id) { index, song in
                // gap header box bottom(586.33) -> first song box top(622.67) = 36.33
                Button {
                    if let backendIndex = song.backendIndex {
                        onSelectSong?(backendIndex)
                    }
                } label: {
                    SongRow(
                        song: song,
                        firstInDisc: index == 0,
                        dividerStyle: isLastRowOverall(group, index: index) ? .full : .indented
                    )
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())
                .overlay(alignment: .trailing) { rowMenu(for: song) }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .swipeToDelete {
                    songPendingDeletion = song
                }
            }
        }
        .listSectionSpacing(0)
    }

    private func isLastRowOverall(_ group: (disc: Int, songs: [Song]), index: Int) -> Bool {
        guard let groupIdx = album.discGroups.firstIndex(where: { $0.disc == group.disc }) else { return false }
        return groupIdx == album.discGroups.count - 1 && index == group.songs.count - 1
    }

    // MARK: - song row menu content (3-dot / long-press)

    /// Favorite toggle always; "Add to Playlist…" when an owner wired it up.
    /// Sample/preview songs (no backend id) get a disabled stub.
    @ViewBuilder
    private func rowActions(for song: Song) -> some View {
        if let sourceID = song.sourceID {
            let isFavorite = favorites.isFavorite(songID: sourceID)
            Button {
                favorites.toggle(songID: sourceID)
            } label: {
                Label(isFavorite ? "Unfavorite" : "Favorite",
                      systemImage: isFavorite ? "star.slash" : "star")
            }
            if onAddSongToPlaylist != nil {
                Button {
                    onAddSongToPlaylist?(song)
                } label: {
                    Label("Add to Playlist…", systemImage: "text.badge.plus")
                }
            }
        } else {
            // Preview/sample songs have no backend id to favorite.
            Button {} label: { Label("Favorite", systemImage: "star") }.disabled(true)
        }
    }

    // MARK: - dividers (3px @3x = 1pt, #2A2A2C 100%)

    private var fullDivider: some View {
        Rectangle()
            .fill(Palette.separator)
            .frame(height: 1)
            .padding(.horizontal, 20) // x60 w1050 px
    }

}

// MARK: - swipe action

extension View {
    fileprivate func swipeToDelete(_ handler: @escaping () -> Void) -> some View {
        swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive, action: handler) {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

// MARK: - subviews

private struct ActionPill: View {
    let icon: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold)) // trace play 11.67x13, shuffle 18x14.33
                Text(title)
                    .font(.system(size: 17.5, weight: .semibold)) // solved 17.53–17.95
            }
            .foregroundStyle(Palette.pillIcon)
            .frame(maxWidth: .infinity)
            .frame(height: 48) // trace BG 501x144 rx72 -> 167x48 rx24
            .background(Palette.controlBackground)
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct SongRow: View {
    let song: Song
    var firstInDisc = false
    var dividerStyle: DividerStyle = .indented

    enum DividerStyle { case indented, full }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                // number box: flat x24pt / disc x~28pt; title column starts x52
                Text("\(song.number)")
                    .font(.system(size: 16)) // "17" box 14.33x11.33
                    .foregroundStyle(Palette.trackNumber) // #808080 per trace
                    .frame(width: 28, alignment: .leading)
                // Title renders at its NATURAL line height (like the number)
                // so the HStack centers both glyphs on the same line — the
                // trace's "Disc N ... centered between the two lines" note.
                // The old fixed 12pt top-aligned frame pushed the title
                // visibly off-center relative to the number.
                Text(song.title)
                    .font(.system(size: 17))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(1)
                // Trailing ellipsis is rendered by the row's Menu label (see
                // rowMenu) so it's a real tappable button — not a static glyph.
            }
            .foregroundStyle(.white)
            // row interior: divider->text 19.67, text->divider 19.33 (52pt pitch)
            .padding(.top, firstInDisc ? 36.33 : 19.67)
            .padding(.bottom, 19.33)
            .padding(.leading, 24)
            .padding(.trailing, 26.67) // dots right edge 363.33pt

            // bottom divider of THIS row (1pt #2A2A2C)
            Rectangle()
                .fill(Palette.separator)
                .frame(height: 1)
                .padding(.leading, dividerStyle == .full ? 20 : 51)
                .padding(.trailing, 20)
        }
    }
}

private struct SongFooter: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 16)) // footer box 356x34 px = 118.67x11.33
            .foregroundStyle(Palette.secondaryText)
            .frame(height: 11.33, alignment: .top)
            .frame(maxWidth: .infinity, alignment: .leading)
            // gap divider -> footer box = 20
            .padding(.top, 20)
            .padding(.bottom, 8)
            .padding(.leading, 21)
    }
}

/// One entry in an album/playlist header … menu. Owners (LocalAlbumView,
/// PlaylistDetailView) pass these so the shared detail screen keeps its
/// ellipsis without the base view knowing about playlists.
struct AlbumMenuAction: Identifiable {
    let id = UUID()
    let title: String
    let systemImage: String
    var role: ButtonRole? = nil
    let action: () -> Void
}

#Preview("Flat") {
    NavigationStack {
        AlbumDetailView(album: .sample)
    }
    .preferredColorScheme(.dark)
}

#Preview("Multi-disc") {
    NavigationStack {
        AlbumDetailView(album: .multiDiscSample)
    }
    .preferredColorScheme(.dark)
}
