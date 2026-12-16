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
    @State private var zoomGrid = AlbumZoomGrid()
    @State private var pushed: Artist?
    @State private var addingTracker = false
    @State private var trackerLink = ""
    @State private var trackerName = ""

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
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search artists")
            .fadingTitleBar("Trackers") { _ in
                TopBarButton(systemName: "plus", label: "Add Tracker") { addingTracker = true }
                SettingsTopBarButton { showSettings = true }
            }
            .alert("Add Tracker", isPresented: $addingTracker) {
                TextField("Google Sheets link", text: $trackerLink)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                TextField("Name (optional)", text: $trackerName)
                Button("Cancel", role: .cancel) { trackerLink = ""; trackerName = "" }
                Button("Add") { addTracker() }
            } message: {
                Text("Any tracker spreadsheet the Trackers module can read. Sheets whose owner turned off downloads can't be read.")
            }
            .hidesToolbarBackground()
            .pageDestination(isPresented: $showSettings) {
                BackendSettingsView()
            }
            .pageDestination(item: $pushed) { artist in
                ArtistCatalogView(artist: artist)
            }
            .albumZoomProbe(zoomGrid)
            .task { await load() }
            .onChange(of: modules.installed.map(\.moduleID)) {
                artists = []
                loads.next()
                Task { await load() }
            }
        }
        .tint(nil)
    }

    /// The grid is just artists: no rail, no hero. One list serves both
    /// states, keyed on `isSearching`.
    private var gallery: some View {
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
                            ArtistCard(artist: artist, imageURL: TrackerAPI.shared.artistImageURL(for: artist), zoomGrid: zoomGrid)
                                .contentShape(Rectangle())
                                .onTapGesture { open(artist) }
                                .accessibilityAddTraits(.isButton)
                                .contextMenu { ArtistMenu(name: artist.baseName, from: .tracker(artist))
                                    if MyTrackers.isMine(artist) {
                                        Button("Remove Tracker", icon: "trash", role: .destructive) { removeTracker(artist) }
                                    }
                                }
                            .plainMenuTint()
                        }
                    }
                }
            }
            .padding(.bottom, Design.Trackers.scrollBottom)
        }
    }

    private func open(_ artist: Artist) {
        guard zoomGrid.canCover else { pushed = artist; return }
        zoomGrid.open(id: ArtistCard.zoomID(artist), title: artist.name, page: ArtistCatalogView(artist: artist))
    }

    private func addTracker() {
        let link = trackerLink
        let name = trackerName
        trackerLink = ""
        trackerName = ""
        guard !link.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        Task {
            do {
                let artist = try await MyTrackers.add(link: link, name: name)
                artists = [artist] + artists.filter { $0.id != artist.id }
                failure = nil
                open(artist)
            } catch TrackerError.unavailable {
                Toast.show("Add the Trackers module in Settings › Modules first.")
            } catch {
                Toast.show(Notice.error(error) ?? "Couldn't read that tracker.")
            }
        }
    }

    private func removeTracker(_ artist: Artist) {
        MyTrackers.remove(artist)
        artists.removeAll { $0.id == artist.id }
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
            let mine = MyTrackers.all
            let fetched: [Artist]
            do {
                fetched = try await TrackerAPI.shared.fetchArtists()
            } catch TrackerError.unavailable where !mine.isEmpty {
                fetched = []
            }
            guard loads.holds(ticket) else { return }
            artists = mine + fetched.filter { artist in !mine.contains { $0.id == artist.id } }
            LaunchProbe.mark("home artists (\(artists.count))")
        } catch {
            guard loads.holds(ticket) else { return }
            if error.isCancellation, Task.isCancelled { return }
            if case .unavailable? = error as? TrackerError {
                failure = "Add a Trackers module in Settings → Modules to see artists here."
            } else {
                failure = ErrorNotice.text(error) { "Couldn't load trackers: \($0)" } ?? "Couldn't load trackers."
            }
        }
        loading = false
    }
}

// MARK: - Cards

private struct ArtistCard: View {
    let artist: Artist
    let imageURL: URL?
    let zoomGrid: AlbumZoomGrid

    static func zoomID(_ artist: Artist) -> String { "tracker-artist-" + artist.id }

    var body: some View {
        let side = TileGrid.side()
        GridTile(title: artist.name, subtitle: artist.isLinkWorking ? "Links work" : "Links partial", side: side) {
            ArtworkView(url: imageURL, size: side)
                .albumZoomAnchor(id: Self.zoomID(artist), in: zoomGrid, side: side)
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
