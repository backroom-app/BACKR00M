BUILD BRIEF: Q2 step 2. One picture per named screen on the Screens job.

Code facts below were read at commit 6dd9b6ce. Check each line number again before you edit; the file may have moved.

0. FILES TO KNOW BEFORE YOU EDIT
- CLAUDE.md (the rules table) and TODO.md.
- .github/workflows/screens.yml. Today it builds Debug for the simulator, installs, launches once and takes ONE `simctl io screenshot` in the step "Launch and take one picture" (lines 76-88). That picture shows the terms screen. The matrix has macos-15-intel with Xcode 26.3 (the baseline; the arm macos-15 image often gave no runner) and macos-26 with the newest Xcode (`early: true`, continue-on-error), lines 15-24. The job's own limit is 75 minutes (:25).
- Backroom/Debug/LaunchHooks.swift:52-81 (`argument`, `homePage`, `tab`).
- Backroom/Views/Onboarding/OnboardingView.swift:377-412 (FirstLaunchView and TermsGate).
- Backroom/App/BackroomApp.swift:1-30 (init), 86-92 (the stderr pattern) and 198-242 (the root view).
- Backroom/Views/Library/LibraryView.swift:207, 233, 241-263, 297, 335-339.
- Backroom/Views/Social/SocialView.swift:1-48 (SocialInboxState, SocialView).
- Backroom/Views/Onboarding/Tips.swift:219-230 (AppTips.configure).
- Backroom/Debug/FrameHitchMeter.swift:55-57 (how this repo adds a CADisplayLink).
- Backroom/Debug/ScreenFacts.swift and ScreenFacts+Current.swift (`presentedOnTop`, `top`, `shown`, `summary`).
- Backroom/Views/Shared/Toast.swift:73-82 and Backroom/Views/Onboarding/Tour.swift:170-180 (the two windows the app draws outside the key window).
- Backroom/Core/Library/HomePage.swift and Backroom/Core/Shared/FavoriteSymbol.swift.
- scripts/amr-env-debug-only.sh and scripts/tests/amr-env-debug-only.test.sh with its good/ and bad/ fixtures.
- scripts/stamp-build.sh, and project.yml:51-56 (it runs stamp-build.sh after every build).

1. GOAL
The owner cannot read code. They judge every restructuring by before and after pictures. Make the Screens job upload one picture per NAMED screen past the terms screen.

Hard requirements:
- One file names the screens.
- No fixed waits anywhere: no sleep, Timer, asyncAfter or sleep-poll loop in the app, the scripts or the job. Readiness is an event. A deadline may exist only as a failure bound: when it passes, the screen fails by name; nothing goes on because time passed.
- Hooks exist only in Debug builds.
- The same commit gives the same pictures twice, and every run of the job proves it.
- Nothing looks different in Release, or in Debug without the new argument.
- No code comments, in Swift, Python or shell.
- Logic that needs only Foundation lives in Backroom/Core and has swift-testing tests that run on Linux.

Accepted on purpose: the Core screen list, the settle rule, the mark-shown rule and the two line writers compile into Release as unused code. They read no argument, environment or file. The only hook (the argument read) sits inside LaunchHooks' `#if DEBUG`, and `.screenMark` returns its view unchanged in Release.

2. DESIGN IN ONE PARAGRAPH
The job gets the screen list by compiling the Core list file (with the two Core files it needs) with swiftc and printing its cases. For each name it uninstalls and installs the app (a fresh container), resets the simulator Keychain, launches with `-AMR-screen <name>`, and reads the app's console until the app writes `SCREEN-READY <name> top=<pt> scale=<x>` or `SCREEN-FAIL ...`. Every step of one screen, from its uninstall to its terminate, runs against ONE absolute deadline (90 s from the screen's first command); passing it fails that screen by name and the next screen is tried. After READY it takes screenshots until two in a row are equal, records the app's open internet sockets, and terminates the app. Inside the app the argument does only two kinds of thing: it sets the state the app starts in (Library home page, the Settings push, terms shown only for the terms screen, tips hidden), and, for a screen reached in two steps, it runs one public call once the first screen is shown. A Debug display-tick loop feeds a pure Core rule one tick at a time; the rule says ready only after two still ticks in a row with the screen's marker shown, its data condition met, nothing presented or drawn on top, and no Core Animation animation attached. The app writes its lines to stderr. The whole list runs twice in every job, and the job fails unless pass 2 equals pass 1 outside the status bar rows.

3. FIRST SCREENS
The first list, in this order: terms, library-empty, social, settings, inbox.

Every screen was read for two things before it joined. Both reads are a line of the ADDING A SCREEN checklist (section 12).

