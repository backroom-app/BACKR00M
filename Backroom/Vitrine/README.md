# Vitrine fullscreen player

Animated fullscreen album art from Apple Music with time-synced lyrics,
ported from [My-Name-Is-Jeff/vitrine](https://github.com/My-Name-Is-Jeff/vitrine)
(GPL-3.0 — this project is GPL too, so the engine lives here under the same
license; see Vitrine's `LICENSE`).

## What was copied exactly (Objective-C, verbatim unless noted)

| File here | Vitrine source | Notes |
|---|---|---|
| `VitrineFluidClip.h/.m` | `Shared/AnimatedArtwork/SGFluidClip.*` | Verbatim; import retargeted |
| `VitrineLyricsClip.h/.m` | `Shared/LockScreenLyrics/SGLyricsClip.*` | Verbatim; import retargeted |
| `VitrineMotionClip.h/.m` | `Shared/AnimatedArtwork/SGMotionClip.*` | `SGMotionClipCut`/`SGMotionClipShape` verbatim. Omitted: `SGMotionCanvasAsk/InReply/Outranks` (Spotify Canvas-service protobuf — no host for it here) |
| `VitrineMotionCatalog.m` | `Shared/AnimatedArtwork/SGMotionCatalog.m` | Verbatim; imports retargeted to `VitrineCoreShim.h` |
| `VitrineMotionStore.m` | `Shared/AnimatedArtwork/SGMotionStore.m` | Verbatim; imports retargeted |
| `VitrineWordTiming.swift` | `Shared/Lyrics/KaraokeTiming.m` (estimate half) | Same constants (350 ms base, 75 ms/letter, CJK ×3, +2/word, ≥60 % gap, ≤1.8× stretch) and same syllable/dictionary splitting, in Swift over the app's lyric model |
| `VitrineCoreShim.h` | `Core/SGCore.h` + `Core/SGPrefs.h` (used subset) | `SGLog` → `NSLog`, `SGFlag` → `UserDefaults`. Same keys |

Omitted as Spotify-only with no equivalent here: Canvas videos, the
Canvas-service protobuf, color-lyrics hooks, lock-screen artwork IDs,
MediaPlayer now-playing hooks. The Apple Music animated-cover path
(token scrape → edition-tolerant search → HLS pick → local file) is intact.

## Swift shell (this app's wiring, Vitrine behavior)

- `VitrineFullscreenPlayer.swift` — fullscreen 3:4 looping video (single
  `AVPlayer`, muted, paused off-screen), sung line bright + next dimmed at
  0.4 (SGLyricsClip's column/centre/alpha), tap-to-seek, fluid fallback when
  no animated cover, next-track prefetch.
- `VitrineNowPlayingAdapter.swift` — covers from `ArtworkCache`, synced lines
  from `LyricsService`, Vitrine end-time rule.

Entry: tap the Now Playing cover.
