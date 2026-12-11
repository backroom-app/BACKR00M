import AVFoundation
import SwiftUI

// MARK: - Trim manager (pushed, not inline)

/// Dead-air trimmer, same per-file pattern as Archive: check a song for
/// silence at its head/tail, then one-tap trim. The original moves to
/// Archive first — a bad trim restores exactly like a deleted song.
struct TrimManagerView: View {
    var scope: [String]? = nil
    var title = "Trim silence"
    private let state = LibraryState.shared
    @State private var states: [String: TrimRowState] = [:]
    /// Frozen on open: the list never rebuilds while rows stream in, so
    /// opening never janks no matter how big the library is.
    @State private var snapshot: [String] = []
    @State private var query = ""
    @State private var scannedCount = 0
    @State private var scanTask: Task<Void, Never>?
    @State private var trimmingAll = false
    @State private var confirmTrimAll = false
    /// Trim-all scope: 0 = everything with silence, 1 = only gaps of 1s+.
    @State private var trimMinCut = 0.0

    /// Silence rows with a head or tail cut of at least a second.
    private var bigGapSongs: [MediaItem] {
        silenceSongs.filter {
            guard case .ready(let r) = states[$0.id] else { return false }
            return max(r.headCut, r.tailCut) >= 1.0
        }
    }
    /// Write-through result cache (file path → entry). Saved on disappear
    /// and whenever scanning settles, so closing the view never loses work.
    @State private var diskCache: [String: DatabaseStore.SilenceCacheEntry] = [:]

    enum TrimRowState: Equatable {
        case analyzing
        case ready(SilenceTrimmer.TrimResult)
        case trimming
        case trimmed
        case failed(String)
    }

    /// The frozen session list (see `snapshot`).
    private var songs: [MediaItem] { snapshot.compactMap(state.song) }