3.1 Network read. A screen may not draw anything that asks the network when signed out with an empty container: ArtistPhotoView, an ArtworkView with a remote address, AlbumFactsStore, SearchService, CreateService calls, AvatarImage with a path.
- terms: TermsGate draws OnboardingBackdrop(animated: false) and LegalAgreementText (OnboardingView.swift:398-412). No network.
- library-empty: the empty hint (LibraryView.swift:338-339, `emptyAlbumsHint` from :381) is an icon, two texts and three buttons (Import Audio, Import Library, New Playlist; :395-409). No network.
- social: SocialFeed (SocialView.swift:175-224). Its rows draw SocialCover, a gradient rectangle (SocialSample.swift:302-313), and SocialAvatar, which is AvatarImage with `person.avatarPath` (SocialSample.swift:291-300). Every sample person has `avatarPath = nil` (SocialSample.swift:13), and AvatarPicture.load returns nil at once for a nil path (AvatarImage.swift, `guard let path`). `loadLive` returns at once when `account.socialUserID` is nil (SocialView.swift:209-211), so its `Date()` (:214) never runs. The top bar's profile button reads OwnAvatar, whose `refresh` returns at once when signed out (Backend/Create/OwnAvatar.swift:27-33). No network.
- inbox: SocialInbox (Views/Social/SocialInbox.swift:4-31) draws SocialRecapCard (:121-150) and SocialReactionRow (:152-176): SocialCover, SocialAvatar with nil paths, and fixed text ("Sunday · Nov 23–29", SocialSample.swift:272). No network.
- settings: BackendSettingsView's account card loads the profile, storage and photo only when `service.socialUserID` is set (BackendSettingsView.swift:379-389). The footer is the build stamp (:54), pinned in section 7. No network.
- Left out for this reason: social-school. SocialSchoolPage (Views/Social/SocialProfile.swift:633) lists SocialSchoolArtistRow (:740), which draws ArtistPhotoView (:753). ArtistPhotoView's task asks ArtistPhotos.photo and ArtistPhotos.finds (Views/Artist/ArtistPhotoView.swift:26-29) for real artist names, so Apple answers with real photos at a time the app does not control.

3.2 Sleep-loader read. A screen whose content waits on a sleep-driven loader stays out of the list until that sleep becomes an event. The known ones:
- ArtworkView's 200 ms file-cover poll (Views/Shared/ArtworkView.swift:273), its 500 ms × attempt remote retries (:301) and the 400 ms retry in `uiImage(from:)` (:334). No listed screen draws an ArtworkView.
- ContentView's 50 ms Now Playing mount wait (App/ContentView.swift:235) and 1.5 s bar-art retry (:279). Both run only while a track is loaded; no listed screen plays anything. The 2 s and 6 s backstops (:472) run only when Now Playing closes.
- BackroomApp's 100 ms search poll (:142) runs only with `-vitrinePlay=`; its 2 s tour wait (:235) runs only when `TourController.forcedAtLaunch`. Neither is set.
- RadioView's 600 ms re-tally (Views/Stats/RadioView.swift:269-271). This drops stats from the first list. The sleep runs when a second run of the summary task (:241-243, keyed on `history.statsRevision`) starts after a first run already set `talliedWindow` (:282). On a fresh container `statsRevision` changes once, when the history file lands (PlayHistoryStore.swift:65-79, `publish` always adds 1, even for an empty file). Stats would be the start tab, so RadioView's first run can start before the file lands. If that first run finishes its tally before SwiftUI restarts the task for the new revision, the second run sleeps 600 ms and tallies again, after the settle rule may already have said ready. The code does not prove that order cannot happen, so stats stays out until that sleep becomes an event (its own bug-fix unit with a red test).

3.3 Left out for other causes:
- Queue: "App size" and "Free on iPhone" change between runs (Views/QueueTab/QueueTabView.swift:58-60).
- Create signed out: an ArtMarquee TimelineView runs (Views/Create/CreateView.swift:318).
- Trackers: needs the network.
- Search: the caret blinks, and results need the network.
- Settings › Debug: it hangs on the owner's phone (TODO.md, Corners).
- Onboarding pages: the mesh backdrop moves.
- Library screens with music and covers: wait for section 9 (C7) and for ArtworkView's file poll to become an event.

4. THE SCREEN LIST: Backroom/Core/Support/NamedScreen.swift (new)
It imports Foundation only. The only other Core type it names is `HomePage`, so `swiftc NamedScreen.swift Core/Library/HomePage.swift Core/Shared/FavoriteSymbol.swift main.swift` builds it (HomePage.swift calls `FavoriteSymbol.state` at :32 and needs nothing else). Every new type below lives in this one file.

`enum NamedScreen: String, CaseIterable, Sendable`, cases in this order:
- `terms`
- `libraryEmpty = "library-empty"`
- `social`
- `settings`
- `inbox`

The raw value is the picture's file name. Each property is an exhaustive switch with no default:
- `homePage: HomePage?`: `.library` or `.social`, nil for terms. This is D11's first branch: HomePage.swift does not compile alone, but it compiles with FavoriteSymbol.swift, a three-line Foundation-free enum, so the type holds the rule and no string is needed. LaunchHooks maps it to the text LibraryView already matches (section 5).
- `pushesSettings: Bool`: true only for settings.
- `route: ScreenRoute`.
- `condition: ScreenCondition`.
- `expectsCover: Bool`: true only for terms (the terms gate is a fullScreenCover).

