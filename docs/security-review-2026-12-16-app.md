# App security review (Dec 16, branch claude/r6-app-security)

Scope: the iOS client and where it meets the backend. The backend itself was reviewed separately (supabase/README.md, migration 20261216120000). The Dec 7 audit (docs/security-audit-2026-12-07/REPORT.md) is the baseline; this pass reviewed what changed since then: web sign-in imports, the module server lock, module review, auth links, push, and imports.

No critical findings. Fixed on this branch:

| # | Severity | What | Fix |
|---|---|---|---|
| F1 | high | A module whose script never returns (`while(true){}`) hung Backroom at every launch (modules load on the main thread with no time limit), so Settings could never be reached to remove it | Mark file before each saved module loads, cleared after; a module still marked at launch is skipped and listed as failed (`ModuleLoadMark`, `module-load-freeze.test.sh`) |
| F2 | medium | "Made by Backroom" (and the quiet first install of a default) for any address starting with `raw.githubusercontent.com/backroom-app/`: GitHub serves public fork commits under the parent's path, and `../` / `%2e%2e` passed | Only `backroom-app/<repo>/main/<file>` (or `refs/heads/main`), https, no dot segments, escapes, port, login, query (`ModuleVerifiedTests`) |
| F3 | medium | Sign-in imports trusted a token from any frame or site: an ad or analytics frame on exportify.app, spotify.com, tidal.com or soundcloud.com could hand its own token; Spotify and Tidal tokens crossed; `evildeezer.com` counted as Deezer | Handler checks the message's frame and origin (`WebSignIn.trusts`), hooks run in the main frame only, Deezer exact host (`WebSignInTrustTests`) |
| F4 | medium | The module review sheet showed the module's own name and author as given: line breaks pushed the Unverified and Talks To lines away; an author of "Made by Backroom." looked like the verified line | One short line each, author shown as "Author it names: ..." (`ModuleReviewTextTests`) |
| F5 | low | Any page or app could open `backroom://auth-callback` with no tokens and cancel the pending email sign-in; every `backroom://` address switched to Create | The request is taken only once the link carries tokens; only the callback opens Create (`auth-callback-keeps-request.test.sh`) |
| F6 | low | Module code downloaded through `URLSession.shared` (shared cookies and cache, so an old cached copy could be installed) with no size cap | Own ephemeral, uncached session; 4 MB cap (`module-download-own-session.test.sh`) |
| G | guard | — | `scripts/app-network-guard.sh` (gate): no `http://` addresses, no ATS exceptions in Info.plist, no `WKWebsiteDataStore.default()` and every `WKWebViewConfiguration()` sets `.nonPersistent()`, Keychain only `ThisDeviceOnly` and never synchronizable, no certificate trust overrides, no files without Data Protection. The existing `no-secret-in-settings.sh` keeps secrets out of UserDefaults and settings.json |

Checked and fine: Keychain items are `AfterFirstUnlockThisDeviceOnly`; the Supabase session, Last.fm session, Spotify secret and module secrets are in the Keychain or the sealed Credentials.json (AES-GCM with a Keychain key, so a backup copy is useless on another phone); the password is kept only in Debug; no ATS exceptions, no `http://`, no trust overrides, no mitmproxy CA in the app; one web view, non-persistent; Debug hooks, logs, screen pictures and the crash capture are Debug-only; logs keep personal data `.private`; ZIP import is bounded (traversal, symlinks, ratio, total size); pasteboard is read only on a tap; each module has its own ephemeral session, every fetch and redirect is held to its `hosts`; module storage and settings keys are per module id and address hash; the sign-in link needs a request from the last hour, a matching email and a fresh refresh token; Lantern (Pro) verifies an Ed25519-signed pass and fails closed with today's placeholder key.

## Second round (same day, manager's list)

| Item | Done |
|---|---|
| Module-returned addresses | Stream, download, artwork, moving-cover and tracker links must be https on a server the module lists, or under one (`ModuleHosts.handsBack`, `ModuleHandsBackTests`) |
| Default modules pinned | `ModulePins`: each default's commit and SHA-256; a changed copy on main is refused ("waiting for a Backroom update"); the pinned copy names its media servers (googlevideo.com, mzstatic.com, pillows.su ...). Update path: `scripts/module-pins.sh` shows which defaults moved, with the new commit and hash to read and pin |
| Debug fixed password | The no-email shortcut works only for `@backroom.test` addresses |
| Listening Map trail | Application Support/Trail, out of backups, `completeUnlessOpen`; old Documents copy moved |
| Module error text | Fixed words; the module's text stays in the private log (`ModuleError.threw` / `scriptBroken`) |
| Module code updates | Any code change of a module Backroom didn't make shows the review sheet again (`ModuleHostConsent.reviews`) |
| Module calls | The freeze mark also wraps every call's synchronous part, so a module that hangs a call is skipped at the next launch. Not done: running modules off the main thread with a deadline (a JavaScriptCore refactor that needs an iOS compiler) |
| http in ModuleHosts | https only |
| Network Activity | Every app request site notes its site (`NetworkActivity.note`, gate test `network-activity-app-hosts`) |
| Privacy manifest | Adds product interaction, photos, messages, name, device ID (gate test `privacy-manifest-data`) |
| Info.plist | No change needed: the background-download keep-alive was taken back (9c1fff4) and the trail records only while the app is open, so there is no BGTask identifier or location mode to declare |
| PKCE | Written behind `CreateService.pkceLinks = false` |

