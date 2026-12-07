do $$
declare
  sa uuid := gen_random_uuid();
  sb uuid := gen_random_uuid();
  sc uuid := gen_random_uuid();
  sr uuid := gen_random_uuid();
  sn uuid := gen_random_uuid();
  sg uuid := gen_random_uuid();
  sx1 uuid := gen_random_uuid();
  sx2 uuid := gen_random_uuid();
  sx3 uuid := gen_random_uuid();
  sx4 uuid := gen_random_uuid();
  sx5 uuid := gen_random_uuid();
  sx6 uuid := gen_random_uuid();
  sx7 uuid := gen_random_uuid();
  gb bigint := 1073741824;
  res text;
  st record;
  ent record;
  u uuid;
  dr uuid;
  old_track uuid;
  new_track uuid;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role)
    select x, x || '@rules.invalid', 'authenticated', 'authenticated' from unnest(array[sa, sb, sc, sr, sn, sg, sx1, sx2, sx3, sx4, sx5, sx6, sx7]) x;
  alter table public.tracks disable trigger tracks_limit_per_hour;
  foreach u in array array[sr, sn] loop
    insert into public.drops (owner, title) values (u, 'S') returning id into dr;
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded, created_at)
      values (dr, u, 'Old', 'u/' || u || '/1', 'audio/mpeg', 600 * 1048576, true, now() - interval '20 days');
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded, created_at)
      values (dr, u, 'New', 'u/' || u || '/2', 'audio/mpeg', 600 * 1048576, true, now() - interval '19 days');
  end loop;
  insert into public.drops (owner, title) values (sc, 'C') returning id into dr;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, created_at)
    select dr, sc, 'T', 'u/' || sc || '/b' || gs, 'audio/mpeg', 1, now() - interval '2 hours' from generate_series(1, 2000) gs;
  alter table public.tracks enable trigger tracks_limit_per_hour;

  execute 'set local role service_role';
  res := public.apple_claim(sa, 'o-sa1', 't-sa1', 'backroom.lantern.month', 'pro', 'Sandbox', now() - interval '6 days', now() + interval '1 day', null);
  select * into st from public.lantern_state(sa);
  if st.tier <> 'pro' or st.until <> now() + interval '1 day' then raise exception 'FAIL: a sandbox monthly reads %', row_to_json(st); end if;
  res := public.apple_claim(sa, 'o-sa2', 't-sa2', 'backroom.lantern.keep', 'lifetime', 'Sandbox', now(), null, null);
  res := public.apple_claim(sa, 'o-sa3', 't-sa3', 'backroom.lantern.year', 'pro', 'Sandbox', now(), now() + interval '1 day', null);
  select * into st from public.lantern_state(sa);
  if st.tier <> 'pro' or st.until <> now() + interval '1 day' then
    raise exception 'FAIL: more sandbox purchases (new Apple ids) stretched the 7 days: %', row_to_json(st);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'one account gets at most 7 days of sandbox time in total, however many sandbox purchases it claims'::text);

  execute 'set local role service_role';
  res := public.apple_claim(sb, 'o-sb1', 't-sb1', 'backroom.lantern.keep', 'lifetime', 'Sandbox', now(), null, null);
  res := public.apple_claim(sb, 'o-sb0', 't-sb0', 'backroom.lantern.month', 'pro', 'Sandbox', now() - interval '8 days', now() + interval '1 day', null);
  select * into st from public.lantern_state(sb);
  if st.tier <> 'free' then raise exception 'FAIL: the 7 sandbox days did not start at the earliest sandbox purchase: %', row_to_json(st); end if;
  res := public.apple_claim(sb, 'o-sb2', 't-sb2', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  select * into st from public.lantern_state(sb);
  if st.tier <> 'pro' or st.until <> now() + interval '30 days' then
    raise exception 'FAIL: a real purchase was cut by earlier sandbox use: %', row_to_json(st);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'the 7 days start at the earliest sandbox purchase, and a real purchase is never cut by them'::text);

  execute 'set local role service_role';
  res := public.apple_claim(sc, 'o-sc', 't-sc', 'backroom.lantern.year', 'pro', 'Sandbox', now(), now() + interval '1 day', null);
  select * into st from public.lantern_state(sc);
  if st.tier <> 'pro' or st.until <> now() + interval '1 day' then raise exception 'FAIL: a sandbox plan gives no pass: %', row_to_json(st); end if;
  if public.storage_limit(sc) <> gb then
    raise exception 'FAIL: a sandbox plan gives % bytes of storage (free is 1 GB)', public.storage_limit(sc);
  end if;
  execute 'reset role';
  begin
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, sc, 'T', 'u/' || sc || '/2001', 'audio/mpeg', 1);
    raise exception 'FAIL: a sandbox plan let in a 2001st track (free stops at 2000)';
  exception when check_violation then
    if sqlerrm <> 'too many tracks' then raise; end if;
  end;
  passed := array_append(passed, 'a sandbox plan gives the pass but only free storage (1 GB) and the free 2000-track cap'::text);

  execute 'set local role service_role';
  res := public.apple_claim(sr, 'o-sr', 't-sr', 'backroom.lantern.month', 'pro', 'Production', now() - interval '20 days', now() + interval '10 days', null);
  res := public.apple_notice('n-sr-refund', 'REFUND', null, 'o-sr', 't-sr', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '10 days', now(), sr, 499, 'USD');
  select id into old_track from public.tracks where owner = sr and title = 'Old';
  select id into new_track from public.tracks where owner = sr and title = 'New';
  if public.track_playable(new_track) then raise exception 'FAIL: a refunded plan kept playing past 1 GB'; end if;
  res := public.apple_claim(sr, 'o-sr-tf', 't-sr-tf', 'backroom.lantern.month', 'pro', 'Sandbox', now(), now() + interval '1 day', null);
  if (select s.tier from public.lantern_state(sr) s) <> 'pro' then raise exception 'FAIL: a sandbox plan after a refund gives no pass'; end if;
  if public.track_playable(new_track) or not public.track_playable(old_track) or public.storage_limit(sr) <> gb then
    raise exception 'FAIL: a sandbox plan after a refund brought back playing past 1 GB or more storage (% bytes)', public.storage_limit(sr);
  end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = sr;
  if ent.revoked_at is null then raise exception 'FAIL: a sandbox plan cleared the refund mark: %', row_to_json(ent); end if;
  update public.apple_transactions
     set purchased_at = purchased_at - interval '9 days', expires_at = expires_at - interval '9 days', revoked_at = revoked_at - interval '9 days'
   where user_id = sr;
  execute 'set local role service_role';
  perform public.recompute_entitlement(sr);
  if public.track_playable(new_track) then raise exception 'FAIL: after a sandbox plan ended, a refunded account got 30 days of playing past 1 GB'; end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = sr;
  if ent.revoked_at is null then raise exception 'FAIL: the refund mark is gone after a sandbox plan ended: %', row_to_json(ent); end if;
  passed := array_append(passed, 'a sandbox purchase after a real refund never brings back playing past 1 GB, during it or after (A8)'::text);

  execute 'set local role service_role';
  res := public.apple_claim(sn, 'o-sn', 't-sn', 'backroom.lantern.month', 'pro', 'Sandbox', now(), now() + interval '1 day', null);
  select id into old_track from public.tracks where owner = sn and title = 'Old';
  select id into new_track from public.tracks where owner = sn and title = 'New';
  if not (public.track_playable(old_track) and public.track_playable(new_track)) then
    raise exception 'FAIL: a never-paid account stopped playing its uploads during a sandbox plan';
  end if;
  execute 'reset role';
  update public.apple_transactions set purchased_at = purchased_at - interval '60 days', expires_at = expires_at - interval '60 days'
   where original_transaction_id = 'o-sn';
  execute 'set local role service_role';
  perform public.recompute_entitlement(sn);
  if not (public.track_playable(old_track) and public.track_playable(new_track)) then
    raise exception 'FAIL: a sandbox plan that ended 53 days ago made a never-paid account stop playing its uploads past 1 GB';
  end if;
  if (select s.tier from public.lantern_state(sn) s) <> 'free' or public.storage_limit(sn) <> gb then
    raise exception 'FAIL: a never-paid account after a sandbox plan reads more than free';
  end if;
  execute 'reset role';
  passed := array_append(passed, 'a sandbox purchase does not count as paying: a never-paid account keeps playing its uploads during and after it'::text);

  execute 'set local role service_role';
  perform public.set_grant(sg, 'pro', now() + interval '30 days', 5 * gb);
  perform public.end_grant(sg, 'now');
  res := public.apple_claim(sg, 'o-sg', 't-sg', 'backroom.lantern.month', 'pro', 'Sandbox', now(), now() + interval '1 day', null);
  if (select s.tier from public.lantern_state(sg) s) <> 'pro' or public.storage_limit(sg) <> gb then
    raise exception 'FAIL: a sandbox plan after an ended grant reads % with % bytes', (select s.tier from public.lantern_state(sg) s), public.storage_limit(sg);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'a sandbox plan after an ended grant gives the pass and free storage'::text);

  execute 'set local role service_role';
  res := public.apple_claim(sx1, 'o-sx1', 't-sx1', 'backroom.lantern.month', 'pro', 'Sandbox', now(), now() + interval '1 day', null);
  res := public.apple_claim(sx2, 'o-sx2', 't-sx2', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  res := public.apple_claim(sx2, 'o-sx2-tf', 't-sx2-tf', 'backroom.lantern.month', 'pro', 'Sandbox', now(), now() + interval '1 day', null);
  res := public.apple_claim(sx3, 'o-sx3', 't-sx3', 'backroom.lantern.month', 'pro', 'Production', now() - interval '28 days', now() + interval '2 days', null);
  res := public.apple_claim(sx3, 'o-sx3-tf', 't-sx3-tf', 'backroom.lantern.month', 'pro', 'Sandbox', now(), now() + interval '5 days', null);
  res := public.apple_claim(sx4, 'o-sx4', 't-sx4', 'backroom.lantern.keep', 'lifetime', 'Production', now(), null, null);
  res := public.apple_claim(sx4, 'o-sx4-tf', 't-sx4-tf', 'backroom.lantern.month', 'pro', 'Sandbox', now(), now() + interval '1 day', null);
  res := public.apple_claim(sx6, 'o-sx6', 't-sx6', 'backroom.lantern.month', 'pro', 'Production', now() - interval '29 days', now() + interval '1 day', null);
  res := public.apple_claim(sx6, 'o-sx6-tf', 't-sx6-tf', 'backroom.lantern.month', 'pro', 'Sandbox', now() - interval '5 days', now() + interval '25 days', null);
  res := public.apple_claim(sx7, 'o-sx7', 't-sx7', 'backroom.lantern.month', 'pro', 'Production', now() - interval '29 days', now() + interval '1 day', null);
  res := public.apple_claim(sx7, 'o-sx7-tf', 't-sx7-tf', 'backroom.lantern.month', 'pro', 'Sandbox', now() - interval '1 day', now() + interval '25 days', null);
  select * into st from public.lantern_state(sx1);
  if st.tier <> 'pro' or st.until <> now() + interval '1 day' or st.sandbox is distinct from true then
    raise exception 'FAIL: a sandbox-only plan does not say so: %', row_to_json(st);
  end if;
  select * into st from public.lantern_state(sx2);
  if st.tier <> 'pro' or st.until <> now() + interval '30 days' or st.sandbox is distinct from false then
    raise exception 'FAIL: a paid plan that outlasts sandbox time reads %', row_to_json(st);
  end if;
  select * into st from public.lantern_state(sx3);
  if st.tier <> 'pro' or st.until <> now() + interval '5 days' or st.sandbox is distinct from true then
    raise exception 'FAIL: sandbox time that outlasts the paid plan reads %', row_to_json(st);
  end if;
  select * into st from public.lantern_state(sx6);
  if st.tier <> 'pro' or st.until <> now() + interval '1 day' or st.sandbox is distinct from false then
    raise exception 'FAIL: sandbox time ending 1 day after a paid plan (less than its 3 grace days) reads % (the paid end with its grace gives the longer pass)', row_to_json(st);
  end if;
  select * into st from public.lantern_state(sx7);
  if st.tier <> 'pro' or st.until <> now() + interval '6 days' or st.sandbox is distinct from true then
    raise exception 'FAIL: sandbox time ending 5 days after a paid plan reads %', row_to_json(st);
  end if;
  select * into st from public.lantern_state(sx4);
  if st.tier <> 'lifetime' or st.until is not null or st.sandbox is distinct from false then
    raise exception 'FAIL: lifetime with sandbox time reads %', row_to_json(st);
  end if;
  select * into st from public.lantern_state(sx5);
  if st.tier <> 'free' or st.until is not null or st.sandbox is distinct from false then
    raise exception 'FAIL: an account with no row reads %', row_to_json(st);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'lantern_state says when the plan''s end is sandbox time (the pass then gets no grace days), and never for paid time, lifetime or free; sandbox time ending less than 3 days after a paid plan answers the paid end, so the pass keeps the paid plan''s grace'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
