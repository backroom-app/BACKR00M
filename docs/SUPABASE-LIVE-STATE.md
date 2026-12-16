# Supabase live state (Dec 15, 2026)

Project `vijczwrpucywnpjxfoex`. Checked read-only from the supabase-sync session; nothing on the live project was changed. Every trial ran inside one transaction that ended in a forced error, so nothing could commit.

## What is live

27 migrations, all applied by name between Nov 9 and Dec 2. Live version numbers are the times they were applied, not the repo's file numbers.

- **16 match a repo file**: the live SQL equals the repo file with comments and blank lines removed (md5 checked). These are the 15 files from `20261109120000_create_tab` to `20261130121000_social_checks_private` (all but `20261124130000_uploaded_server_only`, which is not live), plus `20261130130000_social_messages_notifications`, applied live as `20261202023022`.
- **11 were live only, now in the repo** byte for byte (md5 checked) under their live version numbers: `20261201183209_social_listen_reports`, `20261201222522_community_lyrics`, `20261201231623_listen_together`, `20261202023039_reaction_toggle`, `20261202023101_song_comments`, `20261202023121_recording_notes`, `20261202023133_comment_pro_pass`, `20261202023210_friend_codes`, `20261202030650_comment_limits`, `20261202031813_autoplay_pairs`, `20261202035326_friend_repeats`.

Live data: 3 users and 3 profiles. Every other app table is empty: plays, friendships, messages, notifications, entitlements, tracks, song_comments, recording_notes. No storage buckets.

Extensions live: pgcrypto, uuid-ossp and pg_stat_statements (schema `extensions`), supabase_vault. pg_trgm is available but not installed; `20261207130200` installs it into `extensions`.

## What is pending (47, in this order)

Everything in `supabase/migrations/` whose name is not live:

1. 20261124130000_uploaded_server_only
2. 20261130140000_social_weekly_recap
3. 20261206220100_limits_use_server_time
4. 20261206220200_plays_bounds_and_daily_cap
5. 20261206220300_school_chart_hides_blocked
6. 20261206220400_leave_rankings_on_account_delete
7. 20261206220500_stripe_refund_per_charge
8. 20261207120000_limits_count_only_own_rows
9. 20261207120100_plays_cap_by_save_time
10. 20261207120200_block_update_ends_friendship
11. 20261207120300_reactions_bound_to_listen
12. 20261207120400_tracks_quota_in_database
13. 20261207120500_account_delete_stops_uploads
14. 20261207120600_revoke_unused_table_rights
15. 20261207120700_row_shape_and_size_limits
16. 20261207120800_friend_request_count_survives_cancel
17. 20261207120900_ghost_mode_clears_listening
18. 20261207121000_reactions_per_friend_per_day
19. 20261207121100_social_private_not_callable
20. 20261207121200_profile_card_and_locked_defaults
21. 20261207121300_lantern
22. 20261207121400_storage_needs_confirmed_email
23. 20261207121500_lantern_refunds
24. 20261207121600_lantern_sandbox_per_account
25. 20261207121700_never_paid_keeps_playing
26. 20261207121800_lantern_device_cleanup
27. 20261207121900_lantern_grant_helpers
28. 20261207122000_lantern_sandbox_pass_only
29. 20261207122100_grant_never_lowers_bought_storage
30. 20261207122200_end_grant_only_once
31. 20261207122300_grant_end_within_ten_years
32. 20261207122400_sandbox_pass_no_grace
33. 20261207122500_end_grant_keeps_bought_lapse
34. 20261207122600_sandbox_pass_keeps_paid_grace
35. 20261207130000_foreign_key_indexes
36. 20261207130100_weekly_recap_single_pass
37. 20261207130200_social_reads_scale_with_friends
38. 20261208100000_my_storage
39. 20261208110000_profile_photos
40. 20261208120000_clean_maps
41. 20261214120000_notifications
42. 20261215120000_song_comments
43. 20261215130000_inbox_rows_and_push
44. 20261215140000_live_only_followups (new: fixes found in the live-only migrations, below)
45. 20261215150000_drop_old_comments (owner, Dec 15: drops the Dec 2 comment tables)
46. 20261215151000_comment_pass_source (owner, Dec 15: the comment Pro pass is a grant)
47. 20261215160100_ended_grant_refund (Dec 15, round 3 security: a refund after end_grant takes back the bought days it kept; not dry-run on live)
48. 20261215160200_takedown_removes_audio (Dec 15: server-only R2 deletion queue for taken-down tracks, with the purge-removed Edge Function and PURGE_SECRET; not dry-run on live)
49. 20261215160300_reaction_stamps_match_app (Dec 15: the server takes the app's 🚫 and 🤯 reactions; not dry-run on live)

Apply them in exactly this order. The 11 live-only files sort between 2 and 3 by number, but they are already live and must not be applied again.

## Dry run on live

| Migrations | Before | Now |
|---|---|---|
| 1-22 (`uploaded_server_only` to `storage_needs_confirmed_email`) | not tried | **apply cleanly**, full text, in one transaction (rolled back) |
| 23-44 (`lantern_refunds` to `live_only_followups`) | not tried | **apply cleanly** in one transaction on top of 1-22 (rolled back) |

The second run checked every table, column, constraint, index, policy, grant, trigger, extension and data statement. To keep the call under the size limit, it shortened the bodies of PL/pgSQL functions. Postgres checks only the syntax of those bodies when they are created. The full text of all 44 files also applies, and all 24 rule tests in `supabase/tests` pass, on a local Postgres that has the 11 live-only migrations too (`scripts/supabase-rules.sh`).

Nothing needed changing in a pending file. The one thing found is a new migration:

- **20261215140000_live_only_followups** (new). The live-only migrations left 6 foreign keys with no index (pro_pass_songs.comment_id, recording_note_votes.user_id, reports.comment_id, reports.note_id, reports.reported_user, song_comment_reactions.user_id). They also left row level security off on `social_private.autoplay_salt` and `social_private.autoplay_pair_days`. Those two tables are not reachable through the API (their grants are revoked, and `20261207121100` takes away schema access), but the repo's rules require it. Found by the local rule tests `foreign_keys_indexed` and `no_data_exposure`.

Clashes checked: the new `20261215120000_song_comments` creates `songs`, `song_aliases`, `recordings`, `recording_sources`, `song_redirects`, `comments`, `comment_reactions`, `comment_reports`, `moderation_events`, `contribution_events`, `comment_suspensions` and `song_merges`. None of these exists live, so there is no name clash with the live `song_comments` / `song_comment_reactions` / `recording_notes`.

## Rows the pending migrations change

Counted read-only today:

| Statement | Rows affected now |
|---|---|
| `20261207120100` backfills `plays.created_at` | 0 (plays is empty) |
| `20261207120800` copies the last day's friend requests into `friend_request_log` | 0 |
| `20261207121300` sets `entitlements.source = 'grant'` on paid plans | 0 (entitlements is empty) |
| `20261207121500` fills `revoked_transaction_id` on refunded Apple purchases | 0 (table is new) |
| `20261208110000` inserts the `avatars` storage bucket | 1 new row (no buckets exist yet) |
| Constraints added `not valid` (`20261207120700`) | existing rows are not checked |

The 11 live-only migrations' own data steps already ran on Dec 2.

## Needs the owner's decision

1. **Two comment systems.** Decided (owner, Dec 15): keep the new system, drop the Dec 2 one. `20261215150000_drop_old_comments` drops `song_comments`, `song_comment_reactions`, `recording_notes`, `recording_note_votes`, `pro_pass_songs`, `social_private.comment_posts` and their functions (`song_comment_ranks`, `recording_note_scores`, the post, rule and pass triggers), and puts `reports` back to its Dec 1 shape (no `comment_id`, `note_id` or `reported_words`; comments are reported through `report_comment`). No app code or Edge Function used the old tables. Every statement uses `if exists`, so it can run twice.
2. **Old comments readable by any signed-in user.** Closed by item 1.
3. **The comment Pro pass.** Decided (owner, Dec 15): it stays, as a grant. `20261215151000_comment_pass_source` counts it from the new system: when a user's rewarded comments (`contribution_events`, from `decide_comment` with a reward) cover 20 different songs, `pro_passes` gets their one row and `set_grant` writes a 7-day pro grant (`source = 'grant'`), so `recompute_entitlement` leaves it alone unless a purchase runs longer. It never lowers a lifetime plan, keeps a running grant's storage and adds 7 days to it, and over a paid plan it gives only its own 7 days (a refund of that plan does not leave the paid time as a grant). Test: `supabase/tests/comment_pass.sql`. Known cost: an account that never paid and earns a pass is no longer "never paid" for track playing (`track_playable`), so 30 days after the pass ends its uploads past 1 GB stop, like any lapsed plan.
4. **Apply all 46 in order**, only with the owner's OK. They were tested together; applying only some of them was not tested.

## Edge Functions

Live (6): delete-account (v13), r2-selftest (v4, not in the repo), sign-upload (v15), stripe-webhook (v2, JWT check off; to be deleted by the owner, Backroom is Apple in-app purchase only), finish-upload (v3), sign-play (v13, JWT check off). Whether the live code equals the repo was not compared.

Repo only, never deployed (4). Deploy with `supabase functions deploy <name>`, which reads `supabase/config.toml` for the JWT settings. The MCP deploy tool ignores that file, so pass `verify_jwt` by hand there.

| Function | JWT check | Secrets it reads (names only) | Needs first |
|---|---|---|---|
| lantern | on | LANTERN_SIGNING_KEY, APPLE_BUNDLE_ID, APPLE_ACCEPT_SANDBOX, SUPABASE_URL, SUPABASE_ANON_KEY, SUPABASE_SERVICE_ROLE_KEY | migrations 21-34 (lantern state and grants); `scripts/lantern-key.sh` makes the signing key |
| lantern-claim | on | same as lantern | same |
| apple-notifications | off | same as lantern | same; App Store Server Notifications V2 pointed at `/functions/v1/apple-notifications` |
| send-push | off (checks its own secret) | APNS_KEY, APNS_KEY_ID, APNS_TEAM_ID, APNS_TOPIC, SEND_PUSH_SECRET, SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY | migration 43 (push_devices, pushes_due, pushes_sent); the paid Apple account's push key |

The live functions sign-upload, finish-upload, sign-play, delete-account and stripe-webhook also changed in the repo since they were deployed. They read R2_ACCOUNT_ID, R2_ACCESS_KEY_ID, R2_SECRET_ACCESS_KEY, R2_BUCKET, SUPABASE_URL, SUPABASE_ANON_KEY and SUPABASE_SERVICE_ROLE_KEY (stripe-webhook also STRIPE_WEBHOOK_SECRET, to be removed with the function; sign-upload and finish-upload also LANTERN_SIGNING_KEY). Redeploy sign-upload only after migrations 12 and 20 (its quota now lives in the database). Which secrets are already set on the live project could not be listed from here.

## Cloudflare

From the manager session, read-only: the account "Backroom" has no Workers and one R2 bucket, `amr-create` (Nov 9). The other account has no Workers and R2 is off.

- **Superseded (Dec 15, claude/weekly-cron): the weekly job now runs inside Supabase.** Migration `20261215190100_weekly_job_in_database` installs pg_cron and pg_net, makes `purge_secret` in the vault (nobody sees it), and schedules `weekly-recap` (Sundays 20:00 UTC) to run `public.run_weekly_job()`: `run_weekly_recap`, then a POST to purge-removed with the vault's bearer (the function asks `purge_secret_ok`). Migration `20261215190200_purge_after_thirty_days` makes `r2_purge_due` hand out a taken-down track's audio only 30 days after its takedown (owner, Dec 15). send-push is not called yet (no Apple developer account). Do not deploy the Worker; the notes below are kept for its history.
- **The weekly-recap Worker was never deployed.** `supabase/workers/weekly-recap/wrangler.toml` still names it `backd00r-weekly-recap` (cron Sundays 20:00 UTC). Since nothing is deployed, rename it to the Backroom name before the first deploy; no old Worker needs deleting.
- **Migrations it needs:** 2 (`social_weekly_recap`: recaps, school tables, `run_weekly_recap`), 36 (`weekly_recap_single_pass`), 41 and 43 (notification kinds and `pushed_at`), so that the recap rows and pushes work. Deploy `send-push` first, or the Worker's push step just reports "push skipped".
- **Secrets it reads (names only):** SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, SEND_PUSH_SECRET (the same value as on the send-push function; without it the Worker falls back to the service role key).

## Exact apply order

1. Migrations 1-44 above, in order, one at a time with `apply_migration` (each its own transaction). Stop at the first error.
2. Secrets: LANTERN_SIGNING_KEY (from `scripts/lantern-key.sh`), APPLE_BUNDLE_ID, APPLE_ACCEPT_SANDBOX, then SEND_PUSH_SECRET and the APNS_* four once the push key exists.
3. Redeploy sign-upload, finish-upload, sign-play, delete-account. Delete the live stripe-webhook function (owner: no Stripe). Deploy lantern, lantern-claim, apple-notifications and send-push.
4. Do not deploy the weekly-recap Worker: migration `20261215190100_weekly_job_in_database` (after `20261215160200`, which makes `r2_purge`) and `20261215190200_purge_after_thirty_days` schedule the same job in the database (audio deleted 30 days after takedown); deploy purge-removed so its POST lands.
5. Check: `select count(*) from supabase_migrations.schema_migrations` is 71, and `scripts/supabase-rules.sh` still passes locally.
