import SwiftUI

/// Launch-time hooks for hands-off testing and measurement: the code behind
/// the `AMR_*` environment variables and `-AMR-*` / `-snapshot*` arguments
/// that need the tab selection, the player or the Now Playing popup.
/// `docs/DEBUG-HOOKS.md` is the index of every hook and how to pass one.
///
/// Hooks that only flip one screen's own state stay in that screen
/// (`AMR_SHOW` in LibraryView / SearchView, `-snapshotQuery` and friends in
/// SearchView); process-level ones are in BackroomApp.swift.
///
/// Everything here is inert unless its variable or argument is set. Some
/// hooks ship in Release on purpose (see the doc); keep each one's
/// `#if DEBUG` exactly as it is when editing.
enum LaunchHooks {
    /// False in Release: every hook checks this first, so App Store builds run none of them.
    static let enabled: Bool = {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }()
    static func flag(_ key: String) -> Bool {
        #if DEBUG
        return UserDefaults.standard.bool(forKey: key)
        #else
        return false
        #endif
    }
    static func int(_ key: String) -> Int {
        #if DEBUG
        return UserDefaults.standard.integer(forKey: key)
        #else
        return 0
        #endif
    }
    static func double(_ key: String) -> Double {
        #if DEBUG
        return UserDefaults.standard.double(forKey: key)
        #else
        return 0
        #endif
    }
    static func object(_ key: String) -> Any? {
        #if DEBUG
        return UserDefaults.standard.object(forKey: key)
        #else
        return nil
        #endif
    }
    static func argument(_ name: String) -> Bool {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains(name)
        #else
        return false
        #endif
    }

    static let bareAlbumOpen: Bool = {
        #if DEBUG
        return ProcessInfo.processInfo.environment["AMR_BARE_OPEN"] == "1"
            || ProcessInfo.processInfo.arguments.contains("-AMR-BARE-OPEN")
        #else
        return false
        #endif
    }()

