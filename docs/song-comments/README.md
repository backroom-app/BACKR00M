# Song comments

The owner's plan (Dec 8) is in `docs/song-comments/SPEC.md`, kept as they wrote it. The owner's decisions go here as they make them. Date each one.

Process: same as the UI library rounds (`docs/ui-library/README.md`). Each round is an artifact page with working phones, Today and at most two options. Nothing goes into the app until the owner OKs it. Notes from the page are in the artifact's database under page `comments1` to `comments4` (one per round). The link always shows the newest round; older rounds stay at `round-1.html` to `round-3.html` on the same artifact.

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

## Round 2 (round-2.html, Dec 8)

Same link. Three questions, from the round 1 notes:
1. Where comments open from (bottom row stays Lyrics · AirPlay · Queue): A a count capsule in the title row before the star and ···, B inside Lyrics with a Lyrics | Comments switch. In both, the waveform popover opens comments at that comment, and the small cover closes them.
2. What hides while comments are open: A volume and bottom buttons (owner's note), B everything but the waveform (one play/pause beside it).
3. Which comments pop up above the waveform: A the most-liked comment at every moment, B only moments whose top comment has 30 or more likes.

## Round 3 (round-3.html, Dec 8)

Same link. Two questions, from the round 2 notes:
1. Where the popover fits, never covering or moving anything (room kept for it on every song): A above the waveform, cover 256 instead of 304, two-line popover; B under the waveform between the two times, one line, cover full size, play controls 10 pt lower.
2. Which comments pop up: A moments with 30+ likes if the song has any, else every moment; B the most-liked half of each song's moments. Next switches between a quiet song and Glass Hallway.

## Round 4 (round-4.html, Dec 8)

Same link. One question, from the round 3 notes: the comment bubble under a taller waveform (44 pt instead of 30), iMessage styled (gray bubble, tail up at its moment, between the two times), cover full size. A one line (the comment and its likes); B two lines (name and time, then the comment), with the play controls a little lower.

## Decisions

Owner, Dec 8 (round 1 notes):
- The comment count shows on the way in (1B).
- No fourth bottom button: AirPlay stays where it is, the bottom row stays three buttons.
- While comments are open, the volume bar and the bottom buttons can hide.
- Like counts are shown on song comments (round 1, question 4: B, heart only, deleted).
- The progress bar is a waveform with an arrow popover above it at a comment's moment, popular comments first, no dots.
- Dropped: four bottom buttons (1A), three version rows (3B), heart only (4B), the plain bar and dots only (5 Today, 5B).

Owner, Dec 8 (round 2 notes):
- Comments open from the count in the title row, next to the star and ··· (1A). Inside Lyrics (1B) is dropped.
- While comments are open, the volume and bottom buttons hide; the waveform and play controls stay (2A).
- The popover never overlaps other things and never pushes them aside to make room.
- Popular comments only if the song has popular ones (there is no guarantee of many likes).

Owner, Dec 8 (round 3 notes):
- No room kept empty above the waveform: when no comment shows it reads as empty space (3A dropped).
- The waveform is taller, and the comment pops up under it as an iMessage-style bubble (from 3B). The cover stays full size.
- Which comments pop up (round 3 question 2) had no notes: the default stays 30+ likes when the song has any, otherwise every comment.

Owner, Dec 8 (round 4 notes): the design is set.
- The comment bubble is B: two lines (name and time, then the comment), "looks great". Padding gets tuned in the app.
- Nothing goes into the app until the owner OKs building it.
- Owner OK'd building it (Dec 8): Debug builds only, sample comments, no backend.

## In the app (Dec 8, Debug builds only)
Built in the default Now Playing (`NowPlayingView`, LNPopup), files `Views/NowPlaying/SongComments.swift` (comments, sample data, which moments pop) and `SongCommentsViews.swift` (count button, bubble, pane). Release builds show none of it (`SongComments.enabled`).
- Count button left of the star in the title row; the title and artist window shrinks to make room. The same button sits in the queue / lyrics header.
- Waveform always on and taller (40 pt, 48 while scrubbing). The cover moves up 9 pt, the title 22 pt; the play controls sit 19 pt lower to leave room for the bubble.
- Bubble under the waveform, two lines, tail on the moment, kept between the two times; shows for 5 s from the moment; hidden while scrubbing and while a pane is open. Tap opens comments at that comment (it scrolls there and glows).
- Comments open in the queue slot (cover goes to the header). Volume and the bottom buttons fade out; the waveform and play controls drop to the bottom.
- Pane: All / V1 / V2 / V3 chips (bars on the playing version, V1), sort menu (Top, Newest, Friends, Timeline), rows with likes, Reply, View replies, a time chip that seeks (playing version only), long-press Copy / Delete (your own). Composer: Add a comment, the clock button attaches the current time, posts stay on the phone until the app closes.
- Every song gets the same sample set, with moments placed by the song's length.

## Working rule for this chat (owner, via the manager, Dec 8)
At the end of every turn, also turns the owner starts here, send the manager session (session_017c3W6tBcPbPrnZug41sr8X) a 2-4 line update with send_message, ending in two lines: "NEXT (me): ..." and "NEED (user): ... (with the recommended answer) or nothing". Do it even when nothing changed. Don't merge to main; the manager sets the merge order.
