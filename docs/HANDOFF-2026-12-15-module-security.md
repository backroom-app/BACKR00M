# Hand-off: module security and scrobble modules (Dec 15, branch claude/build-dec14)

## Done (pushed, local Linux gate 432/432 at ad1f321; the IPA job compiles the engine and views)
- Stats scrobble mockup for the owner: https://claude.ai/artifact/8x6BFD8qXSRgQhYm2XCR9P (5 screens). Owner on screen 4 (Stats with a module): "Good the other screens we already have ui for".
- Server lock: a module may list `hosts` (exact names or `*.domain`); fetches and every redirect go only there; nothing is fetched while it loads; settings show Talks To (`ModuleHosts`, `ModuleRedirectGuard` in ModuleEngine).
- Review before install: every install from Settings downloads and loads the module, then shows `ModuleReviewSheet` (`ModuleReview`: made by Backroom or Unverified, Talks To, what it gets and never gets, new servers, a dropped list, a copy from another address); swipe down cancels and keeps nothing. Approved servers are saved in Modules.json (`talksTo`, `reachesAny`). Default modules install without the sheet.
- Handed-back addresses: every module reply has web addresses on unlisted servers blanked; streams and downloads on them are refused (`ModuleHosts.scrubbed` / `passes`).
- Fixed DefaultModulesTests (two cases still expected the old two defaults after a merge).
- CLAUDE.md row "A module reaches only the servers it lists"; TODO section "Module security" lists done and open items.

## Confirmed by the owner
- Each scrobble or import service is its own module. Modules gets two buttons, Import Library and Import History, each a list of our and third-party modules.
- Imported plays count everywhere in Stats, marked with where each came from.
- Code modules never get sign-ins, keys or user data; anything needing a login is a recipe module (no code; Backroom's own code makes every request) or first-party. Website/cookie logins: first-party only.
- Tell users the risks plainly (what a module gets, servers, Unverified, ask again on update).
- Owner asked about a Backroom scrobble service of our own to compete with Last.fm: outlined (it builds on the `plays` table), not planned yet.

## Next
1. Waiting on the owner: OK to add `hosts` to our 4 module repos (backroom-app/streaming, web-catalog, lyrics, trackers; needs add_repo push), then refuse modules with no list (third-party modules without one stop loading).
2. Module requests in Network Activity (per module, by server; `NetworkLedger`).
3. Recipe modules (sign-in, Import Library, Import History, scrobbling) and the two Import buttons; then Last.fm, Libre.fm, ListenBrainz and stats.fm as separate modules.
4. Unanswered: remove the built-in Last.fm (Backend/LastFM, Credentials fields, RadioView's stats.fm hint) once its module exists? Recommended yes.

## Notes for the next session
- Linux tools used here: Swift 6.2.4 from download.swift.org in the scratchpad, `scripts/ci-tools.sh` (swiftlint, deno); swiftlint needs `LINUX_SOURCEKIT_LIB_PATH=<toolchain>/usr/lib`.
- The local test-first check needs `AMR_TDD_GREEN=<full id of the last green commit>` (GitHub's green runs aren't in the clone); new Core types with new tests carry a `Test-edit:` trailer, since they can't fail before the type exists.
- Standing rule: send the manager (session_017c3W6sNFaCHC3JTbrvgDv9) a short update at the end of each turn.