The types:
- `enum ScreenMark: String, CaseIterable, Sendable { case terms, libraryHome, social, settings, inbox }`. From C4 on, a case is added in the same commit as its marker (section 11 says how C1 to C3 stay green).
- `static func isShown(frame: CGRect, in bounds: CGRect) -> Bool` on ScreenMark: true when `frame` contains the centre of `bounds`. The marker (section 5) calls it; it is pure so it is tested on Linux. CGRect comes from Foundation on Linux and iOS.
- `enum ScreenAction: Sendable { case openInbox }`.
- `enum ScreenRoute: Sendable { case direct(ScreenMark); case via(start: ScreenMark, action: ScreenAction, mark: ScreenMark) }`. terms is `.direct(.terms)`, library-empty `.direct(.libraryHome)`, social `.direct(.social)`, settings `.direct(.settings)`, inbox `.via(start: .social, action: .openInbox, mark: .inbox)`. An action without a start mark, or two marks without an action, cannot be written.
- `enum ScreenCondition: Sendable { case none, libraryEmpty }`. `.library(albums: Int)` comes with C7.
- `static func requested(in arguments: [String], flag: String) -> NamedScreen?`: nil when the flag is absent, its value is missing or the name is unknown. The flag is a parameter because scripts/amr-env-debug-only.sh scans all of Backroom, Core included, so Core holds no `-AMR-` literal.
- `struct ScreenSettle`, a pure rule built from a route, an `expectsCover` flag and a tick limit (`ScreenSettle(screen)` takes them from a NamedScreen with the limit 1200; tests may pass any route and limit). It is fed one `ScreenSettle.Tick` per display tick (Tick is nested, so the app module gains no top-level `Tick`):
  - `marks: Set<ScreenMark>`, the marks shown now;
  - `conditionMet: Bool`;
  - `animating: String?`, the first layer class and animation key found ("_UITabBarGlass/opacity"), nil when nothing animates;
  - `covered: String?`, what is presented or drawn on top (section 6), nil when nothing is;
  - `fingerprint: Int`;
  - `changed: String?`, the first fingerprint part that differed from the tick before ("CALayer/backgroundColor"), nil when none did. It is used only for the fail reason; stillness is decided by `fingerprint`.
  It answers:
  - `.act(ScreenAction)` on the first tick where a `.via` route's start mark is shown; it answers this once, then resets its still count.
  - `.ready` on the second tick in a row that is still. A tick is still when the target mark is shown, the condition is met, `animating` is nil, `covered` is nil (or not nil, for a screen that expects its cover), and the fingerprint equals the previous tick's. The first still tick proves nothing changed since the tick before; the second proves one more frame was presented after it. This is a count of display events, not a time. It answers `.ready` once and never again.
  - `.fail(reason)` when the limit passes. The reason comes from the ticks seen, in this order: "covered by <covered>"; "start never shown" (a `.via` route whose start mark was never shown); "never shown" (the target mark); "condition never met"; "never still (animating <animating>)" or "never still (changed <changed>)", from the last tick that was not still. The limit is a failure bound in ticks and never decides when a picture is taken.
  - `.wait` otherwise.
- `static func readyLine(name: String, top: Double, scale: Double) -> String` and `static func failLine(name: String, reason: String, facts: String) -> String`, the only writers of `SCREEN-READY <name> top=<pt> scale=<x>` and `SCREEN-FAIL <name> <reason> <facts>`. Doubles print with Swift's own text (62 prints as "62.0"); the parser reads either form. Core has no parser. The host driver is the only parser (section 8).

What stops a wrong entry:
- The compiler. Raw values must be unique, every switch is exhaustive, and the app's Debug switch over ScreenAction in ScreenLaunch.swift has no default, so a new action without code fails the app build on the Mac.
- Tests/BackroomCoreTests/NamedScreenTests.swift (`struct NamedScreenTests`), run on Linux by scripts/core-package.sh (scripts/gate/portable.txt:318). It checks:
  - every raw value matches `[a-z0-9-]+`;
  - terms comes first and is the only screen with `expectsCover`;
  - every non-nil `homePage` is in `HomePage.shown` (the Linux test build is Debug, where `shown` holds library and social; HomePage.swift:4-8);
  - `requested`: absent flag, flag without value, unknown name, a known name;
  - `ScreenMark.isShown`: a frame holding the centre, a frame one point off it, a page moved off by one screen width;
  - every ScreenSettle edge: an animation resets the still count; one still tick is not ready, two are; a fingerprint change resets; an unmet condition blocks; a cover blocks a screen that expects none and is required by terms; `.act` comes once, only for `.via`, and resets the count; there is never a second `.ready`; each fail reason at the limit, including "start never shown" and the `animating` and `changed` details in "never still";
  - readyLine and failLine give the exact text the host parser expects (the same strings the C2 test feeds to take.py).
  Add one scripts/mutations.tsv row (file, original, replacement, suite, why) for each ScreenSettle and isShown edge test. scripts/mutations-rows.sh (gate) checks the rows still match the file.
- scripts/tests/screen-marks.test.sh, listed in scripts/gate/portable.txt, born in C4. It fails unless each ScreenMark case appears exactly once as `.screenMark(.<case>` under Backroom/Views, and names any mark that is duplicated, missing or misspelled. It also fails when `NamedScreen.requested(` is called in any Swift file under Backroom/ other than Backroom/Debug/LaunchHooks.swift (Tests/ and docs/ are outside the scan).
- The Mac job. A screen that never settles writes SCREEN-FAIL with its reason, and the job fails and names it.

