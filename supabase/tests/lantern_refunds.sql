do $$
declare
  r3 uuid := gen_random_uuid();
  r4 uuid := gen_random_uuid();
  r5 uuid := gen_random_uuid();
  r6 uuid := gen_random_uuid();
  r6b uuid := gen_random_uuid();
  r7 uuid := gen_random_uuid();
  r8 uuid := gen_random_uuid();
  r9 uuid := gen_random_uuid();
  gb bigint := 1073741824;
  res text;
  st record;
  ent record;
  n bigint;
  u uuid;
  dr uuid;
  t5 uuid;
  t8 uuid;
  t9 uuid;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role)
    select x, x || '@rules.invalid', 'authenticated', 'authenticated' from unnest(array[r3, r4, r5, r6, r6b, r7, r8, r9]) x;
  alter table public.tracks disable trigger tracks_limit_per_hour;
  foreach u in array array[r5, r8, r9] loop
    insert into public.drops (owner, title) values (u, 'R') returning id into dr;
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded, created_at)
      values (dr, u, 'Old', 'u/' || u || '/1', 'audio/mpeg', 600 * 1048576, true, now() - interval '2 hours');
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded, created_at)
      values (dr, u, 'New', 'u/' || u || '/2', 'audio/mpeg', 600 * 1048576, true, now() - interval '1 hour');
  end loop;
  alter table public.tracks enable trigger tracks_limit_per_hour;
  select id into t5 from public.tracks where owner = r5 and title = 'New';
  select id into t8 from public.tracks where owner = r8 and title = 'New';
  select id into t9 from public.tracks where owner = r9 and title = 'New';

  execute 'set local role service_role';
  res := public.apple_claim(r7, 'o-r7', 't-r7a', 'backroom.lantern.month', 'pro', 'Production', now() - interval '40 days', now() - interval '10 days', null);
  res := public.apple_notice('n-r7-renew', 'DID_RENEW', null, 'o-r7', 't-r7b', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '20 days', null, r7, 499, 'USD');
  res := public.apple_notice('n-r7-refund-old', 'REFUND', null, 'o-r7', 't-r7a', 'backroom.lantern.month', 'pro', 'Production',
                             now() - interval '10 days', now(), r7, 499, 'USD');
  if res <> 'ok' then raise exception 'FAIL: a refund of last month answered %', res; end if;
  select * into st from public.lantern_state(r7);
  if st.tier <> 'pro' or st.until <> now() + interval '20 days' or public.storage_limit(r7) <> 50 * gb then
    raise exception 'FAIL: refunding last month took away the month paid now: % with % bytes', row_to_json(st), public.storage_limit(r7);
  end if;
  res := public.apple_claim(r7, 'o-r7', 't-r7a', 'backroom.lantern.month', 'pro', 'Production', now() - interval '40 days', now() - interval '10 days', now());
  select * into st from public.lantern_state(r7);
  if st.tier <> 'pro' then raise exception 'FAIL: the app reporting last month''s refund took away the month paid now'; end if;
  res := public.apple_notice('n-r7-refund-now', 'REFUND', null, 'o-r7', 't-r7b', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '20 days', now(), r7, 499, 'USD');
  select * into st from public.lantern_state(r7);
  if st.tier <> 'free' or public.storage_limit(r7) <> gb then
    raise exception 'FAIL: refunding the month paid now left % with % bytes', st.tier, public.storage_limit(r7);
  end if;
  execute 'reset role';
  select count(*) into n from public.payments where external_id in ('refund:t-r7a', 'refund:t-r7b') and kind = 'refund';
  if n <> 2 then raise exception 'FAIL: % of the two refunds are in the ledger', n; end if;
  passed := array_append(passed, 'a refund of an earlier period keeps the period paid now (notice or app); a refund of the current period still takes it'::text);

  execute 'set local role service_role';
  res := public.apple_claim(r4, 'o-r4', 't-r4a', 'backroom.lantern.month', 'pro', 'Production', now() - interval '29 days', now() + interval '1 day', null);
  res := public.apple_notice('n-r4-refund', 'REFUND', null, 'o-r4', 't-r4b', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '31 days', now(), r4, 499, 'USD');
  select * into st from public.lantern_state(r4);
  if st.tier <> 'free' then raise exception 'FAIL: a refund of a renewal the server never saw left %', st.tier; end if;
  res := public.apple_claim(r4, 'o-r4', 't-r4b', 'backroom.lantern.month', 'pro', 'Production', now() + interval '1 day', now() + interval '31 days', null);
  select * into st from public.lantern_state(r4);
  if st.tier <> 'free' then raise exception 'FAIL: replaying the refunded renewal from before the refund gave the plan back'; end if;
  res := public.apple_notice('n-r4-retry', 'DID_RENEW', null, 'o-r4', 't-r4b', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '31 days', null, r4, 499, 'USD');
  select * into st from public.lantern_state(r4);
  if st.tier <> 'free' then raise exception 'FAIL: a late renewal notice about the refunded renewal gave the plan back'; end if;
  res := public.apple_notice('n-r4-grace', 'DID_FAIL_TO_RENEW', 'GRACE_PERIOD', 'o-r4', 't-r4b', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '47 days', null, r4, null, null);
  select * into st from public.lantern_state(r4);
  if st.tier <> 'free' then raise exception 'FAIL: a billing grace notice about the refunded renewal gave the plan back'; end if;
  res := public.apple_notice('n-r4-next', 'DID_RENEW', null, 'o-r4', 't-r4c', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '61 days', null, r4, 499, 'USD');
  select * into st from public.lantern_state(r4);
  if st.tier <> 'pro' or st.until <> now() + interval '61 days' then
    raise exception 'FAIL: a new paid renewal after the refund did not count: %', row_to_json(st);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'messages about a refunded renewal, sent before or after the refund, never give it back; the next paid renewal does'::text);

  execute 'set local role service_role';
  res := public.apple_claim(r3, 'o-r3', 't-r3a', 'backroom.lantern.month', 'pro', 'Production', now() - interval '35 days', now() - interval '5 days', null);
  res := public.apple_notice('n-r3-renew', 'DID_RENEW', null, 'o-r3', 't-r3b', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '25 days', null, r3, 499, 'USD');
  res := public.apple_notice('n-r3-refund', 'REFUND', null, 'o-r3', 't-r3b', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '25 days', now(), r3, 499, 'USD');
  res := public.apple_notice('n-r3-reverse-old', 'REFUND_REVERSED', null, 'o-r3', 't-r3a', 'backroom.lantern.month', 'pro', 'Production',
                             now() - interval '5 days', null, r3, 499, 'USD');
  select * into st from public.lantern_state(r3);
  if st.tier <> 'free' then raise exception 'FAIL: reversing an older refund undid the refund of the current month'; end if;
  res := public.apple_claim(r3, 'o-r3', 't-r3a', 'backroom.lantern.month', 'pro', 'Production', now() - interval '35 days', now() - interval '5 days', null);
  select * into st from public.lantern_state(r3);
  if st.tier <> 'free' then raise exception 'FAIL: replaying an older month undid the refund of the current month'; end if;
  res := public.apple_notice('n-r3-reverse', 'REFUND_REVERSED', null, 'o-r3', 't-r3b', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '25 days', null, r3, 499, 'USD');
  select * into st from public.lantern_state(r3);
  if st.tier <> 'pro' or st.until <> now() + interval '25 days' then
    raise exception 'FAIL: reversing the refund of the current month did not give it back: %', row_to_json(st);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'only the reversal of the refunded transaction itself takes a refund back'::text);

  execute 'set local role service_role';
  res := public.apple_claim(r8, 'o-r8', 't-r8', 'backroom.lantern.month', 'pro', 'Production', now() - interval '40 days', now() + interval '20 days', null);
  res := public.apple_notice('n-r8-expired', 'EXPIRED', 'VOLUNTARY', 'o-r8', 't-r8', 'backroom.lantern.month', 'pro', 'Production',
                             now() - interval '10 days', null, r8, null, null);
  if not public.track_playable(t8) then raise exception 'FAIL: a plan that ended 10 days ago lost its 30 days of playing'; end if;
  res := public.apple_notice('n-r8-refund', 'REFUND', null, 'o-r8', 't-r8', 'backroom.lantern.month', 'pro', 'Production',
                             now() - interval '10 days', now(), r8, 499, 'USD');
  if public.track_playable(t8) then raise exception 'FAIL: a refund 10 days after the plan ended kept 30 days of playing past 1 GB'; end if;
  res := public.apple_claim(r9, 'o-r9', 't-r9', 'backroom.lantern.month', 'pro', 'Production', now() - interval '20 days', now() + interval '10 days', null);
  res := public.apple_notice('n-r9-refund', 'REFUND', null, 'o-r9', 't-r9', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '10 days', now(), r9, 499, 'USD');
  if public.track_playable(t9) then raise exception 'FAIL: a refunded plan kept playing past 1 GB'; end if;
  execute 'reset role';
  update public.apple_transactions
     set purchased_at = purchased_at - interval '30 days', expires_at = expires_at - interval '30 days', revoked_at = revoked_at - interval '30 days'
   where original_transaction_id = 'o-r9';
  execute 'set local role service_role';
  res := public.apple_claim(r9, 'o-r9', 't-r9', 'backroom.lantern.month', 'pro', 'Production', now() - interval '50 days', now() - interval '20 days', null);
  if public.track_playable(t9) then raise exception 'FAIL: replaying the refunded purchase after its period ended gave back 30 days of playing'; end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = r9;
  if ent.revoked_at is null then raise exception 'FAIL: the refund mark was dropped by a later recompute: %', row_to_json(ent); end if;
  passed := array_append(passed, 'a refund removes the 30 days of playing however late it comes, and stays removed after later claims'::text);

  execute 'set local role service_role';
  res := public.apple_claim(r5, 'o-r5-keep', 't-r5-keep', 'backroom.lantern.keep', 'lifetime', 'Production', now() - interval '400 days', null, null);
  res := public.apple_notice('n-r5-refund', 'REFUND', null, 'o-r5-keep', 't-r5-keep', 'backroom.lantern.keep', 'lifetime', 'Production',
                             null, now() - interval '390 days', r5, 7999, 'USD');
  res := public.apple_claim(r5, 'o-r5', 't-r5', 'backroom.lantern.month', 'pro', 'Production', now() - interval '40 days', now() + interval '20 days', null);
  select * into st from public.lantern_state(r5);
  if st.tier <> 'pro' then raise exception 'FAIL: a monthly plan after an old refunded lifetime reads %', st.tier; end if;
  res := public.apple_notice('n-r5-expired', 'EXPIRED', 'VOLUNTARY', 'o-r5', 't-r5', 'backroom.lantern.month', 'pro', 'Production',
                             now() - interval '5 days', null, r5, null, null);
  if not public.track_playable(t5) then
    raise exception 'FAIL: a lifetime refunded a year ago took the 30 days from a monthly plan that ended normally';
  end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = r5;
  if ent.revoked_at is not null or ent.lapsed_at <> now() - interval '5 days' then
    raise exception 'FAIL: a normal end after an old refund reads %', row_to_json(ent);
  end if;
  execute 'set local role service_role';
  res := public.apple_claim(r5, 'o-r5-keep2', 't-r5-keep2', 'backroom.lantern.keep', 'lifetime', 'Production', now(), null, null);
  res := public.apple_notice('n-r5-refund2', 'REFUND', null, 'o-r5-keep2', 't-r5-keep2', 'backroom.lantern.keep', 'lifetime', 'Production',
                             null, now(), r5, 7999, 'USD');
  if public.track_playable(t5) then raise exception 'FAIL: refunding a lifetime bought after the monthly plan ended kept 30 days of playing'; end if;
  execute 'reset role';
  passed := array_append(passed, 'an old refunded lifetime does not turn a later normal end into a refund; refunding the latest purchase still does'::text);

  insert into public.entitlements (user_id, plan, pro_until, source, storage_bytes) values (r6, 'pro', now() - interval '1 day', 'grant', 500 * gb);
  insert into public.entitlements (user_id, plan, pro_until, source, storage_bytes) values (r6b, 'pro', now() + interval '100 days', 'grant', 5 * gb);
  execute 'set local role service_role';
  if public.storage_limit(r6) <> gb then raise exception 'FAIL: an ended grant still gives % bytes', public.storage_limit(r6); end if;
  if public.storage_limit(r6b) <> 5 * gb then raise exception 'FAIL: a live grant does not give its own size'; end if;
  res := public.apple_claim(r6, 'o-r6', 't-r6', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  res := public.apple_claim(r6b, 'o-r6b', 't-r6b', 'backroom.lantern.keep', 'lifetime', 'Production', now(), null, null);
  if public.storage_limit(r6) <> 50 * gb then
    raise exception 'FAIL: a monthly plan after an ended 500 GB grant gives % bytes', public.storage_limit(r6);
  end if;
  if public.storage_limit(r6b) <> 75 * gb then
    raise exception 'FAIL: lifetime bought on top of a 5 GB grant gives % bytes', public.storage_limit(r6b);
  end if;
  execute 'reset role';
  update public.entitlements set storage_bytes = 120 * gb where user_id = r6;
  execute 'set local role service_role';
  res := public.apple_notice('n-r6-renew', 'DID_RENEW', null, 'o-r6', 't-r6b', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '60 days', null, r6, 499, 'USD');
  if public.storage_limit(r6) <> 120 * gb then raise exception 'FAIL: a size the operator set on a bought plan was dropped by a renewal'; end if;
  execute 'reset role';
  passed := array_append(passed, 'a grant''s own storage size counts only while the grant is the plan; a purchase that takes over gets the plan''s size'::text);

  if has_function_privilege('authenticated', 'public.apple_update_transaction(public.apple_transactions, text, text, text, timestamptz, timestamptz, boolean, timestamptz, boolean)', 'EXECUTE')
     or has_function_privilege('anon', 'public.apple_update_transaction(public.apple_transactions, text, text, text, timestamptz, timestamptz, boolean, timestamptz, boolean)', 'EXECUTE') then
    raise exception 'FAIL: signed-in users or anon can call the purchase update helper';
  end if;
  passed := array_append(passed, 'nobody but the server functions can call the purchase update helper'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
