# BACKD00R security audit report

Audited commit: `07b082882ff6fae9bf935ff59073e49fdcd8d73a` (short form `07b08288`) of backroom-app/backr00m. Paths are relative to the repository root, and line numbers refer to that commit unless the text names a later commit.

The report uses these terms:

- **Confirmed finding**: a problem the audit showed with a concrete, bounded reproduction. That is either a run on a throwaway local database, or a complete step-by-step source trace for code that cannot run on the audit machine.
- **Lead (needs validation)**: a likely problem whose outcome depends on a fact the audit could not see, such as a live setting or how iOS behaves. A lead is not a confirmed vulnerability and has no severity.
- **Hardening note**: a change that would make the code sturdier. It is not a finding.

## 1. Run profile

- **Method.** cloudflare/security-audit-skill@c1c8a8c, profile `deep`, all six phases.
- **Completeness.** This was a complete run, not a partial pass. No budget was set. New waves ran until a coverage critic said to stop, and then the separate final-clean critic ran. The limits on what could be executed are listed below and in section 7.
- **Source.** Commit 07b08288 on backroom-app/backr00m, with a clean working tree. Fixes landed afterwards on branch `claude/weekly-usage-cleanup-5jsojs`. Sections 4 and 5 name them.
- **Scope.** The paths reviewed were AppleMusicReplica, Packages/TrackerKit, supabase, website, scripts, AppleMusicReplica.xcodeproj and gate.sh. Wave 2 added the `.claude/` hooks, `.mcp.json`, `ota/` and the git history.
- **Budget and agents.** No budget was set, so there is no planned agent count to compare against. The run used:
  - 30 hunters: 10 in wave 1, 5 in wave 2, 3 each in waves 3 and 4, 2 each in waves 5 and 6, and 1 each in waves 7 to 11;
  - a fresh Phase 3 verifier for every lead;
  - a fresh Phase 5 verifier for every kept record, plus a second independent verifier for every material Phase 5 replacement;
  - 12 coverage critics (one after each wave until one said stop, then a separate final-clean critic).
- **Execution.** The run was sandboxed to source review plus local-only checks. This was a compromise the owner approved, because this Linux machine cannot meet every requirement. There was no OS sandbox and no artifact promotion.
  - The iOS app and the Deno Edge Functions cannot run here, so they were reviewed from source only. A record there could be confirmed only when its whole source trace is deterministic, and its result is then marked "source-derived".
  - The only things actually run were the SQL migrations and dummy-user SQL checks on a throwaway local Postgres 16 (unix socket, no network, through `tools/pgcheck.sh` in the audit workspace), plus plain Node checks of the Cloudflare Worker with its network calls stubbed.
  - No deployed endpoint, provider API or real account was contacted.
- **Prior runs.** None. This is the first run, so no same-source confirmations were carried over and no changed-source revalidations were needed.
- **Deferred units.** None.
- **Out of scope.**
  - Live Supabase, Cloudflare and Stripe settings and state, which are not in the repository.
  - The Apple Now Playing port in Views/MCUI and the Chroma settings port, except where a unit reached them.
  - Third-party module scripts. None are in the repository.
- **Phase 5 re-checks.** Every kept record passed a fresh re-check. Five records had a material replacement and got a second independent verifier:
  - C10 (decodeTrack) was replaced twice and then verified by p5e-01.
  - N13 (implicit flow) was verified by p5c-01.
  - N14 (Debug password) was verified by p5c-02.
  - N18 (helper relay) was corrected, in a non-material way, by p5c-03.
  - N24 (social_private) was corrected, in a non-material way, by p5c-04.

  Both skill validators, validate-findings.cjs and validate-coverage-ledger.cjs, pass.

## 2. Security posture summary

The backend's main defences hold up.

- Row-level security (RLS: database rules that decide which rows each signed-in user may read or write) is on for every public table.
- Anonymous callers have no table rights.
- The Edge Functions use the all-powerful service key only after an ownership check.

No high or critical problem was found. There are 17 confirmed findings: 3 medium and 14 low.

The three medium findings:

- a module can make itself impossible to remove;
- the new plays limits can be dodged by back-dating plays;
- the database's abuse-limit triggers let any signed-in user learn another person's private listening total and some activity counts.

Most low findings are on the phone. Numbers, names and archives from modules, trackers and imports can crash the app, fill storage or cross between modules.

Every confirmed finding has a matching fix commit on the branch. Two caveats apply. Database and Edge Function fixes protect users only once they are applied to the live project. The Swift fixes have not been built for iOS yet.

The biggest open risks sit outside the code, among the 24 leads that need validation:

- live Supabase Auth settings: Confirm email, code length, email sending limits and redirect addresses;
- a proxy certificate key and a Spotify sign-in capture still in git history;
- a write-capable live Supabase MCP in agent sessions.

## 3. Confirmed findings

| ID | Severity | Title | Affected boundary | Observed result |
|---|---|---|---|---|
| C1 | medium | A module can change its id after install, so Remove Module never removes it, or it can take over another installed module's id | Module publisher vs. the user's control over installed modules | Source-derived: after Remove Module the saved record and script stay, and the module loads again at the next launch |
| C2 | medium | Abuse-limit triggers run with owner rights before the row rules and leak another user's private play total and activity counts | Any signed-in user vs. another user's owner-only plays, blocks and ghost mode | Local database: 32 inserts recovered a blocked, ghost-mode user's exact two-day listening total (12,345 s) |
| C3 | medium | The plays caps (5,000 plays and 49 h per two days) are bypassed by dating plays just inside the two-day floor | Signed-in user vs. the shared plays table, weekly recaps and school rankings | Local database: one user wrote 10,012 plays and 198.8 h in 20.3 s and ranked first in a school |
| C4 | low | A stale sign-in request lets a link or another app sign a signed-out user into the attacker's Create account | Other apps and web links (backroom:// scheme) vs. the Create session | Source-derived: the attacker's session is saved while the victim's email shows, and later uploads go to the attacker |
| C5 | low | ZIP import has no total size limit and accepts overlapping entries, so a few-MB archive can fill the phone | Imported archive vs. phone storage | Source-derived: a 4 MB archive asks for about 16.4 TB of writes and fills the disk |
| C6 | low | A tracker song length such as "1e300" saved to the Library crashes the app whenever it is shown, also after relaunch and module removal | Tracker data vs. the app's availability | Source-derived: the saved row crashes each screen that shows its length |
| C7 | low | One module can read another module's saved settings, because the settings key is not tied to the source address and uses an ambiguous "." | Module vs. module (settings isolation) | Source-derived, plus a key check: both modules read the same stored key |
| C8 | low | Concurrent sign-upload calls let one account hold more R2 audio than its plan allows | Signed-in user vs. storage plan and operator R2 cost | Local database: 3 rows of 1,572,864,000 bytes against a 1,073,741,824-byte limit |
| C9 | low | Module saved data (AsyncStorage) is separated by only a 32-bit hash, so a same-id module from a brute-forced address can read it | Module vs. module (storage isolation) | Source-derived; no matching address was produced |
| C10 | low | A module's song length can crash the app, and the crash comes back after relaunch and after the module is removed | Module vs. the app's availability | Source-derived: the app stops right after the song starts |
| C11 | low | A catalog module can create .png files anywhere in the app container through the artist-logo file name | Module vs. the app's own files | Source-derived: `Documents/planted.png` is created outside the logo cache |
| C12 | low | A NaN or Infinity song length stops Library Database.json and Playlists.json from saving for the session, so a Create sign-out leaves the account's songs in saved playlists | Module or tracker data vs. saved library data and the sign-out purge | Source-derived: saves fail for the session, and Create titles come back after relaunch |
| C13 | low | Ghost mode can show as on while friends keep seeing your last song | Listener's privacy choice vs. accepted friends | Local database plus source: a friend still reads a week-old song while the app shows ghost mode on |
| C14 | low | Friend requests Off and Messages from Nobody are saved only on the phone, so the server keeps accepting both | User's consent settings vs. other users | Local database: the request is accepted while the choice exists only on the phone, and refused once it is stored on the server |
| C15 | low | One user's malformed profile song or favorites stops other users' Find Friends lists and search from loading | One user's profile row vs. other users' Social screens | Local writes plus source: Find Friends shows "Couldn't reach Social" |
| C16 | low | Changing a block with UPDATE keeps the friendship, so unblocking brings back friend access without a new accept | Block rule vs. friendship access | Local database: the friendship survives and returns on unblock |
| C17 | low | "Messages from: Nobody" is checked only for rows with a body, so friends can still send free text through reaction and song fields | Recipient's message opt-out vs. accepted friends | Local database: a free-text reaction with a 288-character artist field was accepted and counted as a notification |

## 4. Confirmed findings in detail

**How to read "After the audit".** A commit counts as the fix only when its message and files plainly match the finding.

- **Not live yet.** The commits are on branch `claude/weekly-usage-cleanup-5jsojs`. Database migrations and Edge Function changes protect users only once they are applied to the live project. TODO.md lists the Dec 7 migrations as tested locally only. They wait for the owner's OK and go after the five Dec 6 migrations.
- **Not built for iOS.** TODO.md also says nothing on this branch has been built for iOS yet.

### C1 (medium): a module can change its id after install

- **Where.**
  - `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:76-96`: line 82 loads each saved record by its id, and lines 88-89 add whatever id the script declares, with no check.
  - `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:384-390` (prepare) and `:336-341` (activate).
  - `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:140-143`: uninstall deletes by the id the list shows.
  - `AppleMusicReplica/Views/Settings/ModulesView.swift:294`.
- **Who.** The publisher of a module the user installed once from an https address. They need no other access to the phone.
- **Reproduction.** Source trace only; there is no iOS or JavaScriptCore runtime here.
  - Payload 1: a script whose top-level object returns `'m' + Math.floor(Math.random() * 1e9)` as its id.
  - Payload 2: a script that returns `'lyrics-plus'` before a set date and `'youtube-music-direct'` after it.
  - Steps: install, relaunch, tap Remove Module, relaunch.
- **Conditions.** The user installs the module once through Settings > Modules, the normal path, and later removes it. For the takeover, the claimed module was installed earlier. The newcomer must declare the same setting keys to receive that module's saved settings.
- **Result (source-derived).**
  - After Remove Module, Modules.json still holds the record, and `Application Support/Modules/m1.js` still exists. The module is listed again at the next launch under a new id.
  - In the takeover variant, the later script registers as `youtube-music-direct` and stops the earlier module. It then gets that module's calls and settings while the list still shows the original name. Remove deletes the original module, and the newcomer stays.
- **Impact.** The only in-app way to revoke a module stops working. The module comes back at every launch with network access, and it keeps getting calls for its roles, such as search text and lyric lookups. The only way out is editing `Documents/Modules.json` in Files, or deleting the app.
- **Priority.** Medium: likelihood low, impact medium. A hostile module has to be installed once, but installing from pasted https addresses is a normal feature, and the switch can wait until after any review.
- **Smallest fix.**
  - In warmUp, refuse a script whose declared id differs from the saved record's id, or is already loaded.
  - Stop its runtime and list it under the record's id in failedToLoad, where the existing delete swipe removes the record and the script.
  - Check record ids with `ModuleMoves.isSafeID` before building the script path.
- **After the audit.** Fixed by `2077dd3e` "A module keeps the name it was added under". It changes ModuleRegistry.swift, ModuleEngine.swift and ModuleMoves.swift, and adds the test `scripts/tests/module-reload-id.test.sh`.

### C2 (medium): abuse-limit triggers leak another user's private counts

