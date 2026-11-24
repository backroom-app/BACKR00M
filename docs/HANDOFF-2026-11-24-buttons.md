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

## Next task (started, not finished): no accent buttons in see-through sheets, no box around a lone button
Owner rules (Nov 24, end of chat):
- In any popover or sheet that can have a see-through background, buttons are never blue/accent. Use a clear-glass pill (`.glassPill`, still to write in `UniversalButton.swift`: white text, `actionGlass(in: Capsule())`, red text for destructive role).
- Attach Lyrics: Paste from Clipboard + Save Pasted Lyrics become two side-by-side glass pills like Settings > Files Play/Shuffle. Search Lyrics becomes a glass pill. The Import button leaves its box.
- A section that holds only one button must not draw a box: use `ListActionSection` (add optional header/footer text and an 8pt side inset to it).
- Edit Album Tags (tag editor sheet): Choose Cover, Paste Image and Reset to Embedded File Tags follow the same rules.

Tests already written, red on the real code, NOT in `gate.sh` yet:
- `scripts/tests/sheet-no-accent.test.sh` (`scripts/sheet-no-accent.py`): flags CreateView.swift:296, LyricsPane.swift (Attach Lyrics), TagEditorPopoverView.swift.
- `scripts/tests/lone-button-section.test.sh` (`scripts/lone-button-section.py`): flags ModulesView Remove Module, TagEditor Reset, Attach Lyrics Import.
Fix those spots, see both tests pass, then add both checks and tests to `gate.sh` (every line ends `|| exit 1`) and to the CLAUDE.md rule table. `gate.sh` now holds a lock, so never run two gates at once.

Also done this chat (committed and installed): Deleted Songs keeps each song's info and cover in `Archive/.info/` (older deletes match by title), and Delete All is a red button; Album artwork opens automatically when only one album can be changed; Files Play/Shuffle has no extra padding; lyric timing popover buttons are back to the plain look; Trim says "Over 1s".
