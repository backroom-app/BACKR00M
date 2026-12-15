# Handoff: Round 3, Library / Lyrics / Settings / Buttons (Dec 15)

Branch `claude/r3-library`, rebased onto `claude/build-dec14` e947ea5d2 (after the history rewrite; 8ff98b8af is not an ancestor, the old key string is not in the diff). Manager: session_017c3W6sNFaCHC3JTbrvgDv9.

## Done (code + test, local gate green: 420 steps, 0 failed, test-first range scoped with AMR_TDD_GREEN)
- Listening row: signed-in users never see sample friends outside Debug (`ListeningRow`, Core; `ListeningRowTests`, red-proven).
- Counted plays go to the `plays` table with `local_hour`, only while Share What I'm Playing is on, never in ghost mode or signed out (owner OK via manager). `PlayShare` (Core), `PlayShareTests`, `scripts/tests/play-share.test.sh`.
- Wikipedia only through modules (owner): the app asks `ModuleRegistry.description` (getDescription); CLAUDE.md row and `description-one-path` changed. Module: backroom-app/web-catalog branch `claude/wikipedia-description` (c84a23b, `test-description.mjs`).
- Merge removed from the album page's edit side (wheel + docked button + AlbumMergerSheet); albums merge in Library by drop, Queue keeps Merge split albums. `album-edit-no-merge.test.sh` (red-proven).
- Lyrics is its own module (owner): backroom-app/lyrics branch `claude/own-lyrics-module` (31f9698, adds getArtistBio; `test-offline.mjs`); Web Catalog is Apple Music only: backroom-app/web-catalog branch `claude/apple-music-only` (5cb5821; `test-offline.mjs`). The app installs Lyrics and the trackers by default, also once on phones offered the old pair (`DefaultModulesTests`, red-proven).
- Base fixes the gate needed: `module-song-length` follows Favorites into SongListPage; `song-list-page` / `module-reorder` read through `$app`.
- TODO: five stale items closed against existing tests (recap X, profile half sheet, Settings swipes, bottom-right circle).

## Where it is pushed
The push hook refuses pushes to `claude/r3-library` after the history rewrite (no green commit on the new history). The manager made `claude/r3-library-v2` at e947ea5d2; push there with `git push origin HEAD:claude/r3-library-v2`. Leave the old branch alone.

## Needs the owner
- Genius meanings: done in the module (lyrics branch `claude/own-lyrics-module` 6c20ab2): a "Genius access token" module setting (secret, sealed on the phone, hint to genius.com/api-clients); with it the module uses api.genius.com, without it nothing is asked and no meanings show. The owner enters a token after the branch is merged.
- Merge the module branches to publish: web-catalog `claude/apple-music-only` and `claude/wikipedia-description` (they touch the same final `return`; merge apple-music-only first, then keep `strip(wikipedia)` when merging the other), lyrics `claude/own-lyrics-module` (6c20ab2). Where the Wikipedia part lives once Web Catalog is Apple Music only is the owner's call (asked the manager).
- The privacy policy says nothing about Social or plays sent to the server; add it before Social leaves Debug.

## Left in my sections (phone checks or owner answers only)
Lyric-line tap (needs the phone touch log; debug logging is in the build), the owner-pick items (Recent line on starring, disc title, metadata layout, changelog, popovers, Create button style) and the many "owner to check on phone" rows.

## Next
After the push to `claude/r3-library-v2`, the manager merges. Gate locally with `AMR_TDD_GREEN=$(git rev-parse origin/claude/build-dec14) ./gate.sh`.
