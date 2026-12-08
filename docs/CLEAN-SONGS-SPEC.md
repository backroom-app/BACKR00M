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

   **When the AI struggles, say so.** If some stretches could not be heard
   clearly (low speech confidence, or the synced lyrics and what was heard
   disagree), step 3 adds a second line, e.g. "Found 7 explicit words · couldn't
   hear 2 parts clearly", listing the times (1:42, 2:15). Tapping a time plays
   from there, so the user can check by ear and use **Report Missed Word**.
4. **Result.** The badge becomes **[C]** everywhere the [E] showed (song rows,
   Now Playing, swipe previews, lock screen, Control Center, car). The song
   plays the clean file from then on. **Only the audio changes**: lyrics and the
   song title still show every word as written.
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
   Speech recognition is built for talking, not fast rap, so when the song has
   lyrics (`LyricsService`), they are a second source: the lyrics say *which*
   words are in each line, the audio says *when*. A listed word in the lyrics
   that the audio pass did not place is searched for again within that line's
   time; if still not placed, the part counts as "couldn't hear clearly"
   (shown in step 3).
   Lyrics come only from the sources `LyricsService` already uses to show
   them, are read on the phone, and never go into a clean map or anywhere else
   (owner, Dec 8: lyrics only from sources we may use).
3. **Find words.** Match each word against the **work-safe list**: profanity,
   slurs, sexual terms, drug references, violent or threatening words.
   Matching covers plurals, -ing/-ed forms, and spelled-out sounds ("f-in").
   It is stricter than a radio edit on purpose. If unsure, fade it.
4. **Fade.** For each word, the vocals stem fades down over ~30 ms before the
   word starts and back up ~30 ms after it ends. The instrumental stem is
   untouched: no dip on the full mix (owner, Dec 8), even if a faint trace of
   the vocal bleeds through the split.
5. **Mix + save.** Instrumental + faded vocals → one file, saved on the device
   next to the original (`SavedFolder`; never in Caches, never uploaded).
   Playback swaps to it through the normal player path (`SystemVolume`,
   `StartPlayback` rules unchanged).

All heavy work goes through `Work.background`. Cancelling the sheet cancels the
work.

**Speed.** The free sites take seconds because they run on server graphics
cards. On the phone, the vocal split runs on the Neural Engine and
`SpeechAnalyzer` is much faster than real time, so the aim is **under ~15 s for
a 3-minute song** on a recent iPhone. Measure on the phone in build step 3. If
it is slower: clean in pieces ahead of where the song is playing, so the clean
version starts playing after the first piece and the steps finish while it
plays. A shared map also skips the listening step.

**Storage.** Each clean copy is about the size of the original. Clean copies
show as their own line in the Queue tab's storage view, with a way to delete
them all.

## Clean maps (shared between users)

A clean map is the recipe, not the song. Only maps are uploaded, to a Supabase
table; **no audio and no lyric text ever leave the phone.**

```
clean_map {
  isrc            text            -- from tags / catalog; nullable
  title_key       text            -- tagFolded title + "\n" + artist (duplicate checker key)
  length_ms       int
  sound_print     bytea           -- SoundMatch 32-band print, one frame per ~0.5 s (~10 KB)
  fades           jsonb           -- [[start_s, end_s], ...] — times only, no words
  word_count      int
  confirmations   int             -- independent phones that produced the same fades
  list_version    int             -- work-safe list version used
}
```

### Our own Shazam

No ShazamKit. `SoundMatch` (Backend/Albums/SoundMatch.swift, the duplicate
checker's code) already does what Shazam would: its print identifies the
recording, and `bestShift` + `refine` line two copies up to the sample. Maps are
found by `isrc` / `title_key` + length, then `SoundMatch` decides. The song is
decoded for the vocal split anyway, so the print is nearly free.

### When a map is applied (must be the exact same recording)

Every check must pass; otherwise the map is ignored and the phone does a full
clean (and uploads its own map for that version).

1. **Same song.** ISRC equal, or `title_key` equal.
2. **Same length.** Within **0.1 s**, after allowing for the offset from check 3:
   the length difference must equal that offset (extra silence at the start)
   within 0.1 s. Not 0: the same master as MP3 vs AAC differs by a few ms of
   encoder padding. This still rules out radio edits, remasters, extended intros.
3. **Same sound.** Print the user's copy with `SoundMatch` and compare it to
   `sound_print` on the **strictest** setting (the `titleIsNew` 0.1% threshold),
   `SoundMatch` measures the offset to the sample. If the copies differ only by
   that offset (extra silence at the start), every fade is **shifted by it**
   (owner left it to Claude, Dec 8: the shift is measured, not guessed, and the
   spot check below still has to pass for every shifted fade).
4. **Spot check.** Run `SpeechAnalyzer` on the vocals stem for just ~2 s around
   each fade and confirm a listed word is there. A few seconds total. Not a
   repeat of check 3: check 3 proves the copy is the same recording, this proves
   the map's fades land on bad words (catches junk or wrong maps).

A map is offered to others only after **2 phones** produced matching fades
(`confirmations >= 2`). Until then, a phone that finds it still does the full
clean, and a match counts as a confirmation.

**When phones disagree, keep every fade.** If one phone finds 7 words and
another 8, the shared map fades all 8 (the union of fades that overlap
merges into one). Missing a word is worse than an extra fade for the work-safe
goal. A **Report Missed Word** run adds its new fades to the shared map the same
way. Junk is still kept out: every fade must pass the spot check (each
one lands on a listed word) before it joins the union.

**No user on a map.** Maps are stored with no user id, so the server never
learns who listens to which explicit song. (Upload limits, if needed, count per
account without storing the account on the map row.)

### Duplicates on one phone

If `SameRecording` already says two library songs are the same recording,
cleaning one cleans both (same fades, shifted by the measured offset, no new
listen).

## Files (planned)

- `Backend/Clean/CleanPipeline.swift`: split → listen → find → fade → save; reports step progress
- `Backend/Clean/WorkSafeWords.swift`: the list + word forms, versioned
- `Backend/Clean/CleanMap.swift`: model, Supabase fetch/upload, match checks
- `Backend/Clean/CleanPrint.swift`: `SoundMatch` print as a compact saved form
- `Backend/Clean/CleanLibrary.swift`: which songs have a clean file; [E]/[C] state through `LibraryState.apply`
- `Views/NowPlaying/CleanSongSheet.swift`: sheet + step list
- `supabase/migrations/…_clean_maps.sql`: table + row rules (insert by signed-in users, read by all signed-in users)
- Model: `Song.isClean` / `MediaItem.isClean`; badge shows [C] when clean, in the
  same spot as [E] (right after the title, per the song-row badge gate)

## Build order

1. Sheet + step list with fake progress (feel it on the phone). **Built Dec 8** (Debug builds; `CleanRun`, `CleanSongSheet`; audio unchanged).
2. Listen + find words on the full mix, fade the whole mix (no split yet).
3. Vocal split model → fade vocals only.
4. Save, [C] badge, switch back.
5. Clean maps: print, match checks, upload, confirmations.

## Streaming songs

Cleaning needs the whole file. A streaming-only song is downloaded first through
the normal download path (`AlbumDownloads`, `DownloadRing`), shown as an extra
first step, **Downloading song**, then cleaned (owner left it to Claude, Dec 8).