    static var tab: AppTab? {
        #if DEBUG
        // AMR_TAB=home|radio|library|create opens that tab (hands-off screenshots).
        switch ProcessInfo.processInfo.environment["AMR_TAB"] ?? UserDefaults.standard.string(forKey: "snapshotTab") {
        case "home": return .home
        case "radio": return .radio
        case "library": return .library
        case "create": return .create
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
        guard enabled else { return }
        #if DEBUG
        // NATIVE NOW PLAYING: AMR_NATIVE_OPEN=1 opens the native sheet on the restored track
        // 4s after launch (needs the native host on), for hands-off screenshots.
        if ProcessInfo.processInfo.environment["AMR_NATIVE_OPEN"] != nil {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            if player.currentTrack != nil {
                FlightRecorder.record("open")
                NativeNowPlayingPresenter.shared.expand(player: player, skipGate: LNPopupSkipGate())
                if ProcessInfo.processInfo.environment["AMR_NATIVE_CLOSE"] != nil {
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                    FlightRecorder.record("close")
                    NativeNowPlayingPresenter.shared.collapse()
                }
            }
        }
        // SHEET SPIKE: AMR_SHEETSPIKE=source|stock presents a plain test screen the way Apple's
        // MediaCoreUI presents Now Playing (iOS 27 disassembly, reverse/dsc-tools): formSheet +
        // private sheet flags + UIKit's own _UISheetAnimationController growing from the bar's
        // frame ("source") or UIKit's default sheet animator ("stock"). Tap it or swipe down.
        if let mode = ProcessInfo.processInfo.environment["AMR_SHEETSPIKE"] {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            // Loops: each close (tap / swipe down) re-opens it 1 s later, so it can be watched repeatedly.
            while true {
                SheetSpike.present(useSourceFrame: mode != "stock")
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                while SheetSpike.current?.sheetVC?.presentingViewController != nil {
                    try? await Task.sleep(nanoseconds: 200_000_000)
                }
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }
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
        let probeNeedle: String? = {
            #if DEBUG
            let probeArgs = ProcessInfo.processInfo.arguments
            if let probe = probeArgs.firstIndex(of: "-AMR-autoalbum") {
                return probe + 1 < probeArgs.count ? probeArgs[probe + 1] : ""
            }
            return ProcessInfo.processInfo.environment["AMR_AUTOALBUM"]
            #else
            return nil
            #endif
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
        #if DEBUG
        if LaunchHooks.argument("-AMR-openplayer") {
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
        #endif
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
        // AMR_PERF="artist name": times the artist page data three times in a
        // row (first = network, rest = remembered) and, for the first five
        // albums, the file-info lookup before and after a scan. Run it twice
        // across two launches: the second launch's "before" is the saved copy.
        if let name = ProcessInfo.processInfo.environment["AMR_PERF"] {
            func ms(_ since: CFAbsoluteTime) -> Int { Int((CFAbsoluteTimeGetCurrent() - since) * 1000) }
            let term = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? name
            if let url = URL(string: "https://itunes.apple.com/search?term=\(term)&entity=musicArtist&limit=1"),
               let (data, _) = try? await URLSession.shared.data(from: url),
               let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let hit = (root["results"] as? [[String: Any]])?.first,
               let id = hit["artistId"] as? Int {
                let artist = OnlineArtist(provider: .itunes, artistID: String(id),
                                          name: hit["artistName"] as? String ?? name,
                                          artworkURL: nil, subtitle: "Artist")
                for pass in 1...3 {
                    let t0 = CFAbsoluteTimeGetCurrent()
                    let content = try? await SearchService.shared.artistContent(for: artist)
                    NSLog("[AMR-PERF] artist \"%@\" pass %d: %dms (%d songs, %d albums)",
                          artist.name, pass, ms(t0), content?.songs.count ?? -1, content?.albums.count ?? -1)
                }
            } else {
                NSLog("[AMR-PERF] artist lookup failed for \"%@\"", name)
            }
            await MediaLibrary.shared.refresh()
            let albums = await MainActor.run { Array(MediaLibrary.shared.albums.sorted { $0.tracks.count > $1.tracks.count }.prefix(5)) }
            for album in albums {
                let o0 = CFAbsoluteTimeGetCurrent()
                let tracks = AlbumPresentation.canonicalOrder(album.tracks)
                let orderMs = ms(o0)
                let m0 = CFAbsoluteTimeGetCurrent()
                _ = AlbumPresentation.makeAlbum(title: album.title, artists: album.artistName,
                                                artworkURL: album.artworkURL, tracks: tracks,
                                                fallbackGenreYear: nil)
                let makeMs = ms(m0)
                let e0 = CFAbsoluteTimeGetCurrent()
                let onDisk = tracks.filter {
                    if case .localFile(let url) = $0.source { return FileManager.default.fileExists(atPath: url.path) }
                    return false
                }.count
                let existsMs = ms(e0)
                NSLog("[AMR-PERF] album open \"%@\" (%d tracks): sort %dms, build %dms, file checks %dms (%d files)",
                      album.title, tracks.count, orderMs, makeMs, existsMs, onDisk)
                let c0 = CFAbsoluteTimeGetCurrent()
                let before = AlbumQualityScanner.cached(tracks)
                let beforeMs = ms(c0)
                let s0 = CFAbsoluteTimeGetCurrent()
                _ = await AlbumQualityScanner.scan(tracks)
                let scanMs = ms(s0)
                let a0 = CFAbsoluteTimeGetCurrent()
                _ = AlbumQualityScanner.cached(tracks)
                NSLog("[AMR-PERF] file info \"%@\": first lookup %dms (%@), scan %dms, lookup after %dms",
                      album.title, beforeMs, before == nil ? "miss" : "saved copy", scanMs, ms(a0))
            }
            NSLog("[AMR-PERF] done")
        }
        #endif
        // ROUND 47 autonomous-probe hook: `-AMR-cycle` runs a full
        // open→dismiss→open→dismiss→open cycle (muted) so the transition
        // driver's trace can be verified END-TO-END without hands on the
        // phone. Skipped if a track is already loaded.
        #if DEBUG
        if LaunchHooks.argument("-AMR-cycle") {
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
        #endif
    }
}

#if DEBUG
/// AMR_SHEETSPIKE (see runPlayerProbes): Apple's Now Playing presentation recipe on a plain
/// screen, to see what UIKit's sheet flight does by itself before porting Now Playing onto it.
/// Logs `[AMR][sheet]` lines: the runtime sheet spring, then the sheet frame every frame.
@MainActor
final class SheetSpike: NSObject, UIViewControllerTransitioningDelegate {
    static var current: SheetSpike?
    let useSourceFrame: Bool
    var sourceFrame: CGRect = .zero
    var link: CADisplayLink?
    weak var sheetVC: UIViewController?
    var t0: CFTimeInterval = 0

    init(useSourceFrame: Bool) { self.useSourceFrame = useSourceFrame }

    static func present(useSourceFrame: Bool) {
        guard let window = UIApplication.shared.connectedScenes
                .compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first,
              var top = window.rootViewController else { NSLog("[AMR][sheet] no window"); return }
        while let p = top.presentedViewController { top = p }
        let spike = SheetSpike(useSourceFrame: useSourceFrame)
        current = spike
        // Source = the mini player's frame in window space (Apple: AnimationController.sourceFrame).
        spike.sourceFrame = barFrame(in: window) ?? CGRect(x: 16, y: window.bounds.maxY - 120, width: window.bounds.width - 32, height: 56)
        spike.logSpring()

        let vc = UIViewController()
        vc.view.backgroundColor = .systemPink
        let label = UILabel()
        label.text = useSourceFrame ? "sheet spike: sourceFrame" : "sheet spike: stock"
        label.font = .boldSystemFont(ofSize: 22)
        label.sizeToFit(); label.center = CGPoint(x: window.bounds.midX, y: 200)
        vc.view.addSubview(label)
        vc.view.addGestureRecognizer(UITapGestureRecognizer(target: spike, action: #selector(tapped)))
        spike.sheetVC = vc

        // Apple's order (MediaCoreUI 0x1ce1b61e8): style, delegate, then the sheet's private flags.
        vc.modalPresentationStyle = .formSheet
        vc.transitioningDelegate = spike
        if let sheet = vc.sheetPresentationController {
            sheet.setValue(true, forKey: "wantsFullScreen")                       // _setWantsFullScreen:
            sheet.setValue(false, forKey: "allowsInteractiveDismissWhenFullScreen") // flipped on after landing
            sheet.setValue(true, forKey: "shouldDismissWhenTappedOutside")
            // Apple: 0.5 * a stored height (probably the mini player's); bar height / 2 here.
            sheet.setValue(spike.sourceFrame.height * 0.5, forKey: "cornerRadiusForPresentationAndDismissal")
        }
        spike.startLog()
        top.present(vc, animated: true) {
            vc.sheetPresentationController?.setValue(true, forKey: "allowsInteractiveDismissWhenFullScreen")
        }
    }

    /// The LNPopup bar is the stand-in for Apple's tab accessory mini player.
    static func barFrame(in window: UIWindow) -> CGRect? {
        func find(_ v: UIView) -> UIView? {
            if NSStringFromClass(type(of: v)) == "LNPopupBar" { return v }
            for s in v.subviews { if let f = find(s) { return f } }
            return nil
        }
        guard let bar = find(window) else { return nil }
        return bar.convert(bar.bounds, to: nil)
    }

    func logSpring() {
        guard let cls = NSClassFromString("_UIPresentationControllerDefaultVisualStyleProvider") as? NSObject.Type,
              let shared = cls.value(forKey: "sharedInstance") as? NSObject,
              let metrics = shared.value(forKey: "defaultSheetMetrics") as? NSObject else {
            NSLog("[AMR][sheet] no sheet metrics"); return
        }
        for high in [false, true] {
            // BOOL arg: nil passes NO, any object passes YES.
            let p = metrics.perform(NSSelectorFromString("transitionSpringParametersHighSpeed:"), with: high ? metrics : nil)?
                .takeUnretainedValue() as? NSObject
            NSLog("[AMR][sheet] spring highSpeed=%d response=%@ dampingRatio=%@", high ? 1 : 0,
                  String(describing: p?.value(forKey: "response") ?? "?"),
                  String(describing: p?.value(forKey: "dampingRatio") ?? "?"))
        }
    }

    func animator(reversed: Bool) -> UIViewControllerAnimatedTransitioning? {
        guard useSourceFrame, let cls = NSClassFromString("_UISheetAnimationController") as? NSObject.Type else { return nil }
        let a = cls.init()
        a.setValue(NSValue(cgRect: sourceFrame), forKey: "sourceFrame")
        a.setValue(reversed, forKey: "isReversed")
        return unsafeBitCast(a, to: UIViewControllerAnimatedTransitioning.self)
    }

    func animationController(forPresented presented: UIViewController, presenting: UIViewController,
                             source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        animator(reversed: false)
    }

    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        if let w = dismissed.view.window, let f = Self.barFrame(in: w) { sourceFrame = f }
        startLog()
        return animator(reversed: true)
    }

    @objc func tapped() { sheetVC?.dismiss(animated: true) }

    func startLog() {
        link?.invalidate()
        t0 = CACurrentMediaTime()
        let l = CADisplayLink(target: self, selector: #selector(tick))
        l.add(to: .main, forMode: .common)
        link = l
    }

    @objc func tick() {
        let dt = CACurrentMediaTime() - t0
        guard let v = sheetVC?.view, let w = v.window else {
            if dt > 2 { link?.invalidate() }
            return
        }
        // Presentation-layer frame of the sheet's top container, in window space.
        var top: UIView = v
        while let s = top.superview, !(s is UIWindow), s.superview != nil, !(s.superview is UIWindow) { top = s }
        let f = top.layer.presentation()?.frame ?? top.frame
        NSLog("[AMR][sheet] t=%.3f x=%.1f y=%.1f w=%.1f h=%.1f", dt, f.minX, f.minY, f.width, f.height)
        if dt > 1.5 { link?.invalidate() }
        _ = w
    }
}
#endif

#if DEBUG
/// AMR_FLIGHTREC=1 (with AMR_NATIVE_OPEN/CLOSE): grabs the composited screen every frame for
/// `seconds` and writes Documents/flight/<tag>_<ms>.jpg, so the open/close can be read frame
/// by frame without a screen recording. drawHierarchy snapshots our own windows
/// (_UICreateScreenUIImage returns black in a sandboxed app).
@MainActor final class FlightRecorder: NSObject {
    static var on: Bool { ProcessInfo.processInfo.environment["AMR_FLIGHTREC"] != nil }
    private static var live: FlightRecorder?
    private let tag: String, start = CACurrentMediaTime(), seconds: Double
    private var frames: [(Int, UIImage)] = []
    private var link: CADisplayLink?

    static func record(_ tag: String, seconds: Double = 1.0) {
        guard on else { return }
        if tag == "open" { try? FileManager.default.removeItem(at: dir) }   // one run per folder
        let r = FlightRecorder(tag: tag, seconds: seconds)
        live = r
        r.tick()   // frame 0 before anything moves
        r.link = CADisplayLink(target: r, selector: #selector(tick))
        r.link?.add(to: .main, forMode: .common)
    }

    private static var dir: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("flight")
    }

    private init(tag: String, seconds: Double) { self.tag = tag; self.seconds = seconds }

    @objc private func tick() {
        let t = CACurrentMediaTime() - start
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows).filter { !$0.isHidden }
        guard t < seconds, let size = windows.first?.bounds.size else { return finish() }
        // 1x points: ~1.3 MB per frame in memory instead of 12 MB.
        let f = UIGraphicsImageRendererFormat(); f.scale = 1
        let img = UIGraphicsImageRenderer(size: size, format: f).image { _ in
            for w in windows { w.drawHierarchy(in: w.frame, afterScreenUpdates: false) }
        }
        frames.append((Int(t * 1000), img))
    }

    private func finish() {
        link?.invalidate(); link = nil
        let dir = Self.dir
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        for (i, (ms, img)) in frames.enumerated() {
            try? img.jpegData(compressionQuality: 0.8)?
                .write(to: dir.appendingPathComponent(String(format: "%@_%02d_%04dms.jpg", tag, i, ms)))
        }
        print("[AMR][flightrec] \(tag): \(frames.count) frames")
        frames = []
        if Self.live === self { Self.live = nil }
        if tag == "close" { exit(0) }   // run done: quit so the owner gets the phone back
    }
}
#endif
