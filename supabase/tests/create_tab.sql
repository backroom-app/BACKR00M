do $$
declare
  a uuid := gen_random_uuid();
  u uuid := gen_random_uuid();
  ud uuid;
  w uuid := gen_random_uuid();
  wd uuid;
  ok boolean;
  sl uuid;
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
  begin
    insert into public.reports (track_id, reason, created_at, status)
      select id, 'spam', '2000-01-01', 'dismissed' from public.tracks where drop_id = dr;
    raise exception 'FAIL: the app chose a report''s time and status';
  exception when insufficient_privilege then null;
  end;
  insert into public.reports (track_id, reason) select id, 'spam' from public.tracks where drop_id = dr;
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

  execute 'set local role service_role';
  ok := public.begin_account_delete(u);
  execute 'reset role';
  if ok then raise exception 'FAIL: an account was let into deletion while an upload link it just got may still be used'; end if;
  insert into auth.users (id, email, aud, role) values (w, w || '@rules.invalid', 'authenticated', 'authenticated');
  insert into public.drops (owner, title) values (w, 'Old') returning id into wd;
  execute 'set local role service_role';
  ok := public.begin_account_delete(w);
  execute 'reset role';
  if not ok then raise exception 'FAIL: an account with no recent uploads could not start deletion'; end if;
  begin
    insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (wd, w, 'Late', 'u/' || w || '/late', 'audio/mpeg', 1);
    raise exception 'FAIL: an upload started while the account was being deleted';
  exception when check_violation then null;
  end;
  execute 'set local role authenticated';
  perform set_config('request.jwt.claims', json_build_object('sub', w, 'role', 'authenticated')::text, true);
  begin
    perform public.begin_account_delete(w);
    raise exception 'FAIL: the app could start account deletion directly';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  perform set_config('request.jwt.claims', '', true);
  passed := array_append(passed, 'account deletion waits out fresh upload links and no upload starts once it begins'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    truncate public.social_settings;
    raise exception 'FAIL: a signed-in user could empty a whole table';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.share_links (drop_id, token) values (dr, 'aaaa');
    raise exception 'FAIL: a share link took a token the app chose';
  exception when insufficient_privilege then null;
  end;
  insert into public.share_links (drop_id) values (dr) returning id into sl;
  begin
    update public.share_links set drop_id = gen_random_uuid() where id = sl;
    raise exception 'FAIL: a share link could be moved to another album';
  exception when insufficient_privilege then null;
  end;
  update public.tracks set artist_text = 'Someone', duration_s = 200 where drop_id = dr;
  begin
    update public.tracks set artist_text = repeat('x', 100000) where drop_id = dr;
    raise exception 'FAIL: a 100 KB artist name was saved on a track';
  exception when check_violation then null;
  end;
  begin
    update public.tracks set duration_s = -5 where drop_id = dr;
    raise exception 'FAIL: a negative track length was saved';
  exception when check_violation then null;
  end;
  execute 'reset role';
  perform set_config('request.jwt.claims', '', true);
  passed := array_append(passed, 'the app cannot empty tables, pick share tokens or move share links'::text);
  passed := array_append(passed, 'track artist names and lengths stay in range'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
