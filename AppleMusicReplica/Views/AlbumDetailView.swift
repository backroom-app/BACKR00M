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
    // Deletable copy: swipe-to-delete removes rows from here.
    @State private var songs: [Song]
    @State private var songPendingDeletion: Song?
    /// Row whose 3-dot (… ) was tapped → its action sheet (favorite).
    @State private var songActionsTarget: Song?
    /// Art is exactly trace size (254pt) at rest and only grows while the user
    /// over-pulls past the top (offset below the resting offset). On release
    /// it springs back to 1 — it never lingers expanded.
    @State private var artScale: CGFloat = 1
    @State private var artRestOffset: CGFloat?

    init(album: Album,
         onPlay: (() -> Void)? = nil,
         onShuffle: (() -> Void)? = nil,
         onSelectSong: ((Int) -> Void)? = nil) {
        self.album = album
        self.onPlay = onPlay
        self.onShuffle = onShuffle
        self.onSelectSong = onSelectSong
        _songs = State(initialValue: album.songs)
    }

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
            artScale = min(1 + overscroll / 260, 350.0 / 254)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: {}) {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundStyle(.white)
            }
        }
        .confirmationDialog(
            "Delete \"\(songPendingDeletion?.title ?? "")\" from this album?",
            isPresented: Binding(
                get: { songPendingDeletion != nil },
                set: { if !$0 { songPendingDeletion = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete Song", role: .destructive) {
                if let pending = songPendingDeletion,
                   let idx = songs.firstIndex(where: { $0.id == pending.id }) {
                    songs.remove(at: idx)
                }
                songPendingDeletion = nil
            }
            Button("Cancel", role: .cancel) { songPendingDeletion = nil }
        }
        .confirmationDialog(
            songActionsTarget?.title ?? "",
            isPresented: Binding(
                get: { songActionsTarget != nil },
                set: { if !$0 { songActionsTarget = nil } }
            ),
            titleVisibility: .visible
        ) {
            if let song = songActionsTarget,
               let sourceID = song.sourceID {
                let isFavorite = favorites.isFavorite(songID: sourceID)
                Button(isFavorite ? "Unfavorite" : "Favorite") {
                    favorites.toggle(songID: sourceID)
                    songActionsTarget = nil
                }
            }
            Button("Cancel", role: .cancel) { songActionsTarget = nil }
        } message: {
            if let song = songActionsTarget {
                Text("Song \"\(song.title)\"")
            }
        }
    }

    // MARK: - per-row 3-dot action sheet

    /// Invisible 44pt button overlaid on the row's trailing … so TAPPING the
    /// dots opens the song's action sheet instead of playing the row.
    private func dotsButton(for song: Song) -> some View {
        Button {
            songActionsTarget = song
        } label: {
            Color.clear
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("More actions for \(song.title)")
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
        .scaleEffect(x: artScale, y: artScale)
        .animation(.spring(response: 0.35, dampingFraction: 0.72), value: artScale)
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
                .contextMenu { favoriteMenu(for: song) }
                .overlay(alignment: .trailing) { dotsButton(for: song) }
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
                .contextMenu { favoriteMenu(for: song) }
                .overlay(alignment: .trailing) { dotsButton(for: song) }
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

    // MARK: - song favorite menu (3-dot / long-press on a row)

    @ViewBuilder
    private func favoriteMenu(for song: Song) -> some View {
        if let sourceID = song.sourceID {
            let isFavorite = favorites.isFavorite(songID: sourceID)
            Button {
                favorites.toggle(songID: sourceID)
            } label: {
                Label(isFavorite ? "Unfavorite" : "Favorite",
                      systemImage: isFavorite ? "star.slash" : "star")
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
                // title box h 36px = 12pt @ 17pt regular
                Text(song.title)
                    .font(.system(size: 17))
                    .frame(height: 12, alignment: .top)
                Spacer(minLength: 8)
                // local-download badge 37x37 px = 12.33
                Image(systemName: "arrow.down.circle.fill")
                    .font(.system(size: 12.33))
                    .foregroundStyle(Palette.secondaryText)
                // gap download -> dots = 14.33
                Image(systemName: "ellipsis")
                    .font(.system(size: 17)) // dots box 45x10 px = 15x3.33
                    .foregroundStyle(Palette.secondaryText)
                    .padding(.leading, 14.33)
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
