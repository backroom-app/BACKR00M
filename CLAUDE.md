# AppleMusicReplica (Backroom)

Run `./gate.sh` before every commit. Build and install only with `scripts/sign-install.sh`.

## Rules and what enforces them

| Rule | Enforced by |
|---|---|
| Action buttons use `.buttonStyle(.universal)` or `.universalCompact` | swiftlint `one_action_button` |
| Settings rows use the default chevron (`RowChevron` or `NavigationLink`) | swiftlint `no_custom_row_chevron` |
| A setting and its description sit in `SettingRow` | swiftlint `one_setting_row` |
| No "leak" wording in app text | swiftlint `no_leak_wording` |
| No waiting a fixed time to cover timing bugs | swiftlint `no_delayed_call` (Chroma port exempt) |
| No hiding glitches with alpha 0 | swiftlint `no_hide_by_invisibility` |
| Colors come from the shared app colors | swiftlint `no_raw_color` |
| Toolbars and confirmation popups never get the tint or accent color (existing cases listed in `scripts/toolbar-no-tint.baseline`) | `scripts/toolbar-no-tint.sh` (run by `gate.sh`) |
| The whole app compiles before any commit (existing Now Playing errors are warnings only) | `scripts/app-typecheck.sh` (run by `gate.sh`) |
| No new code comments | pre-write hook |
| Settings preview cards read app settings from `FileDefaults` | `SettingsPreviewTests` (needs device test signing; not run yet) |
| Views/Settings/Chroma is a literal port of Chroma's compiled settings code | judgment: port from the disassembly, don't redesign |
| Notes have one start point (the 'Start here' file below), no old bundle id, and no links to missing notes; every build script mounts the Metal tools first | `scripts/notes-check.sh` (run by `gate.sh`) |
| Finish every item of a multi-item request before reporting | judgment: checklist with every ask, report only when all are done |

Start here: `docs/mcui-notes/HANDOFF-2026-11-23.md`

@TODO.md
