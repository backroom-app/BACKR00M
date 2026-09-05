# AppleMusicReplica

SwiftUI replica of the Apple Music album screen, converted from a Figma SVG trace
(`Downloads/Frame 1.svg`). UI only — all buttons are placeholders.

**Requires Xcode 26 / iOS 26 SDK** (uses APIs only in iOS 26).

## Run

1. `xcodegen generate` (re-creates `AppleMusicReplica.xcodeproj` from `project.yml` — already generated)
2. Open `AppleMusicReplica.xcodeproj`
3. Choose an iPhone simulator and Run

## Layout

- `ContentView.swift` — 4-tab `TabView`: **Home, Radio, Library, Search**
  - **Search is its own detached pill** via `Tab(role: .search)` — tapping it
    morphs the tab bar into a search field (iOS 26 Liquid Glass behavior)
  - `.tabBarMinimizeBehavior(.onScrollDown)` — the iOS 26 system minimizes the tab bar while scrolling
  - `.tabViewBottomAccessory { MiniPlayerView() }` — the mini player is attached to the iOS 26 tab bar accessory dock; it appears above the full tab bar and moves inline between the active tab and Search when the tab bar minimizes
  - The mini player’s upward swipe or tap expands Now Playing from the accessory’s dock position and collapses it back into that same position; horizontal swipes change songs with a directional carousel transition
- `Views/AlbumDetailView.swift` — the traced album screen (`16*29`)
  - toolbar: back chevron (leading) + `…` menu (trailing)
  - centered album art (254pt, traces `#262629` placeholder rect)
  - album title / artists / genre • year
  - **Play** and **Shuffle** pills — red `#FF0040` icon left of the label,
    dark `#1C1C1E` capsule background
  - `List` of songs: track number left of title, `…` trailing, gray row
    dividers, footer reads "1 song, 6 minutes"
- `Views/MiniPlayerView.swift` — artwork thumb, title/artist stack, back /
  play / forward
- `Views/PlaceholderViews.swift` — non-functional Home / Radio / Search tabs
- `Theme.swift` — trace colors (`#FF0040`, `#1C1C1E`, `#8D8D94`)
- `Models.swift` — `Song` / `Album`; only song is track 1
  "Might (feat. Gunna)" (the trace's "9" was a metadata bug)

To wire real songs later, replace `Song`/`Album` and add a player engine
(AVFoundation) — the view layer is already data-driven.