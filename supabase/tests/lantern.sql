do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  d uuid := gen_random_uuid();
  e uuid := gen_random_uuid();
  f uuid := gen_random_uuid();
  g uuid := gen_random_uuid();
  h uuid := gen_random_uuid();
  k uuid := gen_random_uuid();
  l uuid := gen_random_uuid();
  m uuid := gen_random_uuid();
  q uuid := gen_random_uuid();
  s uuid := gen_random_uuid();
  p uuid := gen_random_uuid();
  gb bigint := 1073741824;
  res text;
  st record;
  ent record;
  n bigint;
  x uuid;
  i int;
  dr uuid;
  t1 uuid;
  t2 uuid;
  t3 uuid;
  t4 uuid;
  tq uuid;
  call text;
  who text;
  tbl text;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role)
    select u, u || '@rules.invalid', 'authenticated', 'authenticated' from unnest(array[a, b, c, d, e, f, g, h, k, l, m, q, s, p]) u;

  execute 'set local role service_role';
  res := public.apple_claim(a, 'o-a', 't-a1', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  if res <> 'ok' then raise exception 'FAIL: a first claim answered %', res; end if;
  res := public.apple_claim(b, 'o-b', 't-b1', 'backroom.lantern.year', 'pro', 'Production', now(), now() + interval '365 days', null);
  if res <> 'ok' then raise exception 'FAIL: a second user''s claim answered %', res; end if;
  select * into st from public.lantern_state(a);
  execute 'reset role';
  if st.tier <> 'pro' or st.until <> now() + interval '30 days' then
    raise exception 'FAIL: a monthly claim gave %', row_to_json(st);
  end if;

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.entitlements;
  if n <> 1 then raise exception 'FAIL: a signed-in user sees % plan rows', n; end if;
  select count(*) into n from public.entitlements where user_id = a and plan = 'pro';
  if n <> 1 then raise exception 'FAIL: a signed-in user cannot read their own plan'; end if;
  foreach tbl in array array['apple_transactions', 'apple_notices', 'lantern_devices'] loop
    begin
      execute format('select count(*) from public.%I', tbl) into n;
      raise exception 'FAIL: a signed-in user can read public.%', tbl;
    exception when insufficient_privilege then null;
    end;
  end loop;
  begin
    update public.entitlements set plan = 'lifetime' where user_id = a;
    raise exception 'FAIL: a signed-in user changed their own plan';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.entitlements (user_id, plan) values (c, 'lifetime');
    raise exception 'FAIL: a signed-in user wrote a plan row';
  exception when insufficient_privilege then null;
  end;
  begin
    delete from public.entitlements where user_id = a;
    raise exception 'FAIL: a signed-in user deleted their plan row';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.apple_transactions (original_transaction_id, user_id, product_id, tier, environment)
      values ('o-fake', a, 'backroom.lantern.keep', 'lifetime', 'Production');
    raise exception 'FAIL: a signed-in user wrote a purchase';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.lantern_devices (user_id, device) values (a, repeat('b', 64));
    raise exception 'FAIL: a signed-in user added a device';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.apple_notices (notification_uuid) values ('n-fake');
    raise exception 'FAIL: a signed-in user marked a notice as seen';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  perform set_config('request.jwt.claims', '', true);
  passed := array_append(passed, 'a signed-in user reads only their own plan, writes none, and sees none of the purchase, notice or device tables'::text);

  foreach call in array array[
    format('select public.recompute_entitlement(%L)', c),
    format('select * from public.lantern_state(%L)', a),
    format('select public.lantern_device(%L, %L)', c, repeat('c', 64)),
    format('select public.apple_claim(%L, %L, %L, %L, %L, %L, now(), now() + interval %L, null)',
           c, 'o-a', 't-x', 'backroom.lantern.year', 'pro', 'Production', '1 year'),
    format('select public.apple_notice(%L, %L, null, %L, %L, %L, %L, %L, now() + interval %L, null, %L, 0, %L)',
           gen_random_uuid(), 'SUBSCRIBED', 'o-new', 't-new', 'backroom.lantern.keep', 'lifetime', 'Production', '1 year', c, 'USD'),
    format('select public.track_playable(%L)', gen_random_uuid()),
    format('select public.storage_limit(%L)', a)]
  loop
    foreach who in array array['authenticated', 'anon'] loop
      perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', who)::text, true);
      execute format('set local role %I', who);
      begin
        execute call;
        raise exception 'FAIL: % could run %', who, call;
      exception when insufficient_privilege then null;
      end;
      execute 'reset role';
    end loop;
  end loop;
  perform set_config('request.jwt.claims', '', true);
  select count(*) into n from public.apple_transactions where user_id = c;
  if n <> 0 then raise exception 'FAIL: a refused call still tied a purchase'; end if;
  passed := array_append(passed, 'neither signed-in users nor anon can call any plan, purchase, notice, device or playback function'::text);

  execute 'set local role service_role';
  res := public.apple_claim(c, 'o-a', 't-a1', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  if res <> 'other_account' then raise exception 'FAIL: claiming someone else''s purchase answered %', res; end if;
  res := public.apple_claim(c, 'o-a', 't-a9', 'backroom.lantern.year', 'pro', 'Production', now(), now() + interval '400 days', null);
  if res <> 'other_account' then raise exception 'FAIL: claiming a later renewal of someone else''s purchase answered %', res; end if;
  res := public.apple_claim(a, 'o-a', 't-a1', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  if res <> 'ok' then raise exception 'FAIL: the owner''s own repeat claim answered %', res; end if;
  res := public.apple_notice('n-token-c', 'DID_RENEW', null, 'o-a', 't-a2', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '60 days', null, c, 499, 'USD');
  if res <> 'ok' then raise exception 'FAIL: a renewal answered %', res; end if;
  select * into st from public.lantern_state(c);
  execute 'reset role';
  select user_id into x from public.apple_transactions where original_transaction_id = 'o-a';
  if x <> a then raise exception 'FAIL: a purchase moved to another account'; end if;
  if st.tier <> 'free' then raise exception 'FAIL: another account got a plan from someone else''s purchase'; end if;
  select count(*) into n from public.apple_transactions where user_id = c;
  if n <> 0 then raise exception 'FAIL: another account holds a purchase it never made'; end if;
  select * into st from public.lantern_state(a);
  if st.tier <> 'pro' or st.until <> now() + interval '60 days' then
    raise exception 'FAIL: the owner''s renewal gave %', row_to_json(st);
  end if;
  passed := array_append(passed, 'a purchase belongs to the first account that claims it; other accounts and other tokens in a notice cannot take it'::text);

  execute 'set local role service_role';
  res := public.apple_notice('n-renew', 'DID_RENEW', null, 'o-b', 't-b2', 'backroom.lantern.year', 'pro', 'Production',
                             now() + interval '730 days', null, b, 3999, 'USD');
  if res <> 'ok' then raise exception 'FAIL: a new notice answered %', res; end if;
  res := public.apple_notice('n-renew', 'DID_RENEW', null, 'o-b', 't-b2', 'backroom.lantern.year', 'pro', 'Production',
                             now() + interval '730 days', null, b, 3999, 'USD');
  if res <> 'duplicate' then raise exception 'FAIL: a repeated notice answered %', res; end if;
  res := public.apple_notice('n-renew', 'REFUND', null, 'o-b', 't-b2', 'backroom.lantern.year', 'pro', 'Production',
                             now() + interval '730 days', now(), b, 3999, 'USD');
  if res <> 'duplicate' then raise exception 'FAIL: a notice id reused for a refund answered %', res; end if;
  res := public.apple_notice('n-renew-again', 'SUBSCRIBED', null, 'o-b', 't-b2', 'backroom.lantern.year', 'pro', 'Production',
                             now() + interval '730 days', null, b, 3999, 'USD');
  res := public.apple_notice('n-eur', 'DID_RENEW', null, 'o-b', 't-b3', 'backroom.lantern.year', 'pro', 'Production',
                             now() + interval '1095 days', null, b, 4999, 'EUR');
  res := public.apple_notice('n-sandbox', 'SUBSCRIBED', null, 'o-b-sandbox', 't-b-sandbox', 'backroom.lantern.month', 'pro', 'Sandbox',
                             now() + interval '1 day', null, b, 499, 'USD');
  res := public.apple_notice('n-late-expired', 'EXPIRED', 'VOLUNTARY', 'o-b', 't-b1', 'backroom.lantern.year', 'pro', 'Production',
                             now() - interval '10 days', null, b, null, null);
  res := public.apple_notice('n-late-renew', 'DID_RENEW', null, 'o-b', 't-b2', 'backroom.lantern.year', 'pro', 'Production',
                             now() + interval '730 days', null, b, 3999, 'USD');
  select * into st from public.lantern_state(b);
  execute 'reset role';
  if st.tier <> 'pro' or st.until <> now() + interval '1095 days' then
    raise exception 'FAIL: renewals, or late notices about older periods, gave %', row_to_json(st);
  end if;
  select count(*), sum(gross_cents) into n, i from public.payments where external_id = 't-b2';
  if n <> 1 or i <> 3999 then raise exception 'FAIL: one renewal was recorded % times for % cents', n, i; end if;
  select count(*) into n from public.payments where external_id = 't-b3' and gross_cents = 0 and kind = 'yearly' and source = 'apple';
  if n <> 1 then raise exception 'FAIL: a renewal in another currency was not recorded at 0'; end if;
  select count(*) into n from public.payments where external_id = 't-b-sandbox';
  if n <> 0 then raise exception 'FAIL: a sandbox (test money) purchase went into the ledger'; end if;
  select count(*) into n from public.payments where external_id = 'refund:t-b2';
  if n <> 0 then raise exception 'FAIL: a replayed notice id recorded a refund'; end if;
  select count(*) into n from public.apple_transactions where original_transaction_id = 'o-b' and revoked_at is null;
  if n <> 1 then raise exception 'FAIL: a replayed notice id revoked a purchase'; end if;
  passed := array_append(passed, 'each notice counts once, even when its id comes back with other content; the ledger records each charge once, test money never'::text);

  execute 'set local role service_role';
  if public.storage_limit(a) <> 50 * gb then raise exception 'FAIL: monthly plan storage is not 50 GB'; end if;
  res := public.apple_notice('n-refund-a', 'REFUND', null, 'o-a', 't-a2', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '60 days', now(), a, 499, 'USD');
  if res <> 'ok' then raise exception 'FAIL: a refund answered %', res; end if;
  select * into st from public.lantern_state(a);
  if st.tier <> 'free' then raise exception 'FAIL: a refunded plan still reads as %', st.tier; end if;
  if public.storage_limit(a) <> gb then raise exception 'FAIL: a refund did not lower storage to 1 GB'; end if;
  res := public.apple_claim(a, 'o-a', 't-a2', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '60 days', null);
  res := public.apple_claim(a, 'o-a', 't-a1', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  res := public.apple_notice('n-replay-a', 'DID_RENEW', null, 'o-a', 't-a2', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '60 days', null, a, 499, 'USD');
  select * into st from public.lantern_state(a);
  if st.tier <> 'free' then raise exception 'FAIL: replaying the purchase from before the refund gave the plan back'; end if;
  execute 'reset role';
  select count(*) into n from public.payments where external_id = 'refund:t-a2' and gross_cents = -499 and kind = 'refund';
  if n <> 1 then raise exception 'FAIL: the refund is not in the ledger'; end if;
  select * into ent from public.entitlements where user_id = a;
  if ent.revoked_at is null or ent.plan <> 'free' or ent.lapsed_at is null then
    raise exception 'FAIL: a refunded plan row reads %', row_to_json(ent);
  end if;
  execute 'set local role service_role';
  res := public.apple_notice('n-reversed-a', 'REFUND_REVERSED', null, 'o-a', 't-a2', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '60 days', null, a, 499, 'USD');
  select * into st from public.lantern_state(a);
  if st.tier <> 'pro' or public.storage_limit(a) <> 50 * gb then raise exception 'FAIL: a reversed refund did not give the plan back'; end if;
  res := public.apple_notice('n-refund-a2', 'REFUND', null, 'o-a', 't-a2', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '60 days', now(), a, 499, 'USD');
  res := public.apple_notice('n-renew-a3', 'DID_RENEW', null, 'o-a', 't-a3', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '90 days', null, a, 499, 'USD');
  select * into st from public.lantern_state(a);
  execute 'reset role';
  if st.tier <> 'pro' or st.until <> now() + interval '90 days' then
    raise exception 'FAIL: a paid period after a refund did not count: %', row_to_json(st);
  end if;
  select * into ent from public.entitlements where user_id = a;
  if ent.revoked_at is not null or ent.lapsed_at is not null then
    raise exception 'FAIL: paying again left the plan row marked %', row_to_json(ent);
  end if;
  passed := array_append(passed, 'a refund takes the plan back and lowers storage to 1 GB; replaying the old purchase gives nothing back; a reversal or a new paid period restores it'::text);

  execute 'set local role service_role';
  res := public.apple_claim(d, 'o-d1', 't-d1', 'backroom.lantern.month', 'pro', 'Production', now() - interval '40 days', now() + interval '5 days', null);
  res := public.apple_claim(d, 'o-d2', 't-d2', 'backroom.lantern.keep', 'lifetime', 'Production', now(), null, null);
  select * into st from public.lantern_state(d);
  if st.tier <> 'lifetime' or st.until is not null or public.storage_limit(d) <> 75 * gb then
    raise exception 'FAIL: lifetime reads %', row_to_json(st);
  end if;
  res := public.apple_notice('n-expired-d', 'EXPIRED', 'VOLUNTARY', 'o-d1', 't-d1', 'backroom.lantern.month', 'pro', 'Production',
                             now() - interval '10 days', null, d, null, null);
  select * into st from public.lantern_state(d);
  if st.tier <> 'lifetime' or public.storage_limit(d) <> 75 * gb then
    raise exception 'FAIL: lifetime ended with the monthly plan: %', row_to_json(st);
  end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = d;
  if ent.plan <> 'lifetime' or ent.lapsed_at is not null then raise exception 'FAIL: lifetime row reads %', row_to_json(ent); end if;
  passed := array_append(passed, 'lifetime (75 GB) outlives a monthly plan that ends'::text);

  execute 'set local role service_role';
  res := public.apple_claim(e, 'o-e', 't-e', 'backroom.lantern.keep', 'lifetime', 'Sandbox', now(), null, null);
  res := public.apple_claim(e, 'o-e', 't-e', 'backroom.lantern.keep', 'lifetime', 'Sandbox', now() + interval '100 days', null, null);
  select * into st from public.lantern_state(e);
  if st.tier <> 'pro' or st.until <> now() + interval '7 days' or public.storage_limit(e) <> gb then
    raise exception 'FAIL: a sandbox lifetime reads % with % bytes', row_to_json(st), public.storage_limit(e);
  end if;
  res := public.apple_claim(f, 'o-f', 't-f', 'backroom.lantern.keep', 'lifetime', 'Sandbox', now() - interval '8 days', null, null);
  select * into st from public.lantern_state(f);
  if st.tier <> 'free' or public.storage_limit(f) <> gb then
    raise exception 'FAIL: an 8-day-old sandbox lifetime reads %', row_to_json(st);
  end if;
  res := public.apple_claim(f, 'o-f2', 't-f2', 'backroom.lantern.month', 'pro', 'Sandbox', now() - interval '8 days', now() + interval '1 day', null);
  select * into st from public.lantern_state(f);
  if st.tier <> 'free' then raise exception 'FAIL: a sandbox monthly bought 8 days ago still renews the plan'; end if;
  res := public.apple_notice('n-sandbox-first', 'SUBSCRIBED', null, 'o-p', 't-p1', 'backroom.lantern.month', 'pro', 'Sandbox',
                             now() + interval '30 days', null, p, 0, 'USD');
  select * into st from public.lantern_state(p);
  if st.tier <> 'free' then raise exception 'FAIL: a sandbox purchase with no purchase date gave the plan'; end if;
  res := public.apple_claim(p, 'o-p', 't-p1', 'backroom.lantern.month', 'pro', 'Sandbox', now() - interval '2 days', now() + interval '30 days', null);
  res := public.apple_claim(p, 'o-p', 't-p2', 'backroom.lantern.month', 'pro', 'Sandbox', now(), now() + interval '60 days', null);
  select * into st from public.lantern_state(p);
  if st.tier <> 'pro' or st.until <> now() + interval '5 days' then
    raise exception 'FAIL: a sandbox monthly reads %', row_to_json(st);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'a sandbox (App Review, TestFlight) purchase gives the monthly plan for at most 7 days from its first purchase and cannot be stretched by renewing'::text);

  insert into public.entitlements (user_id, plan, source, storage_bytes) values (g, 'lifetime', 'grant', 200 * gb);
  insert into public.entitlements (user_id, plan, pro_until, source) values (h, 'pro', now() + interval '100 days', 'grant');
  execute 'set local role service_role';
  res := public.apple_claim(g, 'o-g', 't-g', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  res := public.apple_claim(h, 'o-h', 't-h', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  if public.storage_limit(g) <> 200 * gb then raise exception 'FAIL: a granted plan''s storage changed'; end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = g;
  if ent.plan <> 'lifetime' or ent.source <> 'grant' then raise exception 'FAIL: a monthly purchase replaced a granted lifetime'; end if;
  select * into ent from public.entitlements where user_id = h;
  if ent.pro_until <> now() + interval '100 days' or ent.source <> 'grant' then raise exception 'FAIL: a shorter purchase cut a granted plan'; end if;
  execute 'set local role service_role';
  res := public.apple_claim(h, 'o-h2', 't-h2', 'backroom.lantern.year', 'pro', 'Production', now(), now() + interval '365 days', null);
  execute 'reset role';
  select * into ent from public.entitlements where user_id = h;
  if ent.pro_until <> now() + interval '365 days' or ent.source <> 'apple' then raise exception 'FAIL: a longer purchase did not take over a granted plan'; end if;
  update public.entitlements set revoked_at = now() where user_id = g;
  execute 'set local role service_role';
  select * into st from public.lantern_state(g);
  if st.tier <> 'free' or public.storage_limit(g) <> gb then
    raise exception 'FAIL: a revoked lifetime still reads % with % bytes', st.tier, public.storage_limit(g);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'operator grants stay unless a purchase gives more; a revoked row is free with 1 GB whatever its plan says'::text);

  execute 'set local role service_role';
  for i in 1..5 loop
    if not public.lantern_device(a, lpad(i::text, 64, '0')) then raise exception 'FAIL: device % of 5 was refused', i; end if;
  end loop;
  if public.lantern_device(a, lpad('6', 64, '0')) then raise exception 'FAIL: a sixth device was let in'; end if;
  begin
    perform public.lantern_device(a, lpad('1', 64, '0'));
    raise exception 'FAIL: one device asked twice within 30 seconds';
  exception when sqlstate 'P0001' then
    if sqlerrm <> 'too soon' then raise; end if;
  end;
  if not public.lantern_device(b, lpad('6', 64, '0')) then raise exception 'FAIL: another user''s devices counted against this one'; end if;
  foreach call in array array['ABC', upper(repeat('a', 64)), repeat('a', 63), repeat('g', 64)] loop
    begin
      perform public.lantern_device(a, call);
      raise exception 'FAIL: a malformed device id % was taken', call;
    exception when sqlstate '22023' then null;
    end;
  end loop;
  execute 'reset role';
  select count(*) into n from public.lantern_devices where user_id = a;
  if n <> 5 then raise exception 'FAIL: % devices stored for one user', n; end if;
  update public.lantern_devices set last_seen = now() - interval '31 seconds' where user_id = a and device = lpad('1', 64, '0');
  execute 'set local role service_role';
  if not public.lantern_device(a, lpad('1', 64, '0')) then raise exception 'FAIL: a known device was refused after 30 seconds'; end if;
  execute 'reset role';
  update public.lantern_devices set last_seen = now() - interval '31 days' where user_id = a;
  execute 'set local role service_role';
  for i in 6..10 loop
    if not public.lantern_device(a, lpad(i::text, 64, '0')) then raise exception 'FAIL: device % was refused after the old ones went quiet', i; end if;
  end loop;
  if public.lantern_device(a, lpad('1', 64, '0')) then raise exception 'FAIL: a device quiet for 30 days came back past the cap of 5'; end if;
  execute 'reset role';
  passed := array_append(passed, 'five devices at a time per user (quiet 30 days frees a place), one ask per device every 30 seconds, malformed ids refused'::text);

  insert into public.drops (owner, title) values (k, 'K') returning id into dr;
  for i in 1..600 loop
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, k, 'T', 'u/' || k || '/h' || i, 'audio/mpeg', 1);
  end loop;
  begin
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, k, 'T', 'u/' || k || '/h601', 'audio/mpeg', 1);
    raise exception 'FAIL: a 601st track in an hour was let in';
  exception when check_violation then
    if sqlerrm not like 'too many tracks uploaded in the last hour%' then raise; end if;
  end;
  update public.tracks set created_at = now() - interval '2 hours' where owner = k;
  alter table public.tracks disable trigger tracks_limit_per_hour;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, created_at)
    select dr, k, 'T', 'u/' || k || '/b' || gs, 'audio/mpeg', 1, now() - interval '2 hours' from generate_series(1, 1399) gs;
  alter table public.tracks enable trigger tracks_limit_per_hour;
  update public.tracks set removed_at = now(), removed_reason = 'test' where owner = k and r2_key like '%/b1_';
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, k, 'T', 'u/' || k || '/2000', 'audio/mpeg', 1);
  begin
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, k, 'T', 'u/' || k || '/2001', 'audio/mpeg', 1);
    raise exception 'FAIL: a free user''s 2001st track was let in';
  exception when check_violation then
    if sqlerrm <> 'too many tracks' then raise; end if;
  end;

  execute 'set local role service_role';
  res := public.apple_claim(l, 'o-l', 't-l', 'backroom.lantern.year', 'pro', 'Production', now(), now() + interval '365 days', null);
  execute 'reset role';
  insert into public.drops (owner, title) values (l, 'L') returning id into dr;
  alter table public.tracks disable trigger tracks_limit_per_hour;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, created_at)
    select dr, l, 'T', 'u/' || l || '/b' || gs, 'audio/mpeg', 1, now() - interval '2 hours' from generate_series(1, 49999) gs;
  alter table public.tracks enable trigger tracks_limit_per_hour;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, l, 'T', 'u/' || l || '/50000', 'audio/mpeg', 1);
  begin
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, l, 'T', 'u/' || l || '/50001', 'audio/mpeg', 1);
    raise exception 'FAIL: a paying user''s 50001st track was let in';
  exception when check_violation then
    if sqlerrm <> 'too many tracks' then raise; end if;
  end;
  passed := array_append(passed, 'uploads stop at 600 tracks an hour and at 2000 tracks for free (removed ones count) or 50000 on a plan'::text);

  execute 'set local role service_role';
  res := public.apple_claim(m, 'o-m', 't-m1', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  execute 'reset role';
  insert into public.drops (owner, title) values (m, 'M') returning id into dr;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded) values (dr, m, 'One', 'u/' || m || '/1', 'audio/mpeg', 600 * 1048576, true) returning id into t1;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded) values (dr, m, 'Two', 'u/' || m || '/2', 'audio/mpeg', 600 * 1048576, true) returning id into t2;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded) values (dr, m, 'Three', 'u/' || m || '/3', 'audio/mpeg', 100 * 1048576, true) returning id into t3;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded) values (dr, m, 'Four', 'u/' || m || '/4', 'audio/mpeg', 1, false) returning id into t4;
  update public.tracks set created_at = now() - interval '3 hours' where id = t1;
  update public.tracks set created_at = now() - interval '2 hours' where id = t2;
  update public.tracks set created_at = now() - interval '1 hour' where id = t3;
  insert into public.drops (owner, title) values (q, 'Q') returning id into dr;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded) values (dr, q, 'Q', 'u/' || q || '/1', 'audio/mpeg', 10, true) returning id into tq;

  execute 'set local role service_role';
  if not (public.track_playable(t1) and public.track_playable(t2) and public.track_playable(t3)) then
    raise exception 'FAIL: a paying user''s tracks do not all play';
  end if;
  if public.track_playable(t4) or public.track_playable(gen_random_uuid()) then
    raise exception 'FAIL: an unfinished or missing track reads as playable';
  end if;
  if not public.track_playable(tq) then raise exception 'FAIL: a free user''s track does not play'; end if;
  res := public.apple_notice('n-expired-m', 'EXPIRED', 'VOLUNTARY', 'o-m', 't-m1', 'backroom.lantern.month', 'pro', 'Production',
                             now() - interval '10 days', null, m, null, null);
  select * into st from public.lantern_state(m);
  if st.tier <> 'free' then raise exception 'FAIL: an expired plan reads %', st.tier; end if;
  if not (public.track_playable(t1) and public.track_playable(t2) and public.track_playable(t3)) then
    raise exception 'FAIL: tracks stopped playing within 30 days of the plan ending';
  end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = m;
  if ent.plan <> 'free' or ent.lapsed_at <> now() - interval '10 days' then
    raise exception 'FAIL: the lapse was not dated when the plan ended: %', row_to_json(ent);
  end if;
  update public.entitlements set lapsed_at = now() - interval '31 days' where user_id = m;
  execute 'set local role service_role';
  if not public.track_playable(t1) or public.track_playable(t2) or public.track_playable(t3) then
    raise exception 'FAIL: 31 days after the plan ended, only the oldest 1 GB should play';
  end if;
  execute 'reset role';
  update public.tracks set removed_at = now(), removed_reason = 'test' where id = t1;
  execute 'set local role service_role';
  if public.track_playable(t1) or not public.track_playable(t2) or not public.track_playable(t3) then
    raise exception 'FAIL: a removed track still takes room in the free 1 GB';
  end if;
  execute 'reset role';
  update public.tracks set removed_at = null, removed_reason = null where id = t1;
  update public.entitlements set plan = 'pro', pro_until = now() - interval '31 days', lapsed_at = null where user_id = m;
  execute 'set local role service_role';
  if public.track_playable(t2) then raise exception 'FAIL: a plan that ended 31 days ago with no lapse date kept every track playing'; end if;
  execute 'reset role';
  update public.entitlements set plan = 'free', pro_until = null, lapsed_at = null where user_id = m;
  execute 'set local role service_role';
  if not public.track_playable(t1) or public.track_playable(t2) then
    raise exception 'FAIL: a plan row set to free by hand, with no lapse date, kept every track playing';
  end if;
  execute 'reset role';
  update public.entitlements set plan = 'pro', pro_until = now() - interval '1 day' where user_id = m;
  execute 'set local role service_role';
  select * into st from public.lantern_state(m);
  if st.tier <> 'free' or not public.track_playable(t2) then
    raise exception 'FAIL: one day after the plan ended it reads % and the tracks stop', st.tier;
  end if;
  res := public.apple_notice('n-renew-m', 'DID_RENEW', null, 'o-m', 't-m2', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '30 days', null, m, 499, 'USD');
  select * into st from public.lantern_state(m);
  if st.tier <> 'pro' or not public.track_playable(t3) then raise exception 'FAIL: paying again did not bring every track back'; end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = m;
  if ent.lapsed_at is not null then raise exception 'FAIL: paying again kept the old lapse date'; end if;
  execute 'set local role service_role';
  res := public.apple_notice('n-refund-m', 'REFUND', null, 'o-m', 't-m2', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '30 days', now(), m, 499, 'USD');
  if not public.track_playable(t1) or public.track_playable(t2) or public.track_playable(t3) then
    raise exception 'FAIL: a refunded plan kept 30 days of playing past 1 GB';
  end if;
  execute 'reset role';
  passed := array_append(passed, 'every track plays on a plan and for 30 days after it ends (dated when it ended), then only the oldest 1 GB; a refund gets no 30 days'::text);

  execute 'set local role service_role';
  res := public.apple_notice('n-unknown', 'SUBSCRIBED', 'INITIAL_BUY', 'o-unknown', 't-u1', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '30 days', null, gen_random_uuid(), 499, 'USD');
  if res <> 'unknown_user' then raise exception 'FAIL: a notice for no known account answered %', res; end if;
  res := public.apple_notice('n-unknown', 'SUBSCRIBED', 'INITIAL_BUY', 'o-unknown', 't-u1', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '30 days', null, gen_random_uuid(), 499, 'USD');
  if res <> 'duplicate' then raise exception 'FAIL: an unknown-account notice was not remembered: %', res; end if;
  res := public.apple_notice('n-no-token', 'SUBSCRIBED', 'INITIAL_BUY', 'o-unknown2', 't-u2', 'backroom.lantern.month', 'pro', 'Production',
                             now() + interval '30 days', null, null, 499, 'USD');
  if res <> 'unknown_user' then raise exception 'FAIL: a notice with no account token answered %', res; end if;
  res := public.apple_notice('n-first', 'SUBSCRIBED', 'INITIAL_BUY', 'o-s', 't-s1', 'backroom.lantern.year', 'pro', 'Production',
                             now() + interval '365 days', null, s, 3999, 'USD');
  if res <> 'ok' then raise exception 'FAIL: a first notice for a known account answered %', res; end if;
  select * into st from public.lantern_state(s);
  if st.tier <> 'pro' then raise exception 'FAIL: a first notice did not give the plan'; end if;
  res := public.apple_claim(c, 'o-s', 't-s1', 'backroom.lantern.year', 'pro', 'Production', now(), now() + interval '365 days', null);
  if res <> 'other_account' then raise exception 'FAIL: a purchase tied by a notice could be claimed by another account: %', res; end if;
  res := public.apple_notice('n-test', 'TEST', null, null, null, null, null, null, null, null, null, null, null);
  if res <> 'ok' then raise exception 'FAIL: a test notice answered %', res; end if;
  execute 'reset role';
  select count(*) into n from public.apple_transactions where original_transaction_id in ('o-unknown', 'o-unknown2');
  if n <> 0 then raise exception 'FAIL: a purchase with no known account was tied to someone'; end if;
  select count(*) into n from public.apple_notices where notification_uuid in ('n-unknown', 'n-no-token', 'n-test');
  if n <> 3 then raise exception 'FAIL: unhandled notices were not remembered'; end if;
  passed := array_append(passed, 'a notice for no known account grants nothing; a first notice ties a purchase only to the account its token names'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
