# Ponytail audit — worker 8: playback backend

## What this repo does:

Apple Music Replica is a SwiftUI iOS app that plays a local music library (plus
streamed module tracks) with an Apple Music–style player. This slice is the
playback engine: `PlaybackCoordinator` owns the queue, transport, crossfade,
sleep timer, lock-screen info and session restore; the other six files are the
byte loader for range-gated CDNs, the audio envelope, lock-screen artwork, the
saved session, system volume and the position clock. Load assumed: one user on
one phone, a few thousand local tracks, queues up to a few hundred entries, and
network resolves for module tracks. No server, no multi-process state.

## Must fix

1. **Crossfade steals a user's play and retries its own resolve every tick** (`Backend/Playback/PlaybackCoordinator.swift:L484-L503`, `L302-L306`)
   - **What this is:** In the last five seconds of a track, `crossfadeTick` bumps `playGeneration` and starts a task to resolve the next track. `play()` uses the same counter to abandon a superseded play.
   - **Problem:** Two failures follow. First, tapping a song during those last seconds can be silently dropped: the crossfade ticks bump the shared counter, so the user's `play()` fails its generation check after its resolver returns. Second, if resolving takes longer than the 0.2 s tick (any network-backed module track), every tick supersedes the previous resolve; the handoff only starts if one resolve happens to finish before the next tick, so crossfade is effectively unreliable for streamed tracks and issues a burst of requests.
   - **Fix:** Give the overlap its own counter/flag instead of `playGeneration`. Set `overlapResolving = true` before the resolve and clear it on result/failure; `crossfadeTick` returns while it is set. A user `play()` can still cancel it by clearing the flag.
   - **If we skip it:** A tap near the end of a track can be ignored, and crossfade does not work for module tracks.

2. **An incoming track that ends during a crossfade leaves playback stopped** (`PlaybackCoordinator.swift:L392-L403`, `L1059-L1063`)
   - **What this is:** The overlap installs an end observer on the incoming item, and `trackDidFinish` treats *any* end while `overlap != nil` as "complete the handoff".
   - **Problem:** If the incoming track is shorter than the overlap window (or already near its end), its end fires first. `completeOverlap()` swaps to a player that has already finished, sets `isPlaying = true`, and installs another end observer on the same finished item. That observer never fires again, so the queue stops instead of moving on.
   - **Fix:** In `trackDidFinish`, ignore an end whose item is `overlap?.incomingItem`; let the outgoing item's end or the window finish the handoff. When the incoming is already at its end, complete and then `advance()`.
   - **If we skip it:** Very short tracks (jingles, interludes) end the session instead of continuing the album.

3. **Duplicate tracks in the queue jump the position back to the first copy** (`PlaybackCoordinator.swift:L302-L309`, `L812-L821`)
   - **What this is:** `playAtQueueIndex` sets `queuePosition = index`, then calls `play(..., queue: queue)`. `play` immediately overwrites the position with `newQueue.firstIndex(where: { $0.id == track.id })`.
   - **Problem:** Queues can contain the same track twice (repeat a song, add it again from search). For `[A, B, A]`, tapping the third entry plays A but sets the position to 0. The next track then becomes B instead of wrapping/advancing from the third entry, and the queue UI highlights the wrong row.
   - **Fix:** Do not pass the queue again from `playAtQueueIndex` (it is already set), or make `play` prefer `queuePosition` when the item there matches. In general, set the position from the caller's index, not by id search.
   - **If we skip it:** Duplicate queues play the right song but the wrong next/previous, and the wrong row is highlighted.

4. **The whole queue is re-encoded into UserDefaults every 5 seconds on the main actor** (`PlaybackCoordinator.swift:L201-L213`, `L1266-L1269`, `PlaybackSessionStore.swift:L75-L83`)
   - **What this is:** The ticker persists the playback session every five seconds while playing. The saved blob includes the full `queue` array of `MediaItem`s, JSON-encoded on the main actor.
   - **Problem:** A 1,000-track playlist means encoding a large JSON document and writing it through `UserDefaults` (and therefore cfprefsd) five times a minute, on the main thread, for the entire listen. Queue entries carry titles, artwork URLs and metadata, so this is hundreds of KB per write and a visible hitch on older phones.
   - **Fix:** Persist the queue only when it changes (play, queue edits, track change). The 5-second tick only needs to update `elapsed`; write that separately, or cache the encoded queue and splice the new elapsed value in.
   - **If we skip it:** Long queues make the app hitch periodically and burn battery for state that barely changed.

