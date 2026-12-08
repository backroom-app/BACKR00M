# Clean songs (rated Everyone)

Turn an explicit song into a clean one that is safe to play anywhere, the work
test: any word that would get you in trouble at work gets faded out. The beat
keeps playing; only the vocals dip over each word. Decided in a question funnel
on Dec 8; open questions are at the bottom.

## What the user sees

1. **Trigger.** Tap the **[E]** badge in Now Playing (main place), or pick
   **Make Clean** in a song row's ••• menu. Both open the same bottom sheet.
2. **Sheet: "Clean this song?"** One `.glassPill` button, **Clean Song**. The sheet
   closes by swiping down (no Done button; see CLAUDE.md).
3. **Steps.** A vertical list. Each step has a circle on the left: empty while
   waiting, the shared `DownloadRing` while working, a checkmark once finished.
   Thin lines join the circles, as in the album download look.

   Without a shared map (full clean):

   | # | Step | Done text |
   |---|------|-----------|
   | 1 | Splitting vocals | Vocals split |
   | 2 | Listening to lyrics | Lyrics heard |
   | 3 | Finding explicit words | Found 7 explicit words |
   | 4 | Cleaning vocals | Vocals cleaned |
   | 5 | Saving clean version | Saved · [C] |

   With a shared map that matches (fast path):

   | # | Step | Done text |
   |---|------|-----------|
   | 1 | Found a clean map | Clean map found |
   | 2 | Matching your copy | Exact match |
   | 3 | Checking words | 7 words checked |
   | 4 | Cleaning vocals | Vocals cleaned |
   | 5 | Saving clean version | Saved · [C] |

   If 0 words are found, step 3 reads "No explicit words found", and the song
   still turns [C] (a false [E] tag is common).
4. **Result.** The badge becomes **[C]** everywhere the [E] showed (song rows,
   Now Playing, swipe previews). The song plays the clean file from then on.
5. **Tap [C].** The same sheet opens: "Switch back to the explicit version?",
   with a **Play Explicit** button. The clean file stays saved, so switching
   either way is instant after the first clean.
6. **Missed a word?** The finished sheet has **Report Missed Word**. It runs a
   full clean on this phone and ignores the shared map.

## Pipeline (all on the iPhone)

Free and works offline. Nothing is sent anywhere except the clean map
(below).

1. **Split vocals.** A bundled Core ML source-separation model turns the song
   into a vocals stem and an instrumental stem (Demucs-class; budget 40–80 MB in
   the app; pick the smallest model that keeps vocals clean).
2. **Listen.** iOS 26 `SpeechAnalyzer` transcribes the **vocals stem** (not the
   full mix; far more accurate) with a start and end time for each word.
3. **Find words.** Match each word against the **work-safe list**: profanity,
   slurs, sexual terms, drug references, violent or threatening words.
   Matching covers plurals, -ing/-ed forms, and spelled-out sounds ("f-in").
   It is stricter than a radio edit on purpose. If unsure, fade it.
4. **Fade.** For each word, the vocals stem fades down over ~30 ms before the
   word starts and back up ~30 ms after it ends. The instrumental stem is untouched.
5. **Mix + save.** Instrumental + faded vocals → one file, saved on the device
   next to the original (`SavedFolder`; never in Caches, never uploaded).
   Playback swaps to it through the normal player path (`SystemVolume`,
   `StartPlayback` rules unchanged).

All heavy work goes through `Work.background`. Cancelling the sheet cancels the
work.

## Clean maps (shared between users)

A clean map is the recipe, not the song. Only maps are uploaded, to a Supabase
table; **no audio and no lyric text ever leave the phone.**

```
clean_map {
  isrc            text            -- from ShazamKit or tags; nullable
  title_key       text            -- tagFolded title + "\n" + artist (duplicate checker key)
  length_ms       int
  shazam_sig      bytea           -- ShazamKit signature of the whole song
  sound_print     bytea           -- SoundMatch 32-band print, one frame per ~0.5 s (~10 KB)
  fades           jsonb           -- [[start_s, end_s], ...] — times only, no words
  word_count      int
  confirmations   int             -- independent phones that produced the same fades
  list_version    int             -- work-safe list version used
}
```

### Like Shazam

ShazamKit (built into iOS, free) does two jobs:

- **Identify.** Get the ISRC / Apple Music ID even for local files with bad tags,
  so maps are found by a real song ID.
- **Coarse line-up.** Match the user's audio against the map's `shazam_sig` in a
  custom catalog; its match offset says roughly where the copies line up.

ShazamKit's offset is not word-accurate, so the strict check below uses our own
`SoundMatch` (Backend/Albums/SoundMatch.swift), the same code as the duplicate
checker.

### When a map is applied (must be the exact same recording)

Every check must pass; otherwise the map is ignored and the phone does a full
clean (and uploads its own map for that version).

1. **Same song.** ISRC equal, or `title_key` equal.
2. **Same length.** Within **0.1 s**. Not 0: the same master as MP3 vs AAC differs
   by a few ms of encoder padding. 0.1 s still rules out radio edits,
   remasters, extended intros.
3. **Same sound.** Print the user's copy with `SoundMatch` and compare it to
   `sound_print` on the **strictest** setting (the `titleIsNew` 0.1% threshold),
   with the line-up offset at **0 ± 10 ms**. A shift means every fade misses its
   word, so it fails.
4. **Spot check.** Run `SpeechAnalyzer` on the vocals stem for just ~2 s around
   each fade and confirm a listed word is there. A few seconds total. This also
   stops junk maps.

A map is offered to others only after **2 phones** produced matching fades
(`confirmations >= 2`). Until then, a phone that finds it still does the full
clean, and a match counts as a confirmation.

### Duplicates on one phone

If `SameRecording` already says two library songs are the same recording, and
the offset is 0, cleaning one cleans both (same fades, no new listen).

## Files (planned)

- `Backend/Clean/CleanPipeline.swift`: split → listen → find → fade → save; reports step progress
- `Backend/Clean/WorkSafeWords.swift`: the list + word forms, versioned
- `Backend/Clean/CleanMap.swift`: model, Supabase fetch/upload, match checks
- `Backend/Clean/CleanPrint.swift`: `SoundMatch` print as a compact saved form
- `Backend/Clean/CleanLibrary.swift`: which songs have a clean file; [E]/[C] state through `LibraryState.apply`
- `Views/NowPlaying/CleanSongSheet.swift`: sheet + step list
- `supabase/migrations/…_clean_maps.sql`: table + row rules (insert by signed-in users, read by all signed-in users)
- Model: `Song.isClean` / `MediaItem.isClean`; badge shows [C] when clean

## Build order

1. Sheet + step list with fake progress (feel it on the phone).
2. Listen + find words on the full mix, fade the whole mix (no split yet).
3. Vocal split model → fade vocals only.
4. Save, [C] badge, switch back.
5. Clean maps: print, ShazamKit, match checks, upload, confirmations.

## Open questions

- A copy that sounds identical but starts later (extra silence): reject (current
  rule, "100% the same") or shift the fades by the offset and rely on the spot check?
- Streaming-only tracks: clean only once downloaded?
- ShazamKit needs the ShazamKit App Service turned on for the app ID in the
  developer portal.
