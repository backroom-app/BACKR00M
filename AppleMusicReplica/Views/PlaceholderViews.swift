import SwiftUI

// Rebuilt from the Library tab trace (~/Downloads/Untitled.zip, 1170x2532 px
// @3x = 390x844 pt; pt = px / 3). System navigation bar (large title =
// the trace's "Libary Title (toolbar, default leading)" box); trailing
// ellipsis (plain, no circle) + profile are standard toolbar buttons. All five
// nav-row icons share ONE symbol size (22pt, fitted to their ~66px trace boxes)
// and are red; labels are white and left-aligned at x≈62pt (trace x=184-187px);
// each touch target is a 44pt square centered on the glyph.
struct LibraryView: View {
    // iOS 26-style minimize: the top bar (large "Library" title + trailing
    // buttons) stays pinned while the user is at the top of the list, then
    // slides away as soon as the list scrolls down so content gets the full
    // viewport — exactly what Apple Music does. (toolbarMinimizeBehavior(.onScrollDown)
    // is an iOS 27 API and is absent from the 26.x SDK, so this is reproduced
    // from the scroll offset: bar hides after scrolling ~90pt, returns on any
    // upward scroll or when dragged back to the top.)
    @State private var navBarHidden = false
    @State private var baseOffset: CGFloat?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    navRows
                    recentlyAdded
                }
            }
            .background(Color.black)
            .navigationTitle("Library")
            .navigationBarTitleDisplayMode(.large)
            .toolbar(navBarHidden ? .hidden : .visible, for: .navigationBar)
            .onScrollGeometryChange(for: CGFloat.self) { geometry in
                geometry.contentOffset.y
            } action: { old, new in
                guard let base = baseOffset else {
                    baseOffset = new
                    return
                }
                let delta = new - old
                if navBarHidden {
                    // any upward scroll — or an over-pull at the very top —
                    // brings the bar back
                    if delta < -0.5 {
                        navBarHidden = false
                    }
                } else {
                    // base keeps trailing the top-most offset reached, so the
                    // "distance scrolled" is inset-agnostic (the inset changes
                    // when the bar appears/disappears)
                    if new < base { baseOffset = new }
                    if delta > 0.5, new - base > 90 {
                        navBarHidden = true
                    }
                }
            }
            .animation(.easeOut(duration: 0.22), value: navBarHidden)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    // plain 3-dot glyph — NO circle (trace shows bare ellipsis)
                    Button(action: {}) {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 17, weight: .semibold))
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "person.crop.circle")
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.white)
                }
            }
        }
    }

    // MARK: - nav rows (Playlists / Artists / Albums / Songs / Downloaded)

    private var navRows: some View {
        VStack(spacing: 0) {
            navRow(icon: "music.note.list", label: "Playlists")
            navRow(icon: "music.mic", label: "Artists")   // mic-on-stand glyph
            navRow(icon: "square.stack", label: "Albums")
            navRow(icon: "music.note", label: "Songs")
            navRow(icon: "arrow.down.circle", label: "Downloaded",
                   withDivider: false)  // real app: NO line under the last row
        }
    }

    private func navRow(icon: String, label: String, withDivider: Bool = true) -> some View {
        Button(action: {}) {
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
        .buttonStyle(.plain)
        .contentShape(Rectangle())
    }

    // MARK: - Recently Added

    private var recentlyAdded: some View {
        VStack(spacing: 0) {
            // gap Downloads divider(361) -> header box top(391) = 30
            Text("Recently Added")
                .font(.system(size: 22, weight: .bold)) // box 466x48 = 155.33x16
                .foregroundStyle(.white)
                .frame(height: 16, alignment: .top)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 30)
                .padding(.leading, 21.33)

            // gap header box bottom(407) -> art top(425.33) = 18.33
            LazyVGrid(columns: gridColumns, spacing: 0) {
                NavigationLink { AlbumDetailView(album: .sample) } label: {
                    albumCell(albumTitle: "16*29", artists: "Playboi Carti, Lil Uzi Vert, ...")
                }
                .buttonStyle(.plain)
                NavigationLink { AlbumDetailView(album: .multiDiscSample) } label: {
                    albumCell(albumTitle: "16*29", artists: "Playboi Carti, Lil Uzi Vert, ...")
                }
                .buttonStyle(.plain)
                NavigationLink { AlbumDetailView(album: .sample) } label: {
                    // duplicate album bug (real Apple Music): feature credits
                    // make one album show up twice in the grid — same tile,
                    // same caption, intentionally
                    albumCell(albumTitle: "16*29", artists: "Playboi Carti, Lil Uzi Vert, ...")
                }
                .buttonStyle(.plain)
                NavigationLink { AlbumDetailView(album: .multiDiscSample) } label: {
                    albumCell(albumTitle: "16*29", artists: "Playboi Carti, Lil Uzi Vert, ...")
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 18.33)
        }
    }

    private var gridColumns: [GridItem] {
        [
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
            GridItem(.fixed(169), spacing: 12, alignment: .leading),
        ]
    }

    private func albumCell(albumTitle: String, artists: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Image("CoverArt")
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 169, height: 169) // trace 507x507 rx25
                .clipShape(RoundedRectangle(cornerRadius: 8.33))
            // Real pixels (IMG_2445 @3x): art bottom 1782px, caption title ink
            // 1813-1840 (28px cap = 13pt, NOT 17pt — the old 17pt bold is why
            // the captions never matched the trace), artist ink 1865-1895 in
            // (130,130,135)=#828287. Box tops below mirror the trace's boxes.
            //
            // gap art bottom(594.33) -> title box top(604.33) = 10
            // title box h 28px = 9.33 @ 13pt semibold
            Text(albumTitle)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .frame(height: 9.33, alignment: .top)
                .offset(y: -3.4) // lift so glyph cap-top sits at the box top
                .padding(.top, 10)
            // gap title bottom(613.67) -> artist top(621.67) = 8
            // artist box h 29px = 9.67 @ 13pt regular
            Text(artists)
                .font(.system(size: 13))
                .foregroundStyle(Palette.gridSubtitle)
                .frame(height: 9.67, alignment: .top)
                .offset(y: -3.4)
                .padding(.top, 8)
        }
        // grid row pitch 229.33pt (y1276 -> y1964)
        .padding(.bottom, 23.33)
    }
}

struct HomeView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Home", systemImage: "house")
                .navigationTitle("Home")
        }
    }
}

struct RadioView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView("Radio", systemImage: "dot.radiowaves.left.and.right")
                .navigationTitle("Radio")
        }
    }
}

struct SearchView: View {
    @State private var query = ""

    var body: some View {
        NavigationStack {
            ContentUnavailableView("Search", systemImage: "magnifyingglass")
                .navigationTitle("Search")
        }
        .searchable(text: $query, placement: .automatic, prompt: "Search")
    }
}
