do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  dr uuid;
  used bigint;
  lim bigint;
  n bigint;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role, email_confirmed_at, is_anonymous) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated', now(), false),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated', null, false);
  insert into public.drops (owner, title) values (a, 'A') returning id into dr;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes)
    values (dr, a, 'T', 'u/' || a || '/' || dr || '/t', 'audio/mpeg', 400000000);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select s.used_bytes, s.limit_bytes into used, lim from public.my_storage() s;
  execute 'reset role';
  if used <> 400000000 or lim <> 1073741824 then
    raise exception 'FAIL: own numbers are % of %', used, lim;
  end if;
  passed := array_append(passed, 'a user reads their own used bytes and limit'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select s.used_bytes, s.limit_bytes into used, lim from public.my_storage() s;
  execute 'reset role';
  if used <> 0 or lim <> 0 then
    raise exception 'FAIL: another user sees % of % (A''s bytes leak or limit wrong)', used, lim;
  end if;
  passed := array_append(passed, 'another user sees only their own numbers, never someone else''s'::text);

  perform set_config('request.jwt.claims', '', true);
  execute 'set local role anon';
  begin
    select count(*) into n from public.my_storage();
    raise exception 'FAIL: signed-out visitors can call my_storage';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'signed-out visitors cannot call my_storage'::text);

  execute 'set local role authenticated';
  perform set_config('request.jwt.claims', json_build_object('role', 'authenticated')::text, true);
  select count(*) into n from public.my_storage();
  execute 'reset role';
  if n <> 0 then raise exception 'FAIL: a token with no user returns a row'; end if;
  passed := array_append(passed, 'a token with no user gets no row'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