    private var filteredSongs: [MediaItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return songs }
        return songs.filter {
            $0.displayTitle.lowercased().contains(q) || $0.displayArtist.lowercased().contains(q)
        }
    }

    /// Songs proven to have dead air. Shown first, in their own section.
    private var silenceSongs: [MediaItem] {
        filteredSongs.filter {
            if case .ready(let r) = states[$0.id] { return r.cutsAnything }
            return false
        }
    }

    private var silenceRows: [MediaItem] {
        filteredSongs.filter {
            switch states[$0.id] {
            case .ready(let r): return r.cutsAnything
            case .trimming: return true
            default: return false
            }
        }
    }

    /// Everything already checked: clean, trimmed, or failed.
    private var cleanSongs: [MediaItem] {
        filteredSongs.filter { song in
            switch states[song.id] {
            case .ready(let r): return !r.cutsAnything
            case .trimmed, .failed: return true
            default: return false
            }
        }
    }

    private var scanning: Bool { scanTask != nil }

    var body: some View {
        Group {
            if songs.isEmpty {
                ContentUnavailableView("No songs to trim", icon: "scissors",
                    description: Text("Import audio first — trimming works on files in your library."))
            } else {
                List {
                    // Trim actions live ABOVE the results section, their own
                    // rows: red icon, white text, count included. Big-gaps
                    // first (the safe one-tap), then everything.
                    if !silenceSongs.isEmpty {
                        ListActionSection(footer: trimmingAll ? "Trimming — originals move to Archive as each one finishes." : nil) {
                            if !bigGapSongs.isEmpty && bigGapSongs.count < silenceSongs.count {
                                HStack(spacing: Design.Space.m) {
                                    Button {
                                        trimMinCut = 1.0
                                        confirmTrimAll = true
                                    } label: {
                                        Label("Over 1s (\(bigGapSongs.count))", icon: "scissors")
                                    }
                                    .buttonStyle(.glassPill)
                                    Button {
                                        trimMinCut = 0
                                        confirmTrimAll = true
                                    } label: {
                                        Label("All (\(silenceSongs.count))", icon: "scissors")
                                    }
                                    .buttonStyle(.glassPill)
                                }
                                .disabled(trimmingAll)
                            } else {
                                Button {
                                    trimMinCut = 0
                                    confirmTrimAll = true
                                } label: {
                                    Label("Trim all (\(silenceSongs.count))", icon: "scissors")
                                }
                                .buttonStyle(.glassPill)
                                .disabled(trimmingAll)
                            }
                        }
                    } else if scanning {
                        Section {
                            Text("Listening for dead air… \(scannedCount)/\(songs.count)")
                                .foregroundStyle(.secondary)
                        }
                    }
                    if !silenceRows.isEmpty {
                        Section {
                            ForEach(Array(silenceRows.enumerated()), id: \.element.id) { index, song in
                                trimRow(song, place: .of(index, count: silenceRows.count))
                            }
                        } header: {
                            Text("Silence found · \(silenceRows.count)")
                        }
                    }
                    if !cleanSongs.isEmpty {
                        Section {
                            ForEach(Array(cleanSongs.enumerated()), id: \.element.id) { index, song in
                                trimRow(song, place: .of(index, count: cleanSongs.count))
                            }
                        } header: {
                            Text("No silence found · \(cleanSongs.count)")
                        } footer: {
                            Text("Silence means quieter than −45dB; trims keep 0.05s of breathing room. Originals always move to Archive first.")
                        }
                    }
                }
                .listBoxGap()
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .hidesToolbarBackground()
        .searchableWhen(scope == nil, text: $query)
        .task { startScan() }
        .onDisappear { scanTask?.cancel(); scanTask = nil; DatabaseStore.saveSilenceCache(diskCache) }
        .alert(trimMinCut >= 1.0 ? "Trim \(bigGapSongs.count) songs?" : "Trim \(silenceSongs.count) songs?", isPresented: $confirmTrimAll) {
            Button("Trim", role: .destructive) { trimAll() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(trimMinCut >= 1.0
                 ? "Cuts every gap of a second or more above. Each original moves to Archive first, so anything can be restored."
                 : "Dead air gets cut off every song above. Each original moves to Archive first, so anything can be restored.")
        }
    }

    // MARK: - Scan on open

    /// Starts the moment the view opens. Songs with a still-valid cache
    /// entry (same file size + mtime) show instantly; only the rest get
    /// probed — six at a time, results streaming in as they land. Leaving
    /// cancels and saves, so reopening resumes instead of restarting.
    private func startScan() {
        scanTask?.cancel()
        // Freeze the list once — every filter/progress read below hits
        // this instead of rebuilding + resorting the library per row.
        let pool = scope ?? state.albumIDs.compactMap(state.album).flatMap(\.tracks).map(\.id)
        let local = pool.compactMap(state.song).filter(\.source.isLocalFile)
        snapshot = (scope == nil
                    ? local.sorted { $0.displayTitle.lowercased() < $1.displayTitle.lowercased() }
                    : local).map(\.id)
        diskCache = DatabaseStore.loadSilenceCache()
        scannedCount = 0
        var queue: [MediaItem] = []
        for song in songs {
            if let url = song.localFileURL,
               let result = validatedCache(for: url) {
                states[song.id] = .ready(result)
                scannedCount += 1
            } else {
                states[song.id] = .analyzing
                queue.append(song)
            }
        }
        guard !queue.isEmpty else { return }
        scanTask = Task {
            await withTaskGroup(of: (String, SilenceTrimmer.TrimResult?).self) { group in
                // Prime 6 workers, then feed each finisher the next song.
                for _ in 0..<6 {
                    guard !Task.isCancelled, let next = queue.first else { break }
                    queue.removeFirst()
                    if let url = next.localFileURL {
                        group.addTask { (next.id, await SilenceTrimmer.analyze(url: url)) }
                    } else {
                        scannedCount += 1
                    }
                }
                for await (id, result) in group {
                    if Task.isCancelled { break }
                    scannedCount += 1
                    if let result {
                        states[id] = .ready(result)
                        if let song = state.song(id),
                           let url = song.localFileURL {
                            diskCache[url.path] = Self.cacheEntry(for: url, result: result)
                        }
                    } else {
                        states[id] = .failed("Couldn't read audio")
                    }
                    if let next = queue.first, !Task.isCancelled {
                        queue.removeFirst()
                        if let url = next.localFileURL {
                            group.addTask { (next.id, await SilenceTrimmer.analyze(url: url)) }
                        } else {
                            scannedCount += 1
                        }
                    }
                }
            }
            DatabaseStore.saveSilenceCache(diskCache)
            scanTask = nil
        }
    }

    /// A cache entry the file still matches (size + mtime), as a result.
    /// Replaced files fail validation and get rescanned — stale silence
    /// can never stick to new audio at the same path.
    private func validatedCache(for url: URL) -> SilenceTrimmer.TrimResult? {
        guard let entry = diskCache[url.path] else { return nil }
        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        let size = attrs?[.size] as? Int ?? -1
        let mtime = (attrs?[.modificationDate] as? Date)?.timeIntervalSince1970 ?? -1
        guard size == entry.fileSize && mtime == entry.modifiedAt else { return nil }
        return SilenceTrimmer.TrimResult(headCut: entry.headCut,
                                         tailCut: entry.tailCut,
                                         duration: entry.duration)
    }

    private static func cacheEntry(for url: URL,
                                   result: SilenceTrimmer.TrimResult) -> DatabaseStore.SilenceCacheEntry {
        let attrs = try? FileManager.default.attributesOfItem(atPath: url.path)
        return DatabaseStore.SilenceCacheEntry(
            headCut: result.headCut, tailCut: result.tailCut, duration: result.duration,
            fileSize: attrs?[.size] as? Int ?? -1,
            modifiedAt: (attrs?[.modificationDate] as? Date)?.timeIntervalSince1970 ?? -1)
    }

    private func trimRow(_ song: MediaItem, place: BoxRowPlace) -> some View {
        let state = states[song.id] ?? .analyzing
        return SettingsSongRow(artwork: song.artworkURL, title: song.displayTitle,
                               subtitle: trimSubtitle(song, state: state), place: place) {
            trimControl(song, state: state)
        }
    }

    /// Only the sides with real silence show: a tight start hides the
    /// start half, a tight end hides the end half. Under 0.1s never
    /// reaches here at all (clamped in the engine).
    private func trimSubtitle(_ song: MediaItem, state: TrimRowState) -> String {
        switch state {
        case .analyzing:
            return "Listening for dead air…"
        case .ready(let r):
            if r.isAllSilent { return "Entire file is silent — nothing to keep" }
            switch (r.headCut > 0, r.tailCut > 0) {
            case (true, true):
                return "\(fmt(r.headCut)) start · \(fmt(r.tailCut)) end"
            case (true, false):
                return "\(fmt(r.headCut)) start"
            case (false, true):
                return "\(fmt(r.tailCut)) end"
            case (false, false):
                return ""
            }
        case .trimming:
            return "Cutting…"
        case .trimmed:
            return "Trimmed — original is in Archive"
        case .failed(let msg):
            return msg
        }
    }

    @ViewBuilder
    private func trimControl(_ song: MediaItem, state: TrimRowState) -> some View {
        switch state {
        case .analyzing, .trimming:
            // The reference app has no spinner here: the control simply has no verdict
            // yet, and appears when there is one.
            Color.clear.frame(width: Design.Settings.trimVerdictWidth, height: Design.Settings.trimVerdictHeight)
        case .ready(let r):
            if r.isAllSilent {
                Image(icon: "exclamationmark.circle")
                    .foregroundStyle(.secondary)
            } else if r.cutsAnything {
                Button("Trim") { cut(song, result: r) }
                    .buttonStyle(.glassPillCompact)
            } else {
                cleanCheck
            }
        case .trimmed:
            cleanCheck
        case .failed:
            Button("Retry") { analyze(song) }
                .buttonStyle(.glassPillCompact)
        }
    }

    private var cleanCheck: some View {
        Image(icon: "checkmark")
            .font(.body.weight(.semibold))
            .foregroundStyle(.secondary)
    }

    private func fmt(_ seconds: Double) -> String {
        String(format: "~%.1fs", seconds)
    }

    private func analyze(_ song: MediaItem) {
        guard let url = song.localFileURL else { return }
        states[song.id] = .analyzing
        Task {
            guard let result = await SilenceTrimmer.analyze(url: url) else {
                if !Task.isCancelled { states[song.id] = .failed("Couldn't read audio") }
                return
            }
            states[song.id] = .ready(result)
            diskCache[url.path] = Self.cacheEntry(for: url, result: result)
        }
    }

    /// Trim-all: cuts every song in scope (all silence, or only 1s+ gaps)
    /// one by one, archiving each original, then a single library refresh
    /// at the end instead of one per song.
    private func trimAll() {
        let minCut = trimMinCut
        let targets = silenceSongs.filter {
            guard case .ready(let r) = states[$0.id] else { return false }
            return minCut <= 0 || max(r.headCut, r.tailCut) >= minCut
        }
        guard !targets.isEmpty else { return }
        trimmingAll = true
        Task {
            for song in targets {
                guard let url = song.localFileURL,
                      case .ready(let result) = states[song.id],
                      result.cutsAnything else { continue }
                guard validatedCache(for: url) == result else { analyze(song); continue }
                states[song.id] = .trimming
                do {
                    try await SilenceTrimmer.trimInPlace(song, result: result)
                    diskCache.removeValue(forKey: url.path)
                    states[song.id] = .trimmed
                } catch {
                    states[song.id] = .failed((error as? LocalizedError)?.errorDescription ?? "Trim failed")
                }
            }
            await MediaLibrary.shared.refresh(forceScan: true)
            DatabaseStore.saveSilenceCache(diskCache)
            trimmingAll = false
        }
    }

    private func cut(_ song: MediaItem, result: SilenceTrimmer.TrimResult) {
        guard let url = song.localFileURL else { return }
        guard validatedCache(for: url) == result else { analyze(song); return }
        states[song.id] = .trimming
        Task {
            do {
                try await SilenceTrimmer.trimInPlace(song, result: result)
                await MediaLibrary.shared.refresh(forceScan: true)
                diskCache.removeValue(forKey: url.path)
                states[song.id] = .trimmed
            } catch {
                states[song.id] = .failed((error as? LocalizedError)?.errorDescription ?? "Trim failed")
            }
        }
    }
}

private extension View {
    @ViewBuilder
    func searchableWhen(_ on: Bool, text: Binding<String>) -> some View {
        if on {
            searchable(text: text, prompt: "Search songs")
        } else {
            self
        }
    }
}
