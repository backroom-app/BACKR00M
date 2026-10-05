import ArtistGridKit
import SwiftUI

/// The Home tab: the ArtistGrid explorer.
///
/// ArtistGrid is a community archive of artist trackers — spreadsheets of
/// eras, unreleased songs, comps and yedits per artist — and ArtistGridKit
/// (a sibling project, built against their live endpoints) is its client.
/// Home renders that catalog the Apple Music way: a featured hero, rails of
/// artist cards, local fuzzy search over the whole archive (the site has no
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
    /// "Recently Played" rail — the same PlayHistoryStore the queue
    /// overlay's History list reads. Deduped newest-first below.
    @ObservedObject private var history = PlayHistoryStore.shared

    /// The Library grid's fixed tile columns; artist cards share the album
    /// tile's exact sizing (169 / 12 / 12).
    private let artistGridColumns: [GridItem] = [
        GridItem(.fixed(169), spacing: 12, alignment: .leading),
        GridItem(.fixed(169), spacing: 12, alignment: .leading),
    ]

    private var featured: Artist? {
        let ranked = artists.sorted { $0.name < $1.name }
        return ranked.first { $0.isUpdated && $0.isBest }
            ?? ranked.first { $0.isUpdated }
            ?? ranked.first { $0.isBest }
    }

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
                        ProgressView()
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
    }

    /// Search stays PUT: ONE pinned field in a VStack header above the scroll
    /// — it no longer rides away with the gallery, and it serves BOTH states
    /// (the old layout had two in-flow copies, one per state). The scroll
    /// beneath simply shows the gallery or the filtered list, keyed on
    /// `isSearching`.
    private var gallery: some View {
        VStack(spacing: 0) {
            searchField
                .padding(.top, 8)
                .padding(.bottom, 10)

            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 26) {
                    if isSearching {
                        if matches.isEmpty {
                            Text("No artists matched “\(query)”.")
                                .font(.system(size: 15))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 20)
                        } else {
                            sectionHeader("Results")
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
                    } else {
                        recentlyPlayedRail
                        if let featured {
                            NavigationLink(value: featured) {
                                FeaturedArtistCard(artist: featured, imageURL: ArtistGridAPI.shared.artistImageURL(for: featured))
                            }
                            .buttonStyle(.plain)
                        }
                        sectionHeader("All Artists")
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
        }
        .navigationDestination(for: Artist.self) { artist in
            ArtistCatalogView(artist: artist)
        }
    }

    /// Home's "Recently Played" rail (Apple Music has it right under the
    /// header): what actually played, newest first, one row per distinct
    /// track, capped at 12. Empty history = no rail (never a dead section).
    private var recentlyPlayedRail: some View {
        Group {
            let entries = dedupedHistory
            if !entries.isEmpty {
                sectionHeader("Recently Played")
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 14) {
                        ForEach(entries.prefix(12)) { entry in
                            Button {
                                Task {
                                    try? await MusicBackend.shared.player.play(
                                        entry.item,
                                        queue: entries.prefix(12).map(\.item))
                                }
                            } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    ArtworkView(url: entry.item.artworkURL, size: 96, cornerRadius: 6)
                                    Text(entry.item.title)
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    Text(entry.item.artistName)
                                        .font(.system(size: 11))
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                                .frame(width: 96, alignment: .leading)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 21.33)
                }
            }
        }
    }

    /// Newest play per distinct track (an album replay shouldn't fill the
    /// rail with one song twelve times).
    private var dedupedHistory: [PlayHistoryEntry] {
        var seen = Set<String>()
        var out: [PlayHistoryEntry] = []
        for entry in history.entries where seen.insert(entry.item.id).inserted {
            out.append(entry)
            if out.count == 12 { break }
        }
        return out
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Search the archive", text: $query)
                .foregroundStyle(.white)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 40)
        .background(.regularMaterial, in: Capsule())
        .padding(.horizontal, 20)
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
            artists = try await ArtistGridAPI.shared.fetchArtists()
        } catch {
            failure = "Couldn't reach ArtistGrid: \(error.localizedDescription)"
        }
        loading = false
    }
}

