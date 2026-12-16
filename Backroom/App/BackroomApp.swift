import os
import SwiftUI

@main
struct BackroomApp: App {
    @UIApplicationDelegateAdaptor(BackroomAppDelegate.self) private var appDelegate
    @State private var showOnboarding = FirstLaunchView.shouldShow
    @State private var tourAfterFirstLaunch = OnboardingView.shouldShow
    // Checked before ContentView exists, so no store has loaded a changed file yet.
    @State private var dataChanges: [AppDataRegistry.Change] = AppDataRegistry.changes()

    init() {
        LaunchProbe.mark("app init")
        TouchLog.begin()
        HandIcons.drawBackArrow()
        #if DEBUG
        FreezeLog.listenForHangReports()
        ScreenPictures.start()
        PrivateSymbol.logPresence()
        ScreenLaunch.start()
        #endif
        LibraryMirrors.start()
        // Animated covers ask the catalog only through an added web module (Web Catalog's ampGet).
        #if DEBUG
        SGSetCatalogFetch { path, done in
            Task { @MainActor in done(await ModuleRegistry.shared.ampGet(path)) }
        }
        SocialListening.start()
        #endif
        AppTips.configure()
        Lantern.start()
        Work.later(.utility) { await Covers.runBakeSelfTestIfFlagged() }
        Work.later(.utility) { await Covers.sweepMotionFiles() }
        Work.later(.utility) { _ = AlbumFactsStore.all() }
        // Artwork disk cache: AsyncImage (playlist mosaics, grids, rows)
        // re-downloaded every cold start because ArtworkView.fileCache is
        // memory-only. A shared 512 MB disk cache makes repeat views
        // instant with zero per-view code.
        URLCache.shared = URLCache(
            memoryCapacity: 128 * 1024 * 1024,
            diskCapacity: 512 * 1024 * 1024
        )
        // The search scope switcher is a plain SwiftUI segmented Picker, and
        // SwiftUI's .font modifier does not reach its labels — set on the
        // Picker or on the label Text, both are ignored. The control's title
        // font is therefore set once, here, and the size is measured rather
        // than guessed: the large control scales whatever it is given (a 20 pt
        // request drew a 18.7 pt cap height and an 111.7 pt wide catalog
        // label), so 15 pt is what lands on the trace's 14.0 pt cap and 83 pt
        // label.
        // 14.5, not 15: the control draws the label a little wider than the
        // trace (86.3 pt against 83.0 for the catalog label) while the cap height
        // was already 0.3 pt over, so the centre of the label is dead on and the
        // left/right edges drift outward. Scaling the type to the trace's ink
        // width fixes both ends at once; the centring looks after the position.
        //
        // Re-measured when a per-glyph report said our "L" came out a pixel short
        // and 2 px narrow. Size, not weight, is what moves a glyph's ink: .bold at
        // 14.5 grew every stem by 1–2 px (the L went 19 → 20 wide against the
        // trace's 19) while the cap height stayed put, so the weight is back to
        // .semibold. 15.0 is what puts the cap on the trace's 32 px, but the
        // control scales advances with the requested size and the label then runs
        // ~10 px wide (260 against 249), so the size is paired with negative
        // tracking. −0.25 pt per gap: at −0.45 the labels measured right (246 and
        // 138 against 249 and 137) but our glyphs are a pixel wider than the
        // trace's at this size, so the gaps closed and letters touched — the
        // glyphs came out as 5 merged blobs where the trace has 7 separate ones.
        // −0.25 keeps them separate and the labels within a few px.
        let switcherFont = UIFont.systemFont(ofSize: 15.0, weight: .semibold)
        // Labels sit 2 px low of where the trace has them, so they are raised
        // 2 device pixels (0.67 pt). baselineOffset is the only vertical control
        // the segmented control gives that moves the *labels* and not the
        // capsule — and the capsule is currently exactly on the trace (0 px).
        // (`UISegmentedControl` has no `setTitlePositionAdjustment`; the label
        // font itself is the only other thing that shifts them.)
        let switcherTitles: [NSAttributedString.Key: Any] = [
            .font: switcherFont, .baselineOffset: 2.0 / 3, .kern: -0.25,
        ]
        UISegmentedControl.appearance().setTitleTextAttributes(switcherTitles, for: .normal)
        UISegmentedControl.appearance().setTitleTextAttributes(switcherTitles, for: .selected)
        #if DEBUG
        // ROUND 45U: log the bleed-reference capture mode at launch, not just
        // when Now Playing appears — otherwise there is no way to tell whether
        // the DEVICECTL_CHILD_ env var actually reached the app until someone
        // is already holding a screenshot.
        //
        // stderr, not print(): stdout is block-buffered when it is a pipe, so
        // a one-line print() sits in a 4KB buffer and never reaches
        // `devicectl --console` until the process exits. stderr is unbuffered.
        FileHandle.standardError.write(Data(
            "[BD-BLEEDREF] launch: bleedReferenceFill=\(BackdropTuning.bleedReferenceFill)\n"
                .utf8))
        #endif

        // TEMP: capture our own crash reason, because devicectl can reach the
        // app container but NOT the system crash dir, and there is no
        // idevicecrashreport on this machine. Enabled with -AMR-crash.
        amrInstallCrashHandler()
        #if DEBUG
        // On-disk file listing for era/download diagnostics (TEMP, removed at
        // sign-off): writes the full Documents tree — paths only, no audio —
        // to tmp/amr-filelist.txt, the one path `devicectl device copy from`
        // can read without transferring the library. Always-on in Debug
        // because OTA-installed builds never carry launch arguments.
        Work.later(.background) { AMRFileListDump.run() }
        #endif
        #if DEBUG
        // Vitrine engine self-test: -vitrineSelfTest="Artist /// Album"
        // resolves the catalog's animated cover headlessly at launch and
        // reports to stderr (visible in `devicectl --console`). No playback,
        // no taps, no UI touched. Release-safe: inert without the argument.
        if LaunchHooks.enabled, let spec = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("-vitrineSelfTest=") }) {
            let query = String(spec.dropFirst("-vitrineSelfTest=".count))
            let parts = query.components(separatedBy: " /// ")
            if parts.count == 2 {
                let artist = parts[0], album = parts[1]
                let started = Date()
                SGMotionAlbumCover(artist, album, SGMotionShape.tall, 700) { file in
                    let ms = Int(Date().timeIntervalSince(started) * 1000)
                    var detail = "nil"
                    if let file {
                        let bytes = (try? FileManager.default.attributesOfItem(atPath: file.path)[.size] as? NSNumber)?.intValue ?? -1
                        detail = "\(file.lastPathComponent) \(bytes) bytes"
                    }
                    FileHandle.standardError.write(Data("[VITRINE-SELFTEST] '\(artist)' / '\(album)' -> \(detail) in \(ms)ms\n".utf8))
                }
            }
        }
        #endif
        #if DEBUG
        // Remote autoplay: -vitrinePlay="search terms" searches the catalog
        // headlessly, plays the first song row, and reports to stderr.
        // (devicectl can launch with arguments but cannot tap the screen.)
        // Release-safe: inert without the argument.
        if LaunchHooks.enabled, let spec = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("-vitrinePlay=") }) {
            let query = String(spec.dropFirst("-vitrinePlay=".count))
            Task { @MainActor in
                let backend = MusicBackend.shared
                backend.search.search(query)
                let firstSong = Task { @MainActor () -> MediaItem? in
                    let songs = backend.search.$rows.compactMap { rows in
                        rows.lazy.compactMap { row -> MediaItem? in
                            if case .song(let t) = row { return t }
                            return nil
                        }.first
                    }
                    for await song in songs.values { return song }
                    return nil
                }
                let track = await Work.value(of: firstSong, within: .seconds(30)) ?? nil
                firstSong.cancel()
                guard let track else {
                    FileHandle.standardError.write(Data("[VITRINE-PLAY] no song row for '\(query)'\n".utf8))
                    return
                }
                // Warm lyrics so the fullscreen overlay has lines ready.
                await LyricsService.prefetch([track])
                do {
                    try await backend.player.play(track)
                    FileHandle.standardError.write(Data("[VITRINE-PLAY] playing '\(track.title)' — '\(track.artistName)'\n".utf8))
                } catch {
                    FileHandle.standardError.write(Data("[VITRINE-PLAY] play failed: \(error)\n".utf8))
                }
            }
        }
        #endif

        #if DEBUG
        // `-probeSuggestions "music"`: read the catalog API's suggestions once at launch
        // and report where the bearer token came from and what came back. The
        // token route is a scrape (page → 3.3 MB bundle → JWT), so being able to
        // see whether *this* device can walk it matters more than the terms.
        if let term = UserDefaults.standard.string(forKey: "probeSuggestions") {
            Task { @MainActor in
                let started = Date()
                let terms = await AppleSearchSuggestions.shared.suggestions(for: term)
                let elapsed = Int(Date().timeIntervalSince(started) * 1000)
                let line = "[SUGGEST] \(term): \(terms.count) terms \(terms) in \(elapsed)ms\n"
                FileHandle.standardError.write(Data(line.utf8))
            }
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            app.modifier(TestRunScreen())
                .background(LastTouch.Probe())
                .onOpenURL { url in
                    if TrackerRecipeInbox.shared.open(url) { return }
                    #if DEBUG
                    if SocialLinkOpener.shared.open(url) { return }
                    #endif
                    guard CreateService.isCallback(url) else { return }
                    AppRouter.shared.tab = .create
                    CreateService.shared.handleCallback(url)
                }
        }
    }

    @ViewBuilder private var app: some View {
            // Menu-slider rendering lab for the MenuLabUITests suite (see
            // MenuLabView). Release-safe: inert without the argument.
            if LaunchHooks.argument("-AMR-menu-lab") {
                MenuLabView()
            } else if !dataChanges.isEmpty {
                // A data file changed while the app was closed: ask before anything loads it.
                Color.black.ignoresSafeArea()
                    .alert("Are you sure?", isPresented: .constant(true)) {
                        Button("Yes") {
                            AppDataRegistry.snapshot()
                            dataChanges = []
                        }
                        Button("Undo", role: .cancel) {
                            dataChanges.forEach { AppDataRegistry.revert($0.name) }
                            FileDefaults.shared.reload()
                            dataChanges = []
                        }
                    }
            } else {
                ContentView()
                    .preferredColorScheme(.dark)
                    .emptiedFolderAlert()
                    .duplicateOffer()
                    .moduleServersAsk()
                    .fullScreenCover(isPresented: $showOnboarding, onDismiss: {
                        guard tourAfterFirstLaunch else { return }
                        TourController.shared.start()
                    }) {
                        FirstLaunchView { showOnboarding = false }
                            .coversBars()
                    }
                    .task {
                        guard !AppDataRegistry.hasManifest else { return }
                        await Work.background(.medium) { AppDataRegistry.snapshot() }
                    }
                    .task { await LyricsService.setAsideOldAppCopies() }
                    .task {
                        guard TourController.forcedAtLaunch, !showOnboarding else { return }
                        try? await Task.sleep(for: .seconds(2))
                        TourController.shared.start()
                    }
                    #if DEBUG
                    .background(TouchLogProbe())
                    #endif
            }
    }
}