5. **Loudness normalization decodes the entire track before playback starts** (`PlaybackCoordinator.swift:L591-L625`, `AudioEnvelope.swift:L66-L140`)
   - **What this is:** `startEngine` awaits `AudioEnvelope.load(url:)` (a full-file decode with per-sample filters) and only then creates the player and calls `playImmediately`.
   - **Problem:** When loudness normalization is on, no sound starts until the whole file has been read and filtered. A one-hour file takes seconds to minutes and blocks the start of every track; the overlap path already applies the same mix asynchronously, so the two paths disagree.
   - **Fix:** Start the player first, and attach `item.audioMix` from a task when the envelope is ready, exactly as `beginOverlap` does. A late mix is fine; silence before the first frame is not.
   - **If we skip it:** The feature makes the player feel broken on long tracks (the setting is off by default, which is the only reason this is not hit more often).

6. **Cancelled byte requests leak, and a reused address can hang the next request** (`StreamAssetLoader.swift:L256-L265`, `L388-L400`)
   - **What this is:** `didCancel` inserts the request's `ObjectIdentifier` into a `cancelled` set. The content-info path removes it when it finishes; the data path (`finish(_ feed:)` and `fail`) never does.
   - **Problem:** AVFoundation cancels data requests constantly while seeking, so the set grows for the life of the app. ObjectIdentifier values are addresses and are reused; a new content-info request can inherit a stale "cancelled" entry, skip `finishLoading()`, and leave AVFoundation waiting until its timeout — a stall with no error.
   - **Fix:** Remove the key from `cancelled` in `finish(_ feed:)` and `fail(_ feed:)` (or store the request object itself and remove it on completion).
   - **If we skip it:** A long listening session grows the set, and occasionally a seek leaves the player stuck until it times out.

7. **Previous at the start of a non-repeating queue jumps to the last track** (`PlaybackCoordinator.swift:L785-L798`)
   - **What this is:** `skipToPrevious` computes the target with `(queuePosition - 1 + queue.count) % queue.count`, which always wraps.
   - **Problem:** On track 1 of a 10-track album with repeat off, pressing Previous after the first three seconds jumps to track 10. `previewPrevious` already says the opposite (nil without repeat-all), so the preview and the action disagree.
   - **Fix:** Wrap only when `repeatMode == .all`: `let target = queuePosition > 0 ? queuePosition - 1 : (repeatMode == .all ? queue.count - 1 : 0)`; for the last case the existing `<3 s` restart branch is the right behavior.
   - **If we skip it:** Previous behaves like "go to the end of the album" on the first track, which no music player does.

## Should fix

8. **A manual skip is recorded as a completed listen** (`PlaybackCoordinator.swift:L428-L441`, `L333`, `L370`)
   - **What this is:** Both the auto handoff and a manual skip use `beginOverlap`; `completeOverlap` always records the outgoing track with `completed: true` and calls `scrobbles.playbackEnded(completed: true)`.
   - **Problem:** With crossfade on, skipping after ten seconds of a four-minute song records a completed listen in play history (Last.fm itself still applies its threshold). Play counts and "completed" statistics become wrong for every skipped song.
   - **Fix:** Pass a `completed` flag into `beginOverlap` (true from `crossfadeTick`, false from `play`) and use it in `completeOverlap`.
   - **If we skip it:** Stats say every song was heard to the end.

9. **The sleep timer re-renders the whole coordinator five times a second** (`PlaybackCoordinator.swift:L1244-L1253`)
   - **What this is:** `sleepTimerRemainingSeconds` is `@Published` and is rewritten on every 0.2 s tick while a sleep timer runs.
   - **Problem:** Any view observing `PlaybackCoordinator` (ContentView and the popup tree) gets `objectWillChange` five times a second, which is exactly the problem `PlaybackClock` was split out to avoid.
   - **Fix:** Publish only when the whole second changes (`Int(rem) != lastPublishedSecond`), or move the countdown onto its own observable object.
   - **If we skip it:** With a sleep timer armed, the UI redraws at 5 Hz for the whole countdown.

10. **The queue state machine has no tests** (`AppleMusicReplicaTests/`)
   - **What this is:** Shuffle peeks, repeat modes, next/previous wrapping and the up-next edits live in a 1,400-line `@MainActor` class with no test file.
   - **Problem:** The bugs above (duplicate-id position, previous wrapping, handoff completion) are all in pure index logic that a test can pin in milliseconds. The test target already exists.
   - **Fix:** Add one small test file with a fake `[MediaItem]` queue: `upcomingIndex` under each repeat mode, `previewPrevious`, `playNext`/`playLast` insertion, and duplicate-id `playAtQueueIndex`. No AVPlayer needed for those methods.
   - **If we skip it:** Queue edge cases keep regressing silently.

11. **The 5 Hz ticker never stops** (`PlaybackCoordinator.swift:L1155-L1160`, `L703-L710`)
   - **What this is:** `startTicker` is invalidated only by the next `startTicker`. `pause()` leaves it running.
   - **Problem:** After the first play, a 0.2 s timer runs forever, doing volume checks, sleep-timer math and session work even while paused in the background. It also keeps firing during a long manual pause for no user-visible benefit.
   - **Fix:** Invalidate on pause and restart on play. If a sleep timer or an overlap is active, keep it running.
   - **If we skip it:** Constant wakeups and battery use for a stopped player.

