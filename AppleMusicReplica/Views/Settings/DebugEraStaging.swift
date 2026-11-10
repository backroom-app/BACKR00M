import ArtistGridKit
import SwiftUI

// MARK: - TEMP DEBUG (owner): stage named eras → Library + offline

/// TEMP DEBUG — fetches the trackers for the owner's problem-era list,
/// matches eras by folded name, runs the EXISTING recording (<20s + dead
/// markings) and quality filters, resolves links, and downloads offline
/// (which also lands the rows in the Library). Features stay included —
/// nothing here excludes them. Delete this whole extension plus the debug
/// Section / state in BackendSettingsView when done.
extension BackendSettingsView {
    /// Artist keyword (folded substring of the archive artist name) + era
    /// keywords (folded substring of the era name, ANY matches) + label.
    /// `mergedAlbumTitle`: pool this target's eras with every OTHER target
    /// sharing the title into ONE album ("16*29" = the Uzi × Carti collab
    /// pool, both trackers). Same song on both sides dedupes to ONE winner;
    /// each song lands on the disc matching its LEAK year (pre-2020 →
    /// Disc 1, 2020+ → Disc 2, never-leaked → Disc 1 vault). nil = normal
    /// (album = era name, disc 1).
    private struct DebugEraTarget {
        let artistKeyword: String
        let eraKeywords: [String]
        let label: String
        /// True = bypass the latest-version filter for this target (stage
        /// EVERY [v#] instead of only the newest + ⭐ takes).
        let allVersions: Bool
        let mergedAlbumTitle: String?
        init(artistKeyword: String, eraKeywords: [String], label: String, allVersions: Bool = false, mergedAlbumTitle: String? = nil) {
            self.artistKeyword = artistKeyword
            self.eraKeywords = eraKeywords
            self.label = label
            self.allVersions = allVersions
            self.mergedAlbumTitle = mergedAlbumTitle
        }
    }

