# Ponytail audit — worker 14 of 18

Slice: `Backend/Artwork/LyricVideoRenderer.swift`, `LyricClipRenderer.swift`,
`AnimatedArtworkService.swift`, `ArtworkCache.swift`, `BakeSelfTest.swift`.
Skill: `docs/ponytail/PONYTAIL-AUDIT.md` (fetched by URL, sha256 in `SLICES.md`).

## What this repo does:

AppleMusicReplica is a SwiftUI Apple Music clone for iPhone and iPad. This slice
is the lock-screen artwork pipeline: it takes synced lyrics and the album's
motion cover, encodes short video clips with the words baked into the frames,
and hands them to iOS 26's animated-artwork slot, with a still frame for the
boxed slot and a frozen frame for pause. Load assumed: one person playing one
track at a time, with video encodes running in the background while playback
continues, and MediaPlayer calling the artwork handlers from background queues.

## Must fix

1. **The still artwork locks itself out for the whole track** (`Backend/Artwork/LyricVideoRenderer.swift:L1383-L1390`)
   - **What this is:** `stillArtwork` is the picture the lock screen shows when
     it is not playing the animated video. It marks the track as "cut in
     flight" before it does any work.
   - **Problem:** if the playhead is before the first line's window
     (`time < seg.start - 2`), the function returns without removing the mark.
     A song with a 10-second intro hits that on the first push; every later
     call then sees the track as already in flight and returns nil, so the
     boxed slot shows the plain cover for the rest of the song.
   - **Fix:** remove `track.id` from `stillsInFlight` before that early return
     (or move the window check above the insert and keep one completion path).
   - **If we skip it:** lock-screen lyrics silently vanish for exactly the
     songs with long intros.

2. **The motion gate does not gate** (`Backend/Artwork/LyricClipRenderer.swift:L280-L283`)
   - **What this is:** `MotionGate` was added because several motion bakes
     opening `AVAssetReader`s on one file starved the decoder.
   - **Problem:** a Swift actor is reentrant at `await`. `run` immediately
     awaits `body`, so a second caller enters while the first is still
     rendering. `ensureClip` kicks up to three motion lines at once, and they
     all run, so the decoder contention the gate exists to prevent is still
     there.
   - **Fix:** keep one in-flight slot with a continuation released when the
     body finishes (`if busy { await withCheckedContinuation … }`), or chain
     the bakes through one serial `Task`.
   - **If we skip it:** line clips stall together (status stuck at `.reading`,
     no error), exactly as before the gate was added.

3. **The 25-second watchdog cannot interrupt the failure it names** (`Backend/Artwork/LyricClipRenderer.swift:L289-L305`)
   - **What this is:** `withTimeout` races a bake against a sleep so a wedged
     media call cannot hang the bake (and the gate) forever.
   - **Problem:** `withTaskGroup` is structured. Returning nil at 25 s cancels
     the loser, but the group waits for the body task before it returns, so a
     synchronous `copyNextSampleBuffer()` that never returns still blocks
     `withTimeout` forever. That is the "samples never arrive" case the comment
     says it fixes.
   - **Fix:** run the body in an unstructured `Task.detached` and resume a
     continuation on the first of timeout or body, or make the decode path
     check a deadline between samples.
   - **If we skip it:** one stuck decode holds the clip queue for the rest of
     the session, and the watchdog reports nothing.

4. **A half-written cached motion video is trusted forever** (`Backend/Artwork/AnimatedArtworkService.swift:L303-L307`)
   - **What this is:** `localizeVideo` caches the album's motion video at
     `motion_<album>_<aspect>.mp4` and reuses it on later plays.
   - **Problem:** the existence check happens before any validation, and
     `crop` writes `final` directly. If the app is killed or the disk fills
     mid-export, the next launch finds a partial MP4 and returns it. Every
     play of that album then hands the system an unloadable video.
   - **Fix:** `guard FileManager.default.fileExists(atPath: final.path) && hasVideoTrack(final)`;
     delete and rebuild otherwise.
   - **If we skip it:** one interrupted crop kills animated artwork for that
     album until someone clears Caches by hand.

