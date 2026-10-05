import SwiftUI

// Rebuilt from the Library tab trace (~/Downloads/Untitled.zip, 1170x2532 px
// @3x = 390x844 pt; pt = px / 3). System navigation bar (large title =
// the trace's "Libary Title (toolbar, default leading)" box); trailing
// ellipsis (plain, no circle) + profile are standard toolbar buttons. All five
// nav-row icons share ONE symbol size (22pt, fitted to their ~66px trace boxes)
// and are red; labels are white and left-aligned at x≈62pt (trace x=184-187px);
// each touch target is a 44pt square centered on the glyph.
//
// The "Albums" grid below the nav rows is LIVE: it shows the local library,
// populated from audio files the user drags into the app's own folder in the
// Files app (On My iPhone → Music), parsed from their real tags. Tap a tile
// to play the album.
struct LibraryView: View {
    // Music-style chrome: big leading "Library" + trailing buttons as plain
    // toolbar items; fade scrubs with the finger, snaps on release.
    @State private var showSettings = false
    // Scrubbed chrome (matches Apple: fade starts with the first px of scroll
    // and tracks the finger; reference flick covers ~150-250px ≈ 60pt, so
    // the range sits mid-band. All elements share one curve — the flick is
    // too fast to unmix per-element shapes; a slow-drag reference would
    // resolve that).
    // Release between endpoints snaps to the nearest one, so it can never
    // park mid-fade. Glass/bar are binary and flip exactly at full fade,
    // where content is 0 (invisible switch). Layout never changes.
    @State private var scrollProgress: CGFloat = 0
    @State private var snapOpacity: CGFloat? = nil
    @State private var chromeGone = false
    @State private var pendingHide = false
    private let fadeRangePts: CGFloat = 60
    private let snapSeconds = 0.15
    private let chromeBlurMax: CGFloat = 3
    private var displayedChrome: CGFloat { snapOpacity ?? (1 - scrollProgress) }
    @StateObject private var library = MediaLibrary.shared
    @ObservedObject private var videoDriver = ToolbarVideoDriver.shared
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    navRows
                    albumsSection
                }
            }
            .background(Color.black)
            // Files-app folder drops happen while the app is backgrounded or
            // the Files sheet is up — rescan every time we come back to the
            // foreground (cheap: reads tags of new files only when seen).
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    // Returning from Files: pick up anything newly dropped.
                    Task { await library.refresh(forceScan: true) }
                }
            }
            // "Open in Music" from Files/Share sheet:
            .onOpenURL { url in
                Task {
                    await library.importFiles(at: [url])
                    await library.refresh()
                }
            }
            // Scrubbed chrome: content opacity/blur follow scroll offset directly
            // over fadeRangePts (finger-locked, no lag); release between
            // endpoints snaps to the nearest one so it can never park mid-fade.
            // Glass/bar are binary and flip exactly at full fade, where
            // content is 0 (invisible switch). Layout never changes.
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackgroundVisibility(
                chromeGone ? .hidden : .visible, for: .navigationBar
            )
            .onScrollGeometryChange(for: CGFloat.self) {
                (videoDriver.offset ?? ($0.contentOffset.y + $0.contentInsets.top))
            } action: { _, offset in
                pendingHide = false
                snapOpacity = nil
                let progress = max(0, min(1, offset / fadeRangePts))
                scrollProgress = progress
                chromeGone = progress >= 1
            }
            .onScrollPhaseChange { _, phase in
                guard phase == .idle else { return }
                let progress = scrollProgress
                guard progress > 0 && progress < 1 else {
                    snapOpacity = nil
                    return
                }
                let target: CGFloat = progress > 0.5 ? 0 : 1
                withAnimation(.easeOut(duration: snapSeconds)) {
                    snapOpacity = target
                }
                if target == 0 {
                    pendingHide = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + snapSeconds) {
                        if pendingHide { chromeGone = true; pendingHide = false }
                    }
                } else {
                    chromeGone = false
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("Library")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(.white)
                        .fixedSize()
                        .opacity(displayedChrome)
                        .blur(radius: pow(1 - displayedChrome, 0.6) * chromeBlurMax)
                }
                .sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .topBarTrailing) {
                    // plain 3-dot glyph — NO circle (trace: bare ellipsis)
                    Button { showSettings = true } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 17, weight: .semibold))
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                    .opacity(displayedChrome)
                    .blur(radius: pow(1 - displayedChrome, 0.6) * chromeBlurMax)
                }
                .sharedBackgroundVisibility(
                    chromeGone ? .hidden : .visible
                )
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showSettings = true } label: {
                        Image(systemName: "person.crop.circle")
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                    .opacity(displayedChrome)
                    .blur(radius: pow(1 - displayedChrome, 0.6) * chromeBlurMax)
                }
                .sharedBackgroundVisibility(
                    chromeGone ? .hidden : .visible
                )
            }
            .sheet(isPresented: $showSettings) {
                BackendSettingsView()
            }
            .task { await library.refresh() }
        }
    }

    // MARK: - nav rows (Playlists / Artists / Albums / Songs / Favorites)

    private var navRows: some View {
        VStack(spacing: 0) {
            // Playlists pushes the user-playlist grid.
            NavigationLink {
                PlaylistsView()
            } label: {
                navRowContent(icon: "music.note.list", label: "Playlists")
            }
            .buttonStyle(.plain)
            navButton(icon: "music.mic", label: "Artists")   // mic-on-stand glyph
            navButton(icon: "square.stack", label: "Albums")
            navButton(icon: "music.note", label: "Songs")
            // Favorites (star) pushes the favorited-songs list.
            NavigationLink {
                FavoritesView()
            } label: {
                navRowContent(icon: "star", label: "Favorites", withDivider: false)
            }
            .buttonStyle(.plain)
        }
    }

    private func navButton(icon: String, label: String) -> some View {
        Button(action: {}) {
            navRowContent(icon: icon, label: label)
        }
        .buttonStyle(.plain)
    }

    private func navRowContent(icon: String, label: String, withDivider: Bool = true) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                // ALL FIVE icons: 22pt regular (trace boxes ~66px @3x);
                // 44pt touch zone centered on the glyph
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundStyle(Palette.pillIcon)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                    .padding(.leading, 10) // glyph left edge lands x21
                // label LEFT-ALIGNED right after the icon (trace x62.33),
                // vertically CENTERED against the icon glyph: the label
                // box is a full 44pt-tall box (like the icon), so both
                // glyphs sit on the row's vertical center line
                Text(label)
                    .font(.system(size: 18))
                    .foregroundStyle(Color.white)
                    .frame(width: 160, height: 44, alignment: .leading)
                    .padding(.leading, 8.33)
                Spacer(minLength: 0)
                // arrow box 21x36 px = 7x12
                Image(systemName: "chevron.right")
                    .font(.system(size: 13.66, weight: .semibold))
                    .foregroundStyle(Palette.secondaryText)
                    .frame(width: 7, height: 12)
                    .padding(.trailing, 22.67) // arrow right edge 367.33pt
            }
            .frame(height: 51) // 52pt row pitch incl. 1pt divider
            if withDivider {
                // divider: 1pt (42,42,43)=#2A2A2B, x61 -> 374 (w313)
                Rectangle()
                    .fill(Palette.separator)
                    .frame(height: 1)
                    .padding(.leading, 61)
                    .padding(.trailing, 16)
            }
        }
    }

    // MARK: - Albums (local library)

    private var albumsSection: some View {
        VStack(spacing: 0) {
            // gap Downloads divider(361) -> header box top(391) = 30
            HStack {
                Text("Albums")
                    .font(.system(size: 22, weight: .bold)) // box 466x48 = 155.33x16
                    .foregroundStyle(.white)
                    .frame(height: 16, alignment: .top)
                Spacer()
                if library.isScanning {
                    ProgressView().controlSize(.small)
                }
            }
            .padding(.top, 30)
            .padding(.horizontal, 21.33)

            if library.albums.isEmpty {
                emptyAlbumsHint
            } else {
                LazyVGrid(columns: gridColumns, spacing: 0) {
                    ForEach(library.albums) { album in
                        NavigationLink { LocalAlbumView(album: album) } label: {
                            albumCell(album)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.top, 18.33)
            }
        }
    }

    private var emptyAlbumsHint: some View {
        VStack(spacing: 6) {
            Text("No music yet")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white.opacity(0.55))
            Text("In the Files app, open On My iPhone → Music and drag your audio files into that folder.")
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            if let error = library.lastImportError {
                Text(error).font(.footnote).foregroundStyle(.orange)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
        .padding(.horizontal, 32)
    }

    private var gridColumns: [GridItem] {
        [
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
        ]
    }

    private func albumCell(_ album: LocalAlbum) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ArtworkView(url: album.artworkURL, size: 169)
            Text(album.title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.top, 8)
            Text(album.artistName)
                .font(.system(size: 13))
                .foregroundStyle(Palette.gridSubtitle)
                .lineLimit(1)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 18)
    }
}


// ---- toolbar-video build-copy stubs (never in production) ----
@MainActor
final class MediaLibrary: ObservableObject {
    static let shared = MediaLibrary()
    @Published var isScanning = false
    @Published var albums: [LocalAlbum] = []
    var lastImportError: String? = nil
    func refresh() async {}
    func refresh(forceScan: Bool) async {}
    func importFiles(at urls: [URL]) async {}
}
struct LocalAlbum: Identifiable {
    let id = UUID()
    var title = ""
    var artistName = ""
    var artworkURL: URL? = nil
}
struct ArtworkView: View {
    var url: URL?
    var size: CGFloat
    var body: some View { Color.gray.frame(width: size, height: size) }
}
struct LocalAlbumView: View {
    var album: LocalAlbum
    var body: some View { Text(album.title) }
}
struct PlaylistsView: View { var body: some View { Text("P") } }
struct FavoritesView: View { var body: some View { Text("F") } }
struct BackendSettingsView: View { var body: some View { Text("S") } }