/// Unit tests run inside the app on the phone; while they do, the whole
/// screen is red so it's clear the app isn't usable.
private struct TestRunScreen: ViewModifier {
    private static let active = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

    func body(content: Content) -> some View {
        content.overlay {
            if Self.active {
                ZStack {
                    Color.red
                    Text("Running tests")
                        .font(.title.weight(.bold))
                        .foregroundStyle(.white)
                }
                .ignoresSafeArea()
            }
        }
    }
}

// MARK: - TEMP crash capture (removed at sign-off)

nonisolated(unsafe) private var amrCrashPaths: [String] = []

private func amrWriteCrash(_ text: String) {
    for path in amrCrashPaths {
        try? text.write(toFile: path, atomically: true, encoding: .utf8)
    }
}

func amrInstallCrashHandler() {
    #if DEBUG
    let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    amrCrashPaths = [NSTemporaryDirectory() + "amr-crash.txt", docs.appendingPathComponent("amr-crash.txt").path]

    NSSetUncaughtExceptionHandler { ex in
        amrWriteCrash("NSEXCEPTION \(BuildStamp.text) \(Date())\n\(ex.name.rawValue): \(ex.reason ?? "<no reason>")\n"
            + ex.callStackSymbols.joined(separator: "\n"))
    }

    let handler: @convention(c) (Int32) -> Void = { sig in
        amrWriteCrash("SIGNAL \(sig) \(BuildStamp.text) \(Date())\n" + Thread.callStackSymbols.joined(separator: "\n"))
        signal(sig, SIG_DFL)
        raise(sig)
    }
    for sig in [SIGTRAP, SIGABRT, SIGSEGV, SIGBUS, SIGILL, SIGFPE] {
        signal(sig, handler)
    }
    #endif
}