12. **The lock-screen artwork cache is too small, so it decodes covers on the main thread 5×/s** (`NowPlayingArtwork.swift:L125`, `L195-L210`, `PlaybackCoordinator.swift:L1314-L1357`)
   - **What this is:** `NowPlayingArtworkStore` keeps only four decoded covers. `artwork(for:)` is called on every now-playing push (five per second) and, on a miss, reads the file and downsamples on the main actor.
   - **Problem:** Shuffle across five or more albums evicts a cover between tracks, so every tick after a track change does disk I/O plus JPEG decode on the main thread, five times a second. That is the exact place the lock screen should never stutter.
   - **Fix:** Keep the decoded art per track (the images are bounded and already downloaded), or make `artwork(for:)` return nil until `prepare` has decoded off the main actor.
   - **If we skip it:** Scrolling the queue or locking the phone during shuffle can hitch the UI.

13. **Seeks count as listened time** (`PlaybackCoordinator.swift:L721-L737`, `L1234-L1240`)
   - **What this is:** `seek` sets `clock.time` but not `lastReportedTime`. The next tick computes `delta = currentTime - lastReportedTime`.
   - **Problem:** A forward seek of under 20 seconds is counted as listening: scrobble progress and `currentTrackListenedSeconds` gain those seconds. A 10-second skip twice can push a track over its scrobble threshold without a note being played.
   - **Fix:** Set `lastReportedTime = clamped` in `seek`.
   - **If we skip it:** Scrobble stats are slightly inflated, and the skip guard only works under 20 seconds.

14. **Dead queue API, about 45 lines** (`PlaybackCoordinator.swift:L845`, `L858`, `L944`, `L1015`)
   - **What this is:** `moveUpNext(fromOffsets:toOffset:)`, `swapUpNext(from:to:)`, `playLast(_:)` and `setQueue(_:position:)` have no call sites in the app or tests (grep over `AppleMusicReplica` and `AppleMusicReplicaTests`). `QueueListView` uses the two-index `moveUpNext`.
   - **Problem:** Four public methods with overlapping jobs make the queue surface look larger than it is and invite a future caller to pick the wrong one.
   - **Fix:** Delete them. Keep the index-based `moveUpNext` and `playNext` that are actually used.
   - **If we skip it:** More code to read, test and keep consistent, for no behavior.

15. **`play(_:queue:)` swaps the queue before it knows the track is playable** (`PlaybackCoordinator.swift:L302-L325`)
   - **What this is:** The method assigns `queue` and `queuePosition`, then awaits the URL resolver. If the resolver throws, it returns with the new queue installed and the old track still playing.
   - **Problem:** A failed module resolve (offline, expired URL) leaves the up-next list pointing at the new album while the audio and current track are still the old ones; next/previous now operate on a queue the user is not hearing.
   - **Fix:** Resolve the URL first, then commit `queue`/`queuePosition` just before `startEngine`.
   - **If we skip it:** A failed tap can desynchronize the visible queue from playback.

## Nice to have

16. **The envelope cache never evicts** (`AudioEnvelope.swift:L61-L70`)
   - **What this is:** A static `[URL: AudioEnvelope]` holds every decoded track's envelopes for the session.
   - **Problem:** About 30–40 KB per five-minute track; a few hundred shuffled tracks accumulates tens of MB for data that will not be revisited.
   - **Fix:** Reuse the existing `LRUCache` with a small count limit.
   - **If we skip it:** Slow memory growth across long sessions.

17. **`SavedPlaybackSession.version` is written but never checked** (`PlaybackSessionStore.swift:L17`, `L49-L57`)
   - **What this is:** The blob has a schema version that the decoder reads and stores, and nothing ever branches on it.
   - **Problem:** It claims forward-compatibility that does not exist; a future breaking change will still fail to decode and silently drop the session.
   - **Fix:** Either use it (refuse a newer version explicitly) or remove the field until there is a second version.
   - **If we skip it:** A field that looks like a safeguard but is not one.

## Verdict:

The transport is careful about generations and stale ends, but the crossfade path can swallow a user's tap, stop on a short incoming track, and poison play history; fix 1, 2 and 3 first.

`Lean: -45 lines, -0 dependencies possible.`

`Not checked:` No build or tests were run (read-only, no terminal). Only these seven files were read for logic; `NowPlayingView`, `QueueListView`, `MusicBackend`, `PlayHistoryStore`, `ScrobbleService` and `ModSettings` were read only to confirm call sites and behavior. Performance numbers are estimates from the code, not profiled.
