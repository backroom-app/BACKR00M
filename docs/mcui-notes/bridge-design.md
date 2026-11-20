# Candidate "opus": three owners, one host enum, Apple's own mount

Core idea: there is no "bridge class". The job splits by the knowledge each part owns:

1. **Who is on screen** is one closed enum, `NowPlayingHost` (`.lnPopup | .native | .mcui`), read once at launch. ContentView asks it instead of two booleans. Two hosts showing at once is unrepresentable.
2. **What MCUI shows** is a pure value, `MCUIFrame`, computed from the player by a pure function. One writer, `MCUIFeed`, applies a frame to Apple's view model. Applying the same frame twice changes nothing.
3. **What MCUI asks for** (play, stop, skip, seek) goes through `BackroomController`, the only type that conforms to `MCUI.NowPlayingController`. It holds no state. Each of Apple's requests becomes one call on `PlaybackCoordinator`.
4. **How the mini bar gets on screen** follows Apple: find the `UITabBarController` that SwiftUI's TabView already is, and call Apple's own `install(in:configuration:)`. Apple's `CollapsedTabAccessoryViewController` already does `setBottomAccessory(UITabAccessory(...))` (MCUINowPlayingViewController.swift:198-199), which is the same UIKit slot SwiftUI's `tabViewBottomAccessory` uses. A SwiftUI-accessory rung stands in only until Apple's view-controller path stops trapping, and is deleted then.

---

## Usage (caller's view, written first)

### Call site 1: ContentView picks the host (replaces both `NativeNowPlaying.enabled` checks)

```swift
// ContentView.swift (today :189 and :294)
.modifier(NowPlayingHostMount(host: NowPlayingHost.current, player: player, skipGate: skipGate))

.popup(
    isBarPresented: Binding(
        get: { player.currentTrack != nil && NowPlayingHost.current == .lnPopup },
        set: { if !$0 && player.currentTrack == nil { router.isPopupOpen = false } }
    ),
    isPopupOpen: $router.isPopupOpen
) { popupContent }
```

`NowPlayingHostMount` switches on the host. `.native` gives today's `NativeMiniPlayerAccessory`, unchanged. `.mcui` gives `MCUIMount`. `.lnPopup` adds nothing.

### Call site 2: the launch switch (one way to read every persisted debug switch)

```swift
// AMR_NP_HOST=mcui | native | lnpopup   (persisted, so a home-screen launch keeps it)
// Old AMR_NATIVE_NP=1 still works: it maps to .native through the same LaunchSwitch.
let host = NowPlayingHost.current          // evaluated once per process, like NativeNowPlaying.enabled
```

### Call site 3: the MCUI mount (the only place outside Views/MCUI that touches MCUI types)

```swift
// Views/MCUIHost/MCUIMount.swift
struct MCUIMount: ViewModifier {
    let player: PlaybackCoordinator
    func body(content: Content) -> some View {
        content.background(TabBarControllerProbe { tabBarController in
            MCUISession.shared.attach(to: tabBarController, player: player)   // idempotent; Apple's install(in:) inside
        })
    }
}
```

Owner workflow:
`AMR_NP_HOST=mcui AMR_AUTOALBUM=... scripts/sign-install.sh`. The mini bar shows the current song, and play/pause works. If it traps, the crash message names the Apple address (`UNREAD 0x...`) to port next.

---

## Type sketch

All new files are outside Views/MCUI. Everything that names an MCUI type sits inside `#if MCUI_LIVE` (see "Compile flags").

### Host selection (always compiled)

