import TrackerKit
import SwiftUI

/// The Home tab: the Tracker explorer.
///
/// Tracker is a community archive of artist trackers — spreadsheets of
/// eras, unreleased songs, comps and yedits per artist — and TrackerKit
/// (a sibling project, built against their live endpoints) is its client.
/// Home renders that catalog the reference app's way: a plain grid of artist
/// cards plus local fuzzy search over the whole archive (the site has no
/// search endpoint; the kit fetches the artist list once and caches it by
/// ETag, so browsing costs ~1 request per 30 minutes), then an artist screen
/// that streams straight from the tracker's resolved hosts.
struct HomeExploreView: View {
    @State private var artists: [Artist] = []
    @ObservedObject private var modules = ModuleRegistry.shared
    @State private var loading = true
    @State private var failure: String?
    @State private var query = ""
    @State private var showSettings = false
    @State private var loadGeneration = 0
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
    private let trackerColumns: [GridItem] = [
        GridItem(.fixed(169), spacing: MediaGrid.gap, alignment: .leading),
        GridItem(.fixed(169), spacing: MediaGrid.gap, alignment: .leading),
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
                    VStack(spacing: Design.Space.ml) {
                        Text("Opening the archive…")
                            .font(.system(size: Design.Trackers.loadingFont))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if let failure {
                    Text(failure)
                        .font(.system(size: Design.TextSize.subheadline))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(Design.Trackers.failurePad)
                } else {
                    gallery
                }
            }
            .background(Color.black)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    PageTitleText(text: "Trackers")
                        .opacity(toolbarScrolledDown ? 0 : 1)
                        .animation(.easeOut(duration: 0.25), value: toolbarScrolledDown)
                }
                .sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .topBarTrailing) {
                    TopBarButton(systemName: "ellipsis", label: "Settings") { showSettings = true }
                        .opacity(toolbarScrolledDown ? 0 : 1)
                        .animation(.easeOut(duration: 0.25), value: toolbarScrolledDown)
                }
                .sharedBackgroundVisibility(toolbarScrolledDown ? .hidden : .visible)
            }
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .hidesToolbarBackground()
            .sheet(isPresented: $showSettings) {
                BackendSettingsView()
                    .sheetHeights([.large])
            }
            .navigationDestination(for: Artist.self) { artist in
                ArtistCatalogView(artist: artist)
            }
            .task { await load() }
            .onChange(of: modules.installed.map(\.moduleID)) {
                artists = []
                loadGeneration += 1
                Task { await load() }
            }
        }
        .tint(nil)
        // Pinned top search (navigation-bar drawer, always visible): the
        // iOS 26 bottom placement crowds the tab bar + mini-player stack
        // and overlaps it — no shipped app puts a bottom field in the same
        // view as a tab bar. Top drawer is the reference app's pattern.
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search artists")
    }

    /// The grid is just artists: no rail, no hero. One list serves both
    /// states, keyed on `isSearching`.
    private var gallery: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: Design.Trackers.exploreStackGap) {                    if isSearching && matches.isEmpty {
                        Text("No artists matched “\(query)”.")
                            .font(.system(size: Design.TextSize.subheadline))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, Design.Page.side)
                    } else {
                        sectionHeader(isSearching ? "Results" : "All Artists")
                            // Library's gap above "Recently Added": 30.33pt from the rule to
                            // the cap top; here it measured 14.67 from the search field.
                            .padding(.top, Design.Trackers.exploreSectionTop)
                        LazyVGrid(columns: trackerColumns, spacing: MediaGrid.gap) {
                            ForEach(matches) { artist in
                                NavigationLink(value: artist) {
                                    ArtistCard(artist: artist, imageURL: TrackerAPI.shared.artistImageURL(for: artist))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, Design.Trackers.exploreGridSide)
                    }
                }
                .padding(.bottom, Design.Trackers.scrollBottom)
            }
            .onScrollGeometryChange(for: CGFloat.self) {
                $0.contentOffset.y + $0.contentInsets.top
            } action: { _, offset in setToolbarScrolled(offset > 4) }
        }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: Design.TextSize.title2, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, Design.Page.side)
    }

    private func load() async {
        guard artists.isEmpty else { return }
        ModuleRegistry.shared.warmUp()
        loadGeneration += 1
        let generation = loadGeneration
        loading = true
        failure = nil
        do {
            LaunchProbe.mark("home load start")
            let fetched = try await TrackerAPI.shared.fetchArtists()
            guard generation == loadGeneration else { return }
            artists = fetched
            LaunchProbe.mark("home artists (\(artists.count))")
        } catch {
            guard generation == loadGeneration else { return }
            // Task cancellation (navigate away / reload) is normal — never
            // surface it as a failure. Only real network errors set failure.
            if error is CancellationError { loading = false; return }
            if (error as? URLError)?.code == .cancelled { loading = false; return }
            if case .unavailable? = error as? TrackerError {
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
/// white title and 13pt #828287 subtitle at the same 7/2pt tops.
private struct ArtistCard: View {
    let artist: Artist
    let imageURL: URL?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ArtworkView(url: imageURL, size: 169, cornerRadius: 169 * 0.04 + 1)
                .artworkOutline(size: 169, cornerRadius: 169 * 0.04 + 1)
            ArtistNameRow(artist: artist)
                .padding(.top, Design.Trackers.artistCardNameTop)
            Text(artist.isLinkWorking ? "Links work" : "Links partial")
                .font(.footnote)
                .foregroundStyle(Palette.gridSubtitle)
                .lineLimit(1)
                .padding(.top, Design.Space.xxs)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}

private struct ArtistNameRow: View {
    let artist: Artist

    var body: some View {
        HStack(spacing: Design.Trackers.artistNameRowGap) {
            Text(artist.name)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.white)
                .lineLimit(1)
            if artist.isBest {
                Image(icon: "star.fill")
                    .font(.caption2)
                    .foregroundStyle(.yellow)
            }
        }
    }
}
