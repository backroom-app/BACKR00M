# Backroom backend

Supabase (Postgres, Auth, Edge Functions, one Storage bucket for profile photos) plus Cloudflare R2 for uploaded audio. Live project: `vijczwrpucywnpjxfoex`.

## Deploy from scratch

Nothing here is applied by an agent: the owner runs each step.

1. **Project.** Create a Supabase project. Note its ref; `supabase link --project-ref <ref>`.
2. **Auth settings** (Dashboard › Authentication; never `supabase config push`, which would overwrite them with `config.toml` defaults):
   - Email: Confirm email on; Secure email change on; OTP / magic link expiry 600 s; email code length 6 until every phone runs a build that reads longer codes.
   - Passwords: minimum length 10, lowercase, uppercase and digits required; Leaked password protection on.
   - Bot protection: CAPTCHA (Turnstile or hCaptcha) once the app sends a token; until then keep the rate limits below.
   - Rate limits: emails 30/h (needs custom SMTP), sign-ups and sign-ins 30 per 5 min per IP, token refreshes 150 per 5 min per IP, OTP verifications 30 per 5 min per IP.
   - Anonymous sign-ins off. Redirect URLs: only `backroom://` and `https://joinbackroom.app/**`.
   - Custom SMTP (own sender), so the shared quota cannot be used up.
   - Data API › Exposed schemas: `public` and `graphql_public` only (never `social_private`).
3. **Extensions.** `pg_cron`, `pg_net`, `pg_trgm` (in `extensions`), `supabase_vault`. The migrations create what they need, but `pg_cron` must be enabled in Dashboard › Database › Extensions on a new project first.
4. **Migrations.** Apply every file in `supabase/migrations/` in file-name order (`supabase db push`). Each is tested on a throwaway Postgres by `scripts/supabase-rules.sh`. Before applying to a new project, change the project URL in `20261215190100_weekly_job_in_database.sql` (the `purge-removed` address) to the new ref.
5. **Edge Function secrets** (`supabase secrets set NAME=...`, names only here, values never in the repo):
   - Supabase gives every function `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`.
   - Uploads and playback (sign-upload, finish-upload, sign-play, delete-account, purge-removed): `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_BUCKET`.
   - Pro (lantern, lantern-claim, apple-notifications): `LANTERN_SIGNING_KEY` (made once by `scripts/lantern-key.sh`), `APPLE_BUNDLE_ID`, `APPLE_ACCEPT_SANDBOX` (`0` once TestFlight testing ends).
   - Push (send-push): `APNS_KEY`, `APNS_KEY_ID`, `APNS_TEAM_ID`, `SEND_PUSH_SECRET`, optional `APNS_TOPIC`.
   - App Attest (app-attest and the gate in sign-upload, finish-upload, sign-play, lantern, lantern-claim): `APP_ATTEST_MODE` (`off` until the app build that signs requests is on phones, then `log`, then `enforce`), `APP_ATTEST_APP_IDS` (default `LZ47QLAB4J.backroom.backroom.backroom:production`; add `LZ47QLAB4J.com.thirdparty.musicreplica:development` to let Debug builds on real phones register), optional `APP_ATTEST_DEV_TOKEN` (40+ random characters; lets the simulator through with the `AMR_ATTEST_DEV` launch variable of a Debug build; never set it on the live project once enforcing).
   - Cleanup (purge-removed): `PURGE_SECRET`. The weekly database job makes its own bearer in the vault (`purge_secret`), so the function accepts either.
6. **Functions.** `supabase functions deploy` (all of them, `app-attest` included). It reads `config.toml`, which turns JWT checking off only for `apple-notifications`, `sign-play`, `send-push` and `purge-removed`; each of those checks a signature, a shared secret or a share token itself. The MCP deploy tool ignores `config.toml`: pass `verify_jwt` by hand there.
7. **App Attest rollout.** Apply `20261216140000_app_attest.sql`, deploy `app-attest` and the five gated functions with `APP_ATTEST_MODE` unset (off: nothing changes). Once a build that signs requests is on phones, set `APP_ATTEST_MODE=log` and read the function logs (`app-attest log sign-play: ok` / `missing` / `bad assertion` ...) for a week; switch to `enforce` only when no real phone shows `missing`. Share-link plays from the web (`sign-play` with a `share_token`) are never checked. Sign-up goes straight to Supabase Auth, which App Attest cannot cover: keep its rate limits and add CAPTCHA (step 2). Undo: `APP_ATTEST_MODE=off` takes effect at the next function start.
8. **Pro.** Apply `20261216140100_server_plan.sql`: `lantern_status()` answers a signed-in user's own plan (`level` none / dated / lasting, `until`, `sandbox`; neutral words, since app code never names the plan) from what lantern-claim and apple-notifications recorded; `has_pro(user)` (server only) gates Pro-only features, so far shared clean maps (`find_clean_maps`, `submit_clean_map`). Test accounts that clean songs need a grant (`set_grant`).
9. **Outside Supabase.** App Store Server Notifications V2 at `/functions/v1/apple-notifications`; R2 bucket private, no public access, CORS off. `supabase/workers/weekly-recap` is superseded by the database job and is never deployed.
10. **Check.** Dashboard › Advisors (security): the only expected warnings are the six comment reads signed-out users may call (`comment_counts`, `comment_markers`, `comment_replies`, `comments_page`, `resolve_song`, `song_recordings`) and the SECURITY DEFINER functions signed-in users call on purpose (listed in `supabase/tests/no_data_exposure.sql`).

## Rules for new backend work

- Every table: row level security on, explicit grants (since `20261216130000_backend_hardening` a new table gets no rights by default), policies with `(select auth.uid())`.
- Every SECURITY DEFINER function: `set search_path = ''`, `revoke execute ... from public, anon`, then grant only to who needs it, and add it to the lists in `supabase/tests/no_data_exposure.sql`.
- A fix lands with a test in `supabase/tests/` that fails without it (`scripts/supabase-rules.sh <test>`), and Edge Function changes with a Deno test.
- The app holds only the publishable key; the service role key lives only in Edge Function secrets.

## Payments

Apple in-app purchase only (owner, Dec 16: no Stripe). The `stripe-webhook` function was removed from the repo; the live copy is to be deleted. Its database side stays only because applied migrations cannot be unapplied: `public.record_charge_refund` (service role only) has no caller, and `public.payments` rows with `source = 'stripe'` will never be written. Neither can be reached by the app.

## Share links and downloads

A listener plays a shared drop only through `sign-play` with `share_token`; `public.share_play` (service role only) checks the link, the drop and the track in one call and returns the link's `allow_download`.

- **Downloads off:** the play address is stream-only: it lives for the song's length plus a minute (2 to 15 minutes), and R2 answers it with `Content-Disposition: inline` and `Cache-Control: no-store`. The reply says `download: false`, and any client must hide Download and Save. A `save: true` request is refused with 403 before anything is signed.
- **Downloads on, or your own track:** an hour-long address and `download: true`.
- Turning downloads off on a link takes effect at the next request; an address already handed out keeps working until it expires (at most 15 minutes for stream-only).

What this cannot stop: while a stream-only address is alive, anyone holding it can fetch the whole file with any HTTP client, and anything that plays can be recorded. `inline` only changes what a browser does with it. Stopping a copy outright would need encrypted streaming (HLS with FairPlay or similar), which is not built.