```swift
// Views/NowPlayingHost.swift
/// The one persisted launch switch. NativeNowPlaying.enabled and the MCUI switch both read through this.
struct LaunchSwitch {
    let environmentKey: String       // e.g. "AMR_NP_HOST"
    let defaultsKey: String          // e.g. "AMRNowPlayingHost"
    /// Env wins and is persisted; otherwise the stored value; otherwise nil.
    func read() -> String? { fatalError("not implemented") }
}

/// Exactly one Now Playing host per process.
enum NowPlayingHost: String {
    case lnPopup, native, mcui

    /// Read once. Precedence: AMR_NP_HOST, then the legacy AMR_NATIVE_NP=1 (maps to .native), then .lnPopup.
    /// In builds without MCUI_LIVE, `.mcui` falls back to `.lnPopup`, so Release can never pick it.
    static let current: NowPlayingHost = { fatalError("not implemented") }()
}

/// Puts the chosen host's mini bar on screen. .lnPopup is handled by the existing .popup call.
struct NowPlayingHostMount: ViewModifier {
    let host: NowPlayingHost
    let player: PlaybackCoordinator
    let skipGate: LNPopupSkipGate
    func body(content: Content) -> some View { fatalError("not implemented") }
}
```

`NativeNowPlaying.enabled` becomes `NowPlayingHost.current == .native`, and the enum is deleted. Merged: one switch reader. gate.sh bans `ProcessInfo.processInfo.environment["AMR_NATIVE_NP"]` and `"AMR_NP_HOST"` outside NowPlayingHost.swift.

### The frame: pure projection from the player (MCUI_LIVE)

```swift
// Views/MCUIHost/MCUIFrame.swift
/// Everything Apple's view model can show, as one value. Built only from PlaybackCoordinator state.
/// Equatable, so the feed drops repeats; no field duplicates another (derive, never store twice).
struct MCUIFrame: Equatable {
    struct Track: Equatable {
        let id: MediaItem.ID
        let title: String            // player.displayTitle(for:)
        let subtitle: String?        // player.displayArtist(for:)
        let artworkURL: URL?         // player.displayArtworkURL(for:)
    }
    let track: Track?                // nil = Apple's "Not Playing" / .empty
    let isPlaying: Bool
    let canSkipBack: Bool
    let canSkipForward: Bool
    let volume: Float
    let time: Time?                  // nil until timeControl is compiled (MCUI_APPLE_INTERNAL) and fed

    struct Time: Equatable {
        let elapsed: TimeInterval
        let duration: TimeInterval
        let rate: Double
        let stampedAt: Date          // Apple's DurationSnapshot.snapshotTime: the playhead extrapolates, so no 5 Hz writes
    }

    /// Pure. The only place that decides how player state maps to Apple's terms.
    @MainActor static func project(_ player: PlaybackCoordinator, elapsed: TimeInterval) -> MCUIFrame { fatalError("not implemented") }
}

extension MCUIFrame {
    /// Pure, so tests can run it. The artwork lookup ID for a track: .external(track id), or Apple's .internal("PlaceholderArtwork") when there is no track.
    static func artworkID(for track: Track?) -> MCUI.NowPlayingLookupID { fatalError("not implemented") }
    static func centerButton(isPlaying: Bool) -> MCUI.NPVM.CenterTransportButtonState { fatalError("not implemented") }
    static func miniContentState(_ track: Track?) -> MCUI.NPVM.MiniPlayerMetadata.ContentState { fatalError("not implemented") }
}
```

### The feed: the single writer into Apple's view model (MCUI_LIVE)

```swift
// Views/MCUIHost/MCUIFeed.swift
/// Owns the one NPVM.NowPlayingViewModel and is its only writer outside Views/MCUI.
/// Inputs: player.$currentTrack, $isPlaying, $volume, $queuePosition, $duration, $playbackRate (merged),
/// plus clock.$time only on seek or rate change (a jump > 1 s against the extrapolated playhead), not on every tick.
@MainActor final class MCUIFeed {
    let viewModel: MCUI.NPVM.NowPlayingViewModel

    init(player: PlaybackCoordinator) { fatalError("not implemented") }

    /// Idempotent: writes each VM field from the frame. Apple's PublishedOnChange and Observation skip equal values,
    /// so applying a frame twice changes nothing.
    /// Writes: primaryMetadata.title/subtitle, miniPlayerMetadata.contentState/title/subtitle,
    /// currentItem.id, artwork.baseTreatment, transportControls.center/hasCurrentItem/availabilityOverride,
    /// volumeControl.volume, isPlaying (once ported), timeControl.snapshot (once compiled).
    static func apply(_ frame: MCUIFrame, to viewModel: MCUI.NPVM.NowPlayingViewModel) { fatalError("not implemented") }
}
```

