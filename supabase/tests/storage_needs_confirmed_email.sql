do $$
declare
  confirmed uuid := gen_random_uuid();
  unconfirmed uuid := gen_random_uuid();
  anonymous uuid := gen_random_uuid();
  anon_confirmed uuid := gen_random_uuid();
  paid uuid := gen_random_uuid();
  granted uuid := gen_random_uuid();
  lapsed uuid := gen_random_uuid();
  revoked uuid := gen_random_uuid();
  revoked_confirmed uuid := gen_random_uuid();
  gb bigint := 1073741824;
  res text;
  n bigint;
  dr uuid;
  who text;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role, email_confirmed_at, is_anonymous) values
    (confirmed, confirmed || '@rules.invalid', 'authenticated', 'authenticated', now(), false),
    (unconfirmed, unconfirmed || '@rules.invalid', 'authenticated', 'authenticated', null, false),
    (anonymous, null, 'authenticated', 'authenticated', null, true),
    (anon_confirmed, anon_confirmed || '@rules.invalid', 'authenticated', 'authenticated', now(), true),
    (paid, paid || '@rules.invalid', 'authenticated', 'authenticated', null, false),
    (granted, null, 'authenticated', 'authenticated', null, true),
    (lapsed, lapsed || '@rules.invalid', 'authenticated', 'authenticated', null, false),
    (revoked, revoked || '@rules.invalid', 'authenticated', 'authenticated', null, false),
    (revoked_confirmed, revoked_confirmed || '@rules.invalid', 'authenticated', 'authenticated', now(), false);

  execute 'set local role service_role';
  if public.storage_limit(confirmed) <> gb then
    raise exception 'FAIL: a confirmed free account gets % bytes, not 1 GB', public.storage_limit(confirmed);
  end if;
  if public.storage_limit(unconfirmed) <> 0 then
    raise exception 'FAIL: an account with no confirmed email gets % bytes of free storage', public.storage_limit(unconfirmed);
  end if;
  if public.storage_limit(anonymous) <> 0 then
    raise exception 'FAIL: an anonymous account gets % bytes of free storage', public.storage_limit(anonymous);
  end if;
  if public.storage_limit(anon_confirmed) <> 0 then
    raise exception 'FAIL: an anonymous account with a confirmed address gets % bytes of free storage', public.storage_limit(anon_confirmed);
  end if;
  if public.storage_limit(gen_random_uuid()) <> 0 then
    raise exception 'FAIL: an id with no account gets free storage';
  end if;
  execute 'reset role';
  passed := array_append(passed, 'free storage is 1 GB only for a confirmed, non-anonymous account; unconfirmed, anonymous and unknown ids get none'::text);

  execute 'set local role service_role';
  res := public.apple_claim(paid, 'o-paid', 't-paid', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  if res <> 'ok' then raise exception 'FAIL: the paid claim answered %', res; end if;
  res := public.apple_claim(lapsed, 'o-lapsed', 't-lapsed', 'backroom.lantern.month', 'pro', 'Production',
                            now() - interval '60 days', now() - interval '30 days', null);
  if res <> 'ok' then raise exception 'FAIL: the lapsed claim answered %', res; end if;
  execute 'reset role';
  insert into public.entitlements (user_id, plan, source, storage_bytes) values (granted, 'lifetime', 'grant', 200 * gb);
  insert into public.entitlements (user_id, plan, source, revoked_at) values (revoked, 'lifetime', 'grant', now());
  insert into public.entitlements (user_id, plan, source, revoked_at) values (revoked_confirmed, 'lifetime', 'grant', now());
  execute 'set local role service_role';
  if public.storage_limit(paid) <> 50 * gb then
    raise exception 'FAIL: a paid plan on an unconfirmed account gets % bytes, not 50 GB', public.storage_limit(paid);
  end if;
  if public.storage_limit(granted) <> 200 * gb then
    raise exception 'FAIL: a granted plan on an anonymous account gets % bytes, not its 200 GB', public.storage_limit(granted);
  end if;
  if public.storage_limit(lapsed) <> 0 then
    raise exception 'FAIL: an ended plan on an unconfirmed account falls back to % bytes of free storage', public.storage_limit(lapsed);
  end if;
  if public.storage_limit(revoked) <> 0 then
    raise exception 'FAIL: a revoked plan on an unconfirmed account falls back to % bytes of free storage', public.storage_limit(revoked);
  end if;
  if public.storage_limit(revoked_confirmed) <> gb then
    raise exception 'FAIL: a revoked plan on a confirmed account gets % bytes, not 1 GB', public.storage_limit(revoked_confirmed);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'a paid or granted plan keeps its storage whatever the email state; once it ends or is revoked, only a confirmed account keeps 1 GB'::text);

  insert into public.drops (owner, title) values (unconfirmed, 'U') returning id into dr;
  begin
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, unconfirmed, 'T', 'u/' || unconfirmed || '/1', 'audio/mpeg', 1);
    raise exception 'FAIL: a track was saved for an account with no confirmed email';
  exception when check_violation then
    if sqlerrm <> 'storage quota reached' then raise; end if;
  end;
  insert into public.drops (owner, title) values (anonymous, 'A') returning id into dr;
  begin
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, anonymous, 'T', 'u/' || anonymous || '/1', 'audio/mpeg', 1);
    raise exception 'FAIL: a track was saved for an anonymous account';
  exception when check_violation then
    if sqlerrm <> 'storage quota reached' then raise; end if;
  end;
  insert into public.drops (owner, title) values (confirmed, 'C') returning id into dr;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, confirmed, 'T', 'u/' || confirmed || '/1', 'audio/mpeg', 1);
  insert into public.drops (owner, title) values (paid, 'P') returning id into dr;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, paid, 'T', 'u/' || paid || '/1', 'audio/mpeg', 1);
  select count(*) into n from public.tracks where owner in (unconfirmed, anonymous);
  if n <> 0 then raise exception 'FAIL: % tracks kept for accounts with no storage', n; end if;
  passed := array_append(passed, 'the upload limit refuses tracks for unconfirmed and anonymous accounts and still takes them for confirmed and paying ones'::text);

  foreach who in array array['authenticated', 'anon'] loop
    perform set_config('request.jwt.claims', json_build_object('sub', unconfirmed, 'role', who)::text, true);
    execute format('set local role %I', who);
    begin
      perform public.storage_limit(unconfirmed);
      raise exception 'FAIL: % could call storage_limit', who;
    exception when insufficient_privilege then null;
    end;
    execute 'reset role';
  end loop;
  perform set_config('request.jwt.claims', '', true);
  if not has_function_privilege('service_role', 'public.storage_limit(uuid)', 'EXECUTE') then
    raise exception 'FAIL: the server can no longer call storage_limit';
  end if;
  if (select prosecdef from pg_proc where oid = 'public.storage_limit(uuid)'::regprocedure) is not true then
    raise exception 'FAIL: storage_limit no longer runs as its owner, so it cannot read auth.users';
  end if;
  passed := array_append(passed, 'storage_limit stays callable by the server only'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