#if DEBUG
/// TEMP diagnostic (removed at sign-off): dumps the full Documents file tree
/// to `tmp/amr-filelist.txt` so the Mac can read an exact on-device listing
/// via `xcrun devicectl device copy from` (appDataContainer, music.replica)
/// without transferring any audio. The list is written after launch; the
/// Mac reads it once the app has had a few seconds to run.
enum AMRFileListDump {
    static func run() {
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return }
        let fm = FileManager.default
        var lines: [String] = []
        var total = 0
        let version = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        let short = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let latestSetting = FileDefaults.shared.bool(forKey: "AMRModDownloadLatestVersion")
        lines.append("APP v\(short) build \(version) AMRModDownloadLatestVersion=\(latestSetting)")
        let artistNames = ((try? fm.contentsOfDirectory(atPath: docs.path)) ?? []).sorted()
        for artist in artistNames where !artist.hasPrefix(".") {
            let aDir = docs.appendingPathComponent(artist, isDirectory: true)
            var isDir: ObjCBool = false
            guard fm.fileExists(atPath: aDir.path, isDirectory: &isDir), isDir.boolValue else { continue }
            let albumNames = ((try? fm.contentsOfDirectory(atPath: aDir.path)) ?? []).sorted()
            for album in albumNames where !album.hasPrefix(".") {
                let alDir = aDir.appendingPathComponent(album, isDirectory: true)
                var isDir2: ObjCBool = false
                guard fm.fileExists(atPath: alDir.path, isDirectory: &isDir2), isDir2.boolValue else { continue }
                let files = ((try? fm.contentsOfDirectory(atPath: alDir.path)) ?? []).sorted()
                let audio = files.filter { !$0.hasPrefix(".") }
                lines.append("[\(artist) / \(album)] count=\(audio.count)")
                for f in audio { lines.append("\(artist)\t\(album)\t\(f)") }
                total += audio.count
            }
        }
        // Files directly in Documents (Library Database.json, overrides, …).
        let docFiles = ((try? fm.contentsOfDirectory(atPath: docs.path)) ?? []).filter { !$0.hasPrefix(".") }
        let stray = docFiles.filter { name in
            var isDir: ObjCBool = false
            return !(fm.fileExists(atPath: docs.appendingPathComponent(name).path, isDirectory: &isDir) && isDir.boolValue)
        }
        lines.append("[Documents root files]")
        lines.append(contentsOf: stray.sorted().map { "ROOT\t" + $0 })
        let text = "TOTAL_AUDIO_FILES=\(total)\n" + lines.joined(separator: "\n") + "\n"
        let dest = NSTemporaryDirectory() + "amr-filelist.txt"
        try? text.write(toFile: dest, atomically: true, encoding: .utf8)
        FileHandle.standardError.write(Data("[AMR-FILELIST] wrote \(total) audio files to \(dest)\n".utf8))
    }
}
#endif

