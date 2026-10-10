import SwiftUI

@main
struct AppleMusicReplicaApp: App {
    init() {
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
        // request drew a 18.7 pt cap height and an 111.7 pt wide "Apple
        // Music"), so 15 pt is what lands on the trace's 14.0 pt cap and 83 pt
        // label.
        // 14.5, not 15: the control draws the label a little wider than the
        // trace (86.3 pt against 83.0 for "Apple Music") while the cap height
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

        // TEMP: capture our own crash reason, because devicectl can reach the
        // app container but NOT the system crash dir, and there is no
        // idevicecrashreport on this machine. Enabled with -AMR-crash.
        amrInstallCrashHandler()
        amrInstallStallWatchdog()

        #if DEBUG
        // `-probeSuggestions "music"`: read Apple's suggestions once at launch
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
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

/// WATCHDOG (-AMR-stall): dumps the MAIN THREAD's stack to tmp/amr-stall.txt
/// when the popup driver stops ticking for >200ms during a flight. The
/// dismissal intermittently loses 400-900ms of frames (whole collapse skipped:
/// glass freezes, chrome never re-shows, no overshoot). Frames alone can't say
/// WHERE that time goes; this can. Inert without -AMR-stall.
func amrInstallStallWatchdog() {
    guard ProcessInfo.processInfo.arguments.contains("-AMR-stall") else { return }
    let mainThread = pthread_self()
    signal(SIGUSR1) { _ in
        let text = "MAIN THREAD STALL\n" + Thread.callStackSymbols.joined(separator: "\n")
        try? text.write(toFile: NSTemporaryDirectory() + "amr-stall.txt",
                        atomically: true, encoding: .utf8)
    }
    let t = Thread {
        while true {
            Thread.sleep(forTimeInterval: 0.05)
            guard amrFlightActive else { continue }
            let last = amrLastTickTime
            guard last > 0 else { continue }
            if CACurrentMediaTime() - last > 0.20 {
                // One shot per flight: don't spam the dump.
                amrFlightActive = false
                pthread_kill(mainThread, SIGUSR1)
            }
        }
    }
    t.name = "amr.stall.watchdog"
    t.stackSize = 1 << 20
    t.start()
}

// MARK: - TEMP crash capture (removed at sign-off)

/// Writes the crash backtrace into the app container's tmp, which is the one
/// place `devicectl device copy from` can read. Inert without -AMR-crash.
func amrInstallCrashHandler() {
    guard ProcessInfo.processInfo.arguments.contains("-AMR-crash") else { return }

    NSSetUncaughtExceptionHandler { ex in
        let text = "NSEXCEPTION \(ex.name.rawValue): \(ex.reason ?? "<no reason>")\n"
            + ex.callStackSymbols.joined(separator: "\n")
        try? text.write(toFile: NSTemporaryDirectory() + "amr-crash.txt",
                        atomically: true, encoding: .utf8)
    }

    let handler: @convention(c) (Int32) -> Void = { sig in
        let text = "SIGNAL \(sig)\n" + Thread.callStackSymbols.joined(separator: "\n")
        try? text.write(toFile: NSTemporaryDirectory() + "amr-crash.txt",
                        atomically: true, encoding: .utf8)
        signal(sig, SIG_DFL)
        raise(sig)
    }
    for sig in [SIGTRAP, SIGABRT, SIGSEGV, SIGBUS, SIGILL, SIGFPE] {
        signal(sig, handler)
    }
}