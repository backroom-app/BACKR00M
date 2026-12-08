# Handoff: UI library (Dec 8)

Branch `claude/ui-library-design-variants-lhs27u`, pushed. Notes on every decision: `docs/ui-library/README.md`. What to check on the phone: TODO.md, "UI library" and the profile photo lines under "Speed".

## Done
- Every owner-approved UI library decision is built in the app (Sonnet helpers, merged here): empty Library with two red buttons, pins (first tap plays, Edit Pins, Pin History), album buttons fly into the top bar (with +), artist page tabs (All, Albums, Singles & EPs, Compilations, Features) with a year index, Stats graph replacing the totals plus a hold card with covers, Search "Your Genres" cards, playlist rows, Settings account card with storage line, profile photos.
- "Import Audio" in title case everywhere.
- The review artifact is retired (owner: "Artifact don't matter anymore").

## Confirmed by the owner
- OK to apply migrations 20261208100000 (my_storage) and 20261208110000 (profile photos + delete-account function). Not applied: the session has no Supabase sign-in, and they go after the Dec 6-7 migrations, which the owner has not clearly OK'd.
- Builds run on GitHub Actions (`.github/workflows/ipa.yml`); the Mac was wiped.
- Standing rule: end every turn with a 2-4 line update to the manager session (session_017c3W6tBcPbPrnZug41sr8X) ending in NEXT / NEED lines.

## Next
1. Get the GitHub build green: read the latest run for this branch (`gh api "repos/backroom-app/BACKR00M/actions/runs?branch=claude/ui-library-design-variants-lhs27u&per_page=1"`), pull the job log, fix errors, push, repeat. Build 1 failed on one missing brace (fixed); build 2 was running at handoff.
2. Before each push, a Linux syntax check catches brace slips: install the Swift 6.2 Ubuntu 24.04 toolchain from download.swift.org and run `swiftc -parse` on changed files. zsh, rsync, Postgres 16 and Deno are needed for the gate scripts.
3. When this branch meets the rename branch (claude/backroom-rename-access-22gzul): merge, run `python3 scripts/rename-to-backroom.py`, commit. Don't add new BACKD00R or AppleMusicReplica names.
4. Don't merge to main; the manager session sets the order.
