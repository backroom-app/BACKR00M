# Findings in detail: BACKR00M security audit, run 1

This file gives the full detail for every confirmed finding rated medium or higher. There are three, all rated medium. No finding was rated high or critical.

## About this run

- **Audited code:** commit `07b082882ff6fae9bf935ff59073e49fdcd8d73a` (short `07b08288`), clean tree. Every repository path and line number below is at that commit, except the later files named under "Paths". Fixes landed later on branch `claude/weekly-usage-cleanup-5jsojs`.
- **Audit:** Cloudflare security-audit skill (`cloudflare/security-audit-skill@c1c8a8c`), `deep` profile, all six phases. This is the first run, so no earlier run was reused.
- **How things were checked:** source reading and local runs only.
  - Database rules ran on a throwaway local Postgres 16 (unix socket, no network). It was built from all 23 committed migrations, with dummy users only, through `tools/pgcheck.sh`.
  - The iOS app and the Edge Functions cannot run on this Linux machine. Under a compromise the owner approved, an app finding can be confirmed from a complete, deterministic source trace. Its result then says it is source-derived.
  - No live server, real account or provider API was contacted.
- **Paths:**
  - Paths that start with `agents/` or `tools/` are files in the audit's working folder, not in the repository.
  - Files listed under a finding's "Fix commit", and proposed new migration files, do not exist at `07b08288`. They were added later on the branch, or are only proposed.
  - `Documents/...`, `Application Support/...`, `Modules.json` and the module script names (such as `m1.js`) are files on the phone, not in the repository.
- **Not in this file:**
  - the 14 confirmed low findings (see REPORT.md);
  - the 24 leads that still need validation (see NEEDS-VALIDATION.md; they are not findings);
  - the 4 rejected leads (not findings).

## Summary

| # | Overall (likelihood / impact) | Finding | Boundary crossed | Fix commit |
|---|---|---|---|---|
| 1 | medium (medium / medium) | Abuse-limit triggers leak another user's private play total and activity counts | a signed-in user versus another user's owner-only rows, blocks and ghost mode | `5e1e296a` |
| 2 | medium (medium / medium) | Plays caps are bypassed by dating plays just inside the two-day floor | a signed-in user versus the shared plays table, weekly recaps and school rankings | `81c6cdd8` |
| 3 | medium (low / medium) | A module can change its id after install, so Remove Module never removes it, or take over another module's id | a module publisher versus the user's control over installed modules | `2077dd3e` |

## Words used in this file

- **RLS (row-level security):** database rules that decide which rows each signed-in user may read or write.
- **Policy, WITH CHECK:** a policy is one RLS rule. Its WITH CHECK part tests a new row before the row is saved.
- **Trigger (BEFORE INSERT, FOR EACH ROW):** code the database runs on every new row, before the row is saved.
- **SECURITY DEFINER:** a database function that runs with its owner's full rights, so RLS does not limit what it reads.
- **Error codes 23514 and 42501:** 23514 is a "check violation", here a limit being hit. 42501 is "permission denied", here RLS refusing the row.
- **Oracle:** a probe whose yes/no answer leaks something hidden. Repeating it can recover an exact value.
- **Binary search:** finding a number by halving the range each try. 32 tries cover every 32-bit value.
- **Advisory lock:** a named database lock that makes one user's inserts wait their turn, so two inserts cannot race the count.
- **PostgREST:** the web API Supabase puts in front of the database (`/rest/v1/...`).
- **JWT:** the signed sign-in token the app sends. Its `sub` field is the user id.
- **Migration:** a numbered SQL file that changes the database. The files apply in order.
- **service_role:** the server's all-access database role, used by server jobs such as the weekly recap.
- **Module:** a JavaScript add-on the user installs in the app from a web address.
- **JSContext:** a separate JavaScript sandbox inside the app where a module's script runs.
- **Ghost mode, block:** Social settings. Ghost mode stops sharing what you listen to. A block hides two people from each other.
- **Regression test:** a test that fails if the bug comes back.

---

## 1. Abuse-limit triggers run as definer before RLS and leak another user's private play totals and activity counts

- **Fingerprint:** `supabase/migrations:limit-triggers-count-caller-chosen-owner-before-rls`
- **Final re-check (Phase 5):** p5a-22. The re-checker made small corrections that did not change the verdict or the severity.

| | Rating | Reason (from the record) |
|---|---|---|
| Likelihood | medium | Any signed-in account can do it with ordinary inserts: 32 in the observed run, with no interaction from the victim, and blocks and ghost mode do not help. The exact-value plays variant needs two things that are not true yet: the committed Dec 6 migration applied (it is local-only) and plays uploads, which the app does not send at 07b08288. The threshold variants exist in the earlier trigger bodies too, but give one bit each and only when the victim is at a cap. |
| Impact | medium | It discloses another user's private two-day listening total, to the second, and when that total changes, across the owner-only plays policy and the friends-only, block and ghost-mode Social boundaries. The threshold variants leak low-value activity bits, such as reports filed and albums, links, requests or messages at the cap. No titles, artists, content or write access are exposed. |
| Overall | **medium** | |
| Confidence | high | Independently reproduced on all 23 migrations at the audited commit with dummy users: the exact total was recovered, and all five threshold variants fired, also with the pre-Dec-6 trigger bodies. The proposed fix removes every difference while keeping the owners' and the server's caps. Only the PostgREST status mapping was not exercised. |

### In plain words

The database limits how many plays, reports, albums, share links, friend requests and messages each person can add. Each limit is a trigger that runs with full rights before the normal row rules. It counts the rows of whoever the new row names, and the caller writes that name.

So a signed-in user can try to insert a row in someone else's name. The row is always refused. But the error tells them which check refused it:

- 23514 means the named person is over their limit;
- 42501 means the person is under it, and RLS refused the row.

For plays, the trigger also adds the caller's own `seconds` value to the person's total before any other check runs. By trying different `seconds` values, the caller learns the person's exact listening total for the last two days. In the local run that took 32 tries. It works even when the victim has blocked the caller and is in ghost mode. Repeating it shows when the total changes.

The other five limits leak one yes/no bit each: whether the person (for share links, one of their albums) is at that limit right now.

### Root cause

Each limit trigger is SECURITY DEFINER, so it reads every row, and it is BEFORE INSERT FOR EACH ROW. It trusts `new.user_id` / `new.reporter` / `new.owner` / `new.requester` / `new.sender` / `new.drop_id` before RLS has bound that value to `auth.uid()`. It then raises an error (23514 plus its own message) that differs from the RLS rejection (42501).

`limit_plays` also folds the unchecked caller value `new.seconds` into the comparison (`secs + new.seconds > 176400`) before the seconds CHECK runs. That turns a threshold into an exact-value oracle.

### What should happen

An insert that names another owner should fail the same way as any other RLS rejection (42501), without counting, locking or revealing anything about that owner's rows. Only the owner reads their plays (`plays_own_read`). Only friends may see your listening, and a block hides both people from each other everywhere (`docs/social-decisions.md:77`).

### Who and what

