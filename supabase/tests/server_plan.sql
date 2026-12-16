do $$
declare
  paid uuid := gen_random_uuid();
  lapsed uuid := gen_random_uuid();
  refunded uuid := gen_random_uuid();
  free uuid := gen_random_uuid();
  forever uuid := gen_random_uuid();
  res text;
  st record;
  n bigint;
  ok boolean;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role)
    select u, u || '@rules.invalid', 'authenticated', 'authenticated' from unnest(array[paid, lapsed, refunded, free, forever]) u;

  execute 'set local role service_role';
  res := public.apple_claim(paid, 'o-paid', 't-paid', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '20 days', null);
  if res <> 'ok' then raise exception 'FAIL: claim answered %', res; end if;
  res := public.apple_claim(lapsed, 'o-lapsed', 't-lapsed', 'backroom.lantern.month', 'pro', 'Production', now() - interval '40 days', now() - interval '10 days', null);
  if res <> 'ok' then raise exception 'FAIL: claim answered %', res; end if;
  res := public.apple_claim(refunded, 'o-ref', 't-ref', 'backroom.lantern.year', 'pro', 'Production', now(), now() + interval '300 days', now());
  if res <> 'ok' then raise exception 'FAIL: claim answered %', res; end if;
  res := public.apple_claim(forever, 'o-keep', 't-keep', 'backroom.lantern.keep', 'lifetime', 'Production', now(), null, null);
  if res <> 'ok' then raise exception 'FAIL: claim answered %', res; end if;
  if not public.has_pro(paid) then raise exception 'FAIL: a live subscription is not Pro'; end if;
  if not public.has_pro(forever) then raise exception 'FAIL: a lifetime purchase is not Pro'; end if;
  if public.has_pro(lapsed) then raise exception 'FAIL: an expired subscription is still Pro'; end if;
  if public.has_pro(refunded) then raise exception 'FAIL: a refunded purchase is still Pro'; end if;
  if public.has_pro(free) then raise exception 'FAIL: an account that never paid is Pro'; end if;
  if public.has_pro(null) then raise exception 'FAIL: no account is Pro'; end if;
  execute 'reset role';
  passed := array_append(passed, 'has_pro follows the recorded purchases: live and lifetime yes; expired, refunded and never paid no'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', paid, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select * into st from public.lantern_status();
  if st.level <> 'dated' or st.until is null or st.sandbox then raise exception 'FAIL: lantern_status for a payer gave %', row_to_json(st); end if;
  begin
    ok := public.has_pro(paid);
    raise exception 'FAIL: a signed-in user can call has_pro for anyone';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', lapsed, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select * into st from public.lantern_status();
  if st.level <> 'none' or st.until is not null then raise exception 'FAIL: lantern_status after the subscription ended gave %', row_to_json(st); end if;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', forever, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select * into st from public.lantern_status();
  if st.level <> 'lasting' then raise exception 'FAIL: lantern_status for lifetime gave %', row_to_json(st); end if;
  execute 'reset role';
  passed := array_append(passed, 'lantern_status tells a signed-in user only their own plan'::text);

  perform set_config('request.jwt.claims', '', true);
  execute 'set local role anon';
  begin
    select * into st from public.lantern_status();
    raise exception 'FAIL: a signed-out visitor can call lantern_status';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    select * into st from public.lantern_status();
    raise exception 'FAIL: lantern_status answered with no account';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'lantern_status needs a signed-in account'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', free, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    perform public.submit_clean_map(null, null, 'song' || chr(10) || 'artist', 200000, 'print', '[{"start": 1, "end": 2}]'::jsonb, 1, 1);
    raise exception 'FAIL: a free account can share a clean map';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', paid, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.submit_clean_map(null, null, 'song' || chr(10) || 'artist', 200000, 'print', '[{"start": 1, "end": 2}]'::jsonb, 1, 1);
  select count(*) into n from public.find_clean_maps(null, 'song' || chr(10) || 'artist', 200000);
  if n <> 1 then raise exception 'FAIL: a Pro account finds % shared clean maps', n; end if;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', lapsed, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.find_clean_maps(null, 'song' || chr(10) || 'artist', 200000);
  if n <> 0 then raise exception 'FAIL: an expired subscription still finds % shared clean maps', n; end if;
  execute 'reset role';
  passed := array_append(passed, 'shared clean maps are Pro on the server: free and expired accounts neither find nor share them'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
