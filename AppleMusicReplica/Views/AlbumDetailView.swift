import SwiftUI
import UIKit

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
    /// When set, row 3-dot menus gain "Download Offline" (online albums/playlists).
    var onDownloadSong: ((Song) -> Void)? = nil
    /// When set, row 3-dot menus gain "Edit Tags…" (local albums).
    var onEditSongTags: ((Song) -> Void)? = nil
    /// When set, row 3-dot menus gain "Track Info & Specs…".
    var onShowSongInfo: ((Song) -> Void)? = nil
    /// When set this view is a playlist: confirming a swipe-delete removes the
    /// song from the playlist via this callback instead of only hiding it.
    var onDeleteSong: ((Song) -> Void)? = nil
    /// When set, confirming a swipe-delete on an album moves the song's file
    /// into Documents/Archive (see LibraryScanner) instead of only hiding
    /// the row. Returns true when the file moved — the row then hides
    /// immediately while the library rescan lands; false keeps the row.
    var onArchiveSong: ((Song) -> Bool)? = nil
    /// When set, rows are drag-reorderable (playlists): the toolbar gains an
    /// Edit button, and after a move this receives the NEW full row order as
    /// source ids so the owner can persist it.
    var onReorderSongs: (([String]) -> Void)? = nil
    /// One same-song copy living in ANOTHER album (same normalized title +
    /// artist — see MediaLibrary's duplicate queries). Feeds the row menu's
    /// "Also in:" entries; `sourceID` is that copy's backend id.
    struct SongDuplicate: Identifiable {
        let sourceID: String
        let albumTitle: String
        var id: String { sourceID }
    }
    /// Optional trailing accessory beside the title/artist header (the
    /// library passes its download-state icon). A clear 44pt balancer on
    /// the leading side keeps the text optically centered, so the traced
    /// geometry reads unchanged when this is nil — which is every other
    /// caller.
    var headerTrailing: AnyView? = nil
    /// When set, rows whose song also exists in another album gain the
    /// duplicate menu entries: a disabled "Also in: …" line and one
    /// destructive "Move to Archive (from <album>)" per other copy. The
    /// closure maps a row's song to those copies (the album screen hands in
    /// one precomputed dictionary per render — see MediaLibrary.duplicates).
    var duplicateCopies: ((Song) -> [SongDuplicate])? = nil
    /// Archives the copy with the given backend id — a copy in ANOTHER album
    /// (the row's own album goes through `onArchiveSong`). True when the
    /// file moved; the library rescan then refreshes every screen.
    var onArchiveDuplicate: ((String) -> Bool)? = nil
    /// Album-level destructive action (move this album's local files to
    /// Archive), rendered after a divider at the BOTTOM of the header
    /// 3-dot menu. Nil (other callers) = no entry.
    var deleteAlbumAction: AlbumMenuAction? = nil
    @Environment(\.editMode) private var editMode
    // Deletable copy: swipe-to-delete removes rows from here (albums) or asks
    // the owner to (playlists). Resynced whenever the owner passes a new
    // `album` (see onChange below) so store-driven changes always land.
    @State private var songs: [Song]
    @State private var songPendingDeletion: Song?
    /// ONE art size only: the trace's medium box (204,345 762x762 → 254pt,
    /// top at 115pt). The old small/maximized overscroll scaling is gone.

    init(album: Album,
         onPlay: (() -> Void)? = nil,
         onShuffle: (() -> Void)? = nil,
         onSelectSong: ((Int) -> Void)? = nil,
         menuActions: [AlbumMenuAction] = [],
         onAddSongToPlaylist: ((Song) -> Void)? = nil,
         onDownloadSong: ((Song) -> Void)? = nil,
         onEditSongTags: ((Song) -> Void)? = nil,
         onShowSongInfo: ((Song) -> Void)? = nil,
         onDeleteSong: ((Song) -> Void)? = nil,
         onArchiveSong: ((Song) -> Bool)? = nil,
         onReorderSongs: (([String]) -> Void)? = nil,
         headerTrailing: AnyView? = nil,
         duplicateCopies: ((Song) -> [SongDuplicate])? = nil,
         onArchiveDuplicate: ((String) -> Bool)? = nil,
         deleteAlbumAction: AlbumMenuAction? = nil) {
        self.album = album
        self.onPlay = onPlay
        self.onShuffle = onShuffle
        self.onSelectSong = onSelectSong
        self.menuActions = menuActions
        self.onAddSongToPlaylist = onAddSongToPlaylist
        self.onDownloadSong = onDownloadSong
        self.onEditSongTags = onEditSongTags
        self.onShowSongInfo = onShowSongInfo
        self.onDeleteSong = onDeleteSong
        self.onArchiveSong = onArchiveSong
        self.onReorderSongs = onReorderSongs
        self.headerTrailing = headerTrailing
        self.duplicateCopies = duplicateCopies
        self.onArchiveDuplicate = onArchiveDuplicate
        self.deleteAlbumAction = deleteAlbumAction
        _songs = State(initialValue: album.songs)
    }

    /// Album vs playlist mode: playlists remove rows through the owner
    /// (persisted), albums only hide them from this screen.
    private var isPlaylist: Bool { onDeleteSong != nil }

    var body: some View {
        let sections = AlbumSection.groups(of: songs)
        return List {
            Section {
                header
            }
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)

            // Song sections per Apple's rules (see AlbumSection.groups(of:)):
            // one headerless list when the files carry at most "Disc 1",
            // "Disc N" headers only for 2+ distinct real disc tags, and an
            // "Unsorted" section always LAST when unnumbered songs exist
            // (an all-unnumbered album stays one flat list). Rows render
            // from the `songs` state, so a confirmed delete re-sections the
            // remaining rows immediately.
            ForEach(sections) { section in
                songSection(section, isLastSection: section.id == sections.last?.id)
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
        // Art top lands at trace y=115pt (345px). Overlay against the real
        // screenshot: with 24pt the art edge sat at 375px vs the reference's
        // 348px (9pt low, pushing the whole header down), so the gap is 15pt.
        .contentMargins(.top, 15, for: .scrollContent)
        .scrollBounceBehavior(.always, axes: .vertical)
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
                    // 44pt circle, not a glyph-shaped pill — see ToolbarChrome.swift.
                    .circularEllipsisChrome()
                } else {
                    Menu {
                        ForEach(menuActions) { action in
                            Button(action.title, systemImage: action.systemImage,
                                   role: action.role) {
                                action.action()
                            }
                        }
                        // Album-level delete lives at the bottom, past a
                        // divider — same placement as the library long-press
                        // menu below.
                        if let del = deleteAlbumAction {
                            Divider()
                            Button(del.title, systemImage: del.systemImage,
                                   role: del.role) {
                                del.action()
                            }
                        }
                    } label: {
                        ellipsisGlyph
                    }
                    .foregroundStyle(.white)
                    .circularEllipsisChrome()
                }
            }
            // The ellipsis draws its own circular glass; the system shared
            // background here has no override, so it would draw a pill.
            .sharedBackgroundVisibility(.hidden)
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
        if isPlaylist {
            return "Remove \"\(name)\" from this playlist?"
        }
        return onArchiveSong != nil
            ? "Move \"\(name)\" to Archive?"
            : "Delete \"\(name)\" from this album?"
    }

    private var deletePromptButton: String {
        if isPlaylist { return "Remove" }
        return onArchiveSong != nil ? "Move to Archive" : "Delete Song"
    }

    /// Playlists route the confirmed deletion to the owner (persisted
    /// removal); albums with an archive owner move the file to Archive and
    /// hide the row at once, albums without one just hide the row here.
    private func confirmDelete() {
        guard let pending = songPendingDeletion else { return }
        if isPlaylist {
            onDeleteSong?(pending)
        } else if onArchiveSong != nil {
            archiveRow(pending)
        } else if let index = songs.firstIndex(where: { $0.id == pending.id }) {
            songs.remove(at: index)
        }
        songPendingDeletion = nil
    }

    /// Archives the row's OWN copy — shared by the swipe-confirm dialog and
    /// the row menu's "Move to Archive (from this album)". The owner moves
    /// the file into Documents/Archive (see LibraryScanner.archiveFile);
    /// on success the row hides immediately while the library rescan lands,
    /// on failure the row stays (silent-safe, e.g. non-file tracks).
    private func archiveRow(_ song: Song) {
        if onArchiveSong?(song) == true,
           let index = songs.firstIndex(where: { $0.id == song.id }) {
            songs.remove(at: index)
        }
    }

    // MARK: - per-row 3-dot menu

    /// REAL 44pt MENU at the row's trailing edge. It renders the ellipsis
    /// glyph itself as its label (visible, tappable) so tapping the dots
    /// opens Favorite / Add to Playlist / the duplicate-archive entries
    /// instead of playing the row. Two earlier shapes both failed on
    /// device: an invisible `Color.clear` label under a row `.contextMenu`
    /// (the contextMenu breaks the inner menu's tap handling), and the
    /// ellipsis-as-Menu OVERLAID on the row Button — the enclosing Button's
    /// press gesture won every touch inside its full-row content shape, so
    /// the Menu never opened. `row` now places the Menu as a top-layer
    /// SIBLING of the Button, which reliably wins the dots' taps.
    private func rowMenu(for song: Song) -> some View {
        // A pending row (tracklist still loading) has no song to act on.
        Group {
            if song.pending {
                EmptyView()
            } else {
                Menu {
                    rowActions(for: song)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.white)
                        // Optical centering inside the 44pt tap zone: the ellipsis
                        // glyph's box reads 1/3pt high, so a 2/3pt bottom pad lifts the
                        // frame-centred glyph by half of it — layout, not a render-time
                        // .offset.
                        .padding(.bottom, 4.0 / 3)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                        .accessibilityLabel("More actions for \(song.title)")
                }
                // iOS 26: same presentation-conflict isolation as the toolbar
                // menu above (SO 79871713) — gray items + dead taps after the
                // player transition.
                .compositingGroup()
                .padding(.trailing, 12.17) // centers the 44pt zone over the … glyph
            }
        }
    }

    /// Small yellow warning left of the 3-dot menu on rows whose song also
    /// exists in another album (see MediaLibrary's duplicate queries). It is
    /// a leading sibling of the 44pt dots zone in `row`'s trailing stack, so
    /// it never shifts the Menu — the dots keep their traced frame (glyph
    /// TAPPING the badge opens the per-copy archive choices directly — one
    /// destructive entry per other album, so the owner picks WHICH album's
    /// copy moves to Archive without going through the dots menu. Geometry
    /// unchanged: the glyph is the Menu's label, so non-duplicate rows still
    /// emit nothing and the dots keep their traced position.
    @ViewBuilder
    private func duplicateBadge(for song: Song) -> some View {
        if song.isDuplicate {
            Menu {
                ForEach(duplicateCopies?(song) ?? []) { duplicate in
                    Button(role: .destructive) {
                        onArchiveDuplicate?(duplicate.sourceID)
                    } label: {
                        Label("Move to Archive from '\(duplicate.albumTitle)'",
                              systemImage: "archivebox")
                    }
                }
            } label: {
                Image(systemName: "exclamationmark.triangle.fill")
                    // badge box 330,1206 30x28 -> 10x9.33pt at 12pt (symbolic)
                    .font(.system(size: 12))
                    .foregroundStyle(.yellow)
                    .accessibilityLabel("\(song.title) is also in another album — choose which copy to archive")
            }
        }
    }

    // MARK: - header (identical in both traces)

    private var header: some View {
        VStack(spacing: 0) {
            artwork
            if let trailing = headerTrailing {
                // Album name / artist VStack in an HStack with the trailing
                // download icon (owner: download lives here, under the art —
                // nowhere in the library rows). Balancer keeps text centered.
                HStack(spacing: 0) {
                    Color.clear.frame(width: 44)
                    VStack(spacing: 0) {
                        titleText
                        artistsText
                        metadataText
                    }
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    trailing.frame(width: 44)
                }
            } else {
                VStack(spacing: 0) {
                    titleText
                    artistsText
                    metadataText
                }
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            }
            pillsRow
            fullDivider
                .padding(.top, 23)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
    }

    private var titleText: some View {
        Text(album.title)
            .font(.system(size: 22, weight: .bold))
            .frame(height: 16, alignment: .top)
            .padding(.top, 22)
    }

    // Word-wraps onto new lines (never "..." truncation) — the block
    // grows and the metadata/pills below flow down with it.
    private var artistsText: some View {
        Text(album.artists)
            .font(.system(size: 20))
            .foregroundStyle(Palette.secondaryText)
            .frame(minHeight: 14.67, alignment: .top)
            .padding(.top, 14.0)
    }

    private var metadataText: some View {
        Text(album.metadata)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Palette.secondaryText)
            .frame(height: 8.33, alignment: .top)
            .padding(.top, 13.70667)
    }

    private var pillsRow: some View {
        HStack(spacing: 16) {
            ActionPill(icon: "play.fill", title: "Play") { onPlay?() }
            ActionPill(icon: "shuffle", title: "Shuffle") { onShuffle?() }
        }
        .padding(.top, 19.96333)
        .padding(.horizontal, 20)
    }

    private var headerContent: some View {
        VStack(spacing: 0) {
            artwork
            titleText
            artistsText
            metadataText
            pillsRow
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
                // neutral placeholder (never the bundled debug art)
                RoundedRectangle(cornerRadius: 10)
                    .fill(Palette.controlBackground)
                    .frame(width: 254, height: 254)
                    .overlay(Image(systemName: "music.note")
                        .font(.system(size: 254 * 0.3))
                        .foregroundStyle(.white.opacity(0.4)))
                    .artworkOutline(size: 254, cornerRadius: 10)
            }
        }
        // trace 204,345 762x762 rx30 -> 254, rx 10
        .shadow(color: .black.opacity(0.5), radius: 20, y: 8)
    }

    // MARK: - sections

    /// One block of the song list (see AlbumSection.groups(of:)): headerless
    /// when flat, "Disc N" / "Unsorted" otherwise. Row dividers stop at the
    /// song-name edge; only the LAST divider of the LAST section stretches
    /// all the way to the left (trace note). Each SongRow carries its own
    /// bottom divider so the 19.67/19.33 gaps are exact.
    private func songSection(_ section: AlbumSection, isLastSection: Bool) -> some View {
        Section {
            if let header = section.header {
                sectionHeader(header, songs: section.songs)
            }
            // The header's bottom pad delivers the traced gap header box
            // bottom(586.33) -> first song box top(622.67) = 36.33; row
            // cells stay one uniform height (see sectionHeader).
            ForEach(Array(section.songs.enumerated()), id: \.element.id) { index, song in
                row(for: song,
                    dividerStyle: isLastSection && index == section.songs.count - 1
                        ? .full : .indented)
            }
            .onMove(perform: onReorderSongs != nil
                ? { from, to in performMove(fromOffsets: from, toOffset: to) }
                : nil)
        }
        .listSectionSpacing(0)
    }

    /// "Disc N" / "Unsorted" header row (the trace's Disc header geometry —
    /// the "Unsorted" section renders it identically). When a disc's rows
    /// mostly carry a DIFFERENT cover than the album header (multi-disc
    /// albums like 16*29 where each disc has its own art), the disc's own
    /// cover thumbnails next to its title — otherwise the header art is the
    /// disc's art and a second copy would just be noise.
    private func sectionHeader(_ title: String, songs: [Song]) -> some View {
        // gap divider(551) -> "Disc 1" box top(574) = 23
        HStack(spacing: 8) {
            if let discArt = Self.discThumbnail(for: songs, headerArt: album.artworkURL) {
                ArtworkView(url: discArt, size: 30)
                    .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
            }
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .frame(height: 12.33, alignment: .top)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 20)
            // 23 to the trace's Disc ink box, minus the 4.46 line-box slack
            // (asc-cap at 17pt) so the GLYPH ink, not the line box, lands
            // at y=574. The 4/3 the ink reads inside its own box is folded
            // in here and handed back by the bottom pad below.
            .padding(.top, 19.87333)
            // The extra gap before a disc's first song lives on the HEADER,
            // not inside the song cell: otherwise that cell is taller than
            // its siblings, so its swipe pill / row background stretches up
            // to just below "Disc N". Keeping every song cell the same
            // height keeps every swipe pill the same height.
            // 16.66 gap + the 4.46 ink slack the Disc glyph gave back above,
            // less the 4/3 folded into the top pad.
            .padding(.bottom, 20.14)
            .listRowInsets(EdgeInsets())
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden) // must be here too, or the SYSTEM
                                       // separator shows under "Disc N"
    }

    /// A disc's own cover for its section header: the modal artworkURL
    /// across the section's rows, when most rows agree on one AND it isn't
    /// the album header's art. Missing/deleted art reads as no art (nil),
    /// so the header falls back to text-only like everywhere else.
    private static func discThumbnail(for songs: [Song], headerArt: URL?) -> URL? {
        var counts: [URL: Int] = [:]
        for song in songs {
            guard let url = song.artworkURL else { continue }
            if url.isFileURL, !FileManager.default.fileExists(atPath: url.path) { continue }
            counts[url, default: 0] += 1
        }
        guard let (url, n) = counts.max(by: { $0.value < $1.value }),
              n * 2 >= max(songs.count, 1) else { return nil }
        if let headerArt, url == headerArt { return nil }
        return url
    }

    /// One song row. The trailing dots Menu is a SIBLING of the row Button
    /// inside a ZStack — NOT an overlay/nest inside it. Nested inside the
    /// Button (the old arrangement), the enclosing Button's press gesture
    /// won every touch inside its full-row content shape and the Menu never
    /// opened; as the top-layer sibling, the Menu takes the taps that land
    /// in its own 44pt zone while the rest of the row keeps playing. On a
    /// duplicate row the yellow warning badge is a leading sibling of the
    /// Menu — itself a Menu (tap = per-copy archive choices) — and neither
    /// moves the dots from their traced 363.33pt edge; non-duplicate rows
    /// are untouched because the badge emits nothing.
    private func row(for song: Song, dividerStyle: SongRow.DividerStyle) -> some View {
        ZStack(alignment: .trailing) {
            Button {
                if let backendIndex = song.backendIndex {
                    onSelectSong?(backendIndex)
                }
            } label: {
                SongRow(song: song, dividerStyle: dividerStyle)
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())
            HStack(spacing: 0) {
                // The badge is now a TAPPABLE Menu (per-copy archive choices);
                // it still emits nothing on non-duplicate rows, so their
                // layout is untouched and the dots keep their traced edge.
                duplicateBadge(for: song)
                rowMenu(for: song)
            }
        }
        .listRowInsets(EdgeInsets())
        .listRowSeparator(.hidden)
        .swipeToDelete(systemImage: onArchiveSong != nil ? "archivebox" : "trash") {
            songPendingDeletion = song
        }
    }

    private func performMove(fromOffsets: IndexSet, toOffset: Int) {
        guard onReorderSongs != nil else { return }
        songs.move(fromOffsets: fromOffsets, toOffset: toOffset)
        let ids = songs.compactMap(\.sourceID)
        onReorderSongs?(ids)
    }

    // MARK: - song row menu content (3-dot / long-press)

    /// Favorite toggle always; "Add to Playlist…" when an owner wired it up;
    /// duplicate-song entries ("Also in: …" + per-album "Move to Archive")
    /// when the owner supplied the copy map. Sample/preview songs (no
    /// backend id) get a disabled stub.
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
            if onDownloadSong != nil {
                Button {
                    onDownloadSong?(song)
                } label: {
                    Label("Download Offline", systemImage: "arrow.down.circle")
                }
            }
            if onEditSongTags != nil {
                Button {
                    onEditSongTags?(song)
                } label: {
                    Label("Edit Tags…", systemImage: "tag")
                }
            }
            if onShowSongInfo != nil {
                Button {
                    onShowSongInfo?(song)
                } label: {
                    Label("Track Info & Specs…", systemImage: "info.circle")
                }
            }
            let duplicates = duplicateCopies?(song) ?? []
            if !duplicates.isEmpty {
                // Joined once here: an interpolation split across source
                // lines is a syntax error in Swift (the predecessor's kill
                // point — string literals cannot wrap mid-literal).
                let alsoIn = duplicates.map(\.albumTitle)
                    .joined(separator: ", ")
                Section {
                    // Disabled info line: where else this song lives.
                    Button("Also in: \(alsoIn)") {}
                        .disabled(true)
                    // This row's own copy — same path the swipe confirm uses.
                    Button(role: .destructive) {
                        archiveRow(song)
                    } label: {
                        Label("Move to Archive (from this album)",
                              systemImage: "archivebox")
                    }
                    // One action per OTHER album's copy: the user picks
                    // which album's file moves to Archive.
                    ForEach(duplicates) { duplicate in
                        Button(role: .destructive) {
                            onArchiveDuplicate?(duplicate.sourceID)
                        } label: {
                            Label("Move to Archive (from \(duplicate.albumTitle))",
                                  systemImage: "archivebox")
                        }
                    }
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

/// Icon-only swipe action that is still a wide pill: iOS sizes the action from
/// its *title* (an image-only label collapses to a square / circle), so the
/// title is a run of non-breaking spaces — width without visible glyphs — and
/// the action glyph is centred over it.
/// Watches the enclosing list cell's `isSwiped` flag — the same signal Apple
/// Music reads — so custom (hand-drawn) row content can react to a swipe. The
/// system fades its own separator layer during a swipe but not arbitrary row
/// content, so the trace divider needs this to fade like the real app.
private final class SwipeStateWatcher: @unchecked Sendable {
    static let shared = SwipeStateWatcher()
    private var entries: [UUID: (view: UIView, handler: (Bool) -> Void)] = [:]
    private var lastValue: [UUID: Bool] = [:]
    private var link: CADisplayLink?

    func add(_ view: UIView, handler: @escaping (Bool) -> Void) -> UUID {
        let id = UUID()
        entries[id] = (view, handler)
        if link == nil {
            let l = CADisplayLink(target: self, selector: #selector(tick))
            l.add(to: .main, forMode: .common)
            link = l
        }
        return id
    }

    func remove(_ id: UUID) {
        entries[id] = nil
        lastValue[id] = nil
        if entries.isEmpty { link?.invalidate(); link = nil }
    }

    @objc private func tick() {
        // CADisplayLink fires on the main run loop; hop onto the main actor for
        // the UIKit queries (indexPath(for:)/cellForItem(at:)).
        MainActor.assumeIsolated {
            for (id, entry) in entries {
                let swiped = SwipeStateWatcher.isSwipedContext(entry.view)
                if lastValue[id] != swiped {
                    lastValue[id] = swiped
                    entry.handler(swiped)
                }
            }
        }
    }

    /// True when this view's cell — or the cell directly below it — is swiped.
    /// Each row draws its own bottom divider, so the divider *above* a swiped
    /// row belongs to the previous row; both must fade for the row to read as
    /// a free-floating pill.
    @MainActor
    private static func isSwipedContext(_ view: UIView) -> Bool {
        guard let cell = view.enclosingListCell() else { return false }
        if cell.configurationState.isSwiped { return true }
        guard let collection = cell.enclosingCollectionView(),
              let indexPath = collection.indexPath(for: cell) else { return false }
        let below = IndexPath(item: indexPath.item + 1, section: indexPath.section)
        return collection.cellForItem(at: below)?.configurationState.isSwiped ?? false
    }
}

private extension UIView {
    func enclosingListCell() -> UICollectionViewCell? {
        var node: UIView? = self
        while let current = node {
            if let cell = current as? UICollectionViewCell { return cell }
            node = current.superview
        }
        return nil
    }

    func enclosingCollectionView() -> UICollectionView? {
        var node: UIView? = self
        while let current = node {
            if let collection = current as? UICollectionView { return collection }
            node = current.superview
        }
        return nil
    }
}

private struct SwipeStateReader: UIViewRepresentable {
    let onChange: (Bool) -> Void

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        view.backgroundColor = .clear
        context.coordinator.token = SwipeStateWatcher.shared.add(view, handler: onChange)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }

    final class Coordinator {
        var token: UUID?
        deinit { if let token { SwipeStateWatcher.shared.remove(token) } }
    }
}

extension View {
    /// Native trailing swipe (default iOS 26 style): the row becomes a rounded
    /// pill and the action rides beside it. `allowsFullSwipe` stays default
    /// (true): a far swipe fires the handler, which raises the confirm
    /// dialog — the same flow playlists use — so nothing archives by
    /// accident. `systemImage` mirrors what the dialog will do: archivebox
    /// where the owner archives (albums — the app moves files to
    /// Documents/Archive, it never trashes them), trash where rows merely
    /// detach (playlists).
    fileprivate func swipeToDelete(systemImage: String,
                                   _ handler: @escaping () -> Void) -> some View {
        swipeActions(edge: .trailing) {
            Button(role: .destructive, action: handler) {
                // The system lays a swipe action out itself; a custom
                // LabelStyle collapsed it to half height. Keep the default
                // layout and give it an invisible wide title so the resting
                // action is a full-height pill rather than a circle.
                Label(String(repeating: "\u{00A0}", count: 12), systemImage: systemImage)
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
            // SF Symbols include their own side bearings; shuffle needs less
            // stack spacing than play to match the visible icon-to-label gap.
            HStack(spacing: icon == "shuffle" ? 2 : 6) {
                // SF Symbols carry their own vertical bearings: play's box reads
                // 1/3pt low against shuffle's, so a 2/3pt bottom pad lifts the
                // stack-centred glyph by half of it.
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .semibold)) // trace play 11.67x13, shuffle 18x14.33
                    .padding(.bottom, icon == "play.fill" ? 2.0 / 3 : 0)
                Text(title)
                    .font(.system(size: 17, weight: .semibold)) // measured label size; spacing is independent
            }
            .foregroundStyle(Palette.pillIcon)
            // The icon+label group reads 1/3pt high in the 48pt pill; a 2/3pt
            // top pad pushes the centred group down by half of it.
            .padding(.top, 2.0 / 3)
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
    var dividerStyle: DividerStyle = .indented

    enum DividerStyle { case indented, full }

    /// True while the enclosing list cell reports `isSwiped`. Mirrors the
    /// system's own separator fade for the hand-drawn trace divider.
    @State private var isSwiped = false

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 13) {
                // Number column: a 14pt box at the trace's x24pt with the digit
                // CENTRED in it. Apple Music centres the track number, so each
                // digit sits on its own side bearing — the trace's "1" ink
                // starts at 85px and "2" at 83px, 2px to its left. (A leading
                // frame puts every digit on one origin, which is why "1"
                // matched while "2" read 3px right.) Column centre = 24 + 7 =
                // 31pt, so ink lands at 31 - advance/2 + inkX: 85.4px for "1",
                // 82.5px for "2". The 13pt stack gap puts the title column at
                // 24 + 14 + 13 = 51pt, exactly where it already measured.
                // Unnumbered rows (no track-number tag on the file) render a
                // BLANK column — Apple never guesses a position for untagged
                // files — while `number` stays computed for stable ordering.
                Text(song.unnumbered ? "" : "\(song.number)")
                    .font(.system(size: 16)) // "17" box 14.33x11.33
                    .foregroundStyle(Palette.trackNumber) // #808080 per trace
                    .frame(minWidth: 14, alignment: .center)
                // Title at its NATURAL line height so both glyphs centre on
                // one line (the traced row note); a fixed-height top-aligned
                // frame pushed the title visibly off the number's centre.
                Text(song.pending ? "" : song.title)
                    .font(.system(size: 17))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    // A pending row is a shell, not a song: its real title is
                    // still on the wire. It carries no trailing menu either —
                    // see rowMenu in AlbumDetailView, which returns EmptyView
                    // for these rows.
                    .padding(.trailing, song.isDuplicate && !song.pending ? 58 : 44)
                    .frame(maxWidth: .infinity, alignment: .leading)
                // Trailing ellipsis is rendered by the row's Menu label (see
                // rowMenu) so it's a real tappable button — not a static glyph.
            }
            .foregroundStyle(.white)
            // Trace gaps are measured to the text INK, but padding sits against
            // the LINE BOX: at 17pt SF the line is 20.02 tall with 4.46 above
            // the cap and 3.59 below the baseline, so to keep the ink at
            // divider+19.67 / divider+19 (52pt pitch) the padding must be
            // reduced by those slack amounts — otherwise each row grows ~8pt.
            .padding(.top, 15.21)
            .padding(.bottom, 15.43667)
            .padding(.leading, 24)
            .padding(.trailing, 26.67) // dots right edge 363.33pt

            // bottom divider of THIS row (1pt #2A2A2C)
            Rectangle()
                .fill(Palette.separator)
                .frame(height: 1)
                .padding(.leading, dividerStyle == .full ? 20 : 51)
                .padding(.trailing, 20)
                .opacity(isSwiped ? 0 : 1)
                .animation(.easeOut(duration: 0.18), value: isSwiped)
                .background(SwipeStateReader { isSwiped = $0 })
        }
    }
}

