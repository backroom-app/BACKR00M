import ArtistGridKit
import SwiftUI

/// The Home tab: the ArtistGrid explorer.
///
/// ArtistGrid is a community archive of artist trackers — spreadsheets of
/// eras, unreleased songs, comps and yedits per artist — and ArtistGridKit
/// (a sibling project, built against their live endpoints) is its client.
/// Home renders that catalog the Apple Music way: a plain grid of artist
/// cards plus local fuzzy search over the whole archive (the site has no
/// search endpoint; the kit fetches the artist list once and caches it by
/// ETag, so browsing costs ~1 request per 30 minutes), then an artist screen
/// that streams straight from the tracker's resolved hosts.
///
/// Playback rides the same `catalogTrack` path as Audius: the resolver hands
/// back a full-length direct audio URL (pillows, R2, …) — resolved up front
/// for every row while the "Checking links i/n…" pass runs, so an artist
/// screen only ever lists songs that play, and a tap starts playback
/// instantly. Skip and auto-advance ride the stored URLs for free.
struct HomeExploreView: View {
    @State private var artists: [Artist] = []
    @ObservedObject private var modules = ModuleRegistry.shared
    @State private var loading = true
    @State private var failure: String?
    @State private var query = ""
    @State private var showSettings = false
    /// iOS 27 toolbar background fade (liquid glass): true once the grid
    /// scrolls down, false back at the top. Animated on change.
    @State private var toolbarScrolledDown = false
    private func setToolbarScrolled(_ down: Bool) {
        if down != toolbarScrolledDown {
            withAnimation(.easeOut(duration: 0.15)) { toolbarScrolledDown = down }
        }
    }

    /// The Library grid's fixed tile columns; artist cards share the album
    /// tile's exact sizing (169 / 12 / 12).
    private let artistGridColumns: [GridItem] = [
        GridItem(.fixed(169), spacing: 12, alignment: .leading),
        GridItem(.fixed(169), spacing: 12, alignment: .leading),
    ]

    private var matches: [Artist] {
        query.trimmingCharacters(in: .whitespaces).isEmpty
            ? artists
            : TrackSearch.artists(artists, matching: query)
    }

    private var isSearching: Bool {
        !query.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Group {
                if loading {
                    VStack(spacing: 10) {
                        Text("Opening the archive…")
                            .font(.system(size: 14))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let failure {
                    Text(failure)
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(30)
                } else {
                    gallery
                }
            }
            .background(Color.black)
            .task { await load() }
            .onChange(of: modules.installed.map(\.moduleID)) {
                artists = []
                Task { await load() }
            }
        }
        // Pinned top search (navigation-bar drawer, always visible): the
        // iOS 26 bottom placement crowds the tab bar + mini-player stack
        // and overlaps it — no shipped app puts a bottom field in the same
        // view as a tab bar. Top drawer is the Apple Music pattern.
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search artists")
    }

    /// The grid is just artists: no rail, no hero. One list serves both
    /// states, keyed on `isSearching`.
    private var gallery: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 26) {                    if isSearching && matches.isEmpty {
                        Text("No artists matched “\(query)”.")
                            .font(.system(size: 15))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 20)
                    } else {
                        sectionHeader(isSearching ? "Results" : "All Artists")
                            // Library's gap above "Recently Added": 30.33pt from the rule to
                            // the cap top; here it measured 14.67 from the search field.
                            .padding(.top, 15.67)
                        LazyVGrid(columns: artistGridColumns, spacing: 0) {
                            ForEach(matches) { artist in
                                NavigationLink(value: artist) {
                                    ArtistCard(artist: artist, imageURL: ArtistGridAPI.shared.artistImageURL(for: artist))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 21.33)
                    }
                }
                .padding(.bottom, 40)
            }
            .onScrollGeometryChange(for: CGFloat.self) {
                $0.contentOffset.y + $0.contentInsets.top
            } action: { _, offset in setToolbarScrolled(offset > 4) }
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Text("Home")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(.white)
                    .fixedSize()
                    // Fade on scroll like Library (the field has none here
                    // — pinned search lives in the drawer on this tab).
                    .opacity(toolbarScrolledDown ? 0 : 1)
                    .animation(.easeOut(duration: 0.25), value: toolbarScrolledDown)
            }
            .sharedBackgroundVisibility(.hidden)
            ToolbarItem(placement: .topBarTrailing) {
                Button { showSettings = true } label: {
                    Image(systemName: "ellipsis")
                }
                .circularEllipsisChrome()
                .opacity(toolbarScrolledDown ? 0 : 1)
                .animation(.easeOut(duration: 0.25), value: toolbarScrolledDown)
            }
            // Circular chrome is drawn by us now, so the system shared
            // (pill) background must not draw as well.
            .sharedBackgroundVisibility(.hidden)
        }
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        .usesToolbarBackgroundSetting(scrolledDown: toolbarScrolledDown, hideScrollBlur: true)
        .sheet(isPresented: $showSettings) {
            BackendSettingsView()
        }
        .navigationDestination(for: Artist.self) { artist in
            ArtistCatalogView(artist: artist)
        }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 22, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 20)
    }

    private func load() async {
        guard artists.isEmpty else { return }
        ModuleRegistry.shared.warmUp()
        loading = true
        failure = nil
        do {
            LaunchProbe.mark("home load start")
            artists = try await ArtistGridAPI.shared.fetchArtists()
            LaunchProbe.mark("home artists (\(artists.count))")
        } catch {
            // Task cancellation (navigate away / reload) is normal — never
            // surface it as a failure. Only real network errors set failure.
            if error is CancellationError { loading = false; return }
            if (error as? URLError)?.code == .cancelled { loading = false; return }
            if case .unavailable? = error as? ArtistGridError {
                failure = "Add a Trackers module in Settings → Modules to see artists here."
            } else {
                failure = "Couldn't load trackers: \(error.localizedDescription)"
            }
        }
        loading = false
    }
}

// MARK: - Cards

/// A standard artist card, mirroring LibraryView's album cell exactly —
/// 169pt art (the grid's fixed two-column tile, +1pt rounder corner as
/// measured there), the 1px inside hairline (Theme.artworkOutline at the
/// art's own size — see how the Library/genre grids apply it), 13pt medium
/// white title and 13pt #828287 subtitle at the same 7/2pt tops, and the
/// same 18pt cell bottom gap. The archive's "links work" line + ⭐ form the
/// subtitle, so the info survives the album-cell pattern gracefully.
private struct ArtistCard: View {
    let artist: Artist
    let imageURL: URL?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ArtworkView(url: imageURL, size: 169, cornerRadius: 169 * 0.04 + 1)
                .artworkOutline(size: 169, cornerRadius: 169 * 0.04 + 1)
            Text(artist.name)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white)
                .lineLimit(1)
                .padding(.top, 7)
            HStack(spacing: 3) {
                if artist.isBest {
                    Image(systemName: "star.fill")
                        .font(.system(size: 9))
                        .foregroundStyle(.yellow)
                }
                // Only a problem is worth a word: "Links work" on every card said
                // nothing (owner). A space keeps every card's height the same.
                Text(artist.isLinkWorking ? " " : "Links partial")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.gridSubtitle)
                    .lineLimit(1)
            }
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 18)
        .contentShape(Rectangle())
    }
}
