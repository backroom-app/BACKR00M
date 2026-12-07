do $$
declare
  confirmed uuid := gen_random_uuid();
  unconfirmed uuid := gen_random_uuid();
  free_row uuid := gen_random_uuid();
  grant_ended uuid := gen_random_uuid();
  paid_long_ago uuid := gen_random_uuid();
  u uuid;
  dr uuid;
  res text;
  old_track uuid;
  new_track uuid;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role, email_confirmed_at) values
    (confirmed, confirmed || '@rules.invalid', 'authenticated', 'authenticated', now()),
    (unconfirmed, unconfirmed || '@rules.invalid', 'authenticated', 'authenticated', null),
    (free_row, free_row || '@rules.invalid', 'authenticated', 'authenticated', now()),
    (grant_ended, grant_ended || '@rules.invalid', 'authenticated', 'authenticated', now()),
    (paid_long_ago, paid_long_ago || '@rules.invalid', 'authenticated', 'authenticated', now());
  alter table public.tracks disable trigger tracks_limit_per_hour;
  foreach u in array array[confirmed, unconfirmed, free_row, grant_ended, paid_long_ago] loop
    insert into public.drops (owner, title) values (u, 'N') returning id into dr;
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded, created_at)
      values (dr, u, 'Old', 'u/' || u || '/1', 'audio/mpeg', 600 * 1048576, true, now() - interval '20 days');
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded, created_at)
      values (dr, u, 'New', 'u/' || u || '/2', 'audio/mpeg', 600 * 1048576, true, now() - interval '19 days');
  end loop;
  alter table public.tracks enable trigger tracks_limit_per_hour;
  insert into public.entitlements (user_id, plan) values (free_row, 'free');
  insert into public.entitlements (user_id, plan, source) values (grant_ended, 'free', 'grant');

  execute 'set local role service_role';
  foreach u in array array[confirmed, unconfirmed, free_row] loop
    select id into old_track from public.tracks where owner = u and title = 'Old';
    select id into new_track from public.tracks where owner = u and title = 'New';
    if not (public.track_playable(old_track) and public.track_playable(new_track)) then
      raise exception 'FAIL: an account that never paid stopped playing tracks it already uploaded past 1 GB (%)',
        case u when confirmed then 'no plan row' when unconfirmed then 'no plan row, email not confirmed' else 'plain free row' end;
    end if;
  end loop;
  execute 'reset role';
  passed := array_append(passed, 'an account that never paid keeps playing every track it already uploaded, confirmed email or not, with or without a plain free row'::text);

  execute 'set local role service_role';
  select id into old_track from public.tracks where owner = grant_ended and title = 'Old';
  select id into new_track from public.tracks where owner = grant_ended and title = 'New';
  if not public.track_playable(old_track) or public.track_playable(new_track) then
    raise exception 'FAIL: a grant set to free by hand kept every track playing';
  end if;
  res := public.apple_claim(paid_long_ago, 'o-np', 't-np', 'backroom.lantern.month', 'pro', 'Production',
                            now() - interval '70 days', now() - interval '40 days', null);
  select id into old_track from public.tracks where owner = paid_long_ago and title = 'Old';
  select id into new_track from public.tracks where owner = paid_long_ago and title = 'New';
  if not public.track_playable(old_track) or public.track_playable(new_track) then
    raise exception 'FAIL: an account whose plan ended 40 days ago played past 1 GB as if it never paid';
  end if;
  execute 'reset role';
  delete from public.entitlements where user_id = paid_long_ago;
  execute 'set local role service_role';
  if public.track_playable(new_track) then
    raise exception 'FAIL: deleting the plan row of an account that paid once made it play past 1 GB as if it never paid';
  end if;
  if public.storage_limit(unconfirmed) <> 0 or public.storage_limit(confirmed) <> 1073741824 then
    raise exception 'FAIL: playing old tracks changed what a never-paid account may upload';
  end if;
  execute 'reset role';
  passed := array_append(passed, 'a grant ended by hand and a plan that ended long ago (row kept or deleted) still play only the oldest 1 GB, and never-paid uploads keep their limits'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