### The controller: Apple's requests become player commands (MCUI_LIVE)

```swift
// Views/MCUIHost/BackroomController.swift
/// The only MCUI.NowPlayingController conformance in the app. Holds no playback state:
/// what it shows comes from feed.viewModel, and what it does goes to the player.
@MainActor final class BackroomController: MCUI.NowPlayingController {
    typealias Lookup = MCUIArtworkLookup
    typealias HostedContent = EmptyView                        // Apple's hosted content (lyrics etc.) is out of scope

    private let player: PlaybackCoordinator
    private let feed: MCUIFeed

    init(player: PlaybackCoordinator, feed: MCUIFeed) { fatalError("not implemented") }

    var viewModel: MCUI.NPVM.NowPlayingViewModel { feed.viewModel }
    var viewProvider: MCUI.ViewProvider<MCUI.NowPlayingLookupID, MCUIArtworkLookup> { fatalError("not implemented") }
    var hostedContent: MCUI.ContentLookup<MCUI.NPVM.NowPlayingHostedContentID, EmptyView> { fatalError("not implemented") }
    var miniPlayerContextInteractionDelegate: UIContextMenuInteractionDelegate? { nil }

    /// Apple's togglePlayback() has already flipped viewModel.isPlaying. These calls make the player match it.
    /// The feed then writes back the player's real state, so a failed play corrects itself.
    func play() { fatalError("not implemented") }              // player.setPlaying(true)
    func stop() { fatalError("not implemented") }              // player.setPlaying(false)
    func performLeadingTransportAction(_ action: MCUI.NPVM.TransportButtonAction) { fatalError("not implemented") }   // skipToPrevious
    func performTrailingTransportAction(_ action: MCUI.NPVM.TransportButtonAction) { fatalError("not implemented") }  // skipToNext
    func performTimeControlAction(_ action: MCUI.NPVM.TimeControlAction) { fatalError("not implemented") }            // seek(to:)
    func performVolumeControlAction(_ action: MCUI.NPVM.VolumeControlAction) { fatalError("not implemented") }        // setVolume
}

/// Artwork for a lookup ID: our cached artwork for .external(id), Apple's placeholder for .internal.
/// It uses the app's existing shared artwork view (grep before writing; never a new AsyncImage path).
struct MCUIArtworkLookup: MCUI.ViewLookup { /* Storage, Lookup, storage, view(atIndex:) */ }
```

### The session and the mount (MCUI_LIVE)

```swift
// Views/MCUIHost/MCUISession.swift
/// One per process. Owns feed + controller + Apple's installation, and their lifetime.
@MainActor final class MCUISession {
    static let shared = MCUISession()

    private(set) var state: State = .detached
    enum State {
        case detached
        /// Rung A (temporary): Apple's mini bar view, hosted in SwiftUI's tabViewBottomAccessory.
        case accessoryLeaf(BackroomController)
        /// Rung B (target): Apple's install(in:) on the TabView's own UITabBarController.
        case installed(BackroomController, MCUI.NowPlayingInstallation<BackroomController>)
    }

    /// Idempotent: a second call with the same tab bar controller does nothing. That matches Apple's alreadyHosted
    /// check in install(in:) (+Installation.swift:124). A different controller detaches and re-attaches.
    func attach(to tabBarController: UITabBarController, player: PlaybackCoordinator) { fatalError("not implemented") }
    func detach() { fatalError("not implemented") }
}

// Views/MCUIHost/TabBarControllerProbe.swift
/// Zero-size UIViewRepresentable. On didMoveToWindow it walks up the responder chain to the first
/// UITabBarController (SwiftUI's TabView is backed by one on iOS 18+) and reports it once per controller instance.
struct TabBarControllerProbe: UIViewRepresentable {
    let found: (UITabBarController) -> Void
    func makeUIView(context: Context) -> UIView { fatalError("not implemented") }
    func updateUIView(_ uiView: UIView, context: Context) {}
}

// Views/MCUIHost/MCUIEnvironmentScaffold.swift   (Rung A only; deleted with it)
/// The environment Apple's unported root view (0x1cdfbfa54) injects into NowPlayingView:
/// NowPlayingControllerContainer, WindowProperties, Presentation, TransportControls, TimeControl,
/// NowPlayingRouteObserver (EnvironmentObject), Lifecycle (EnvironmentObject), \.layout.
/// Each injection names the Apple read site it satisfies. Nothing else, and no layout or styling.
struct MCUIEnvironmentScaffold<Content: View>: View {
    let controller: BackroomController
    @ViewBuilder let content: Content
    var body: some View { fatalError("not implemented") }
}
```

