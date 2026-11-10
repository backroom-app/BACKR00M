import SwiftUI

/// Launch-time hooks for hands-off testing and measurement: the code behind
/// the `AMR_*` environment variables and `-AMR-*` / `-snapshot*` arguments
/// that need the tab selection, the player or the Now Playing popup.
/// `docs/DEBUG-HOOKS.md` is the index of every hook and how to pass one.
///
/// Hooks that only flip one screen's own state stay in that screen
/// (`AMR_SHOW` in LibraryView / SearchView, `-snapshotQuery` and friends in
/// SearchView); process-level ones are in AppleMusicReplicaApp.swift.
///
/// Everything here is inert unless its variable or argument is set. Some
/// hooks ship in Release on purpose (see the doc); keep each one's
/// `#if DEBUG` exactly as it is when editing.
enum LaunchHooks {
    /// Snapshot hook for the comparison rig: launching the simulator build with
    /// `-snapshotTab search` opens straight onto Search, so a capture needs no
    /// human tapping. Debug only — the phone build ignores it.
    static var tab: AppTab? {
        #if DEBUG
        // AMR_TAB=home|radio|library|create|search opens that tab (hands-off screenshots).
        switch ProcessInfo.processInfo.environment["AMR_TAB"] ?? UserDefaults.standard.string(forKey: "snapshotTab") {
        case "home": return .home
        case "radio": return .radio
        case "library": return .library
        case "create": return .create
        case "search": return .search
        default: return nil
        }
        #else
        return nil
        #endif
    }

