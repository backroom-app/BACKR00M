import SwiftUI

@main
struct AppleMusicReplicaApp: App {
    init() {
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
        amrBootBeacon()
        AMRCommandCenter.shared.start()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

// MARK: - Remote dev loop (owner's phone is NOT on the Mac's network)
//
// devicectl needs Bonjour, and Bonjour does not traverse Tailscale — so the
// device cannot be reached for install OR for pulling logs. The Mac therefore
// serves the app over Tailscale HTTPS (`tailscale serve` + an `itms-services`
// manifest) and receives evidence back over the same channel. Two consequences
// that this section exists to handle:
//   1. no launch arguments survive an OTA install -> Debug is always armed;
//   2. traces must be PUSHED to the Mac (they cannot be pulled) -> amrPublish.

/// Base URL of the Mac's Tailscale endpoint. Dev-only plumbing, DEBUG-gated at
/// every call site.
let amrDevBase = "https://macbook-pro.tail03cfa5.ts.net"

/// Set from the Mac's `/cycle.txt` at launch (see amrFetchRemoteFlags). The app
/// cannot be pushed to over Tailscale, so it PULLS its instructions instead:
/// this is how the open/dismiss probe gets driven with nobody holding the
/// phone.
nonisolated(unsafe) var amrRemoteCycle = false

#if DEBUG
/// Remote command channel.
///
/// The app CANNOT be launched or driven from outside: `devicectl` is the only
/// remote launcher and it needs Bonjour, which Tailscale does not carry, and
/// iOS requires a physical tap to install or launch anything without MDM. So
/// instead of pushing to the phone, the phone POLLS. Opened once, it keeps the
/// screen awake and obeys whatever the Mac publishes in /cmd.txt — which is
/// what makes the loop hands-free from the moment it is running.
@MainActor
final class AMRCommandCenter: ObservableObject {
    static let shared = AMRCommandCenter()
    /// Bumped when the Mac orders a probe run; ContentView watches it.
    @Published var cycleRequest = 0
    private var lastSeen = ""
    private var started = false

    func start() {
        guard !started else { return }
        started = true
        // Polling is harmless on its own (one GET every few seconds, and only
        // while foreground — timers suspend in the background). What must NOT
        // be unconditional is keeping the screen awake: that only happens
        // while a probe run is actually being driven, see poll(). Leaving it
        // on permanently meant the phone never auto-locked in any Debug build.
        poll()
        Timer.scheduledTimer(withTimeInterval: 3, repeats: true) { _ in
            MainActor.assumeIsolated { AMRCommandCenter.shared.poll() }
        }
    }

    private func poll() {
        guard let u = URL(string: amrDevBase + "/cmd.txt?t=\(Int(Date().timeIntervalSince1970))") else { return }
        var req = URLRequest(url: u)
        req.cachePolicy = .reloadIgnoringLocalCacheData
        req.timeoutInterval = 8
        URLSession.shared.dataTask(with: req) { data, _, _ in
            let text = (data.flatMap { String(data: $0, encoding: .utf8) } ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return }
            Task { @MainActor in
                // Only act on a CHANGE, so one command does not repeat every
                // 3 seconds. Publish a new value (cycle-2, cycle-3...) to
                // order another run.
                guard text != self.lastSeen else { return }
                self.lastSeen = text
                amrPublish("cmd: \(text)\n", name: "cmdack.txt")
                if text.lowercased().contains("cycle") {
                    // A run needs the screen to stay on (the display link must
                    // keep ticking); released again when the run finishes.
                    UIApplication.shared.isIdleTimerDisabled = true
                    self.cycleRequest += 1
                }
            }
        }.resume()
    }
}

/// Dev-loop handshake, run once at launch:
///   * POST a boot beacon — the ONLY reliable way to tell which build is
///     actually installed. An OTA install whose version does not increase is
///     refused by iOS, often with nothing but a silent no-op, and the
///     symptom is exactly "I tapped Install and the app looks the same".
///   * pull `/cycle.txt` so the Mac can order a self-driven probe run.
func amrFetchRemoteFlags() {
    let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
    let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
    amrPublish("boot version=\(v) build=\(b) at \(Date())\n", name: "boot.txt")

    guard let u = URL(string: amrDevBase + "/cycle.txt") else { return }
    URLSession.shared.dataTask(with: u) { data, _, _ in
        let text = data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
        let on = text.lowercased().contains("cycle")
        amrRemoteCycle = on
    }.resume()
}
#else
func amrFetchRemoteFlags() {}
#endif

/// Best-effort POST of a trace to the Mac. Fire-and-forget: a failure must
/// never touch the transition being measured, and there are no retries (the
/// next flight re-sends the next trace anyway).
func amrPublish(_ text: String, name: String) {
    guard let url = URL(string: "\(amrDevBase)/upload?name=\(name)") else { return }
    var req = URLRequest(url: url)
    req.httpMethod = "POST"
    req.timeoutInterval = 20
    req.setValue("text/plain; charset=utf-8", forHTTPHeaderField: "Content-Type")
    req.httpBody = Data(text.utf8)
    URLSession.shared.dataTask(with: req).resume()
}

#if DEBUG
/// 3-finger triple tap anywhere → offer to install the build the Mac is
/// currently serving → the iOS install prompt, with NO browser involved.
/// (The Safari page stays as a fallback in case iOS declines to open
/// itms-services from inside an app.)
@MainActor
private final class AMRDevUpdater: NSObject {
    static let shared = AMRDevUpdater()
    var installed = false

    func install() {
        guard !installed else { return }
        guard let win = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first else { return }
        installed = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(fired))
        tap.numberOfTouchesRequired = 3
        tap.numberOfTapsRequired = 3
        tap.cancelsTouchesInView = false
        win.addGestureRecognizer(tap)
    }

    @objc private func fired() { Self.prompt() }

    private static func prompt() {
        guard let api = URL(string: amrDevBase + "/build.txt") else { return }
        URLSession.shared.dataTask(with: api) { data, _, _ in
            let info = data.flatMap { String(data: $0, encoding: .utf8) }?
                .trimmingCharacters(in: .whitespacesAndNewlines) ?? "unreachable"
            Task { @MainActor in present(info) }
        }.resume()
    }

    @MainActor
    private static func present(_ info: String) {
        guard let host = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow }).first,
              var top = host.rootViewController else { return }
        while let p = top.presentedViewController { top = p }
        let alert = UIAlertController(
            title: "Install from Mac",
            message: "Serving: \(info)",
            preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Install now", style: .default) { _ in
            guard let u = URL(string: "itms-services://?action=download-manifest&url="
                              + amrDevBase + "/manifest.plist") else { return }
            UIApplication.shared.open(u)
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        top.present(alert, animated: true)
    }
}