/// Debug launch timing: ms since the PROCESS started (not since init), plus a
/// main-thread stall watchdog when AMR_STALLS is set. Release: no-ops.
enum LaunchProbe {
    static let signposter = OSSignposter(subsystem: "backroom", category: .pointsOfInterest)
    #if DEBUG
    private static let processStart: Double = {
        var info = kinfo_proc(); var size = MemoryLayout<kinfo_proc>.stride
        var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()]
        sysctl(&mib, 4, &info, &size, nil, 0)
        let t = info.kp_proc.p_starttime
        return Double(t.tv_sec) + Double(t.tv_usec) / 1e6
    }()
    nonisolated(unsafe) private static var seen = Set<String>()
    private static let watchdog: Void = {
        // AMR_STALLS=25 reports blocks over 25ms; "1" (or any value under 10) keeps 120ms.
        let console = ProcessInfo.processInfo.environment["AMR_STALLS"].map { raw in
            (Double(raw).flatMap { $0 >= 10 ? $0 : nil } ?? 120) / 1000
        }
        let limit = min(console ?? FreezeLog.limit, FreezeLog.limit)
        HangStack.install()
        Work.watchMainThread(limit: limit, interval: limit < 0.05 ? 0.005 : 0.05, hangAfter: FreezeLog.limit, onHang: { FreezeLog.frozen() }) { lagMs in
            if let console, Double(lagMs) > console * 1000 {
                debugLog("[AMR][stall] main blocked %dms at +%dms", lagMs, sinceStart())
            }
            FreezeLog.thawed(after: lagMs)
        }
    }()
    private static func sinceStart() -> Int { Int((Date().timeIntervalSince1970 - processStart) * 1000) }
    /// Logs the first time each milestone is reached.
    static func mark(_ milestone: String) {
        _ = watchdog
        guard !seen.contains(milestone) else { return }
        seen.insert(milestone)
        debugLog("[AMR][launch] %@ at +%dms", milestone, sinceStart())
    }
    #else
    @inline(__always) static func mark(_ milestone: String) {}
    #endif
}