5. HOW EACH SCREEN IS REACHED (no taps)
- LaunchHooks gets `static var screen: NamedScreen?`. Inside its own `#if DEBUG` it returns `NamedScreen.requested(in: ProcessInfo.processInfo.arguments, flag: "-AMR-screen")`; in Release it returns nil. This is the shape of `homePage` and `tab` (LaunchHooks.swift:60-81). `homePage` returns `screen?.homePage.map { "\($0)" }` before its environment read, when it is not nil.
- Every listed screen is on the Library tab, which is AppRouter's default (`LaunchHooks.tab ?? .library`, Views/Onboarding/Tour.swift:13). No tab property is needed yet. The first screen on another tab adds `tab` to NamedScreen through a Core mirror of AppTab (App/ContentView.swift:6-21), mapped in LaunchHooks.tab.
- Terms: `FirstLaunchView.shouldShow` (OnboardingView.swift:378-380) gets a first line, `if let screen = LaunchHooks.screen { return screen == .terms }`. It needs no `#if`, because the value is nil in Release, and the line holds no hook literal. BackroomApp reads `shouldShow` once for `showOnboarding` (BackroomApp.swift:6). A fresh install shows TermsGate. Every other screen shows no cover. The guided tour starts only from the cover's onDismiss (BackroomApp.swift:222-225), so it never starts.
- Library empty and Social: start state through `homePage` (LibraryView.swift:207).
- Library empty's condition `.libraryEmpty` is `MediaLibrary.shared.isFullyLoaded && MediaLibrary.shared.albums.isEmpty` (Backend/Library/MediaLibrary.swift:93, 119, 210), the same test as LibraryView.swift:338. It is read on each display tick.
- Settings: LibraryView.swift:233 becomes `@State private var showSettings = LaunchHooks.screen?.pushesSettings ?? false`, so `navigationDestination(isPresented:)` (:297) pushes BackendSettingsView at the first appearance. Unproven; see section 14.
- Inbox: start on Social. When the settle rule answers `.act(.openInbox)`, ScreenLaunch calls `SocialInboxState.shared.set(true, animated: false)` (SocialView.swift:14-23). The start state alone cannot open it: `onChange(of: libraryPage, initial: true)` calls `SocialInboxState.shared.close()` (LibraryView.swift:258-263).
- Tips: in AppTips.configure's existing `#if DEBUG` block (Tips.swift:222-226), call `Tips.hideAllTipsForTesting()` when `LaunchHooks.screen != nil`, before `Tips.configure` (:227). A tip can become its own named screen later.
- Deep links are not used: `.onOpenURL` handles only social links and the sign-in callback.

Marker: Backroom/Views/Shared/ScreenMark.swift, `func screenMark(_ mark: ScreenMark) -> some View`.
- In Release it returns the view unchanged.
- In Debug it uses onAppear, onDisappear and `onGeometryChange(for: CGRect.self) { $0.frame(in: .global) }`. The transform reads only the proxy: in the iOS 26 SDK it is a `@Sendable` closure off the main actor, so it must not touch UIApplication or a window. The action (main actor) passes the rect to ScreenLaunch, which reads the key window's bounds and decides with `ScreenMark.isShown(frame:in:)`. SwipePager moves off-screen pages out by offset, so this tells the shown page from its neighbour. onDisappear reports the mark gone.
- It holds no numbers, so it adds nothing to Design.swift.

Marks, one place each:
- `.terms` on TermsGate's ZStack (OnboardingView.swift:402).
- `.libraryHome` on `libraryScroll` only (LibraryView.swift:335). The empty hint sits inside it, so it gets no mark of its own.
- `.social` on SocialFeed and `.inbox` on SocialInbox, where SocialView's pager builds them (SocialView.swift:37-41).
- `.settings` on BackendSettingsView's Form (BackendSettingsView.swift:30).

6. READINESS EVENT
Backroom/Debug/ScreenLaunch.swift is wrapped in `#if DEBUG` from its first line to its last. BackroomApp.init's existing `#if DEBUG` block (BackroomApp.swift:15-19) calls `ScreenLaunch.start()`, which does nothing without the argument. When the argument is present:
1. It builds a ScreenSettle for the screen and adds a CADisplayLink to the main run loop, as FrameHitchMeter.swift:55-56 does. Display ticks are vsync events, not a timer, so the swiftlint rules no_timer, no_task_sleep and no_delayed_call stay satisfied.
2. On each tick it builds one `ScreenSettle.Tick` from every visible window of the key window's scene (`windowScene.windows.filter { !$0.isHidden }`), not the key window alone: the toast is a ToastWindow at `.alert` level (Toast.swift:73-82) and the tour a UIWindow at `.alert + 1` (Tour.swift:175-176), both outside the key window's tree.
   - `marks`, from the ScreenMark reports;
   - `conditionMet`, from the screen's condition;
   - `animating`: the first layer (in any of those windows) with non-empty `animationKeys()`, as "<layer class>/<first key>", else nil;
   - `covered`: when `ScreenFacts.current().presentedOnTop` is true, its `top` (the class name of the frontmost controller; `shown` is not used, because it holds a navigation title whenever one is set, ScreenFacts+Current.swift:46-50). Otherwise, the class name of the first visible window other than the key window, with its root controller's class ("ToastWindow/ToastHost"). Otherwise nil.
   - `fingerprint`: a Hasher over the layer count and, for each layer in those windows, its frame, bounds, opacity, isHidden, backgroundColor (its components) and contents identity. It is compared only with the tick before, inside one process, so Hasher's per-process seed does not matter. A layer that redraws into the same backing store keeps its contents identity, so the fingerprint can miss it; the host's back-to-back shots (section 7) catch that case.
   - `changed`: ScreenLaunch keeps the previous tick's per-layer parts and names the first that differs, as "<layer class>/<part>", else nil.
3. It feeds the Tick to ScreenSettle and does what it answers. `.act(.openInbox)` runs the call in section 5 (an exhaustive switch over ScreenAction).
4. On `.ready` it writes `NamedScreen.readyLine(name:top:scale:)` with the key window's `safeAreaInsets.top` and its screen's `scale` (both as Double), then stops the display link. The app stays open.
5. On `.fail` it writes `NamedScreen.failLine(...)` with `ScreenFacts.current().summary` and calls `exit(1)`.
Every line is written with `FileHandle.standardError.write(Data((line + "\n").utf8))`, the pattern at BackroomApp.swift:90-92: stderr is unbuffered, while stdout sits in a buffer when it is a pipe. The text holds only a screen name and screen facts, nothing personal. NSLog is unavailable in this repo.

