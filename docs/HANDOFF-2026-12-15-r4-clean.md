# Handoff: Round 4 Clean songs (Dec 15)

Branch `claude/r4-clean`, from `claude/build-dec14` (60f55349b). Area: "Clean songs" in TODO.md; spec docs/CLEAN-SONGS-SPEC.md. Manager: session_017c3W6sNFaCHC3JTbrvgDv9.

Owner rules for this round (via the manager): never download the whole song for a clean version; share only the small clean map and reuse it for other users; apply a shared map only when it is essentially the same recording (same length, duplicate checker confirms).

## Done (each with a test; local gate green)

- 3d0aa35b: Make Clean never downloads a song. Only songs saved on the phone (library file or finished download) can be cleaned; the sheet says why for others and has no Clean Song button. `CleanJobs.hasAudio` / `audioFile(for:)`, `CleanText.notSaved`; test `scripts/tests/clean-no-download.test.sh` (red proof in .tdd/red).
- e203c52b: a shared map's fades join a clean only on a word this phone heard (or the synced lyrics placed) as explicit, or where nothing was heard clearly; a map with any junk fade gets no confirmation vote and the phone shares its own map. `CleanPlanner.joined`.
- 990c118d: migration 20261215220100 raises `clean_maps.print` to 625,000 characters (prints of songs over ~9.6 min were refused). `supabase/tests/clean_maps.sql`, `CleanPrintTests`.
- 976c97ee: fades sent to the server are cut to what `submit_clean_map` accepts (10 s pieces, start at 0, end by length + 10 s, at most 2000); before, such maps were refused whole and silently. `CleanPlanner.shareable`.
- f687e97c: clean copies of songs gone from the library are dropped after a scan that removes files (records and files no kept song plays; an empty library removes nothing). `CleanPrune`, `CleanLibrary.prune`, called from LibraryScanner.
- Core tests in `CleanWordsTests`, each new function proven by two mutation rows in scripts/mutations.tsv.

## Not confirmed by the owner

- Reading of "never download": the manager was asked (A: no download, only saved songs, built; B: clean streams live from a trusted map with whole-mix dips; C: only "no audio shared"). No answer yet.

## Next

- Apply migrations 20261208120000 and 20261215220100 live, only with the owner's OK (no agent has live access).
- Phone checks: docs/maintainability-map/mac-owed.md (Round 4 Clean songs lines).
- Tune `CleanPrintCompare` on real songs (same file matches; remaster or radio edit does not).
- If the owner picks B, or the phone is slow: clean in pieces ahead of playback.
- Pushing a new branch: the push hook falls back to the repo default branch (unrelated history), so a new branch must first exist on the remote (the manager created this one).
