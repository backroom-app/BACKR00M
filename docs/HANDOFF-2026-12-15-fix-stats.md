# Handoff: stats writer, fix round (Dec 15)

Branch `claude/fix-stats` (from `claude/build-dec14` dc5c742e). Plan and spec: `docs/owner-requests/PLAN.md` and `STATUS.md` on `claude/wizardly-allen-z1pay2`. Manager: session_017c3W6sNFaCHC3JTbrvgDv9. Every item below was reported to the manager as a PROGRESS line.

## Done (pushed; not yet seen on the phone)
- #1 Favorites moving cover: done by library on `claude/fix-library` (3be419fe, `coverItems`); checked, nothing here.
- #2 History animated covers (Stats History rows, session pictures, History song rows).
- #3/#4 History gaps: songs 12 pt apart, day title to first session 12, sessions 24; session page has no top margin, is titled by date, shows its place on its own line.
- Item 3: "Continued from <date>.", "Continued twice.", "View original session." (`HistoryText.continued`/`continuations`, `SessionContinuedTextTests`).
- #5 graph: no chart toggle; the graph sits inside each Stats page's scroll view.
- #6 "Scrobbles" is "Listens" in Stats.
- #7 watermark: IBM Plex Mono (bundled, OFL); shown only while the screen is recorded or mirrored. Only in screenshots is impossible on iOS (told the manager).
- #29 Stats totals one size up (`StatNumberRow(big:)`).
- #14-18 recap: built from real plays (`WeeklyRecapData`, `WeeklyRecapDataTests`, `PlayHistory.weeklyRecap`); gray locked state with a "?" picture, album backdrop, no tilt, see-through stat text, arrow above Share, universal Share, album-list runner-ups, interactive night-owl glass. Past Recaps save the real album (SocialInbox `openRecap`, social's OK).
- Guards updated to the owner's calls: `history-sessions.test.sh`, `session-places.test.sh` (also lets `MKLocalSearchCompleter` through for social).

## Handed to others
- Recap 93/94 Inbox card: social did it (ef5767a7 on `claude/fix-social`).
- Recap 98 sync / 100 push: backend (write and test only, no deploy).

## Not done
- Map (items 73-91): held. It needs exact locations stored, which the privacy policy rules out; the manager is asking the owner ("map pins", "full map" or "skip map").
- Calendar mode (44/45), segmented History screen (49), device/actor in operations (11), erase checks for new records (2): not touched.
- `scripts/tests/ci-last-green.test.sh` fails on the base itself (`.tdd/green-extra`); the manager knows.

## Next
1. Wait for CI on c3e79e339 (IPA, Gate, Release build). Fix any compile error.
2. Then send the manager "DONE stats" with the per-item list above.
3. Act on the manager's map answer.

Local tools in this container: Swift 6.2.4 at /opt/swift (`export PATH=/opt/swift/usr/bin:$PATH LINUX_SOURCEKIT_LIB_PATH=/opt/swift/usr/lib`). Push needs the full clone (already unshallowed) for the push hook.
