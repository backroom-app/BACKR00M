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
            failure = "Couldn't reach ArtistGrid: \(error.localizedDescription)"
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

// MARK: - Artist catalog (tracker)

/// One artist's tracker: the eras of unreleased/comps/yedits as sections of
/// playable rows. The tracker payload is ~6 MB, so it arrives through the
/// kit's ETag cache — reopening costs nothing within the freshness window.
/// Every shown track's link is resolved up front (bounded TaskGroup, cached
/// by stableID) while a "Checking links i/n…" progress state runs, so the
/// list only ever shows rows that PLAY; tapping a row starts it instantly.
struct ArtistCatalogView: View {
    let artist: Artist
    /// "Go to Album" from a playing ArtistGrid stream passes the row's era
    /// here so the tracker jumps straight to it once content loads. Nil =
    /// normal top-of-tracker entry.
    var jumpToEra: String? = nil

    @State private var response: V3Response?
    @State private var loading = true
    @State private var failure: String?
    /// The whole-tracker resolve pass (REQ: no unplayable rows on screen).
    /// It flattens the tracker to ONE list of row keys up front (eras, or the
    /// flat representation grouped under their era name), resolves every row
    /// through the bounded TaskGroup, and only when the pass finishes does
    /// the list appear — EXCLUDING the rows whose resolve failed.
    @State private var checkedCount = 0
    @State private var checkingTotal = 0
    /// stableID → resolved direct audio URL. Lives as long as the screen, so
    /// re-taps and era switches reuse resolutions instead of re-requesting.
    @State private var resolvedURLs: [String: URL] = [:]
    /// stableIDs whose resolve came back dead — those rows are EXCLUDED from
    /// the list entirely (the REQ's point).
    @State private var failedTrackIDs: Set<String> = []
    /// Eras whose per-era resolve pass finished (`eraName` set). The list
    /// shows ALL era sections instantly on tracker load — every row's true
    /// state just isn't known yet. Sections resolve lazily: the visible
    /// ones first (top-down), so a big tracker paints in ~2s and fills in.
    @State private var resolvedEraNames: Set<String> = []
    /// stableIDs currently being resolved (started, no answer yet) — rows
    /// in this state render the spinner row instead of the gray ghost.
    @State private var resolvingIDs: Set<String> = []
    /// True only once a resolve pass finished WITHOUT cancellation. Until
    /// then the list stays hidden: cancelled (or unstarted) rows have no
    /// URL to play, and the REQ is that nothing on screen can be unplayable.
    @State private var checkingComplete = false
    @State private var playbackFailure: String?
    @ObservedObject private var downloader = OfflineDownloadManager.shared
    /// This artist's own search. The trackers run to thousands of rows (Kanye
    /// mints 9,587), so finding one song is scrolling — unless the field is
    /// pinned above the list, which is what this is: it filters the rows this
    /// screen already resolved, artist-specific by construction.
    @State private var filter = ""
    /// One-shot jump guard: the era scroll fires once when the catalog
    /// first appears (the resolve pass owns the screen before that).
    @State private var didJumpToEra = false
    /// Offline-downloader select mode: a trailing Select button toggles it,
    /// rows trade their (removed) per-song download buttons for checkmarks,
    /// and Download exports the checked set. Era "Download Era" buttons stay.
    @State private var selectMode = false
    @State private var selectedIDs: Set<String> = []
    /// Era download confirmation: the era's rows with everything preselected.
    @State private var eraConfirm: EraDownloadConfirm?

    /// One display row of the catalog — an era's track plus the identity
    /// pieces its UI needs. `id` is the ROW identity (era name + position +
    /// stableID): Kanye's tracker mints 629 duplicate `stableID`s across 43
    /// of 48 eras (two versions of one song share a primary LINK → same
    /// hash), so the stableID alone cannot key a ForEach. Suffixing the era
    /// and the position within the filtered rows keeps every id unique and
    /// SURVIVES REORDERS (an inserted row re-keys the rows after it —
    /// acceptable at load time; the era name anchors it between reloads).
    struct CatalogRow: Identifiable {
        let eraName: String
        let coverURL: URL?
        let track: V3Track
        let indexInEra: Int
        var id: String { "\(eraName)#\(indexInEra)#\(track.stableID)" }
    }

    /// Era download confirmation payload: the era plus its playable rows.
    /// The confirm sheet preselects every row; Confirm exports the checked set.
    struct EraDownloadConfirm: Identifiable {
        let eraName: String
        let rows: [CatalogRow]
        var id: String { eraName }
    }

