# Hand-off 2026-12-07: security audit and fixes

Branch `claude/weekly-usage-cleanup-5jsojs`. The audit read the code at 07b08288, the end of the Dec 6 bug sweep (docs/HANDOFF-2026-12-06-bug-sweep.md). `git log 07b08288..` lists every fix; each message says what changed in plain words.

## Before anything else

Nothing here was compiled for iOS. The session ran on Linux: changed Swift files were parsed and linted, the new Swift tests that need only Foundation were built and run, and the fix agents type-checked the app code they changed against small stand-ins for the iOS frameworks. A separate review then read every changed Swift file against the iOS calls it makes and found no compile errors; that is a reading, not a build. On the Mac:

1. `./gate.sh` (it compiles the whole app through `scripts/app-typecheck.sh`). Fix any compile error first.
2. `scripts/sign-install.sh`, then the phone checks in TODO.md under "Security audit".
3. Nothing reached the live backend. The new migrations, Edge Functions and the Worker change wait for the owner's OK (list below).

## How the audit was run

Cloudflare's security-audit skill (github.com/cloudflare/security-audit-skill), deep profile, all six phases:

1. A map of the app, backend and tooling and their trust boundaries.
2. Two waves of hunters, one per area, each given a list of things to check.
3. A fresh verifier per lead that tried to disprove it.
4. One `findings.json` record per lead: confirmed, needs validation or rejected.
5. A second fresh verifier per kept record.
6. The reports.

The machine could not run iOS code. The owner agreed to a compromise: the Swift and Edge Function findings rest on reading the code, and the database findings were reproduced on a throwaway local Postgres with every migration applied. No deployed endpoint or real account was contacted.

The full report is in `docs/security-audit-2026-12-07/` (REPORT.md, FINDINGS-DETAIL.md, NEEDS-VALIDATION.md, findings.json, coverage-ledger.json).

## What changed

### Database (new migrations, local only)

The 12 migrations `20261207120000` to `20261207121100`, on top of the five Dec 6 ones:

- **Abuse limits.** They count only the caller's own rows. Before, inserting a row for someone else revealed their count.
- **Plays daily cap.** It counts by when a play was saved, not by the `played_at` the app sends.
- **Blocks.** Changing a block row ends the friendship too. Update on blocks is also revoked.
- **"Messages from: Nobody".** It also stops free-text reactions. A reaction to a listen must be one of the seven stamps and must match the sender's real current song.
- **Storage plan.** It is checked inside the database with a per-user lock, so parallel uploads cannot overshoot it (`sign-upload` answers 413).
- **Account deletion and uploads.** They can no longer overlap. `begin_account_delete` refuses while an upload from the last 15 minutes may still land, and new uploads are refused once deletion starts.
- **Unused table rights.** truncate, references and trigger are taken from signed-in users on every table, now and in the future. Share links accept only the columns the app writes.
- **Row shape and size.** Profile song and favorites have a set shape and size (at most 4 favorites, 1,000 characters). Avatar key, track artist and duration are bounded. These checks are `NOT VALID`, so old rows are kept but every new write is checked.
- **Friend requests.** Cancelled requests still count toward the daily 100.
- **Ghost mode.** Turning it on deletes the shared song on the server.
- **Reactions.** One friend can send at most 100 a day to the same person.
- **Helper checks.** Signed-in users can no longer call the `social_private` helpers (friend, block, ghost checks) by name; the row rules still use them. The old test checked the helpers' former `public` name, so it could never fail.

The rules tests now run on a throwaway local Postgres in the gate (`scripts/supabase-rules.sh`; skipped when the machine has no Postgres).

### Edge Functions and Worker

- **sign-upload.** Accepts only the audio types in its list (an object-key lookup no longer matches `toString` and the like). It maps the database's quota and account-deletion refusals to 413 and 409.
- **delete-account.** Calls `begin_account_delete` first and answers 409 "try again in 15 minutes" while an upload may still land.
- **stripe-webhook.**
  - Rejects signatures older than 5 minutes.
  - Records a sale only when `payment_status` is `paid`.
  - Handles `checkout.session.async_payment_succeeded`.
  - Its rules moved to `events.ts` with Deno tests.
- **sign-play.** An unreadable share-link expiry counts as expired.
- **Weekly recap Worker.** Never follows a redirect with the service key, and fails on a reply that is not a number.
- **Gate.** Every function is type-checked and the Deno tests run (`scripts/tests/edge-functions.test.sh`; skipped without Deno).

### App

- **Sign-in.**
  - An email link signs in only the account you asked for, within an hour of asking. The app checks the server's email before saving the session.
  - Signing out ends the session on the server (sign out everywhere on account delete) and clears your live song; it retries at the next launch until the server confirms.
  - Create and Social answers are never served from or kept in the web cache.
- **Social.**
  - One bad profile no longer empties Find Friends.
  - Filters take only real account ids.
  - Friend requests Off and Messages from Nobody now reach the server (they were saved on the phone only).
  - A failed ghost mode change is sent again.
- **Keychain.**
  - Saves report failures, and items stay on this device only.
  - The Credentials key is created only when the Keychain has none.
  - Credentials.json is sealed with a fresh nonce on every save.