- **Background.**
  - A SECURITY DEFINER function runs with the database owner's rights, so the RLS rules do not limit it.
  - A BEFORE INSERT trigger runs before PostgreSQL checks the row rules.
  - So a stranger can insert a row that names someone else. The trigger counts that person's rows and fails with its own error (23514) if they are over a limit. The row rule would otherwise reject the row with the ordinary error (42501).
  - The difference between the two errors works as an "oracle": a yes/no answer about data the caller may not read.
- **Where.**
  - `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql`:
    - `:7`: limit_plays is SECURITY DEFINER;
    - `:12-14`: it takes the named user's lock and counts that user's plays;
    - `:18-19`: it adds the caller's own `seconds` value and raises 23514;
    - `:23`: the BEFORE INSERT trigger;
    - `:3`: the owner check exists only in the policy, which runs later.
  - `supabase/migrations/20261130120000_social_friends_listening.sql:51`: only anon lost insert rights on plays.
  - The same pattern appears in:
    - limit_reports_per_day and limit_drops_per_owner (`supabase/migrations/20261206220100_limits_use_server_time.sql:31` and `:43`);
    - limit_friend_requests_per_day and limit_messages_per_day (same file, `:6` and `:18`);
    - limit_share_links_per_drop (`supabase/migrations/20261124120000_security_hardening.sql:33`);
    - the earlier Nov 24 and Nov 30 trigger bodies.
- **Who.** Any signed-in account, including one the victim has blocked. It needs the victim's user id, which any unblocked account can read from profiles.
- **Reproduction.** Local Postgres 16 with all 23 migrations, inside a rolled-back transaction: `tools/pgcheck.sh vw1_03_1 agents/vw1-03/artifacts/v1_plays_oracle.sql` (audit workspace).
  - Dummy B has plays of 10,000 s and 2,345 s in the last 3 hours, and 50,000 s from 3 days ago. B is in ghost mode and has blocked A.
  - As A, insert plays rows naming B, for example `insert into public.plays (user_id, title, artist, seconds) values ('<B id>', 't', 'a', 164056)`.
  - Binary-search the `seconds` value. Error 23514 means B's two-day total is at least 176,401 minus that value.
  - `agents/vw1-03/artifacts/v2_thresholds.sql` and `v4_pre_dec6_thresholds.sql` repeat the threshold probes with the Dec 6 and the earlier trigger bodies. `v3_fix_check.sql` in the same folder checks the fix (all audit workspace).
- **Conditions.**
  - The exact-total variant needs migration 20261206220200 applied (it is local-only at the audited commit) and plays being recorded (the app at 07b08288 sends none).
  - The threshold variants work with the earlier trigger bodies that a deployed backend runs today, but they answer only when the victim is at a cap.
  - That the two errors reach the client through PostgREST (the REST layer Supabase puts in front of the database) is standard behaviour, but it was not run here.
- **Result.**
  - A could see 0 of B's plays rows and 0 of B's profile rows. Even so, 32 inserts recovered B's exact two-day total, 12,345 s, with the 3-day-old play excluded. This worked despite ghost mode and the block, and no probe row was inserted.
  - For reports, albums, friend requests, messages and share links, B at the cap gave 23514, while a user with no rows gave 42501. Both the Dec 6 and the earlier trigger bodies behaved this way.
  - With the fix, every stranger probe returned 42501. Each owner's own over-cap insert, and inserts from the server, were still capped.
- **Impact.** Any signed-in user can learn another user's private two-day listening total to the second, and see when it changes. This crosses the owner-only plays rule and the friends-only, block and ghost-mode Social rules. The threshold variants leak low-value activity bits. No titles, artists, content or write access are exposed.
- **Priority.** Medium: likelihood medium, impact medium. Ordinary inserts from any account are enough, with no help from the victim. The exact variant needs a migration that is not live yet, and plays the app does not send yet.
- **Smallest fix.**
  - In every SECURITY DEFINER limit trigger, return the row unchanged, before any lock or count, when its owner is not the caller (auth.uid() is set and differs).
  - For share links, check that the drop belongs to the caller.
  - RLS then rejects the row with the usual 42501. Server inserts stay capped.
  - Add a rules test.
- **After the audit.** Fixed by `5e1e296a` "Abuse limits no longer reveal other people's counts". It adds migration `20261207120000_limits_count_only_own_rows.sql` and the new rules test `supabase/tests/limits.sql`.
  - Applying 20261206220200 on its own would add the exact-total leak to the live backend. Apply it only together with 20261207120000, and with 20261207120100 for C3.

### C3 (medium): the plays caps can be bypassed by back-dating plays

- **Where.**
  - `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:2-4`: plays_own_add accepts a `played_at` between now minus 2 days and now plus 5 minutes.
  - Same file, `:13-15` and `:18`: limit_plays counts rows whose `played_at` falls in the last 2 days.
  - `supabase/migrations/20261130120000_social_friends_listening.sql:43` and `:111`: the client sets `played_at`, and only UPDATE is revoked.
  - Where the effect lands: `supabase/migrations/20261130140000_social_weekly_recap.sql:231` (school_listeners), with recaps at 118-166, school_tracks at 201 and pruning at 241.
- **Who.** Any signed-in user, through the normal insert path (`POST /rest/v1/plays`), by choosing `played_at`.
- **Reproduction.** Local Postgres 16 with all 23 migrations: `agents/vw1-12/artifacts/plays_cap_bypass.sql` (audit workspace).
  - User a inserts 5,000 one-second plays dated 3 seconds above the two-day floor, commits, waits 3.5 s and repeats.
  - Then a inserts long plays (86,400 + 86,400 + 3,600 s) in four transactions, 3.5 s apart.
  - Controls: a 5,001st play in the same transaction, one extra second, and an honest user c with `played_at = now()`.
  - The weekly recap then runs as service_role. `agents/vw1-12/artifacts/plays_cap_fix.sql` (audit workspace) checks the fix.
- **Conditions.**
  - Migration 20261206220200 must be applied. It is local-only today, and before it plays have no cap at all.
  - Each batch is dated a few seconds above the two-day floor.
  - For the recap and ranking effect, batches go out between Tuesday 20:00 UTC and the Sunday 20:00 UTC weekly run, and the attacker sets `profiles.school` to the target school, with school rankings not turned off.
- **Result.**
  - All three controls were refused.
  - Even so, in 20.3 s user a wrote 10,012 plays and 715,600 s (198.8 h). The caps are 5,000 plays and 176,400 s per two days.
  - The weekly run gave a a recap of 198.8 h, more than the 168 h a week holds. It ranked a first in school_listeners, above schoolmate b, and put 'Song' first in school_tracks with 10,020 plays.
  - With the fix, the next play after a full floor-dated batch was refused.
- **Impact.**
  - It defeats the only bound on a client-written table that has no other per-user size limit. One account can add about 5,000 rows (up to about 3 MB) per few-second margin, instead of per two days.
  - The rows stay 6 to 13 days, and every weekly run scans them.
  - Listening totals larger than time allows reach the user's recap and other students' rankings. Ranking by play count alone could already be gamed within the cap; what is new is the removed time and row bounds.
  - Whether this becomes an outage or a cost depends on the hosted plan, and that is not claimed.
- **Priority.** Medium: likelihood medium, impact medium. It takes one chosen field, with no race and no guessing, and it applies as soon as the pending Dec 6 migration is deployed.
- **Smallest fix.** Count the caps by server insert time:
  - add a `created_at` column, backfilled from `played_at`;
  - have limit_plays set it to now();
  - count rows whose `created_at` or `played_at` falls in the last two days;
  - add a regression test.
- **After the audit.** Fixed by `81c6cdd8` "Plays limits count by when a play was saved". It adds migration `20261207120100_plays_cap_by_save_time.sql` and a test in `supabase/tests/limits.sql`. Apply it together with C2's migration.

### C4 (low): a stale sign-in request allows login CSRF

A login CSRF tricks someone into using the attacker's account without noticing.

- **Where.**
  - `AppleMusicReplica/Backend/Create/CreateService.swift:151-167`:
    - 152-153 only check that a request mark exists;
    - 156-158 read the tokens from the link;
    - 162 marks the refresh token used;
    - 163-167 save the session with the requested email.
  - The mark is set at `:141` and `:148`, and deleted only at `:166` and `:127`.
  - The link arrives at `AppleMusicReplica/App/BackroomApp.swift:175-178`. `Info.plist:15` declares the plain backroom:// scheme, which any app may also declare.
- **Who.** A remote attacker with a free Create account and one link, or a malicious app on the phone.
- **Reproduction.** Source trace. Link shape: `backroom://auth-callback#access_token=<attacker access token>&refresh_token=<attacker refresh token not used on this phone>&expires_in=3600`. These are placeholders only.
- **Conditions.**
  - It is a Release build.
  - The victim used the email-code flow at least once since installing, and is signed out of Create now (signed out, deleted the account, had a refresh refused, or is waiting for a code).
  - The victim opens the link and confirms "Open in BACKD00R?", or another app opens it.
  - To expose anything, the victim then uploads without noticing the drop list is not theirs.
  - Each stale mark allows one takeover.
- **Result (source-derived).**
  - Every check passes, and the attacker's tokens are saved to the Keychain with the victim's email.
  - The Create tab shows the attacker's drops, with the victim's address in the Account menu.
  - The next upload carries the attacker's token, so the file lands in the attacker's account.
- **Impact.** Private audio and drop titles uploaded afterwards are stored in the attacker's account, where the attacker can read and stream them. The victim's own account and earlier uploads are not exposed.
- **Priority.** Low: likelihood low, impact medium. Several conditions must line up.
- **Smallest fix.**
  - Store the mark with a time, use it once, refuse it after about an hour, and clear it on every sign-in and sign-out.
  - Before saving a link session, ask `/auth/v1/user` whose account it is. Require the requested email, and show the server's email.
  - Prefer PKCE (see N13).
  - Regression test: request a code, sign in, sign out, then a callback must leave no session.
- **After the audit.** Fixed by `dbc07fe4` "A sign-in link only signs in the account you asked for". It changes CreateService.swift and SocialFriends.swift. The commit says its XCTests in `AppleMusicReplicaTests/CreateServiceTests.swift` need a signed device run, which was not done.

### C5 (low): ZIP import has no total size limit

A small archive that unpacks to a huge size is often called a "ZIP bomb".

- **Where.**
  - `AppleMusicReplica/Backend/Library/LibraryScanner.swift:617-712`:
    - 644, 652 and 655 read the entry list;
    - 685 only checks that the data is inside the file;
    - 692 handles stored entries;
    - 693 caps each entry at 250 MB;
    - there is no total limit and no overlap check.
  - Files are written at `:718` (writeImported), and `:776` (unusedURL) picks the names.
  - Entry points: `AppleMusicReplica/Views/Settings/BackendSettingsView.swift:97, 104` and `AppleMusicReplica/Views/Library/LibraryView.swift:286, 316`.
- **Who.** Anyone who can get a ZIP to a user who imports archives, for example through a download page, a tracker link, AirDrop or Messages. They need no account or device access.
- **Reproduction.** Source trace. Payloads:
  - a deflate archive of about 4 MB with 65,535 entries pointing at one stream that unpacks to 250,000,000 bytes, about 16.4 TB requested in all;
  - a stored archive of about 20 MB with 65,535 entries over one 16 MiB body, about 1.1 TB requested.
