do $$
declare
  a uuid := gen_random_uuid();
  k text := rpad('A', 43, 'b') || '=';
  pk bytea := decode(repeat('04', 65), 'hex');
  h1 text := repeat('1', 64);
  h2 text := repeat('2', 64);
  h3 text := repeat('3', 64);
  h4 text := repeat('4', 64);
  hs text[];
  res text;
  n bigint;
  tbl text;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values (a, a || '@rules.invalid', 'authenticated', 'authenticated');

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  foreach tbl in array array['app_attest_keys', 'app_attest_challenges'] loop
    begin
      execute format('select count(*) from public.%I', tbl) into n;
      raise exception 'FAIL: a signed-in user can read public.%', tbl;
    exception when insufficient_privilege then null;
    end;
  end loop;
  begin
    perform public.app_attest_challenges_new(a, 'assert', array[h1]);
    raise exception 'FAIL: a signed-in user can make challenges directly';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.app_attest_use(k, 99, h1);
    raise exception 'FAIL: a signed-in user can move a key''s counter';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'only the server reads or writes keys and challenges'::text);

  execute 'set local role service_role';
  perform public.app_attest_challenges_new(a, 'attest', array[h1]);
  perform public.app_attest_challenges_new(a, 'assert', array[h2, h3]);
  res := public.app_attest_register(k, pk, 'T.app', 'production', null, a, h2);
  if res <> 'no_challenge' then raise exception 'FAIL: an assert challenge registered a key: %', res; end if;
  res := public.app_attest_register(k, pk, 'T.app', 'production', null, a, h1);
  if res <> 'ok' then raise exception 'FAIL: register answered %', res; end if;
  res := public.app_attest_register(k, pk, 'T.app', 'production', null, a, h1);
  if res <> 'no_challenge' then raise exception 'FAIL: an attest challenge was used twice: %', res; end if;
  passed := array_append(passed, 'a key registers once per attest challenge'::text);

  res := public.app_attest_use(rpad('Z', 43, 'z') || '=', 1, h3);
  if res <> 'unknown_key' then raise exception 'FAIL: an unknown key answered %', res; end if;
  res := public.app_attest_use(k, 1, h3);
  if res <> 'ok' then raise exception 'FAIL: a first assertion answered %', res; end if;
  res := public.app_attest_use(k, 2, h3);
  if res <> 'no_challenge' then raise exception 'FAIL: a challenge was used twice: %', res; end if;
  perform public.app_attest_challenges_new(a, 'assert', array[h4]);
  res := public.app_attest_use(k, 1, h4);
  if res <> 'replayed' then raise exception 'FAIL: a replayed counter answered %', res; end if;
  select counter into n from public.app_attest_keys where key_id = k;
  if n <> 1 then raise exception 'FAIL: the counter is % after a replay', n; end if;
  passed := array_append(passed, 'each assertion takes one challenge and a higher counter; replays are refused'::text);

  hs := array(select lpad(to_hex(i), 64, 'a') from generate_series(1, 8) i);
  for i in 1..4 loop
    perform public.app_attest_challenges_new(a, 'assert', array(select lpad(to_hex(i * 100 + j), 64, 'b') from generate_series(1, 8) j));
  end loop;
  begin
    perform public.app_attest_challenges_new(a, 'assert', hs);
    raise exception 'FAIL: one account can hold more than 40 live challenges';
  exception when raise_exception then
    if sqlerrm not like 'too many challenges%' then raise; end if;
  end;
  update public.app_attest_challenges set expires_at = now() - interval '1 second' where user_id = a;
  perform public.app_attest_challenges_new(a, 'assert', hs);
  if public.app_attest_take_challenge(lpad(to_hex(101), 64, 'b'), 'assert') then
    raise exception 'FAIL: an expired challenge was taken';
  end if;
  execute 'reset role';
  passed := array_append(passed, 'at most 40 live challenges per account; expired ones are refused and cleared'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
