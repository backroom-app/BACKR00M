# AppleMusicReplica

A SwiftUI rebuild of the Apple Music app for iOS 26, traced from Apple's own
screenshots, screen recordings and reverse-engineered bytes rather than redesigned.
The product name is **Backroom** (bundle display name `BACKROOM`); the repository and
Xcode target are `AppleMusicReplica`.

Every shipped number carries a provenance comment, and `CHECKLIST.md` is the rulebook
for anything numeric.

## Status

- Personal sideload project, not on the App Store yet. Store preparation is tracked in
  `docs/APP-STORE-PLAN.md`.
- Dark mode only (`.preferredColorScheme(.dark)`); the traced screens assume black
  backgrounds.
- Plays the user's own files from a local library scan.
- Catalog search, artwork and previews come from key-free providers (iTunes Search and
  store lookup, Deezer, Audius) plus a web module (see *Data sources*).

## Requirements

- Xcode 26 or later, iOS 26 SDK (deployment target iOS 26.0), Swift 6.
- [xcodegen](https://github.com/yonaskolb/XcodeGen) if you change `project.yml`.
- A development team that can sign the app for a device. The project is built against
  its own team and sideload profile; change `DEVELOPMENT_TEAM` in `project.yml` and
  `AMR_TEAM` in the scripts to your own.

## Build and run

```bash
# Simulator compile check (no signing)
xcodebuild -project AppleMusicReplica.xcodeproj -scheme AppleMusicReplica \
  -destination 'generic/platform=iOS Simulator' -configuration Debug build \
  CODE_SIGNING_ALLOWED=NO

# Device: Release build, sign, install and launch (takes several minutes)
AMR_SKIP_METAL=1 ./scripts/sign-install.sh
```

`scripts/sign-install.sh` uses Xcode-managed signing and installs to the connected
device. Pass `--no-build` to reinstall the last build, or set `CONFIG=Release`.
Derived data is kept under `~/Library/Developer/Xcode/DerivedData/amr-device`, outside
`/tmp`, so incremental builds stay fast across reboots.

### Adding a source file

The app target lists its sources explicitly in `AppleMusicReplica.xcodeproj/project.pbxproj`.
It is not a filesystem-synced group, so a new `.swift` file needs a `PBXBuildFile`, a
`PBXFileReference`, an entry in its group and an entry in the Sources build phase.
Running `xcodegen generate` does this too, but it overwrites hand-made project edits.

## Layout

```
AppleMusicReplica/         the app target
  BackroomApp.swift        @main; sideload-only launch hooks and crash handler
  ContentView.swift        root TabView (Home, Stats, Library, Create, Search)
                           and the LNPopupUI mini bar and Now Playing popup
  LaunchHooks.swift        test hooks that need the tab, player or popup
  Backend/                 everything that is not a View; plain Sendable models
    Models/                MediaItem, TrackSource and friends
    Playback/, Audio/      player engine and coordinator
    Modules/               ModuleRegistry: web and catalog modules loaded at runtime
    Search/, Artwork/, Lyrics/, LastFM/, Tracker/, Local/, Create/, Support/
  Views/                   one screen (or shared piece) per file
    MCUI/                  Now Playing controls and the mini player
    Settings/              settings screens
  Vitrine/                 ported animated now-playing engine
  Resources/               bundled JavaScript modules and Apple's Panache metallib
AppleMusicReplicaTests/    unit tests (search, lyrics, tracker rules, Vitrine, scans)
MenuLabUITests/            UI test target
Packages/                  vendored SPM packages, see below
docs/                      architecture, debug hooks, feature specs, legal pages
scripts/                   device install, icon lab, snapshot and pixel-comparison rigs
re/, reverse/              reverse-engineering notes and decoders
```

Start with `docs/ARCHITECTURE.md` for the subsystem map. `PROJECT.md` has the per-file
inventory, though some of its tab names predate the current `ContentView`.

## Vendored packages

These are vendored so they can be patched, and a fresh clone builds without a sibling
checkout.

| Package | What it is |
|---|---|
| `LNPopupController` | LNPopupController 4.5.9. Presents the mini bar and the Now Playing popup. Patched in place for this app's transition timing; see `project.yml` before re-vendoring, since an upstream update reverts those patches. |
| `LNPopupUI` | SwiftUI layer over the popup controller (`.popup(isBarPresented:isPopupOpen:)`). |
| `LNSwiftUIUtils`, `LNSystemMarqueeLabel` | Small SwiftUI helpers and the marquee label for long titles. |
| `TrackerKit` | The app's own client for the artist catalog CSV, per-artist tracker sheets, fuzzy track search and link resolution, with an ETag-revalidated cache. Its own README is in `Packages/TrackerKit`. |

## Data sources and privacy

- The app makes no request to Apple's own music endpoints and holds no Apple Music
  token. Apple web pages and the catalog API go through a web module, loaded by
  `ModuleRegistry` (`webPage` and `ampGet`), and not built into the app.
- Public iTunes lookups are built in.
- Other third-party services are built in today: Genius artist bios, Deezer, Audius,
  animated covers, and Last.fm or Spotify with the user's own credentials.
- By default the app fetches nothing third-party beyond those. Additional sources are
  JavaScript modules that users add by URL.
- Legal pages in `docs/legal` ship inside the app and are published from the same files.

## Tests

Unit tests live in `AppleMusicReplicaTests/`. Run them from Xcode, or:

```bash
xcodebuild -project AppleMusicReplica.xcodeproj -scheme AppleMusicReplica \
  -destination 'platform=iOS Simulator,name=<any iOS 26 simulator>' test CODE_SIGNING_ALLOWED=NO
```

Device-level checks (launch hooks, pixel comparison) are described in
`docs/DEBUG-HOOKS.md` and `scripts/trace-compare`.

## Invariants

- The `TabView` role setting is fixed when the view is built, so changing it requires a
  relaunch.
- A `.searchable` field lives in the navigation bar. Hide only that bar's background,
  not the bar itself, or the field is drawn but dead.
- iOS 27 draws the top-bar background from the scroll-edge effect, not
  `toolbarBackgroundVisibility`.

More in `PROJECT.md` §8.