/// `[AMR][timing]` console lines (tap -> audible, search laps, album facts).
/// DEBUG only: in Release the message is never even built.
@inline(__always) func amrTimingLog(_ line: @autoclosure () -> String) {
    #if DEBUG
    let text = line()
    debugLog("[AMR][timing] %@", text)
    TouchLog.log("timing \(text)")
    #endif
}

#if DEBUG
enum HangStack {
    nonisolated(unsafe) private static var main: pthread_t?
    nonisolated(unsafe) private static let frames = UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(capacity: 128)
    nonisolated(unsafe) private static var taken: Int32 = 0
    private static let landed = Work.Latch()

    static func install() {
        main = pthread_self()
        _ = frames
        _ = landed
        signal(SIGUSR1) { _ in
            HangStack.taken = backtrace(HangStack.frames, 128)
            HangStack.landed.signal()
        }
    }

    static func capture() -> [String] {
        guard let main else { return [] }
        while landed.take() {}
        pthread_kill(main, SIGUSR1)
        guard landed.wait(seconds: 1) else { return [] }
        let count = taken
        guard count > 0, let symbols = backtrace_symbols(frames, count) else { return [] }
        defer { free(symbols) }
        return (0..<Int(count)).compactMap { symbols[$0].map { String(cString: $0) } }
    }
}
#endif
