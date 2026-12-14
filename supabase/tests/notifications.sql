do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  n int;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated'),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated');

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.notifications (client_id, kind, ready_at, payload)
    values ('recap-2026-12-14', 'past_recap', now(), '{"album": "SOS", "artist": "SZA", "plays": 12, "time": "40m"}');
  select count(*) into n from public.notifications;
  if n <> 1 then raise exception 'FAIL: a user cannot read back their own notification'; end if;
  insert into public.notifications (client_id, kind, ready_at, payload)
    values ('recap-2026-12-14', 'past_recap', now(), '{"album": "SOS"}')
    on conflict (user_id, client_id) do nothing;
  select count(*) into n from public.notifications;
  if n <> 1 then raise exception 'FAIL: one id was saved twice for one user'; end if;
  begin
    insert into public.notifications (client_id, kind, ready_at, payload) values ('fake-reaction', 'reaction', now(), '{}');
    raise exception 'FAIL: a user made a reaction notification for themselves';
  exception when insufficient_privilege or check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'a user saves and reads their own recap notifications, one row per id, and makes no other kind'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.notifications;
  if n <> 0 then raise exception 'FAIL: one user reads another user''s notifications'; end if;
  begin
    insert into public.notifications (user_id, client_id, kind, ready_at, payload) values (a, 'forged', 'past_recap', now(), '{}');
    raise exception 'FAIL: one user wrote a notification into another user''s list';
  exception when insufficient_privilege then null;
  end;
  update public.notifications set seen_at = now() where user_id = a;
  begin
    delete from public.notifications where user_id = a;
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  select count(*) into n from public.notifications where user_id = a and payload->>'album' = 'SOS' and seen_at is null;
  if n <> 1 then raise exception 'FAIL: one user changed or deleted another user''s notification'; end if;
  passed := array_append(passed, 'another user neither reads, writes, changes nor deletes them'::text);

  execute 'set local role anon';
  begin
    perform 1 from public.notifications;
    raise exception 'FAIL: signed-out visitors read notifications';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'signed-out visitors cannot read them'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