    var body: some View {
        Group {
            if loading {
                VStack(spacing: 10) {
                    Text("Loading \(artist.name)…")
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
            } else if let response {
                ScrollViewReader { proxy in
                    catalog(response)
                        .onAppear { scrollToEra(proxy) }
                        .overlay(alignment: .top) {
                            // Slim progress HUD while eras resolve in the
                            // background — the list is live underneath.
                            if checkingTotal > 0, !checkingComplete {
                                HStack(spacing: 8) {
                                    Text("Checking links \(checkedCount)/\(checkingTotal)…")
                                        .font(.system(size: 12))
                                        .foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Capsule().fill(.white.opacity(0.08)))
                                .padding(.top, 8)
                            }
                        }
                }
            }
        }
        .background(Color.black)
        .navigationTitle(artist.name)
        .navigationBarTitleDisplayMode(.large)
        .usesToolbarBackgroundSetting()
        .searchable(text: $filter,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search \(artist.name)")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                // Era staging + manual link re-check. Entries stage only
                // playable (resolved) rows to the Library for instant
                // listening; the Library download button pins them
                // permanently afterwards. Refresh forgets this artist's
                // cached links and runs the pass over every row again.
                Menu {
                    Button {
                        Task { await refreshLinks() }
                    } label: {
                        Label("Refresh", systemImage: "arrow.clockwise")
                    }
                    .disabled(response == nil || (checkingTotal > 0 && !checkingComplete))
                    Divider()
                    ForEach(playableGroups()) { group in
                        Button("Download era: \(group.name) (\(group.rows.count))") {
                            stageRowsToLibrary(group.rows)
                        }
                    }
                    if playableGroups().count > 1 {
                        Button("Download all eras (\(playableGroups().reduce(0) { $0 + $1.rows.count }))") {
                            stageRowsToLibrary(playableGroups().flatMap(\.rows))
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .circularEllipsisChrome()
                }
                .disabled(response == nil)
                .plainMenuTint()
            }
            .sharedBackgroundVisibility(.hidden)
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 16) {
                    if selectMode, !selectedIDs.isEmpty {
                        Button("Download (\(selectedIDs.count))") {
                            downloadSelected()
                        }
                    }
                    Button(selectMode ? "Done" : "Select") {
                        withAnimation {
                            selectMode.toggle()
                            if !selectMode { selectedIDs.removeAll() }
                        }
                    }
                }
            }
        }
        .sheet(item: $eraConfirm) { confirm in
            EraDownloadConfirmView(eraName: confirm.eraName,
                                   rows: confirm.rows,
                                   resolvedURLs: resolvedURLs,
                                   artistName: artist.name,
                                   coverURL: confirm.rows.first?.coverURL) { selected in
                eraConfirm = nil
                stageRowsToLibrary(selected)
            }
        }
        .task { await load() }
        // Leaving the screen (or the tab): the `.task` above is cancelled by
        // SwiftUI, which propagates into the resolve pass's TaskGroup —
        // playback never starts from a screen the user walked away from, and
        // the in-flight work stops. Resolved URLs stay cached; re-entering
        // restarts the pass over the still-missing rows. Clear the progress
        // chrome so a stale i/n never owns the screen while away.
        .onDisappear {
            checkingTotal = 0
            checkedCount = 0
        }
    }

    private func load() async {
        if let response {
            // Re-entered after leaving mid-check (onDisappear cancelled the
            // pass): finish it over the still-missing rows. A completed pass
            // makes this a no-op.
            if !checkingComplete { hydrateLinkCache(); await resolveAll(response) }
            return
        }
        loading = true
        failure = nil
        do {
            let fetched = try await ArtistGridAPI.shared.fetchTracker(for: artist)
            response = fetched
            loading = false
            hydrateLinkCache()
            await resolveAll(fetched)
        } catch {
            if error is CancellationError { loading = false; return }
            if (error as? URLError)?.code == .cancelled { loading = false; return }
            failure = "Couldn't load the tracker: \(error.localizedDescription)"
            loading = false
        }
    }

    /// Rows the tracker will SHOW, as CatalogRow keys: era sections, or the
    /// flat representation grouped under its era names (same order the
    /// catalog renders). This is also where the quality filter (REQ) runs —
    /// BEFORE the resolve pass, so excluded rows never cost a resolution.
    private func catalogRows(_ response: V3Response) -> [CatalogRow] {
        var rows: [CatalogRow] = []
        if let eras = response.eras, !eras.isEmpty {
            for era in eras {
                var position = 0
                for track in era.tracks where !Self.isLowQuality(track.quality) && Self.isRecording(track) {
                    rows.append(CatalogRow(eraName: era.name,
                                           coverURL: Self.eraArtworkURL(era),
                                           track: track,
                                           indexInEra: position))
                    position += 1
                }
            }
        } else if let flat = response.tracks, !flat.isEmpty {
            let byEra = Dictionary(grouping: flat, by: \.era)
            for eraName in byEra.keys.sorted() {
                var position = 0
                for row in byEra[eraName] ?? [] where !Self.isLowQuality(row.track.quality) && Self.isRecording(row.track) {
                    rows.append(CatalogRow(eraName: eraName,
                                           coverURL: nil,
                                           track: row.track,
                                           indexInEra: position))
                    position += 1
                }
            }
        }
        return rows
    }

    /// The load-time resolve pass now works PER ERA instead of over the
    /// whole tracker: era sections render instantly on tracker load (their
    /// rows as gray ghosts + spinner), and each era's links resolve in the
    /// background, top-down (visible eras first), 8 concurrent overall.
    /// A row that comes back dead is EXCLUDED from the list — the REQ's
    /// point. `onDisappear` still cancels the pass; re-entering resumes
    /// over the still-unresolved eras. Kanye's 6,400-row upfront wait is
    /// gone: the first era is playable ~seconds after the tracker lands.
    private func resolveAll(_ response: V3Response) async {
        let rows = catalogRows(response)
        let names = uniqueEraNames(rows)
        checkedCount = 0
        checkingTotal = rows.count
        let stream = AsyncStream<(String, String, URL?)> { continuation in
            Task {
                await withTaskGroup(of: (String, String, URL?).self) { group in
                    var inFlight = 0
                    var queues: [String: [CatalogRow]] = [:]
                    for name in names {
                        queues[name] = rows.filter {
                            $0.eraName == name
                                && resolvedURLs[$0.track.stableID] == nil
                                && !failedTrackIDs.contains($0.track.stableID)
                        }
                    }
                    var cursor = 0
                    func pump() {
                        while inFlight < Self.resolveConcurrency, cursor < names.count {
                            let name = names[cursor]
                            guard !(queues[name]?.isEmpty ?? true) else { cursor += 1; continue }
                            let row = queues[name]!.removeFirst()
                            inFlight += 1
                            group.addTask {
                                let url = await TrackLinkResolver.resolve(track: row.track)
                                return (name, row.track.stableID, url)
                            }
                        }
                    }
                    pump()
                    for await (name, stableID, url) in group {
                        if Task.isCancelled { group.cancelAll(); break }
                        inFlight -= 1
                        continuation.yield((name, stableID, url))
                        if Task.isCancelled { group.cancelAll(); break }
                        // Advance past drained eras so later ones start.
                        while cursor < names.count, queues[names[cursor]]?.isEmpty ?? true { cursor += 1 }
                        pump()
                        if cursor >= names.count, inFlight == 0 { break }
                    }
                    continuation.finish()
                }
            }
        }
        var completedEraCounts: [String: Int] = [:]
        var eraSizes: [String: Int] = [:]
        for name in names {
            eraSizes[name] = rows.filter {
                $0.eraName == name
                    && resolvedURLs[$0.track.stableID] == nil
                    && !failedTrackIDs.contains($0.track.stableID)
            }.count
        }
        var completed = 0
        for await (name, stableID, url) in stream {
            if Task.isCancelled { break }
            if let url {
                resolvedURLs[stableID] = url
            } else {
                failedTrackIDs.insert(stableID)
            }
            resolvingIDs.remove(stableID)
            completed += 1
            checkedCount = completed
            completedEraCounts[name, default: 0] += 1
            if completedEraCounts[name] == eraSizes[name] {
                resolvedEraNames.insert(name)
            }
        }
        guard !Task.isCancelled else { return }
        for name in names { resolvedEraNames.insert(name) }
        // Persist this pass: reopening hydrates from disk and only new
        // rows cost a resolution (see hydrateLinkCache).
        DatabaseStore.saveLinkCacheEntry(
            artistID: artist.id,
            resolved: resolvedURLs.mapValues(\.absoluteString),
            failed: failedTrackIDs
        )
        checkingTotal = 0
        checkedCount = 0
        checkingComplete = true
    }

