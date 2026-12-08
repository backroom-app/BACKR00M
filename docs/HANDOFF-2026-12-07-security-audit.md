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

Later the same day:

- **Profile card** (`20261207121200`). Signed-in users can read only the public card of other profiles (id, handle, name, avatar key, profile song, favorites), not school or sign-up time, and can change only handle, name, profile song and favorites. School is set only through `set_school` (once every 30 days), and a new member of a school sees only weeks that start after joining. New server functions are callable by nobody until a migration grants them (Postgres used to let anyone call a new function), and leftover sequence rights and grants with no row rule behind them are gone.
- **Exposure guard.** `supabase/tests/no_data_exposure.sql` fails if any table loses row level security, anon gets any right, a grant has no row rule, a rule ignores the caller, a new SECURITY DEFINER function is callable by users without review, a server-only table becomes writable, or a profile column joins the public card. It also seeds a row in every table and checks a stranger sees none of them. 16 sample bad migrations each make it fail.
- **Pro** (`20261207121300_lantern.sql`, see "Pro" below).
- **Free storage only for real accounts** (`20261207121400`). The free 1 GB goes only to an account whose email is confirmed and that is not anonymous; paid and granted plans keep their storage. This matters once "Confirm email" is on.

### Edge Functions and Worker

- **sign-upload.** Accepts only the audio types in its list (an object-key lookup no longer matches `toString` and the like). It maps the database's quota and account-deletion refusals to 413 and 409.
- **sign-upload and finish-upload.** Refuse an unconfirmed or anonymous account with 403 "confirm your email first" before any other work. Their steps moved into `handler.ts` with Deno tests.
- **delete-account.** Calls `begin_account_delete` first and answers 409 "try again in 15 minutes" while an upload may still land.
- **stripe-webhook.**
  - Rejects signatures older than 5 minutes.
  - Records a sale only when `payment_status` is `paid`.
  - Handles `checkout.session.async_payment_succeeded`.
  - Its rules moved to `events.ts` and its steps to `handler.ts`, with Deno tests.
  - Anyone can call it (Stripe sends no Supabase sign-in), so a call with no secret set, no signature header or a stale signature time is refused before the body is read, a body over 1 MB is refused with 413, and the signature is checked over the bytes as sent.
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

### Pro (code name Lantern)

Pro is decided on the server and proven to the phone with a signed pass, so editing a file, a setting or the clock cannot unlock it. The design is in the first commit messages (`git log c64a5fa8..ca8aa348`).

- **Server truth.** `public.entitlements` is written only by the database itself, from Apple purchases (`apple_transactions`, one original purchase belongs to one account forever) and operator grants. Refunds and revocations take Pro away; lifetime survives a monthly plan ending; sandbox (TestFlight and App Review) purchases give only the pass, for at most 7 days. Users can read only their own row and call none of the new functions.
- **Apple.** `lantern-claim` checks the App Store's signed transaction against the pinned Apple Root CA G3 (fingerprint checked; every check fails closed on a mismatch), the bundle id, the product list and that the purchase was made for the signed-in account (appAccountToken). `apple-notifications` takes Apple's server notifications (renewals, expiry, refunds) the same way; replays change nothing.
- **The pass.** `lantern` hands a signed-in device a pass signed with an Ed25519 key that lives only in a Supabase secret: user, device, features, valid at most 7 days, and the nonce the app sent with the request, if any. Free users get none. A device cap of 5 per account and at most one request per device every 30 seconds.
- **The app** (`Backend/Support/Lantern*.swift`) checks the pass's signature, user, device and dates on every use, keeps it in the Keychain on this device only (never in Files, settings.json or UserDefaults), refuses a clock moved back, and asks for a new one about once a day. Purchases go through StoreKit 2 with the account id attached and are finished only after the server answers. No paywall or feature uses it yet; `Lantern.allows(.extras)` is the one check. Neutral names only: the gate refuses words like isPro or premium anywhere in the app, plan keys in settings, and StoreKit or pass code outside the Lantern files.
- **After the break-it review (app side).**
  - Replay: the app keeps the newest issue time it has accepted and takes only a strictly newer pass, and such a pass only ever raises the "last time seen". So an old pass handed back by a proxy, or one fetched straight from the server while paying, cannot turn the extras back on with the clock set back. Both survive a reinstall (only the pass is forgotten). A clock once set ahead is healed by the nonce (below).
  - Paused clock: the last time seen is saved with the phone's running time (it keeps counting while the phone sleeps and cannot be set). Until the phone restarts, the time that really passed is added, and the saved time follows it during use (at most a minute behind), so a clock held still no longer stretches a 7-day pass. A restart is covered by the next point (the first version of this fix kept only the time a session began, which a restart before each session turned into endless extras).