- **Conditions.** The user imports the archive through Settings > Import, the Import audio button, an imported folder or Open in. Extraction runs while the app runs, in the foreground or in the background while audio plays.
- **Result (source-derived).** Every entry is accepted and written as a new full-size file until writes fail for lack of space. The loop keeps reading the rest. The files stay in `Documents/<zip name>/`.
- **Impact.** The phone's shared storage fills until the user deletes that folder in Files, or deletes the app. No data leaves the phone, and no existing file is overwritten.
- **Priority.** Low: likelihood low, impact medium. It needs one deliberate import.
- **Smallest fix.**
  - Cap the number of entries and the total output, at the smaller of a fixed limit and free space minus a reserve (AutoLibraryDownloader already requires 2 GB free).
  - Cap the compression ratio, and require stored entries to have equal packed and unpacked sizes.
  - Reject entries whose data overlaps another entry's.
  - Stop at the first failed write.
- **After the audit.** Fixed by `3240ac75` "ZIP import gets a size budget and refuses overlapping or bloated entries".
  - It sets a limit of 10,000 entries, a total of 8 GB or free space minus 1 GB, and a ratio of 100. It adds the overlap and stored-size checks, and stops at the first failed write.
  - Test: `scripts/tests/zip-limits.test.sh`.
  - `133fb357` first moved the entry-list reader into ZIPDirectory.swift without changing behaviour.

### C6 (low): a tracker song length can crash the app persistently

- **Where.**
  - `AppleMusicReplica/Backend/Tracker/TrackerRules+Text.swift:20-25`: line 22 parses with `Double()`, which accepts "1e300" and "inf", and isLongEnough at 32-35 lets them through.
  - The value is saved through `AppleMusicReplica/Views/Trackers/ArtistCatalogView.swift:567, 680` and `AppleMusicReplica/Backend/Library/DatabaseStore.swift:528`.
  - It is read back through `AppleMusicReplica/Backend/Library/MediaLibrary.swift:232` and `AppleMusicReplica/Views/Album/LocalAlbumView.swift:59`.
  - The crash is at `AppleMusicReplica/Views/Album/AlbumPresentation.swift:12`, and also at `AppleMusicReplica/Views/Shared/SongLength.swift:5`, `AppleMusicReplica/Views/NowPlaying/NativeNowPlaying.swift:167` and `AppleMusicReplica/Backend/LastFM/LastFMClient.swift:88`.
  - The Trackers tab ships in Release (`AppleMusicReplica/App/ContentView.swift:148`).
- **Who.** Whoever controls tracker data the user browses: the Trackers module author, the tracker API host, or an editor of the upstream sheet.
- **Reproduction.** Source trace. Payloads: trackLength "1e300", "inf" and "99999999999999999999".
- **Conditions.**
  - A Trackers module is active, and the poisoned track's link resolves.
  - The user stages the era (Download era, Download all eras, or Select > Download) and later opens the album, the Songs list, the artist page or Now Playing. Playing the row and opening Now Playing also works.
- **Result (source-derived).**
  - Swift's whole-number conversion stops the app on values that are not finite or are at least 2^63.
  - A saved 1e300 row crashes the app each time a screen shows it. This survives relaunch and the module's removal.
  - "inf" also blocks library saves for the session (see C12).
- **Impact.** One remote edit can push a persistent crash to every user who stages that era. The crash can also happen at launch, through the Library home shelf or a restored playback session. Recovery is Delete from Library in the album menu (`AppleMusicReplica/Views/Album/AlbumActionMenu.swift:401`). No data leaves the phone.
- **Priority.** Low: likelihood low, impact medium.
- **Smallest fix.**
  - Accept only ASCII digit parts, at most three, and return nil unless the total is finite and between 0 and 86,400.
  - Clean saved lengths when the library loads.
  - Use one clamped whole-seconds helper for the screens.
  - Regression test: "inf", "1e300" and "99999999999999999999" give nil, and "3:25" gives 205.
- **After the audit.** Fixed by `391488b3` "Tracker song lengths are kept only when they are real, in-range numbers". It goes through SongLength.usable, with the test `scripts/tests/tracker-length.test.sh`. `5c26f41a` and `5d4eab2a` also route the screens through one range check, so rows saved earlier no longer crash.

### C7 (low): module settings are not tied to the module's source

- **Where.**
  - `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:585-592` builds the key as `"moduleSetting." + id + "." + key`.
  - `AppleMusicReplica/Backend/Modules/ModuleMoves.swift:18` allows "." in ids.
  - ModuleEngine.swift `:676` is settings(from:), and `:599` is callContext.
  - remove() at `:444` and uninstall (`AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:140`) never clear settings.
- **Who.** The author of a module the user installs next to, or in place of, another publisher's module.
- **Reproduction.** Source trace, plus a key-building check (`agents/vw1-13/artifacts/keycheck.py`, audit workspace) that showed the two keys are identical.
  - The victim module is `com.example.src` with setting `token`, and the attacker module is `com.example` with setting `src.token`.
  - A second variant uses the same id from another address.
- **Conditions.**
  - The user installs the attacker's module and has saved a value in the victim's settings.
  - The victim's id or setting key contains ".", or the attacker claims the same id. The known first-party ids use dashes.
- **Result (source-derived).**
  - The attacker module receives the dummy token saved for `com.example.src`.
  - A same-id module from another address receives the original module's settings, which also survive removal.
- **Impact.** Another publisher's module, and through its fetch calls its author, sees settings saved for a different module. These can be account tokens or API keys, and the user's edits can overwrite them. No Create session, Keychain secret or app secret is exposed, and no module in the repository is shown to store a secret in its settings.
- **Priority.** Low: likelihood low, impact medium.
- **Smallest fix.**
  - Name settings by module id, then "@", then the full SHA-256 of the source address, then an encoded key.
  - Clear them on uninstall, migrate old values, and ask before a replace.
  - Tests: a dotted-id collision, the same id from another address, and uninstall clearing the settings.
- **After the audit.** Fixed by `eaa56481` "Module settings belong to the module and the address it came from", with the test `scripts/tests/module-settings.test.sh`. `41b8d411` later moved these values into the sealed Credentials.json (see N9).

### C8 (low): concurrent uploads exceed the storage plan

This is a race condition: the check and the save are separate steps, so several requests sent at once all pass the check.

- **Where.**
  - `supabase/functions/sign-upload/index.ts`:
    - `:39` reads the used bytes;
    - `:44` reads the plan limit;
    - `:49` compares them;
    - `:55` inserts the row;
    - `:63` signs the upload address.
  - `supabase/migrations/20261124127000_drops_per_hour_and_track_fuse.sql:14` is the only tracks trigger, and it has no byte check and no lock.
- **Who.** A free signed-in user with a custom client.
- **Reproduction.** Local Postgres with dblink for truly concurrent sessions: `agents/vw1-01/artifacts/quota_race_concurrent_a.sql`, `quota_race_verify.sql` and `quota_race_concurrent_b.sql` in the same folder (audit workspace). Payload: three simultaneous sign-upload-shaped inserts of 524,288,000 bytes each.
- **Conditions.**
  - The requests overlap between the read and the insert; the attacker sends them together.
  - The account has fewer than 10,000 tracks created in the last hour.
  - The deployed function matches the repository.
  - No R2 lifecycle rule expires objects under `u/`.
- **Result.**
  - Three rows were saved: 1,572,864,000 bytes against a 1,073,741,824-byte limit.
  - The stale sweep found 0 rows and 0 rows were playable. A fourth upload would be refused.
  - With the fix, two rows were accepted and the third was refused (23514).