---

## Module map

| File | Compiled when | Owns |
|---|---|---|
| Views/NowPlayingHost.swift (new) | always | LaunchSwitch, NowPlayingHost, NowPlayingHostMount |
| Views/NativeNowPlaying.swift (edit) | always | `enum NativeNowPlaying` removed; callers read `NowPlayingHost.current == .native` |
| ContentView.swift (edit, 2 lines) | always | `.modifier(NowPlayingHostMount…)` at :189; popup gate at :294 |
| Views/MCUIHost/MCUIFrame.swift (new) | MCUI_LIVE | pure projection |
| Views/MCUIHost/MCUIFeed.swift (new) | MCUI_LIVE | the single VM writer |
| Views/MCUIHost/BackroomController.swift (new) | MCUI_LIVE | the only NowPlayingController + artwork lookup |
| Views/MCUIHost/MCUISession.swift (new) | MCUI_LIVE | lifetime, rung A/B |
| Views/MCUIHost/TabBarControllerProbe.swift (new) | MCUI_LIVE | find the UITabBarController |
| Views/MCUIHost/MCUIEnvironmentScaffold.swift (new, temporary) | MCUI_LIVE | rung A environment; deleted at milestone 4 |
| Views/MCUI/* | as today plus Debug flags | Apple port only. Missing Apple types (ViewProvider, ContentLookup, footer/metadata layouts, VM.isPlaying/isLive) are **ported from Music.zip** here, never invented |
| project.yml (edit) | — | Debug: `SWIFT_ACTIVE_COMPILATION_CONDITIONS: DEBUG MCUI_LIVE MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL` |
| scripts/mcui-host-fence.sh (new, run by gate.sh) | — | checks below |
| AppleMusicReplicaTests/MCUIFrameTests.swift (new) | Debug tests | projection + apply idempotence |

Call chain from a play tap: Apple's `MiniPlayerCenterButton` → `togglePlayback()` (Apple) → `BackroomController.play()` → `PlaybackCoordinator.setPlaying`. From the player to the screen: `PlaybackCoordinator` → `MCUIFeed` (`project`, then `apply`) → Apple's view model. Both chains cross three files or fewer outside MCUI.

### Compile flags

- One umbrella condition, `MCUI_LIVE`, is set only in Debug, together with the three MCUI flags. Bridge code checks only `MCUI_LIVE`, never the MCUI flags. That keeps one way to read them. Release keeps today's flag-off subset, so Release never links SwiftUIPrivate or reaches a trap.
- `MCUI_UNREAD` stays permanently off. Code behind it stays out.
- `unread_*` / `fatalError("UNREAD …")` / `preconditionFailure("UNREAD …")` that become compiled with the flags on are **left as traps on purpose**:
  - They only run when `NowPlayingHost.current == .mcui`, which is off by default and Debug-only.
  - Each trap names its Apple address, so the crash log is the to-do list. The milestone loop is: run on the phone, read the address, port that function literally from Music.zip, run again.
  - None is replaced with a "safe" default. That would be a non-Apple behaviour inside MCUI, and it would hide which part is still unported.
- Before the flags go into project.yml, `scripts/mcui-typecheck.sh MCUI_NEEDS_MCUI MCUI_NEEDS_NPVM MCUI_APPLE_INTERNAL` must exit 0. gate.sh runs it with all flags on from then on, so a Debug build can't silently break.

### gate.sh checks (scripts/mcui-host-fence.sh)

1. A type name with `MCUI.` appears only in Views/MCUI and Views/MCUIHost.
2. Assignments into the view model (`viewModel.…  =`, `.miniPlayerMetadata.…  =` etc.) appear outside Views/MCUI only in MCUIFeed.swift. This keeps one writer.
3. `: MCUI.NowPlayingController` appears exactly once, in BackroomController.swift.
4. `"AMR_NP_HOST"`, `"AMR_NATIVE_NP"` and `"AMRNowPlayingHost"` appear only in NowPlayingHost.swift.
5. Every Views/MCUIHost file opens with `#if MCUI_LIVE`.
6. After milestone 4: MCUIEnvironmentScaffold.swift and the `.accessoryLeaf` case must not exist.

---

## Milestone order

0. **Make it compile (MCUI-side porting only).**
   - Port ViewProvider, ContentLookup, NowPlayingFooterLayout, NowPlayingMetadataAccessoryLayout, VM `isLive`/`isPlaying` (+0xc0/+0xc1) and the three default layout impls from Music.zip.
   - Reconcile the two `NowPlayingViewController` declarations.
   - Done when: the all-flags typecheck passes and gate.sh runs it.
1. **Flags on in Debug, nothing mounted.**
   - Add the project.yml flags and `NowPlayingHost` (switch defaults to `.lnPopup`), and migrate `NativeNowPlaying`.
   - Done when: the Debug build launches on the phone with SwiftUIPrivate linked and the switch off, and the app looks exactly the same.
2. **Feed + controller, tested headless.**
   - Write `MCUIFrame.project`/`apply` and BackroomController.
   - Done when: MCUIFrameTests pass. `apply` twice gives the same VM. A track change updates both metadata objects. `isPlaying` maps to center `.pause`/`.play`. A failed play is corrected on the next frame.
3. **First owner milestone: Apple's mini bar, rung A.**
   - `.accessoryLeaf`: `tabViewBottomAccessory { MCUIEnvironmentScaffold { MCUI.MiniPlayerContentView<BackroomController>() } }`.
   - Port traps as they fire (likely TrackingHoverState, RegisterExcludedGeometryModifier, ExpandsNowPlayingModifier, CenterView, TransportButton 0x1cdec4104).
   - Done when: the current song shows, play/pause works, and a 2-minute play/pause/skip session on the phone causes no trap.
4. **Rung B: Apple's install.**
   - Port the NowPlayingViewController init/viewDidLoad unreads (0x1cded4c54…, 0x1cdfbfa54 root view, 0x1ce1b8e0c).
   - Switch MCUISession to `install(in: tabBarController, configuration:)`.
   - Delete rung A and the scaffold, then add fence rule 6.
   - Done when: the same session works with no SwiftUI accessory in the tree.
5. **Open/close.** Port the transition path (pendingTransition, Lifecycle phases, ExpandedViewController). Done when: it matches Apple Music in a side-by-side capture.


---

## Synthesis decision (lead, Nov 20 2026)

Base: the Opus candidate above. Sonnet and Haiku reached the same shape independently (pure projection, one writer into Apple's view model, a stateless controller, one host enum, mini bar in the existing accessory slot first).

Grafted from Sonnet:
- One flag list file, `scripts/mcui-flags.txt`. The typecheck script reads it, and gate.sh fails if project.yml's Debug conditions differ from it. That keeps one way to set the flags.
- An unread-call budget (`scripts/mcui-unread-reach.sh`). gate.sh fails if the count of `unread_` calls compiled with the flags on goes up. Milestone 3 is done only when the calls reachable from the mini bar reach zero.

Not taken: a separate PlayerSnapshot type distinct from MCUIFrame (one value is enough); commands-as-data (the controller already maps each Apple request to one player call).