    /// Manual re-check from the ellipsis menu: forgets everything for this
    /// artist (memory + disk) and runs the full pass again. New links for
    /// previously dead songs come back this way.
    private func refreshLinks() async {
        guard let response else { return }
        resolvedURLs = [:]
        failedTrackIDs = []
        resolvedEraNames = []
        resolvingIDs = []
        checkingComplete = false
        DatabaseStore.saveLinkCacheEntry(artistID: artist.id, resolved: [:], failed: [])
        await resolveAll(response)
    }

    /// Prefills this screen from the persisted link cache so reopening an
    /// artist skips re-checking: the resolve pass only touches rows with
    /// no cached answer. Tracker edits (new songs) still resolve normally.
    private func hydrateLinkCache() {
        let cache = DatabaseStore.linkCacheEntry(for: artist.id)
        for (stableID, urlString) in cache.resolved {
            if let url = URL(string: urlString) {
                resolvedURLs[stableID] = url
            }
        }
        failedTrackIDs = Set(cache.failed)
    }

    @ViewBuilder
    private func catalog(_ response: V3Response) -> some View {
        let needle = filter.trimmingCharacters(in: .whitespaces)
        let rows = catalogRows(response).filter { row in
            // Lazy-resolve REQ: a dead row never renders; a row whose
            // resolve hasn't ANSWERED yet renders as a ghost/spinner (its
            // era section owns the pending state — see eraSection). Only
            // positively-resolved rows play.
            guard !failedTrackIDs.contains(row.track.stableID) else { return false }
            guard !needle.isEmpty else { return true }
            return row.track.name.title.range(of: needle,
                                              options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
        ScrollView(showsIndicators: false) {
            // LAZY SECTIONS (crash fix): the old eager VStack materialized
            // all 9,587 Kanye rows in one body eval (>30s layout → watchdog
            // kill). Per-era content inside a LazyVStack builds rows on
            // demand; the "row" identity is CatalogRow.id (era + position +
            // stableID), unique everywhere.
            LazyVStack(alignment: .leading, spacing: 0) {
                let eraNames = uniqueEraNames(rows)
                ForEach(eraNames, id: \.self) { eraName in
                    eraSection(name: eraName, rows: rows.filter { $0.eraName == eraName })
                        .id(Self.eraAnchor(eraName))
                }
                if rows.isEmpty {
                    Text("No playable tracks survived the link check.")
                        .font(.system(size: 15))
                        .foregroundStyle(.secondary)
                        .padding(20)
                }
            }
            .padding(.bottom, 60)
        }
    }

    /// Scroll anchor for an era section. Prefixed so it can never collide
    /// with a row id.
    static func eraAnchor(_ name: String) -> String { "era::\(name)" }

    /// One-shot jump to the requested era ("Go to Album" entry). Runs on
    /// the next runloop so the lazy sections have laid out first.
    private func scrollToEra(_ proxy: ScrollViewProxy) {
        guard !didJumpToEra,
              let target = jumpToEra?.trimmingCharacters(in: .whitespacesAndNewlines),
              !target.isEmpty else { return }
        didJumpToEra = true
        DispatchQueue.main.async {
            withAnimation { proxy.scrollTo(Self.eraAnchor(target), anchor: .top) }
        }
    }

    /// One visible version stack: the latest take on top, older takes
    /// below. Identity is the latest row's id (stable — grouping never
    /// re-keys rows, it only changes render order).
    struct VersionGroup: Identifiable {
        let latest: CatalogRow
        let older: [CatalogRow]
        var id: String { latest.id }
    }

    /// Version grouping: rows sharing a sanitized base title (emoji + [v#]
    /// stripped — the same fold the download filter uses) render as one
    /// stack, latest take first in white, older takes indented below in
    /// gray, oldest last. NOTHING is hidden; groups order by first
    /// appearance, members by version number descending (ties keep tracker
    /// order). Flat playback queues, selection sets, and downloads all
    /// still run off the ungrouped rows.
    static func versionGroups(_ rows: [CatalogRow]) -> [VersionGroup] {
        var order: [String] = []
        var buckets: [String: [CatalogRow]] = [:]
        for row in rows {
            let key = OfflineDownloadManager.versionBaseKey(row.track.name.title)
            if buckets[key] == nil { order.append(key) }
            buckets[key, default: []].append(row)
        }
        return order.compactMap { key in
            guard let members = buckets[key], !members.isEmpty else { return nil }
            if members.count == 1 { return VersionGroup(latest: members[0], older: []) }
            let sorted = members.sorted {
                OfflineDownloadManager.versionNumber($0.track.name.title)
                    > OfflineDownloadManager.versionNumber($1.track.name.title)
            }
            return VersionGroup(latest: sorted[0], older: Array(sorted.dropFirst()))
        }
    }

    /// Era names in first-appearance order (the tracker's own order).
    private func uniqueEraNames(_ rows: [CatalogRow]) -> [String] {
        var seen: Set<String> = []
        var names: [String] = []
        for row in rows where seen.insert(row.eraName).inserted {
            names.append(row.eraName)
        }
        return names
    }

    private func eraSection(name: String, rows: [CatalogRow]) -> some View {
        Group {
            if let cover = rows.first?.coverURL {
                // Album-view header art treatment (REQ: square banner, same
                // corner radius as AlbumDetailView's 254pt art, hairline
                // outline, same shadow) — the 320pt banner sits centered.
                ArtworkView(url: cover, size: 320)
                    .frame(width: 320, height: 320)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .artworkOutline(size: 320, cornerRadius: 10)
                    .shadow(color: .black.opacity(0.5), radius: 20, y: 8)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 26)
            }
            sectionHeader(name, rows: rows)
            if let description = eraDescriptions[name], !description.isEmpty {
                Text(description)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
            }
            ForEach(Self.versionGroups(rows)) { group in
                trackRow(group.latest, pending: pendingRow(group.latest))
                ForEach(group.older) { old in
                    olderVersionRow(old, pending: pendingRow(old))
                }
            }
            // The era's tail state: while its resolve pass is still in
            // flight, a spinner row holds the section's place in the
            // scrollat; once done, the dead count (if any) renders once.
            if !resolvedEraNames.contains(name) {
                eraPendingRow(rows: rows)
            } else {
                let dead = rows.filter { failedTrackIDs.contains($0.track.stableID) }.count
                if dead > 0 {
                    Text("\(dead) unavailable \(dead == 1 ? "track" : "tracks") hidden")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 8)
                }
            }
        }
        .onAppear { markResolving(rows: rows) }
    }

