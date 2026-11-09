# Now Playing background: song transitions

Findings as of 2026-11-04. No code has been changed for this, and no skip has been watched or measured yet.

**Source:** Apple's iOS 26.3 simulator `MediaCoreUI`, not 27.0.1. The 27.0.1 code dump was wiped from the scratchpad; `-AMR-bddump` pulls it again. The 0.8 setting and the fade curve were read live on 27.0.1 in an earlier dump.

## Summary

The song-change fade is Apple's own code, so it should already match once the new artwork arrives. There is one real bug on our side, in how the artwork gets there.

## What Apple's renderer does when the image changes

1. If the new image counts as equal to the current one, it does nothing.
2. Otherwise it swaps the image, with a fade unless the view is paused. We never pause it, so we always fade.
3. The fade takes about **0.4s** at 60 fps, on the curve `(0, 0; 0.3, 1)`. The setting says 0.8s, but it advances by `2 * dt / crossfadeDuration` per frame.

We pass through the same path with the same 0.8 setting, so nothing here needs copying from Apple.

## Where ours can still differ

- **Stale artwork (real bug).** On quick skips, slow-loading online artwork can land after a newer song's image and overwrite it, so the background shows the wrong album. The old replica guarded against this, but the `.task` in `NativeBackdropView` (`AppleMusicReplica/Views/NativeBackdrop.swift`) has no cancelled check. The fix is one line after `loadImage`: `guard !Task.isCancelled else { return }`.
- **When the fade starts.** Ours starts once our artwork has loaded, and Apple's starts when Music supplies its image. Local files should load almost immediately. Apple's timing can't be read from this code, so it has to be measured.
- **Skips within an album.** Ours shouldn't fade as long as the songs share one cover file. Apple's behaviour here is unconfirmed.

## How to measure

Take one screen recording of a skip in Apple Music and one in ours, using the same two songs. Compare when the fade starts and how long it lasts, frame by frame, comparing recording to recording.

## Preloading neighbours

The active song and the one behind and ahead are kept ready (`PlaybackCoordinator`, MARK Neighbor preload): stream URL resolved, asset duration/playability loaded, loudness envelope decoded, and the cover cached for the backdrop/Now Playing (`ArtworkLoader`) and the lock screen (`NowPlayingArtworkStore`). It re-arms from `ensureShuffleNext()`, so skips, queue edits and shuffle all refresh it. Not covered: animated artwork, repeat-mode toggles (only matter at queue ends), and the backdrop's local-file branch, which still reads the cover file directly (`AppleBackdropView.Coordinator.loadImage`).

## Related open items

- **Live renderer values:** two capture runs logged no `-AMR-bdspec` lines, cause unknown, so `pinchMix` is still not confirmed on the device. In the second run Now Playing did open.
- **Black on open:** probably not new. It was also seen the day before this build, and `.amrtmp/NP-OPEN-HANDOFF.md` says Apple's open also starts as a black box. Not compared directly.
- **Out of scope for now:** the circles behind the star and `...` buttons.