7. DETERMINISM, AND THE PROOF ON EVERY RUN
- Fresh install for every screen in every pass. This clears Documents, Application Support (so there is no AppData manifest and no "Are you sure?" alert, BackroomApp.swift:203-216), Caches, Preferences (the terms key) and TipKit's store.
- Keychain: `simctl uninstall` does not clear it, and any earlier launch may have written to it (a signed-out launch of `Lantern.start()` writes nothing, Backend/Support/Lantern+Device.swift:92-93, but other runs on the same simulator may have). Run `xcrun simctl keychain <udid> reset` before each install. No listed screen shows Keychain state either way.
- Empty container, signed out, no network-driven screen (section 3.1). The app forces dark mode (BackroomApp.swift:219). No screen starts playback, so there is no shuffle, mini bar or playing bars.
- Network probe: at READY the driver runs `lsof -a -i -n -P -p <pid>` (the pid is in `simctl launch`'s first output line) and writes the result into the screen's console log and the `network` column of index.txt. In C5 this is a record only. If the first Mac run shows the probe sees the app's sockets, a later commit makes an open non-loopback connection fail the screen by name with its remote address. If it does not, index.txt says "probe blind" and the follow-up unit is "one network door": a Debug-only tripwire where the app's URL sessions are made. Blocking the runner's network is not an option: the Actions runner needs it, and the simulator shares the host's network. Pass 1 equal to pass 2 stays the proof either way.
- Build stamp. Settings' footer is `Text(BuildStamp.text)` (BackendSettingsView.swift:54), "Build <commit> · <builtAt>" (App/BuildStamp.swift:4-6). stamp-build.sh writes the short hash and `date` to the minute (scripts/stamp-build.sh:4-9). After C3, stamp-build.sh honours `AMR_STAMP_COMMIT` and `AMR_STAMP_BUILT_AT` when they are set. The Screens build passes both as build settings on the xcodebuild line, `AMR_STAMP_COMMIT=screens AMR_STAMP_BUILT_AT=screens` (Xcode exports build settings to run-script phases), so Settings reads "Build screens · screens" for every commit. The real commit goes into index.txt. The IPA job sets neither and keeps stamping real values.
- Status bar: after boot, try `simctl status_bar <udid> override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3` once and log the result. The comparison always masks pixel rows 0 to ceil(top × scale), from the READY line, so the clock never decides a result.
- Still frame. The app writes READY one display tick after the first still tick (section 4). After READY the driver takes screenshots one after another until two in a row are equal, at most 6 shots (a count, not a time). index.txt records which shot matched. If no two are equal, the screen fails as "still moving".
- Comparison cost. Every compare (shot to shot, and pass 1 to pass 2) first compares the two PNG files byte for byte; with the status bar override working this is the common path and costs nothing. Only when the bytes differ is a shot decoded, and each shot is decoded at most once: its decode gives the SHA-256 of its rows below the mask, kept with the shot, and every later compare uses those hashes. A full decode in pure Python takes about 6 s for one 1206×2622 picture (measured on Linux), so at most 7 decodes per screen per pass in the worst case. index.txt records, per screen, how many shots took the slow path.
- Proof on every run. Pass 2 repeats the whole list from fresh installs. The job fails and names every screen whose pass 2 picture differs from pass 1 outside the mask, and uploads both copies. Equality is exact: a difference is a finding to fix at its cause, never a tolerance.
- screens/index.txt. Its head, written before the first screen: the real commit, device name, runtime, `ImageOS` and `ImageVersion` of the runner, the simulator's locale and region (`simctl spawn <udid> defaults read -g AppleLocale`, "unknown" if that fails) and the time zone (`simctl spawn <udid> date +%Z`, "unknown" if that fails). Then one line per screen and pass, appended as soon as that screen ends: name, pass, result (ready, or the fail reason), SHA-256 of the PNG file, matched shot index, slow-path count, network probe result. After pass 2, one line per screen: pass-2 equal yes/no.
- The two matrix legs are never compared with each other. macos-15-intel with Xcode 26.3 is the baseline. macos-26 stays continue-on-error.
- Step 3 (before and after pictures) is not part of this unit, but nothing here may block its shape: both commits are built and pictured in ONE job, on one device and one runtime, and compared there with the same compare routine. Hashes from different runs or image versions are never compared.

8. THE HOST DRIVER: scripts/screens/take.py
Python, run as `python3 -I`, standard library only. The Mac runner's bash is 3.2, so nothing under scripts/screens may use bash-4 words. take.py is the only parser of the app's lines.

`take.py names` compiles `Backroom/Core/Support/NamedScreen.swift`, `Backroom/Core/Library/HomePage.swift` and `Backroom/Core/Shared/FavoriteSymbol.swift` with `scripts/screens/main.swift` into a `tempfile.mkdtemp()` folder and prints one name per line. main.swift also has modes `ready <name> <top> <scale>` and `fail <name> <reason>` that print the real readyLine and failLine, for the Linux test.

`take.py run [--deadline <s>] <udid> <app> <out>` does this. `--deadline` is the per-screen bound, default 90; the C2 test passes a tiny one.
1. Reads the bundle id from the app's Info.plist with plistlib.
2. Gets the names (as above). Prints the worst case, names × 2 × deadline, so a run that nears the step limit shows why.
3. Runs `simctl bootstatus <udid> -b` (timeout 300 s, a failure bound for the whole run), tries the status_bar override and logs the result, records device, runtime, locale and time zone, and writes the head of index.txt.
4. For pass 1 and pass 2, for each name, against ONE absolute deadline set when the screen's first command starts:
   - Every subprocess runs with `timeout=` set to what remains of the deadline: `simctl uninstall` (ignore "not installed"), `simctl keychain <udid> reset` (log a failure and go on), `simctl install`, seed files when the screen needs them (C7), each screenshot, `lsof`, `simctl terminate`. A timeout fails the screen by name, like the deadline.
   - Start `xcrun simctl launch --console-pty --terminate-running-process <udid> <bundle> -AMR-screen <name>` with subprocess.Popen. Read its output with select.select on the raw pipe until the deadline, reading with `os.read(fd, 65536)` and splitting lines yourself, keeping the partial tail for the next read. Never use readline or a buffered file object together with select: two lines in one chunk would leave the second unread. Strip a trailing \r from every line (a pty turns \n into \r\n). Parse the pid from the first line.
   - SCREEN-READY: parse top and scale, record the network probe, take shots until two in a row are equal (at most 6), keep draining the console into console-<name>-<pass>.log so the pipe never fills.
   - SCREEN-FAIL, end of output (a crash), a subprocess timeout or the deadline: fail that screen by name with its console log and any new ~/Library/Logs/DiagnosticReports/Backroom*.ips file.
   - Then, in every case: `simctl terminate`, then `proc.wait(timeout=left)` with what remains of the deadline (at least one second, so a screen that failed at its deadline still gets its terminate), then `proc.kill()` and `proc.wait()` if it is still running.
   - Append the screen's index.txt line and close its console log as soon as the screen ends. Go on to the next screen.
5. If no screen in pass 1 printed any `SCREEN-` line, skip pass 2 and fail the run with "console channel carried nothing" (section 14 names the fallback channel).
6. Compares pass 2 with pass 1 for every screen and appends the equal lines.
7. Exits nonzero only after every screen was tried, naming each that failed.

9. DATA (C7, later)
The first five screens need no files. Library screens with music come later:
- scripts/screens/seed-library.py writes Documents/<Artist>/<Album>/NN Title.mp3: an ID3v2.3 tag (TIT2, TPE1, TALB, TPE2, TRCK, TPOS, TCON, TYER, APIC) in front of silent MPEG frames, with a solid-colour PNG cover.
- Recently Added order: LibraryScanner reads the creation date first, then the modification date (Backend/Library/LibraryScanner.swift:386-387). The seeder sets both: mtime with os.utime, and the birth time with setattrlist through ctypes (or `SetFile -d` from the Command Line Tools). A Mac probe line prints the scanned dateAdded order.
- Titles are short, so no marquee starts. The tracks have no catalog ids, so there are no Apple lookups (AlbumFactsStore.fetch).
- It is written into `$(simctl get_app_container <udid> <bundle> data)/Documents` after install and before the first launch.
- Its screens use condition `.library(albums: n)`.
- C7 does not start until ArtworkView's 200 ms file poll is replaced by an event (for example from ArtworkStore when a cover is saved). That replacement is its own bug-fix unit with a red test, and it removes its entries from .swiftlint-baseline.json.
- Artist-photo screens stay out (section 3.1).

10. JOB STEPS (screens.yml)
Keep checkout, Xcode select, tools, the simulator pick and the build as they are, with two changes: the build passes `AMR_STAMP_COMMIT=screens AMR_STAMP_BUILT_AT=screens` on the xcodebuild line, and the simulator step also prints `xcrun simctl list devices available`.
Replace "Launch and take one picture" (lines 76-88) with one step, "Named screens", which runs `python3 -I scripts/screens/take.py run "$udid" "$app" screens`. Its `timeout-minutes` is at least the boot bound plus screens × 2 × deadline: 5 + 5 × 2 × 1.5 = 20, so 25 now. Adding a screen past the seventh raises it (section 12), and the job's own 75 minutes stays above it.
Upload with `if: always()`, artifact `screens-${{ matrix.runner }}`, kept 14 days: screens/pass1, the pass-2 copies that differ, console-*.log, index.txt, build.log and any .ips file.

11. COMMITS (small; each has its own proof)
C0. Fix: scripts/amr-env-debug-only.sh prints "ok" and exits 0 when its folder does not exist. Red first with `scripts/tdd-red.sh scripts/tests/amr-env-debug-only.test.sh` (add a case that runs the script on a missing folder and expects a nonzero exit), then the fix, with `Closes-bug:` on the fix commit.
- Linux: the test, red then green.
- Mac: nothing.

C1. Core: NamedScreen.swift with the cases terms and libraryEmpty, ScreenMark with terms and libraryHome (their routes need them) and `isShown`, ScreenRoute, ScreenAction with openInbox, ScreenCondition, ScreenSettle with its nested Tick, the two line writers; NamedScreenTests; the mutations.tsv rows. The `.act` and "start never shown" tests build their own `.via` route from the marks that exist, so they need no inbox screen yet. ScreenMark.terms and .libraryHome have no marker until C4; this stays green because screen-marks.test.sh does not exist before C4 and is born there together with those markers. From C4 on, a ScreenMark case and its marker always land in the same commit (D12).
- Linux: core-package.sh (swift build and test, warnings as errors); scripts/mutations-rows.sh; the no-comments lint.
- Mac: the IPA and Screens builds compile it. Nothing changes on screen.

C2. Job tools: scripts/screens/main.swift, scripts/screens/take.py, and scripts/tests/screens-take.test.sh, listed in portable.txt.
- Linux: the test puts a fake xcrun on PATH that logs its calls and plays scripted consoles: ready, fail, end of output, silent (with `--deadline` set tiny), moving (shots that differ), pass 2 differing, keychain reset failing, a launch that does not end after terminate, a screenshot that never returns, and a pass 1 where no screen prints a `SCREEN-` line. The fake console also writes two lines in one write, a line split across two writes, and \r\n endings. The test compiles main.swift with the three Core files and feeds the real readyLine and failLine through take.py, so the writer and the only parser are proven to agree. It asserts the order of calls per screen and per pass, that each failure names its screen, that the next screen is still tried after a failure (also after a hanging terminate or screenshot), that each screen's index.txt line is there when the next screen starts, that pass 2 is skipped with "console channel carried nothing", that the compare ignores the masked rows and PNG metadata chunks and catches one changed pixel below them, that byte-equal files skip decoding, that a shot is decoded at most once, and that `take.py names` prints exactly allCases. It uses `mktemp -d` (tests-own-temp.sh). Without swiftc it goes through scripts/skip-step.sh, which fails in CI, where scripts/ci-tools.sh installs Swift.
- Mac: not used yet.

C3. stamp-build.sh reads `buddy=${AMR_PLISTBUDDY:-/usr/libexec/PlistBuddy}` (today the path is fixed at :10, so a fake on PATH is never used) and honours AMR_STAMP_COMMIT and AMR_STAMP_BUILT_AT when set. New test scripts/tests/stamp-build.test.sh, listed in scripts/gate/portable.txt (install-stamp.test.sh is a Mac-only step, scripts/gate/mac.txt:2, and calls the real PlistBuddy, so it is not extended). The test sets AMR_PLISTBUDDY to a fake that logs its arguments and puts a fake git on PATH. It runs the script with and without AMR_STAMP_COMMIT/AMR_STAMP_BUILT_AT and checks the Add lines: `screens` when set; the faked hash, with +dirty when the fake git reports changes, when not.
- Linux: that test, red first (`scripts/tdd-red.sh scripts/tests/stamp-build.test.sh`).
- Mac: the IPA job still stamps the real commit and time.

C4. App: LaunchHooks.screen and the homePage fallback; the FirstLaunchView.shouldShow line; the showSettings starting value; the tips line; ScreenMark.swift; marks on terms, libraryHome, social and settings, with the ScreenMark cases social and settings and the NamedScreen cases social and settings in the same commit; ScreenLaunch.swift; the one call in BackroomApp; scripts/tests/screen-marks.test.sh; good and bad fixtures for the `-AMR-screen` argument shape in scripts/tests/amr-env-debug-only/, with the matching assertions in its test, red before the fixtures exist; a row in docs/DEBUG-HOOKS.md. Fix the stale DEBUG-HOOKS rows in the same commit: `AMR_SHOW=libedit` has no reader (docs/DEBUG-HOOKS.md:55), `AMR_TAB` has no search case (:52), and `AMR_HOME_PAGE` has no settings value (:53).
- Linux: amr-env-debug-only.sh and its test (the `-AMR-screen` literal only inside LaunchHooks' `#if DEBUG`); swift-parse.sh; swiftlint strict (no Task.sleep, Timer or asyncAfter); one-work.sh; one-design-file.sh; project-files-in-git.sh; screen-marks test; core tests.
- Mac: the IPA build compiles it (the exhaustive ScreenAction switch, Swift 6 isolation of the display-link target and of the marker's onGeometryChange).
- Without the argument, nothing changes.

C5. screens.yml: the stamp settings, the new step and the upload paths.
- Mac: the first real proof. Four named PNGs (terms, library-empty, social, settings), pass 2 equal to pass 1, and the probe lines that settle section 14.
- Kill test, once by hand on a scratch branch: remove the settings marker. The job must fail with "SCREEN-FAIL settings never shown" and still picture the other screens.
- Send the run id to the main chat as soon as the first real pictures exist.

C6. inbox: the NamedScreen case with its `.via` route, ScreenMark.inbox and its marker on SocialInbox, the suite cases that need it. ScreenAction.openInbox and its call in ScreenLaunch already exist from C1 and C4.
- Linux: core tests and the marks test.
- Mac: five pictures, equal twice.

C7 (later step, after the ArtworkView event unit). seed-library.py with a round-trip test (parse the ID3 frames and the PNG back, check mtimes; birth time is checked only on the Mac), plus library-home, album and songs screens.
- Mac: AVFoundation reads the tags (the condition is met, no SCREEN-FAIL), the scanned order probe matches, and the pictures are equal twice.

Not part of this unit, for the writer's queue: every CI build stamps `<hash>+dirty`, because `xcodegen generate` rewrites the tracked Backroom.xcodeproj/project.pbxproj and stamp-build.sh:4-7 then sees a changed file. The build label on the owner's phone says +dirty.

12. ADDING A SCREEN (one checklist)
1. Read its views for the network (section 3.1) and for sleep-driven loaders (section 3.2). If either is reachable, it stays out with that reason.
2. Add the NamedScreen case and its properties (homePage, pushesSettings, route, condition, expectsCover). The compiler lists every switch to fill.
3. If it needs a new ScreenAction, add the case and its code in ScreenLaunch's switch.
4. Add the ScreenMark case and its one `.screenMark(...)` marker in the same commit.
5. Add its NamedScreenTests cases and a mutations.tsv row for each new edge test.
6. Check the step's `timeout-minutes` still holds the boot bound plus screens × 2 × deadline (section 10); raise it in the same commit if not.
7. Run core-package.sh and screen-marks.test.sh on Linux; push and read the Screens job: its picture exists and pass 2 equals pass 1.

13. WHERE THE OWNER LOOKS
- The Screens run's artifact `screens-macos-15-intel`, folder `pass1`, one PNG per name that `take.py names` prints.
- The main chat downloads it and shows the owner the pictures. The writer tells the main chat the run id as soon as the first real pictures exist.
- index.txt in the same artifact says, per screen, whether pass 2 matched.

14. UNPROVEN UNTIL THE MAC JOB RUNS, WITH THE FALLBACK FOR EACH
- Arguments after the bundle id reach ProcessInfo.arguments. Fallback: `SIMCTL_CHILD_AMR_SCREEN`, read in LaunchHooks inside `#if DEBUG`, with a good and bad `AMR_SCREEN` fixture pair added to amr-env-debug-only's test.
- `--console-pty` carries the app's stderr lines and prints the pid first. Fallback: `--stderr=<fifo>` on a FIFO made with os.mkfifo, read with select and os.read as in section 8 (no polling); for the pid, `simctl spawn <udid> launchctl list` filtered for `UIKitApplication:<bundle>` (screens.yml:88 already does this). Whether `--console-pty` ends at terminate no longer matters for the run: the bounded wait and the kill in section 8 step 4 end it either way.
- `lsof` on the host sees the simulator app's sockets. Fallback: index.txt says "probe blind"; the follow-up unit is "one network door".
- The settle rule is reached on every screen: Liquid Glass may keep animating, or the render server may lag. Fallback: the host's back-to-back shot check covers a lag. If a screen never goes still, its fail reason names the layer and animation key or the changed part (section 4), so the first run shows the cause; fix that cause, or leave the screen out with that reason. If the same layer stops every screen, that layer is the one finding to fix, not a reason to drop the list. Never add a wait.
- Only the app's own windows count as covering. A system window (for example a keyboard text-effects window) could be visible in the scene on every screen, and every screen would then fail "covered by" that class. Fallback: count only windows whose class or root controller class is in the app's bundle (`Bundle(for: type(of: window)) == .main`), plus the tour's window, a plain UIWindow whose root is `UIHostingController<TourOverlay>` (Tour.swift:174; `TourController.window` is private at :92, so match the root controller's type instead of widening it).
- Pass 1 equals pass 2 at the pixel level with Liquid Glass on a paravirtual GPU. Fallback: record the number of differing pixels and their bounding box in index.txt, take the screen out of the list with that reason, and fix the cause. Never a tolerance.
- The status_bar override works on iOS 26. Fallback: the mask, which is always on.
- The Settings push from a true starting `@State` works. Fallback: route settings `.via(start: .libraryHome, action: .openSettings, mark: .settings)`, with a Debug PassthroughSubject that LibraryView receives inside `#if DEBUG .onReceive` and that sets showSettings.
- `Tips.hideAllTipsForTesting()` hides every tip. Fallback: the fail reason "covered by <class>" names a tip popover; turn that tip off by its own rule.
- No system alert appears on a fresh launch (MusicBackend.warmUp asks for nothing, Backend/Playback/MusicBackend.swift:95-101). Fallback: `simctl privacy grant`.
- `simctl keychain <udid> reset` works on the runner. Fallback: log it and go on; no listed screen shows Keychain state.
- Build settings on the xcodebuild line reach stamp-build.sh. Fallback: export the two variables in the step's environment; settings.png must read "Build screens · screens".
- The display-link target compiles under Swift 6 isolation. Fallback: copy FrameHitchMeter's exact shape.
- A 90 s per-screen deadline holds install plus a cold Debug launch on the runner (estimated 10-15 s; the app's own tick limit is about 20 s). Fallback: raise `--deadline` and `timeout-minutes` together by the formula in section 10; past 40 minutes for one pass, split the passes into a second job that uses the same built app.
- C7 only: get_app_container answers before the first launch (fallback: launch once with an argument that only exits, then seed, then delete Application Support/AppData/manifest.json); AVFoundation reads the hand-made ID3 mp3 (fallback: m4a written with ffmpeg from brew); the birth time can be set on the runner (fallback: seed one album per screen, so order does not matter).

15. FORKS THE FIRST MAC RUN SETTLES
None is left for the owner. Each is read from the C5 run log and decided by the writer:
- Console channel: `--console-pty` if SCREEN-READY arrives through it; else the FIFO. A run where pass 1 carried nothing ends early with "console channel carried nothing", so this fork costs about one pass, not the step limit.
- Argument channel: launch arguments if `LaunchHooks.screen` sees them (the terms picture is the only one with the gate; every other picture shows no gate); else `SIMCTL_CHILD_`.
- Settings push: the starting `@State` if settings.png shows Settings with its marker fired; else the `.via` route.
- Covering windows: every visible window if no screen fails "covered by" a system class; else the app-bundle filter.
- Picture equality: exact if every screen matches; else each differing screen leaves the list with its pixel count until its cause is fixed.
- Simulator device: record the newest-iPhone pick now; after the first run lists what the image has, pin one device and runtime by name in screens.yml in its own commit.
- Network probe: enforce it if it saw sockets; else "probe blind" and the follow-up unit.
- One launch per screen stays unless the run's minutes show that sixty screens would pass the job limit.