    private static var debugEraTargets: [DebugEraTarget] = [
        // One collab pool, two trackers: Uzi's 16*29 era + Carti's 16*29
        // era merge into a single album; discs split by leak year.
        DebugEraTarget(artistKeyword: "lil uzi vert", eraKeywords: ["16*29", "16 29", "1629"], label: "16*29 (Uzi side)", mergedAlbumTitle: "16*29"),
        DebugEraTarget(artistKeyword: "playboi carti", eraKeywords: ["16*29", "16 29", "1629"], label: "16*29 (Carti side)", mergedAlbumTitle: "16*29"),
        DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["yandhi"], label: "Yandhi"),
        DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["vultures"], label: "Vultures"),
        DebugEraTarget(artistKeyword: "kanye", eraKeywords: ["good ass job"], label: "Good Ass Job"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["whole lotta red v1"], label: "WLR v1"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["whole lotta red v2"], label: "WLR v2"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["die lit deluxe"], label: "Die Lit Deluxe"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["trackless"], label: "WLR released FLAC trackless"),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["i am music v1"], label: "I Am Music v1", allVersions: true),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["i am music v2"], label: "I Am Music v2", allVersions: true),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["i am music v3"], label: "I Am Music v3", allVersions: true),
        DebugEraTarget(artistKeyword: "carti", eraKeywords: ["narcissist"], label: "Narcissist v1"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["pink tape"], label: "Pink Tape sessions"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["eternal atake", "eternal awake"], label: "Eternal Atake sessions"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["barter 16"], label: "Barter 16 sessions"),
        DebugEraTarget(artistKeyword: "uzi", eraKeywords: ["vs the world 2"], label: "LUV vs TW2 sessions"),
    ]

    /// TEMP DEBUG entry point (the button). Sequential per era so the
    /// status line says which era is resolving/downloading right now.
    func stageDebugEras() {
        guard !debugEraBusy else { return }
        debugEraBusy = true
        debugEraStatus = "Fetching artist list…"
        Task {
            var stagedCount = 0
            var skippedCount = 0
            var stagedEras: [String] = []
            var missing: [String] = []
            var seen: Set<String> = []
            var seenIDs: Set<String> = []
            // The version filter is default-ON: if it got switched off,
            // every [v#] take downloads (the dupes). Force it back on.
            var filterNote = ""
            if !ModSettings.shared.downloadLatestVersion {
                ModSettings.shared.downloadLatestVersion = true
                filterNote = " (Version filter was OFF — turned back ON.)"
            }
            do {
                let artists = try await ArtistGridAPI.shared.fetchArtists()
                // Merged albums (16*29): accumulate every contributing
                // era's takes across targets, then stage the pool once.
                var mergedPools: [String: [(artist: Artist, tracks: [V3Track], cover: URL?)]] = [:]
                var mergedOrder: [String] = []
                for target in Self.debugEraTargets {
                    if Task.isCancelled { break }
                    debugEraStatus = "Finding \(target.label)…"
                    let candidates = artists.filter { Self.fold($0.name).contains(target.artistKeyword) }
                    var matched = false
                    for artist in candidates {
                        if Task.isCancelled { break }
                        guard let response = try? await ArtistGridAPI.shared.fetchTracker(for: artist) else { continue }
                        let groups = Self.matchingEraGroups(in: response, keywords: target.eraKeywords)
                        if groups.isEmpty { continue }
                        // First artist that owns these eras wins: one keyword
                        // (e.g. "kanye") can match several artist rows and
                        // restage the same songs under each — the "cycling".
                        matched = true
                        if let merged = target.mergedAlbumTitle {
                            if mergedPools[merged] == nil { mergedOrder.append(merged) }
                            for group in groups {
                                let key = "\(artist.sheetId)#\(Self.fold(group.name))"
                                guard seen.insert(key).inserted else { continue }
                                mergedPools[merged, default: []].append((artist, group.tracks, group.cover))
                            }
                            break
                        }
                        for (gi, group) in groups.enumerated() {
                            let key = "\(artist.sheetId)#\(Self.fold(group.name))"
                            guard seen.insert(key).inserted else { continue }
                            if Task.isCancelled { break }
                            debugEraStatus = "\(target.label): \(group.name) (\(gi + 1)/\(groups.count)) — resolving…"
                            let result = await Self.downloadEraGroup(artist: artist,
                                                                    eraName: group.name,
                                                                    tracks: group.tracks,
                                                                    cover: group.cover,
                                                                    alreadyHave: seenIDs,
                                                                    keepLatestOnly: !target.allVersions)
                            seenIDs.formUnion(result.ids)
                            stagedCount += result.downloaded
                            skippedCount += result.skipped
                            if result.downloaded > 0 {
                                var entry = "\(artist.name) — \(group.name) (\(result.downloaded) new)"
                                if result.skipped > 0 { entry += " [\(result.skipped) skipped]" }
                                stagedEras.append(entry)
                            }
                        }
                        break
                    }
                    if !matched { missing.append(target.label) }
                }
                // Flush merged pools: one album per title.
                for title in mergedOrder {
                    if Task.isCancelled { break }
                    let pools = mergedPools[title] ?? []
                    guard !pools.isEmpty else { continue }
                    debugEraStatus = "\(title): resolving \(pools.count) eras…"
                    let result = await Self.downloadMergedAlbum(pools: pools,
                                                                albumTitle: title,
                                                                alreadyHave: seenIDs)
                    seenIDs.formUnion(result.ids)
                    stagedCount += result.downloaded
                    skippedCount += result.skipped
                    if result.downloaded > 0 {
                        var entry = "\(title) (\(result.downloaded) new"
                        let discs = result.discCounts.sorted(by: { $0.key < $1.key })
                            .map { "D\($0.key): \($0.value)" }.joined(separator: ", ")
                        if !discs.isEmpty { entry += " [\(discs)]" }
                        if result.skipped > 0 { entry += " [\(result.skipped) skipped]" }
                        entry += ")"
                        stagedEras.append(entry)
                    }
                }
            } catch {
                debugEraStatus = "Artist list failed: \(error.localizedDescription)"
                debugEraBusy = false
                return
            }
            debugEraStatus = "Final library refresh…"
            await MediaLibrary.shared.refresh(forceScan: true)
            debugEraBusy = false
            var summary = "Staged \(stagedCount) tracks in \(stagedEras.count) eras, skipped \(skippedCount) dupes/already-have.\(filterNote)"
            if !missing.isEmpty { summary += " Missing: \(missing.joined(separator: ", "))." }
            debugEraStatus = summary
        }
    }

    /// Fold for matching: diacritic/case-insensitive, punctuation → space.
    fileprivate static func fold(_ s: String) -> String {
        let lowered = s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil).lowercased()
        let spaced = lowered.unicodeScalars.map { CharacterSet.alphanumerics.contains($0) ? Character($0) : " " }
        return String(spaced).split(separator: " ").joined(separator: " ")
    }

    /// Eras (or flat-representation era groups) whose folded name contains
    /// any keyword. Era order = tracker order; dupes by folded name skipped.
    fileprivate static func matchingEraGroups(in response: V3Response, keywords: [String])
    -> [(name: String, tracks: [V3Track], cover: URL?)] {
        var out: [(name: String, tracks: [V3Track], cover: URL?)] = []
        var seen: Set<String> = []
        if let eras = response.eras, !eras.isEmpty {
            for era in eras where keywords.contains(where: { fold(era.name).contains($0) }) {
                guard seen.insert(fold(era.name)).inserted else { continue }
                out.append((era.name, era.tracks, ArtistCatalogView.eraArtworkURL(era)))
            }
        } else if let flat = response.tracks, !flat.isEmpty {
            let byEra = Dictionary(grouping: flat, by: \.era)
            for eraName in byEra.keys.sorted() where keywords.contains(where: { fold(eraName).contains($0) }) {
                guard seen.insert(fold(eraName)).inserted else { continue }
                out.append((eraName, (byEra[eraName] ?? []).map(\.track), nil))
            }
        }
        return out
    }

    /// Filter (existing recording + quality logic) → resolve (bounded at 4,
    /// mirroring the artist screen — links are slow right now) → dupe-skip
    /// (same song across eras / re-runs / already on disk) → offline
    /// download through the existing latest-version filter (which also
    /// lands the rows in the Library). Returns downloaded + skipped counts
    /// and every considered id (so later eras skip them too).
    fileprivate static func downloadEraGroup(artist: Artist, eraName: String, tracks: [V3Track], cover: URL?, alreadyHave: Set<String>, keepLatestOnly: Bool = true) async -> (downloaded: Int, skipped: Int, ids: [String]) {
        var ordered: [(track: V3Track, index: Int)] = []
        var position = 0
        for track in tracks where !ArtistCatalogView.isLowQuality(track.quality) && ArtistCatalogView.isRecording(track) {
            ordered.append((track, position))
            position += 1
        }
        guard !ordered.isEmpty else { return (0, 0, []) }
        let resolved: [String: URL] = await withTaskGroup(of: (String, URL?).self, returning: [String: URL].self) { group in
            var upcoming = ordered.makeIterator()
            for _ in 0..<4 {
                guard let next = upcoming.next() else { break }
                group.addTask { (next.track.stableID, await TrackLinkResolver.resolve(track: next.track)) }
            }
            var out: [String: URL] = [:]
            for await (id, url) in group {
                if Task.isCancelled { break }
                if let url { out[id] = url }
                if let next = upcoming.next() {
                    group.addTask { (next.track.stableID, await TrackLinkResolver.resolve(track: next.track)) }
                }
            }
            return out
        }
        // The artist tag is the ACT that owns the take (tracker owner,
        // or the "Artist" half of an "Artist - Title" row) — never the
        // producer parenthetical from credits. Year is the session/file
        // date (when it was made), so albums show 2018, not download day.
        // Title drops the artist prefix + [v#] + emoji (row UI keeps raw).
        let items: [MediaItem] = ordered.compactMap { (track, index) in
            guard let url = resolved[track.stableID] else { return nil }
            return MediaItem(
                id: "artistgrid.\(artist.sheetId).\(track.stableID)",
                title: ArtistCatalogView.cleanTrackTitle(track.name.title),
                artistName: ArtistCatalogView.trackArtistName(track, trackerArtist: artist.name),
                albumTitle: eraName,
                albumArtistName: artist.name,
                duration: ArtistCatalogView.seconds(track.trackLength),
                artworkURL: cover,
                source: .catalogTrack(provider: "artistgrid", trackID: track.stableID, streamURL: url),
                discNumber: 1,
                trackNumber: index + 1,
                year: ArtistCatalogView.trackYear(track))
        }
        let final = keepLatestOnly ? OfflineDownloadManager.filterLatestVersions(items) : items
        // Dupe guard: the same song shows up in several eras (and re-runs
        // restage everything). Skip ids seen this run and anything whose
        // audio is already on disk from before — no double downloads.
        var fresh: [MediaItem] = []
        var skipped = 0
        for item in final {
            var remoteIDs = [item.id]
            if case .catalogTrack(_, let trackID, _) = item.source { remoteIDs.append(trackID) }
            if remoteIDs.contains(where: { alreadyHave.contains($0) }) { skipped += 1; continue }
            if remoteIDs.contains(where: { OfflineDownloadManager.localURL(forRemoteID: $0) != nil }) { skipped += 1; continue }
            fresh.append(item)
        }
        let ids = final.map(\.id)
        guard !fresh.isEmpty else { return (0, skipped, ids) }
        // No per-era refresh: the stager refreshes once for all eras.
        // (Single-era callers keep the default refresh via downloadBatch.)
        await OfflineDownloadManager.shared.downloadBatch(fresh, resolvedURLs: resolved, label: "\(artist.name) — \(eraName)", refreshAfter: false, keepLatestOnly: keepLatestOnly)
        return (fresh.count, skipped, ids)
    }

    /// Pooled multi-tracker album ("16*29"): takes from every contributing
    /// era (Uzi's + Carti's) merge into ONE song pool — the same song on
    /// both sides dedupes to a single winner via the shared version
    /// filter — then each song lands on the disc matching its LEAK year
    /// (pre-2020 → Disc 1, 2020+ → Disc 2, never-leaked → Disc 1 vault).
    /// Album artist joins the contributing acts; track artists stay
    /// per-take (see trackArtistName). Ids carry the disc so re-runs are
    /// stable and discs never collide on disk.
    fileprivate static func downloadMergedAlbum(pools: [(artist: Artist, tracks: [V3Track], cover: URL?)], albumTitle: String, alreadyHave: Set<String>) async -> (downloaded: Int, skipped: Int, ids: [String], discCounts: [Int: Int]) {
        var ordered: [(artist: Artist, track: V3Track, poolIdx: Int)] = []
        for pool in pools {
            for track in pool.tracks where !ArtistCatalogView.isLowQuality(track.quality) && ArtistCatalogView.isRecording(track) {
                ordered.append((pool.artist, track, ordered.count))
            }
        }
        guard !ordered.isEmpty else { return (0, 0, [], [:]) }
        let resolved: [String: URL] = await withTaskGroup(of: (String, URL?).self, returning: [String: URL].self) { group in
            var upcoming = ordered.makeIterator()
            for _ in 0..<4 {
                guard let next = upcoming.next() else { break }
                group.addTask { (next.track.stableID, await TrackLinkResolver.resolve(track: next.track)) }
            }
            var out: [String: URL] = [:]
            for await (id, url) in group {
                if Task.isCancelled { break }
                if let url { out[id] = url }
                if let next = upcoming.next() {
                    group.addTask { (next.track.stableID, await TrackLinkResolver.resolve(track: next.track)) }
                }
            }
            return out
        }
        let owners: [String] = {
            var seen: [String] = []
            for pool in pools where !seen.contains(pool.artist.name) { seen.append(pool.artist.name) }
            return seen
        }()
        let albumArtist = owners.joined(separator: ", ")
        let cover = pools.compactMap(\.cover).first
        // Pool items (disc assigned after the merge) + per-take
        // surface dates for the disc split: leak_date first (file_date
        // is closer to a tracker-upload date), else the group's tracks
        // carry no date at all.
        var poolItems: [MediaItem] = []
        var leakByID: [String: Date] = [:]
        var fileByID: [String: Date] = [:]
        var originByID: [String: (sheet: String, stableID: String, poolIdx: Int)] = [:]
        for entry in ordered {
            guard resolved[entry.track.stableID] != nil else { continue }
            let item = MediaItem(
                id: "artistgrid.\(entry.artist.sheetId).\(entry.track.stableID)",
                title: ArtistCatalogView.cleanTrackTitle(entry.track.name.title),
                artistName: ArtistCatalogView.trackArtistName(entry.track, trackerArtist: entry.artist.name),
                albumTitle: albumTitle,
                albumArtistName: albumArtist,
                duration: ArtistCatalogView.seconds(entry.track.trackLength),
                artworkURL: cover,
                source: .catalogTrack(provider: "artistgrid", trackID: entry.track.stableID, streamURL: resolved[entry.track.stableID]!),
                year: ArtistCatalogView.trackYear(entry.track))
            poolItems.append(item)
            originByID[item.id] = (entry.artist.sheetId, entry.track.stableID, entry.poolIdx)
            if let leak = ArtistCatalogView.trackerDate(entry.track.leakDate) { leakByID[item.id] = leak }
            if let file = ArtistCatalogView.trackerDate(entry.track.fileDate) { fileByID[item.id] = file }
        }
        // One winner per song across BOTH trackers, each carrying its
        // song's earliest leak date (else earliest file/upload date).
        let winners = OfflineDownloadManager.winnersWithSongDates(poolItems, leakForID: leakByID, fileForID: fileByID)
        guard !winners.isEmpty else { return (0, 0, [], [:]) }
        let cutoff = Calendar(identifier: .gregorian).date(from: DateComponents(year: 2020, month: 1, day: 1))!
        let ranked = winners.map { w -> (item: MediaItem, disc: Int, poolIdx: Int) in
            let disc = (w.songDate.map { $0 < cutoff } ?? true) ? 1 : 2
            let idx = originByID[w.item.id]?.poolIdx ?? 0
            return (w.item, disc, idx)
        }.sorted {
            if $0.disc != $1.disc { return $0.disc < $1.disc }
            return $0.poolIdx < $1.poolIdx
        }
        // Rebuild with disc ids + per-disc track numbers.
        var discTrackNo: [Int: Int] = [:]
        var final: [MediaItem] = []
        var batchResolved: [String: URL] = [:]
        var discCounts: [Int: Int] = [:]
        for r in ranked {
            discTrackNo[r.disc, default: 0] += 1
            let n = discTrackNo[r.disc]!
            let discPrefix = r.disc > 1 ? "d\(r.disc)." : ""
            guard let origin = originByID[r.item.id], let url = resolved[origin.stableID] else { continue }
            let item = MediaItem(
                id: "artistgrid.\(origin.sheet).\(discPrefix)\(origin.stableID)",
                title: r.item.title,
                artistName: r.item.artistName,
                albumTitle: albumTitle,
                albumArtistName: albumArtist,
                duration: r.item.duration,
                artworkURL: r.item.artworkURL,
                source: .catalogTrack(provider: "artistgrid", trackID: "\(discPrefix)\(origin.stableID)", streamURL: url),
                discNumber: r.disc,
                trackNumber: n,
                year: r.item.year)
            final.append(item)
            batchResolved[item.id] = url
            if case .catalogTrack(_, let trackID,_) = item.source { batchResolved[trackID] = url }
            discCounts[r.disc, default: 0] += 1
        }
        // Dupe guard: same shape as downloadEraGroup.
        var fresh: [MediaItem] = []
        var skipped = 0
        for item in final {
            var remoteIDs = [item.id]
            if case .catalogTrack(_, let trackID, _) = item.source { remoteIDs.append(trackID) }
            if remoteIDs.contains(where: { alreadyHave.contains($0) }) { skipped += 1; continue }
            if remoteIDs.contains(where: { OfflineDownloadManager.localURL(forRemoteID: $0) != nil }) { skipped += 1; continue }
            fresh.append(item)
        }
        let ids = final.map(\.id)
        guard !fresh.isEmpty else { return (0, skipped, ids, discCounts) }
        await OfflineDownloadManager.shared.downloadBatch(fresh, resolvedURLs: batchResolved, label: "\(albumArtist) — \(albumTitle)", refreshAfter: false, keepLatestOnly: false)
        return (fresh.count, skipped, ids, discCounts)
    }
}