// MARK: - Cards

/// The hero: full-width art with the name over it, one per gallery.
private struct FeaturedArtistCard: View {
    let artist: Artist
    let imageURL: URL?

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            ArtworkView(url: imageURL, size: 350)
                .frame(height: 210)
                .frame(maxWidth: .infinity)
                .clipped()
                .overlay(
                    LinearGradient(colors: [.clear, .black.opacity(0.85)],
                                   startPoint: .center, endPoint: .bottom)
                )
            VStack(alignment: .leading, spacing: 2) {
                Text("FEATURED")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white.opacity(0.6))
                Text(artist.name)
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
            }
            .padding(16)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 20)
        .contentShape(Rectangle())
    }
}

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
                Text(artist.isLinkWorking ? "Links work" : "Links partial")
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
    /// True only once a resolve pass finished WITHOUT cancellation. Until
    /// then the list stays hidden: cancelled (or unstarted) rows have no
    /// URL to play, and the REQ is that nothing on screen can be unplayable.
    @State private var checkingComplete = false
    @State private var playbackFailure: String?

    /// One display row of the catalog — an era's track plus the identity
    /// pieces its UI needs. `id` is the ROW identity (era name + position +
    /// stableID): Kanye's tracker mints 629 duplicate `stableID`s across 43
    /// of 48 eras (two versions of one song share a primary LINK → same
    /// hash), so the stableID alone cannot key a ForEach. Suffixing the era
    /// and the position within the filtered rows keeps every id unique and
    /// SURVIVES REORDERS (an inserted row re-keys the rows after it —
    /// acceptable at load time; the era name anchors it between reloads).
    private struct CatalogRow: Identifiable {
        let eraName: String
        let coverURL: URL?
        let track: V3Track
        let indexInEra: Int
        var id: String { "\(eraName)#\(indexInEra)#\(track.stableID)" }
    }

    var body: some View {
        Group {
            if loading {
                VStack(spacing: 10) {
                    ProgressView()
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
            } else if checkingTotal > 0 {
                // The pre-resolve pass (REQ: nothing unplayable on screen).
                // "Checking links 12/45…" over the WHOLE tracker.
                VStack(spacing: 10) {
                    ProgressView(value: Double(checkedCount), total: Double(checkingTotal))
                        .frame(width: 240)
                    Text("Checking links \(checkedCount)/\(checkingTotal)…")
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let response {
                catalog(response)
                    // No unplayable row on screen: a resolve pass already
                    // cancelled leaves rows whose URL never landed — hide the
                    // list rather than half-serve it.
                    .opacity(checkingComplete ? 1 : 0)
            }
        }
        .background(Color.black)
        .navigationTitle(artist.name)
        .navigationBarTitleDisplayMode(.large)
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
            if !checkingComplete { await resolveAll(response) }
            return
        }
        loading = true
        failure = nil
        do {
            let fetched = try await ArtistGridAPI.shared.fetchTracker(for: artist)
            response = fetched
            loading = false
            await resolveAll(fetched)
        } catch {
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
                for track in era.tracks where !Self.isLowQuality(track.quality) {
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
                for row in byEra[eraName] ?? [] where !Self.isLowQuality(row.track.quality) {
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

    /// The load-time resolve pass over the WHOLE tracker (bounded at 4
    /// concurrent, mirrors rate-limit): fills `resolvedURLs` / dead set and
    /// reports "Checking links i/n…". Rows that come back dead are EXCLUDED
    /// from the list — that's the REQ's point. Never cancelled mid-flight by
    /// anything but `onDisappear`; this is load work, not tap work.
    private func resolveAll(_ response: V3Response) async {
        let rows = catalogRows(response)
        let pending = rows.filter { resolvedURLs[$0.track.stableID] == nil }
        guard !pending.isEmpty else {
            // Nothing left to check (an empty tracker, or a cancelled pass
            // that had in fact finished the work): the list may show.
            checkingComplete = true
            checkingTotal = 0
            checkedCount = 0
            return
        }
        checkedCount = 0
        checkingTotal = pending.count
        var completed = 0
        var upcoming = pending.makeIterator()
        await withTaskGroup(of: (String, URL?).self) { group in
            for _ in 0..<Self.resolveConcurrency {
                guard let row = upcoming.next() else { break }
                group.addTask {
                    let url = await TrackLinkResolver.resolve(track: row.track)
                    return (row.track.stableID, url)
                }
            }
            for await (stableID, url) in group {
                if Task.isCancelled { group.cancelAll(); break }
                if let url {
                    resolvedURLs[stableID] = url
                } else {
                    failedTrackIDs.insert(stableID)
                }
                completed += 1
                checkedCount = completed
                if let next = upcoming.next() {
                    group.addTask {
                        let url = await TrackLinkResolver.resolve(track: next.track)
                        return (next.track.stableID, url)
                    }
                }
            }
        }
        guard !Task.isCancelled else { return }
        checkingTotal = 0
        checkedCount = 0
        checkingComplete = true
    }

    @ViewBuilder
    private func catalog(_ response: V3Response) -> some View {
        let rows = catalogRows(response).filter { row in
            // The REQ's point: only rows with a working link render. The
            // dead set is stable by the time the list shows (the pass is
            // done), so this filter is load-time, not per-tap.
            !failedTrackIDs.contains(row.track.stableID)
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
            sectionHeader(name)
            if let description = eraDescriptions[name], !description.isEmpty {
                Text(description)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Palette.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 20)
                    .padding(.top, 4)
            }
            ForEach(rows) { row in
                trackRow(row)
            }
        }
    }

    /// Era descriptions by name, so the section can render its text without
    /// threading the whole V3Era through CatalogRow.
    private var eraDescriptions: [String: String] {
        var out: [String: String] = [:]
        for era in response?.eras ?? [] { out[era.name] = era.description ?? "" }
        return out
    }

    /// Era name, ALWAYS white (REQ — the old era-color tint is gone).
    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 22, weight: .bold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 20)
            .padding(.top, 26)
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
    private func trackRow(_ row: CatalogRow) -> some View {
        Button {
            play(row)
        } label: {
            VStack(spacing: 0) {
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
                    Text([row.track.quality, row.track.trackLength].compactMap { $0 }.joined(separator: " · "))
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                .padding(.top, 15.21)
                .padding(.bottom, 15.43667)
                .padding(.leading, 24)
                .padding(.trailing, 26.67) // dots right edge 363.33pt (album rows)

                Rectangle()
                    .fill(Palette.separator)
                    .frame(height: 1)
                    .padding(.leading, 51)
                    .padding(.trailing, 20)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// "m:ss" / "h:mm:ss" → seconds; nil when the tracker lists no length.
    static func seconds(_ length: String?) -> TimeInterval? {
        guard let length else { return nil }
        let parts = length.split(separator: ":").compactMap { Double($0) }
        guard !parts.isEmpty else { return nil }
        return parts.reduce(0) { $0 * 60 + $1 }
    }

    /// Link resolutions in flight at once. The hosts sit on community
    /// mirrors (pillows, the artistgrid proxy, imgur.gg) that rate-limit, so
    /// the group is capped well below a typical era's size.
    private static let resolveConcurrency = 4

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

    /// The tracker row as a player item. Artwork = the row's era cover
    /// (REQ 8), threaded through CatalogRow at row construction.
    private func makeItem(_ row: CatalogRow, url: URL) -> MediaItem {
        MediaItem(
            id: "artistgrid.\(artist.sheetId).\(row.track.stableID)",
            title: row.track.name.title,
            artistName: row.track.name.credits.first ?? artist.name,
            albumTitle: row.eraName,
            albumArtistName: artist.name,
            duration: Self.seconds(row.track.trackLength),
            artworkURL: row.coverURL,
            source: .catalogTrack(provider: "artistgrid",
                                  trackID: row.track.stableID,
                                  streamURL: url))
    }
}