Owner steps: protect `main` (required review) in backroom-app/streaming, web-catalog, lyrics and trackers; turn PKCE on after a live try; have the default modules list their media domains in `hosts` so third-party copies need no Backroom-side list.

## Open: owner action or a design decision

Ranked by severity.

1. **Medium: sign-in links use the implicit flow.** `CreateService.sendCode` sends `redirect_to=backroom://auth-callback` and reads `access_token` and `refresh_token` from the link. Another installed app that also claims the `backroom` scheme can receive a victim's live tokens. Fix: PKCE (verifier in the Keychain next to the link request, `code_challenge` on `/otp`, `grant_type=pkce` exchange, refuse links carrying tokens), and universal links once the paid Apple account exists. Needs a live check against Supabase Auth.
2. **Medium: addresses a module hands back are not held to its servers** (stream, download, artwork, moving-cover and resolved tracker links, `ModuleEngine` and `ModuleRegistry`). A module can put searches and the songs it is asked about into `https://anywhere/a.jpg?q=...`, so "Talks to" on the review sheet is not the whole truth. Already in TODO (Module security): needs a media-domain list decision.
3. **Medium: default modules are not pinned** (`ModuleMoves`: `main` of four backroom-app repos, installed without a prompt). Anyone with push access to the backroom-app org ships code to every new install. Fix: pin a commit or a SHA-256 per default (or bundle them); protect `main` with required reviews.
4. **Medium: Debug builds sign any typed email in with one fixed password** (`CreateView.swift`, against the live project, Confirm email off). Someone with a Debug IPA can take over an account a Debug build made, or pre-register someone's address. Fix: the fixed password only for `@backroom.test` addresses, or a random per-install one. Already listed in TODO (Dec 7).
5. **Medium: the Listening Map trail is in Documents/History** (`TrailStore`), visible in the Files app and over USB, and in backups; Info.plist says "stays on your iPhone". Fix: move it to Application Support with a one-time move, or change the wording.
6. **Medium: module error text reaches toasts and the failed list** (`ModuleError.callFailed` / `loadFailed` carry the module's thrown message), so a module can show "Signed out, sign in at ...". Fix: a fixed sentence with the module's name.
7. **Low-medium: an automatic module update with no new servers installs new code silently** (`refreshUnlisted`). Fix: ask whenever an unverified module's code changes.
8. **Low: module calls (not loads) still run on the main thread with no time limit or memory cap**; fetch replies are read whole; timers unlimited. Fix: run modules on their own thread with a deadline (`Work.deadline`) and cap reply size.
9. **Low: `ModuleHosts.allows` accepts `http`** (ATS blocks it today; existing tests assert it). Fix: https only, with the owner's OK to change those tests.
10. **Low: Network Activity lists only module, speed-limit and place requests**; the app's own calls (Apple search and lookups, Wikidata and Commons with artist names, Spotify, Last.fm, Supabase, GitHub) are not counted.
11. **Low: the privacy manifest misses data the app sends** (plays and live listening, profile photos, messages and comments) — fill before App Store submission.
12. **Low: Info.plist lacks `BGTaskSchedulerPermittedIdentifiers` and the `location` background mode** that TODO says were added (downloads hand-off, trail). Not a hole, but the features fail closed.
13. **Pro (claude/r6-pro):** every entitlement check is on the phone (`Lantern.allows` with a signed pass); a jailbroken phone can patch it. Server-side checks (storage, sign-play) are what hold.

## PKCE turned on (owner's OK, Dec 16)

`CreateService.pkceLinks = true`. The sign-in code email (`/otp`), the reset email (`/recover`) and sign-up's Confirm email link (`/signup`) each send an S256 code challenge. The verifier stays in this phone's Keychain beside the link request. A `backroom://auth-callback` link must carry `?code=`; a link carrying an access or refresh token is refused. The code is exchanged at `auth/v1/token?grant_type=pkce`. A reset link still opens New Password, because the reset request is remembered with the link request. Tests: `pkce-links-on`, `pkce-reset-link`, `pkce-signup-link`.

Supabase dashboard: no setting has to change. PKCE is chosen per request, and `backroom://auth-callback` must stay in Authentication > URL Configuration > Redirect URLs, as it is today.

Live check on the next IPA, with a throwaway account: sign out, tap "Use Email Code Instead", send the code, then open the email's link on the same phone. It should sign in. Then confirm Supabase's auth log shows a `grant_type=pkce` token call. Typing the 6-digit code instead should also still sign in.

Universal Links (`https://joinbackroom.app/auth-callback` instead of `backroom://`) need live changes, so they are not done. They need all of these:
1. The Associated Domains capability with `applinks:joinbackroom.app` on both App IDs, in an entitlements file. This needs the paid account, and new profiles first, or signing breaks.
2. An `applinks` section in `website/.well-known/apple-app-site-association`, with the site live on joinbackroom.app. It answers 404 today.
3. `https://joinbackroom.app/auth-callback` added to the Supabase redirect allow list, with `CreateService.callback` switched to it.
4. A web page at `/auth-callback` for phones without the app.
5. `onContinueUserActivity` in BackroomApp, handing the link to `handleCallback`.

With PKCE, a caught `backroom://` link is useless without the verifier, so Universal Links now only stop the link from being shown to the wrong app.