    /// A row whose link hasn't resolved yet: spinner (started) or gray
    /// ghost (queued behind earlier eras). Non-tappable — `play` needs a
    /// URL. Identity stays the row's, so the swap to the live row is
    /// in place, no jump.
    private func pendingRow(_ row: CatalogRow) -> Bool {
        resolvedURLs[row.track.stableID] == nil
            && !failedTrackIDs.contains(row.track.stableID)
    }

    /// Mark an era's rows resolving when its section first appears, so
    /// queued rows render ghosts (not spinners) until their resolve task
    /// actually starts. Idempotent — the resolve pass owns the sets.
    private func markResolving(rows: [CatalogRow]) {
        for row in rows where resolvedURLs[row.track.stableID] == nil
            && !failedTrackIDs.contains(row.track.stableID) {
            resolvingIDs.insert(row.track.stableID)
        }
    }

    @ViewBuilder
    private func eraPendingRow(rows: [CatalogRow]) -> some View {
        let done = rows.filter { resolvedURLs[$0.track.stableID] != nil }.count
        HStack(spacing: 10) {
            Text("Checking \(done)/\(rows.count)…")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.vertical, 10)
    }

    /// An older take under its latest: same row geometry, number included
    /// and grayed like the latest row's number (owner: no indent). Only the
    /// title differs (gray instead of white).
    private func olderVersionRow(_ row: CatalogRow, pending: Bool = false) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 13) {
                if pending {
                    pendingRowBody(row, gray: true)
                } else {
                Button {
                    play(row)
                } label: {
                    HStack(spacing: 13) {
                        Text("\(row.indexInEra + 1)")
                            .font(.system(size: 16))
                            .foregroundStyle(Palette.trackNumber)
                            .frame(minWidth: 14, alignment: .center)
                        Text(row.track.name.title)
                            .font(.system(size: 17))
                            .foregroundStyle(Palette.trackNumber)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(Self.displayTokens(row.track).joined(separator: " · "))
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if selectMode {
                    Button {
                        if selectedIDs.contains(row.id) {
                            selectedIDs.remove(row.id)
                        } else {
                            selectedIDs.insert(row.id)
                        }
                    } label: {
                        Image(systemName: selectedIDs.contains(row.id)
                              ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20))
                            .foregroundStyle(selectedIDs.contains(row.id)
                                             ? Palette.pillIcon : .secondary)
                            .frame(width: 28, height: 28)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(selectedIDs.contains(row.id)
                        ? "Deselect \(row.track.name.title)"
                        : "Select \(row.track.name.title) for download")
                }
                }
            }
            .padding(.top, 15.21)
            .padding(.bottom, 15.43667)
            .padding(.leading, 24)
            .padding(.trailing, 20)

            Rectangle()
                .fill(Palette.separator)
                .frame(height: 1)
                .padding(.leading, 51)
                .padding(.trailing, 20)
        }
        .contextMenu {
            Button {
                play(row)
            } label: {
                Label("Play", systemImage: "play.fill")
            }
            Button {
                guard let url = resolvedURLs[row.track.stableID] else { return }
                let item = makeItem(row, url: url)
                Task { await downloader.download(item, resolvedStreamURL: url) }
            } label: {
                Label("Download Offline", systemImage: "arrow.down.circle")
            }
        }
        .plainMenuTint()
    }

    /// Ghost row for an unresolved link: same geometry as the live rows
    /// (number, title, tokens, divider, pads) so the swap-in doesn't move
    /// layout. Queued rows render the title dimmed; rows whose resolve
    /// task started get the spinner. Never tappable — guarded at the
    /// call site by `pending`.
    @ViewBuilder
    private func pendingRowBody(_ row: CatalogRow, gray: Bool) -> some View {
        HStack(spacing: 13) {
            Text("\(row.indexInEra + 1)")
                .font(.system(size: 16))
                .foregroundStyle(Palette.trackNumber)
                .frame(minWidth: 14, alignment: .center)
            if resolvingIDs.contains(row.track.stableID) {
                Color.clear.frame(width: 20, height: 20)
            }
            Text(row.track.name.title)
                .font(.system(size: 17))
                .foregroundStyle(gray ? Palette.trackNumber : .white.opacity(0.45))
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(Self.displayTokens(row.track).joined(separator: " · "))
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .contentShape(Rectangle())
    }

    /// Era descriptions by name, so the section can render its text without
    /// threading the whole V3Era through CatalogRow.
    private var eraDescriptions: [String: String] {
        var out: [String: String] = [:]
        for era in response?.eras ?? [] { out[era.name] = era.description ?? "" }
        return out
    }

    /// Era name, ALWAYS white (REQ — the old era-color tint is gone), with a
    /// trailing 1-Tap "Download Era" button that stages every playable track
    /// in the era to the Library for instant listening (files follow from
    /// the Library download button).
    private func sectionHeader(_ text: String, rows: [CatalogRow]) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Text(text)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color.white)
            Spacer()
            Button {
                downloadEra(name: text, rows: rows)
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Download Era")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(Palette.pillIcon)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Capsule().fill(.white.opacity(0.10)))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 26)
    }

    /// "Download Era" opens the confirm popover — the era's rows with every
    /// song preselected — instead of staging blind. Confirm stages the
    /// checked set through the latest-version filter.
    private func downloadEra(name: String, rows: [CatalogRow]) {
        let playable = rows.filter { resolvedURLs[$0.track.stableID] != nil }
        eraConfirm = EraDownloadConfirm(eraName: name, rows: playable)
    }

    /// Playable rows grouped per era, for the toolbar ellipsis menu.
    /// Same playable definition as the on-screen list (resolved + not dead).
    private struct PlayableEraGroup: Identifiable {
        let name: String
        let rows: [CatalogRow]
        var id: String { name }
    }

    /// Reference-type memo for the toolbar menu's era groups. The menu's
    /// content is rebuilt on EVERY body evaluation (each link check-in,
    /// each search keystroke), and regrouping thousands of rows each time
    /// is what made the artist page crawl after the menu was added. The
    /// key changes only when the inputs do, so repeats are O(1).
    private final class PlayableCache { var key = ""; var groups: [PlayableEraGroup] = [] }
    @State private var playableCache = PlayableCache()

    private func playableGroups() -> [PlayableEraGroup] {
        guard let response else { return [] }
        let rows = catalogRows(response)
        let key = "\(rows.count)#\(checkedCount)#\(resolvedURLs.count)#\(failedTrackIDs.count)"
        if playableCache.key == key { return playableCache.groups }
        let playable = rows.filter { row in
            resolvedURLs[row.track.stableID] != nil
                && !failedTrackIDs.contains(row.track.stableID)
        }
        let groups = uniqueEraNames(playable).map { name in
            PlayableEraGroup(name: name, rows: playable.filter { $0.eraName == name })
        }
        playableCache.key = key
        playableCache.groups = groups
        return groups
    }

    /// Select-mode staging: the checked rows across all eras land in the
    /// Library instantly; the Library download button pins them after.
    private func downloadSelected() {
        guard let response else { return }
        let rows = catalogRows(response).filter { selectedIDs.contains($0.id) }
        selectMode = false
        selectedIDs.removeAll()
        stageRowsToLibrary(rows)
    }

    /// Stage rows in the Library (no files yet): builds the same MediaItems
    /// playback uses — full tracker metadata, embedded stream URLs — and
    /// persists them, so the set is instantly playable in the Library.
    /// The Library download button pins it permanently file-by-file
    /// afterwards. Runs through the existing latest-version filter.
    private func stageRowsToLibrary(_ rows: [CatalogRow]) {
        let items: [MediaItem] = rows.compactMap { r in
            guard let url = resolvedURLs[r.track.stableID] else { return nil }
            return makeItem(r, url: url)
        }
        let filtered = OfflineDownloadManager.filterLatestVersions(items)
        DatabaseStore.addToLibrary(filtered)
    }

    /// "#rrggbb" from the tracker's era fields → Color. (Kept for the era
    /// banner's future accents; headers no longer tint with it.)
    static func hex(_ string: String) -> Color? {
        let value = string.trimmingCharacters(in: .whitespaces).dropFirst(0)
        guard value.hasPrefix("#"), value.count == 7,
              let scalar = UInt(value.dropFirst(), radix: 16) else { return nil }
        return Color(hex: scalar)
    }

    /// Album-view SongRow metrics, read straight from AlbumDetailView.swift:
    /// 16pt number centered in a minWidth-14 box (#808080), 13pt stack gap
    /// (title column starts at 51pt), 17pt white single-line title, 1pt
    /// divider inset to the title column, 15.21/15.43667 vertical pads so
    /// the 52pt pitch matches the traced album rows exactly.
    private func trackRow(_ row: CatalogRow, pending: Bool = false) -> some View {
        return VStack(spacing: 0) {
            HStack(spacing: 13) {
                if pending {
                    pendingRowBody(row, gray: false)
                } else {
                Button {
                    play(row)
                } label: {
                    HStack(spacing: 13) {
                        Text("\(row.indexInEra + 1)")
                            .font(.system(size: 16))
                            .foregroundStyle(Palette.trackNumber) // #808080
                            .frame(minWidth: 14, alignment: .center)
                        Text(row.track.name.title)
                            .font(.system(size: 17))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(Self.displayTokens(row.track).joined(separator: " · "))
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                // Select mode replaces the old per-song download buttons:
                // a checkmark toggles the row into the export set, and the
                // toolbar's Download exports it. Outside select mode the row
                // is play-only (single downloads live in the context menu).
                if selectMode {
                    Button {
                        if selectedIDs.contains(row.id) {
                            selectedIDs.remove(row.id)
                        } else {
                            selectedIDs.insert(row.id)
                        }
                    } label: {
                        Image(systemName: selectedIDs.contains(row.id)
                              ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 20))
                            .foregroundStyle(selectedIDs.contains(row.id)
                                             ? Palette.pillIcon : .secondary)
                            .frame(width: 28, height: 28)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(selectedIDs.contains(row.id)
                        ? "Deselect \(row.track.name.title)"
                        : "Select \(row.track.name.title) for download")
                }
                }
            }
            .padding(.top, 15.21)
            .padding(.bottom, 15.43667)
            .padding(.leading, 24)
            .padding(.trailing, 20)

            Rectangle()
                .fill(Palette.separator)
                .frame(height: 1)
                .padding(.leading, 51)
                .padding(.trailing, 20)
        }
        .contextMenu {
            Button {
                play(row)
            } label: {
                Label("Play", systemImage: "play.fill")
            }
            Button {
                guard let url = resolvedURLs[row.track.stableID] else { return }
                let item = makeItem(row, url: url)
                Task { await downloader.download(item, resolvedStreamURL: url) }
            } label: {
                Label("Download Offline", systemImage: "arrow.down.circle")
            }
        }
        .plainMenuTint()
    }

    /// "m:ss" / "h:mm:ss" → seconds; nil when the tracker lists no length.
    static func seconds(_ length: String?) -> TimeInterval? {
        guard let length else { return nil }
        let parts = length.split(separator: ":").compactMap { Double($0) }
        guard !parts.isEmpty else { return nil }
        return parts.reduce(0) { $0 * 60 + $1 }
    }

    /// RECORDING FILTER — the tracker marks its own dead ends in the length
    /// column: "Inaudible", "Not Available", "Lost", "N/A". No link can make
    /// those playable and they are not recordings, so they are dropped where
    /// rows are built (they are never link-resolved either — a link check for
    /// them is a request spent on nothing). Anything under 20 seconds is a
    /// snippet: these are archives of leaked fragments, and a four-second loop
    /// in a list of thousands is noise.
    ///
    /// The `quality` column carries dead markings too ("Not Available",
    /// "N/A") — those rows used to PASS (markings never looked at quality)
    /// and render "Not Available" in the row subtitle, so quality is folded
    /// in as well.
    static func isRecording(_ track: V3Track) -> Bool {
        let markings = [track.trackLength, track.type, track.notes, track.quality]
            .compactMap { $0?.lowercased() }
            .joined(separator: " ")
        let dead = ["inaudible", "not available", "unavailable", "lost", "n/a", "not found"]
        if dead.contains(where: { markings.contains($0) }) { return false }
        guard let seconds = seconds(track.trackLength) else { return true }
        return seconds >= minimumRecordingSeconds
    }

    /// Row subtitle tokens with dead markings stripped, so a row that passes
    /// the recording filter can never literally render "Not Available".
    static func displayTokens(_ track: V3Track) -> [String] {
        [track.quality, track.trackLength].compactMap { $0 }.filter { token in
            let folded = token.lowercased()
            return !["inaudible", "not available", "unavailable", "lost", "n/a", "not found"]
                .contains(where: { folded.contains($0) })
        }
    }

    /// Shortest run time a row may have and still count as a recording.
    private static let minimumRecordingSeconds: TimeInterval = 20

    /// Link resolutions in flight at once. The hosts sit on community
    /// mirrors (pillows, the artistgrid proxy, imgur.gg) that rate-limit, so
    /// the group is capped well below a typical era's size.
    /// Link-check workers: 8 concurrent tracks. The pass is network-bound
    /// (most tracks resolve with no request at all), so this is cheap —
    /// and the old value of 4 is what made big trackers crawl.
    private static let resolveConcurrency = 8

    /// QUALITY FILTER — drop rows whose free-form `quality` clearly indicates
    /// a low-bitrate file, keeping unknown/blank (the tracker's shorthand is
    /// inconsistent, so only unmistakable markers exclude a row):
    /// - "low" anywhere in the tag ("low", "low quality", "transcode (low)")
    /// - a bare bitrate number below the 192 kbps floor — "64", "96",
    ///   "128", optionally suffixed "kbps"/"kps"/"kb". The number must
    ///   STAND ALONE (not part of a longer digit run like "Z1116" or a
    ///   date, and not one of a dual listing like "128/320", where the
    ///   better decode wins). Unknown/blank keeps the row.
    static func isLowQuality(_ quality: String?) -> Bool {
        guard let quality else { return false }
        let folded = quality
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
            .lowercased()
        if folded.contains("low") { return true }
        // Standalone under-floor bitrate: 64|96|128 not preceded by a digit,
        // and followed by nothing, whitespace+punct, or a kbps-style suffix —
        // but NOT another digit or a "/" (that's a dual listing).
        let floorPattern = "(?<!\\d)(64|96|128)(\\s*(kbps|kps|kb)|[^\\d/]|$)"
        return folded.range(of: floorPattern,
                            options: [.regularExpression, .caseInsensitive]) != nil
    }

    /// The artwork URL for a tracker row: its era's cover (REQ: song artwork
    /// = era cover). The tracker's `coverArt` can be absolute or relative
    /// ("covers/foo.png" against the tracker host), so resolve relative
    /// strings against the tracker base and nil out anything non-http.
    static func eraArtworkURL(_ era: V3Era) -> URL? {
        guard let cover = era.coverArt, !cover.isEmpty else { return nil }
        if let url = URL(string: cover), url.scheme != nil {
            return url.absoluteString.hasPrefix("http") ? url : nil
        }
        // Same host ArtistGridKit fetches sheets from.
        let base = URL(string: "https://trackerapi.artistgrid.cx")!
        guard let resolved = URL(string: cover, relativeTo: base) else { return nil }
        return resolved.absoluteURL.absoluteString.hasPrefix("http") ? resolved : nil
    }

    /// Era-wide queue on tap = that era's playable rows starting at the
    /// tapped one. The URLs are ALREADY resolved (the load-time pass put
    /// them in `resolvedURLs`) — a tap here does zero network work. Rows
    /// that failed the pass aren't on screen at all.
    private func play(_ row: CatalogRow) {
        playbackFailure = nil
        guard let response else { return }
        let eraRows = catalogRows(response)
            .filter { $0.eraName == row.eraName }
        let queueItems = eraRows.compactMap { r -> MediaItem? in
            guard let url = resolvedURLs[r.track.stableID] else { return nil }
            return makeItem(r, url: url)
        }
        guard let tappedURL = resolvedURLs[row.track.stableID] else {
            // Unreachable while the pass owns the list, but safe: say so.
            playbackFailure = "No working link for “\(row.track.name.title)”."
            return
        }
        Task {
            try? await MusicBackend.shared.player.play(makeItem(row, url: tappedURL),
                                                       queue: queueItems)
        }
    }

    /// The artist for a tracker row: the "Artist" half of an "Artist -
    /// Title" row (the trackers file other acts' songs under each era —
    /// e.g. Carti's 16*29 lists "Lil Uzi Vert - No Mercy* [V1]"), else
    /// the tracker owner. `credits` is NOT the artist — its first entry is
    /// usually the producer ("(prod. Pi'erre Bourne)") or a feature tag.
    static func trackArtistName(_ track: V3Track, trackerArtist: String) -> String {
        let raw = track.name.title.trimmingCharacters(in: .whitespacesAndNewlines)
        var base: String?
        if let r = raw.range(of: " - ") {
            let prefix = raw[..<r.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
            let rest = raw[r.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
            if !prefix.isEmpty, !rest.isEmpty { base = String(prefix) }
        }
        let artist = base ?? trackerArtist
        // Featured artists stay in the artist tag: a row like
        // "Carti - Brand New (feat. NBA YoungBoy)" credits
        // "Playboi Carti feat. NBA YoungBoy", not just the prefix — the
        // feature would otherwise vanish from artist lines (Now Playing,
        // lock screen, scrobbles) while living only in the title.
        // `(prod. …)` is NOT a feature and never matches.
        // V3Track carries no artist field — stray credit tags live in
        // `notes` (usually "(prod. …)", sometimes "(feat. …)").
        if let feat = Self.featuredArtists(in: raw, credits: track.notes.map { [$0] } ?? []),
           !artist.localizedCaseInsensitiveContains(feat) {
            return "\(artist) feat. \(feat)"
        }
        return artist
    }

    /// Parenthesized feature tag: "(feat. X)", "(ft. X)",
    /// "(featuring X)", "(with X)". Title first, then feat-tagged credit
    /// entries, then a bare "feat. X" credit without parens.
    static func featuredArtists(in title: String, credits: [String] = []) -> String? {
        if let feat = parenFeature(title) { return feat }
        for credit in credits {
            let t = credit.trimmingCharacters(in: .whitespacesAndNewlines)
            if let feat = parenFeature(t) { return feat }
            if let rx = try? NSRegularExpression(
                pattern: #"^(?:feat\.?|ft\.?|featuring|with)\s+(.+)$"#,
                options: .caseInsensitive),
               let m = rx.firstMatch(in: t, options: [],
                                     range: NSRange(t.startIndex..., in: t)),
               m.numberOfRanges > 1,
               let r = Range(m.range(at: 1), in: t) {
                let feat = t[r].trimmingCharacters(in: .whitespacesAndNewlines)
                if !feat.isEmpty { return String(feat) }
            }
        }
        return nil
    }

    private static func parenFeature(_ s: String) -> String? {
        guard let rx = try? NSRegularExpression(
            pattern: #"\((?:feat\.?|ft\.?|featuring|with)\s+([^)]+)\)"#,
            options: .caseInsensitive),
              let m = rx.firstMatch(in: s, options: [],
                                    range: NSRange(s.startIndex..., in: s)),
              m.numberOfRanges > 1,
              let r = Range(m.range(at: 1), in: s) else { return nil }
        let feat = s[r].trimmingCharacters(in: .whitespacesAndNewlines)
        return feat.isEmpty ? nil : String(feat)
    }

    /// Download/playback title: the "Artist - " prefix (see
    /// trackArtistName — it lives in the artist tag now) plus [v#] markers
    /// and emoji, via the shared sanitizer. Row UI keeps the raw title;
    /// only items (player, files) use this.
    static func cleanTrackTitle(_ title: String) -> String {
        var t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if let r = t.range(of: " - ") {
            let prefix = t[..<r.lowerBound].trimmingCharacters(in: .whitespacesAndNewlines)
            let rest = t[r.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
            if !prefix.isEmpty, !rest.isEmpty { t = String(rest) }
        }
        return OfflineDownloadManager.sanitizedDownloadTitle(t)
    }

    /// Tracker dates look like "Jan 3, 2018", "Dec 6, 2017(Carti)Jan 3,
    /// 2018(Uzi)", "Jan 3-4, 2018", "2018", "??? ??, 2018" — the
    /// first parseable full date wins, else a bare year means Jan 1 of
    /// that year, else nil.
    static func trackerDate(_ s: String?) -> Date? {
        guard let s, !s.isEmpty else { return nil }
        let cal = Calendar(identifier: .gregorian)
        if let rx = try? NSRegularExpression(pattern: "(?i)\\b(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\\s+(\\d{1,2}),?\\s+(\\d{4})"),
           let m = rx.firstMatch(in: s, options: [], range: NSRange(s.startIndex..., in: s)),
           m.numberOfRanges == 4,
           let mr = Range(m.range(at: 1), in: s),
           let dr = Range(m.range(at: 2), in: s),
           let yr = Range(m.range(at: 3), in: s) {
            let months = ["jan": 1, "feb": 2, "mar": 3, "apr": 4, "may": 5, "jun": 6,
                           "jul": 7, "aug": 8, "sep": 9, "oct": 10, "nov": 11, "dec": 12]
            if let month = months[String(String(s[mr]).lowercased().prefix(3))],
               let day = Int(s[dr]), let year = Int(s[yr]),
               let date = cal.date(from: DateComponents(year: year, month: month, day: day)) {
                return date
            }
        }
        if let rx = try? NSRegularExpression(pattern: "\\b(19|20)\\d{2}\\b"),
           let m = rx.firstMatch(in: s, options: [], range: NSRange(s.startIndex..., in: s)),
           let r = Range(m.range(at: 0), in: s),
           let year = Int(s[r]) {
            return cal.date(from: DateComponents(year: year, month: 1, day: 1))
        }
        return nil
    }

    /// Release year for a tracker row: leak_date first (when it surfaced
    /// — the date fans actually mean by a leak's "year"), file_date as
    /// fallback. file_date is closer to a tracker-upload date, not the
    /// recording date. Raw leak files carry no year tags, so without this
    /// the scanner falls back to the file's creation date (download day).
    static func trackYear(_ track: V3Track) -> Int? {
        let d = trackerDate(track.leakDate) ?? trackerDate(track.fileDate)
        guard let d else { return nil }
        return Calendar(identifier: .gregorian).component(.year, from: d)
    }

    /// The tracker row as a player item. Artwork = the row's era cover
    /// (REQ 8), threaded through CatalogRow at row construction.
    private func makeItem(_ row: CatalogRow, url: URL) -> MediaItem {
        MediaItem(
            id: "artistgrid.\(artist.sheetId).\(row.track.stableID)",
            title: Self.cleanTrackTitle(row.track.name.title),
            artistName: Self.trackArtistName(row.track, trackerArtist: artist.name),
            albumTitle: row.eraName,
            albumArtistName: artist.name,
            duration: Self.seconds(row.track.trackLength),
            artworkURL: row.coverURL,
            source: .catalogTrack(provider: "artistgrid",
                                  trackID: row.track.stableID,
                                  streamURL: url),
            trackNumber: row.indexInEra + 1,
            year: Self.trackYear(row.track))
    }
}

// MARK: - Era download confirmation

/// "Download Era" confirmation popover: the era's album view (cover,
/// artist, era name) with every song preselected, so the owner confirms
/// the export set before anything downloads. Uncheck stragglers, hit
/// Download — the parent exports the checked rows through the
/// latest-version filter.
private struct EraDownloadConfirmView: View {
    typealias Row = ArtistCatalogView.CatalogRow

    let eraName: String
    let rows: [Row]
    let resolvedURLs: [String: URL]
    let artistName: String
    let coverURL: URL?
    /// The checked rows to export. Empty = dismissed without confirming.
    let onDone: ([Row]) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selection: Set<String> = []

    /// Album-view styling (mirrors AlbumDetailView's header: centered 254
    /// art w/ shadow, 22 bold title, 20 artist, 11 semibold metadata,
    /// divider, then album-metric rows) with a checkmark per row and the
    /// same version stacks as the tracker (latest white, older indented
    /// gray). Preselects everything: confirmation, not picking.
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    if let coverURL {
                        ArtworkView(url: coverURL, size: 254)
                            .artworkOutline(size: 254, cornerRadius: 10)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .shadow(color: .black.opacity(0.5), radius: 20, y: 8)
                            .padding(.top, 15)
                    }
                    Text(eraName)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.top, 22)
                        .padding(.horizontal, 20)
                    Text(artistName)
                        .font(.system(size: 20))
                        .foregroundStyle(Palette.secondaryText)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .padding(.top, 14)
                        .padding(.horizontal, 20)
                    Text("\(rows.count) songs · \(selection.count) selected")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Palette.secondaryText)
                        .padding(.top, 13.7)
                    Rectangle()
                        .fill(Palette.separator)
                        .frame(height: 1)
                        .padding(.horizontal, 20)
                        .padding(.top, 23)
                        .padding(.bottom, 8)
                    ForEach(ArtistCatalogView.versionGroups(rows)) { group in
                        confirmRow(group.latest, indented: false)
                        ForEach(group.older) { old in
                            confirmRow(old, indented: true)
                        }
                    }
                }
                .padding(.bottom, 40)
            }
            .background(Color.black)
            .navigationBarTitleDisplayMode(.inline)
            .usesToolbarBackgroundSetting()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Download (\(selection.count))") {
                        let picked = rows.filter { selection.contains($0.id) }
                        onDone(picked)
                        dismiss()
                    }
                    .disabled(selection.isEmpty)
                }
            }
            .onAppear {
                if selection.isEmpty { selection = Set(rows.map(\.id)) }
            }
        }
        .presentationDetents([.medium, .large])
        .preferredColorScheme(.dark)
    }

    private func confirmRow(_ row: Row, indented: Bool) -> some View {
        VStack(spacing: 0) {
            Button {
                if selection.contains(row.id) {
                    selection.remove(row.id)
                } else {
                    selection.insert(row.id)
                }
            } label: {
                HStack(spacing: 13) {
                    Text("\(row.indexInEra + 1)")
                        .font(.system(size: 16))
                        .foregroundStyle(Palette.trackNumber)
                        .frame(minWidth: 14, alignment: .center)
                    Text(row.track.name.title)
                        .font(.system(size: 17))
                        .foregroundStyle(indented ? Palette.trackNumber : .white)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(ArtistCatalogView.displayTokens(row.track).joined(separator: " · "))
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Image(systemName: selection.contains(row.id)
                          ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 22))
                        .foregroundStyle(selection.contains(row.id)
                                         ? Palette.pillIcon : .secondary)
                }
            }
            .buttonStyle(.plain)
            .padding(.top, 15.21)
            .padding(.bottom, 15.43667)
            .padding(.leading, 24)
            .padding(.trailing, 20)
            Rectangle()
                .fill(Palette.separator)
                .frame(height: 1)
                .padding(.leading, 51)
                .padding(.trailing, 20)
        }
    }
}