## Should fix

5. **A failed crop serves the wrong shape** (`Backend/Artwork/AnimatedArtworkService.swift:L330-L334`, `L445`)
   - **What this is:** motion videos are cropped to 3:4 (or 1:1) before they go
     to the system's animated slot.
   - **Problem:** `crop` returns nil both when the source already matches the
     aspect and when the export fails (no session, unsupported preset, encoder
     error). The caller treats both as "keep the download", so a 16:9 source
     that fails to crop is handed to a 3:4 slot and is boxed — the failure the
     file's own header says must not happen.
   - **Fix:** return three states — `.matched`, `.cropped(URL)`, `.failed` —
     and keep the download only for `.matched`; on `.failed`, delete `final`
     and return nil so the static cover shows.
   - **If we skip it:** a song shows a small centered rectangle instead of
     full-bleed art, with no error anywhere.

6. **Two freeze bakes can write the same file at once** (`Backend/Artwork/LyricVideoRenderer.swift:L1145-L1185`)
   - **What this is:** `bakeFrozen` turns the current line into a held frame for
     pause. It is called from the clip completion and from a pause miss.
   - **Problem:** the `fileExists` check is outside the detached task and there
     is no in-flight set. Two calls before the file lands both remove and write
     the same `…-f.partial.m4v`, so one bake can delete the other's staging or
     move a half-written file into place.
   - **Fix:** an in-flight set keyed by the frozen name (same pattern as
     `rendering`), cleared in the task's completion.
   - **If we skip it:** pause occasionally serves a broken still, and the diary
     shows two starts for one file.

7. **`freezeFrame` can spin forever** (`Backend/Artwork/LyricClipRenderer.swift:L392-L397`)
   - **What this is:** the paused frame is encoded as a one-frame video.
   - **Problem:** `while !input.isReadyForMoreMediaData { sleep(5ms) }` has no
     deadline and no cancellation check. If the encoder wedges, the detached
     task spins for the life of the process, once per pause.
   - **Fix:** add a deadline (10 s is plenty) and `Task.isCancelled`, and
     cancel the writer on either.
   - **If we skip it:** a wedged encoder leaks a task and holds a video writer
     open until the app exits.

8. **The prefetch deadline is not enforced inside a chunk** (`Backend/Artwork/ArtworkCache.swift:L110-L170`)
   - **What this is:** the artist page prefetches covers with a 2.5 s budget so
     a screen is never held back.
   - **Problem:** the deadline is checked only between chunks of six. A chunk
     of six dead URLs each waits the 8 s `URLRequest` timeout, so the call
     returns after about 8 s, not 2.5 s, and whatever awaits it is delayed.
   - **Fix:** race the group with the remaining time and return on the first
     completion, or set each request timeout to `min(8, remaining)`.
   - **If we skip it:** a slow network breaks the stated budget and the comment
     in the file is wrong.

9. **The poster frame's duration is read synchronously** (`Backend/Artwork/LyricVideoRenderer.swift:L1728-L1745`)
   - **What this is:** `previewFrame` picks the lock screen's poster image from
     a clip file.
   - **Problem:** `asset.duration` (deprecated and synchronous) can be zero or
     indefinite before it loads; the code then clamps to `time` and requests a
     frame past the end, which fails and leaves the animated slot with no
     poster. This is the "99 NILs" failure the comment describes, in another
     path.
   - **Fix:** make it `async` and use `try? await asset.load(.duration)`, or
     pass in the duration the caller already validated.
   - **If we skip it:** some first plays show an empty artwork tile while the
     video starts.

10. **Apple album misses are not cached** (`Backend/Artwork/AnimatedArtworkService.swift:L188-L270`)
    - **What this is:** `resolveAppleAlbumID` queries the iTunes Search API for
      the album and caches hits in a 200-entry LRU.
    - **Problem:** only hits are stored. A local or unreleased track with no
      Apple album re-queries iTunes on every play, forever.
    - **Fix:** store a sentinel (an empty string) for "no album" in the same
      LRU and treat it as nil on read.
    - **If we skip it:** one network request per play for exactly the tracks
      that can never succeed.

