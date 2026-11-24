# Handoff 2026-11-24: buttons, accent color, artist pages

Separate from the Now Playing port. Everything below is committed on create-backend and NOT pushed (push only when the owner says "fixed").

## Owner rules from this chat
- Accent color is only for toggles, selection marks and the universal button fill. Never accent text or icons, never tinted toolbars. Toolbars stay system (white by default).
- Library home icons, download progress bar and ring, the dancing bars, Settings row icons and folder icons stay accent (owner said keep).
- Action buttons are solid universal buttons so they stay readable. Menu items, swipe actions, toolbar buttons and dialog buttons stay system.
- Album view, online artist eras and local artist eras share one Shuffle / Play / download row.
- Batch changes, check them yourself, install once, then give one short list. Don't use the owner as the tester, and never say "done" or "installed" before reading the real output.

## What exists now (one way each, gate-enforced; rule table in CLAUDE.md)
- `UniversalButton.swift`: `.universal`, `.universalCompact`, `.universalCircle`, `.universalSegment`, `ArtistPlayButton`, `UniversalButtonPair`.
- `AlbumActionRow.swift`: `AlbumActionRow` (Shuffle/Play + optional third button), `EraActionRow` (artist eras: download arrow, progress, check, and remove dialog), `CircleActionButton`, `ActionPill`, `.removeDownloadsDialog`.
- `ArtistSectionHeader.swift`: the era/album header on both artist pages.
- `Backend/Local/AlbumDownloadSummary.swift`: pure download phase logic (a failed download goes back to the arrow). `AlbumDownloads.swift` maps MediaItems onto it.
- `Backend/Playback/StartPlayback.swift`: the only Play/Shuffle start.
- `Backend/Local/RegistryPrune.swift`: the album artwork list drops albums with no songs in the library.
- Window tint = the user's accent (`ModSettings.applyWindowTint`), so sheets, text cursors and selection marks use it. `.controlAccent()` is the shared per-view version.
- Gate tests: `scripts/tests/*.test.sh` (toolbar-no-tint, artist-play, artist-header, one-start, text-button, download-phase, registry-prune). `gate.sh` refuses any line without `|| exit 1`. `app-typecheck.sh` runs xcodegen first, so new files compile.

## Still open
- (?) The 6 arrow popovers ("balloons": lyric timing, album pickers, Modules): keep, or make bottom sheets? Owner hasn't answered.
- Create tab styling: owner will design it (likely black background, no album art). Its accent colors are in the guard baseline until then.
- Not yet seen on the phone: the shared era row on both artist pages, Files Play/Shuffle matching the album view, the remaining universal buttons (Settings, Modules, tag editor, lyric timing steps), and album artwork showing 16*29 once (the cleanup runs on the next library scan).
- Remaining baseline accent cases: `scripts/toolbar-no-tint.baseline` (owner said keep for most).

## Build notes
- Builds were slow because shared files changed (many dependents recompile) and builds overlapped. A no-change phone build takes about 18 s and the typecheck about 10-20 s. Never run two installs at once: they lock the same build folder.
- iPhone Mirroring works only while the phone is locked. The owner doesn't want it used; ask him what he sees instead.

## Done in the Nov 24 afternoon chat (committed, not pushed, NOT installed on the phone)
- Sheet buttons are clear glass pills (`.glassPill`, `.glassPillCompact`); action buttons never sit inside a list box (`ListActionSection(header:footer:padded:)` above/below the box); red buttons are the system `DestructiveButton`. Checks: sheet-no-accent, lone-button-section, button-outside-box.
- No Done buttons (Library order and artist Select say Save; Song Info: Edit top right turns into Save, no Cancel yet). Check: no-done-button.sh.
- gate.sh and app-typecheck.sh lock with `/usr/bin/lockf` (a lock folder needed rmdir, which the owner's delete guard stops with a popup and hung every later gate). Check: no-folder-locks.sh.
- `SwipePager.swift`: the lyric-meanings swipe as one shared piece (MeaningSheet uses it). Song Info uses it to swipe between songs (album list from the album page, the queue from Now Playing) and its title is the song's name.
- `SheetHeights.swift`: `.sheetHeights(...)` is the only way to set sheet heights; drag bar only when the sheet can go from half to full screen. Check: sheet-heights.sh.
- Everything above is committed.

## Next (owner asks, not started)
1. Favorite icon is wrong: Now Playing 3-dot menu shows a filled favorite star for a song that is not a favorite. Write a failing test first (favorite state must come from one source), fix, then add a gate check that every favorite icon reads that one source.
2. Owner started "the list of favorites should be---" and stopped (context full). Ask what the favorites list should do.
3. Install on the phone once (ask first) and have the owner look at: Attach Lyrics, Edit Tags, Modules (Add, Remove), Settings Credentials (Last.fm, Spotify), missing songs, Trim, Song Info swipe and title, lyric meanings swipe still the same, Library order Save, artist Select Save, sheet drag bars.
4. (?) Song Info editing: Cancel or Save only.

Also done this chat (committed and installed): Deleted Songs keeps each song's info and cover in `Archive/.info/` (older deletes match by title), and Delete All is a red button; Album artwork opens automatically when only one album can be changed; Files Play/Shuffle has no extra padding; lyric timing popover buttons are back to the plain look; Trim says "Over 1s".
