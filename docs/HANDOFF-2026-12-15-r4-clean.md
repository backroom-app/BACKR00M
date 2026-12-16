# Handoff: Round 4 Clean songs (Dec 15)

Branch `claude/r4-clean`, from `claude/build-dec14` (60f55349b). Area: "Clean songs" in TODO.md; spec docs/CLEAN-SONGS-SPEC.md. Manager: session_017c3W6sNFaCHC3JTbrvgDv9.

Owner rules for this round (via the manager): never download the whole song for a clean version; share only the small clean map and reuse it for other users; apply a shared map only when it is essentially the same recording (same length, duplicate checker confirms).

## Done (each with a test; local gate green)

- Make Clean downloads a song not on the phone first, through the existing download path, then cleans it (owner's answer B, Dec 15). The earlier no-download change (3d0aa35b) is undone; test `scripts/tests/clean-downloads-first.test.sh`.
- e203c52b: a shared map's fades join a clean only on a word this phone heard (or the synced lyrics placed) as explicit, or where nothing was heard clearly; a map with any junk fade gets no confirmation vote and the phone shares its own map. `CleanPlanner.joined`.
- 990c118d: migration 20261215220100 raises `clean_maps.print` to 625,000 characters (prints of songs over ~9.6 min were refused). `supabase/tests/clean_maps.sql`, `CleanPrintTests`.
- 976c97ee: fades sent to the server are cut to what `submit_clean_map` accepts (10 s pieces, start at 0, end by length + 10 s, at most 2000); before, such maps were refused whole and silently. `CleanPlanner.shareable`.
- f687e97c: clean copies of songs gone from the library are dropped after a scan that removes files (records and files no kept song plays; an empty library removes nothing). `CleanPrune`, `CleanLibrary.prune`, called from LibraryScanner.
- Core tests in `CleanWordsTests`, each new function proven by two mutation rows in scripts/mutations.tsv.

## Confirmed by the owner

- Make Clean: B, download then clean (Dec 15). Migration 20261215220100 is applied live (manager, Dec 15).

## Next

- Check that 20261208120000 (clean_maps) is live too; 20261215220100 is.
- Phone checks: docs/maintainability-map/mac-owed.md (Round 4 Clean songs lines).
- Tune `CleanPrintCompare` on real songs (same file matches; remaster or radio edit does not).
- If the phone is slow: clean in pieces ahead of playback.
- Pushing a new branch: the push hook falls back to the repo default branch (unrelated history), so a new branch must first exist on the remote (the manager created this one).