/// Install the updater as soon as a key window exists (the App's init runs
/// before any window is on screen).
@MainActor
func amrInstallDevUpdater() {
    func attempt(_ n: Int) {
        AMRDevUpdater.shared.install()
        if !AMRDevUpdater.shared.installed, n < 60 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { attempt(n + 1) }
        }
    }
    DispatchQueue.main.async { attempt(0) }
}
#else
@MainActor
func amrInstallDevUpdater() {}
#endif

/// WATCHDOG (-AMR-stall): dumps the MAIN THREAD's stack to tmp/amr-stall.txt
/// when the popup driver stops ticking for >200ms during a flight. The
/// dismissal intermittently loses 400-900ms of frames (whole collapse skipped:
/// glass freezes, chrome never re-shows, no overshoot). Frames alone can't say
/// WHERE that time goes; this can. Inert without -AMR-stall.
func amrInstallStallWatchdog() {
    #if DEBUG
    // ALWAYS armed in Debug. The owner's phone is remote from the Mac, so the
    // build arrives over Tailscale HTTPS via Safari/itms-services — and an OTA
    // install CANNOT pass launch arguments. Anything gated on `-AMR-stall` or
    // `-AMR-capture` would silently be dead in every build the owner actually
    // runs. Debug-only, so release is untouched.
    #else
    guard ProcessInfo.processInfo.arguments.contains("-AMR-stall") else { return }
    #endif
    let mainThread = pthread_self()
    signal(SIGUSR1) { _ in
        let text = "MAIN THREAD STALL\n" + Thread.callStackSymbols.joined(separator: "\n")
        try? text.write(toFile: NSTemporaryDirectory() + "amr-stall.txt",
                        atomically: true, encoding: .utf8)
        // Cannot be pulled back (devicectl is unreachable over Tailscale) —
        // push it.
        amrPublish(text, name: "stall.txt")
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

private func amrBootBeacon() {
    let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
    let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
    amrPublish("boot version=\(v) build=\(b) at \(Date())\n", name: "boot.txt")
}