11. **The bake benchmark repeats on every launch** (`Backend/Artwork/BakeSelfTest.swift:L14-L60`, `AppleMusicReplicaApp.swift:L8`)
    - **What this is:** a flag file in Documents makes the app bake three
      motion clips at launch to measure encode speed.
    - **Problem:** the flag is never cleared and the outputs are never deleted,
      so every launch burns three 6-second encodes and leaves the clips in
      Caches. A forgotten flag in the field means every launch pays for the
      benchmark.
    - **Fix:** delete `bake-test.txt` after one run (or write a done-marker),
      and remove the three `baketest-*.m4v` files at the end.
    - **If we skip it:** a build with the flag left on keeps benchmarking and
      writing files forever.

## Nice to have

12. **The GPU composition path is dead** (`Backend/Artwork/LyricClipRenderer.swift:L424-L739`)
    - **What this is:** `render(lines:first:last:…)`, `Spec`, `stackSpecs`,
      `addSegmentLayers`, `textLayer`, `uiFont`, `measure`, `animateArrival`
      and `dimAt` build an `AVVideoCompositionCoreAnimationTool` export.
    - **Problem:** `exportClip` no longer calls it; both cover and motion go
      through the CPU writer in `LyricVideoRenderer`. Nothing references the
      block, and the file header still claims the GPU path ships.
    - **Fix:** delete the block (about 315 lines) and rewrite the header to
      describe the CPU writer.
    - **If we skip it:** every reader spends a page on a pipeline that cannot
      run.

13. **The whole-song master path is dead** (`Backend/Artwork/LyricVideoRenderer.swift:L1630-L1726`)
    - **What this is:** `renderVersion`, `masterURL`, `lengthSidecar`,
      `matchesExpectedLength`, `slice` and `pruneCuts` are the old full-song
      video path.
    - **Problem:** clips replaced masters; none of these has a caller in the
      tree (checked with search). The 12-minute `maxSeconds` cap only bounds
      this dead path.
    - **Fix:** delete the six members (about 95 lines) and the cap.
    - **If we skip it:** dead code implies masters still exist and invites
      someone to wire them back up.

14. **Two small dead payloads** (`Backend/Artwork/LyricClipRenderer.swift:L91-L104`, `L10-L14`)
    - `clipRange` has no callers, and `ClipResult.ready(URL)` carries a URL
      that the caller never reads.
    - **Fix:** delete the function, and make `ready` carry no value.
    - **If we skip it:** another 15 lines to read, and a value that looks
      meaningful but is not.

15. **`fill` has a parameter it does not honor** (`Backend/Artwork/LyricVideoRenderer.swift:L580-L594`)
    - It takes `into framed` but centers the rect using the global `size`, so a
      caller passing another frame gets a misplaced image. Every present caller
      passes the canvas, so this is latent.
    - **Fix:** drop `into` from both call sites, or use `box` for the centering.
    - **If we skip it:** a future caller gets a silently wrong layout.

16. **Each baked line allocates a 7 MB buffer** (`Backend/Artwork/LyricVideoRenderer.swift`, `bake` and `overlayImage`)
    - A 1170×1560 BGRA frame is about 7.3 MB. A 30-line cover bake allocates a
      fresh array per line, roughly 220 MB of transient memory, and the live
      still does the same per request.
    - **Fix:** reuse one scratch buffer per render (the non-bakeable path
      already reuses a held `CVPixelBuffer`), or draw into a reused
      `CGContext`.
    - **If we skip it:** memory spikes on long songs and during scrolling,
      though each buffer is freed after use.

Verdict: the pipeline works, but fix 1-3 first — the still-art lockout and the
two timeouts are silent and affect every song.

Lean: -440 lines possible (about 315 of dead composition, 95 of dead master
path, 15 of dead payloads, plus the unused parameter). No dependencies to drop.

Not checked: no build, tests, or device run (read-only worker, no terminal); all
line numbers and behavior are from reading the source. The rest of the app was
not read.
