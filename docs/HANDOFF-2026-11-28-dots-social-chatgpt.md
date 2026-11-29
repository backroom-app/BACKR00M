# Handoff 2026-11-28 (late): dots, social ChatGPT review, installs

Follows docs/HANDOFF-2026-11-28-song-video-row.md. Owner checked build 10:46pm: song+video TV row, reorder drag glide, dots following swipe and music bar, Zoom Lab removal all pass (pushed). Build 11:05pm is on the phone (TV button as a toggle switch, Search glass switcher).

Owner talks through the chat "ab-17" (uds:/tmp/cc-socks/53242.sock): message it on EVERY install with what's in it, and answer its questions there.

## Next, in order
0. HIGH PRIORITY bug (owner via ab-17): while Bully (deluxe, Kanye West) downloads, the album page shows only the 2 music videos; every other song disappears; the download progress wheel doesn't update. Suspect the song + music video pairing (SongVideoPairs in Backend/Search/CatalogIdentity.swift, AlbumPresentation.pairingVideos, Song.videoBackendIndex). Pull the phone log and prove the cause first; if logic, failing test first in scripts/tests/catalog-identity/main.swift. Reply to ab-17.
1. ChatGPT social review (owner via ab-17): in Helium (Chrome extension, ChatGPT conversation https://chatgpt.com/c/6b0b9175-2994-83ea-b135-f74611925455) the question asking for a detailed social features description + review of our draft (profile, Friends page with Listening Now / Activity, Send to Friend, privacy; draft https://claude.ai/artifact/4NkeL53CmPPw9SXk7f4PNG) is TYPED IN THE INPUT BOX BUT NOT SENT. Press send, wait for the full reply, then send ab-17 ChatGPT's reply word for word (not a summary).
2. Install request from the Search chat "ab-19" (uds:/tmp/cc-socks/60507.sock): 3 Search commits up to 775cce60 compile (pull down on Library opens Search even mid reorder, no stray keyboard; white switcher text; Library results use online rows; "No results" centered). Install with scripts/sign-install.sh (the one-install hook blocks once; rerun), then tell ab-17 and the owner what's in it.
3. New owner request (via ab-17): on Settings, while swiping Library -> Settings, the page dots slide sideways along the bottom until just touching Import audio, and Import audio shrinks in width so dots and button sit side by side on one line, snug; swiping back reverses it with the finger. FIRST show the owner one still image of the end state and get OK on the look; only then build. Code: PageDotsPlacement.swift (tested by scripts/tests/page-dots.test.sh), StatsPageDots in Views/RadioView.swift, FloatingUniversalButton + FloatingButtonFrame in Views/UniversalButton.swift, BarFollow.swift (dots follow the music bar per frame, MiniBarFrame in Views/Tips.swift).
4. Owner still to OK the social draft (after the ChatGPT review).

## Notes
- app-typecheck can fail with "build database is locked" when another chat builds; rerun or rely on sign-install's full build.
