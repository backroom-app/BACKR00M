do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  m uuid;
  n bigint;
  conf integer;
  f jsonb;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role, email_confirmed_at, is_anonymous) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated', now(), false),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated', now(), false);
  perform public.set_grant(a, 'pro', now() + interval '30 days', null);
  perform public.set_grant(b, 'pro', now() + interval '30 days', null);

  perform set_config('request.jwt.claims', '', true);
  execute 'set local role anon';
  begin
    select count(*) into n from public.find_clean_maps(null, 'song' || chr(10) || 'artist', 200000);
    raise exception 'FAIL: signed-out visitors can look up clean maps';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.submit_clean_map(null, null, 'song' || chr(10) || 'artist', 200000, 'p', '[]'::jsonb, 0, 1);
    raise exception 'FAIL: signed-out visitors can submit clean maps';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'signed-out visitors cannot look up or submit clean maps'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  m := public.submit_clean_map(null, 'USABC1234567', 'song' || chr(10) || 'artist', 200000, 'print',
    '[{"start": 10.0, "end": 10.4}, {"start": 20.0, "end": 20.3}]'::jsonb, 2, 1);
  begin
    select count(*) into n from public.clean_maps;
    raise exception 'FAIL: signed-in users can read the clean_maps table directly';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.clean_maps (title_key, length_ms, print, fades, word_count, list_version)
      values ('x', 200000, 'p', '[]', 0, 1);
    raise exception 'FAIL: signed-in users can write the clean_maps table directly';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.submit_clean_map(null, null, 'x', 200000, 'p', '[{"start": 5, "end": 2}]'::jsonb, 1, 1);
    raise exception 'FAIL: a fade that ends before it starts was accepted';
  exception when invalid_parameter_value then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'the table is reachable only through the two functions, and bad fades are refused'::text);

  select confirmations into conf from public.clean_maps where id = m;
  if conf <> 1 then raise exception 'FAIL: a new map starts with % confirmations', conf; end if;
  if exists (select 1 from public.clean_maps where id = m and to_jsonb(clean_maps) ? 'owner') then
    raise exception 'FAIL: a clean map row names its user';
  end if;
  passed := array_append(passed, 'a new map has one confirmation and no user on it'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.submit_clean_map(m, 'USABC1234567', 'song' || chr(10) || 'artist', 200000, 'print',
    '[{"start": 10.0, "end": 10.4}, {"start": 20.0, "end": 20.3}]'::jsonb, 2, 1);
  execute 'reset role';
  select confirmations into conf from public.clean_maps where id = m;
  if conf <> 1 then raise exception 'FAIL: the same user confirmed their own map (% confirmations)', conf; end if;
  passed := array_append(passed, 'one person counts once per map'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    perform public.submit_clean_map(m, null, 'song' || chr(10) || 'artist', 200000, 'print',
      '[{"start": 10.0, "end": 10.4}]'::jsonb, 1, 1);
    raise exception 'FAIL: a submit that drops a fade was accepted';
  exception when invalid_parameter_value then null;
  end;
  perform public.submit_clean_map(m, null, 'song' || chr(10) || 'artist', 200000, 'print',
    '[{"start": 10.0, "end": 10.4}, {"start": 20.0, "end": 20.3}, {"start": 30.0, "end": 30.2}]'::jsonb, 3, 1);
  select count(*) into n from public.find_clean_maps('USABC1234567', 'other', 203000);
  if n <> 1 then raise exception 'FAIL: lookup by ISRC within 5 s of length found % maps', n; end if;
  select count(*) into n from public.find_clean_maps(null, 'song' || chr(10) || 'artist', 260000);
  if n <> 0 then raise exception 'FAIL: a map a minute longer was offered'; end if;
  select r.confirmations, r.fades into conf, f from public.find_clean_maps(null, 'song' || chr(10) || 'artist', 200000) r;
  execute 'reset role';
  if conf <> 2 or jsonb_array_length(f) <> 3 then
    raise exception 'FAIL: after a second person confirmed, map has % confirmations and % fades', conf, jsonb_array_length(f);
  end if;
  passed := array_append(passed, 'a map only gains fades, a second person confirms it, and lookups match by song and length'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  m := public.submit_clean_map(null, null, 'long song' || chr(10) || 'artist', 1800000,
    repeat('A', 4 * ceil((12 + 1800 * 260) / 3.0)::integer), '[{"start": 100.0, "end": 100.4}]'::jsonb, 1, 1);
  select count(*) into n from public.find_clean_maps(null, 'long song' || chr(10) || 'artist', 1800000);
  execute 'reset role';
  if n <> 1 then raise exception 'FAIL: the map of a 30-minute song was not kept'; end if;
  passed := array_append(passed, 'the sound print of the longest song a map allows (30 minutes, 260 bytes a second) is taken'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
