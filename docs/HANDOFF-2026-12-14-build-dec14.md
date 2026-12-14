# Hand-off: claude/build-dec14 (Dec 14, writer of bugs-profile-messages, place names, notifications sync)

Branch head when written: 8206d5ea. Push only to claude/build-dec14; no force pushes.

## State
- Gate (portable list) on 7dfb9a36: 389 steps, 1 failure: `scripts/tdd-check.sh`, from three old commits with no red proof or `Test-edit:` trailer: af8b67c3 (PictureNestTests), 127872be (ChatGapTests) and bd0b346c (chrome, tile-grid-one-path.test.sh). The repo has no waiver list; the manager said leave them, the owner decides (a message-only reword with a force push, or a waiver added to tdd-check). Never write red proofs for tests that were not run red.
- Commits since (386e4b79 same-art keeps the image, b0479fcc BACKROOM watermark, 8206d5ea big icons plain) each carry a red proof; their Gate runs were not watched.
- Not compiled for iOS here (Linux, no Swift): every phone check is in docs/maintainability-map/mac-owed.md (search "Dec 14").

## Open
- Boiling-line icons (owner via manager, Dec 14): handed to a fresh session; nothing built.
- Lock-screen artwork on a same-art song change: not changed (`Covers.lockScreenStill`, a new MPMediaItemArtwork per song); check on the phone whether it flickers.
- Watermark sits under sheets (no pass-through window).
- Migrations 20261214120000 (notifications: past_recap rows) and the place-name work wait for the owner's OK to go live; see TODO.md "Notifications sync" and "Place names".
- The owner may still want Add to Library back in Now Playing's ••• menu (answered "leave as is" on Dec 14).