- **Modules.**
  - Storage and settings are tied to the module and the full hash of the address it came from (before, settings used the id only and storage used 4 bytes of the hash). Both are removed when the module is uninstalled.
  - A refused module stops running.
  - Link, tracker and artwork addresses must be web addresses (no `file:`).
  - A module from a new address drops the old one's saved stream links.
  - A module keeps the name it was added under. One whose script now gives another name, or a name already taken, is stopped and listed as failed; remove it and add it again.
  - What you type into a module's settings (an API key, token or cookie too) is kept in the sealed Credentials.json, not in the plain settings.json the Files app shows. Old values move over at the next launch. Like the Spotify and Last.fm keys, they stay on this phone and do not come back from a backup on a new phone.
  - Tracker song lengths such as "inf" or "1e300" are dropped before a song is added to the Library.
  - A module's song length is kept only when it is a real, in-range number. Before, a length that was not a number or was huge crashed the Library and Now Playing, even after relaunch and after the module was removed. Saved rows are read safely too.
- **Import.**
  - ZIPs get a size budget (free space, total size, entry count), and overlapping or inflated entries are refused.
  - Folder and ZIP import never follow symbolic links.
  - Imported folder names are cleaned.
  - Out-of-range song lengths no longer crash the Library.
  - Silence Trim refuses a FLAC whose last frame is cut short.
- **Search and artwork.**
  - Artist logos are saved under a hashed name and fetched only from Apple.
  - Album covers taken from pages come only from Apple's artwork host.
  - "Open in Apple Music" opens only music.apple.com.
  - Album notes show addresses as plain text.
  - The artwork pass reads only from the Artwork folder.
  - Tracker cache files are named by SHA-256 and checked against their address.
- **Image and video code.**
  - Lyric video motion frames are read only from 32-bit BGRA buffers and claim exactly their rows of bytes; a run of empty frames is skipped at most 30 times instead of recursing; the pixel buffer is kept alive by a token list rather than a hand-balanced retain.
  - Cover colors and the Now Playing backdrop read their drawing bitmaps only while the bitmap is guaranteed alive.
  - Song lengths from Create track rows pass the same range check as every other source.
  - Gated stream hosts match only googlevideo.com.

### Tooling

- **Helper relay.** Answers only local clients, never web pages.
- **Icon lab receiver.** Needs the lab page's origin and this run's key.
- **OTA server.**
  - Serves only the install files.
  - Uploads need the key it prints at start, up to 512 MB.
  - REMOTE-DEV-LOOP.md is updated to match.
- **Build label and installs.**
  - The build label counts new untracked source files as a changed build.
  - `install-commit.sh` removes untracked app files from the install tree.
- **Cleanup.** The marquee package's old Xcode build output is no longer tracked.

## Waiting on the owner

These need a setting, a decision or the live backend, so the session did not do them:

1. **Apply the backend changes**, after the Mac gate passes:
   - the 17 migrations from `20261206220100` on, in order;
   - deploy `sign-upload`, `delete-account`, `stripe-webhook` and `sign-play`;
   - redeploy the weekly-recap Worker.
2. **Stripe dashboard.** Add `checkout.session.async_payment_succeeded` to the webhook's events.
3. **Supabase Auth settings.**
   - Turn on "Confirm email" (already in TODO).
   - Check the redirect allowlist.
   - Plan the switch of email links to PKCE: today the tokens arrive in the `backroom://` link, and any app that claims the scheme could read them.
4. **Exposed schemas.** `social_private` should stay out of the API's exposed schemas. Its helpers take any user id and answer yes or no, but signed-in users no longer have USAGE on the schema (migration `20261207121100`), so they cannot call them by name even if it were exposed; the row rules still use them.
5. **Supabase MCP.** `.mcp.json` gives every agent session write and deploy rights on the live project while agents read rows any user can write (reports, messages). Add `read_only=true` to its address and switch it off only to apply migrations, or put an ask rule on its write tools.
6. **Git history.** It still holds the mitmproxy CA private key and a Spotify login reply. The owner chose to keep history (Nov 30). Remove the proxy certificate from the phone and Mac, and change the Spotify password; both are already in TODO. Purge history before the repo is ever shared.
7. **Reactions.** The app does not send reactions to the server yet. When it does, the "no" stamp needs a value in the server's reaction list (migration `20261207120300`); the seven emoji stamps are already there.
8. **Share links.** `sign-play` gives a one-hour play address and never checks `allow_download`. Decide whether a no-download link should get a shorter address.
9. **School charts.** One person's plays can put any song at the top of their school's chart. Decide on a per-person cap or a minimum number of listeners.
10. **Takedowns.** Taken-down tracks keep their audio file in R2.
11. **Modules.**
    - Ask before a module with the same id from a different address replaces an installed one (today it starts with empty settings and storage instead).
    - Limits for what a module may keep (its storage) and fetch (response size), and a time limit for loading a script. A tight limit could break real modules that cache large scripts, so the session left them for a decision.
12. **Debug sign-in.** Debug builds use a fixed password for test accounts on the live project.
13. **Haiku relay.** Decide whether helper requests should go to the third-party model at all.
14. **Edge Function packages.** No `deno.lock` pins the `npm:` and `jsr:` imports.
