# Ponytail audit — worker 16 (Vitrine)

## What this repo does:

AppleMusicReplica is an iPhone/iPad Apple Music–style player: a local music library plus Apple Music and Spotify catalogue search, now-playing UI, animated artwork and synced lyrics. This slice is the Vitrine engine: the fullscreen player (motion cover or a fluid fallback, karaoke lyrics) and the Objective-C port that resolves, downloads, caches and renders those clips. Load assumed: one person on one device, a few hundred albums, clips of a few MB each — not a server.

## Must fix

1. **Fullscreen art does not follow the track** (`AppleMusicReplica/Vitrine/VitrineFullscreenPlayer.swift:L124-161`)
   - **What this is:** `VitrineFullscreenPlayer` owns a `VitrineMotionLoader` and starts it from `.onAppear` on the video layer.
   - **Problem:** `.onAppear` runs once per presentation. When the queue auto-advances while the fullscreen player is open, the lyrics and clock switch to the new song but `loader.load` is never called again, so the old album's video keeps looping.
   - **Fix:** drive the load from `.task(id: "\(artist)\n\(album)")` (or `.onChange` of artist/album), and inside `load` check `key == taskKey` before assigning `videoURL` so a late answer for the previous track cannot land on the new one. Re-run the next-track prefetch from the same task.
   - **If we skip it:** the fullscreen player shows the wrong album's artwork for every song after the first, which is worse than showing none.

2. **The fluid fallback is lost when the cover is not ready yet** (`AppleMusicReplica/Vitrine/VitrineFullscreenPlayer.swift:L57-80`, `AppleMusicReplica/Vitrine/VitrineNowPlayingAdapter.swift:L23-33`)
   - **What this is:** `load` captures `cover` when it is called, then calls `renderFluidFallback(cover: ...)` only if the Apple Music lookup returns no motion file.
   - **Problem:** The host loads its cover asynchronously in `.task`, so the first `onAppear` usually passes `nil`. On an album with no animated cover (most albums), `renderFluidFallback` hits `guard let cover` and returns; when the cover arrives a moment later nothing retries. The same track then shows lyrics over black until the player is closed and reopened.
   - **Fix:** keep the latest cover in the loader (update it on `.onChange(of: cover)`), and when the lookup answers nil render the fallback with that latest cover. Also retry the fallback when a cover arrives and `videoURL == nil`.
   - **If we skip it:** the fallback that exists for every album without a motion cover is effectively dead in normal use.

3. **The loop observer leaks the player, and a replaced video never loops** (`AppleMusicReplica/Vitrine/VitrineFullscreenPlayer.swift:L144-161`)
   - **What this is:** The first `AVPlayer` gets a `NotificationCenter` observer for `AVPlayerItemDidPlayToEndTime` that seeks to zero and replays. The returned token is dropped.
   - **Problem:** The observer block captures the player strongly and is never removed, so every open of the fullscreen player leaks a player and its item for the life of the app. Separately, when a new video replaces the item, the replace branch adds no observer, so the new clip plays once and freezes on its last frame.
   - **Fix:** store the observer token and remove it in `onDisappear`, and register a fresh observer whenever the item is replaced — or replace the whole thing with `AVPlayerLooper`, which does both jobs.
   - **If we skip it:** memory grows with each visit to the player, and after a track change the motion art stops looping.

## Should fix

4. **A failed clip write leaves its `.partial` file in the cache** (`AppleMusicReplica/Vitrine/VitrineFluidClip.m:L163-215`, `AppleMusicReplica/Vitrine/VitrineMotionStore.m:L26,L40-56`)
   - **What this is:** Clip writers write to `<name>.mp4.partial` and move it over the real file only after the encoder finishes.
   - **Problem:** Every early or failed return leaves the partial behind. The cache keeps the newest 40 files and counts partials, so failed renders take slots from working clips; a partial is never served because lookups ask for `.mp4`.
   - **Fix:** remove `partial` on every failure path (one cleanup before the final return), and consider excluding `.partial` from `trim` so it only counts usable clips.
   - **If we skip it:** the cache slowly fills with dead files and evicts real artwork.

5. **About 720 lines of the port have no caller** (`VitrineLyricsClip.h/.m`, `VitrineMotionClip.h/.m`, `VitrineMotionCatalog.m:L435-499`, `VitrineMotionStore.m:L104-111`, `VitrineFluidClip.m:L150-160`)
   - **What this is:** The lock-screen lyric clips, the motion-cut helper, the artist-logo and ISRC lookups, `SGMotionPoster`, and `SGFluidClipFrame` are ported but nothing in the app or tests calls them. Only `SGLyricsClipSize` (5 lines) from the lyric file is used, by the fullscreen fallback.
   - **Problem:** They are compiled, must be read and maintained, and two of them (`SGMotionArtistLogo`, `SGMotionSongsWithISRC`) are not even declared in the header, so Swift cannot call them.
   - **Fix:** Move `SGLyricsClipSize` into `VitrineFluidClip` and delete the rest, or keep the files in a separate target that actually hosts the lock-screen work. Keep `SGMotionAlbumCover`, `SGMotionFile`, `SGMotionMadeFile`, `SGMotionPixels`.
   - **If we skip it:** the engine keeps a second, unexercised copy of another project's code.

