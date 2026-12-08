# Song comments

The owner's plan (Dec 8) is in `docs/song-comments/SPEC.md`, kept as they wrote it. The owner's decisions go here as they make them. Date each one.

Process: same as the UI library rounds (`docs/ui-library/README.md`). Each round is an artifact page with working phones, Today and at most two options. Nothing goes into the app until the owner OKs it. Notes from the page are in the artifact's database under page `comments1` (round 1).

## Round 1 (round-1.html, Dec 8)

Link: https://claude.ai/artifact/93fxhKikQJi47gz4vH3iQh

Six questions, every phone working (comments, likes, replies, timestamps, posting):
1. The comments button: Today (Lyrics · AirPlay · Queue), A four buttons, B four buttons with the count.
2. How comments open: A panel like Lyrics and Queue (controls stay), B half sheet (more room, covers the controls).
3. Versions, filter and sort: A one row (All V1 V2 V3 chips, sort menu), B three rows as in the spec.
4. Like counts: A shown (spec), B heart only (Social rule: no like counts anywhere).
5. While the song plays: Today plain bar, A dots and a 4-second preview over the cover, B dots only.
6. When the match is unclear: state 1 unclear recording (pick a version; general comments show at once), state 2 no match (pick a suggested song or start a new discussion).

Today in the code: the footer is `.group([lyricsButton, .route, queueButton])` in `Views/MCUIHost/BackroomController.swift`; Lyrics and Queue are hosted panels (`BackroomHostedView` in `Views/MCUIHost/BackroomAccessories.swift`). There is no song-version carousel in Now Playing yet.

Earlier decisions this touches, flagged to the owner on the page:
- `docs/social-decisions.md`: no like counts anywhere (question 4); replies to listens are private, never public threads (song comments are public, so they live in Now Playing, apart from Social).
- Now Playing is Apple's literal port; the button and progress-bar dots would be the first Backroom pieces inside it. The clean-songs branch (`claude/backroom-everyone-rated-songs-1txh49`) also changes Now Playing.

## Decisions

None yet: waiting on the owner's round 1 notes.
