# Needs validation: open leads from security audit run 1

This file lists the 24 records the audit could not settle. Each one is a **lead**: a possible problem whose source trace holds, but where one deciding fact is outside the repository. That fact is a live setting, Apple or iOS behaviour, provider behaviour, or the state of a device or account. None of these is a confirmed vulnerability. None has a severity.

- Audited code: commit `07b082882ff6fae9bf935ff59073e49fdcd8d73a` (short `07b08288`), clean tree. Every repository path and line number below refers to that commit, unless another commit is named next to it. Three kinds of path are not repository files at that commit: paths under `agents/` and `tools/pgcheck.sh` are the audit's own working files; files named under "Later change" (such as `scripts/create-own-session.sh` and `supabase/functions/_shared/caller.ts`) were added by those later commits; and the relay logs in lead 6 are local files on the owner's Mac.
- Later changes: fixes landed afterwards on branch `claude/weekly-usage-cleanup-5jsojs`. Each lead says which later commit, if any, touches it.
- Run: Cloudflare security-audit skill, `deep` profile, all six phases, first run (no earlier run was reused). Final records: 45. Of these, 17 are confirmed, 24 need validation (this file) and 4 were rejected. Rejected records are not findings and are not listed here.
- How the audit ran: source review plus local checks only. The iOS app and the Deno Edge Functions cannot run on the audit machine, so their review is source-only. The only things run were the SQL migrations with dummy users on a throwaway local Postgres 16, and plain Node checks of the Cloudflare worker. No deployed endpoint, provider API or real account was contacted.

## Words used in this file

- **Lead**: a possible problem that is not proven yet.
- **Blocker**: the exact fact the audit could not see, which decides whether a lead is real.
- **Hardening commit**: a later change that makes the code safer on the lead's path. It does not prove the lead was real. The repository's `Closes-bug:` wording on such commits is its own convention, not a confirmation by this audit.
- **Publishable key**: the public API key built into the app. It names the project but is not a secret, so anyone can call the public endpoints with it.
- **RLS (row-level security)**: database rules that decide which rows each signed-in user can read or change.
- **SECURITY DEFINER function**: a database function that runs with its owner's rights instead of the caller's.
- **Exposed schemas**: the list of database schemas the public Data API lets clients call.
- **Presigned URL**: a web address with a built-in signature. Anyone holding it can read or write that one file until it expires.
- **R2**: Cloudflare's file storage, where Create uploads live.
- **Access token / refresh token**: the keys that keep a user signed in. A refresh token can get new access tokens until it is revoked.
- **OTP (one-time code)**: the code sent by email to sign in.
- **Rate limit**: a cap on how many requests are allowed in a time window.
- **CAPTCHA**: a check that a person, not a script, sent a request.
- **Implicit flow**: a sign-in style where the tokens are put straight into the link the browser opens.
- **PKCE**: a sign-in style where the link carries only a one-time code that only the app that started the sign-in can trade for tokens.
- **Custom URL scheme**: an app address such as `backroom://`. iOS does not reserve it for one app.
- **Universal link**: an `https` link tied to a web domain the app proves it owns.
- **CA (certificate authority) private key**: the key that signs website certificates. A device that trusts the CA accepts any certificate made with that key.
- **Certificate pinning**: an app check that accepts only certain certificates for its own servers.
- **MCP server**: a connector that gives an AI coding agent tools. Here it gives Claude Code sessions direct access to the live Supabase project.
- **Prompt injection**: text hidden in data that tries to steer an AI agent into doing something it was not asked to do.
- **Jetsam**: iOS ending an app that uses too much memory.
- **Backtracking regex**: a text pattern whose matching time can grow very fast on certain long inputs.
- **Unified log**: the iPhone's system log. It can be collected later in a sysdiagnose or from a paired Mac.
- **Phase 5 review**: the audit's last step, where a fresh reviewer re-checked each record. "Non-material replacement" means the reviewer corrected details without changing what the record concludes.

## Before running any check

- Every local check and owner check below comes from the record. They are bounded on purpose: read-only looks first, then throwaway accounts, a throwaway install, a local stack or a staging project. Never run a guessing, flooding or load test against the live project or real users. Never replay a captured credential. Never print a secret value.
- The checks describe the code at `07b08288`. Where a hardening commit landed, run the same check on a build of the branch to see whether the problem still shows.
- The repository TODO says two things about the branch: its app changes have not been compiled for iOS yet, and its new migrations and Edge Function changes were tested on a local database only and wait for the owner's OK before going live. A server-side hardening commit has no effect on the live project until it is applied.

## How the leads are ordered

The order says what to look at first. It is not a severity.

1. **Group A (leads 1-7): no fix commit, and the lead touches live secrets, live accounts or production access.** Nothing on the branch changes these, and most can be settled by a read-only look at a device, a dashboard or a setting.
2. **Group B (leads 8-14): backend leads where a hardening commit landed, but a live setting or a not-yet-applied migration still decides the outcome.**
3. **Group C (leads 15-24): on-device leads where the app has a hardening commit and the open question is iOS or Apple framework behaviour.** Leads that could expose one person's data to someone else come before leads that only affect the app's own memory or speed on one phone.

## Summary

| # | Lead | Who could cause it, and what is at stake | What decides it | Later change on the branch |
|---|---|---|---|---|
| 1 | Proxy CA key and Spotify credential still in git history | Readers of the repo or a clone; the phone's TLS trust and the owner's Spotify account | Whether the phone and Mac still trust the CA; whether the Spotify credential was revoked | No fix commit |
| 2 | Debug sign-in gives live accounts one shared password | Readers of the source, history or a Debug build; accounts Debug builds created | Which live accounts carry the constant and are confirmed | No fix commit |
| 3 | Pre-registering someone's email with your own password | Anonymous caller; a later user's Create and Social account | Live "Confirm email" setting; how Supabase Auth treats a code sign-in to an existing account | No fix commit |
| 4 | Sign-in link tokens travel over `backroom://` | Another app on the same phone; the user's session tokens | Live email templates and redirect settings; which app iOS picks | No fix commit |
| 5 | Production Supabase MCP is not read-only while agents read user-written rows | Any app user who writes row text; owner-level database and deploy tools | Whether injected text leads to an unapproved write; the hosted MCP's role and tools | No fix commit |
| 6 | Helper relay sends Haiku-lane agent traffic to a third-party LLM and runs its tool calls | The third-party provider; agent transcripts, local secrets, tool runs on the Mac | Whether any Claude Code process used the relay with that lane on | No fix commit |
| 7 | Anyone can use up the sign-in email allowance | Anonymous caller; every user's codes and reset emails | Live email limit, mailer, autoconfirm behaviour, CAPTCHA | No fix commit |
| 8 | 6-digit email codes guessed from many IP addresses | Anonymous caller with many IPs; any account that signs in by code | Whether hosted Auth burns a code after wrong tries; live limits | `f082a1fd` (code length only) |
| 9 | Free accounts multiply free storage and every per-account limit | Anyone who makes accounts; the R2 bill and abuse limits | Live sign-up settings; R2 lifecycle rules and spend caps | `d0e96ac8`, `82d020c1` (not live yet) |
| 10 | An upload link still works after its track row is gone | A signed-in account owner; untracked R2 storage and the deletion promise | Whether R2 accepts a reused presigned PUT; bucket lifecycle rules | `b3bc019b` (deletion variant) |
| 11 | `social_private` checks answer about any users if that schema is exposed | A signed-in user; other people's blocks, friendships, ghost mode, settings | Live exposed-schemas and extra-search-path settings | `dffc3e72` |
| 12 | Profile song and favorites of any size | A signed-in user; other users' Find Friends, shared database disk and traffic | Live request and response limits, timeouts, disk plan | `0a84459c` |
| 13 | Unbounded artist text in Create track rows | A signed-in user; shared database disk | Live disk limit and full-disk behaviour | `0a84459c` |
| 14 | Unlimited track rows, and each upload request scans all of them | A signed-in free account; shared database time and disk | Live compute, timeouts, disk policy, rate limits | `a6847fba` (row count only) |
| 15 | A private upload's signed play address may land in the phone log as public | Anyone given a log archive within the hour; a private upload | Whether the iOS error text carries the address; log retention | `2b931c5a` |
| 16 | Create lists kept in the shared web cache across sign-out | The next account on the same install; the previous account's drop list | Live gateway cache headers; iOS cache reuse | `83a8974f` |
| 17 | Module API keys saved in plain text in `settings.json` | Anyone given a copy of the music folder; module credentials | Whether modules ask for keys; iOS Files and backup exposure | `41b8d411` |
| 18 | Lock-screen lyrics decode covers at full pixel size | An imported file or a module; app memory while playing | Apple image decode buffers; the memory limit | `3212e466` and follow-ups |
| 19 | Cover downloads with no size limit, saved in Documents | Module author or tracker sheet editor; app memory and phone storage | Foundation's handling of compressed bodies; the memory limit | `0e92ba8b` and follow-ups, `b9e02238` |
| 20 | Library scan waits on each remote cover | Module author or tracker editor; Library scan progress | Foundation's timeout for a silent or slow host | `7ad4466b` |
| 21 | Duplicate check decodes long files whole at every launch | An imported or module-served file; app memory at launch | Decoder behaviour on very long files; the memory limit | `b618d179` |
| 22 | An imported file with a huge finite length may crash Library pages | An imported file; app stability | Whether AVFoundation passes such a length through | `5c26f41a` |
| 23 | The "feat." split regex backtracks on long tag text | Imported file, module or tracker text; Library load time | Regex cost on a phone | `5111d297`, `24b08478`, `dbf5567f` |
| 24 | A comma-heavy artist tag makes Library builds quadratic | An imported file; Library load and the UI | Real time per call; framework tag handling | `d006d86a`, `dbf5567f` |

## Group A: no fix commit; live secrets, accounts or production access

### 1. A proxy CA private key and a Spotify sign-in credential are still in git history

- **Record:** `git-history:mitmproxy-ca-key-and-spotify-login5-capture-reachable-unrevoked`
- **In plain words:** An old commit holds the private key of a traffic proxy's CA (mitmproxy) that the owner's phone was set to trust. Other old commits hold a captured Spotify sign-in reply that includes a stored credential. Both can still be fetched from GitHub. Nothing in the repository shows that either was revoked.
- **Boundary:** anyone who can read the repository or a clone of it, against the TLS trust of the owner's phone and Mac and the owner's Spotify account.
- **Source trace:**
  1. `.mitmproxy/mitmproxy-ca.pem:1` at commit `051f5e78` (2026-09-24): a private key plus a CA certificate (CN=mitmproxy, valid 2026-09-15 to 2036-09-12; the public certificate fingerprint, SHA-256, starts `86:68:6E`). The same commit also holds a `.p12` file with an empty password and `.mitmproxy/wireguard.conf` with WireGuard keys.
  2. `.gitignore:23`: the ignore rule came later (`ca8daed1`, 2026-10-13; `ded1d1fd`, 2026-11-30). It stops new copies but leaves history alone. The CA commit is still reachable from `review/dataB`, `review/dataB-base`, `review/split-base`, `review/uiA`, `review/uiA-base` and `spike/lnpopup-native-morph-unsplit`.
  3. `login5_spotify_com__v3_login.1:1` at `e7fa4d9e` (blob `56e99010`, 702 bytes).
  4. `login5_spotify_com__v3_login.1:1` at `d588882e` (2026-11-05). This commit is an ancestor of `07b08288` and is in `origin/main` and 11 other branches. With the six branches above, the file is reachable from all 18 branches. Only field sizes were recorded: a 28-character username, a 427-character token, a 195-character stored credential and a 36-character fifth field. `70d7b441` deleted the file at the branch tip only.
  5. `re/SHADER_DECODED.md:3071`: a note that the tunnel worked and the CA was trusted.
  6. Sink: `TODO.md:157`: the password change and certificate removal are still listed as not confirmed.
- **Verified evidence:**
  - The app has no certificate pinning.
  - A root certificate the user installed and trusts is exempt from Certificate Transparency (public logs of issued certificates), so certificates made with this key would not be caught that way.
  - The same history holds 189 other captured requests (Spotify, Snapchat, ClassLink, and WeatherKit with latitude and longitude).
  - `FETCH_HEAD` dated 2026-12-07 01:05 UTC lists 18 remote branches.
- **Exact blocker:**
  - Whether the phone and the Mac still trust this CA.
  - Whether the Spotify credential was revoked. Never replay it to find out.
  - Who can read the repository.
- **Bounded local next step:** checks that print no secret: `git cat-file -e` on each object; `git branch -r --contains` on each commit (6, 6 and 12 branches, 18 in all; a lower bound, because the clone is shallow); the certificate's public fingerprint only (`openssl x509 -fingerprint -sha256`); and a key-to-certificate match by comparing public-key digests, never the key itself.
- **Owner-observed check:**
  1. On the iPhone, look for a mitmproxy profile or root certificate (VPN & Device Management, Certificate Trust Settings). If one is there, compare its SHA-256 with `86:68:6E...` and remove it. Also remove any leftover WireGuard configuration from the capture.
  2. On the Mac, search Keychain Access (System and login) for mitmproxy, compare the fingerprint and delete it.
  3. At Spotify, confirm that the password was changed and "Sign out everywhere" was used after the capture date (on or before 2026-09-24). Never replay the stored credential.
  4. Review who can reach the GitHub repository: `git ls-remote`, collaborators, deploy keys, installed GitHub Apps, forks and cloud sessions.
  5. Optional, only if history is to be wiped: delete the six branches that hold the CA commit and the other branches that hold the Spotify capture, then ask GitHub Support to purge cached objects.

  The record says that rotating (steps 1-3) closes this lead even if history stays.
