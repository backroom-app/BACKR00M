# Handoff: Clean songs (Dec 8)

Branch `claude/backroom-everyone-rated-songs-1txh49`. Spec: `docs/CLEAN-SONGS-SPEC.md`. Open items: "Clean songs" in `TODO.md`.

## Done (written on Linux, never built for iOS)

- **Cleaning an explicit song.** Tap [E] in Now Playing, or ••• › Make Clean. Steps: download (streaming songs) → vocal split (Demucs) → SpeechAnalyzer on the vocals, with synced lyrics as a second source → work-safe word list → fade only the vocals → save in Application Support/Clean → play it in place of the original.
  - Tap [C] to get Play Explicit / Play Clean.
  - Parts the listener couldn't hear clearly are listed in the sheet with their times.
  - Code is in Backend/Clean/ (`CleanPipeline`, `CleanJobs`, `CleanAudio`, `CleanListener`, `CleanPlan`, `WorkSafeWords`, `CleanPrint`, `CleanLibrary`, `DemucsLayout`) and Views/NowPlaying/CleanSongSheet.swift.
- **Vocal split model.** Demucs `htdemucs`, MIT licence, 53 MB with 8-bit weights.
  - The app does the spectrogram itself; the Core ML model holds only the network.
  - Rebuild and verification steps: `scripts/vocal-split/README.md`.
  - Comparison: `scripts/vocal-split/compare.py`. The owner picked Demucs over Open-Unmix after it.
- **Shared clean maps.** A map holds timestamps plus our own sound print. No audio, no lyrics, no user.
  - A map is used only after 2 confirmations and an exact-recording match; fades are shifted by the measured offset, and a spot check runs before use.
  - Migration `supabase/migrations/20261208120000_clean_maps.sql`, rules test `supabase/tests/clean_maps.sql`.
- **One badge everywhere.** `ExplicitBadge.song` / `.list` / `.nowPlaying`, enforced by the `one-explicit-badge` gate check (rule added to CLAUDE.md).
- **Duplicates.**
  - `SongCopies` is the shared "same recording" lookup. A clean covers every copy.
  - Duplicate Finder archives copies identical in format and quality without asking, and still asks about copies of different quality.
- **Clean ahead.** Settings › Clean Explicit Songs Ahead (Debug, on by default) cleans the next explicit queued song that is saved on the phone. It is triggered from the player's preload scheduling.
- **Background.** Each clean holds background time. Core ML runs on the CPU and Neural Engine only.
- **Storage.** The Queue tab has a "Clean versions" line with Delete Clean Versions.
- **Tests (gate).** `clean-run`, `clean-words`, `clean-print`, `demucs-layout`, `one-explicit-badge`, `duplicate-finder`. The `duplicate-library` test also gained the identical-copy case, but it imports Combine, so it needs a macOS test job on GitHub Actions (the owner's Mac was wiped Dec 8).

## Confirmed by owner

- [C] badge; fade only the vocals, the beat keeps playing.
- Work-safe list: anything that would get you in trouble at work.
- Lyrics still show every word.
- Maps shared between users, used only for the exact same recording.
- Streaming songs download first; songs that start later get their fades shifted by the offset.
- Demucs.
- No Report Missed Word button.
- 100% duplicates are removed without asking; copies of different quality are asked about.
- Clean ahead and background cleaning: both.
- Cleaning songs is Pro (`CleanAccess`: Lantern extras in real builds, always on in Debug).
- The owner tests it on their own phone first, so it stays Debug-only.
- Clean maps may go live now (only the owner uses the app).

## Next

0. The app and project are named Backroom again (branch `claude/backroom-rename-access-22gzul`: folder Backroom/, Backroom.xcodeproj, targets Backroom and BackroomTests). When this branch meets it: merge, run `python3 scripts/rename-to-backroom.py`, commit. A trial merge had no conflicts. Add no new BACKD00R or AppleMusicReplica names.

1. **iOS build on GitHub Actions.** The owner's Mac was wiped (Dec 8): builds run in the IPA job (`.github/workflows/ipa.yml`, every push to this branch). Read its error list, fix every error, push until it passes; the phone install takes its IPA.
2. **Apply `20261208120000_clean_maps.sql` live** once the Supabase connector is signed in (owner OK given). It stands alone. Afterwards, check that `find_clean_maps` answers.
3. **Phone checks.** Listed in `TODO.md`:
   - Speed of a 3-minute song with Demucs (about 16 times slower than Open-Unmix on a computer's CPU).
   - Whether the speech permission prompt appears.
   - Clean ahead and background cleaning.
   - Duplicate auto-archive.
4. **Tune the print limits.** Tune `CleanPrintCompare` on real songs.
5. **Before cleaning leaves Debug,** Pro's server side must be live.
6. **If the phone is slow,** clean in pieces ahead of where the song is playing.

## Standing rule (owner, Dec 8)

At the end of every turn, including turns the owner starts in this chat, send a 2-4 line update to the manager session (session_017c3W6tBcPbPrnZug41sr8X) with send_message. End it with `NEXT (me): ...` and `NEED (user): ...` (the one exact thing, with a recommended answer, or "nothing"). No exceptions, even when nothing changed.

The iOS build passes on GitHub Actions (IPA job, run 48101712613 at ea4c2c26).
