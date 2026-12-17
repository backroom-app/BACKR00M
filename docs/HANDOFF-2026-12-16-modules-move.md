# Hand-off: moving features into modules (Dec 16)

Branch `claude/r6-modules-move` (latest 42cf265df), for the manager (session_017c3W6sNFaCHC3JTbrvgDv9) to merge. Module repo branch: `backroom-app/lyrics` `claude/modules-move` (cf34b1b). Plan approved by the manager on Dec 16.

## Done (written on Linux; Core and gate tested, nothing compiled for iOS)
1. What the Icons Mean (Modules top bar) lists all 11 module kinds and the safety rules; capabilities, kinds and types live in Core `ModuleKind` / `ModuleCapability`; `module-help.test.sh` fails a kind with no entry. (f3c66a50e)
2. Secret module settings reach a module only as a stand-in (`ModuleSecrets`): filled in only for the setting's `sendsTo` servers, refused elsewhere, no cross-server redirects, hidden in echoed replies, hashed only when `signs`. Genius token `sendsTo: api.genius.com` on the lyrics branch. (b6cac917f)
3. Translate Lyrics / Romanize Lyrics settings: lyrics module `translateLines` / `romanizeLines` (Google gtx, then MyMemory), else Apple on-device Translation and toLatin; `LyricLineAlign` drops replies with other lines. (20e273770)
4. Album Edit › Artwork › Other Covers from a COVERS module (`getCovers`, `CoverChoice`, `OtherCoversSheet`). (9d8b3307b)
5. Scrobbling through SCROBBLE modules (`ScrobbleAnswer`, `ModuleHandoff`, `ModuleScrobbles`); Last.fm keys handed only to a pinned Backroom module, else the app's `LastFMClient`; ListenBrainz queue in Module Scrobble Queue.json. (d52b6e512)
6. Import Library through IMPORT modules (no network or storage; `ImportSteps` checks every request, `ImportModuleRead` makes it), else the app's readers. (8a1055b00)
- Gate: full portable list 480 steps, 0 failed (42cf265df).

## Confirmed by the owner
- Nothing yet.

## Next
- Owner: create public repos backroom-app/import, backroom-app/scrobble, backroom-app/covers. Then copy `modules/<name>/` into each repo's `claude/modules-move` and delete it here.
- Owner merges those branches and lyrics `claude/modules-move` to main; then update pins (`scripts/module-pins.sh`, `ModulePins`). Pins unlock the Last.fm handoff.
- Manager: add Import, Scrobbling, Cover Art to `DefaultModules.all`? (recommended yes).
- Not built: Last.fm sign-in in a module; the Backroom scrobble target (after r6-scrobble's server is live).
- Unchecked: the IPA compile (`TranslationSession(installedSource:target:)` is iOS 26 API), translation live (Google refuses cloud machines).
- Seen, not mine: `scripts/tests/meaning-pages.test.sh` fails on Linux (no SwiftUI) on HEAD too.