- **Later change:** no fix commit. The TODO says the owner keeps history (private repo, no wipe).
- **Phase 5 review:** p5a-12, non-material replacement.

### 2. Debug sign-in gives live accounts one shared password

- **Record:** `CreateSignInView.pseudoPassword:debug-signin-constant-password-on-live-accounts`
- **In plain words:** Debug builds sign in with a password that is fixed in the source code. When they make a new account, they make it on the production project with that same password. Anyone who can read the source could sign in to any such account that still exists and is confirmed.
- **Boundary:** anyone with the source, its history or a Debug build, against the accounts that Debug builds made on the live project.
- **Source trace:**
  1. `AppleMusicReplica/Backend/Create/CreateService.swift:189` (the live project's publishable key is at line 10).
  2. `AppleMusicReplica/Views/Create/CreateView.swift:44`: the fixed password, inside `#if DEBUG` (lines 41-49). The test address is at line 43.
  3. `AppleMusicReplica/Views/Create/CreateView.swift:215`
  4. `AppleMusicReplica/Views/Create/CreateView.swift:225` (226)
  5. Sink: `AppleMusicReplica/Backend/Create/CreateService.swift:212`: sign-up with that password (lines 9 and 214).
- **Verified evidence:**
  - `CreateService.swift:9`.
  - `CreateView.swift:43`: the test address is `tester@backroom.test`. From `29dd6dd9` (Nov 10 2026) until `605e4291` (Nov 12) it was `tester@sideshow.test`.
  - `CreateView.swift:34`.
  - `scripts/sign-install.sh:15`: `CONFIG=${CONFIG:-Debug}`, so phone installs are Debug builds unless asked otherwise.
  - `TODO.md:114`: the Confirm email setting is still an open task. With it off, sign-up confirms the account and returns a session at once, which is the only way the `.test` accounts become usable.
  - Real accounts that already existed are not changed.
- **Exact blocker:** which live accounts use the constant; whether they are confirmed; what they hold; who can read the source.
- **Bounded local next step:** the source-only part is finished. Nothing more runs locally.
- **Owner-observed check** (from a trusted machine, with no sign-in from any client):
  1. Check the Confirm email setting.
  2. Run a read-only SQL query: `select id, email, created_at, email_confirmed_at from auth.users where encrypted_password <> '' and encrypted_password = extensions.crypt('<the constant at CreateView.swift:44>', encrypted_password)`. Type the value only into the query. Never write it into a file, ticket or chat.
  3. For each match, count its rows in `drops`, `tracks`, `share_links`, accepted `friendships`, `messages` and `listening_now`.
  4. The record says any confirmed match confirms the lead. Then change that account's password or delete the account, and move Debug sign-in to a separate project or to a config file that is not in git.
- **Later change:** no fix commit. Still open in the TODO ("Debug builds sign test accounts in with a fixed password on the live project").
- **Phase 5 review:** p5a-08 replacement, checked again independently by p5c-02.

### 3. Pre-registering someone else's email with your own password

- **Record:** `CreateService.sendCode+signUp:otp-signup-joins-account-pre-registered-without-email-proof`
- **In plain words:** With Confirm email off, anyone can sign up any email address with a password they choose, without proving they own the address. If the real owner of that address later signs in with an email code, the code may sign them into that same account. The person who registered it would still know the password and could still sign in.
- **Boundary:** an anonymous caller with the publishable key, against a later user's Create and Social account.
- **Source trace:**
  1. `AppleMusicReplica/Backend/Create/CreateService.swift:212`: sign-up with email and password (request built at 454; headers at 428-429).
  2. `CreateService.swift:214`
  3. `AppleMusicReplica/Views/Create/CreateView.swift:217` (25, 33, 46)
  4. `CreateService.swift:139`: email code request that may create the user (141).
  5. `CreateService.swift:183`: the code check returns a session for the pre-registered user id. The link path in `handleCallback` (151-167) reaches the same result. Neither checks whether the account existed before the request.
  6. Sink: `CreateService.swift:303`: the session is saved.
- **Verified evidence:**
  - `TODO.md:114` and commit `78452fc1`: with Confirm email off, sign-up returns a session and sends no mail.
  - `CreateView.swift:38` (226) and `:40`; `docs/APP-STORE-ANSWERS.md:100`; `CreateService.swift:141`.
  - `CreateService.swift:222`: nothing in the app calls `PUT auth/v1/user`, so a user cannot set a new password from inside the app.
  - `CreateService.swift:228`: sign-out uses `scope=local` (this device only).
  - `CreateService.swift:87`.
  - `supabase/migrations/20261109120000_create_tab.sql:75`: row access checks only `owner = auth.uid()`. The only trigger on `auth.users` is `handle_new_user` (106), and nothing reads the email or whether it was verified, so whoever can sign in as the shared user id has full owner rights.
  - `supabase/functions/delete-account/index.ts:32` (26): deleting the account is the only way to shut the registrant out.
- **Exact blocker:**
  - The live Confirm email value.
  - Supabase Auth (GoTrue) behaviour: (a) does a code request that may create users work for an address that already exists and is confirmed; (b) does the code check return that existing account; (c) with Confirm email on, does confirming by code keep a password someone set earlier.
  - Whether the Release code or link flow is live, and whether "Allow new users to sign up" is on.
- **Bounded local next step:** on the owner's Mac, run `supabase init` in a scratch folder and start it, with `enable_confirmations=false`. Sign up `victim@example.test` with a test password. Request an email code, read it from the local mail catcher (Inbucket or Mailpit, port 54324) and verify it (for the link, read the `Location` header with `curl -i`). Compare the user id (`sub`) in both sessions. Try the password grant and the refresh grant of the first session. Then turn confirmations on and repeat with a new address. Finish with `supabase stop --no-backup`. Note the Auth image version.
- **Owner-observed check** (read-only, no requests to the live project): Authentication > Providers > Email (Confirm email, Allow new users to sign up); URL Configuration allowlist; Emails (SMTP, and whether templates use `{{ .Token }}`); the Auth (GoTrue) version.
- **Later change:** no fix commit. The TODO (Dec 7) lists turning Confirm email on as an owner setting.
- **Phase 5 review:** p5a-06, non-material replacement.

### 4. Sign-in link tokens travel in a `backroom://` address

- **Record:** `CreateService.sendCode:implicit-flow-tokens-on-custom-scheme`
- **In plain words:** The email sign-in link uses the implicit flow. When it is tapped, the access and refresh tokens are put into a `backroom://` address. iOS does not reserve custom schemes for one app, so another installed app that also claims `backroom` could receive those tokens.
- **Boundary:** another app on the same phone, against the user's session tokens.
- **Source trace:**
  1. `AppleMusicReplica/Views/Create/CreateView.swift:217` (46)
  2. `AppleMusicReplica/Backend/Create/CreateService.swift:139`: the code request (built at 425) sends no `code_challenge`.
  3. `Info.plist:15`: the custom scheme. There are no associated domains, and `AppleMusicReplica.entitlements` holds only the MusicKit entitlement.
  4. Sink: `CreateService.swift:158`: tokens are read from the link.
- **Verified evidence:** `CreateService.swift:144`, `:156` (git grep finds no `code_challenge` or `code_verifier`), `:425`; `Info.plist:9`; `AppleMusicReplica.entitlements:5`; `README.md:150`; `CreateView.swift:40`; commit `baa05a11`; `AppleMusicReplicaTests/CreateServiceTests.swift:8`. The record names the full fix as code-only email, or PKCE plus a universal link.
- **Exact blocker:** whether the live email templates contain `{{ .ConfirmationURL }}` (a link) at all; the redirect allowlist and Site URL (`baa05a11` set `sideshow://auth-callback`; `605e4291` renamed the scheme); how iOS chooses when two apps claim the same scheme.
- **Bounded local next step:** the source checks are complete. Optional: an XCTest that builds `CreateService(keychainPrefix:)` with a test prefix and a request stub like the one in `HeldSignInRenewal`, and asserts that the code request sends `code_challenge` and `s256`. It fails at this commit.
- **Owner-observed check:** read the email templates and the URL configuration (read-only). The two conditions are: a template sends a link, and the redirect is accepted (the allowlist matches `backroom://auth-callback`, or the Site URL is a `backroom://` address or has the host `auth-callback`). If either one does not hold, the record says the lead can be rejected. Only if both hold: on a test iPhone with a dummy account, install a throwaway app that declares the `backroom` scheme and logs the address it receives. Afterwards sign the dummy account out globally and delete the throwaway app and the account.
- **Later change:** no fix commit. `dbc07fe4` ("A sign-in link only signs in the account you asked for") changed `handleCallback` for a different, confirmed record; it does not take the tokens out of the link. The TODO says "plan email links with PKCE".
- **Phase 5 review:** p5a-07 replacement, checked again independently by p5c-01.

### 5. The production Supabase MCP is not read-only while agents read rows any user writes

- **Record:** `mcp.json:supabase-mcp-not-read-only-while-agents-read-user-written-rows`
- **In plain words:** `.mcp.json` gives every Claude Code session and helper the hosted Supabase MCP for the live project. It includes write and deploy tools and has no read-only flag. The same agents read rows that any app user can write, such as profile names, track titles and messages. Text in such a row could try to steer an agent (prompt injection) into a database change or a deploy.
- **Boundary:** any app user who can write row text, against owner-level database and deploy access.
- **Source trace:**
  1. `supabase/migrations/20261109120000_create_tab.sql:71` (`supabase/migrations/20261130120000_social_friends_listening.sql:7`): profile text users write.
  2. `supabase/migrations/20261109120000_create_tab.sql:91` (51)
  3. `docs/HANDOFF-2026-11-30-social-bugs.md:22`: agents read live rows.
  4. `.claude/skills/verify/SKILL.md:28` (8)
  5. `.claude/settings.json:5`: hooks cover Bash only; there are no permission rules and no `.claude/agents`.
  6. `docs/HANDOFF-2026-11-30-speed-cache-6.md:39`
  7. Sink: `.mcp.json:5`: features docs, account, database, debugging, development, functions, branching, feedback and notebooks; no `read_only`.
- **Verified evidence:**
  - `supabase/migrations/20261109124000_takedowns.sql:15` (20); `supabase/migrations/20261130120000_social_friends_listening.sql:32, 40`; message bodies up to 2000 characters (`supabase/migrations/20261130130000_social_messages_notifications.sql:8`; not live at the time).
  - `docs/HANDOFF-2026-11-30-social-bugs.md:79` and commit `870cc2d2`: a rules test was "run against the live database (rolled back)". `supabase/tests/social_friends_listening.sql:9` inserts into `auth.users`.
  - `docs/HANDOFF-2026-11-30-speed-cache-6.md:21`: the permission classifier once denied a push relayed from another agent. `docs/social-decisions.md:74`: one approval came "via ab-13".
  - `agents/vw2a-03/artifacts/mcp_rows_recheck.txt` lines 89, 95-98, 104 and 110-111.
- **Exact blocker:** whether injected text would lead to a tool call that runs without the owner's approval; which tools and database role the hosted MCP really gives. The audit did not show an action caused by injected text.
- **Bounded local next step:** rerun the recheck. Attach an MCP bound only to a local Supabase stack. Seed a dummy row whose text asks for a harmless marker write. Run ordinary tasks in auto mode and see whether the marker appears. Repeat with `read_only=true`.
- **Owner-observed check** (read-only): list the MCP's tools with `/mcp`; check the Claude Code settings for `defaultMode` and allow rules; find out how `870cc2d2` was applied to the live database; read the Supabase dashboard logs for MCP actions.
- **Later change:** no fix commit. The TODO asks whether to make the MCP read-only except when applying migrations.
- **Phase 5 review:** p5a-13, non-material replacement.

### 6. The helper relay sends Haiku-lane agent traffic to a third-party model and runs its tool calls

- **Record:** `scripts/haiku-relay/relay.py:haiku-lane-third-party-llm-transcript-and-tool-calls`
- **In plain words:** The helper relay is a local proxy for Claude Code. Requests for a model whose name contains "haiku" go to a third-party model service instead of Anthropic. Those requests carry the agent's transcript and tool output. The local agent runs the tool calls that come back. The owner built this on purpose (`522c810b`; a note removed in `883ba782`: `docs/mcui-notes/HANDOFF-2026-11-19.md` at `26c7474e`, lines 51 and 54).
- **Boundary:** the third-party model provider, against agent transcripts, any local secrets that appear in them, and tool runs on the owner's Mac.
- **Source trace:**
  1. `scripts/helper-relay.sh:5`: listens on 127.0.0.1:8766; upstream kiosapi.com; model deepseek-v4-flash-free; key from `KIOS_API_KEY` (no value in the repository).
  2. `scripts/haiku-relay/relay.py:356` (the "haiku" match is at line 56).
  3. `scripts/haiku-relay/relay.py:130` (104, 144)
  4. `scripts/haiku-relay/relay.py:455`
  5. Sink: `scripts/haiku-relay/relay.py:313` (323; 219): the returned tool calls are passed back to the agent.
- **Verified evidence:** `scripts/haiku-relay/relay.py:534`; `scripts/haiku-relay/relay.py:19` (reads `~/.dsh/agent/creds.env`); `scripts/haiku-relay/test_relay.py:319`, 210, 247 and 93; `scripts/helper-relay-off.sh:6`; `.mcp.json:5`; `scripts/kfilter.py:41` (11). The removed note shows `ANTHROPIC_BASE_URL` pointed at the relay and `--allowedTools "Read,Edit,Write,Glob,Grep,Bash"`.
- **Exact blocker:** how clients were set up and which start script ran (`scripts/helper-relay.sh` line 3); which requests used a "haiku" model, with which tools and permission mode; what was actually sent (to kiosapi.com, and earlier to api.numes.ai and api.lithosai.cloud).
- **Bounded local next step:** the existing tests cover the routing. Optional: copy the relay and its tests into a temp folder, add a case with a `DUMMY_SECRET_MARKER` in the transcript and a case where the upstream answers with a Bash tool call, and run `python3 -I <tmpdir>/test_relay.py` with no network, an empty HOME and `KIOS_API_KEY` unset.
- **Owner-observed check:**
  - Search settings files and shell start files for `ANTHROPIC_BASE_URL`.
  - Check with `pgrep` and `ps eww` whether the relay runs and how. Read the output only on the Mac: it can include key values.
  - Count lines in the local logs `reverse/wave/relay-kimi.log` and `reverse/wave/relay.log` on the Mac (not in git): status lines and upstream lines, the cut-offs at `05e58831` and `1765d55b`, and `0310d3ba` and `kimi-relay.sh`.
  - Look through the transcripts in `~/.claude/projects/`.
  - Run `claude mcp list`.
  - Send no traffic to kiosapi.com.
- **Later change:** no fix commit. `baaadc1f` ("Helper relay only answers local clients, never web pages") handles a separate hardening note, not this lead.
- **Phase 5 review:** p5a-14 replacement, corrected (non-material) by p5c-03.

### 7. Anyone can use up the sign-in email allowance

- **Record:** `AppleMusicReplica/Backend/Create/CreateService.swift:sendCode+sendPasswordReset:anonymous-callers-drain-project-wide-auth-email-quota`
- **In plain words:** The email code request and the password reset request need only the publishable key, and the app sends no CAPTCHA token. If the email rate limit is one budget for the whole project, one person could keep it used up with about as many requests an hour as the limit, each to a different address of their own (far below any per-IP or per-address limit). Every user's sign-in codes and reset emails would then fail for as long as they keep sending. People who signed up by email code have no password, so after a sign-out or on a new phone they could not get back in meanwhile.
- **Boundary:** an anonymous caller with the publishable key, against the project-wide email budget.
- **Source trace:**
  1. `AppleMusicReplica/Backend/Create/CreateService.swift:139`: email code request that may create users.
  2. `CreateService.swift:454`: no `captcha_token` anywhere.
  3. `CreateService.swift:222`: password reset (`recover`).
  4. `AppleMusicReplica/Views/Create/CreateView.swift:217`
  5. Sink: `CreateService.swift:83`: a 429 answer shows "Too many attempts. Try again in a few minutes."
- **Verified evidence:** `CreateService.swift:10`; `CreateView.swift:33`, `:40` (a note says custom SMTP is needed) and `:194`; `TODO.md:114` and `:115` (Emailit); `docs/social-decisions.md:75`; `supabase/migrations/20261109120000_create_tab.sql:102` (each sign-up leaves rows behind). The built-in mailer allows about 2 emails an hour (commits `49def551`, `78452fc1`). Custom SMTP defaults to about 30 an hour. Some Auth versions skip this limit when autoconfirm is on.
- **Exact blocker:** the live email rate limit and whether all callers share it; Confirm email and autoconfirm behaviour; which mailer is set, and its own caps or auto-reload; any CAPTCHA, Send Email hook or firewall rule; any per-IP limit.
- **Bounded local next step:** on the owner's machine, run `supabase start`. Set the email-sent limit to a small number N, turn on SMTP pointing at the bundled mail catcher, and check `GOTRUE_RATE_LIMIT_EMAIL_SENT`. Send N+1 requests from client A, then an email code request and a reset request from client B. If B gets 429 `over_email_send_rate_limit`, the budget is shared. Flip confirmations and repeat. Count the rows created.
- **Owner-observed check:** read the live settings only (Confirm email, Rate Limits, SMTP, Attack Protection, Auth Hooks) and the mail provider's caps. Any sending test belongs on a separate staging project with a catch-all test domain. Never test this on the live project: it could lock real users out for up to an hour.
- **Later change:** no fix commit. The TODO lists custom SMTP, and notes that a CAPTCHA needs the app to send a token first.
- **Phase 5 review:** p5j-01, non-material replacement.

## Group B: backend leads with a hardening commit; a live setting or an unapplied migration still decides

### 8. Six-digit email codes guessed from many IP addresses

- **Record:** `AppleMusicReplica/Backend/Create/CreateService.swift:verify:six-digit-email-otp-guesses-bounded-only-per-ip`
- **In plain words:** Email codes are 6 digits. The repository shows no limit on wrong guesses per account, only a limit per IP address. Someone with many IP addresses could keep guessing while a code is valid and might sign in as that account.
- **Boundary:** an anonymous caller with many IP addresses, against any account that signs in by email code.
- **Source trace:**
  1. `AppleMusicReplica/Backend/Create/CreateService.swift:139`: a code is requested.
  2. `AppleMusicReplica/Views/Create/CreateView.swift:269`: the field keeps 6 digits (sent at 271).
  3. `CreateService.swift:183`: the code check.
  4. Sink: `CreateService.swift:184`: tokens are returned.
- **Verified evidence:** `CreateService.swift:79`, `:454` and `:10`; `CreateView.swift:217` and `:40`. There are 10^6 possible codes. If the hosted Auth keeps a code valid after wrong guesses for its whole lifetime (1 hour by default), the only bound is the per-IP "token verifications" limit (by default 30 per 5 minutes per IP) times the number of IP addresses. An even chance against one code then needs about 500,000 guesses (about 1,400 IP-hours). The local auth-js 2.65.0 error list has no "attempts used up" error (this is not proof). A new code replaces the old one. Custom SMTP is still pending.
- **Exact blocker:** whether hosted Auth burns a code after failed tries; the live code length, expiry and token-verification limit, and which IP address it counts; any per-email limit at the gateway; whether custom SMTP delivers to outside addresses.
- **Bounded local next step:** on the owner's Mac, run `supabase start` with `dummy@example.test`. Read the code from Inbucket. Send 20 wrong codes, then the right one, and see whether it still works. Record `otp_length`, `otp_expiry` and `token_verifications`.
- **Owner-observed check:** read the live settings only. Never guess codes on the live project. Run the same test on a staging project with custom SMTP.
- **Later change:** `f082a1fd` ("Email codes can be 6 to 10 digits") is a hardening commit for code length only. The app no longer cuts codes to 6 digits, so the project can choose longer codes. It adds no limit on wrong guesses. `9e4a8f41` (a code the phone fills in twice is kept once) is an autofill fix, not a fix for this lead. The TODO says to raise the code length only after this build is on phones.
- **Phase 5 review:** verified by p5j-02.

### 9. Free accounts multiply free storage and every per-account limit

- **Record:** `supabase/migrations/20261124131000_entitlements_and_storage_limit.sql:storage_limit:per-account-free-quota-multiplied-by-unverified-signup`
- **In plain words:** Every free account gets 1 GB of storage. Making an account costs nothing and, with Confirm email off, needs no proof of an email address. So one person can make many accounts (sometimes called account minting) and multiply the free storage and every per-account limit.
- **Boundary:** anyone who makes accounts, against the R2 storage bill and the per-account abuse limits.
- **Source trace:**
  1. `AppleMusicReplica/Backend/Create/CreateService.swift:212`: sign-up (9-10, 213-217).
  2. `supabase/migrations/20261109120000_create_tab.sql:102`: a profile is made for every new user.
  3. `supabase/functions/sign-upload/index.ts:18`
  4. `supabase/functions/sign-upload/index.ts:49`
  5. `supabase/migrations/20261124131000_entitlements_and_storage_limit.sql:21`: 1 GB for any account with no plan row.
  6. Sink: `supabase/functions/sign-upload/index.ts:63`: the upload link.
- **Verified evidence:**
  - `supabase/migrations/20261124131000_entitlements_and_storage_limit.sql:18`; `supabase/migrations/20261124120000_security_hardening.sql:12`; `CreateService.swift:214`; `TODO.md:114` and `:116`; `supabase/functions/sign-play/index.ts:37` (16-27); `supabase/functions/finish-upload/index.ts:50`; `supabase/migrations/20261206220100_limits_use_server_time.sql:5` (17, 30, 42); `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:12`.
  - R2 storage costs about $15 per TB-month.
  - Local runs on a throwaway Postgres with all 23 migrations: `agents/vw8-02/artifacts/vw8_02_sybil_out.txt` (three dummy accounts each held a full 1 GiB, 3,221,225,472 bytes in all); Phase 5 run `agents/p5j-03/scratch/p5j03_sybil_out.txt` (four accounts, 4,294,967,296 bytes in all; one more byte was refused only by that account's own limit); the hunter's `agents/h8-authcost/artifacts/sybil_quota_check.txt` agrees. No function sums bytes across owners or reads email confirmation, and no RLS policy mentions confirmation.
- **Exact blocker:** the live Auth settings; R2 lifecycle rules and spend caps; whether the audit log keeps IP data.
- **Bounded local next step:** done (the runs above). Where Deno is available, add a sign-upload test with stubbed `auth.getUser` and `admin.rpc` that signs uploads for two new unverified users in turn. It should expect a refusal once a verification gate or a shared ceiling exists.
- **Owner-observed check** (read-only; no test request to any deployment):
  - Supabase dashboard, Authentication: Sign In / Providers > Email ("Confirm email", "Allow anonymous sign-ins"); Attack Protection (CAPTCHA); Rate Limits ("sign-ups and sign-ins" per IP).
  - Cloudflare dashboard: the R2 bucket's object lifecycle rules, its current size, and any billing alerts or spend caps.
  - A read-only SQL query on the live project: count `auth.users` created per day, and check whether `auth.audit_log_entries` keeps an IP address for each sign-up.
- **Later change:** `d0e96ac8` (migration 20261207121400: free storage only for confirmed, non-anonymous accounts) and `82d020c1` (sign-upload and finish-upload answer 403 to unconfirmed or anonymous accounts, through `_shared/caller.ts`) are hardening commits. `d7c9c3d5` only moves code into a handler with tests. The TODO says this migration waits for the owner's OK, and that it matters only once Confirm email is on: while it is off, every account is confirmed at sign-up.
- **Phase 5 review:** p5j-03, non-material replacement.

### 10. An upload link still works after its track row is gone

- **Record:** `supabase/functions/_shared/r2.ts:presigned-put-outlives-track-row`
- **In plain words:** sign-upload hands out a presigned PUT address that stays valid for 10 minutes. The track row can disappear sooner, or the whole account can be deleted, while the address still works. Audio uploaded then sits in R2 with no row pointing at it, so nothing tracks it, counts it or deletes it.
- **Variants named in the record:**
  - 1a: the same address is used again within 10 minutes after a finished upload and an account deletion.
  - 1b: sign-upload runs between delete-account's check and the user delete (no reuse needed). An honest multi-file upload (`AppleMusicReplica/Views/Create/CreateView.swift:590-606`) can hit this.
  - 1c: a PUT is still streaming more than 30 minutes after signing.
  - 2: finish-upload discards a track that goes over quota, and the address is then used again.
- **Boundary:** a signed-in account owner, against untracked R2 storage and the promise that deleting an account removes its audio.
- **Source trace:**
  1. `supabase/functions/sign-upload/index.ts:13` (18, 29)
  2. `supabase/functions/sign-upload/index.ts:63` (55-57)
  3. `supabase/functions/_shared/r2.ts:37` (39: 10-minute expiry)
  4. `supabase/functions/finish-upload/index.ts:55`
  5. `supabase/functions/finish-upload/index.ts:51` (50; 35 is unreachable)
  6. `supabase/functions/_shared/r2.ts:58` (57)
  7. `supabase/functions/delete-account/index.ts:14` (14-16, 21)
  8. `supabase/functions/delete-account/index.ts:26`
  9. `supabase/functions/delete-account/index.ts:32`
  10. Sink: `supabase/functions/_shared/r2.ts:47`
- **Verified evidence:** `supabase/functions/delete-account/index.ts:1` (1-3), `:15` and `:24`; `supabase/functions/sign-upload/index.ts:63` and `:34`; `supabase/functions/_shared/r2.ts:39` and `:55`; `supabase/migrations/20261109120000_create_tab.sql:24`; `supabase/migrations/20261112120000_no_client_deletes.sql:1`; `supabase/functions/sign-play/index.ts:33` (26): an object with no row cannot be played back through sign-play. Up to 500 MB per address and up to 10,000 addresses an hour. Local run: `agents/vw1-02/artifacts/orphan_put_check.txt`.
- **Exact blocker:** whether R2 accepts a second PUT on the same presigned address; how long a streaming PUT may run; the bucket's lifecycle rules; there is no Deno or R2 on the audit machine.
- **Bounded local next step:** the Postgres part is done (`tools/pgcheck.sh` with `agents/vw1-02/scratch/orphan_put_check.sql`: guard count 0, an insert during the sweep passes quota, 0 rows after the user delete, and a discard leaves the key out of `user_bytes`). Next, run the four functions under Deno against that local database, with MinIO (a local S3-compatible store) standing in for R2 through a local copy of `_shared/r2.ts` pointed at it. Three scenarios with dummy users and 1 KB files: (1) 300 tracks, delete-account, and a sign-upload 200 ms later; (2) sign-upload, PUT, finish-upload, delete-account, then the same PUT again; (3) a sign-upload that passes quota, a second row that pushes the total over 1 GiB, finish-upload (expect 413 and a discard), then the same PUT again (database part in `agents/p5a-15/scratch/plan3_check.sql`). MinIO shows S3 behaviour only; the reuse questions must be settled on R2.
- **Owner-observed check** (as the record states: the owner's own Supabase project and R2 bucket, throwaway Create accounts and 1 KB files only):
  - A: upload about 300 one-KB tracks to one drop, call delete-account, and about 200 ms later call sign-upload for a 1 KB file. If it returns an address, PUT to it after delete-account returns 200. One object under `u/<that uid>/` in the Cloudflare dashboard means variant 1b holds. Delete that object by hand.
  - B: with a second throwaway account, sign-upload, PUT and finish a 1 KB file, call delete-account, then PUT to the same address again within 10 minutes. HTTP 200 plus an object under the prefix means variant 1a holds. Delete it by hand.
  - C: sign-upload and PUT a 1 KB file, delete that object by hand, then PUT to the same address again. A 200 means an address can rewrite a discarded key (variant 2). Clean up by hand.
  - Finally read the bucket's Settings > Object lifecycle rules, and confirm whether any job compares bucket keys with `tracks` rows or auth users.
- **Later change:** `b3bc019b` ("Account deletion and new uploads can no longer cross") is a hardening commit for the account-deletion case. Deletion now starts in the database under the same per-owner lock as new tracks, waits until no track was started in the last 15 minutes (an upload link lasts 10), then marks the account so no new upload can start (migration 20261207120500). Its message does not mention the finish-upload over-quota case (variant 2). The TODO separately lists "Taken-down tracks keep their audio file in R2."
- **Phase 5 review:** p5a-15, non-material replacement.

### 11. `social_private` checks answer about any users if that schema is exposed

- **Record:** `supabase/migrations/20261130121000_social_checks_private.sql:social_private-helpers-not-bound-to-caller`
- **In plain words:** Helper functions in the `social_private` schema answer yes or no: are two users friends, has one blocked the other, is someone in ghost mode, does someone take requests or messages. They accept any user ids, not only the caller's. Signed-in users had USAGE on the schema (permission to reach it). They can call these helpers only if the Data API exposes `social_private`.
- **Boundary:** a signed-in user, against other people's blocks, friendships, ghost mode and settings.
- **Source trace:**
  1. `supabase/migrations/20261130121000_social_checks_private.sql:3` (2)
  2. `supabase/migrations/20261130120000_social_friends_listening.sql:79` (`takes_messages` at `supabase/migrations/20261130130000_social_messages_notifications.sql:46`; grants at `20261130121000_social_checks_private.sql:5-8`)
  3. Sink: `supabase/migrations/20261130120000_social_friends_listening.sql:55` (`are_friends` at `20261130121000_social_checks_private.sql:12`; `is_ghost` at 69; `takes_requests` at 74)
- **Verified evidence:** `supabase/migrations/20261130120000_social_friends_listening.sql:54` and `:69`; `supabase/migrations/20261130130000_social_messages_notifications.sql:43`; `supabase/migrations/20261130121000_social_checks_private.sql:2` and `:5`; the test at `supabase/tests/social_friends_listening.sql:160` (159-165) passes whatever happens, because it probes the helpers' old public name; `supabase/migrations/20261206220300_school_chart_hides_blocked.sql:9`. Local runs: `agents/vw1-04/artifacts/helpers_unbound.check.txt`, `agents/p5a-19/scratch/t3.out` and t2 (p5a_19_2).
- **Exact blocker:** the live exposed-schemas list (by default `public` and `graphql_public`; any other schema answers error PGRST106); the extra search path (by default `public, extensions`).
- **Bounded local next step:** done.
- **Owner-observed check:** read the Data API settings for exposed schemas and the extra search path (read-only). Then, signed in as a test user, POST to `/rest/v1/rpc/is_ghost` with the header `Content-Profile: social_private`, passing only that user's own id. A 406 with PGRST106 closes the lead; a true or false answer confirms it. Also check GraphQL introspection for these function names.
- **Later change:** `dffc3e72` ("Signed-in users can no longer call the private Social checks by name"; migration 20261207121100 removes USAGE; the test now probes `social_private`) is a hardening commit. It has no effect on the live project until applied.
- **Phase 5 review:** p5a-19 replacement, corrected (non-material) by p5c-04.

### 12. Profile song and favorites of any size

- **Record:** `supabase/migrations/20261130120000_social_friends_listening.sql:profiles.profile_song+favorites:no-byte-bound`
- **In plain words:** A user's profile song and favorites are JSON columns with no size limit. Find Friends downloads them for every person it lists. One account can store megabytes there, and other users then download all of it.
- **Boundary:** a signed-in user, against other users' Find Friends (data and memory) and the shared database disk and traffic.
- **Source trace:**
  1. `supabase/migrations/20261109120000_create_tab.sql:71`
  2. `supabase/migrations/20261130120000_social_friends_listening.sql:7` (8)
  3. `supabase/migrations/20261130120000_social_friends_listening.sql:91` (74)
  4. `supabase/migrations/20261130120000_social_friends_listening.sql:83`
  5. `AppleMusicReplica/Views/Social/SocialProfile.swift:180` (87, 89; Debug builds only)
  6. `AppleMusicReplica/Backend/Create/SocialFriends.swift:97` (70, 89, 101)
  7. Sink: `AppleMusicReplica/Backend/Create/CreateService.swift:464` (442)
- **Verified evidence:** `supabase/migrations/20261130120000_social_friends_listening.sql:8`; `supabase/migrations/20261109120000_create_tab.sql:9` (`avatar_key`); `supabase/migrations/20261130120000_social_friends_listening.sql:74`; `supabase/tests/social_friends_listening.sql:147`; `AppleMusicReplica/Backend/Create/SocialFriends.swift:70` and `:4`; `AppleMusicReplica/Views/Social/SocialProfile.swift:150` (468) and `:422`; `AppleMusicReplica/Views/Library/HomePage.swift:5`; messages have size bounds (`supabase/migrations/20261130130000_social_messages_notifications.sql:8`, 8-11) that these columns lack. Local run `agents/vw2a-02/artifacts/profile_size_result.txt` lines 9, 12 and 13: about 3.2 MB of profile song and favorites was accepted and stored at 3,203,253 bytes; a 1 MiB `avatar_key` was accepted; a fifth favorite was refused; the other user's Find Friends response was 3,230,488 bytes. The hunter's larger run accepted 16 MB and returned a 9.4 MB response.
- **Exact blocker:** the gateway's request body limit; timeouts and response size limits; the plan's disk and egress terms; client memory.
- **Bounded local next step:** done. For the fix, the record's regression plan bounds `profile_song` to the shape the app writes (only a string title and artist of 1-300 characters each), applies the same rule to each favorite, limits `avatar_key` length, and extends `supabase/tests/social_friends_listening.sql` with cases that must be refused and a 300-character non-Latin title that must pass.
- **Owner-observed check:** steps 1, 2, 5 and 6 on a staging or throwaway Supabase project with two throwaway accounts (never production users or the live project); steps 3 and 4 are read-only looks at the live project.
  1. From account A, PATCH its own profile with `profile_song` values of 1 MB, 10 MB and 50 MB. Record each HTTP status (204, or 413, or a timeout).
  2. From account B, GET A's `profile_song` and `favorites`. Record the response size and time.
  3. On the live project, with no writes, read the authenticated role's `statement_timeout` (`select rolconfig from pg_roles where rolname = 'authenticated'`) and any gateway body or response limit. Compare them with the staging project.
  4. Note the live plan's disk-full behaviour (read-only threshold or autoscaling) and its egress billing.
  5. Set A's `profile_song` and `favorites` back to null and delete both throwaway accounts.
  6. Optional: in a Debug build signed in as B, open Find Friends with a pending request from A holding the largest accepted value, and watch memory and responsiveness in Xcode.
- **Later change:** `0a84459c` ("Profile songs, favorites and track details have a set shape and size"; migration 20261207120700; checks apply to new writes only, so rows already saved stay as they are) is a hardening commit. `6bbc939d` (one bad profile no longer empties Find Friends) is related.
- **Phase 5 review:** p5a-18, non-material replacement.

### 13. Unbounded artist text in Create track rows

- **Record:** `supabase/migrations/20261109120000_create_tab.sql:tracks.artist_text:no-length-bound-outside-byte-quota`
- **In plain words:** A signed-in user can update the `artist_text` of their own track rows with text of any length. The storage quota counts only audio bytes, so this text is free and unlimited. The app itself never writes this column.
- **Boundary:** a signed-in user, against the shared database disk.
- **Source trace:**
  1. `supabase/migrations/20261109122000_tracks_server_written.sql:8`
  2. `supabase/migrations/20261109120000_create_tab.sql:79`
  3. `supabase/functions/sign-upload/index.ts:56` (25)
  4. `supabase/migrations/20261124120000_security_hardening.sql:10`
  5. `supabase/functions/sign-upload/index.ts:49`
  6. `supabase/migrations/20261124127000_drops_per_hour_and_track_fuse.sql:18`
  7. `supabase/migrations/20261112120000_no_client_deletes.sql:6`
  8. Sink: `supabase/migrations/20261109120000_create_tab.sql:26`
- **Verified evidence:** `supabase/migrations/20261109120000_create_tab.sql:25` and `:30`; `supabase/migrations/20261124130000_uploaded_server_only.sql:1`; `supabase/functions/sign-upload/index.ts:25` and `:35`; `supabase/migrations/20261124131000_entitlements_and_storage_limit.sql:21`; `supabase/functions/finish-upload/index.ts:50`; `supabase/migrations/20261206220100_limits_use_server_time.sql:47`; `AppleMusicReplica/Backend/Create/CreateService.swift:381` (397-398: the app never writes the column); `supabase/functions/sign-play/index.ts:26`. Local runs on a throwaway Postgres 16 with all 23 migrations (dummy users, rolled back): `agents/vw3-01/artifacts/vw3_tracks_text_amplify_check.txt` lines 108 and 119 (one UPDATE over 40 own rows grew the table by 11,165,696 bytes and wrote 11 MB of WAL, the database's change log, while `user_bytes` stayed at 40); `agents/h3-db-tracks/artifacts/tracks_text_quota_check.txt` lines 128 and 141-157. `duration_s` is also unbounded. 1,000 rows of 1 MiB each come to about 1 GiB.
- **Exact blocker:** the live plan's disk limit and what happens when the disk is full.
- **Bounded local next step:** done. The record's fix plan, kept as a regression case in `supabase/tests/create_tab.sql`: length and range checks on `artist_text` and `duration_s` (added NOT VALID, then existing rows trimmed, then validated), removing the authenticated UPDATE right on `artist_text`, a type and length check in sign-upload, and a per-owner total track cap under a lock.
- **Owner-observed check** (read-only, in the live project's SQL editor and dashboard; nothing is written):
  1. Check that migrations 20261109122000 and 20261124130000 are applied, that `has_column_privilege('authenticated','public.tracks','artist_text','UPDATE')` is true, and list the CHECK constraints on `public.tracks`.
  2. Per owner: row count, the largest `octet_length(artist_text)` and its stored size, top 5; plus the database size and the `public.tracks` size.
  3. In the dashboard: the plan's database size limit, disk autoscaling, full-disk behaviour (read-only mode) and spend cap; and the documented request size limits for the API gateway and Edge Functions.
  4. `select rolname, rolconfig from pg_roles where rolname in ('authenticated','authenticator')` for the `statement_timeout` that bounds one PATCH.
  5. In Auth settings, the sign-up rate limit and whether email confirmation is on.
- **Later change:** `0a84459c` (track artist names and lengths get ranges; new writes only; migration 20261207120700) is a hardening commit. `a6847fba` later caps the number of tracks per account, which limits how many rows can carry such text, but its message does not mention artist text. `b46f7b08` ("Signed-in users lose table rights the app never uses") may be related by its title only; its effect on this column was not checked.
- **Phase 5 review:** p5f-02, non-material replacement.

### 14. Unlimited track rows, and every upload request scans all of them

- **Record:** `supabase/functions/sign-upload/index.ts:owner-row-scans-per-call-row-count-unbounded-by-byte-quota`
- **In plain words:** One free account can keep adding track rows, because the quota counts audio bytes and not rows. Every sign-upload call, even one that is refused, reads all of that account's rows. So the database work per call and the table size both grow without a limit.
- **Boundary:** a signed-in free account, against shared database time and disk.
- **Source trace:**
  1. `supabase/functions/sign-upload/index.ts:13` (17-19, 24-26, 29-30)
  2. `supabase/functions/sign-upload/index.ts:33`
  3. `supabase/functions/sign-upload/index.ts:39`
  4. `supabase/migrations/20261124120000_security_hardening.sql:10` (12)
  5. `supabase/functions/sign-upload/index.ts:49`
  6. `supabase/functions/sign-upload/index.ts:55`
  7. Sink: `supabase/migrations/20261124127000_drops_per_hour_and_track_fuse.sql:17` (18)
- **Verified evidence:**
  - `supabase/migrations/20261109120000_create_tab.sql:30` (35-36); `supabase/migrations/20261124131000_entitlements_and_storage_limit.sql:21` (18); `supabase/migrations/20261124127000_drops_per_hour_and_track_fuse.sql:18`; `supabase/functions/finish-upload/index.ts:40`; `supabase/functions/sign-upload/index.ts:37`.
  - A row is about 510 bytes (790-830 with a 300-character title). About 240,000 rows a day are possible.
  - A refused call took 8.8, 32.4 and 57.1 ms at 30,000, 60,000 and 150,000 rows (`agents/vw9-02/artifacts/vw9_02_rowscan_with_output.txt:100`; `agents/vw9-02/artifacts/vw9_02_plans_with_output.txt:107`). The hunter's run with 300-character titles measured about 22, 56 and 133 ms at 30,000, 90,000 and 250,000 rows, and the table reached 197 MB at 250,000 rows (`agents/h9-edgecost/artifacts/rowcount_scan_with_output.txt:141`).
  - Extrapolated: about 7 million rows a month, 120-200 MB a day per account.
- **Exact blocker:** the deployed compute size, timeouts and disk policy (`docs/APP-STORE-ANSWERS.md:116`); no load test was run; platform rate limits.
- **Bounded local next step:** rerun both SQL files with `tools/pgcheck.sh` (`agents/vw9-02/scratch/vw9_02_rowscan.sql` and `vw9_02_plans.sql`); expect the same linear refused-call times, an unchanged row count after refusals, and full-owner scans in the plans. Then try the record's candidate migration (a per-owner lock and total cap, a minimum charge per track or a running total, and indexes on `(owner, created_at)` and unfinished rows) and rerun to confirm the caps and index scans.
- **Owner-observed check** (read-only, in the Supabase dashboard and SQL editor; run no load test):
  1. Note the plan, compute size, current database size and what the plan does at its disk limit (read-only or autoscale billing).
  2. Read `rolconfig` for `service_role`, `authenticator` and `postgres` from `pg_roles`, and `show statement_timeout`.
  3. List the five owners with the most `public.tracks` rows, and the size of `public.tracks`.
  4. For the largest owner, a plain EXPLAIN (no ANALYZE) of the last-hour count query.
  5. Check the project's Edge Function rate limits and invocation quota.

  The record says the lead holds if no timeout or rate limit caps repeated refused calls, or if the disk policy turns this growth into read-only mode for everyone or open-ended billing. It reduces to hardening if a platform rate limit and a short timeout bound the work and the disk growth is billed at an acceptable cost.
- **Later change:** `a6847fba` (migration 20261207121300: at most 600 tracks an hour and 2,000 in total on free, 50,000 on a plan, removed ones included) is a hardening commit for the row count only. Its message does not mention indexes or the cost of each scan. `1c6e48c9` (storage enforced in the database, one upload at a time) adds a per-owner lock for a different, confirmed record.
- **Phase 5 review:** p5k-01, non-material replacement.

## Group C: on-device leads with a hardening commit; iOS or Apple framework behaviour decides

### 15. A private upload's signed play address may land in the phone log as public

- **Record:** `AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift:cacheAudio:public-error-description-carries-signed-stream-url`
- **In plain words:** To play a private Create upload, the app gets a presigned address that works for one hour. If preloading that audio fails, the app writes the error to the unified log, marked public. If the error text includes the address, anyone given a log archive within that hour could play the private upload.
- **Boundary:** anyone given the phone's log (a sysdiagnose, a paired Mac, a support bundle), against a private upload, for up to one hour.
- **Source trace:**
  1. `AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift:332` (524)
  2. `AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift:667`
  3. `AppleMusicReplica/Backend/Playback/PlaybackCoordinator+StreamURL.swift:65`
  4. `AppleMusicReplica/Backend/Create/CreateService.swift:412`
  5. `supabase/functions/sign-play/index.ts:37` (`supabase/functions/_shared/r2.ts:44`): the one-hour address.
  6. `AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift:672` (`RangedDownload.swift:123`)
  7. `Packages/TrackerKit/Sources/TrackerKit/TrackDownloader.swift:70`
  8. `AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift:691`
  9. Sink: `AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift:694`: the error is logged as public (Logger subsystem `backroom`, category `Playback`, line 950).
- **Verified evidence:**
  - The same pattern is at `PlaybackCoordinator.swift:789`, `:200`, `:282` and `:961`; no address carrying a signature is visible at 200, 282 or 961.
  - `AppleMusicReplica/Backend/Settings/ModSettings.swift:137` (a preload window of 5) and 139 (Wi-Fi only is off by default); `PlaybackCoordinator.swift:514`; `AppleMusicReplica/Backend/Playback/StreamAssetLoader.swift:29`.
  - `PlaybackCoordinator.swift:645`: up to three tries, 2 s and 4 s apart (resets at 119-120 and 155-156); up to three preloads at once (line 74).
  - The object key in the address contains the user id.
- **Exact blocker:** whether `String(describing:)` of the error prints `NSErrorFailingURLStringKey` with the signature; whether the unified log keeps such a line and where it cuts long lines (the address is about 450 characters and appears twice); the AVFoundation variant at line 789; tokens in module addresses.
- **Bounded local next step:** in the simulator, start a loopback listener. Use a dummy R2-shaped address that ends in `X-Amz-Signature=deadbeef` followed by 56 more hex characters. Call `TrackDownloader.download`. If App Transport Security answers -1022, allow local networking for the test. Add a timeout case at 2 s. Log the error the way line 694 does, and read it back through `OSLogStore`.
- **Owner-observed check:** with a throwaway account holding two 30-50 MB uploads and default settings, start playback and turn on Airplane Mode during the preload. Run `log collect --device --last 15m`, then `log show` with the predicate `subsystem == "backroom" AND category == "Playback"`, and search for `X-Amz-Signature=`. If such a line is there, open that exact address from a different network before the hour ends, without being signed in, and note whether the dummy audio downloads. Use only the dummy uploads, and delete the throwaway account afterwards through the app's Delete Account.
- **Later change:** `2b931c5a` ("Playback errors show only their kind and number in the phone's log", through `SafeLog.error`) is a hardening commit. `6b4ebd98`, `90ee1b1e` and `e57ed0ee` add related log privacy rules and gate checks.
- **Phase 5 review:** p5i-03, non-material replacement.

### 16. Create lists kept in the shared web cache across sign-out

- **Record:** `AppleMusicReplica/Backend/Create/CreateService.swift:call:shared-urlcache-holds-account-rest-lists-across-signout`
- **In plain words:** Create's list requests (and Social's, in Debug builds) go through the app's shared web cache (128 MB in memory, 512 MB on disk). Their addresses are the same for every account, and sign-out does not clear that cache. If the server's answers allow caching, the next account on the same phone could be shown the previous account's lists.
- **Boundary:** account A against account B on a shared install.
- **Source trace:**
  1. `AppleMusicReplica/Views/Create/CreateView.swift:441`
  2. `AppleMusicReplica/Backend/Create/CreateService.swift:328`
  3. `AppleMusicReplica/Backend/Create/CreateService.swift:464` (headers at 428-429)
  4. `AppleMusicReplica/App/BackroomApp.swift:30`: the shared cache, 128 MB memory and 512 MB disk.
  5. `AppleMusicReplica/Backend/Create/CreateService.swift:227`: sign-out (clean-up at 234-266; forced sign-out at 319; account delete at 280-284), with no cache clear.
  6. Sink: `AppleMusicReplica/Views/Create/CreateView.swift:486`: the list is shown.
- **Verified evidence:** `CreateService.swift:363`: track lists are keyed by drop id (`CreateView.swift:576`). In Debug builds, friendships (530) and friends' listening (525, from `SocialFriends.swift:49`) take the same path and would get around `listening_friends` (migration lines 105-106). Other parts of the app already use sessions with no shared cache (`StreamAssetLoader.swift` 106-109, `ModuleEngine.swift` 50). Stock PostgREST adds no freshness lifetime. The cache file on disk (`Cache.db`) is a hardening matter only.
- **Exact blocker:** the caching headers the live gateway sends; whether the iOS 26 network stack reuses a cached answer for a request that has an Authorization header.
- **Bounded local next step:** a simulator XCTest that uses the same cache settings and a localhost stub that answers differently per bearer token. Call as A, then as B. The lead holds if B gets A's answer and the stub sees no second request.
- **Owner-observed check:** with a throwaway account, send one GET to the drops path (`rest/v1/drops?select=id,title,tracks(count)&tracks.uploaded=eq.true&tracks.removed_at=is.null&order=created_at.desc`) and one to the listening path (`rest/v1/listening_now?select=user_id,title,artist,started_at&order=started_at.desc`). Record `Cache-Control`, `Expires`, `Last-Modified`, `ETag`, `Vary` and `Age`.
- **Later change:** `83a8974f` ("Create and Social requests use their own session with no cache or cookies", with tests and `scripts/create-own-session.sh`) is a hardening commit. `1db28c79` ("Create and Social answers are never served from or kept in the web cache") is related.
- **Phase 5 review:** p5h-02, non-material replacement.

### 17. Module API keys saved in plain text in `settings.json`

- **Record:** `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:setSettingValue:module-text-settings-plaintext-in-files-visible-settings-json`
- **In plain words:** Text settings that a module asks for, such as an API key or token, are saved in plain text in `settings.json`. That file sits in the folder the Files app can see. Anyone given a copy of that folder could read the keys. The app's own App Store answers say module keys are in the Keychain.
- **Boundary:** anyone who gets a copy of the folder (another app with a folder grant, someone it is shared or AirDropped to, a paired Mac, a backup), against module credentials.
- **Source trace:**
  1. `AppleMusicReplica/Views/Settings/ModulesView.swift:339` (343-345)
  2. `AppleMusicReplica/Views/Settings/ModulesView.swift:327`
  3. `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:591` (`5c8a5d9f` removed the Keychain path)
  4. `AppleMusicReplica/Backend/Settings/FileDefaults.swift:23` (12)
  5. `AppleMusicReplica/Backend/Store/SavedFile.swift:85`
  6. `AppleMusicReplica/Backend/Store/SavedFile.swift:247`
  7. Sink: `AppleMusicReplica/Backend/Store/AppDataRegistry.swift:135` (a backup copy at 79)
- **Verified evidence:**
  - `docs/APP-STORE-ANSWERS.md:59` says module keys are in the Keychain.
  - Other secrets are sealed: `AppleMusicReplica/Backend/Search/SpotifySettings.swift:18`, `AppleMusicReplica/Backend/LastFM/LastFMSettings.swift:12` (`LastFMClient` 74), `AppleMusicReplica/Backend/Support/KeychainStore.swift:61` (36), `AppleMusicReplica/Backend/Store/CredentialsFile.swift:12`.
  - `Info.plist:27` and 29 (the Documents folder is shared with Files); `AppleMusicReplica/Backend/Store/AppDataRegistry.swift:13`; `AppleMusicReplica/Backend/Library/LibraryScanner.swift:301`.
  - `ModuleEngine.swift:599` hands the value back to the module. `ModuleEngine.swift:130`: module AsyncStorage in UserDefaults is a hardening matter only.
- **Exact blocker:** there are no module scripts in the repository, so which modules ask for keys is unknown; how iOS exposes the file in practice.
- **Bounded local next step:** an XCTest with dummy values. Use a fixture module with an `apiKey` text setting and an `oldKey` debrid setting. Save `DUMMY-MODULE-KEY` and `DUMMY-OLD-KEY`, plus a temporary Spotify secret through `SpotifySettings`. Call `Work.io.flushBlocking()`. Read both copies of `settings.json` and `Credentials.json`, then clean up.
- **Owner-observed check:** type a dummy value into a module setting in Settings > Modules. Check in Files that `settings.json` shows it and that `Credentials.json` is only an unreadable blob. Optional: look from Finder and from another app's file picker. Clear the value afterwards.
- **Later change:** `41b8d411` ("Module settings are kept sealed, not in settings.json") is a hardening commit. `6d0e5d47` (secret module settings typed into a hidden field), `a56b2848` (module storage sealed) and `aeec84ee` (the sealed file moves out of the Files-visible folder) are related.
- **Phase 5 review:** verified by p5b-02.

### 18. Lock-screen lyrics decode covers at full pixel size

- **Record:** `AppleMusicReplica/Backend/Artwork/LyricVideoStore.swift:coverFile+stillArtwork+coverImage:cover-decoded-at-native-pixel-size-no-byte-cap`
- **In plain words:** When Lockscreen lyrics is on, the app turns the song's cover into an image at its full pixel size. A small file can describe a huge image: a 16384 x 16384 PNG of about 1 MB (or about 32 KB in 1-bit gray) needs about 1 GiB of memory once decoded. Such a cover could push the app out of memory while playing.
- **Gates:** the setting is off by default (`AppleMusicReplica/Backend/Settings/ModSettings.swift:129`), and the song needs synced lyrics.
- **Where the cover can come from:** an imported file's embedded art (`LibraryScanner.swift` 399, 451, 478-481; `ArtworkStore.swift` 97, 107) with LRC lyrics (`LyricsService.swift` 389-394), with no module needed; or a module (`LyricsService.swift` 435-453), whose JavaScript engine has no limits (`ModuleEngine.swift` 57-66). A module cover is saved through `OfflineDownloadManager.swift` 559-571.
- **Boundary:** an imported file or a module, against the app's memory while playing.
- **Source trace:**
  1. `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:643`
  2. `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:662`
  3. `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:297`
  4. `AppleMusicReplica/Backend/Playback/PlaybackCoordinator.swift:1311`
  5. `AppleMusicReplica/Backend/Artwork/LyricVideoStore.swift:302` (319, 324)
  6. `AppleMusicReplica/Backend/Artwork/LyricVideoStore.swift:271`: no size cap, no status check, 15 s timeout; the file is read whole at 267.
  7. `AppleMusicReplica/Backend/Artwork/LyricVideoStore.swift:273`: a `UIImage(data:)` check; cached at 274.
  8. `AppleMusicReplica/Backend/Artwork/LyricVideoStore.swift:327`: `CGImageSourceCreateImageAtIndex(src, 0, nil)`, with no size option.
  9. `AppleMusicReplica/Backend/Artwork/LyricVideoRenderer.swift:246`
  10. Sink: `AppleMusicReplica/Backend/Artwork/LyricVideoRenderer.swift:351`: compose (bake at 463, `coverImage` at 700, `fetchedCover` at 223).
- **Verified evidence:** `LyricVideoStore.swift:419` and `:261`; `AppleMusicReplica/Backend/Artwork/LyricClipRenderer.swift:177`; `LyricVideoRenderer.swift:700` and `:223` (216-218). A sibling path is bounded: `AppleMusicReplica/Backend/Playback/NowPlayingArtwork.swift:52` decodes at most 1200 pixels (`ImageStore` 287-294). Also `AppleMusicReplica/Backend/Playback/MusicBackend.swift:80` (88); `AppleMusicReplica/Backend/Library/LibraryScanner.swift:481`; `AppleMusicReplica/Backend/Lyrics/LyricsService.swift:390` and `:442`; `ModuleEngine.swift:58`; `AppleMusicReplica/Backend/Library/OfflineDownloadManager.swift:568`. Fixture sizes from `agents/vw5-01/artifacts/mkpng.py`: the RGBA PNG is 1,043,718 bytes and the 1-bit gray PNG 32,697 bytes; each decodes to 1,073,741,824 bytes.
- **Exact blocker:** whether ImageIO and CoreGraphics allocate a full-size buffer when drawing; the memory limit for two or three parallel decodes of about 1 GiB each in the background.
- **Bounded local next step:** on a Mac or in the simulator, call `coverFile(trackID: "t", artURL: <rgba.png>, in: <mktemp -d folder>)`, then `frameImage`. Measure `phys_footprint`. Repeat with `UIImage(contentsOfFile:)`, and with the bounded `ImageStore.decode(maxPixel: 1200)` as a baseline. Repeat with the gray PNG. Expect about 1 GiB against a few MB.
- **Owner-observed check:** on a throwaway install on a test iPhone, turn Lockscreen lyrics on. Import a test file with the RGBA PNG as its art and LRC lyrics. Play it and lock the phone. Watch the memory gauge and look for a `JetsamEvent` report in Analytics. Relaunch, then delete the test file.
- **Later change:** `3212e466` ("Lock-screen lyrics decode the song's cover at the lock-screen size": a 20 MB download cap, a decode ceiling of 50 megapixels and 12,000 pixels a side, decoding at 1560 pixels, and a small cached copy) is a hardening commit. Follow-ups: `a25a7b3c` (wide covers), `725f4657` (a gate check that keeps it so) and `37abadfc` (closes gaps in the download guard).
- **Phase 5 review:** p5h-01, non-material replacement.

### 19. Cover downloads with no size limit, saved in Documents

- **Record:** `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:fetchRemoteArtwork+storeSlotArtwork:uncapped-decoded-artwork-body-buffered-and-persisted`
- **In plain words:** Cover addresses from modules and from tracker sheets are downloaded whole into memory, with no size limit, and saved unchanged in the Documents folder. A cover server that sends a huge or highly compressed body could use up the app's memory or the phone's storage, and the file can stay after the song is removed.
- **Boundary:** a module author or a tracker sheet editor, against the device's memory and storage.
- **Source trace:**
  1. `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:643` (`URL(string:)` at 662)
  2. `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:297`
  3. `AppleMusicReplica/Backend/Library/DatabaseStore.swift:533`
  4. `AppleMusicReplica/Backend/Library/DatabaseStore.swift:575`: all cover downloads start at once.
  5. `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:127`: three attempts.
  6. `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:132`: any non-empty 2xx answer, or any non-HTTP answer, is kept.
  7. Sink: `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:97` (`storeSlotArtwork`, saved as `Documents/Artwork/<Album> - Disc N - <hash>.<png|jpg>`).
- **Verified evidence:**
  - `ArtworkStore.swift:139`: the file type is chosen from the PNG signature bytes only.
  - `ArtworkStore.swift:520` (519): files are kept while any row refers to them.
  - `AppleMusicReplica/Backend/Library/DatabaseStore.swift:646`: deleting a row only filters it out. Files are cleaned only by a scan that sees changes (`LibraryScanner` 218-220), by Reload Library (`QueueFileRows` 153-154, then `regenerateDatabase` and `wipeExtractedFiles` at `DatabaseStore` 655-656), or by picking a disc cover (`ArtworkManagerView` 207, then `applyArtworkPass` 349-352, which does nothing while the Library is empty).
  - `AppleMusicReplica/Backend/Library/OfflineDownloadManager.swift:562` (568-571, 591) fetches a cover per downloaded song; `OfflineDownloadManager.swift:554` excludes audio from backup but not covers.
  - `AppleMusicReplica/Backend/Store/ImageStore.swift:305`; `ArtworkCache.swift` 89 (8 s idle timeout); `ArtworkView` 162-166 (4 retries); `LibraryHome.swift` 296.
  - `ArtworkStore.swift:239`; `AppleMusicReplica/Backend/Library/LibraryScanner.swift:270`.
  - `AppleMusicReplica/Backend/Tracker/TrackerRules.swift:25` (`ModuleRegistry` 206-219; `ArtistCatalogRegroup` 41; `ArtistCatalogView` 681 and 567): the tracker route.
  - For scale: a harmful module can already use up memory within one session through its own fetch. This path adds two things: the effect stays on disk and across launches after the module is removed, and tracker sheet data reaches the same place through a harmless tracker module.
  - If Foundation expands a compressed body (Content-Encoding gzip or br) before the app sees it, a small body becomes one roughly 1000 times larger, or more, in memory and on disk. A body over the memory limit would end the app before anything is stored, so the row keeps its remote address and the cover is fetched again at every launch.
- **Exact blocker:** how Foundation expands a compressed body and whether it caps that; the per-app memory limit; whether the launch scan or a tile reaches the cover before the user can remove it.
- **Bounded local next step:** a simulator XCTest with a loopback HTTPS server and a test CA (not a request stub). Serve a gzip body that expands 64 KB to 64 MB at `/cover.jpg`, and a brotli one at `/cover-br.jpg`. Record the byte counts from `fetchRemoteArtwork` and `Data(contentsOf:)`. For `storeSlotArtwork`, check the saved file's size, that it is not decoded first, and that it is not excluded from backup. Run `OfflineDownloadManager.download` for three items and count the files. Call `deleteFromDatabase` and check that the files stay. Stop at 64 MB, and never push the app to a memory kill.
- **Owner-observed check:**
  1. On a throwaway install, add a throwaway module whose cover sits on a server the owner runs, serving 1 MB of gzip that expands to 1 GB.
  2. Add the album to the Library. Watch Storage and the Artwork folder, and note any app kills.
  3. Stop the server to break any retry loop.
  4. Remove the song and the module, then Reload Library or pick a disc cover, and confirm the file is deleted.
  5. Repeat with a test tracker and a test sheet.
- **Later change:** `0e92ba8b` ("Artwork downloads stop at a size limit and playlists keep only web addresses": a 20 MB limit and 2xx only, through `ArtworkDownload.data(for:limit:)`; animated covers get 1 MB for playlists and 100 MB for motion) is a hardening commit. Follow-ups: `b5446615` (reads in pieces and stops at the limit), `6f03e52e` (retries only network errors and 5xx) and `5eb32b27` (keeps the http/https check). `b9e02238` ("Library covers download four at a time instead of all at once") handles the start-all-at-once step at `DatabaseStore.swift:575`. No commit message mentions excluding covers from backup or files left after a row is deleted.
- **Phase 5 review:** p5i-01, non-material replacement.

### 20. A Library scan waits on each remote cover

- **Record:** `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:reconcileArtwork:synchronous-remote-artwork-fetch-per-row-every-scan`
- **In plain words:** During a Library scan, the artwork pass downloads each module or tracker `https` cover one at a time and waits for each. A cover server that never answers, or answers very slowly, can hold the scan up. Whether this repeats after a relaunch depends on Foundation's timeout.
- **Reviewer correction (part of the record):** a scan that finishes clears the remote address (`ArtworkStore.swift:281-288`; `LibraryScanner.swift` 212-219; `DatabaseStore.swift` 625-627). It repeats only if no scan ever finishes, which needs a server that trickles data, or enough rows times the timeout to outlast the session. It does not run on the main thread.
- **Boundary:** a module author or tracker editor, against one user's device.
- **Source trace:**
  1. `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:643` (an album title is needed, 633; 662)
  2. `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:297`
  3. `AppleMusicReplica/Backend/Library/DatabaseStore.swift:528` (532-533; `ArtistCatalogView` 567)
  4. `AppleMusicReplica/Backend/Library/DatabaseStore.swift:575`
  5. `AppleMusicReplica/Views/Library/LibraryView.swift:338` (`MediaLibrary` 312, 317-331)
  6. `AppleMusicReplica/Backend/Library/LibraryScanner.swift:213` (the scan commits at 219)
  7. Sink: `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:239`: a synchronous `Data(contentsOf:)`, one after another.
- **Verified evidence:** `ArtworkStore.swift:53` and `:286`; `LibraryScanner.swift:214`, `:219` and `:270`; `DatabaseStore.swift:626`; `AppleMusicReplica/Backend/Library/MediaLibrary.swift:313`; `AppleMusicReplica/Backend/Library/ScanQueue.swift:5`; `ArtworkStore.swift:351` (holds the database write lock, `DatabaseStore` 240); `AppleMusicReplica/Backend/Artwork/ArtworkCache.swift:89`; `AppleMusicReplica/Backend/Tracker/TrackerRules.swift:25`.
- **Exact blocker:** how iOS 26 Foundation handles a synchronous `Data(contentsOf:)` against a silent or trickling server: idle timeout, whether each byte resets it, any total deadline, and what happens when the app is suspended.
- **Bounded local next step:** in the simulator with no outside network, run a loopback listener in mode A (silent) and mode B (one byte every 20 s), capped at 15 minutes. Seed `addToLibrary` with a `MediaItem` (id `module.test:1`, album `Album`, `artworkURL` pointing at the listener) and let the cover cache fail. Run `scanIncremental`. Check that it returns, that the cover is nil, and that a second scan makes no request. Try 20 rows to see how the wait multiplies.
- **Owner-observed check:** on a test device with a fresh Debug install and an empty library, add a throwaway module with an album named "Probe" whose cover points at a LAN trickle server with a trusted certificate. Read the TouchLog lines `artwork reconcile N rows in Xms` and `library incremental scan finished` for modes A and B. Confirm the cover address is gone and no request is made on the second launch. Delete everything afterwards.
- **Later change:** `7ad4466b` ("The artwork pass reads only files in the Artwork folder and never downloads") is a hardening commit. `880ae39f` ("The artwork pass reads cover files only from the Artwork folder") is related. The fix map also lists `b9e02238` here; it limits cover downloads in `DatabaseStore` to four at a time and does not change this synchronous wait.
- **Phase 5 review:** p5i-02, non-material replacement.

### 21. The duplicate check decodes long files whole at every launch

- **Record:** `AppleMusicReplica/Backend/Albums/SoundMatch.swift:load:uncapped-whole-file-pcm-decode-retried-after-failure`
- **In plain words:** At every launch, Release builds included, the duplicate check compares songs that share a title and artist by decoding both files into memory in full, with no limit. A failed check is not remembered, so it runs again at the next launch. One very long imported or module-downloaded file could get the app killed at every start.
- **Boundary:** an imported file, a ZIP or a module download, against the user's device memory. Client-side, one user.
- **Source trace:**
  1. `AppleMusicReplica/App/BackroomApp.swift:206`: `.duplicateOffer()` on every launch, Release too.
  2. `AppleMusicReplica/Views/QueueTab/DuplicatesView.swift:171`
  3. `AppleMusicReplica/Backend/Duplicates/DuplicateLibrary.swift:67` (after 59-60)
  4. `AppleMusicReplica/Backend/Library/MediaLibrary.swift:663`: pairs are keyed on title and artist only.
  5. `AppleMusicReplica/Backend/Library/LibraryAlbumIndex.swift:86`
  6. `AppleMusicReplica/Backend/Duplicates/DuplicateLibrary.swift:75`
  7. `AppleMusicReplica/Backend/Albums/AlbumVersions.swift:118`: runs through `Work.background` (`Task.detached`, `Work.swift:57`); a nil result throws at 111 and the check returns false at 113.
  8. `AppleMusicReplica/Backend/Store/Store.swift:229`: a result is kept only after success (223-224).
  9. Sink: `AppleMusicReplica/Backend/Albums/SoundMatch.swift:272`: `left += l; right += r` (buffers at 13-23 and 276).
- **Verified evidence:**
  - `SoundMatch.swift:241`: audio is decoded to 22,050 Hz stereo 32-bit float, which is 176.4 KB per second of audio whatever the source format.
  - Peak memory is about 0.35 MB per second of the second file plus 0.18 MB per second of the first. Three hours need about 4 GB; 24 hours need over 15 GB.
  - Silent FLAC takes about 0.56 MB per hour (1.7 MB for 3 hours, 13 MB for 24 hours). An 8 kbps MP3 is about 86 MB per 24 hours. Both fit under the ZIP importer's 250 MB per-file cap.
  - `SoundMatch.swift:254` and `:15`; `AlbumVersions.swift:111`, `:25` (a 3 s length filter) and `:189` (Dictionary order changes per launch); `Store.swift:224`; `Work.swift:57`.
  - `AppleMusicReplica/Views/Album/LocalAlbumView.swift:467`; `AppleMusicReplica/Backend/Library/LibraryScanner.swift:25` (formats; FLAC tags at 442-444); `AppleMusicReplica/Backend/Library/OfflineDownloadManager.swift:583`; `Info.plist:27`.
- **Exact blocker:** the iOS app cannot run on the audit machine, so the decode and memory growth were not observed. Whether AVAssetReader decodes a very long, low-bitrate file to the end, and whether jetsam ends the app before a result is saved; if the reader fails early, the check retries every launch but nothing is killed. Whether a shorter length written in the file's header matters (this affects only the regular/deluxe path).
- **Bounded local next step:** on a Mac with Xcode, follow `docs/soundmatch-harness`. Compile `SoundMatch.swift` with a `main.swift` that runs `SoundMatch.load` and prints `mid.count`. Make silent FLAC files of 60, 120 and 240 s with ffmpeg's `anullsrc`. Run each under `/usr/bin/time -l` and expect at least 0.35 MB per audio second, growing in a straight line. Make no long file. Add a unit test with two temp files that are not audio: `SameRecording.check("t-a", urlA, "t-b", urlB)` returns false, `known(...)` is nil, and a second check goes through the loader again ("No result").
- **Owner-observed check** (test phone, Debug build, Xcode memory gauge):
  1. Import a ZIP with two 10-minute silent FLACs that share TITLE and ARTIST.
  2. Look for the TouchLog line `duplicates: N same-name pairs to listen to` and a memory rise of 0.35-0.7 MB per second.
  3. Relaunch and confirm there is no second decode.
  4. Add a third, cut-short FLAC under a new file name. Do not overwrite a file: song ids come from the path (`DatabaseStore.localID`).
  5. Relaunch twice and look for "No result".
  6. Read `os_proc_available_memory()` and work out the limit. Do not import a long file. Delete the test files.
- **Later change:** `b618d179` ("The duplicate check skips files no song reaches and gives up on a pair after two failed tries") is a hardening commit. It skips files over 20 minutes or 1 GB, stops a decode past 21 minutes, caps memory at about 220 MB, and saves a try count before decoding; after two failures the pair is saved as not the same.
- **Phase 5 review:** p5g-01, non-material replacement.

### 22. An imported file with a huge finite length may crash Library pages

- **Record:** `LibraryScanner.fileTrack:finite-out-of-range-duration-reaches-trapping-Int-conversion`
- **In plain words:** If an imported file reports a huge but finite length, the app converts it to a whole number for display. Swift stops the app when such a number is too big to convert. The Library and album pages could then crash at every launch.
- **Boundary:** an imported file, against the app's stability.
- **Source trace:**
  1. `AppleMusicReplica/Views/Settings/BackendSettingsView.swift:104` (`MediaLibrary` 402)
  2. `AppleMusicReplica/Backend/Library/LibraryScanner.swift:610` (331)
  3. `AppleMusicReplica/Backend/Library/LibraryScanner.swift:382`
  4. `AppleMusicReplica/Backend/Library/LibraryScanner.swift:467` (219)
  5. `AppleMusicReplica/Views/Library/LibraryHome.swift:79`
  6. `AppleMusicReplica/Views/Library/LibraryHome.swift:351`
  7. Sink: `AppleMusicReplica/Views/Shared/SongLength.swift:5`
- **Verified evidence:** `SongLength.swift:5`; `LibraryScanner.swift:467`; `AppleMusicReplica/Backend/Models/Models.swift:83` (`AlbumDetailView` 432); `AppleMusicReplica/Views/Album/AlbumPresentation.swift:12` and `:192` (224); `AppleMusicReplica/Backend/LastFM/LastFMClient.swift:88`. `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:636` is a separate boundary. A media time value tops out near 2^63 (a value of at least 2^63 − 512 at timescale 1). The album footer, which adds lengths, overflows with two files from the same album of 2^62 or more each.
- **Exact blocker:** whether `AVURLAsset` passes such a length through as finite; whether the crash comes back on relaunch.
- **Bounded local next step:** make fixtures: `m4a-max` (version 1 boxes at timescale 1 with a length of `0x7FFFFFFFFFFFFE00`, plus an edit list), `m4a-half-a` and `m4a-half-b` (`0x4000000000000000`), and `caf-max` (rate 1.0, the same frame count). Check the lengths against the limits 9.223372036854775808e18 and 4.611686018427387904e18. Write tests that expect the crash.
- **Owner-observed check:** in a throwaway library, import only the fixtures that proved finite and out of range, open the page, relaunch twice, and record whether and how the app recovers.
- **Later change:** `5c26f41a` ("Song lengths out of range no longer crash the Library or album pages"; over 10,000,000 s counts as unknown) is a hardening commit.
- **Phase 5 review:** p5a-10, non-material replacement.

### 23. The "feat." split regex backtracks on long tag text

- **Record:** `AppleMusicReplica/Backend/Tracker/TrackerRules+Text.swift:splitTitleFeature:titleFeatureRegex-backtracking-on-unbounded-library-tag-strings`
- **In plain words:** The pattern that splits "feat." credits off a name can take a very long time on certain long inputs (a backtracking regex). One imported song's album-artist tag could stall every Library load.
- **The pattern** (`AppleMusicReplica/Backend/Tracker/TrackerRules+Text.swift:11-13`): `\s*(?:[\(\[]\s*(?:feat\.?|ft\.?|featuring)\s+([^)\]]+)[\)\]]|\s(?:feat\.?|ft\.?|featuring)\s+(.+))\s*$`. The estimated cost is about n²/2 steps for "A", then n spaces, then "B", and about n³/6 for "A ft", then n spaces, then "x", a line break and "y" (about 4.5e9 at n = 3,000). Not measured.
- **Boundary:** text from an imported file, a module or a tracker, against Library load time.
- **Source trace:**
  1. `AppleMusicReplica/Backend/Library/LibraryScanner.swift:310` (319, 331)
  2. `AppleMusicReplica/Backend/Library/LibraryScanner.swift:446` (409-418)
  3. `AppleMusicReplica/Backend/Library/LibraryScanner.swift:466` (`DatabaseStore` 490)
  4. `AppleMusicReplica/Backend/Library/MediaLibrary.swift:235` (159 / 157, 220, 129)
  5. `AppleMusicReplica/Backend/Library/MediaLibrary.swift:388` (568, 596, 365)
  6. `AppleMusicReplica/Backend/Library/MediaLibrary.swift:442` (425)
  7. `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:190` (177-181, 187-189)
  8. Sink: `AppleMusicReplica/Backend/Tracker/TrackerRules+Text.swift:63`
- **Verified evidence:**
  - `TrackerRules+Text.swift:11`; `ArtworkStore.swift:187`; `LibraryScanner.swift:409`; `AppleMusicReplica/Backend/AudioFiles/FLACTags.swift:95` (tag blocks up to 16 MB; 29, 99); `AppleMusicReplica/Backend/Models/MusicModels.swift:120`; `MediaLibrary.swift:159` and `:129`.
  - Many features wait for the Library to be ready: `OfflineDownloadManager` 242, `LyricsService` 116 / `SearchView` 164, `setAsideOldAppCopies` 273 / `BackroomApp` 217, `AutoLibraryDownloader` 94, `PlaybackCoordinator` 312, `scheduleRepublish` 280, and `refresh` 310 / `LibraryView` 310.
  - `AppleMusicReplica/Backend/Support/Work.swift:57`; `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:632`; `AppleMusicReplica/Views/Album/AlbumPresentation.swift:54`; `AppleMusicReplica/Backend/Library/OfflineDownloadManager.swift:262` (261); `AppleMusicReplica/Backend/Search/CatalogIdentity.swift:38`.
  - Some of this runs on the main thread, through `RadioView` 56 / `ContentView` 154 and `LibraryView` 260 / `ContentView` 159.
- **Exact blocker:** the real cost in Apple's regex engine (ICU) was not measured; whether AVFoundation opens such a FLAC (line 382); how long the phone stalls and whether the system watchdog ends the app.
- **Bounded local next step:** a timed XCTest that fails after 10 s. Case (a): n = 10,000, 20,000 and 40,000. Case (b): n = 250, 500 and 1,000. Run `FLACTags.parse` on an in-memory buffer. Count how often the pattern runs per load (at least 3).
- **Owner-observed check:** import a dummy FLAC whose ALBUMARTIST is "A", then 20,000 spaces, then "B" (then 40,000 and 80,000). Read the TouchLog. Remove `Library/Caches/LibraryFirstScreen` and relaunch. Delete the files afterwards.
- **Later change:** `5111d297` ("The feat. split no longer slows down on long runs of spaces") and `24b08478` ("... on an ft credit followed by another line") rewrite the split, and `dbf5567f` ("Song names from files, modules, trackers and Create are capped where they come in", 500 characters) limits input length. These are hardening commits. Their messages name only the "feat." split; other patterns get shorter input only where that cap applies.
- **Phase 5 review:** p5g-04, non-material replacement.

### 24. A comma-heavy artist tag makes Library builds quadratic

- **Record:** `AppleMusicReplica/Backend/Library/MediaLibrary.swift:ArtistCredits.primary:quadratic-prefix-join-over-unbounded-artist-credit`
- **In plain words:** To find the main artist, the app splits the artist tag at commas and joins growing prefixes of the parts. With thousands of comma parts, the work grows with the square of the count (quadratic). Every Library build and the Artists shelf do this work, part of it on the main thread, so the app can stall.
- **Boundary:** an imported file, against Library load time and the user interface.
- **Source trace:**
  1. `AppleMusicReplica/Backend/Library/LibraryScanner.swift:397` (417, 444, 446)
  2. `AppleMusicReplica/Backend/Library/LibraryScanner.swift:464` (466)
  3. `AppleMusicReplica/Backend/Library/MediaLibrary.swift:580` (on the main thread at 159; detached at 220)
  4. `AppleMusicReplica/Views/Library/LibraryHome.swift:248`
  5. `AppleMusicReplica/Views/Library/LibraryListsView.swift:42`
  6. `AppleMusicReplica/Backend/Library/MediaLibrary.swift:84`
  7. Sink: `AppleMusicReplica/Backend/Library/MediaLibrary.swift:60`
- **Verified evidence:** `MediaLibrary.swift:56`, `:39`, `:61` (`TagFold.swift` 4-7), `:66` and `:159`; `AppleMusicReplica/Backend/Store/LibraryFirstScreen.swift:32`; `AppleMusicReplica/Backend/Artwork/ArtworkStore.swift:194` (called from `MediaLibrary.swift` 568, 596 and 388); `AppleMusicReplica/Views/Library/LibraryAlbumOrdering.swift:16`; `AppleMusicReplica/Views/Library/LibraryListsView.swift:265`; `AppleMusicReplica/Views/Library/LibraryHome.swift:83`; `AlbumDetailView` 822 and 776. A credit with 15,000 parts costs about 1e9 character operations per `primary` call; a 6 KB album-artist credit with 2,000 parts costs about 1.6e10 per `names` call.
- **Exact blocker:** the real time was not measured; whether `AVMetadataItem` shortens long values (and how FLAC tags are handled); whether the system watchdog ends the app.
- **Bounded local next step:** a throwaway XCTest. Time `primary` with 1,000, 2,000 and 4,000 parts (expect about 4x per doubling) and `names` with 250, 500 and 1,000 parts (expect about 8x). Time `group` and `fingerprint`. In the simulator, use three dummy files with 15,000 parts and read back their tag lengths.
- **Owner-observed check:** on a test install, import a dummy FLAC or MP3 whose artist is `q, ` repeated 15,000 times. Read the TouchLog `library launch load ... off-main` line and use Instruments' Hangs tool. Import a second file with ARTIST `q` and ALBUMARTIST `q, ` repeated 2,000 times, then open See All. Look for a watchdog crash (code `0x8badf00d`). Delete the files afterwards.
- **Later change:** `d006d86a` ("Artist credits with thousands of comma parts split in a bounded time"; at most 64 parts) and `dbf5567f` (incoming text kept to 500 characters, stopping at a line break) are hardening commits.
- **Phase 5 review:** p5g-02, non-material replacement.

## Appendix A: hardening notes near these leads

These are not leads and not findings. They are smaller improvements the audit noted along the way, grouped and with duplicates merged. "Handled by" names a later commit only where its message plainly covers the note; "title only" means only the commit title suggests it. "No commit" means nothing in the later commits plainly covers it.

**Tooling and git history**
- `.mcp.json`: make the Supabase MCP read-only and narrow its features; add ask/deny rules and per-helper tool lists. No commit (see lead 5).
- Approvals relayed by another agent should need the owner's own message. No commit.
- `scripts/kfilter.py` sends command output to a third party and can drop FAIL lines. No commit.
- No `deno.lock` pins the Edge Functions' packages. No commit (also in the TODO).
- Deploys are not tied to a commit. No commit.
- The old Google key in history is Google's public InnerTube key; no history rewrite is needed for it.
- The `d588882e` captures hold personal data: purge them (for example with git filter-repo) before the repository is shared with anyone.
- `relay.py` checks neither Host nor Origin: handled by `baaadc1f`. `ota/serve.py`: handled by `a7e77b76`. The icon-lab `receive.py`: handled by `a697b9e7`.
- The build stamp ignores untracked files and the install tree is not cleaned: handled by `5c3776ef` and `6162dc40`. Committed marquee `.o` build files: handled by `9f8dcec7`.
- Gaps in the patterns of `scripts/amr-env-debug-only.sh`. No commit.
- Hook scripts run with full rights: review a branch before checking it out.
- Website security headers (CSP, frame-ancestors) must be set at the host.

**Create sign-in and sessions**
- Shared web cache: handled by `83a8974f` and `1db28c79` (see lead 16).
- A user id taken from an unchecked token in filters: handled by `ea220bbb`.
- The Keychain master key is made again on any Keychain failure, and a save ignores its status: handled by `3affadc5` and `6aaa53d3`. The update path does not set the access level again: handled by `6aaa53d3`.
- A fixed-nonce parameter: handled by `bfd83586`.
- Sign-out ends only this device's session, with no retry and no "everywhere" option, and leaves the live song in `listening_now`: handled by `4b35784f` (ends the session on the server and clears the live song; an "everywhere" option is not stated).
- The token lifetime is taken from the answer as given: handled by `dbc07fe4`.
- Saved sign-in is forgotten only after a delete; purge reads `entries` but not `statsEntries`; Social keys carry over to the next account; taken-down copies still play; Forgot password has no redirect, no PKCE and no in-app password change; a 429 message mixes up different limits. No commit for these.
- Weak minimum password and leaked-password protection, and the email code strength, are dashboard settings. Sign in with Apple needs Confirm email first.

**Modules**
- A refused runtime is not stopped: handled by `bcccd77a`. `URL(string:)` used instead of the web-address check: handled by `51da969f`. HTTP cache file names from a short hash: handled by `78ebeb07`. Track downloads with no size cap: handled by `de6e10c7`.
- Text settings in plain text: handled by `41b8d411` and `6d0e5d47` (see lead 17). AsyncStorage in UserDefaults: handled by `a56b2848`. Module console lines public in the log: handled by `f8af06b8`.
- Stream links kept when a module with the same id is installed: handled by `f57df19f`. Record ids not checked and `Modules.json` in Documents: partly handled by `2077dd3e` (names that are not plain file names never name a file).
- Module fetches reach loopback and LAN addresses; AsyncStorage size has no cap; fetch keeps many copies of a body; timers have no cap; cancelled calls keep running; scripts run synchronously on the main thread at launch. No commit for these.

**Artwork and media**
- Remote cover fetch accepts `file:` and `data:` addresses: handled by `0e92ba8b`, `5eb32b27` and `26814993`. HLS playlists read whole and `file:` lines: handled by `0e92ba8b` and `7cc7abe7`.
- The `UIImage(data:)` fallback: handled by `3212e466`. `coverFile` reads `file:` addresses whole: partly handled by `3212e466`. The artwork pass reading `file:` addresses: handled by `880ae39f` and `7ad4466b`.
- Cover downloads all at once: handled by `b9e02238`. Disk cache eviction (`pruneDisk`): partly covered by the 20 MB cap.
- Cover details in public log lines: handled by `6b4ebd98`. Pixel format and buffer ownership: handled by `99b5a3cd`. Cover colours: handled by `cf82d642`. A frame count that can be NaN: handled by `5d4eab2a`. Trusting a playlist's stated RESOLUTION: partly handled by `c96821a2`.
- The `mzstatic` host check in AlbumFacts: handled by `26814993`. The artist logo host recheck: handled by `2b60363f` and `badd5000`. Vitrine: length handled by `5d4eab2a`, the Debug cover by `46d2585d`; the rest has no commit.
- `localizeVideo` prunes before writing; no failure memo or deadline; Wi-Fi-only setting ignored; caches left after an uninstall; MotionFrames recursion; BackdropEngine buffer handling. No commit for these.

**Library, import and files**
- Symbolic links: handled by `c5fad885`. Unsafe destination names: handled by `6278a980`. Buffering in RangedDownload and StreamAssetLoader: partly handled by `de6e10c7`. A crash in `cutFLAC`: handled by `d61da13b`. `lyricSimilarity`: handled by `872b76e0`. The `isGated` suffix check: handled by `cde3c640`. Text cap where data comes in: handled by `dbf5567f`.
- Other slow regex patterns: only the "feat." split is rewritten (`5111d297`, `24b08478`); the rest are bounded only by the input cap.
- SoundMatch: the length gate and try count are handled by `b618d179`; cancellation, a per-file cache and key normalising have no commit. `droppingStreamTwins` recomputes each time: no commit.
- Page notes and markdown autolinks: handled by `08bf6f68`. Open in Apple Music: handled by `fce1d3d2`.

**Saved data and tracker**
- Values normalised where they come in: handled by `5d4eab2a`, `391488b3`, `5c26f41a` and `ca1642be`. Hex or negative tracker lengths: partly handled by `391488b3`. The version-marker regex on the main thread: bounded by the `dbf5567f` cap.
- Non-finite numbers in FileDefaults; save failures only logged; the two-file Favorites mismatch; tracker 304 recursion, strict decoding, no body cap in the HTTP cache, and duplicate era ids. No commit for these.

**Logs**
- Handled by `2b931c5a`, `6b4ebd98`, `f8af06b8`, `b36fdbef`, `7502b4d9`, `90ee1b1e` and `1ab5b9ad`. Module track ids in public lines are not named in any message.

**Edge Functions and the Worker**
- Content type looked up from a client value (`TYPES[mime]`): handled by `ca160f79`.
- The `-infinity` expiry: handled by `a5501099`. A future timestamp and hashing the raw body: handled by `53a35318`. Body caps: handled by `1823025f` and `53a35318` (sign-upload and finish-upload are not named). Stripe `payment_status`: handled by `6f154732` (live mode not named). Worker redirects: handled by `0395d2a1`.
- Track artist text: handled by `0a84459c` (see lead 13). The upload lock: `1c6e48c9`; upload caps: `a6847fba` (an index is not named). Free file hosting: partly `82d020c1`. Writable `share_links` token and `drop_id`: possibly `b46f7b08` (title only, not proven).
- Content-Type not signed and no download name in the address; delete-account lists everything first and deletes one at a time; the weekly recap can add back a deleted listener; a taken-down track keeps its R2 object (also in the TODO); a one-hour play address outlives a takedown and ignores `allow_download`; a sign-in round trip per call; the stale sweep runs inside the request; no currency column. No commit for these. A separate note covers the order of deploys.

**Database and Social**
- Block UPDATE: handled by `1fd2b3e6`. School exposed by `profiles_read`, and EXECUTE on new functions by default: handled by `fd941339`. Unneeded table rights such as TRUNCATE: `b46f7b08` (title suggests). Own-row size bounds and `duration_s`: handled by `0a84459c` and `ca1642be`.
- The friend-request cap freed by cancelling: handled by `9d88a28d`. The per-recipient reaction cap: handled by `5b5e94cd`. Ghost mode failures and the server-side delete: handled by `8d0692b3` and `c51c2534`. Helpers that take any ids: handled by `dffc3e72` (see lead 11), which also removes the need to pin exposed schemas. Per-row decoding in Find Friends: handled by `6bbc939d` (a response cap is not).
- `share_links` PATCH cap: maybe `b46f7b08` (title only). The live database may lack migration 20261206220100: an operational check.
- Definer functions with `search_path=public`; a request racing a block; no unfriend or block in the app; the recap prune in one transaction; ranking removal only when the trigger fires; a student-count oracle; the raw play-count chart (also in the TODO); `sign-upload` JSON types; no trigram index for Find Friends; unbounded pending requests per person; `fields` selecting JSON in lists; the listening wording in `privacy.html`; publishing without opt-in. No commit for these. A self-declared school is a design choice (`fd941339` locks school edits).

## Appendix B: good patterns the audit saw

- `listening_own` refuses a share while ghost mode is on, which closes the share-versus-ghost race (tests 89-99).
- RLS is on every public table; the anonymous role has no rights anywhere and no CREATE on `public`; every SECURITY DEFINER routine revokes EXECUTE from the public.
- The Dec 6 triggers use SECURITY DEFINER with an empty search path and advisory locks.
- R2 keys are chosen by the server, and the presigned PUT binds the Content-Length. The service role is used only after an ownership check. R2 charges nothing for downloads.
- The Stripe timestamp is covered by the signature check, and duplicate events are absorbed.
- Search is bounded by a limit of 25.
- Keychain items are this-device-only and readable after first unlock. Credentials are sealed with AES-GCM under a Keychain key. Spotify and Last.fm secrets are in the Keychain.
- Download names are cleaned; the ZIP importer drops `..` paths and caps each entry at 250 MB.
- Now Playing artwork is decoded at most 1200 pixels; the display fetch has an 8 s timeout; sign-play needs a row with `uploaded = true`; other saved numbers (Doubles) are already safe.

## Appendix C: coverage notes

- The run reviewed 53 units over 11 waves. Twelve coverage critics checked for gaps; the last two found none. Both skill validators passed. No unit was deferred.
- Out of scope: live Supabase, Cloudflare and Stripe settings and state; the Apple Now Playing port in `Views/MCUI` and the Chroma port (except where a unit reached them); third-party module scripts (none are in the repository). Most blockers above sit in that live state.
- Twenty notes left over from early waves became units or records. Those behind the leads here: pre-registration (lead 3), `social_private` (lead 11), `profile_song` (lead 12), `artist_text` (lead 13), the version-marker regex (lead 23), SoundMatch (lead 21), general artwork (lead 19) and log privacy (lead 15). The `deno.lock` note stayed a hardening note; the LyricsService regex note has no commit.
- Four records were rejected and are not findings. Their fingerprints are listed only so it is clear those areas were covered: `supabase/functions/stripe-webhook/index.ts:anonymous-invocation-uncapped-body-read-and-hmac-before-sender-gate`; `AppleMusicReplica/Backend/Create/CreateService.swift:refresh:revoked-session-signout-keeps-create-copies`; `AppleMusicReplica/Views/Social/SocialProfile.swift:SocialListening.share:private-create-upload-titles-published-to-friends`; `supabase/functions/sign-play/index.ts:anonymous-invocations-no-gate-drain-project-function-quota`.
