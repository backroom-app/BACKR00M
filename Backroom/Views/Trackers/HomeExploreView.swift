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
    @State private var loads = Newest()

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
                }
                .sharedBackgroundVisibility(.hidden)
                ToolbarItem(placement: .topBarTrailing) {
                    TopBarButton(systemName: "ellipsis", label: "Settings") { showSettings = true }
                }
            }
            .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
            .hidesToolbarBackground()
            .navigationDestination(isPresented: $showSettings) {
                BackendSettingsView()
            }
            .navigationDestination(for: Artist.self) { artist in
                ArtistCatalogView(artist: artist)
            }
            .task { await load() }
            .onChange(of: modules.installed.map(\.moduleID)) {
                artists = []
                loads.next()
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
                        TileGridView {
                            ForEach(matches) { artist in
                                NavigationLink(value: artist) {
                                    ArtistCard(artist: artist, imageURL: TrackerAPI.shared.artistImageURL(for: artist))
                                }
                                .buttonStyle(.plain)
                                .contextMenu { ArtistMenu(name: artist.baseName, from: .tracker(artist)) }
                                .plainMenuTint()
                            }
                        }
                    }
                }
                .padding(.bottom, Design.Trackers.scrollBottom)
            }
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
        let ticket = loads.next()
        loading = true
        failure = nil
        do {
            LaunchProbe.mark("home load start")
            let fetched = try await TrackerAPI.shared.fetchArtists()
            guard loads.holds(ticket) else { return }
            artists = fetched
            LaunchProbe.mark("home artists (\(artists.count))")
        } catch {
            guard loads.holds(ticket) else { return }
            if error.isCancellation { loading = false; return }
            if case .unavailable? = error as? TrackerError {
                failure = "Add a Trackers module in Settings → Modules to see artists here."
            } else {
                failure = ErrorNotice.text(error) { "Couldn't load trackers: \($0)" }
            }
        }
        loading = false
    }
}

// MARK: - Cards

private struct ArtistCard: View {
    let artist: Artist
    let imageURL: URL?

    var body: some View {
        let side = TileGrid.side()
        GridTile(title: artist.name, subtitle: artist.isLinkWorking ? "Links work" : "Links partial", side: side) {
            ArtworkView(url: imageURL, size: side)
        } badge: {
            if artist.isBest {
                Image(icon: "star.fill")
                    .font(.caption2)
                    .foregroundStyle(.yellow)
            }
        }
        .frame(width: side, alignment: .leading)
    }
}