private struct SongFooter: View {
    let text: String

    var body: some View {
        Text(text)
            // 15.67 not 16: the overlay showed our footer glyphs 1px taller
            .font(.system(size: 15.67)) // footer box 356x34 px = 118.67x11.33
            .foregroundStyle(Palette.secondaryText)
            .frame(height: 11.33, alignment: .top)
            .frame(maxWidth: .infinity, alignment: .leading)
            // gap divider -> footer box = 20, minus 0.33 (1px high in overlay)
            .padding(.top, 19.67)
            .padding(.bottom, 8)
            .padding(.leading, 21)
    }
}

/// One entry in an album/playlist header … menu. Owners (LocalAlbumView,
/// PlaylistDetailView) pass these so the shared detail screen keeps its
/// ellipsis without the base view knowing about playlists.
///
/// `id` defaults to the title: owners build this array inline in `body`,
/// so a fresh `UUID()` per render would churn every entry's identity on
/// each render (notably every second while playing, from player ticks) and
/// collapse an open menu / eat its taps. Titles are unique within a menu,
/// so they are stable keys; pass an explicit id only if yours repeat.
struct AlbumMenuAction: Identifiable {
    let id: String
    let title: String
    let systemImage: String
    var role: ButtonRole? = nil
    let action: () -> Void

    init(id: String? = nil, title: String, systemImage: String,
         role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.id = id ?? title
        self.title = title
        self.systemImage = systemImage
        self.role = role
        self.action = action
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