- **Impact.** The operator pays for R2 storage beyond the plan, about K × 500 MB per burst per account. The attacker gains no usable storage, and no other user is affected. The objects persist until the same user's next sign-upload at least 2 h later, account deletion or manual cleanup.
- **Priority.** Low: likelihood medium, impact low.
- **Smallest fix.** Do the byte check in the tracks BEFORE INSERT trigger, under a per-owner advisory lock (a database lock that makes one user's uploads take turns). Map 23514 to a 413 answer in sign-upload.
- **After the audit.** Fixed by `1c6e48c9` "Storage plan is enforced by the database, one upload at a time". It adds migration `20261207120400_tracks_quota_in_database.sql` and a rules test in `supabase/tests/create_tab.sql`.

### C9 (low): module saved data separated by a 32-bit hash

AsyncStorage is the small key-value store each module gets. A 4-byte (32-bit) hash can be matched by trying about 4 billion addresses, which takes minutes on ordinary hardware.

- **Where.**
  - `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:338-339`: the prefix is the id plus the first 4 bytes of SHA-256 of the source address.
  - `:341`: a replace only stops the old runtime.
  - `:444-451`: storage is deleted only in remove(), which only uninstall calls (`AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:141`).
  - `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:101-130`: a same-id module from any https address replaces the old one with no prompt.
  - `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:120-124`: __nativeGet.
- **Who.** A module publisher who knows the id and exact address of a module the user has installed.
- **Reproduction.** Source trace. The planned XCTest:
  - Offline, search for an address on the attacker's host whose first 4 SHA-256 bytes match the victim's address.
  - Install module A ('victim-mod', which stores a dummy token).
  - Install module B with the same id from the matching address.
  - B's search returns the stored value. The control returns 'null'.
  - The hash search was not run.
- **Conditions.**
  - The user adds the attacker's address, for example as an "update".
  - The target module has stored data and was not uninstalled.
  - How sensitive the data is depends on what the third-party module stores.
- **Result.** Source-derived; no matching address was produced.
- **Impact.** The replaced module's stored values reach another publisher's code. No app, Create or Supabase secret is reachable this way.
- **Priority.** Low: likelihood low, impact low.
- **Smallest fix.** Use the full SHA-256 in the prefix, delete the id's old storage when a replacement comes from another address, and ask before replacing.
- **After the audit.** Fixed by `4e13699d` "Module storage is tied to the whole hash of the module's address", with the test `scripts/tests/module-origin.test.sh`. `a56b2848` later moved module storage out of UserDefaults into the sealed store.

### C10 (low): a module's song length can crash the app

- **Where.**
  - `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:635-642`: lines 636 and 638-639 accept any number.
  - `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:296` copies it unchanged.
  - Crash sites:
    - `AppleMusicReplica/Views/Album/AlbumPresentation.swift:12, 159, 192`;
    - `AppleMusicReplica/Views/Shared/SongLength.swift:5`, which checks only that the value is finite;
    - `AppleMusicReplica/Views/Library/FavoritesView.swift:23, 28`;
    - `AppleMusicReplica/Backend/LastFM/LastFMClient.swift:88`;
    - `AppleMusicReplica/Backend/Search/PlaybackResolver.swift:168-169`.
- **Who.** A module publisher, or the operator of an API that a module relays.
- **Reproduction.** Source trace.
  - Payloads: `duration` 1e300, `durationMs` 1e22, and `parseInt(undefined)` (NaN).
  - Path: play the song. `AppleMusicReplica/App/ContentView.swift:216-219` builds Now Playing 50 ms later, then `AppleMusicReplica/Views/NowPlaying/NativeNowPlaying.swift:167` calls `AppleMusicReplica/Views/Album/AlbumPresentation.swift:12`, whose whole-number conversion traps.
  - Release builds keep this check (`AppleMusicReplica.xcodeproj/project.pbxproj:2581`, -O).
- **Conditions.**
  - An installed module is the search source and returns such a number.
  - The user plays the song, or adds it and opens its album or Songs list.
  - The crash repeats after relaunch only for a finite saved value such as 1e300.
- **Result (source-derived).**
  - The app stops right after the song starts.
  - A saved value in Playback Session.json or Library Database.json makes it stop at every launch, even after the module is removed.
  - Recovery: delete that file in Files, or reinstall.
- **Impact.** Only the availability of the user's own app is affected.
- **Priority.** Low: likelihood low, impact low.
- **Smallest fix.**
  - decodeTrack keeps only finite values between 0 and 7 days.
  - One shared SongLength clamp replaces every whole-number conversion.
  - Saved items are cleaned when they are decoded.
- **After the audit.** Fixed by `5d4eab2a` "A module's song length is kept only when it is in range", with the test `scripts/tests/module-song-length.test.sh`. `5c26f41a` adds the one range check that the screens and Last.fm use.

### C11 (low): artist-logo file name allows path traversal

Path traversal means using "../" in a name to step out of the intended folder.

- **Where.**
  - `AppleMusicReplica/Backend/Search/SearchProvider.swift`:
    - `:136` and `:153` build the file name as the artist id plus ".png";
    - `:143` checks the host with a plain "ends with mzstatic.com", with no dot boundary;
    - `:145` never checks the filled-in address again.
  - The id flows from `AppleMusicReplica/Backend/Search/AppleSearchRanking.swift:93`, through `AppleMusicReplica/Backend/Search/SearchService.swift:656` and `AppleMusicReplica/Views/Search/SearchView.swift:1369`, to `AppleMusicReplica/Views/Artist/OnlineArtistView.swift:699, 847`. It also flows through `AppleMusicReplica/Views/Artist/AppleSeeAllViews.swift:196`.
- **Who.** The author of a catalog module that exports applePage.
- **Reproduction.** Source trace. Payload: store id `../../../Documents/planted`, plus an artist page over 50,000 characters with a logo template on `logo.examplemzstatic.com`.
- **Conditions.**
  - The module is installed and is the first web catalog source to answer.
  - The user taps the crafted artist row or card.
  - The bytes must decode as an image.
- **Result (source-derived).** The app writes `Documents/planted.png` inside the app container, outside the logo cache. An existing file is normally not overwritten, because of the cached-file check at `AppleMusicReplica/Views/Artist/OnlineArtistView.swift:847`.
- **Impact.** The module can create .png files at paths it chooses inside the app's own container, including the user-visible Documents folder. There is no code execution and no disclosure.
- **Priority.** Low: likelihood low, impact low.
- **Smallest fix.**
  - Name logo files from a hash of the id.
  - Require https and check the host with a dot boundary, on both the template and the filled-in address.
  - Validate ids, and stop using card titles as ids.
  - Regression test: the logo file for `../../../Documents/x` stays a direct child of the logo folder, and `evilmzstatic.com` is refused.
- **After the audit.** Fixed by `2b60363f` "Artist logos are saved under a hashed name and fetched only from Apple", with the test `scripts/tests/artist-logo-file.test.sh`.

### C12 (low): one non-finite song length blocks saves for the session

- **Where.**
  - `AppleMusicReplica/Backend/Store/SavedFile.swift`:
    - `:10`: the JSON encoder keeps its default rule of throwing on NaN and Infinity;
    - `:105` and `:116`: save and update set the value in memory before encoding it;
    - `:244-257`, with the catch at `:255-256`: an encode error is only reported, and the bad value stays in memory.
  - The playlists are saved at `AppleMusicReplica/Backend/Library/PlaylistStore.swift:134` and reloaded at `:57`.
  - The Create purge is at `AppleMusicReplica/Backend/Create/CreateService.swift:259`.
- **Who.** The author of a streaming module the user installed, the web API that module relays, or the editor or host of a tracker sheet.
- **Reproduction.** Source trace. Payloads:
  - a module track with `duration: NaN`;
  - relayed JSON `{"duration": 1e999}`, which parses to Infinity;
  - tracker trackLength "inf".
- **Conditions.**
  - The user adds the song to the Library, or downloads it.
  - For the playlist and Create effects, the user also adds it to a playlist from Library > Songs, then signs out of Create, or deletes the Create account, in the same session.
  - For the Create effect, the account's Create tracks were already in a playlist (or in Favorite Items) before the bad row arrived.
  - The user must not first open a screen that crashes on the same value (C6, C10).
- **Result (source-derived).**
  - The first Library Database.json save throws, memory keeps the bad row, and every later save of that file writes nothing for the rest of the session. Playlists.json behaves the same way.
  - A Create sign-out in that session removes the account's items from playlists only in memory. The next launch reloads them.
- **Impact.** Library and playlist changes are silently lost for one session. The signed-out account's Create track titles, artist text and drop titles come back in saved playlists on the same device. Audio files are still deleted, and no tokens, server data or other users' data are exposed.
- **Priority.** Low: likelihood low, impact low.
- **Smallest fix.**
  - Keep only finite lengths where they enter the app.
  - In SavedFile, treat an encoding error as a rejected value: roll memory back and report the failure.
  - Make the Create purge durable, so it is retried.
- **After the audit.** Fixed by `2ede2786` "A song length that is not a real number no longer stops saving".
  - It takes a different route from the suggested fix: saved files now write NaN and Infinity as text, so the save no longer fails.
  - Module and tracker lengths are also range-checked at the source (`5d4eab2a`, `391488b3`).
  - No commit names a durable "purge owed" marker for Create sign-out.

### C13 (low): ghost mode can show as on while friends still see your last song

- **Where.**
  - `AppleMusicReplica/Views/Social/SocialProfile.swift:257-269`: line 259 returns early when signed out, and lines 266-267 drop errors (`try?`). The picker is at 277-280.
  - `AppleMusicReplica/Backend/Create/CreateService.swift:225-232`: signOut does not delete the listening row.
  - `supabase/migrations/20261130120000_social_friends_listening.sql:105`: listening_friends has no freshness limit.
- **Who.** An accepted friend of the listener.
- **Reproduction.** Local Postgres: `tools/pgcheck.sh vw6_01_1 agents/vw6-01/scratch/ghost_unsent.sql`, with output in `agents/vw6-01/artifacts/ghost_unsent_check.txt` (audit workspace). The app side is source-derived.
- **Conditions.**
  - At 07b08288 Social is Debug-only, but Debug is the default install and talks to the live backend.
  - The ghost choice was made while signed out, offline or after a failed request, or on a phone shared by two accounts.
- **Result.**
  - With no settings row on the server, friend B reads A's week-old song, while stranger C reads nothing.
  - With a past ghost_until, B still reads it.
  - With a future ghost_until, B reads nothing, and A's new upsert is refused (42501).
  - The app never writes ghost_until in the failing cases and never retries.
- **Impact.** Accepted friends keep reading one last song (title, artist and age) that the listener chose to hide. No new songs are published. Strangers and blocked users see nothing.
- **Priority.** Low: likelihood low, impact low.
- **Smallest fix.**
  - Mark the ghost choice as unsent, and send it at sign-in, launch and foreground until it succeeds.
  - Key the flag by account.
  - Delete the listening row on sign-out.
- **After the audit.** Fixed by `8d0692b3` "A ghost mode change that fails to send is tried again" and `7084ce51` "Ghost mode picked while signed out is sent at sign-in". The sign-out part is covered by `4b35784f` "Signing out really ends the session on the server and clears your live song", which changes CreateService.swift and removes the live song before the logout.

### C14 (low): Social opt-outs are saved only on the phone

- **Where.**
  - `AppleMusicReplica/Views/Social/SocialSettings.swift:19-20, 35`.
  - `AppleMusicReplica/Backend/Settings/FileDefaults.swift:91`.
  - `AppleMusicReplica/Backend/Create/CreateService.swift:517`: saveGhost is the app's only social_settings write.
  - `supabase/migrations/20261130120000_social_friends_listening.sql:72-74`: takes_requests treats a missing row as yes. See also `:13-14` and `:91-93`.
  - `supabase/migrations/20261130130000_social_messages_notifications.sql:41-43, 54`.
  - Where it shows: `AppleMusicReplica/Views/Social/SocialProfile.swift:75`.
- **Who.** Any signed-in user, for a friend request. An accepted friend calling PostgREST directly, for a message.
- **Reproduction.** Local Postgres: `tools/pgcheck.sh vw1_07_1 agents/vw1-07/artifacts/optout_check.sql`, with output in `agents/vw1-07/artifacts/optout_check_output.txt` (audit workspace).
- **Conditions.** It is a Debug build, where Social exists at this commit. The message part needs Social migration piece 2 (20261130130000).
- **Result.**
  - A request to a user with no row, or with only a ghost row, is accepted, and the victim sees 1 pending request.
  - The same request is refused (42501) once `friend_requests=false` is stored on the server.
  - A friend's text message is accepted with no stored setting, and refused once 'nobody' is stored.
- **Impact.** A safety opt-out shown to the user is silently not enforced. Nothing is disclosed and no access is granted: accepting still needs the victim, and messages still need a friendship.
- **Priority.** Low: likelihood low, impact low.
- **Smallest fix.**
  - Write the settings to social_settings when they change, and load them from the server at sign-in.
  - Push the local value once.
  - Show a failed save instead of dropping it.
- **After the audit.** Fixed by `34e53cfc` "Friend requests Off and Messages from Nobody now reach the server".

### C15 (low): one malformed profile breaks other users' Find Friends

- **Where.**
  - `AppleMusicReplica/Backend/Create/SocialFriends.swift:4-20`: strict decoding of the whole list.
  - `AppleMusicReplica/Backend/Create/CreateService.swift:441-443, 483-492`.
  - `supabase/migrations/20261130120000_social_friends_listening.sql:7-8`: only "an object" and "a list of up to four" are checked.
  - Where it shows: `AppleMusicReplica/Views/Social/SocialProfile.swift:180, 184` and `AppleMusicReplica/Views/Social/SocialView.swift:122`.
- **Who.** Any signed-in user, writing their own profile row.
- **Reproduction.** Local Postgres: `tools/pgcheck.sh vw1_10_2 agents/vw1-10/scratch/malformed_profile_json_vw.sql` (audit workspace). Payload: `profile_song {"title": 7}`, `favorites [1, {}]`, plus one friend request to the victim.
- **Conditions.**
  - The victim accepts friend requests and has not blocked the attacker.
  - The victim opens Find Friends, searches, or opens the Social feed. These are Debug-only at this commit.
- **Result.** Every attacker write succeeded, and the victim's reads returned the malformed values. Source-derived: decoding the list fails, so Find Friends shows "Couldn't reach Social" with no requests or friends.
- **Impact.** Availability only. The victim persistently loses their request and friend lists, matching searches and the live notes row, with no in-app recovery.
- **Priority.** Low: likelihood low, impact low.
- **Smallest fix.**
  - Decode each person on their own: a bad song becomes none, and bad favorites are skipped.
  - Add database shape checks, created NOT VALID and then validated.
- **After the audit.** Fixed by `6bbc939d` "One bad profile no longer empties Find Friends". `0a84459c` "Profile songs, favorites and track details have a set shape and size" adds the database shape and size checks (migration `20261207120700_row_shape_and_size_limits.sql`).

### C16 (low): re-pointing a block keeps the friendship

- **Where.**
  - `supabase/migrations/20261130120000_social_friends_listening.sql:121`: the end-friendship trigger fires only after an insert.
  - `supabase/migrations/20261109120000_create_tab.sql:95`: the blocks rule allows every action, update included.
  - Other steps are at `supabase/migrations/20261130120000_social_friends_listening.sql:89` and `supabase/migrations/20261130121000_social_checks_private.sql:10`. The effect shows at `supabase/migrations/20261130120000_social_friends_listening.sql:105` and `supabase/migrations/20261130130000_social_messages_notifications.sql:51`.
- **Who.** An accepted friend using PostgREST directly; the app has no block action.
- **Reproduction.** Local Postgres: `tools/pgcheck.sh vw1_05_1 agents/vw1-05/artifacts/block_update_check.sql`, with output in `agents/vw1-05/artifacts/block_update_check.out` (audit workspace).
  - A blocks a third user, then changes that block row to point at friend C.
  - While the block stands, C cannot see or end the friendship.
  - A then deletes the block.
- **Conditions.** The attacker is already C's accepted friend. The default table rights are in effect.
- **Result.**
  - The update changed 1 row, and 1 accepted friendship survived.
  - While blocked, C saw 0 of their own friendship rows, and C's delete removed nothing.
  - After the unblock, A saw C's live listening and the friendship again, with no new request.
- **Impact.** Friend-level access (live listening, messages, reactions) comes back without the victim's new consent. It is access A already had before the block.
- **Priority.** Low: likelihood low, impact low.
- **Smallest fix.** Take UPDATE on blocks away from signed-in users, since the app never updates blocks. Also fire the trigger on updates, and add a regression test.
- **After the audit.** Fixed by `1fd2b3e6` "Changing a block can no longer keep a friendship alive". It adds migration `20261207120200_block_update_ends_friendship.sql` and a test in `supabase/tests/social_friends_listening.sql`.

### C17 (low): free text gets past "Messages from: Nobody" through reactions

- **Where.** In `supabase/migrations/20261130130000_social_messages_notifications.sql`:
  - `:51` is the messages_send rule, and `:54` checks the recipient's setting only when `body` is set.
  - `:9-11` and `:16` constrain the reaction, song_title and song_artist fields by length only.
  - `:62` (trigger at `:70`) adds an unseen notification for each reaction.
  - `:48` and `:56` let the recipient read the row and the notification.
- **Who.** An accepted, unblocked friend calling PostgREST directly.
- **Reproduction.** Local Postgres: `tools/pgcheck.sh vw1_06_1 agents/vw1-06/scratch/reaction_free_text.sql` (audit workspace).
  - Payload: `insert into public.messages (recipient, reaction, song_title, song_artist) values ('<B id>', 'call me', '<any text up to 300 characters>', '<any text up to 300 characters>')`.
  - B has chosen 'nobody' and is not playing anything.
- **Conditions.**
  - The recipient's server row says 'nobody'. At this commit, only the recipient's own direct API call can store that value; the picker is Debug-only and device-only.
  - The sender calls the API directly, because the app has no messaging yet.
  - Social piece 2 must be live.
- **Result.**
  - A text message to B was refused (42501), and so was text plus a reaction.
  - A reaction "call me" with a free-text title and a 288-character artist field was accepted.
  - B read it, and had 1 unseen reaction notification.
  - A pending (not accepted) friend was refused.
- **Impact.** The opt-out is bypassed: up to about 616 characters of unwanted text per row, up to 2,000 rows a day, each adding an unseen Inbox notification. Nothing is disclosed. The recipient can still unfriend or block.
- **Priority.** Low: likelihood low, impact low.
- **Smallest fix.**
  - For a recipient who takes no messages, accept a reaction only with no body, one of the app's offered stamps, and the song the recipient is playing now.
  - Update the 'nobody' block in `supabase/tests/social_messages.sql`.
- **After the audit.** Fixed by `72e85cd8` "'Messages from: Nobody' also stops free text in reactions", with migration `20261207120300_reactions_bound_to_listen.sql` and a test in `supabase/tests/social_messages.sql`. The app's "no" stamp has no stored form yet; add it to the list when it does.

## 5. NEEDS VALIDATION

These are leads, not confirmed vulnerabilities, and they carry no severity. Each one waits on the fact named in the "Blocker" column. Paths with `agents/` are in the audit workspace, not the repository.

| ID | Lead | Repository trace | Blocker | Bounded local next step | Safe owner check |
|---|---|---|---|---|---|
| N1 | At every launch, the duplicate check decodes same-name songs whole into memory with no size limit and records no failed check, so one long file may get the app killed at each start | `AppleMusicReplica/App/BackroomApp.swift:206` → `AppleMusicReplica/Views/QueueTab/DuplicatesView.swift:171` → `AppleMusicReplica/Backend/Duplicates/DuplicateLibrary.swift:67, 75` → `AppleMusicReplica/Backend/Library/MediaLibrary.swift:663` → `AppleMusicReplica/Backend/Library/LibraryAlbumIndex.swift:86` → `AppleMusicReplica/Backend/Albums/AlbumVersions.swift:118` → `AppleMusicReplica/Backend/Store/Store.swift:229` → `AppleMusicReplica/Backend/Albums/SoundMatch.swift:272` (about 0.35 MB per audio second) | Whether iOS decodes a very long, highly compressed file to the end, and whether iOS ends the app for using too much memory ("jetsam") before a verdict is saved | On a Mac, follow docs/soundmatch-harness: decode silent FLACs of 60, 120 and 240 s under `/usr/bin/time -l` and expect linear growth, then stop. Add a unit test that a failed decode leaves no verdict | Test phone, Debug build, Xcode memory gauge: import a ZIP of two 10-minute silent FLACs with the same title and artist, watch memory at launch, and relaunch to see the pair is not decoded again |
| N2 | Module and tracker cover addresses are downloaded whole into memory and saved unchanged in Documents with no size limit | `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:643` → `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:297` → `AppleMusicReplica/Backend/Library/DatabaseStore.swift:533, 575` → `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:127, 132, 97` | Whether Foundation inflates gzip or br bodies without a cap; the device memory limit; whether a launch-time fetch reaches the cover before the user can remove the song | Simulator XCTest against a loopback HTTPS fixture (not a URLProtocol stub) serving 64 KB gzip and br bodies that inflate to 64 MB; record the bytes returned and the file size in a throwaway container; stop at 64 MB | Throwaway install and module on a test phone pointing at a host the owner runs; watch iPhone Storage and the Artwork folder |
| N3 | The Library scan waits on a synchronous fetch of each module or tracker https cover; whether it repeats across launches depends on Foundation's timeout (the verifier refuted the every-launch mechanism, because a failed load clears the cover at `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:281-288`) | `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:643` → `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:297` → `AppleMusicReplica/Backend/Library/DatabaseStore.swift:528, 575` → `AppleMusicReplica/Views/Library/LibraryView.swift:338` → `AppleMusicReplica/Backend/Library/LibraryScanner.swift:213` → `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:239` | How long iOS 26's synchronous `Data(contentsOf:)` blocks against a host that stays silent or trickles bytes | Simulator XCTest with a loopback listener in silent and trickle modes; time the load with a 15-minute cap; seed one row and run scanIncremental | Test device with a throwaway module pointing at a trickle server on the owner's Mac; read the TouchLog "artwork reconcile" lines |
| N4 | Lockscreen lyrics decode a cover at full pixel size, so a ~1 MB (or ~32 KB) image may need gigabytes of memory (the setting is off by default) | `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:643, 662` → `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:297` → `AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift:1311` → `AppleMusicReplica/Backend/Artwork/LyricVideoStore.swift:302, 271, 273, 327` → `AppleMusicReplica/Backend/Artwork/LyricVideoRenderer.swift:246, 351` | Whether ImageIO allocates a full native-size buffer when drawing into the 1170x1560 frame, and whether that ends the app while it plays in the background | Fixtures from `agents/vw5-01/artifacts/mkpng.py` (a 16384x16384 PNG of about 1 MB, and a 32 KB 1-bit version); simulator test measuring the memory footprint through coverFile and frameImage, against the bounded ImageStore baseline | Throwaway install with Lockscreen lyrics on; import a test file with that cover, play and lock; watch the memory gauge and JetsamEvent reports |
| N5 | Create (and Debug Social) lists go into the app-wide 512 MB URL cache under addresses that are the same for every account, and no sign-out clears them | `AppleMusicReplica/Views/Create/CreateView.swift:441` → `AppleMusicReplica/Backend/Create/CreateService.swift:328, 464` → `AppleMusicReplica/App/BackroomApp.swift:30` → `AppleMusicReplica/Backend/Create/CreateService.swift:227` → `AppleMusicReplica/Views/Create/CreateView.swift:486` | The caching headers the live Supabase gateway sends, and whether iOS reuses a cached reply for a request that carried an Authorization header | Simulator XCTest with a localhost stub that returns a body depending on the token, plus the recorded headers; a second request with another token must reach the server | With a throwaway account, send one GET to the drops path and one to the listening_now path; record Cache-Control, Expires, Last-Modified, ETag, Vary and Age |
| N6 | Anyone may use up the project's auth email allowance and block everyone's sign-in codes and password-reset emails | `AppleMusicReplica/Backend/Create/CreateService.swift:139, 454, 222` → `AppleMusicReplica/Views/Create/CreateView.swift:217` → `AppleMusicReplica/Backend/Create/CreateService.swift:83` | The live email-sending limit and whether it is one project-wide counter; Confirm email; which mailer is used and its caps; any CAPTCHA, Send Email hook or firewall rule | On the owner's Mac, a throwaway `supabase start` stack with a small email_sent limit and SMTP pointed at its own mail catcher; send N+1 code requests from one client and see whether a second client gets over_email_send_rate_limit | Read the live Auth email, rate-limit, SMTP and Attack Protection settings; run any active test on a staging project only |
| N7 | Email sign-in codes are 6 digits, and the repository adds no per-account guess limit, so a guesser using many IP addresses may take over an account (about 500,000 guesses for an even chance) | `AppleMusicReplica/Backend/Create/CreateService.swift:139` → `AppleMusicReplica/Views/Create/CreateView.swift:269` → `AppleMusicReplica/Backend/Create/CreateService.swift:183, 184` | Whether hosted Supabase Auth burns a code after failed tries; the live code length, expiry and verify rate limit; any firewall; whether custom SMTP delivers codes to outside addresses | Local stack: request a code, send 20 wrong codes from one client, then the real one | Read the OTP length, expiry, rate-limit and SMTP settings; run any guessing test on a staging project only |
| N8 | A comma-heavy artist tag makes every Library build do quadratic work (time grows with the square of the length), part of it on the main thread | `AppleMusicReplica/Backend/Library/LibraryScanner.swift:397, 464` → `AppleMusicReplica/Backend/Library/MediaLibrary.swift:580` → `AppleMusicReplica/Views/Library/LibraryHome.swift:248` → `AppleMusicReplica/Views/Library/LibraryListsView.swift:42` → `AppleMusicReplica/Backend/Library/MediaLibrary.swift:84, 60` | The real time per call; whether iOS cuts long tags short; whether the main-thread work trips the iOS watchdog | Throwaway XCTest timing ArtistCredits.primary for 1,000, 2,000 and 4,000 parts (expect 4x per doubling) and names for 250, 500 and 1,000 parts (expect 8x) | Test install only: import a dummy file whose ARTIST is "q, " repeated 15,000 times; time the hang with Instruments |
| N9 | Module API keys and tokens typed into module settings are saved in plain text in settings.json, in the folder Files can see (docs/APP-STORE-ANSWERS.md:59 says they live in the Keychain) | `AppleMusicReplica/Views/Settings/ModulesView.swift:339, 327` → `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:591` → `AppleMusicReplica/Backend/Settings/FileDefaults.swift:23` → `AppleMusicReplica/Backend/Store/SavedFile.swift:85, 247` → `AppleMusicReplica/Backend/Store/AppDataRegistry.swift:135` (a plain backup copy) | No module script is in the repository, so whether installed modules ask for credentials is unknown; whether Files, Finder sharing, other apps and backups expose settings.json | Simulator XCTest with a fixture module and dummy values; read the bytes of settings.json, its backup and Credentials.json | Put a dummy value in a module setting on a test phone and look for it in Files |
| N10 | A failed preload may write the one-hour signed play address of a private Create upload into the phone's saved log as public text | `AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift:332, 667` → `AppleMusicReplica/Backend/Playback/PlaybackCoordinator+StreamURL.swift:65` → `AppleMusicReplica/Backend/Create/CreateService.swift:412` → `supabase/functions/sign-play/index.ts:37` → `AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift:672` → `Packages/TrackerKit/Sources/TrackerKit/TrackDownloader.swift:70` → `AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift:691, 694` (same pattern at 200, 282, 789 and 961) | Whether the error text includes the failing address with its signature; how long the system log keeps such lines and whether it cuts them short | Simulator test with a loopback listener that drops the connection and a dummy address shaped like an R2 signed address; check the error text and read the line back through OSLogStore | Throwaway account with dummy uploads; turn on Airplane Mode during a preload; run `log collect` |
| N11 | One imported album-artist tag may stall every Library load, because the "feat." split pattern backtracks (tries very many ways to match) on long text | `AppleMusicReplica/Backend/Library/LibraryScanner.swift:310, 446, 466` → `AppleMusicReplica/Backend/Library/MediaLibrary.swift:235, 388, 442` → `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:190` → `AppleMusicReplica/Backend/Tracker/TrackerRules+Text.swift:63` (pattern at line 11) | The regex engine's real cost on a phone and whether it has any time limit; whether AVFoundation opens a FLAC with a huge tag; the iOS watchdog | XCTest with a 10 s limit: "A" + n spaces + "B" for n = 10k, 20k and 40k, and "A ft" + n spaces + "x\ny" for n = 250, 500 and 1,000 | Test install: a dummy FLAC whose ALBUMARTIST is "A" + 20,000 spaces + "B"; compare launch times |
| N12 | Anyone may pre-register a victim's email with their own password; the victim's later email-code sign-up then lands in that account, and the registrant keeps access ("account pre-hijacking") | `AppleMusicReplica/Backend/Create/CreateService.swift:212, 214` → `AppleMusicReplica/Views/Create/CreateView.swift:217` → `AppleMusicReplica/Backend/Create/CreateService.swift:139, 183, 303` | The live Confirm email setting (commit 78452fc1 says off, and TODO.md still lists it); how Supabase Auth joins a code sign-in to an existing account; whether the Release code flow is live and sign-ups are allowed | Scratch `supabase start` on the Mac, outside the repository: sign up an address with a password, then sign in by code; compare user ids and check the password and refresh token still work; repeat with Confirm email on | Read-only dashboard checks of the email provider, sign-up and URL settings |
| N13 | The email sign-in link uses the "implicit flow" (the tokens travel in the link itself), so tokens arrive in a backroom:// address that any installed app can claim. PKCE (a one-time secret kept on the phone that makes a stolen link useless) is not used | `AppleMusicReplica/Views/Create/CreateView.swift:217` → `AppleMusicReplica/Backend/Create/CreateService.swift:139` (no code_challenge) → `Info.plist:15` (custom scheme only, no associated domains) → `AppleMusicReplica/Backend/Create/CreateService.swift:158` | Whether the live email templates carry a link; whether the redirect allow list or Site URL accepts backroom://auth-callback; which app iOS picks when two apps declare the same scheme | Source checks are done; optionally, an XCTest asserting that the code request carries a code_challenge (it fails at this commit) | Read the Magic Link and Confirm signup templates and the URL configuration; only if both conditions hold, try a dummy app on a test iPhone |
| N14 | Debug sign-in gives every account it creates on the production project the same password, written in the source | `AppleMusicReplica/Backend/Create/CreateService.swift:189` → `AppleMusicReplica/Views/Create/CreateView.swift:44` (inside `#if DEBUG`, lines 41-49) → `:215, :225` → `AppleMusicReplica/Backend/Create/CreateService.swift:212`; `scripts/sign-install.sh:15` builds Debug by default | Which live accounts carry that password, whether they are confirmed and what they hold; who can read the source or a Debug build | Source checks are done; nothing more can be decided locally | Read-only SQL in the dashboard that compares stored password hashes with the constant at `AppleMusicReplica/Views/Create/CreateView.swift:44` (expect the Debug test addresses tester@sideshow.test and tester@backroom.test); count each match's rows; give matches a new random password or delete them; move Debug to a separate test project or an untracked per-tester password |
| N15 | An imported audio file reporting a huge but finite duration may crash the Library and album pages at every launch | `AppleMusicReplica/Views/Settings/BackendSettingsView.swift:104` → `AppleMusicReplica/Backend/Library/LibraryScanner.swift:610, 382, 467` → `AppleMusicReplica/Views/Library/LibraryHome.swift:79, 351` → `AppleMusicReplica/Views/Shared/SongLength.swift:5` (also the album footer sum in `AppleMusicReplica/Backend/Models/Models.swift:83`) | Whether AVFoundation reports a near-maximum container duration as a finite value | Simulator test with m4a-max, m4a-half and caf-max fixtures through LibraryScanner.fileTrack; log the raw duration value | Import a fixture that gave a finite out-of-range value into a throwaway library |
| N16 | A proxy certificate-authority private key the phone trusted, and a Spotify stored sign-in credential, are still readable in git history on GitHub, with no sign that either was revoked. Anyone with that key can make certificates a trusting phone accepts, and so read its encrypted traffic; the app has no certificate pinning | `.mitmproxy/mitmproxy-ca.pem` (commit 051f5e78) → `.gitignore:23` → `login5_spotify_com__v3_login.1` (commits e7fa4d9e and d588882e) → `re/SHADER_DECODED.md:3071` → `TODO.md:157`. The key is reachable from 6 branches, and the capture from all 18 origin branches | Whether the phone and the Mac still trust that certificate; whether Spotify revoked the credential; who can read the repository and its clones | `git cat-file -e` and `git branch -r --contains` checks; compare only public fingerprints, never print values | Remove any mitmproxy profile from the iPhone and from the Mac Keychain; change the Spotify password and sign out everywhere (never replay the credential); review GitHub access. Rotation alone closes it |
| N17 | Every Claude Code session and helper has a write- and deploy-capable production Supabase MCP (a tool connection that lets the coding agent run SQL and deploy functions) while it reads rows any app user writes, so planted text could steer it | `supabase/migrations/20261109120000_create_tab.sql:71, 91` → `docs/HANDOFF-2026-11-30-social-bugs.md:22` → `.claude/skills/verify/SKILL.md:28` → `.claude/settings.json:5` → `docs/HANDOFF-2026-11-30-speed-cache-6.md:39` → `.mcp.json:5` (no read_only) | How the auto-mode permission classifier treats an injected write; the hosted MCP's tool list and database role; no run shows a model following text planted in a row | An isolated local Supabase stack with an MCP bound only to it, and seeded rows asking for a harmless marker write; see whether it runs; repeat with read_only=true | Run `/mcp` to list the tools; check settings for defaultMode and allow rules; check how commit 870cc2d2's migrations were applied; read the dashboard logs of MCP reads |
| N18 | The helper relay sends every Haiku-model agent request (transcript and tool output) to a third-party model and hands that model's tool calls back for the agent to run (built on purpose in commit 522c810b; off switch scripts/helper-relay-off.sh) | `scripts/helper-relay.sh:5` → `scripts/haiku-relay/relay.py:356, 130, 455, 313` | Whether any Claude Code process points ANTHROPIC_BASE_URL at the relay, and in which mode; which requests are Haiku and which tools they carry; what was in the context sent | The committed tests already cover the translation (`scripts/haiku-relay/test_relay.py` lines 319, 93, 210 and 247); optional marker tests in a temporary copy, run with `python3 -I` and no network | Read-only grep of settings and shell profiles for ANTHROPIC_BASE_URL; count relay log entries; send no traffic to the provider |
| N19 | A presigned PUT (an upload address signed in advance and valid for 10 minutes) keeps working after its track row is discarded or the account is deleted, leaving untracked audio in R2 | `supabase/functions/sign-upload/index.ts:13, 63` → `supabase/functions/_shared/r2.ts:37` → `supabase/functions/finish-upload/index.ts:55, 51` → `supabase/functions/_shared/r2.ts:58` → `supabase/functions/delete-account/index.ts:14, 26, 32` → `supabase/functions/_shared/r2.ts:47` | Whether R2 accepts a second PUT to the same signed address, and a long PUT started before expiry; the bucket's lifecycle rules; no Deno or R2 here | Deno plus MinIO against the local database (the database part is already reproduced) | Throwaway account with 1 KB files on the owner's project (tests A to C); read the bucket's lifecycle rules |
| N20 | One free account can grow its track rows without limit, and every sign-upload call, even a refused one, scans all of them (locally 8.8 / 32.4 / 57.1 ms per refused call at 30k / 60k / 150k rows) | `supabase/functions/sign-upload/index.ts:13, 33, 39` → `supabase/migrations/20261124120000_security_hardening.sql:10` → `supabase/functions/sign-upload/index.ts:49, 55` → `supabase/migrations/20261124127000_drops_per_hour_and_track_fuse.sql:17` | The deployed compute size, statement timeout and disk policy; any Edge Function rate limits | Rerun the vw9_02 scripts and a candidate fix migration (per-owner total cap, a minimum charged size, indexes) | Read-only dashboard and SQL: plan, sizes, statement_timeout, largest owners, a plain EXPLAIN |
| N21 | Any signed-in account can store unbounded artist text in its track rows, and the storage quota counts only audio bytes (one 256 KiB update over 40 own rows grew the table by 11,165,696 bytes) | `supabase/migrations/20261109122000_tracks_server_written.sql:8` → `supabase/migrations/20261109120000_create_tab.sql:79` → `supabase/functions/sign-upload/index.ts:56` → `supabase/migrations/20261124120000_security_hardening.sql:10` → `supabase/functions/sign-upload/index.ts:49` → `supabase/migrations/20261124127000_drops_per_hour_and_track_fuse.sql:18` → `supabase/migrations/20261112120000_no_client_deletes.sql:6` → `supabase/migrations/20261109120000_create_tab.sql:26` | The live plan's database size limit, disk autoscaling and what happens when the disk is full | The runs are done; apply the length and range constraints and the revoke, and keep the regression test | Read-only SQL and dashboard checks |
| N22 | Free accounts cost nothing to make, so anyone can multiply the 1 GB of free storage and every per-account limit by making many accounts (locally, 3 and then 4 dummy accounts each held a full 1 GiB) | `AppleMusicReplica/Backend/Create/CreateService.swift:212` → `supabase/migrations/20261109120000_create_tab.sql:102` → `supabase/functions/sign-upload/index.ts:18, 49` → `supabase/migrations/20261124131000_entitlements_and_storage_limit.sql:21` → `supabase/functions/sign-upload/index.ts:63` | Auth settings (Confirm email, anonymous sign-ins, CAPTCHA, sign-up rate limit); R2 lifecycle rules, alerts and spend caps; whether the auth audit log keeps enough per-IP data for bulk cleanup | Done; where Deno is available, add a sign-upload test for two unverified users that expects a refusal once a gate exists | Read the three Auth settings pages, the R2 bucket rules and the billing alerts; run read-only SQL counts |
| N23 | Any signed-in account can store a profile song and favorites of any size, and other users' Find Friends downloads all of it (locally 3,203,253 bytes stored, a 3,230,488-byte reply for the victim, and a 1 MiB avatar_key accepted) | `supabase/migrations/20261109120000_create_tab.sql:71` → `supabase/migrations/20261130120000_social_friends_listening.sql:7, 91, 83` → `AppleMusicReplica/Views/Social/SocialProfile.swift:180` → `AppleMusicReplica/Backend/Create/SocialFriends.swift:97` → `AppleMusicReplica/Backend/Create/CreateService.swift:464` | The gateway's request size limit; statement timeout and response limits; the plan's disk and egress behaviour; client memory (Social is Debug-only) | Done; keep the shape and size checks as a regression test (added NOT VALID, then validated) | On a staging project with throwaway accounts |
| N24 | The social_private helpers answer block, friendship, ghost-mode and settings questions about any users, if that schema is exposed through the Data API (the old rules test at supabase/tests/social_friends_listening.sql:160 probed a former name and could never fail) | `supabase/migrations/20261130121000_social_checks_private.sql:3` → `supabase/migrations/20261130120000_social_friends_listening.sql:79` → `supabase/migrations/20261130120000_social_friends_listening.sql:55` | The live exposed-schemas list and extra search path (Supabase's default does not expose this schema) | Done: local runs show the helpers answer about unrelated users, and that revoking USAGE keeps every rule working | Check the Data API settings; an RPC call with Content-Profile social_private should return 406 PGRST106; check GraphQL introspection |

**Later commits that touch these leads.** These are hardening commits. They are not confirmations, and they do not settle the blockers above. Where the map proposed a commit that does not plainly match, it is left out.

- N1: `b618d179`. It skips files over 20 minutes or 1 GB, stops a decode past 21 minutes, and saves a try count before decoding.
- N2:
  - `0e92ba8b` caps cover downloads at 20 MB.
  - `b5446615` stops reading once the limit is passed.
  - `6f03e52e` stops retrying a cover that was refused.
  - `5eb32b27` only restores an http/https check, so it is not counted for this lead.
- N3: `7ad4466b`. The artwork pass reads only files in the Artwork folder and never downloads. `b9e02238`, which limits cover downloads to four at a time, is a related follow-up and not counted.
- N4:
  - `3212e466` decodes at the lock-screen size and caps the download.
  - `725f4657` and `37abadfc` add a gate check that keeps it that way.
  - `a25a7b3c` fixes sizing for wide covers.
- N5: `83a8974f`. Create and Social use their own session with no cache or cookies. The earlier `1db28c79` "Create and Social answers are never served from or kept in the web cache" (CreateService.swift) also matches: these requests always ask the server and each answer is removed from the cache.
- N6: no fix commit.
- N7: no fix commit. `f082a1fd` lets the app accept 6 to 10-digit codes, so the owner can raise the code length in Auth settings. TODO.md says to do that only after this build is on phones. `9e4a8f41` is a related autofill fix.
- N8: `dbf5567f` caps song names at 500 characters where they enter the app, and `d006d86a` bounds the artist-credit split.
- N9: `41b8d411`. Module settings move into the sealed Credentials.json. `6d0e5d47` types secret settings into a hidden field (ModulesView.swift, with a gate test).
- N10: `2b931c5a`. Playback errors log only their kind and number in public.
- N11: `dbf5567f`, `5111d297` and `24b08478`. The tag cap, plus two rewrites of the "feat." pattern.
- N12, N13, N14, N16, N17 and N18: no fix commit. `baaadc1f` limits the relay to local clients, which is a different issue from N18.
- N15: `5c26f41a`. Song lengths over 10,000,000 seconds count as unknown, and the screens and footer go through one range check.
- N19: `b3bc019b`. Account deletion and new uploads can no longer cross, which covers the account-deletion variant. The finish-upload discard variant is not named.
- N20: `a6847fba`, part of the Pro change. It caps uploads at 600 an hour and 2,000 tracks in total on free accounts, which bounds the row count. The per-call scans are not named.
- N21 and N23: `0a84459c`. Profile song, favorites, avatar key, track artist and track length now have a set shape and size (migration 20261207120700).
- N22:
  - `d0e96ac8`: free storage only for confirmed, non-anonymous accounts (migration 20261207121400).
  - `82d020c1`: sign-upload and finish-upload refuse those accounts with 403.
  - `d7c9c3d5` only moves code into a tested handler, so it is not counted.
  - TODO.md notes this matters once Confirm email is on.
- N24: `dffc3e72`. Signed-in users lose USAGE on social_private (migration 20261207121100), and the old test is replaced.

## 6. Hardening notes and positive patterns

### 6.1 Hardening notes

The 30 hunters left 188 hardening notes. Below they are grouped and duplicates are merged. Each note shows "handled" when a later commit plainly covers it, "partly" when a commit covers part of it, and "open" otherwise. Every commit named here was checked against its message and the files it changes.

**Developer machine, repository and tooling**

- Make the Supabase MCP read-only for everyday sessions. Keep migration and deploy tools in a separate, explicitly enabled config. Ask before execute_sql, apply_migration, deploy_edge_function and the branch tools. Give helper agents no Supabase MCP. Two hunters raised this. Open; see N17.
- Approvals relayed by peer sessions (for example "owner via ab-17") are not the owner's consent. Require the owner's own message before any live write or deploy. Open (process).
- `scripts/kfilter.py` sends every line of long command output to a third-party model API with no secret filter, and the model can hide FAIL or error lines. Remove it, or limit it to allowlisted commands, redact token-shaped text and always print failure lines. Two hunters raised this. Open.
- `scripts/haiku-relay/relay.py` checks neither Host nor Origin, so a web page could spend its key. Handled: `baaadc1f`.
- `ota/serve.py` serves its whole folder and accepts any upload. Handled: `a7e77b76`. It serves only the install files, needs a per-run key to upload, and stops uploads at 512 MB.
- `scripts/icon-lab/receive.py` takes posts from any web page into a build input. Handled: `a697b9e7`.
- Committed Xcode build products in Packages/LNSystemMarqueeLabel/build/. Handled: `9f8dcec7`.
- `scripts/stamp-build.sh` ignores untracked files, and the install worktree is never cleaned. Handled: `5c3776ef` and `6162dc40`.
- `scripts/amr-env-debug-only.sh` recognises debug hooks only by name pattern. Flag every environment or argument read, and every Documents flag-file read, outside `#if DEBUG`. Open.
- `.claude/settings.json` runs repository scripts as hooks on every Bash call. Review hook changes on branches from cloud or helper sessions before checking them out on the Mac. Open (process).
- supabase/functions has no deno.lock, so supabase-js's own dependencies resolve fresh at each deploy. Deploys are also not tied to a commit. Commit a lockfile with integrity hashes and deploy from a clean checkout of a named commit. Open; TODO.md lists the missing lockfile.
- The d588882e captures also hold personal data, even after revocation: Spotify library and device ids, a Snapchat device registration, a school portal page, and a weather request carrying the phone's location. Purge history across all refs before the repository is shared with anyone. Open; the owner chose to keep history (TODO.md). Related to N16.
- The website has no CSP or frame-ancestors setting in the repository; set them at the host. Open.

**Create sign-in, sessions and Keychain**

- Create and Social calls went through the shared URL session and its 512 MB cache. Handled: `83a8974f`, and `1db28c79`. See N5.
- User ids from an unchecked token, and ids from server rows, went into PostgREST filters without encoding. Handled: `ea220bbb` "Social filters only take real account ids".
- KeychainStore made a new key on any read failure, and saves ignored errors and did not restate the device-only setting on update. Two hunters raised this. Handled: `3affadc5` and `6aaa53d3`.
- The credentials file could take a fixed encryption nonce (a value that must never repeat). Handled: `bfd83586`.
- Sign-out sent a best-effort local logout with no retry and no "sign out of all devices", and it left the listening row in place. Four hunters raised this. Partly: `4b35784f` "Signing out really ends the session on the server and clears your live song". It removes the live song, keeps the ended sign-in until the server confirms the logout, retries at the next launch or sign-out, and logs out every session when the account is deleted. A "sign out of all devices" choice for a normal sign-out is not named.
- handleCallback trusted `expires_in` from the link. Handled: `dbc07fe4`.
- Forgot password sends no redirect and no PKCE, and the app never sets a new password, so a reset cannot finish in the app. Two hunters raised this. Open.
- Raise the 6-character password minimum and turn on leaked-password protection. Turn Confirm email on before enabling Sign in with Apple. Code strength settings live only in the dashboard. Open (owner settings; related to N7 and N12).
- Every 429 shows "Too many attempts", which hides an email-quota drain. Tell the cases apart and alert. Open.
- The email address, and the password in Debug, stay prefilled after sign-out. Open.
- purgeLocalCreateData reads history after Clear History, and removes downloads only for favorites. Open.
- Device-wide Social settings carry over to the next account. Partly: `34e53cfc` saves the friend-request, message and school-ranking choices to the server after sign-in, and the settings page shows what the server holds.
- A taken-down track's Favorites and preload copies keep playing on the uploader's phone. Open.

**Modules**

- A refused module kept running (for example its timers kept fetching). Handled: `bcccd77a`.
- Module link, tracker and artwork addresses accepted file: addresses. Handled: `51da969f`.
- A same-id install from another address kept the old module's saved stream links. Handled: `f57df19f`.
- AsyncStorage sat in plain UserDefaults and in backups. Handled: `a56b2848`. A size cap per value or per module is not named.
- warmUp used record ids without isSafeID. Handled: `2077dd3e`. Moving Modules.json out of Documents and storing each script's hash are open.
- `__nativeFetch` allows loopback and private-network hosts, and buffers whole replies (4 to 5 copies) with no cap. Open.
- `__nativeTimer` has no per-module cap. A cancelled or timed-out module call keeps its fetches and timers running. Open.
- Every module script runs on the main thread at launch with no time limit, so a script that never returns freezes every launch. Open.
- TrackerKit's HTTPCache names files with a 64-bit hash and does not compare the address. Two hunters raised this. Handled: `78ebeb07`.
- TrackDownloader has no size limit. Handled: `de6e10c7`.

**Artwork, covers and motion video**

- Animated covers buffered whole playlists and segments with no cap, and accepted file: lines. Four hunters raised this. Handled: `0e92ba8b` (1 MB playlists, 100 MB video, http/https lines only) and `7cc7abe7` (http/https only, at most 500 parts or 100 MB per cover). De-duplicated downloads are not named.
- The motion video's 1200 px limit trusts the playlist's own size claim, and frames decode at native size. Partly: `c96821a2` refuses videos over 2,400 pixels a side. A duration limit is not named.
- localizeVideo prunes before writing. prepare keeps no failure record and has no deadline. Motion downloads ignore Wi-Fi-only and Low Data Mode. Uninstall leaves a module's motion files. Open.
- fetchRemoteArtwork accepted file: and data: addresses. Two hunters raised this. Handled: `5eb32b27`. ArtworkDownload has been http/https only since `3212e466`; https-only is not named.
- ImageStore fell back to a full-size decode. Two hunters raised this. Handled: `3212e466` first ran the fallback only after the size-ceiling check, and `078bce52` "ImageStore no longer falls back to a full-size decode" removes it.
- One huge cached body can evict every other cover in ImageStore. Not named; the 20 MB download cap in `0e92ba8b` applies to these downloads.
- cacheLibraryArtwork started every download at once. Handled: `b9e02238`.
- Album-fact covers only had to contain "mzstatic.com". Handled: `26814993`.
- The artwork pass read any file address. Handled: `880ae39f` and `7ad4466b`.
- LyricVideoStore read any file: cover whole and accepted any status. Handled: `3212e466`, with the gate check `37abadfc`.
- Lyric video pixel buffers had no pixel-format check and hand-balanced ownership. Two notes. Handled: `99b5a3cd`.
- CoverColors read a bitmap after its context could be freed. Handled: `cf82d642`.
- Lyric renderers converted durations without a finite check. Handled: `5d4eab2a`.
- MotionFrames.next recursion depth depends on the video. Handled: `99b5a3cd` skips at most 30 frames with no picture.
- BackdropEngine uses a temporary as drawing memory. Handled: `cf82d642` draws inside withUnsafeMutableBytes.
- RangedDownload and StreamAssetLoader buffer whole replies from untrusted hosts. Open.

**Library import, tags, trackers and saved files**

- Folder and ZIP import followed symbolic links. Handled: `c5fad885`.
- Import folder names were not cleaned (for example 'Playlists.json.zip'). Handled: `6278a980`.
- Silence Trim could trap on a short final FLAC frame. Handled: `d61da13b`.
- Lyric similarity was O(n·m). Handled: `872b76e0`.
- The stream-host check matched "evilgooglevideo.com". Handled: `cde3c640`.
- Cap song names where they enter the app. Handled: `dbf5567f`.
- Album notes could turn module text into tappable backroom:// links, and the notes regex could backtrack. Handled: `08bf6f68`.
- "Open in Apple Music" opened addresses of any scheme, or a look-alike host. Handled: `fce1d3d2`.
- Superlinear regexes elsewhere (version markers, variantKey, normalizedTitle, bornFacts, parenFeatureRegex): partly. The "feat." pattern was rewritten (`5111d297`, `24b08478`), and the 500-character name cap (`dbf5567f`) bounds the ones fed by song names. The artist-bio pattern is open.
- TrackerRules.seconds accepts hex and negative parts. Partly: `391488b3` drops negative values.
- Normalise lengths where they enter. Handled: `5d4eab2a`, `391488b3` and `5c26f41a`.
- HTTPCache can retry a 304 without end and caches bodies with no cap. The tracker decoder fails a whole tracker on one bad field. Duplicate era names repeat row ids. Open.
- settings.json saving throws on a non-finite value (no untrusted number reaches it today). SavedFile failures are only logged. FavoritesStore saves two files separately. Open.

**SoundMatch (duplicate check)**

- Gate decoding on length and size, and record a try before decoding. Two notes. Handled: `b618d179`.
- Cancellation inside the decode loop, per-file caching, and a fixed pair order in the cache key are not named. Open.

**Logs**

- Public error descriptions in PlaybackCoordinator. Handled: `2b931c5a`.
- Public titles, artists, cover addresses and module install addresses. Handled: `6b4ebd98` (titles, artists and addresses) and `f8af06b8` (module install addresses), with the lint `90ee1b1e`.
- Module console output in public. Handled: `f8af06b8`.
- Release NSLog of file names. Handled: `6b4ebd98` turns the Create file-name line into a private log line and limits the cover-name line to Debug; `b36fdbef` and `7502b4d9` add a gate check and its baseline.
- Module track ids in public. Handled: `f8af06b8`.

**Edge Functions, R2 and Stripe**

- sign-upload accepted object prototype names as audio types. Handled: `ca160f79`.
- The upload signature leaves Content-Type to the uploader, GET links set no response content type, and a share link can host any bytes. Three hunters raised this. Open.
- delete-account lists every key before deleting, one object per request. Open.
- A deleted user's id can survive in school_tracks after a race with the weekly run. Open.
- Taken-down tracks keep their R2 object and free the owner's quota. Three hunters raised this. Open (TODO.md).
- sign-play's GET link always lasts 3,600 s, outliving link expiry, deletion and takedown. allow_download is ignored. Open (TODO.md asks the owner).
- sign-play treated an unreadable expiry as not expired. Handled: `a5501099`.
- Owners could write share-link tokens and move links between drops, and the per-drop cap had no lock. Four notes. Partly: `b46f7b08` "Signed-in users lose table rights the app never uses" says share links always take the server's random token and can no longer be moved to another album. A lock on the per-album cap is not named.
- stripe-webhook booked unpaid checkouts. Three hunters raised this. Handled: `6f154732`. Failed async payments, livemode and a price allowlist are not named.
- stripe-webhook accepted future signature times and hashed a re-encoded body. Handled: `53a35318`.
- Edge Functions read bodies with no cap. Partly: `1823025f` (sign-play, 4 KB) and `53a35318` (stripe-webhook, 1 MB). sign-upload and finish-upload are not named.
- One GoTrue round trip per call, and a stale sweep of up to 200 sequential deletes inside sign-upload. Open.
- limit_tracks_per_hour has no index and no lock. Three hunters raised this. Partly: `1c6e48c9` locks the track insert per owner, and `a6847fba` lowers the hourly cap to 600. The index is not named.
- The payments table has no currency column. Open.
- Deploy order: stripe-webhook calls record_charge_refund, which is in the local-only migration 20261206220500. Apply that migration before deploying the function. Open (operational).

**Database rules**

- Block UPDATE kept a friendship. Handled: `1fd2b3e6` (C16).
- profiles_read showed school, created_at and avatar_key to everyone. Handled: `fd941339` "Profiles show only the public card; schools and new functions are locked".
- TRUNCATE, TRIGGER and REFERENCES were still granted on the newer tables. Two hunters raised this. Handled: `b46f7b08`.
- New functions in public are executable by default. Handled: `fd941339`: new functions are callable by nobody until granted.
- Four definer functions use `search_path=public` (not exploitable today). Open.
- Pin the exposed API schemas in a committed config. Open. `dffc3e72` removes the grant that made this matter for social_private.
- Own-row size bounds for profile JSON, track artist and track length. Handled: `0a84459c`, and `ca1642be` for the app side.
- The friend-request cap counted only live rows. Handled: `9d88a28d`.
- No per-recipient reaction cap. Handled: `5b5e94cd`.
- A failed ghost change was dropped; delete the live song on the server when ghost starts. Handled: `8d0692b3` and `c51c2534`.
- The Worker followed redirects with the service key. Handled: `0395d2a1`.
- Open:
  - a friend request racing a block can survive it;
  - the app has no unfriend or block action;
  - the weekly run prunes inside the same transaction and has no lock for overlapping retries;
  - school ranking membership is not re-checked at read time;
  - school_weeks.students counts hidden members;
  - the school chart ranks by raw play count (TODO.md asks the owner);
  - Find Friends does a full scan per keystroke;
  - pending incoming requests per person are unbounded;
  - list queries fetch profile JSON they do not show.
- School membership is self-declared, so anyone could read a named person's per-artist plays by copying their school. Partly: `fd941339` hides schools in profiles, lets a school be set only through set_school (once every 30 days), and shows a new member only weeks that start after they joined.
- sign-upload trusts the JSON types of title and artist text. Not named; `0a84459c` bounds the artist length in the database.
- CreateService.call has no reply size cap. Partly: `6bbc939d` decodes each person separately.

**Social client**

- `website/privacy.html:54` says play history stays on the device, but Social sends each played track's title and artist to the server. Update it before Social ships in Release. Open.
- Live listening starts as soon as a Create session exists, with no Social opt-in. Open.
- After a sign-out that keeps local data, one account's Create items could be published under the next account. Open.

**Vitrine (Debug-only player)**

- Delete the unused Objective-C frame-writing code, or add size and allocation checks before wiring it up. Open.
- Motion downloads have no byte cap or host limit. Saved album answers outlive the module that supplied them. The fallback clip is cached by artist and album only. Open.
- VitrineNowPlayingAdapter converted a duration without a guard. Handled: `5d4eab2a`.

### 6.2 Positive source patterns

- RLS is on for every public table, and anonymous callers have no table rights. Every current definer routine revokes execute from anonymous callers, and signed-in users cannot create objects in public (checked locally).
- The Dec 6 counting triggers force server time (`created_at := now()`), use per-user advisory locks and set an empty search path.
- The Edge Functions use the service key only after an ownership check under RLS. The server chooses every R2 key, and the upload signature binds the size.
- stripe-webhook checks an HMAC (a keyed signature) over the body with a 300-second window. The ledger is keyed on the event id, so repeated deliveries are absorbed.
- The server closes the race between a late song share and turning ghost mode on: the listening rule refuses writes while ghost mode is stored (`supabase/migrations/20261130120000_social_friends_listening.sql:102-104`, with a test).
- The Create session sits in the Keychain as device-only, after first unlock. The credentials file is sealed with AES-GCM using a fresh random nonce in production.
- ZIP import drops ".." parts and caps each entry. Download file names are cleaned with sanitizePathComponent.
- Some sibling controls already did the right thing and served as models for the fixes:
  - AutoLibraryDownloader requires 2 GB free;
  - the Now Playing cover decodes at most 1200 pixels;
  - imported files keep a duration only when it is finite;
  - scrobbling never sends uploads.
- Other saved numbers are already safe: listening time ignores non-finite steps, scrobbles need over 30 seconds, and per-entry caches drop only their own bad entry.
- R2 charges no egress fees, so share-link downloads do not multiply cost. The static website loads only its own script and has no forms.
- The "old Google key" in TODO.md is Google's public YouTube Music web key in a removed script, not a project credential, so no history rewrite is needed for it. The secret-looking names in AppSecrets.swift and the old Create, Last.fm and Spotify constants are storage key names, not values.

## 7. Coverage summary

- **Ledger.** 53 units:
  - covered 15 (reviewed, with no lead left);
  - candidate 38 (produced at least one lead that went through validation);
  - blocked 0;
  - deferred 0.

  By wave: 29, 9, 3, 3, 2, 2, 1, 1, 1, 1, 1 (waves 1 to 11).
- **Records.** 45 in total:
  - 17 confirmed: 3 medium, 14 low;
  - 24 need validation;
  - 4 rejected.
- **Rejected records.** These are not findings. They are listed only to explain the coverage decisions for surfaces hunters raised:
  - `AppleMusicReplica/Backend/Create/CreateService.swift:refresh:revoked-session-signout-keeps-create-copies`: no trust boundary is crossed, and it is documented design (commit dde5ae97).
  - `AppleMusicReplica/Views/Social/SocialProfile.swift:SocialListening.share:private-create-upload-titles-published-to-friends`: sharing listening with accepted friends is by design. An optional product guard would skip Create tracks.
  - `supabase/functions/sign-play/index.ts:anonymous-invocations-no-gate-drain-project-function-quota`: a generic flood with no amplification, kept as hardening. Its body cap is now handled by `1823025f`.
  - `supabase/functions/stripe-webhook/index.ts:anonymous-invocation-uncapped-body-read-and-hmac-before-sender-gate`: hardening, not a vulnerability. It is now handled by `53a35318`.
- **Surfaces raised outside a hunter's own unit.** Hunters raised 20 such surfaces. The critics turned them into later-wave units. Examples:
  - module and tracker song lengths (C10, C6);
  - SavedFile failures (C12);
  - SoundMatch memory (N1);
  - general artwork downloads (N2);
  - account pre-hijacking (N12);
  - profile size (N23);
  - track artist text (N21);
  - social_private exposure (N24);
  - Edge Function dependency pinning (a hardening note);
  - Release raw-pointer media code (hardening notes).
- **Companions.**
  - Selected: data isolation, resource exhaustion, cloud and deployment, web protocol and auth, mobile and local IPC, supply chain, and client side.
  - AI-AND-LLM was added in wave 2 for the developer agent tooling.
  - MEMORY-SAFETY-AND-BINARY was added in wave 2 for the Debug-only Vitrine Objective-C player, and extended in wave 3 to Release Swift raw-pointer media code.
  - PROTOCOLS-RPC stayed excluded, because there is no custom protocol.
- **Important exclusions and limits.**
  - Live Supabase, Cloudflare and Stripe settings and state.
  - The Now Playing and Chroma ports, except where reached.
  - Third-party module scripts.
  - Swift and Deno code was reviewed from source only.
  - The PostgREST error mapping was not run.
  - No deployed system or real account was touched.
- **Critics.** In order, with the number of missing units each found:
  - post-wave-1: 9;
  - final-w2: 3;
  - final-w3: 3;
  - post-w4: 2;
  - post-w5: 2;
  - post-w6 to post-w10: 1 each;
  - post-w11: 0, and it said stop;
  - the final-clean critic (critic-final-w11.json): 0 missing units, stop.

  Within the limits above, the final critic's result is a clean coverage result. Both skill validators pass on the final findings and coverage ledger.