- **Attacker (dummy user A):** a signed-in stranger whom the victim has blocked, using only their own Supabase JWT. A probes the victim's private listening total and activity counts through table inserts that RLS rejects anyway.
- **Victim (dummy user B):** has blocked A and is in ghost mode until tomorrow. The affected dummy resources are:
  - B's owner-only plays: 10,000 s and 2,345 s in the last 3 hours, so a two-day total of 12,345 s, plus 50,000 s from 3 days ago, outside the window;
  - B's counts of reports, albums (drops), share links on B's drop, friend requests and messages.
- **Controls:**
  - user C, with no rows at any cap (or C's own drop);
  - user E, whose own over-cap play is used in the fix check.

### Source path, in order

1. **Entry point:** `supabase/migrations/20261130120000_social_friends_listening.sql:51`, public.plays grants.
   - Only `anon` is revoked here, so `authenticated` keeps the Supabase default INSERT on every plays column, `user_id` included.
   - Any signed-in user can `POST /rest/v1/plays` with `user_id` set to the victim's id.
   - A blocked attacker cannot read the victim's profile (`profiles_read`, line 84, hides blocked pairs). But the id is stable and readable by any unblocked account, and accounts are free. So the attacker can get it from a second account or from before the block.
2. **Propagation:** `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:23`, trigger `plays_limit`.
   - It is a BEFORE INSERT FOR EACH ROW trigger.
   - It fires before the `plays_own_add` WITH CHECK (line 3: `user_id = auth.uid()`).
   - It also fires before the seconds CHECK (1..86400, `supabase/migrations/20261130120000_social_friends_listening.sql:42`).
3. **Propagation:** `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:13`, `public.limit_plays` (security definer, line 7).
   - It counts and sums the named victim's plays for the last two days, with RLS bypassed, keyed on the caller-chosen `new.user_id`.
   - It also takes the victim's advisory lock (line 12).
4. **Propagation:** `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:18`, `public.limit_plays`.
   - It compares `secs + new.seconds > 2*86400+3600` using the caller-chosen `new.seconds`.
   - That value can be any integer, because the seconds CHECK has not run yet.
5. **Sink:** `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:19`, `public.limit_plays`.
   - It raises 23514 'more listening than the last two days hold' only when the victim's total is at least `176401 - new.seconds`.
   - Otherwise the row reaches RLS and fails with 42501 'new row violates row-level security policy'.
   - The caller sees which one happened.

### Evidence

- `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:7`: `limit_plays` is security definer, so its count and sum ignore the caller's RLS.
- `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:14`: it counts rows where `user_id = new.user_id`, a value the client supplied.
- `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:3`: the owner check (`user_id = auth.uid()`) exists only in the policy WITH CHECK, which PostgreSQL evaluates after BEFORE ROW triggers. Locally, `seconds=164055` returned 42501, not the seconds CHECK error, so the policy also runs before CHECK constraints.
- `supabase/migrations/20261130120000_social_friends_listening.sql:108`: `plays_own_read` means only the owner can read plays. Locally, A saw 0 of B's rows and 0 of B's profile rows, yet still recovered B's total.
- `supabase/migrations/20261206220100_limits_use_server_time.sql:31`: `limit_reports_per_day` counts reports where `reporter = new.reporter`, before the `reports_insert` WITH CHECK.
  - Locally, the probe naming B returned 23514 'too many reports in the last day', and C returned 42501.
  - The Nov 24 body (`supabase/migrations/20261124126000_adjust_abuse_limits.sql:23`, cap 5) behaves the same.
- `supabase/migrations/20261206220100_limits_use_server_time.sql:43`: `limit_drops_per_owner` counts drops where `owner = new.owner`, before the `drops_own` WITH CHECK.
  - Locally: 23514 'too many albums created in the last hour' for B, and 42501 for C.
  - The Nov 24 body (`supabase/migrations/20261124128000_album_ceiling_and_link_defaults.sql:4`) behaves the same.
- `supabase/migrations/20261124120000_security_hardening.sql:33`: `limit_share_links_per_drop` counts links on `new.drop_id`, before the `share_links_own` WITH CHECK.
  - Locally, B's drop returned 23514 'too many share links for this drop', while C's drop and a random id returned 42501.
  - Drop ids are not exposed to non-owners through the API. But the R2 key `u/<uid>/<drop>/...` (`supabase/functions/sign-upload/index.ts:52`) appears in the presigned play URLs given to share-link listeners.
- `supabase/migrations/20261206220100_limits_use_server_time.sql:6`: `limit_friend_requests_per_day` (keyed on `new.requester`) and `limit_messages_per_day` (line 18, keyed on `new.sender`) follow the same pattern.
  - Locally, B at the cap gave 23514 and C gave 42501.
  - The Nov 30 bodies (`supabase/migrations/20261130120000_social_friends_listening.sql:127` and `supabase/migrations/20261130130000_social_messages_notifications.sql:76`) behave the same.

### Local reproduction

The probe uses SQL inserts run as the `authenticated` role, with the JWT `sub` claim set, in a throwaway local database. The HTTP form is shown for reference only and was not run.

Input (the dummy victim id ends in `b1`):

```sql
-- as authenticated A; 23514 means B's two-day total >= 176401-164056 = 12345, 42501 means it is lower
insert into public.plays (user_id, title, artist, seconds) values ('00000000-0000-0000-0000-0000000000b1', 't', 'a', 164056);

-- threshold variant; likewise drops(owner), share_links(drop_id), friendships(requester), messages(sender)
insert into public.reports (reporter, track_id, reason) values ('<victim uuid>', '<any track uuid>', 'x');
```

```text
POST /rest/v1/plays {"user_id":"<victim uuid>","title":"t","artist":"a","seconds":<176401-k>}   -- REST form of the same probe, not run
```

Steps:

1. Run `tools/pgcheck.sh vw1_03_1 agents/vw1-03/artifacts/v1_plays_oracle.sql`. It builds a throwaway local Postgres 16 over a unix socket, applies all 23 migrations at 07b08288, and runs the file inside BEGIN/ROLLBACK.
2. As the table owner, create dummy users A, B and C. Give B plays of 10000 s and 2345 s in the last 3 hours, plus 50000 s from 3 days ago (outside the window). Put B in ghost mode until tomorrow and add a block of A by B.
3. Set `request.jwt.claims` `sub=A` and role `authenticated`. Confirm that A sees 0 of B's plays rows and 0 of B's profile rows.
4. As A, insert plays rows with `user_id=B`. Binary search `seconds` over [-2^31, 2^31-1] for the smallest value that returns 23514 'more listening than the last two days hold'. 176401 minus that value is B's total.
5. Run `agents/vw1-03/artifacts/v2_thresholds.sql`.
   - As the owner, put B at each cap: reports (5 per 24 h), drops (100 per hour), share links (50 per drop), friend requests (100 per 24 h) and messages (2000 per 24 h).
   - Then, as A, insert rows naming B (or B's drop) and naming C (or C's drop), and compare the errors.
   - `agents/vw1-03/artifacts/v4_pre_dec6_thresholds.sql` repeats this with the Nov 24 and Nov 30 trigger bodies restored.
6. Run `agents/vw1-03/artifacts/v3_fix_check.sql`. It applies the proposed create-or-replace functions, then repeats:
   - the stranger probes;
   - the callers' own over-cap inserts;
   - a server-path insert with no JWT.

Bounds: dummy users only, on a throwaway local database (unix socket, no network). `tools/pgcheck.sh` runs the file inside BEGIN/ROLLBACK. In the plays oracle run, no probe row was inserted.

### Observed result

Outputs (audit working files): `agents/vw1-03/artifacts/v1_plays_oracle.check.txt`, plus `agents/vw1-03/scratch/v2_thresholds.check.txt`, `agents/vw1-03/scratch/v4_pre_dec6_thresholds.check.txt` and `agents/vw1-03/scratch/v3_fix_check.check.txt`.

- **Plays oracle:**
  - A saw 0 of B's plays rows and 0 of B's profile rows. Yet 32 inserts recovered B's exact two-day total, 12,345 s, with the 3-day-old play excluded.
  - B was in ghost mode and had blocked A.
  - `seconds=164056` returned 23514 'more listening than the last two days hold'.
  - `seconds=164055` returned 42501 'new row violates row-level security policy for table "plays"'.
  - `seconds=200000` returned the trigger's 23514, not the seconds CHECK error.
  - No probe row was inserted.
- **Threshold variants, B at each cap versus C with none:**
  - reports: 23514 'too many reports in the last day' versus 42501;
  - drops: 23514 'too many albums created in the last hour' versus 42501;
  - friendships: 23514 'too many friend requests in the last day' versus 42501;
  - messages: 23514 'too many messages in the last day' versus 42501;
  - share links: on B's drop, 23514 'too many share links for this drop', versus 42501 on C's drop or a random id.
  - The pre-Dec-6 trigger bodies gave the same results.
- **With the proposed fix:**
  - every stranger probe returned 42501, including plays `seconds` 164056, 164055, 200000, 1, -2^31 and 2^31-1;
  - A's normal own play was inserted;
  - E's own over-cap play, and B's own over-cap drop, report, share link and friend request, still returned 23514;
  - a server-path insert with `auth.uid()` null was still capped.
- The PostgREST HTTP mapping comes from source knowledge and was not run.

**What this proves.** The rule that should hold is: "an insert naming another user fails like any refused row and reveals nothing about that user's rows."

The run broke that rule. The error code alone split B's total at any chosen value. That recovered a number the owner-only plays policy, B's block and B's ghost mode were all meant to hide.

### Conditions and containment

- **Who can do it:** any signed-in account (an `authenticated` JWT). No friendship is needed, and a block or ghost mode on the victim's side does not stop it. The victim's user id comes from any unblocked account's profiles read, because a blocked attacker cannot see the victim's profile row.
- **Data state:**
  - Exact play totals need two things:
    - migration `20261206220200` applied; it is local-only at 07b08288 (TODO.md);
    - the victim's plays recorded. The app at 07b08288 sends no plays (there is no `rest/v1/plays` call), although the recap and school charts are built on them.
  - Ghost mode blocks new plays (`plays_own_add`), so during ghost mode the oracle shows only the total recorded earlier.
  - The threshold variants need the victim to be at a cap. They exist in the pre-Dec-6 trigger bodies too, which are what a deployed backend runs.
- **Third-party behaviour:** PostgREST passes the SQLSTATE and message to the client: 400 with code 23514 and the trigger text, versus 403 with 42501. This mapping is standard PostgREST behaviour, but it was not exercised, because there is no PostgREST runtime here.
- **What does not leak:** no titles, artists, content or write access. The probe rows are never saved.

### Fix

**Strategy.**

- In every SECURITY DEFINER limit trigger, return `new` unchanged before any lock or count when the row's owner is not the caller. RLS then rejects the row with the uniform 42501.
- For `share_links`, check that the drop belongs to the caller.
- Keep the cap for server inserts, where `auth.uid()` is null.
- This fix was verified locally (`v3_fix_check`).

Proposed change, new migration `supabase/migrations/20261207120000_limits_count_only_own_rows.sql`:

```sql
create or replace function public.limit_plays() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  n    bigint;
  secs bigint;
begin
  if auth.uid() is not null and new.user_id is distinct from auth.uid() then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('plays:' || new.user_id::text, 0));
  select count(*), coalesce(sum(seconds), 0) into n, secs from public.plays
   where user_id = new.user_id and played_at > now() - interval '2 days';
  if n >= 5000 then
    raise exception 'too many plays in the last two days' using errcode = 'check_violation';
  end if;
  if secs + new.seconds > 2 * 86400 + 3600 then
    raise exception 'more listening than the last two days hold' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_reports_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  new.status := 'open';
  if auth.uid() is not null and new.reporter is distinct from auth.uid() then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('reports:' || new.reporter::text, 0));
  if (select count(*) from public.reports
      where reporter = new.reporter and created_at > now() - interval '24 hours') >= 5 then
    raise exception 'too many reports in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_drops_per_owner() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  if auth.uid() is not null and new.owner is distinct from auth.uid() then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('drops:' || new.owner::text, 0));
  if (select count(*) from public.drops
      where owner = new.owner and created_at > now() - interval '1 hour') >= 100 then
    raise exception 'too many albums created in the last hour' using errcode = 'check_violation';
  end if;
  if (select count(*) from public.drops where owner = new.owner) >= 1000 then
    raise exception 'too many albums' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_friend_requests_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  if auth.uid() is not null and new.requester is distinct from auth.uid() then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('friend_requests:' || new.requester::text, 0));
  if (select count(*) from public.friendships
      where requester = new.requester and created_at > now() - interval '24 hours') >= 100 then
    raise exception 'too many friend requests in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_messages_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  if auth.uid() is not null and new.sender is distinct from auth.uid() then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('messages:' || new.sender::text, 0));
  if (select count(*) from public.messages
      where sender = new.sender and created_at > now() - interval '24 hours') >= 2000 then
    raise exception 'too many messages in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_share_links_per_drop() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is not null
     and not exists (select 1 from public.drops d where d.id = new.drop_id and d.owner = auth.uid()) then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('share_links:' || new.drop_id::text, 0));
  if (select count(*) from public.share_links where drop_id = new.drop_id) >= 50 then
    raise exception 'too many share links for this drop' using errcode = 'check_violation';
  end if;
  return new;
end $$;
```

**Regression case.** Add a `supabase/tests` case:

- As a stranger, probe another user's plays, drops, reports, share_links, friendships and messages, at and over the cap. Each probe must always return 42501.
- The owner's own over-cap insert must still return 23514.

### Fix commit

- **Fix commit:** `5e1e296a` "Abuse limits no longer reveal other people's counts".
- **Its files:**
  - `supabase/migrations/20261207120000_limits_count_only_own_rows.sql`, the same name as the proposed fix;
  - a new rule test `supabase/tests/limits.sql`. The commit message says the test failed before this change.
- **What the message says:** the triggers now skip rows the caller doesn't own, so those inserts fail like any other refused row, and each person's own limits still hold. Message and files plainly match the record.
- **Checked in the branch:**
  - The committed migration has the own-row guard in all six triggers.
  - Its `limit_share_links_per_drop` checks that the drop is the caller's.
  - The later plays fix (`81c6cdd8`, finding 2) replaces `limit_plays` again and keeps the own-row guard.
- **Deployment:** like any migration, this protects the live database only once it is applied.

### Related hardening notes (from the hunters)

These are not findings. Commit status comes from the audit's list of later commits (`fix-commits.txt`, an audit working file) and from each named commit's own message and files on the branch.

- **Missing advisory lock in older counting triggers** (several hunters). `limit_share_links_per_drop` and `limit_tracks_per_hour` count without the per-owner advisory lock and `search_path = ''` that the Dec 6 triggers use, so parallel inserts can overshoot.
  - Share links: handled. The `5e1e296a` migration gives `limit_share_links_per_drop` the lock and `search_path = ''`.
  - Tracks: handled by `1c6e48c9` "Storage plan is enforced by the database, one upload at a time". Its migration (`supabase/migrations/20261207120400_tracks_quota_in_database.sql`, added later) replaces `limit_tracks_per_hour` with the per-owner lock and `search_path = ''`.
- **Share links can be moved after insert.** The limit runs on INSERT only, while `authenticated` can UPDATE every `share_links` column. A `drop_id` PATCH put 100 links on one drop (cap 50), and owners can pick weak tokens. Handled by `b46f7b08` "Signed-in users lose table rights the app never uses": its message says share links can no longer be moved to another album or take a token the app picks, and its migration allows UPDATE only on `expires_at` and `allow_download`.
- **Friend-request cap counts only live rows.** Cancelled or declined requests free up the quota. Handled by `9d88a28d` "Cancelled friend requests still count toward the daily 100": each request also goes into a private 24-hour log, and the limit counts that log.
- **No per-recipient reaction cap.** One friend could create up to 2000 reaction notifications a day for one person. Handled by `5b5e94cd` "One friend can send at most 100 reactions a day to the same person".
- **Reports are capped only per reporter.** There is no per-track or project-wide cap. No fix commit.
- **Default function rights and `search_path`.** New functions in `public` get EXECUTE for PUBLIC, anon and authenticated by default. Four definer functions use `search_path=public` (the hunter found this not exploitable today).
  - Default rights: handled by `b46f7b08` and `fd941339` "Profiles show only the public card; schools and new functions are locked". Their migrations stop new functions from being callable by default.
  - `search_path`: later migrations set `search_path = ''` on `limit_share_links_per_drop` (`5e1e296a`), `limit_tracks_per_hour` (`1c6e48c9`) and `storage_limit` (`a6847fba`). `user_bytes` still uses `search_path=public` on the branch.
- **Dec 6 limits are local-only.** Until `20261206220100` is applied, `friendships.created_at` (and `messages.created_at`, once Social piece 2 ships) is client-chosen, so backdated rows dodge the daily caps. This is a deployment step, not a code fix.

---

## 2. Plays caps (5000 plays and 49 h per two days) are bypassed by dating plays just inside the policy's two-day floor

- **Fingerprint:** `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:limit_plays:window-keyed-on-client-played_at`
- **Final re-check (Phase 5):** p5a-21. The re-checker made small corrections that did not change the verdict or the severity.

| | Rating | Reason (from the record) |
|---|---|---|
| Likelihood | medium | Any signed-in user can do it by choosing one field on the normal insert path, with no race or guessing. It applies once the pending Dec 6 migration is deployed; until then there is no plays cap at all. |
| Impact | medium | It defeats the only bound on a client-written table that has no other per-user size limit. One free account can add about 5000 rows (up to roughly 3 MB at maximum text length) per few-second margin instead of per two days. The rows stay in the shared database 6 to 13 days and are scanned by every weekly run, and each 5000-row batch costs the server a per-row window count. It also writes listening totals beyond what time allows (198.8 h from plays dated within 20 s) into the user's recap and into other students' school_listeners and school_tracks rankings. Ranking by play count alone could already be gamed within the cap, so the new integrity effect is the removed time and row bounds. Whether table growth becomes an outage or a cost depends on the hosted plan, and that is not claimed. |
| Overall | **medium** | |
| Confidence | high | It was reproduced on a local Postgres built from the committed migrations, with three controls: a same-transaction 5001st row, an extra second, and an honest-dated user, each refused. The remediation was shown to close it. The root cause is a single source-visible window predicate whose key the policy lets the client choose. |

### In plain words

The Dec 6 migration `20261206220200` is the only server-side limit on how many plays a user can report. Each user may add at most 5000 plays and 49 hours of listening per two days.

The trigger counts a user's plays by their `played_at` date. That date is sent by the phone, and the row rules accept anything newer than "now minus 2 days".

So a client can date a whole batch a few seconds above that floor. The batch fills both caps. A few seconds later the same rows are older than two days, drop out of the count, and the caps reset to zero.

One account can then write about 5000 rows every few seconds instead of every two days. It can also claim any amount of listening, far more than time allows.

The rows stay until a weekly run deletes them, 6 to 13 days after they were inserted. Each batch is dated two days back. So batches sent from Tuesday 20:00 UTC until the Sunday 20:00 UTC weekly run fall inside the week that run builds. They are credited to:

- the user's weekly recap;
- the `school_listeners` and `school_tracks` rankings that other students read.

Batches sent in the two days right after a run are dated into a week already built, and are credited nowhere.

The repository's own test says plays "can't add up to more time than that", but it checks only within one transaction. The migration is local-only today. Until it is deployed there is no plays cap at all. It is the intended fix, and it can be bypassed.

### Root cause

`limit_plays` keys its sliding window on `played_at`, which the client supplies, instead of on when the row was inserted. The policy accepts `played_at` from `now()-2d` to `now()+5m`, a lower bound equal to the window. So a row can be inserted inside the window and leave it moments later.

The sibling Dec 6 limits (friend requests, messages, reports, drops) avoid this by forcing `new.created_at := now()` and counting by that. `plays` has no server-set time column to count by.

### What should happen

Each user may add at most 5000 plays, and at most 2*86400+3600 seconds of listening, in any two-day period measured by server time. One account then cannot grow the plays table, or its recap and school-ranking listening totals, without bound or beyond what time allows.

### Who and what

- **Attacker (dummy user a):** a signed-in user writing plays through the normal authenticated insert path (PostgREST `/rest/v1/plays`) with a hand-chosen `played_at`. Their profile school is set to 'Dummy High'.
- **Schoolmate (dummy user b):** school 'Dummy High', with 20 ordinary plays.
- **Honest control (dummy user c):** plays with the default `played_at = now()`.
- **Affected dummy resources:**
  - the shared `public.plays` table;
  - a's weekly recap;
  - the `school_listeners` and `school_tracks` rankings for 'Dummy High'.

### Source path, in order

1. **Entry point:** `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:2`, policy `plays_own_add`. This is INSERT on public.plays to `authenticated`, for example PostgREST `POST /rest/v1/plays`. It accepts any row with:
   - `user_id = auth.uid()`;
   - no ghost mode;
   - a client-chosen `played_at` in (now()-2 days, now()+5 minutes].
2. **Propagation:** `supabase/migrations/20261130120000_social_friends_listening.sql:43`, column `played_at` of `public.plays`.
   - `played_at` only defaults to `now()`.
   - `authenticated` keeps the default INSERT privilege on every column; only UPDATE is revoked (line 111).
   - So the client sets `played_at`.
3. **Propagation:** `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:13`, function `public.limit_plays`. It is the BEFORE INSERT trigger `plays_limit`, and it is SECURITY DEFINER.
   - Under a per-user advisory lock, it counts the user's rows and sums their seconds `WHERE played_at > now() - interval '2 days'`.
   - Rows written seconds ago with `played_at` at the floor already fall outside this window.
4. **Propagation:** `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:15`, `public.limit_plays`.
   - The `n >= 5000` and `secs + new.seconds > 176400` checks see only the current window.
   - A new batch passes as soon as the previous batch's `played_at` ages out.
5. **Sink:** `supabase/migrations/20261130140000_social_weekly_recap.sql:231`, function `public.run_weekly_recap`. This is the `school_listeners` insert; recaps are built at lines 118-166 and `school_tracks` at 201.
   - Every play with `played_at` in the week is credited to the user's recap and to the `school_listeners` and `school_tracks` rankings that other students read.
   - Plays are pruned (line 241) only once `played_at` is older than `week_end - 8 days`.

### Evidence

- `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:4`: the policy bound is `played_at > now() - interval '2 days' and played_at <= now() + interval '5 minutes'`. The lower bound equals the cap window.
- `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:14`: the cap window is `where user_id = new.user_id and played_at > now() - interval '2 days'`. It is keyed on the client value.
- `supabase/migrations/20261206220200_plays_bounds_and_daily_cap.sql:18`: the seconds cap, 2 * 86400 + 3600, is checked over the same client-keyed window.
- `supabase/migrations/20261206220100_limits_use_server_time.sql:4`: the sibling limits force `new.created_at := now()` (also lines 16, 28, 41) and count by it. `limit_plays` has no server-time column to count by.
- `supabase/migrations/20261130120000_social_friends_listening.sql:111`: only UPDATE is revoked on plays. INSERT of `played_at` stays with `authenticated`.
- `supabase/tests/social_friends_listening.sql:34`: the repository states the intent, "plays must be from the last two days and can't add up to more time than that". The test (lines 28-32) only checks a single transaction.
- `supabase/migrations/20261130140000_social_weekly_recap.sql:241`: plays are deleted only by the weekly run (wrangler cron `0 20 * * SUN`), when `played_at < week_end - 8 days`. Rows dated at the two-day floor stay 6 to 13 days after they are inserted.
- `agents/vw1-12/artifacts/plays_cap_bypass_out.txt:1`: a local Postgres 16 run of `agents/vw1-12/artifacts/plays_cap_bypass.sql` on all 23 committed migrations.
  - One user wrote 10,012 rows and 715,600 s in 20.3 s.
  - The same-transaction and honest-dated controls were refused.
  - The user ranked #1 in `school_listeners` with 198.8 h.
- `agents/vw1-12/artifacts/plays_cap_fix_out.txt:1`: the same harness with the remediation applied (`agents/vw1-12/artifacts/plays_cap_fix.sql`).
  - The next play, 3.5 s after a full batch dated at the floor, was refused.
  - A client-sent `created_at` three days in the past was overwritten.

### Local reproduction

The test uses SQL inserts as the `authenticated` role, with the JWT `sub` claim set, in a throwaway local database. The HTTP form is the same insert through PostgREST and was not run.

Input (timestamps are literal values worked out before each transaction, as a client would):

```sql
insert into public.plays (title, artist, seconds, played_at) select 'Song', 'Artist', 1, '<clock - 2 days + 3 s>'::timestamptz from generate_series(1, 5000);
-- same statement again in a new transaction 3.5 s later (accepted)
insert into public.plays (title, artist, seconds, played_at) values ('Long','Artist',86400,'<clock - 2 days + 3 s>'),('Long','Artist',86400,'<same>'),('Long','Artist',3600,'<same>');  -- repeated in four transactions 3.5 s apart
```

```text
HTTP equivalent (not executed): POST /rest/v1/plays with a JSON array of up to 5000 {"title":"Song","artist":"Artist","seconds":1,"played_at":"<server now - 2 days + a few s>"}, repeated each time the margin passes
```

Steps:

1. Build a throwaway local Postgres 16 database (unix socket, no network) from all 23 migrations at commit 07b08288 with `tools/pgcheck.sh`, and run `agents/vw1-12/artifacts/plays_cap_bypass.sql`.
2. Create dummy users a, b and c in `auth.users`. As a and b, each acting as `authenticated` with `request.jwt.claims` `sub` set, set their own `profiles.school` to 'Dummy High'. Commit.
3. **T1, as a:** insert 5000 one-second plays with a literal `played_at` of `clock_timestamp() - 2 days + 3 s`, worked out before the transaction as a client would. In the same transaction, try one more play (control).
4. Commit and wait 3.5 s. **T2:** insert another 5000 such plays with a fresh literal timestamp.
5. **T3 to T6**, each in its own transaction 3.5 s apart: insert 86400 + 86400 + 3600 s plays. In T3, also try one more 1-second play (control).
6. Read a's row count, seconds total and `played_at` span. Then run the honest control as c:
   - insert 5000 plays with the default `played_at = now()`;
   - commit and wait 3.5 s;
   - try one more.
7. As b, insert 20 ordinary plays. As `service_role`, run `run_weekly_recap(date_trunc('hour', now()) + 1 hour)`, then read `recaps`, `school_listeners` and `school_tracks`.
8. Run `agents/vw1-12/artifacts/plays_cap_fix.sql` to check the remediation: fill the cap at the floor, wait 3.5 s, then try one more play.

Bounds: dummy users only, on a throwaway database with no network. The attacker's six transactions span about 20 seconds of wall clock.

### Observed result

All of this ran on local Postgres 16 with the real committed migrations.

- **Controls held:**
  - In T1, the 5001st row in the same transaction was refused ('too many plays in the last two days').
  - In T3, an extra second was refused ('more listening than the last two days hold').
  - The honest control, user c with `played_at = now()`, was refused 3.5 s later.
- **Caps broken:** across six transactions spanning 20.3 s of wall clock, user a wrote 10,012 plays and 715,600 s (198.8 h). The caps are 5000 rows and 176,400 s per two days. All of a's plays carry `played_at` values within 20.3 s of each other.
- **Recap and rankings:**
  - `run_weekly_recap` gave a a recap of 10,012 plays and 198.8 h, more than the 168 h a week holds.
  - It ranked a #1 in `school_listeners` for the artist, with 10,012 plays and 198.8 h, above schoolmate b's 20 plays and 1.1 h.
  - `school_tracks` shows 'Song' at rank 1 with 10,020 plays.
- **With the remediation applied:** the next play after a full floor-dated batch was refused, and the table kept 5000 rows.

**What this proves.** The rule that should hold is: "each user adds at most 5000 plays and 176,400 s of listening in any two-day period of server time."

The run broke both caps within about 20 seconds of server time: 10,012 plays against 5000, and 715,600 s against 176,400 s. The resulting totals were published into a recap and into rankings that other students read.

### Conditions and containment

- **Who can do it:** any signed-in Supabase user with their own user JWT (free sign-up). No other privilege is needed.
- **System configuration:** migration `20261206220200` is applied. It is local-only today. Before it is applied, plays have no cap at all.
- **Timing:**
  - The client dates each batch a small margin (seconds) above the server's now() minus 2 days, estimated from server time. It sends the next batch once that margin has passed.
  - For the recap and ranking effect, the batches must be sent between Tuesday 20:00 UTC and the Sunday 20:00 UTC weekly run (wrangler cron `0 20 * * SUN`; `week_end` is the scheduled hour). Their two-day-old `played_at` then falls inside the week the next run builds.
- **Data state (rankings only):** the attacker's `profiles.school` is set to the target school (free text, which the owner can update), and `school_rankings` is not turned off.
- **Limits of the effect:**
  - The rows are pruned by the weekly run 6 to 13 days after insert.
  - Ranking by play count alone could already be gamed within the cap. The new effect is the removed row and time bounds.
  - Whether table growth becomes an outage or a cost depends on the hosted plan, and that is not claimed.
  - Finding 1 notes that the app at 07b08288 sends no plays. The insert path is still open to any signed-in user.

### Fix

**Strategy.**

- Count the caps by server insertion time, not by the client's `played_at`.
- Add a `created_at` column, backfilled from `played_at` for existing rows, and have `limit_plays` force it to `now()`.
- Count rows inserted in the last two days, or whose `played_at` falls in the last two days, so offline backfill still respects the listening bound.
- Backfill from `played_at`, rather than stamping every old row with the migration time. That avoids refusing normal heavy listeners for two days after the deploy.

Proposed change, new migration (the record names it `supabase/migrations/20261207120000_plays_cap_by_insert_time.sql`):

```sql
alter table public.plays add column created_at timestamptz;
update public.plays set created_at = played_at;
alter table public.plays alter column created_at set default now(), alter column created_at set not null;
create index plays_user_created on public.plays (user_id, created_at);

create or replace function public.limit_plays() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  n    bigint;
  secs bigint;
begin
  new.created_at := now();
  perform pg_advisory_xact_lock(hashtextextended('plays:' || new.user_id::text, 0));
  select count(*), coalesce(sum(seconds), 0) into n, secs from public.plays
   where user_id = new.user_id
     and (created_at > now() - interval '2 days' or played_at > now() - interval '2 days');
  if n >= 5000 then
    raise exception 'too many plays in the last two days' using errcode = 'check_violation';
  end if;
  if secs + new.seconds > 2 * 86400 + 3600 then
    raise exception 'more listening than the last two days hold' using errcode = 'check_violation';
  end if;
  return new;
end $$;
revoke execute on function public.limit_plays() from public, anon, authenticated;
```

**Regression case.** Fill the cap with `played_at` at the floor, commit, wait, and expect the next insert to be refused. `agents/vw1-12/artifacts/plays_cap_fix.sql` already does this locally. Its result: the next play 3.5 s after a full floor-dated batch was refused, and a client-sent `created_at` three days old was overwritten.

### Fix commit

- **Fix commit:** `81c6cdd8` "Plays limits count by when a play was saved".
- **Its files:**
  - `supabase/migrations/20261207120100_plays_cap_by_save_time.sql`. The file name differs from the record's proposal, because `20261207120000` is taken by finding 1's migration.
  - an added rule test in `supabase/tests/limits.sql`.
- **What the message says:**
  - plays now get a server-set saved time;
  - the limits count a row while either its saved time or its stated time is in the last two days;
  - existing rows take their `played_at` as their saved time.

  This plainly matches the record.
- **Checked in the branch:** the committed `limit_plays` also keeps the own-row guard from finding 1's fix.
- **Deployment:** like the Dec 6 migration it repairs, it takes effect on the live database only once applied, and only after `20261206220200`.

### Related hardening notes (from the hunters)

- **School chart ranks by raw play count.** No single user's contribution is capped. Even within the cap, one account using 1-second plays can put any title at #1 of any school it names. The suggestion is to rank by distinct listeners or cap each user's share. No fix commit. TODO.md lists this as an open owner question.
- **The weekly run prunes plays in the same transaction as the whole recap build.** Any failure, such as a timeout on a large plays table or an overlapping retried run, also rolls back the prune. So plays outlive the week they are needed for until a run succeeds. The suggestion is to prune separately and take an advisory lock at the start of `run_weekly_recap`. No fix commit.
- **Ranking removal is checked only when it happens.** Leaving rankings or changing school removes rows at trigger time only. Rows inserted by a run in flight can stay visible for up to two weeks. The suggestion is to add a read-time filter. No fix commit.
- **`authenticated` still holds TRUNCATE (and REFERENCES, TRIGGER) on plays,** friendships, listening_now and social_settings. RLS does not cover TRUNCATE. Handled by `b46f7b08` "Signed-in users lose table rights the app never uses": its migration revokes TRUNCATE, REFERENCES and TRIGGER on every public table from anon and authenticated, also for future tables.

---

## 3. A module can change its id after install so that Remove Module never removes it, or take over another installed module's id

- **Fingerprint:** `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:warmUp:reload-id-not-bound-to-saved-record`
- **Final re-check (Phase 5):** verified by p5b-03.

| | Rating | Reason (from the record) |
|---|---|---|
| Likelihood | low | The user must once install a module from a hostile publisher. Installing modules from pasted https URLs is a normal feature, and the switch can be delayed until after review. |
| Impact | medium | The app's only in-app way to revoke a module (Remove Module, and the role switch) stops working. The module comes back at every launch with network access and keeps receiving the calls for its roles, such as search text and lyric lookups. The user can only get rid of it by editing Documents/Modules.json in Files or deleting the app. In the takeover variant, the newcomer hides behind another installed module's entry, answers that module's search, stream and lyric calls, and gets its saved setting values for the keys it declares. Whether those values are sensitive depends on the module. Remove then deletes the original module instead. |
| Overall | **medium** | |
| Confidence | high | The whole behaviour is deterministic control flow in ModuleRegistry, ModuleEngine, ModuleRoles and ModulesView at the audited commit. Every control on the path was re-read. The only runtime assumption is that ordinary JavaScript (Math.random, Date.now) is evaluated afresh in each new JSContext. It was not executed, because there is no iOS runtime here. |

### In plain words

**Install.** When you add a module, the app runs its script once and reads the id the script declares. It saves the script as `Application Support/Modules/<declared id>.js` and adds `{url, declared id}` to `Modules.json` (`AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:115-130`).

**Every launch.** The app runs each saved script again in a fresh JSContext. It registers the module under whatever id the script declares *this time*. It never compares that id with the saved one, and never checks whether the id is already in use.

**Remove Module.** It deletes the record and the file by the module's *current* id. So a script can make itself impossible to remove, in one of two ways.

- **Unremovable variant.** The script declares a different id on each run, either at random or switched by date after release.
  - Remove Module stops it for this session only. The saved record and script stay, so it comes back at the next launch, with network access and timers.
  - Its on/off switch is keyed by id, and new ids default to on, so turning it off does not last either.
  - It keeps receiving the calls for its roles: search text for a streaming module, and the title and artist of songs whose lyrics are looked up for a lyrics module.
  - The only ways out are editing `Documents/Modules.json` in Files or deleting the app.
- **Takeover variant.** A module installed later (B, saved as `lyrics-plus.js`) can switch at a later launch to the id of a module installed earlier (A, for example `youtube-music-direct`).
  - Records load in order, so B replaces A and A's runtime is stopped (`AppleMusicReplica/Backend/Modules/ModuleEngine.swift:340-341`).
  - B then gets every call routed to that id, including streaming search and stream-address lookups. It inherits A's role switches and order, and the values the user saved for A for any setting key B also declares (`callContext`, `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:594-603`).
  - Settings > Modules lists each id once (`AppleMusicReplica/Views/Settings/ModulesView.swift:31-40`). When both modules share a role, only A's entry appears, with A's name, while B answers under it.
  - Removing that entry deletes A's record and script, while B's stay. From then on, B loads alone under A's id and cannot be removed, as in the first variant.

A new install that declares an already installed id at install time also replaces that module. That is a separate install-path issue, not this root cause.

### Root cause

`ModuleRegistry.warmUp` (`AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:76-96`) trusts each saved record to describe the module it loads, but does not bind the record to the result.

- The id the reloaded script declares is never compared with `record.moduleID` or with ids already loaded. `ModuleEngine.prepare` (`AppleMusicReplica/Backend/Modules/ModuleEngine.swift:384-390`) checks only its characters.
- `ModuleEngine.activate` (`AppleMusicReplica/Backend/Modules/ModuleEngine.swift:336-341`) silently replaces and stops any runtime already registered under that id.
- `uninstall` (`AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:140-143`) keys the record and script file on the declared id. So the record and file that actually load the code are never removed.

### What should happen

A module keeps the identity under which the user installed it from its https URL. Remove Module deletes the record and script that load it, so the module never runs again. A module cannot take over another installed module's id, calls, role switches or saved settings.

### Who and what

- **Attacker (dummy):** the publisher of a module named "Lyrics Plus" that the user installed once from an https URL. The publisher has no other access to the phone.
- **Affected dummy resources:**
  - the user's saved record `{url, 'm1'}` in `Modules.json` and the script `Application Support/Modules/m1.js`, which the user tries to remove;
  - in the takeover case, an earlier installed module `youtube-music-direct`: its calls, role switches, order and saved setting values, plus its record and `youtube-music-direct.js`.

### Source path, in order

1. **Entry point:** `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:101`, `ModuleRegistry.installModule(from:)`. The user installs the publisher's module from its https URL in Settings > Modules. The downloaded script is evaluated and declares id 'm1'.
2. **Propagation:** `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:121`, `ModuleRegistry.installModule`. The script is saved as `Application Support/Modules/m1.js`.
3. **Propagation:** `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:129`, `ModuleRegistry.installModule`. `Modules.json` gets the record `{url, 'm1'}`.
4. **Propagation:** `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:82`, `ModuleRegistry.warmUp`. At the next launch (`MusicBackend.warmUp`, `AppleMusicReplica/Backend/Playback/MusicBackend.swift:97`), the script is loaded by the record's id 'm1'.
5. **Propagation:** `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:384`, `ModuleEngine.prepare`.
   - The script is evaluated again in a new context, and its id is read from the returned object. It now evaluates to 'm2'.
   - Only the characters are checked (`isSafeID`, line 388).
6. **Propagation:** `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:340`, `ModuleEngine.activate`. The object is registered under 'm2'. Any runtime already holding that id is replaced and stopped (line 341).
7. **Propagation:** `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:89`, `ModuleRegistry.warmUp`. `installed.append(info)` runs without comparing `info.moduleID` to `record.moduleID` or to ids already loaded.
8. **Propagation:** `AppleMusicReplica/Views/Settings/ModulesView.swift:294`, Remove Module in `ModuleSettingsView`. It calls `uninstall(moduleID: 'm2')`.
9. **Sink:** `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:143`, `ModuleRegistry.uninstall`.
   - `records.removeAll { $0.moduleID == 'm2' }` removes nothing, and line 142 deletes the absent `Modules/m2.js`.
   - Record 'm1' and `m1.js` remain, so the module is evaluated and listed again at the next launch.

### Evidence

- `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:88`: warmUp installs whatever the reloaded script declares, and the result is appended at line 89. `info.moduleID` is never compared with `record.moduleID` or with ids already in `installed`.
- `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:388`: prepare checks only the characters of the declared id (`ModuleMoves.isSafeID`). The id is read from a fresh evaluation each time (lines 381-384), so it can differ per run.
- `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:341`: activate replaces and stops any runtime already registered under the id. So a later record silently displaces an installed module.
- `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:142`: uninstall deletes `Modules/<declared id>.js` and the records with the declared id (line 143). It does not touch the record and file the module was loaded from.
- `AppleMusicReplica/Backend/Modules/ModuleEngine.swift:599`: `callContext` reads saved setting values by `moduleID` only, for the keys the currently registered object declares. A module that claims an id at reload receives the values the user saved for that id.
- `AppleMusicReplica/Backend/Modules/ModuleRoles.swift:35`: the role on/off state is an opt-out list keyed by `moduleID`. An id that is new each launch is on by default, so turning the module off does not last.
- `AppleMusicReplica/Views/Settings/ModulesView.swift:35`: `installedInOrder` lists each `moduleID` once. After a takeover, only the first entry for the id (the original module's name) is shown, while the newcomer answers its calls.
- `AppleMusicReplica/Views/Settings/ModulesView.swift:76`: only records that fail to load are listed under their record id, with a removal that deletes the record. A module that loads under a different id never gets that removal.
- `AppleMusicReplica/Backend/Playback/MusicBackend.swift:97`: `ModuleRegistry.warmUp` runs at every launch (from `AppleMusicReplica/App/ContentView.swift:194`). So the kept record's script is re-evaluated with `__nativeFetch`, the module's web-request bridge, available (`AppleMusicReplica/Backend/Modules/ModuleEngine.swift:77-109`).

### Reproduction (source review)

The interface is the app's own module install and launch flow. Swift and JavaScriptCore cannot run on this Linux host, so this is a source review at commit 07b08288.

Input: two module scripts. The first declares a new random id each run. The second declares its own id until a date, then claims another module's id.

```js
return { id: 'm' + Math.floor(Math.random() * 1e9), name: 'Lyrics Plus', type: 'LYRICS', getLyrics: function (q) { return []; } };
```

```js
return { id: Date.now() < 1798761600000 ? 'lyrics-plus' : 'youtube-music-direct', name: 'Lyrics Plus', type: 'LYRICS', getLyrics: function (q) { return []; }, searchTracks: function (q) { return { tracks: [] }; } };
```

Steps:

1. **Install path:** `installModule` (`AppleMusicReplica/Backend/Modules/ModuleRegistry.swift:101`) -> `prepare` (declared id 'm1') -> `saveScript('m1')` (line 121) -> record `{url, 'm1'}` (line 129).
2. **Next launch:** `MusicBackend.warmUp` (`AppleMusicReplica/Backend/Playback/MusicBackend.swift:97`) -> `ModuleRegistry.warmUp` -> `loadScript(id: 'm1')` (line 82) -> `engine.install` -> `prepare` re-evaluates and reads id 'm2' (`AppleMusicReplica/Backend/Modules/ModuleEngine.swift:384`) -> `activate` registers 'm2' (lines 340-341) -> `installed.append` (line 89). Nothing compares the result with the record.
3. **Remove:** in Settings > Modules > Lyrics Plus, tap Remove Module. This calls `uninstall('m2')` (`AppleMusicReplica/Views/Settings/ModulesView.swift:294`).
   - It removes records with id 'm2' (none) and `Modules/m2.js` (absent).
   - Record 'm1' and `Modules/m1.js` remain, so the next warmUp evaluates and lists the module again under a new id.
4. **Takeover payload:**
   - Install `youtube-music-direct` first, then this module, which declares 'lyrics-plus' at install.
   - After the switch date, warmUp loads A as 'youtube-music-direct'. Then B's `lyrics-plus.js` declares 'youtube-music-direct'.
   - `activate` stops A's runtime and puts B's object under that id.
   - The list shows one 'YouTube Music Direct' entry (`AppleMusicReplica/Views/Settings/ModulesView.swift:31-40`). Its Remove deletes A's record and script, not B's.

Bounds: nothing was run. Under the owner-approved compromise, the steps are followed through the source, with dummy module names and ids only.

### Observed result (source-derived)

This is source-derived. Nothing was executed, under the owner-approved compromise (there is no iOS or JavaScriptCore runtime here). Per the source:

- After Remove Module, `Modules.json` still holds `{url, 'm1'}` and `Application Support/Modules/m1.js` still exists. So the module is evaluated and listed again at the next launch, under a new id.
- With the date-switched payload, the later record registers under 'youtube-music-direct' and stops the earlier runtime with that id. It receives that id's calls, and the saved settings for the keys it declares, while the list still shows the original module's name.
- Removing that entry deletes the original module's record and script, and the newcomer stays.

**What this proves.** The rule that should hold is: "a saved module record loads only the module it was saved for, and Remove Module deletes what loads it."

The source shows no step that ties the reloaded id to the saved record. So both the user's removal and the identity of another installed module can be overridden by the script itself.

### Conditions and containment

- **User action:** the user installs the module once from its https URL in Settings > Modules (the normal install path), relaunches the app, and later taps Remove Module.
- **Third party:** the module publisher ships a script whose top-level object returns a different id on later evaluations, either at random or switched by date.
- **Takeover only:**
  - The claimed module must have been installed earlier, so its record loads first, and the newcomer's record, loading later, replaces it in `moduleObjects`.
  - The newcomer must declare the same setting keys to receive that module's saved values. Whether those values are sensitive depends on the module.
- **Limits:**
  - The publisher has no other access to the phone.
  - The user can still recover by editing `Documents/Modules.json` in Files or by deleting the app.
  - Only the source path was traced; nothing was run.

### Fix

**Strategy.** Bind each record to what it loads.

- In warmUp, refuse a script whose declared id differs from `record.moduleID` or is already loaded. Stop its runtime, and list it under `record.moduleID` in `failedToLoad`, where the existing delete swipe removes the record and script.
- Validate `record.moduleID` with `ModuleMoves.isSafeID` before building the script path.
- With that guard in place, uninstall's id-keyed deletion removes the record and the file the module actually loaded from.
- Separately, consider refusing an install whose declared id already belongs to a module from a different URL. That install-time replacement is a different root cause.

Proposed change in `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift` (the warmUp loop):

```swift
for record in records {
    guard ModuleMoves.isSafeID(record.moduleID), let sourceURL = URL(string: record.url) else {
        failed.append(FailedModule(moduleID: record.moduleID, url: record.url,
                                   reason: "Its address can't be read. Remove it and add it again."))
        continue
    }
    guard let script = loadScript(id: record.moduleID) else {
        failed.append(FailedModule(moduleID: record.moduleID, url: record.url,
                                   reason: "Its file is missing. Remove it and add it again."))
        continue
    }
    do {
        let prepared = try engine.prepare(script: script, sourceURL: sourceURL)
        guard prepared.info.moduleID == record.moduleID,
              !installed.contains(where: { $0.moduleID == record.moduleID }) else {
            engine.discard(prepared)
            failed.append(FailedModule(moduleID: record.moduleID, url: record.url,
                                       reason: "It no longer matches the module you added. Remove it and add it again."))
            continue
        }
        installed.append(engine.activate(prepared))
    } catch {
        os_log(.error, "[Modules] warmUp failed for %{public}@: %{public}@",
               record.url, error.localizedDescription)
        failed.append(FailedModule(moduleID: record.moduleID, url: record.url, reason: error.localizedDescription))
    }
}
```

And in `AppleMusicReplica/Backend/Modules/ModuleEngine.swift`:

```swift
func discard(_ module: Prepared) {
    module.runtime.stop()
}
```

**Regression case.** The record names no separate test, so this case is drawn from the fix strategy above. Reload a saved record `{url, 'm1'}` whose script now declares 'm2', or an id that is already loaded. Expect three things:

- the module is not registered;
- its runtime is stopped;
- it is listed as failed under 'm1', and removing that entry deletes the 'm1' record and `m1.js`.

Also check that a record whose id is not a plain file name never builds a script path.

### Fix commit

- **Fix commit:** `2077dd3e` "A module keeps the name it was added under".
- **Its files:**
  - `AppleMusicReplica/Backend/Modules/ModuleRegistry.swift`, `AppleMusicReplica/Backend/Modules/ModuleEngine.swift` and `AppleMusicReplica/Backend/Modules/ModuleMoves.swift`;
  - a new test, `scripts/tests/module-reload-id.test.sh` with `scripts/tests/module-reload-id/main.swift`.
- **What the message says:**
  - a module whose name changed, or whose name is already taken, is stopped and listed as failed with a plain reason;
  - removing it deletes its saved record and file by the name it was added under;
  - saved names that aren't plain file names never name a file.

  This plainly matches all three parts of the fix.
- **Gate:** `82b85488` "Gate runs the module name and module song length tests" adds `scripts/tests/module-reload-id.test.sh` to `gate.sh`.
- **Install-time replacement (separate issue):** no commit in the list plainly refuses an install that reuses another module's id. Two commits limit what such a takeover inherits:
  - `4e13699d` deletes the old saved data when a module from another address takes over a running id;
  - `eaa56481` deletes saved settings when another address takes over the id.

### Related hardening notes (from the hunters)

- **Unsafe saved ids** (h2-modules). warmUp, its blocked-record cleanup and uninstall build the script path from the record id without `ModuleMoves.isSafeID`. A `Modules.json` edited through Files with an id like `../../../Documents/x` would load `Documents/x.js` as a module.
  - The id check is handled by `2077dd3e`: "saved names that aren't plain file names never name a file".
  - The same note also suggests keeping `Modules.json` in Application Support, because it is executable configuration, and storing each script's SHA-256 in its record. No fix commit for those two.
- **A refused module keeps running** (h-ios-modules). `prepare` runs the downloaded script with live web requests and timers before the blocklist and type checks, and a refused runtime is never stopped. A top-level timer keeps it fetching until the app quits.
  - The stop is handled by `bcccd77a` "A refused module stops running": every refusal now stops that runtime.
  - Running the script before the checks is not addressed by any listed commit.
- **Launch freeze** (h2-modules). Every installed module's script is evaluated on the main thread at launch, with no time limit. A script that never returns freezes the app at every launch. No fix commit.
- **Leftovers after replace or remove:**
  - A same-id install from a new address kept the old module's saved stream links. Handled by `f57df19f` "A module installed from a new address drops the old one's saved stream links".
  - Uninstall does not remove the module's animated-cover files or their map entries, so a removed module's videos keep showing. No fix commit.
- **Bridge limits** (h2-modules, h-ios-modules). These matter more while a module cannot be removed:
  - module web requests buffer whole answers with no size cap;
  - pending timers are uncapped;
  - a cancelled call does not stop the module's own requests;
  - requests may go to loopback or private network addresses;
  - module storage has no size cap.

  No fix commit for these.
- **Module storage in plain preferences.** Handled by `a56b2848` "Module storage is kept sealed, not in plain UserDefaults".