- **After the second review (app side, Dec 7).**
  - Restart rule (decided: security over offline use; the owner can reverse it, TODO line): after a restart, a held pass counts only once the server has answered since; the launch after a restart asks even inside the quiet time when a pass is held; offline after a restart means no extras until a foreground with the network on. This round saw a restart only by the running clock going down, which the third review got around by waiting (below); its claims that the launch after a restart always asks and that the restart attack gives no extras held only while the running clock was below the saved one.
  - Nonce: every lantern and lantern-claim request carries `n`, 16 random bytes as 22 base64url characters, made per request and kept only in memory. The server signs it into the pass (last field, after exp) when sent. A pass carrying the nonce just sent may set the last time seen back to its issue time (this heals a clock once set ahead, the same day: a held pass the clock refuses is now due, so the next launch or foreground asks) and counts after a restart. Any other pass (a replay, an old nonce, an older server's pass with no `n`) keeps the strictly-newer rule and only raises the last time seen.
  - A free user's refresh no longer raises the last time seen (only while a pass is held), so a free user whose clock was once ahead gets the extras after buying.
  - A refresh that crossed a purchase claim drops its late "no pass" answer (a pass was kept, a claim was sent or one is still out), so it can no longer wipe the claim's pass and start the quiet time.
  - Restore ends the quiet time and, when no App Store purchase brings a pass, asks the server at once (an operator grant otherwise waits up to 6 hours after a "no pass" answer).
  - A refused purchase is remembered by its original transaction, so monthly renewals of a purchase with no account token no longer fill the list and bring back a refused claim at every launch (one claim a week).
  - What a reinstall, sign-out and Restore do now: a reinstall forgets the pass, the quiet time, the refusal memory and the "heard from the server" note (`lantern.g`), and keeps the install id, the newest issue time and the last time seen; sign-out forgets the pass and the note and ends the quiet time; Restore is above.
  - The guard also catches StoreKit imports with an access level, `@_spi(..)` or after a semicolon, "lantern" in multi-line strings, and an allowed answer kept in a stored property or global (same or next line, or a closure run once) or saved from a local with `.set(` a few lines later; it no longer refuses a computed `static var`, StoreKit's PurchaseIntent and purchase dates inside Lantern*.swift, or AirPods Pro, ProRes and ProMotion.
  - The red proof for 89c74b70 came from an earlier draft of its tests; the reviewer checked the committed tests red on a seam copy. The device tests now run a copy of Lantern+Device.swift with a settable clock (wall and running time), one process per launch.
  - Fewer calls: the 6-hour quiet time after a "no pass" (or "too many devices") answer is kept in the Keychain, so a signed-in free user is not asked at every launch. A new pass, sign-out, a reinstall, any purchase and Restore end it; the launch after a restart asks even inside it when a pass is held.
  - Purchases: a claim that fails (server or network) is tried again at the next foreground or sign-in, and its answer is the pass. A purchase the server refuses (403: no account token, another account's, sandbox turned off) is no longer finished: StoreKit keeps it, the app sends it again once a week or when the user taps Restore. "Belongs to another account" (409) is still finished.
  - The Lantern guard now also catches a saved or kept `Lantern.allows` answer, plan words inside names and strings (proUser, "Backroom Pro", trialEnds, tier, purchased, paidUntil, subscriberSince) and StoreKit imports in any spelling.
- **After the third review (app side, Dec 7).**
  - Boot time: a restart was seen only when the running clock was below the saved one, so restarting, waiting until the running clock passed the saved value (small when the last real pass came soon after a restart) and setting the clock just past the last real pass kept the extras every day, with no call at all. Now the app reads the kernel's boot time (`sysctl` CTL_KERN / KERN_BOOTTIME; off Darwin and if the read fails, wall clock minus running clock) and saves it with the last time seen (`lantern.b`: time, running clock, boot time) and with the note of the last server pass (`lantern.g`: issue time, running clock, boot time). Not the same boot: the running clock below the saved one, or the boot time more than 2 s off either saved one. The check runs before the last time seen is saved again, so a restart seen once sticks until the server answers. The reviewer's attack, offline or with the server saying no pass, launch-checked or checked every minute, now gives 0 days, and the launch asks.
  - What a clock change does: iOS moves the reported boot time whenever the clock is set, so setting the clock by hand without a restart counts the same as a restart: the held pass waits for the server (one call at the next foreground; offline, no extras until online). For an honest user, automatic network time that steps the clock by more than 2 s in all since the last server pass costs one call; small corrections (and sleep) should not move the boot time (not checked on a phone; see the boot check in TODO). Why 2 s: above the sub-second steps expected of a phone that syncs (also not measured), small enough that someone setting the clock by hand has to land within 2 s.
  - Still not seen: reading the old boot time to the second (a system-info app), restarting, waiting until the running clock is past the saved one and setting the clock so the boot time lines up within 2 s again, after every restart (closed by the boot id in the fourth round, below). `kern.bootsessionuuid` would close it if the app may read it (phone check, TODO); otherwise a cap on cold launches per held pass would bound it.
  - Only a pass carrying the nonce just sent writes `lantern.g`. A newer pass from anywhere else (fetched straight from the server while paying and handed back through a proxy, with no `n` or another request's) is still kept and raises the last time seen, but no longer brings the extras back after a restart or clock change. So the server's `n` is now required for that (contract change); the app and the lantern functions go live together.
  - A reply counts as fresh only within 60 s of running time of its request (each request is an `Ask`: nonce plus the running clock when sent); a later one falls back to the newer-pass rule. CreateService gives the lantern and lantern-claim calls a 30 s limit through `Work.deadline`, so trickled bytes cannot keep one open for days.
  - Privacy manifest: `NSPrivacyAccessedAPICategorySystemBootTime` with reason 35F9.1 (time between events in the app; the boot time never leaves the phone). Apple's list names `systemUptime` and `mach_absolute_time()`; kern.boottime and the monotonic clock tell the same thing (when the phone started), so the one entry covers them. `scripts/tests/boot-time-reason.test.sh` (gate) fails if app code reads any of them without that entry.
  - Guard: a new check refuses `Lantern.allows` assigned to an existing name (`on = ..` in a method or `.onAppear`, `self.on = ..`, `x.y = ..`, `_on = State(initialValue: ..)`, the next line or split after `Lantern`, and a local holding the answer copied into a name); the stored-property check also catches `= Lantern.allows` starting the next line, `= Lantern` / `.allows(` over two lines and generic types with a where clause; a closure handed to a type and a property observer that asks each time are allowed; `"""` in a comment no longer confuses the string reader. Each planted case must now be reported under the check meant for it.
  - The once-a-minute save test counts saves (600 checks 6 s apart: about 60 saves); the old check could not fail.
- **After the fourth review (app side, Dec 7).**
  - Boot id: the boot time could be lined up again (read the old boot time with a system-info app, restart, set the clock so the boot time matches within 2 s, wait until the running clock passes the saved one), which kept the extras without limit for features checked within a minute of opening and at every check after restoring a same-phone backup. Now the app reads the kernel's boot id (`sysctlbyname("kern.bootsessionuuid")`, a string that is random at every start; `Lantern.currentBootID()`, nil off Darwin or if the read fails) and saves it as a fourth part of `lantern.b` and `lantern.g` (time, running clock, boot time, id; the 1- to 3-part forms still read, as "no id"). When both the saved mark and now have an id, it is the same boot only if the ids match and the running clock is not lower; the boot time is not compared, so a clock change or a network-time step is no longer a restart (the running clock still refuses a clock set back more than 5 minutes). When either side has no id, the boot-time rule with 2 s slack decides, exactly as before. A new or first-read id is saved at once. Device tests run every step twice, with the id read and unreadable (`LANTERN_BOOT_ID`); a restart in the tests now also makes a new id. With the id: the lined-up attack (checked at launch or every minute) and the backup restore before each 3-hour session give 0 days, every earlier attack still gives 0, and a 2.5 s step mid-session costs nothing. Without it, the old steps pass unchanged and one step pins the fallback's known limit. No launch cap yet (owner, TODO).
  - A clock change asks the server again: `Lantern.start()` watches `NSSystemClockDidChange` (posted on any wall-clock set) and starts one ask, and `allows()` starts one when it finds a held pass that the restart rule is still holding back (it still answers at once). Both go through `askSoon()`: one ask in flight at a time and none within 30 s of the last (`askGap`), so a screen checking often makes at most one call every 30 s. Before, nothing asked until the next launch or foreground, so a network-time step of more than 2 s (fallback) turned the extras off for the rest of the session even online. Device tests: in the fallback, a 2.5 s step mid-session online gets the extras back right after that ask (by the notice, and by a check when no notice comes), and offline they stay off until online, then return at the next check; with the id the same step makes no call; the network coming back while the app stays open after an offline restart brings the extras back without a new foreground.
  - Not checked on a phone: that the app's sandbox may read `kern.bootsessionuuid`, and that sleep and small network-time corrections leave `kern.boottime` alone. Without the id, the lined-up attack gives unlimited days for features checked within a minute of opening and every check after a same-phone backup restore; that is why the id matters. Debug builds now write a "boot check" line to the touch log at each launch and at each clock-changed notice (kern.boottime, the running clock, and whether the id was read, never the id); TODO has the 3-day check in Wi-Fi only, cellular with data off and airplane mode. If the id cannot be read, the next step is a cap on cold launches per held pass (owner picks it).
  - Privacy: the boot id and the boot time never leave the phone; the lantern requests carry only the device hash and the nonce. Apple's required-reason list (read Dec 7: file timestamp, system boot time, disk space, active keyboards, user defaults) does not cover `kern.bootsessionuuid`, so the manifest gets no new entry; the boot-time entry stays for kern.boottime and the running clock.
  - Guard: `scripts/lantern-one-path.sh` now also catches true, false, toggle() or &name set on an existing name (not a local declared in the block) in the first 6 lines of an if, switch or while on `Lantern.allows` or its else; `.append(`, `.insert(` and `.updateValue(` of `Lantern.allows`; a tuple local, global or stored property holding it; `import StoreKit` after or around block comments, or with import and StoreKit on two lines; "subscription" inside a longer name (Lantern*.swift may use StoreKit's SubscriptionInfo, SubscriptionPeriod, SubscriptionOffer, subscriptionGroupID, subscriptionPeriod, subscriptionStatus, manageSubscriptionsSheet and showManageSubscriptions; plain `subscription` / `subscriptions`, as in Combine, stays allowed); and StoreKit's view modifiers and App Store sheets (`.manageSubscriptionsSheet`, refund and offer code sheets, store views) outside Lantern*.swift, since one StoreKit import makes them reachable everywhere. Its message names what it cannot tell apart and needs review by hand: other values set inside such a block, and names set after `guard Lantern.allows(..) else {..}`. 25 new plants, each caught under its own heading; the app's files pass.
- **Storage after a plan ends.** Uploads above the free 1 GB stop playing 30 days after a paid plan ends or at once after a refund (`sign-play` answers 402); nothing is deleted.
- **Uploads.** At most 600 new tracks an hour and 2,000 in total on the free plan (50,000 paid).
- **Release builds** strip symbols (`scripts/release-strip.sh` keeps it that way; Debug untouched).
- **Limit.** A patched app on a jailbroken phone can skip any check on the phone. Only server features (storage, sharing) are truly locked, so keep offline Pro features few.
- **Server fixes after the break-it review** (twelve more migrations, `20261207121500` to `20261207122600`; rules tests in `supabase/tests/lantern_*.sql`):
  - The pass public key ships inside the function code (`_shared/lantern-pub.ts`). `lantern.pub` is gone: a deploy uploads only files the code imports, so every paid pass answered 500. The commit that did this (e6400848) changed the Deno test without writing the red it saw into its message; a later review ran that test on the commit before and it failed there ("does not provide an export named 'LANTERN_PUBLIC_KEY'"), so it was red first. The history is left as it is.
  - `supabase/config.toml` sets JWT checking per function: off for `apple-notifications`, `stripe-webhook` and `sign-play` (they answer callers with no sign-in), on for the rest. `scripts/tests/function-deploy.test.sh` keeps it so. A plain `supabase functions deploy` reads it; the Supabase MCP deploy tool does not. The file holds only function settings: never run `supabase config push` with it, because the CLI would offer to push its defaults over the live Auth and API settings (Confirm email, redirect list).
  - Refunds take away only the refunded period: a refunded older month keeps the month paid now. A later or replayed message about the refunded purchase cannot undo a refund; only a newer, unrefunded one can. An old refunded lifetime no longer turns later normal plan ends into refunds. A refund that comes late still removes the 30 days of playing. A grant's own storage size ends with the grant.
  - Sandbox (TestFlight, App Review) gives one account 7 days in total, however many sandbox purchases it claims. A new account starts its own 7 days. A pass from sandbox time ends when that time ends: `lantern_state` says when the end it gives is sandbox time (`sandbox`), and the pass then gets none of the 3 grace days a paid plan's pass gets (migration `20261207122400`; redeploy `lantern` and `lantern-claim`). When the account also has a paid plan, `lantern_state` answers the sandbox end only when it is at least 3 days after the paid end; otherwise it answers the paid end, so the pass is never shorter than the paid plan's own (its end + 3 days; migration `20261207122600`). Those 3 days and `GRACE_SECONDS` in `_shared/lantern.ts` must change together.
  - Sandbox gives only the pass (migration `20261207122000`). The plan row is worked out from real (Production) purchases and grants only; sandbox time sits next to it in `entitlements.sandbox_until`, and only `lantern_state` (the pass) reads it. So during and after a sandbox plan, storage stays at the free 1 GB, the track cap at 2,000, and playing follows the free rules: a sandbox purchase after a real refund no longer brings back 30 days of playing past 1 GB, and an account that never paid still counts as never paid. Until `APPLE_ACCEPT_SANDBOX=0`, any new account still gets 7 days of the offline extras through TestFlight.
  - Accounts that never paid (no plan, no grant, no Apple purchase) keep playing every track they already uploaded, also past 1 GB (uploads from the 10 GB days, Nov 9-24) and with an unconfirmed email. New uploads still stop at their limit. Anyone who ever had a plan or a grant keeps the 1 GB rule.
  - Grants are given, changed and ended only with two server-only SQL helpers (migration `20261207121900`), which write the row and recompute the plan in one step, so a purchase the user is still paying for takes over at once when a grant ends or is shorter: `select * from public.set_grant('<user id>', 'pro', '<end>', <bytes or null>)` (the end within the next 10 years, never `'infinity'`, migration `20261207122300`; `'lifetime'` with a null end; null bytes means the plan's own size) and `select * from public.end_grant('<user id>', 'now')` (playing past 1 GB stops at once, except for the days the user's own ended plan still has: 30 days from that plan's end, none if it was refunded; migration `20261207122500`) or `'lapse'` (30 days from the grant's end, like any lapsed plan, never less than the user's own plan still has). `end_grant` refuses a grant that has already ended, by `end_grant` or by its own end date (its 30 days already run from that end), so running it twice gives no new 30 days (migration `20261207122200`). Both answer with the plan the account has now. A grant never lowers what the user pays for: while a real purchase is live, storage is the bigger of the grant's size and the purchase's (50 GB monthly or yearly, 75 GB lifetime), so a small grant (a 1 GB guest pass, say) on someone who buys gives them the full size until the purchase ends (migration `20261207122100`). Never edit or delete the row by hand: an edited row is not recomputed until the next Apple event (up to a year), and a deleted row counts as never paid.
  - Free asks for a pass read the plan first and never touch the device list, so they write nothing and take no device place (a free account seen on 5 phones that buys on a 6th no longer gets "too many devices"). Paid asks keep the 5-device cap and the 30-second rule. Devices not seen for 60 days are removed when that account next asks (after 30 days they already take no place).
  - The exposure guard fails if any read rule on `entitlements` shows a row to anyone but its owner (a friend and schoolmate is checked).
  - The key check (`scripts/lantern-key-leaks.py`, run by `lantern-key.test.sh`) reads every file git tracks. It always catches a tracked key file (`.der`, `.key`, `.p8`, `.pem`, `.p12`, `.pfx`, `secret.env`), a PEM private key block, a `LANTERN_SIGNING_KEY` value, a JWK (`"kty":"OKP"` with a `"d"`), and the key as PKCS8 DER, both the v1 form openssl writes and the v2 form with the public key attached: in binary, in hex (also 0x or 0X, or split by spaces, line breaks, commas, colons or `\x`) and in base64 or base64url (also wrapped across lines). Next to a key-like name (priv, secret, seed or signing in the 40 characters before it on its line; for colon-separated hex, such as the `priv:` block of `openssl pkey -text -noout`, the line above counts too) it catches a 32-byte seed in base64, base64url or hex (also 0x), unless it looks like filler (base64 without a digit, a capital and a small letter, or with under 20 different characters; hex with under 10). Once `lantern-pub.ts` holds the real key, it also works out the public half of every seed it can read in a text file and fails on the one that matches, whatever it is called. It reads a 32-byte seed or a 64-byte secret key (the seed then the public key, as tweetnacl and libsodium keep them) in base64, base64url or hex (also 0x); a seed as colon-separated hex; and a seed, a secret key or the DER (48 or 83 bytes) as hex pairs split by spaces or line breaks, as `\x` escapes (a bare run, or a quoted string read like a Python bytes literal) or as a byte array in hex or decimal (also with Rust's `u8` suffix). It does not read: while `lantern-pub.ts` still holds the placeholder, a seed or secret key with no key-like name just before it; a value inside a longer run of bytes (it reads runs of exactly those sizes) or in a hex dump with offsets or groups of 4 or more digits (xxd, hexdump); a seed or secret key in base64, or in hex not split into pairs, wrapped across lines; a value built from pieces or split over several strings; other encodings (base32, base58, base85, strings with octal escapes only, encrypted or compressed files, OpenSSH's key body without its BEGIN line); anything the public-half check would read in a file with a NUL byte in its first 8,000 bytes (a binary file; the other checks still run there); and files git does not track. So never paste the key anywhere. `*.der` and `secret.env` are gitignored. A key that reached git must be replaced with `scripts/lantern-key.sh --rotate`.
  - Apple checks refuse a JWS header over 16 KB before reading it (Apple's is about 5 KB), so junk sent to `apple-notifications` costs well under a millisecond.
  - Nonce. `lantern` and `lantern-claim` take an optional `n` in the JSON body (16 to 43 base64url characters, else 400 "bad n") and sign it into the pass as its last field (`...,"exp":...,"n":"..."}`). Without `n` the pass is exactly as before, so older app builds keep working. The app sends 16 random bytes as 22 characters and trusts a pass whose `n` is the one it just sent as fresh from the server, which lets a clock once set ahead heal.
  - Buying while a pro grant runs: a purchase whose period ends after the grant takes over at once and the grant's own storage size goes with it; if that purchase is refunded, the grant is gone too (owner decision in TODO).

### Privacy on the phone

- **Logs.** Song titles, artists, addresses, file names and module output are private in the phone's log; errors show only their kind and number (`SafeLog.error`); no `NSLog` outside Debug. A lint rule and `scripts/release-nslog.sh` keep it so.
- **Secrets.** The sealed secrets file moved from the Files-visible Documents folder to Application Support (not backed up). The Last.fm username and key and module storage are sealed too, not in UserDefaults. Secret module settings are typed into a hidden field. Create and Social use their own web session with no shared cache or cookies.
- **Saved files.** A song length that is not a real number no longer stops a whole file (Library, playlists) from saving.
- **Slow input.** Song, artist and album names are capped at 500 characters where they come in; the "feat." split and artist credit split stay fast on any input; the duplicate check skips files over 20 minutes or 1 GB and stops retrying a pair after two failures.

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
   - the 32 migrations from `20261206220100` on, in order (the last fifteen: profile card, Pro, free storage only for confirmed accounts, and the twelve Pro fixes `20261207121500` to `20261207122600`), before the speed migrations from `20261207130000` on (they touch no Pro table or function; if those go first, `supabase db push` needs `--include-all` for these older ones);
   - deploy `sign-upload`, `finish-upload`, `delete-account`, `stripe-webhook`, `sign-play`, `lantern`, `lantern-claim` and `apple-notifications` with `supabase functions deploy <name>` from the repo, which reads `supabase/config.toml` (JWT checking off for `apple-notifications`, `stripe-webhook` and `sign-play`, because their callers send no user token). If you deploy through the Supabase MCP instead, pass `verify_jwt: false` by hand for those three;
   - redeploy the weekly-recap Worker.
2. **Pro setup** (once the paid Apple account exists):
   - run `scripts/lantern-key.sh` once: it makes the pass key, sets the private half as a Supabase secret and writes the public half into the app and the server; then deploy `lantern` and `lantern-claim`;
   - create the products `backroom.lantern.month`, `backroom.lantern.year` and `backroom.lantern.keep` for the app id `backroom.backroom.backroom` (Debug builds use another id, so buying works only in TestFlight or sandbox builds);
   - point App Store Server Notifications (version 2) at `/functions/v1/apple-notifications`, then check they arrive: call Request a Test Notification and then Get Test Notification Status in the App Store Server API (it needs an In-App Purchase key; SUCCESS means the function answered 200), or look for a 200 (not 401) on `apple-notifications` in the Supabase function invocation log. A test notice is answered "ignored" and writes nothing to the database. Refunds reach the server only this way (or when the app claims the purchase again), so if notices fail, a refunded user keeps Pro. A later safety net: a daily job that asks Apple's App Store Server API for the refund history of accounts with a plan (needs an In-App Purchase key as a Supabase secret); not built;
   - TestFlight testers get 7 days of the pass in total per account from sandbox purchases, with free storage (a new account starts again); give real testers a grant instead (`set_grant`, above), and set the secret `APPLE_ACCEPT_SANDBOX=0` once TestFlight testing ends;
   - decide which offline features Pro unlocks and design the paywall; update the App Store privacy answers (purchases: yes);
   - after deploying, check: a paid account still gets a pass and a 6th phone gets "too many devices"; a free account used on 5 phones can buy on a 6th; refunding last month keeps the current month; a never-paid account's old large uploads play; a TestFlight account's pass stops working offline when its 7 sandbox days end; once the app build with the nonce is on phones, a phone whose clock was set ahead gets its extras back after one online refresh.
3. **Stripe dashboard.** Add `checkout.session.async_payment_succeeded` to the webhook's events.
4. **Supabase Auth settings.**
   - Turn on "Confirm email" (already in TODO).
   - Email quota: sign-up, code and reset mails come out of one project-wide allowance that anyone can spend. Use your own email sender (custom SMTP) with its own limit. A CAPTCHA (Cloudflare Turnstile) would stop scripted sign-ups, but the app has to send a CAPTCHA token first (not built); turning it on before that breaks sign-in.
   - Email code length: raise it from 6 to 8-10 digits and shorten how long a code lasts, only after the build that accepts longer codes is on phones (older builds cut codes to 6).
   - Spend cap: keep Supabase's spend cap on, or set usage alerts. `sign-play` and `stripe-webhook` must answer callers with no sign-in, and Edge Functions have no built-in rate limit, so a flood of calls uses up the project's function allowance.
   - Check the redirect allowlist.
   - Plan the switch of email links to PKCE: today the tokens arrive in the `backroom://` link, and any app that claims the scheme could read them.
5. **Exposed schemas.** `social_private` should stay out of the API's exposed schemas. Its helpers take any user id and answer yes or no, but signed-in users no longer have USAGE on the schema (migration `20261207121100`), so they cannot call them by name even if it were exposed; the row rules still use them.
6. **Supabase MCP.** `.mcp.json` gives every agent session write and deploy rights on the live project while agents read rows any user can write (reports, messages). Add `read_only=true` to its address and switch it off only to apply migrations, or put an ask rule on its write tools.
7. **Git history.** It still holds the mitmproxy CA private key and a Spotify login reply. The owner chose to keep history (Nov 30). Remove the proxy certificate from the phone and Mac, and change the Spotify password; both are already in TODO. Purge history before the repo is ever shared.
8. **Reactions.** The app does not send reactions to the server yet. When it does, the "no" stamp needs a value in the server's reaction list (migration `20261207120300`); the seven emoji stamps are already there.
9. **Share links.** `sign-play` gives a one-hour play address and never checks `allow_download`. Decide whether a no-download link should get a shorter address.
10. **School charts.** One person's plays can put any song at the top of their school's chart. Decide on a per-person cap or a minimum number of listeners.
11. **Takedowns.** Taken-down tracks keep their audio file in R2.
12. **Modules.**
    - Ask before a module with the same id from a different address replaces an installed one (today it starts with empty settings and storage instead).
    - Limits for what a module may keep (its storage) and fetch (response size), and a time limit for loading a script. A tight limit could break real modules that cache large scripts, so the session left them for a decision.
13. **Debug sign-in.** Debug builds use a fixed password for test accounts on the live project.
14. **Haiku relay.** Decide whether helper requests should go to the third-party model at all.
15. **Edge Function packages.** No `deno.lock` pins the `npm:` and `jsr:` imports.

## Speed

A speed sweep (Dec 7) read the app and backend for slow loading and wasted work. 73 leads were found, and 71 survived a second check. The ranked list, with what each costs and why, is in `docs/speed-2026-12-07.md`. Seven fixers then worked in parallel (library, playback, launch, backend, Search and artists, history, screens), each with a review and a fix-up, and their branches were merged. `git log --merges --grep "Merge speed fixes"` lists them.

- Not compiled for iOS. TODO "Speed" lists the Mac steps and the phone checks.
- `AMR_OPTIMIZE=1 scripts/sign-install.sh` builds Debug with `-O` in its own build folder. Measure album and artist page timings that way before chasing them further; every install so far was unoptimized.
- Held back on purpose: Play History's smaller file layout (branch `speed-history-format`), because a build from an older branch cannot read it. The moving lock-screen cover and the cover-size decode leads went into artwork round 4 instead.
- Backend: three new migrations (foreign-key indexes, the weekly recap in one pass, `friends_listening` and `find_people`) and faster sign-play, delete-account, sign-upload and finish-upload. Same rule as the rest: tested locally only, applied only with the owner's OK. sign-upload must go out after migrations `20261207120400` and `20261207121300`.
- Leads not done: switching the app's Social reads to the new functions (after the migration is live), the Apple catalog API for artist pages (read the per-part timings first), and the preload choices in TODO.