6. **`showControls` and its double-tap do nothing** (`AppleMusicReplica/Vitrine/VitrineFullscreenPlayer.swift:L126,L219`)
   - **What this is:** A `@State` flag is toggled by a double tap, but no view reads it.
   - **Problem:** The gesture is wired and the state updates, yet the screen never changes; a reader will look for the controls that are supposed to appear.
   - **Fix:** Delete the state and the gesture, or draw the controls and use the flag. Deletion is the smaller change.
   - **If we skip it:** dead interaction that looks like a bug to the next person.

7. **The lyric mapping has no test** (`AppleMusicReplica/Vitrine/VitrineNowPlayingAdapter.swift:L35-61`)
   - **What this is:** `vitrineLines` sorts the timed lines, ends each at the next line's start, and caps the last line at the track end or +8 s.
   - **Problem:** Only `vitrineLeadLine` and the word estimate are tested. A wrong end, a lost word timing, or an unsorted source would not fail any test, and this mapping drives the karaoke view.
   - **Fix:** Add one XCTest for `vitrineLines` with three lines and a known duration: assert the order, the next-start ends, the words, and the last-line cap.
   - **If we skip it:** the riskiest part of the adapter has no check.

8. **The next-track prefetch runs once and allocates a throwaway loader** (`AppleMusicReplica/Vitrine/VitrineNowPlayingAdapter.swift:L100-106`, `AppleMusicReplica/Vitrine/VitrineFullscreenPlayer.swift:L99-103`)
   - **What this is:** The host calls `VitrineMotionLoader().prefetch(...)` from `.onAppear`.
   - **Problem:** The loader is created only to call a method that uses no instance state, and `.onAppear` does not run again when the track changes, so the next track is not warmed after the first.
   - **Fix:** Make `prefetch` a `static` method (or call `SGMotionAlbumCover` directly) and call it from the same `.task(id:)` that loads the current track.
   - **If we skip it:** the prefetch works for the first track only and the throwaway object misleads readers.

## Nice to have

9. **`durationMs` is passed in but never read** (`AppleMusicReplica/Vitrine/VitrineFullscreenPlayer.swift:L119`, `AppleMusicReplica/Vitrine/VitrineNowPlayingAdapter.swift:L97`)
   - **What this is:** The fullscreen player takes a `durationMs` parameter; the body only uses each line's own `endMs`.
   - **Problem:** A dead parameter that suggests a dependency the view does not have.
   - **Fix:** Remove it from the view and the call site.
   - **If we skip it:** one more value to trace for no reason.

10. **`spans` is computed and thrown away on every render** (`AppleMusicReplica/Vitrine/VitrineFullscreenPlayer.swift:L251-258`)
    - **What this is:** A per-word `(text, isCurrent)` array is built inside the view builder, followed by `let _ = spans` and a different attributed-string path.
    - **Problem:** It allocates on every clock tick and is never used; the `let _` hides the warning.
    - **Fix:** Delete the `spans` block and the two lines that follow it.
    - **If we skip it:** dead work in the hottest view in this slice.

11. **`max(lines[i].endMs, lines[i].endMs)` is a no-op** (`AppleMusicReplica/Vitrine/VitrineFullscreenPlayer.swift:L42`)
    - **What this is:** The lead-line function compares a line's end with itself.
    - **Problem:** It reads as if an end and a next start should be compared, but does neither; the result is just `endMs`.
    - **Fix:** Use `lines[i].endMs` directly. (The `ms == -1` case is covered by the existing test and returns -1.)
    - **If we skip it:** a misleading line in a function whose behaviour is subtle.

12. **Word timing is recomputed on every tick** (`AppleMusicReplica/Vitrine/VitrineFullscreenPlayer.swift:L260-266`)
    - **What this is:** For a line-timed line, every clock update calls `estimateWords` and `piecesOf` and builds a new `AttributedString`.
    - **Problem:** The estimate depends only on the line text and the gap to the next line, not on the clock, so the work repeats several times a second for a value that never changes.
    - **Fix:** Compute the estimate once when the lines are loaded (or cache it on `VitrineLyricLine`) and only rebuild the coloured string per tick.
    - **If we skip it:** small, steady churn while the fullscreen player is open.

Verdict: the engine works, but fix the fullscreen player following the track and the cover race first; then delete the lock-screen code that nothing calls.

Lean: -720 lines, -0 dependencies possible.

Not checked: no build or run (read-only worker, no terminal), so behaviour and line numbers come from reading the source. The live Apple Music catalogue, the token path, and the CPU clip renderers were not executed. Device layout and cache sizes were not measured.
