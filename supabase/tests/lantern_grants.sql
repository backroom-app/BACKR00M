do $$
declare
  g1 uuid := gen_random_uuid();
  g2 uuid := gen_random_uuid();
  g3now uuid := gen_random_uuid();
  g3lapse uuid := gen_random_uuid();
  g3old uuid := gen_random_uuid();
  gl uuid := gen_random_uuid();
  gr uuid := gen_random_uuid();
  ga uuid := gen_random_uuid();
  g4 uuid := gen_random_uuid();
  g1b uuid := gen_random_uuid();
  gp uuid := gen_random_uuid();
  gq uuid := gen_random_uuid();
  gsb uuid := gen_random_uuid();
  g10 uuid := gen_random_uuid();
  gpn uuid := gen_random_uuid();
  gpl uuid := gen_random_uuid();
  gpr uuid := gen_random_uuid();
  gzn uuid := gen_random_uuid();
  gzl uuid := gen_random_uuid();
  gb bigint := 1073741824;
  res text;
  st record;
  ent record;
  u uuid;
  dr uuid;
  old_track uuid;
  new_track uuid;
  refused boolean;
  fn text;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role, email_confirmed_at)
    select x, x || '@rules.invalid', 'authenticated', 'authenticated', now() from unnest(array[g1, g2, g3now, g3lapse, g3old, gl, gr, ga, g4, g1b, gp, gq, gsb, g10, gpn, gpl, gpr]) x;
  alter table public.tracks disable trigger tracks_limit_per_hour;
  foreach u in array array[g3now, g3lapse, g3old, gpn, gpl, gpr] loop
    insert into public.drops (owner, title) values (u, 'G') returning id into dr;
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded, created_at)
      values (dr, u, 'Old', 'u/' || u || '/1', 'audio/mpeg', 600 * 1048576, true, now() - interval '2 hours');
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded, created_at)
      values (dr, u, 'New', 'u/' || u || '/2', 'audio/mpeg', 600 * 1048576, true, now() - interval '1 hour');
  end loop;
  alter table public.tracks enable trigger tracks_limit_per_hour;

  execute 'set local role service_role';
  res := public.apple_claim(g1, 'o-g1', 't-g1', 'backroom.lantern.year', 'pro', 'Production', now() - interval '6 days', now() + interval '359 days', null);
  perform public.set_grant(g1, 'pro', now() + interval '5 days', 500 * gb);
  select * into st from public.lantern_state(g1);
  if st.tier <> 'pro' or st.until <> now() + interval '359 days' or public.storage_limit(g1) <> 50 * gb then
    raise exception 'FAIL: a 5-day grant over a live yearly plan left % with % bytes (the yearly plan should stay)', row_to_json(st), public.storage_limit(g1);
  end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = g1;
  if ent.source <> 'apple' or ent.storage_bytes is not null then
    raise exception 'FAIL: a grant shorter than the live purchase stayed on the row: %', row_to_json(ent);
  end if;
  passed := array_append(passed, 'a grant shorter than a live purchase leaves the purchase in charge, so nothing is left to run out (G1)'::text);

  execute 'set local role service_role';
  res := public.apple_claim(g2, 'o-g2', 't-g2', 'backroom.lantern.month', 'pro', 'Production', now() - interval '10 days', now() + interval '20 days', null);
  perform public.set_grant(g2, 'pro', now() + interval '100 days', 500 * gb);
  select * into st from public.lantern_state(g2);
  if st.tier <> 'pro' or st.until <> now() + interval '100 days' or public.storage_limit(g2) <> 500 * gb then
    raise exception 'FAIL: a grant longer than the live monthly plan did not apply: % with % bytes', row_to_json(st), public.storage_limit(g2);
  end if;
  perform public.end_grant(g2, 'now');
  select * into st from public.lantern_state(g2);
  if st.tier <> 'pro' or st.until <> now() + interval '20 days' or public.storage_limit(g2) <> 50 * gb then
    raise exception 'FAIL: ending a grant left % with % bytes while the monthly plan is still paid', row_to_json(st), public.storage_limit(g2);
  end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = g2;
  if ent.source <> 'apple' or ent.storage_bytes is not null then
    raise exception 'FAIL: the ended grant''s 500 GB stayed on the row: %', row_to_json(ent);
  end if;
  passed := array_append(passed, 'ending a grant gives a live purchase back at once, with the plan''s own size (G2)'::text);

  execute 'set local role service_role';
  perform public.set_grant(g3now, 'pro', now() + interval '100 days', 500 * gb);
  perform public.set_grant(g3lapse, 'lifetime', null, 200 * gb);
  if public.storage_limit(g3lapse) <> 200 * gb or (select s.tier from public.lantern_state(g3lapse) s) <> 'lifetime' then
    raise exception 'FAIL: a lifetime grant with its own size reads % bytes', public.storage_limit(g3lapse);
  end if;
  perform public.end_grant(g3now, 'now');
  perform public.end_grant(g3lapse, 'lapse');
  foreach u in array array[g3now, g3lapse] loop
    select * into st from public.lantern_state(u);
    if st.tier <> 'free' or public.storage_limit(u) <> gb then
      raise exception 'FAIL: an ended grant reads % with % bytes', row_to_json(st), public.storage_limit(u);
    end if;
  end loop;
  select id into old_track from public.tracks where owner = g3now and title = 'Old';
  select id into new_track from public.tracks where owner = g3now and title = 'New';
  if not public.track_playable(old_track) or public.track_playable(new_track) then
    raise exception 'FAIL: a grant ended with now did not stop playback past 1 GB at once';
  end if;
  select id into old_track from public.tracks where owner = g3lapse and title = 'Old';
  select id into new_track from public.tracks where owner = g3lapse and title = 'New';
  if not (public.track_playable(old_track) and public.track_playable(new_track)) then
    raise exception 'FAIL: a grant ended with lapse did not keep 30 days of playing past 1 GB';
  end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = g3lapse;
  if ent.lapsed_at <> now() or ent.storage_bytes is not null or ent.source <> 'grant' then
    raise exception 'FAIL: a grant ended with lapse reads %', row_to_json(ent);
  end if;
  insert into public.entitlements (user_id, plan, pro_until, source, storage_bytes)
    values (g3old, 'pro', now() - interval '40 days', 'grant', 500 * gb);
  passed := array_append(passed, 'end_grant now stops playback past 1 GB at once; lapse keeps it 30 days from the grant''s end, like any lapsed plan (G3)'::text);

  execute 'set local role service_role';
  foreach fn in array array[
    'select public.end_grant(''' || g3now || ''', ''lapse'')',
    'select public.end_grant(''' || g3now || ''', ''now'')',
    'select public.end_grant(''' || g3lapse || ''', ''lapse'')',
    'select public.end_grant(''' || g3lapse || ''', ''now'')',
    'select public.end_grant(''' || g3old || ''', ''lapse'')',
    'select public.end_grant(''' || g3old || ''', ''now'')'] loop
    refused := false;
    begin
      execute fn;
    exception when others then
      refused := true;
    end;
    if not refused then raise exception 'FAIL: end_grant ran on a grant that had already ended: %', fn; end if;
  end loop;
  foreach u in array array[g3now, g3old] loop
    select id into new_track from public.tracks where owner = u and title = 'New';
    if public.track_playable(new_track) then
      raise exception 'FAIL: running end_grant again on an ended grant gave 30 new days of playing past 1 GB (G7)';
    end if;
  end loop;
  select id into new_track from public.tracks where owner = g3lapse and title = 'New';
  if not public.track_playable(new_track) then
    raise exception 'FAIL: a refused end_grant cut the 30 days a lapsed grant still has';
  end if;
  execute 'reset role';
  passed := array_append(passed, 'end_grant refuses a grant that has already ended (by end_grant or its own end), so running it again gives no new 30 days (G7)'::text);

  execute 'set local role service_role';
  res := public.apple_claim(gpn, 'o-gpn', 't-gpn', 'backroom.lantern.month', 'pro', 'Production', now() - interval '10 days', now() + interval '20 days', null);
  res := public.apple_claim(gpl, 'o-gpl', 't-gpl', 'backroom.lantern.month', 'pro', 'Production', now() - interval '10 days', now() + interval '20 days', null);
  execute 'reset role';
  update public.apple_transactions set purchased_at = purchased_at - interval '30 days', expires_at = expires_at - interval '30 days'
   where original_transaction_id in ('o-gpn', 'o-gpl');
  execute 'set local role service_role';
  foreach u in array array[gpn, gpl] loop
    perform public.recompute_entitlement(u);
    select id into new_track from public.tracks where owner = u and title = 'New';
    if not public.track_playable(new_track) then
      raise exception 'FAIL: a monthly plan that ended 10 days ago stopped playing past 1 GB before any grant';
    end if;
    perform public.set_grant(u, 'pro', now() + interval '3 days', null);
  end loop;
  perform public.end_grant(gpn, 'now');
  perform public.end_grant(gpl, 'lapse');
  foreach u in array array[gpn, gpl] loop
    select id into new_track from public.tracks where owner = u and title = 'New';
    if not public.track_playable(new_track) then
      raise exception 'FAIL: a grant ended with % took away the 20 days of playing past 1 GB the user''s own plan still had', (case when u = gpn then 'now' else 'lapse' end);
    end if;
  end loop;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = gpn;
  if ent.lapsed_at is distinct from now() - interval '10 days' then
    raise exception 'FAIL: end_grant now did not keep the lapse of the user''s own plan (ended 10 days ago): %', row_to_json(ent);
  end if;
  select * into ent from public.entitlements where user_id = gpl;
  if ent.lapsed_at is distinct from now() then
    raise exception 'FAIL: end_grant lapse over a plan that ended 10 days ago did not give its full 30 days: %', row_to_json(ent);
  end if;
  execute 'set local role service_role';
  res := public.apple_claim(gpr, 'o-gpr1', 't-gpr1', 'backroom.lantern.month', 'pro', 'Production', now() - interval '50 days', now() - interval '20 days', null);
  res := public.apple_claim(gpr, 'o-gpr2', 't-gpr2', 'backroom.lantern.year', 'pro', 'Production', now() - interval '35 days', now() - interval '5 days', now() - interval '8 days');
  select id into new_track from public.tracks where owner = gpr and title = 'New';
  if public.track_playable(new_track) then raise exception 'FAIL: a refunded last plan kept playing past 1 GB'; end if;
  perform public.set_grant(gpr, 'pro', now() + interval '3 days', null);
  perform public.end_grant(gpr, 'now');
  if public.track_playable(new_track) then
    raise exception 'FAIL: end_grant now gave the days of an older plan to an account whose last plan was refunded';
  end if;
  execute 'reset role';
  passed := array_append(passed, 'ending a grant keeps the days of playing past 1 GB the user''s own ended plan still has (now keeps them, lapse gives its full 30), and gives none when that plan was refunded'::text);

  execute 'set local role service_role';
  perform public.set_grant(gl, 'lifetime', null, null);
  res := public.apple_claim(gl, 'o-gl', 't-gl', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  if (select s.tier from public.lantern_state(gl) s) <> 'lifetime' or public.storage_limit(gl) <> 75 * gb then
    raise exception 'FAIL: a monthly purchase replaced a lifetime grant';
  end if;
  perform public.set_grant(gl, 'pro', now() + interval '10 days', 5 * gb);
  select * into st from public.lantern_state(gl);
  if st.until <> now() + interval '30 days' or public.storage_limit(gl) <> 50 * gb then
    raise exception 'FAIL: changing a grant to one shorter than the live purchase did not let the purchase take over: %', row_to_json(st);
  end if;
  res := public.apple_claim(gr, 'o-gr', 't-gr', 'backroom.lantern.month', 'pro', 'Production', now() - interval '10 days', now() + interval '20 days', now());
  if (select s.tier from public.lantern_state(gr) s) <> 'free' then raise exception 'FAIL: a refunded purchase still reads paid'; end if;
  perform public.set_grant(gr, 'pro', now() + interval '30 days', null);
  select * into st from public.lantern_state(gr);
  if st.tier <> 'pro' or st.until <> now() + interval '30 days' or public.storage_limit(gr) <> 50 * gb then
    raise exception 'FAIL: a grant to someone with a refunded purchase reads %', row_to_json(st);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'changing a grant recomputes too, and a grant after a refund is a clean plan'::text);

  execute 'set local role service_role';
  res := public.apple_claim(g4, 'o-g4', 't-g4', 'backroom.lantern.keep', 'lifetime', 'Production', now() - interval '10 days', null, null);
  perform public.set_grant(g4, 'lifetime', null, 10 * gb);
  if public.storage_limit(g4) <> 75 * gb then
    raise exception 'FAIL: a 10 GB lifetime grant over a bought lifetime cut storage to % bytes (G4)', public.storage_limit(g4);
  end if;
  perform public.end_grant(g4, 'now');
  select * into st from public.lantern_state(g4);
  if st.tier <> 'lifetime' or public.storage_limit(g4) <> 75 * gb then
    raise exception 'FAIL: ending a lifetime grant over a bought lifetime left % with % bytes', row_to_json(st), public.storage_limit(g4);
  end if;
  res := public.apple_claim(g1b, 'o-g1b', 't-g1b', 'backroom.lantern.year', 'pro', 'Production', now() - interval '6 days', now() + interval '359 days', null);
  perform public.set_grant(g1b, 'pro', now() + interval '400 days', 5 * gb);
  select * into st from public.lantern_state(g1b);
  if st.tier <> 'pro' or st.until <> now() + interval '400 days' or public.storage_limit(g1b) <> 50 * gb then
    raise exception 'FAIL: a 5 GB grant over a live yearly plan reads % with % bytes (G1b)', row_to_json(st), public.storage_limit(g1b);
  end if;
  perform public.end_grant(g1b, 'now');
  select * into st from public.lantern_state(g1b);
  if st.tier <> 'pro' or st.until <> now() + interval '359 days' or public.storage_limit(g1b) <> 50 * gb then
    raise exception 'FAIL: ending a grant over a live yearly plan left % with % bytes', row_to_json(st), public.storage_limit(g1b);
  end if;
  execute 'reset role';
  foreach u in array array[g4, g1b] loop
    select * into ent from public.entitlements where user_id = u;
    if ent.source <> 'apple' or ent.storage_bytes is not null or ent.lapsed_at is not null or ent.revoked_at is not null then
      raise exception 'FAIL: after the grant ended, the bought plan is not back in charge: %', row_to_json(ent);
    end if;
  end loop;
  passed := array_append(passed, 'a grant smaller than the plan the user pays for never lowers their storage, and the purchase is back in charge once the grant ends (G4, G1b)'::text);

  execute 'set local role service_role';
  perform public.set_grant(gp, 'lifetime', null, 10 * gb);
  perform public.set_grant(gq, 'pro', now() + interval '60 days', gb);
  perform public.set_grant(gsb, 'pro', now() + interval '60 days', 2 * gb);
  res := public.apple_claim(gp, 'o-gp', 't-gp', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  res := public.apple_claim(gq, 'o-gq', 't-gq', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  res := public.apple_claim(gsb, 'o-gsb', 't-gsb', 'backroom.lantern.month', 'pro', 'Sandbox', now(), now() + interval '30 days', null);
  if (select s.tier from public.lantern_state(gp) s) <> 'lifetime' or public.storage_limit(gp) <> 50 * gb then
    raise exception 'FAIL: buying monthly under a 10 GB lifetime grant gives % bytes (the monthly plan is 50 GB)', public.storage_limit(gp);
  end if;
  select * into st from public.lantern_state(gq);
  if st.until <> now() + interval '60 days' or public.storage_limit(gq) <> 50 * gb then
    raise exception 'FAIL: buying monthly under a 1 GB pro grant reads % with % bytes', row_to_json(st), public.storage_limit(gq);
  end if;
  if public.storage_limit(gsb) <> 2 * gb then
    raise exception 'FAIL: a sandbox purchase raised a 2 GB grant to % bytes', public.storage_limit(gsb);
  end if;
  execute 'reset role';
  update public.apple_transactions set purchased_at = purchased_at - interval '40 days', expires_at = expires_at - interval '40 days'
   where original_transaction_id = 'o-gp';
  execute 'set local role service_role';
  if public.storage_limit(gp) <> 10 * gb then
    raise exception 'FAIL: after the monthly plan ended, the lifetime grant reads % bytes (its own size is 10 GB)', public.storage_limit(gp);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'a purchase made during a smaller grant gets its full size while it is paid, then the grant''s own size is back; sandbox never counts'::text);

  execute 'set local role service_role';
  res := public.apple_claim(ga, 'o-ga', 't-ga', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  foreach fn in array array[
    'select public.set_grant(''' || ga || ''', ''free'', null, null)',
    'select public.set_grant(''' || ga || ''', ''pro'', null, null)',
    'select public.set_grant(''' || ga || ''', ''pro'', now() - interval ''1 day'', null)',
    'select public.set_grant(''' || ga || ''', ''pro'', ''infinity'', null)',
    'select public.set_grant(''' || ga || ''', ''pro'', ''9999-12-31'', null)',
    'select public.set_grant(''' || ga || ''', ''pro'', now() + interval ''10 years 1 day'', null)',
    'select public.set_grant(''' || ga || ''', ''lifetime'', now() + interval ''1 day'', null)',
    'select public.set_grant(''' || ga || ''', ''pro'', now() + interval ''1 day'', 0)',
    'select public.set_grant(null, ''pro'', now() + interval ''1 day'', null)',
    'select public.end_grant(''' || ga || ''', ''now'')',
    'select public.end_grant(''' || g2 || ''', ''lapse'')',
    'select public.end_grant(''' || gr || ''', ''later'')',
    'select public.end_grant(''' || gen_random_uuid() || ''', ''now'')'] loop
    refused := false;
    begin
      execute fn;
    exception when others then
      refused := true;
    end;
    if not refused then raise exception 'FAIL: accepted %', fn; end if;
  end loop;
  select * into st from public.lantern_state(ga);
  if st.tier <> 'pro' or st.until <> now() + interval '30 days' then raise exception 'FAIL: a refused end_grant changed a bought plan'; end if;
  perform public.set_grant(g10, 'pro', now() + interval '10 years', null);
  select * into st from public.lantern_state(g10);
  if st.tier <> 'pro' or st.until <> now() + interval '10 years' then raise exception 'FAIL: a 10-year grant reads %', row_to_json(st); end if;
  execute 'reset role';
  passed := array_append(passed, 'grants are only pro with an end in the next 10 years (never infinity or year 9999) or lifetime with none; end_grant ends only a grant, with now or lapse'::text);

  insert into auth.users (id, email, aud, role, email_confirmed_at)
    select x, x || '@rules.invalid', 'authenticated', 'authenticated', now() from unnest(array[gzn, gzl]) x;
  alter table public.tracks disable trigger tracks_limit_per_hour;
  foreach u in array array[gzn, gzl] loop
    insert into public.drops (owner, title) values (u, 'G') returning id into dr;
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded, created_at)
      values (dr, u, 'Old', 'u/' || u || '/1', 'audio/mpeg', 600 * 1048576, true, now() - interval '2 hours');
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded, created_at)
      values (dr, u, 'New', 'u/' || u || '/2', 'audio/mpeg', 600 * 1048576, true, now() - interval '1 hour');
  end loop;
  alter table public.tracks enable trigger tracks_limit_per_hour;
  execute 'set local role service_role';
  foreach u in array array[gzn, gzl] loop
    res := public.apple_claim(u, 'o-' || u, 't-' || u, 'backroom.lantern.month', 'pro', 'Production',
                              now() - interval '40 days', now() - interval '10 days', null);
    perform public.set_grant(u, 'pro', now() + interval '3 days', null);
  end loop;
  perform public.end_grant(gzn, 'now');
  perform public.end_grant(gzl, 'lapse');
  foreach u in array array[gzn, gzl] loop
    select id into new_track from public.tracks where owner = u and title = 'New';
    if not public.track_playable(new_track) then
      raise exception 'FAIL: before any refund, an ended grant took away the days of playing past 1 GB the user''s own plan still had';
    end if;
    res := public.apple_claim(u, 'o-' || u, 't-' || u, 'backroom.lantern.month', 'pro', 'Production',
                              now() - interval '40 days', now() - interval '10 days', now());
  end loop;
  select id into new_track from public.tracks where owner = gzn and title = 'New';
  if public.track_playable(new_track) then
    raise exception 'FAIL: after end_grant now, Apple refunding the plan whose days it kept still plays past 1 GB';
  end if;
  select id into new_track from public.tracks where owner = gzl and title = 'New';
  if not public.track_playable(new_track) then
    raise exception 'FAIL: after end_grant lapse, Apple refunding the user''s own plan took away the grant''s own 30 days';
  end if;
  execute 'reset role';
  select * into ent from public.entitlements where user_id = gzn;
  if ent.lapsed_at is not null then
    raise exception 'FAIL: the refunded plan''s days are still kept on an ended grant: %', row_to_json(ent);
  end if;
  select * into ent from public.entitlements where user_id = gzl;
  if ent.lapsed_at is distinct from now() then
    raise exception 'FAIL: after end_grant lapse and a refund, the lapse is not the grant''s own end: %', row_to_json(ent);
  end if;
  passed := array_append(passed, 'a refund that comes after a grant ended takes back the days of the refunded plan the end kept, and leaves the grant''s own 30 days'::text);

  foreach fn in array array['public.set_grant(uuid,text,timestamptz,bigint)', 'public.end_grant(uuid,text)'] loop
    if has_function_privilege('authenticated', fn, 'EXECUTE') or has_function_privilege('anon', fn, 'EXECUTE') then
      raise exception 'FAIL: signed-in users or anon can call %', fn;
    end if;
    if not has_function_privilege('service_role', fn, 'EXECUTE') then
      raise exception 'FAIL: the server cannot call %', fn;
    end if;
  end loop;
  passed := array_append(passed, 'only the server (and the SQL editor) can set or end a grant'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
