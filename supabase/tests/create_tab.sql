do $$
declare
  a uuid := gen_random_uuid();
  u uuid := gen_random_uuid();
  ud uuid;
  dr uuid;
  n int;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values (a, a || '@rules.invalid', 'authenticated', 'authenticated');
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.drops (title, created_at) values ('Demos', '2000-01-01') returning id into dr;
  begin
    update public.drops set created_at = '2000-01-01' where id = dr;
    raise exception 'FAIL: an album''s creation time could be changed from the app';
  exception when insufficient_privilege then null;
  end;
  update public.drops set title = 'Demos 2' where id = dr;
  execute 'reset role';
  select count(*) into n from public.drops where owner = a and created_at < now() - interval '1 minute';
  if n <> 0 then raise exception 'FAIL: an album was backdated past the hourly limit'; end if;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, a, 'T', 'u/x/' || dr, 'audio/mpeg', 1);
  execute 'set local role authenticated';
  insert into public.reports (track_id, reason, created_at, status)
    select id, 'spam', '2000-01-01', 'dismissed' from public.tracks where drop_id = dr;
  execute 'reset role';
  select count(*) into n from public.reports where reporter = a and status = 'open' and created_at > now() - interval '1 minute';
  if n <> 1 then raise exception 'FAIL: a report was backdated or filed already closed'; end if;
  passed := array_append(passed, 'albums and reports carry the server''s time, reports start open'::text);

  insert into auth.users (id, email, aud, role) values (u, u || '@rules.invalid', 'authenticated', 'authenticated');
  perform set_config('request.jwt.claims', '', true);
  insert into public.drops (owner, title) values (u, 'Big') returning id into ud;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values
    (ud, u, 'One', 'u/' || u || '/1', 'audio/mpeg', 524288000),
    (ud, u, 'Two', 'u/' || u || '/2', 'audio/mpeg', 524288000);
  begin
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (ud, u, 'Three', 'u/' || u || '/3', 'audio/mpeg', 524288000);
    raise exception 'FAIL: a third 500 MB upload was let in on a 1 GB plan';
  exception when check_violation then null;
  end;
  passed := array_append(passed, 'the database refuses an upload past the storage plan, however many start at once'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