    /// Runs every player/popup probe that is set, in this fixed order:
    /// AMR_FREEZEOPEN, AMR_NPCAPTURE, autoalbum, -AMR-openplayer,
    /// AMR_PLAYTEST, AMR_SEARCHTEST, -AMR-cycle. Called once from
    /// ContentView's launch `.task`, after warm-up.
    ///
    /// The sleeps are settle waits (library scan, page layout, popup landing)
    /// that the unattended captures rely on; re-check a capture before
    /// shortening one.
    ///
    /// - setPopupOpen: writes ContentView's `isPopupOpen`.
    /// - presentAlbum: writes ContentView's `autoAlbum` (full-screen album page).
    @MainActor
    static func runPlayerProbes(player: PlaybackCoordinator,
                                setPopupOpen: @escaping @MainActor (Bool) -> Void,
                                presentAlbum: @escaping @MainActor (LocalAlbum?) -> Void) async {
        #if DEBUG
        // FLIGHT FREEZE TEST: AMR_FREEZEOPEN=1 opens Now Playing on the restored track 5s after
        // launch; LNPopup's animator holds the open at 97% for 6s, then lands (screenshot both).
        if ProcessInfo.processInfo.environment["AMR_FREEZEOPEN"] != nil {
            try? await Task.sleep(nanoseconds: 5_000_000_000)
            if player.currentTrack != nil { setPopupOpen(true) }
        }
        // UNATTENDED NOW PLAYING CAPTURE: AMR_NPCAPTURE="<album substring>" plays that album's
        // first track muted, pauses it at 0:00 and opens the player, ready for
        // `pymobiledevice3 developer dvt screenshot`. Replaces the queue, so test launches only.
        if let needle = ProcessInfo.processInfo.environment["AMR_NPCAPTURE"]?.lowercased() {
            await MediaLibrary.shared.refresh()
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            if let album = MediaLibrary.shared.albums.first(where: { $0.title.lowercased().contains(needle) }),
               let track = album.tracks.first {
                player.setVolume(0)
                try? await player.play(track, queue: album.tracks)
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                player.pause()
                player.seek(to: 0)
                setPopupOpen(true)
            }
        }
        #endif
        // UNATTENDED ALBUM CAPTURE: `-AMR-autoalbum "<album substring>"`
        // opens that album page on launch, waits for the list to settle and
        // writes Documents/snapshots/auto-latest.png — the same file the
        // artwork triple-tap writes, so the pull/measure loop needs no
        // hands on the phone. Combine with`--terminate-existing` on launch.
        // The needle can come from either channel: `devicectl` parses a
        // leading-dash argument of its own accord, so the environment
        // variable is the one the automation uses (AMR_AUTOALBUM=music).
        let probeArgs = ProcessInfo.processInfo.arguments
        let probeNeedle: String? = {
            if let probe = probeArgs.firstIndex(of: "-AMR-autoalbum") {
                return probe + 1 < probeArgs.count ? probeArgs[probe + 1] : ""
            }
            return ProcessInfo.processInfo.environment["AMR_AUTOALBUM"]
        }()
        if let needle = probeNeedle?.lowercased() {
            await MediaLibrary.shared.refresh()
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            await MainActor.run {
                let albums = MediaLibrary.shared.albums
                let pick = albums.first { $0.title.lowercased().contains(needle) }
                    ?? albums.first
                NSLog("[AMR-AUTOALBUM] pick=\(pick?.title ?? "none") needle=\(needle)")
                presentAlbum(pick)
            }
            // Layout, first paint and the blurred backdrop all land inside
            // this window; 2.5s is the measured settle for a full page.
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            #if DEBUG
            DebugSnapshot.save(tag: "auto")
            NSLog("[AMR-AUTOALBUM] snapshot written")
            #endif
        }
        // ROUND 45 autonomous-probe hook: `-AMR-openplayer YES` loads the
        // first library track MUTED (system volume 0 — the Panache probe
        // must not blast audio uninvited) and opens the player, so the
        // 64x64 GPU probe fires without anyone touching the phone. This
        // is what makes the decoded-block A/B bisect loop unattended.
        if ProcessInfo.processInfo.arguments.contains("-AMR-openplayer") {
            // ROUND 46: `-AMR-album "<substring>"` picks WHICH album, matched
            // case-insensitively against the album title. The backdrop is now
            // verified per-album against three real Apple recordings
            // (reverse/measurements/apple_backdrop.json), and that comparison
            // only means something if all three can be captured unattended —
            // tapping through them by hand on every build was the bottleneck.
            let args = ProcessInfo.processInfo.arguments
            let needle = args.enumerated()
                .first { $0.element == "-AMR-album" }
                .flatMap { $0.offset + 1 < args.count ? args[$0.offset + 1] : nil }?
                .lowercased()
            await MediaLibrary.shared.refresh()
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            await MainActor.run {
                let albums = MediaLibrary.shared.albums
                let pick = (needle == nil ? nil
                    : albums.first { $0.title.lowercased().contains(needle!) })
                    ?? albums.first
                guard player.currentTrack == nil, let t = pick?.tracks.first else {
                    setPopupOpen(true)
                    return
                }
                NSLog("[AMR-VERIFY] album=\(pick?.title ?? "?") track=\(t.title) needle=\(needle ?? "<first>")")
                player.setVolume(Float(UserDefaults.standard.double(forKey: "AMR-volume"))) // default 0 = muted
                Task { try? await player.play(t) }
            }
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            await MainActor.run { if player.currentTrack != nil { setPopupOpen(true) } }
            // `-AMR-resume YES`: make sure playback is RUNNING (volume stays whatever -AMR-volume says, default 0).
            if UserDefaults.standard.bool(forKey: "AMR-resume") {
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                await MainActor.run { if !player.isPlaying { player.togglePlayPause() }; NSLog("[AMR-RESUME] isPlaying=\(player.isPlaying)") }
            }
        }
        #if DEBUG
        // Load-time test, hands-off: AMR_PLAYTEST="<album substring>" plays that
        // album's first 6 songs MUTED, 5s apart, as if tapped; the [AMR][timing]
        // lines in the console give tap -> audible per song.
        if let needle = ProcessInfo.processInfo.environment["AMR_PLAYTEST"]?.lowercased() {
            await MediaLibrary.shared.refresh()
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            let tracks: [MediaItem] = await MainActor.run {
                let albums = MediaLibrary.shared.albums
                let pick = albums.first { $0.title.lowercased().contains(needle) } ?? albums.first
                NSLog("[AMR-PLAYTEST] album=\(pick?.title ?? "none")")
                // Main-thread stall watchdog: logs any gap >120ms in main's response.
                Thread.detachNewThread {
                    while true {
                        let sent = CFAbsoluteTimeGetCurrent()
                        let done = DispatchSemaphore(value: 0)
                        DispatchQueue.main.async { done.signal() }
                        done.wait()
                        let lag = CFAbsoluteTimeGetCurrent() - sent
                        if lag > 0.12 { NSLog("[AMR][stall] main blocked %dms", Int(lag * 1000)) }
                        Thread.sleep(forTimeInterval: 0.05)
                    }
                }
                player.setVolume(0)
                return pick?.tracks ?? []
            }
            for t in tracks.prefix(6) {
                await MainActor.run { Task { try? await player.play(t, queue: tracks) } }
                try? await Task.sleep(nanoseconds: 5_000_000_000)
            }
            NSLog("[AMR-PLAYTEST] done")
        }
        // AMR_SEARCHTEST="query|query|…": search each, play the top song MUTED,
        // as a tap on a search result would; [AMR][timing] gives match/link/audible.
        if let list = ProcessInfo.processInfo.environment["AMR_SEARCHTEST"] {
            LaunchProbe.mark("searchtest")
            await MainActor.run { player.setVolume(0) }
            try? await Task.sleep(nanoseconds: 3_000_000_000) // modules warm up
            for query in list.split(separator: "|").map(String.init) {
                let t0 = CFAbsoluteTimeGetCurrent()
                let before = await MainActor.run { SearchService.shared.rows.map(\.id) }
                await MainActor.run { SearchService.shared.search(query) }
                var songs: [MediaItem] = []
                for _ in 0..<100 {
                    try? await Task.sleep(nanoseconds: 100_000_000)
                    songs = await MainActor.run {
                        SearchService.shared.rows.compactMap { if case .song(let s) = $0 { return s }; return nil }
                    }
                    let head = await MainActor.run { SearchService.shared.rows.map(\.id) }
                    if !songs.isEmpty, head != before { break }
                }
                NSLog("[AMR-SEARCHTEST] \"%@\" results in %dms (%d songs)", query,
                      Int((CFAbsoluteTimeGetCurrent() - t0) * 1000), songs.count)
                // Settle: the final (ranked) list is what a real tap gets.
                for _ in 0..<60 {
                    if await MainActor.run(body: { !SearchService.shared.isSearching }) { break }
                    try? await Task.sleep(nanoseconds: 100_000_000)
                }
                songs = await MainActor.run {
                    SearchService.shared.rows.compactMap { if case .song(let s) = $0 { return s }; return nil }
                }
                NSLog("[AMR-SEARCHTEST] final top: %@", songs.prefix(3).map { "\($0.title) — \($0.artistName)" }.joined(separator: " | "))
                guard let first = songs.first else { continue }
                NSLog("[AMR-SEARCHTEST] playing \"%@\"", first.title)
                if let id = first.appleStoreID {
                    let f0 = CFAbsoluteTimeGetCurrent()
                    let facts = await AppleSearchSuggestions.shared.albumFacts(forTrackID: id)
                    NSLog("[AMR-SEARCHTEST] album facts fetched in %dms (%@)",
                          Int((CFAbsoluteTimeGetCurrent() - f0) * 1000), facts == nil ? "none" : "ok")
                }
                await MainActor.run { Task { try? await player.play(first, queue: songs) } }
                try? await Task.sleep(nanoseconds: 9_000_000_000)
            }
            NSLog("[AMR-SEARCHTEST] done")
        }
        #endif
        // ROUND 47 autonomous-probe hook: `-AMR-cycle` runs a full
        // open→dismiss→open→dismiss→open cycle (muted) so the transition
        // driver's trace can be verified END-TO-END without hands on the
        // phone. Skipped if a track is already loaded.
        if ProcessInfo.processInfo.arguments.contains("-AMR-cycle") {
            if player.currentTrack == nil {
                await MediaLibrary.shared.refresh()
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                await MainActor.run {
                    player.setVolume(0)
                    if let t = MediaLibrary.shared.albums.first?.tracks.first {
                        Task { try? await player.play(t) }
                    }
                }
                try? await Task.sleep(nanoseconds: 2_000_000_000)
            }
            NSLog("[AMR-CYCLE] begin")
            let stops: [(open: Bool, delay: Double)] = [
                (true, 3.0), (false, 2.5), (true, 3.0), (false, 2.5), (true, 3.0)
            ]
            for stop in stops {
                await MainActor.run { setPopupOpen(stop.open) }
                try? await Task.sleep(nanoseconds: UInt64(stop.delay * 1_000_000_000))
            }
            NSLog("[AMR-CYCLE] done")
            return
        }
    }
}
