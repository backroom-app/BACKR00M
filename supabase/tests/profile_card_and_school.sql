do $$
declare
  a uuid := gen_random_uuid(); c uuid := gen_random_uuid(); b uuid := gen_random_uuid();
  wk date := (now() at time zone 'utc')::date - 7;
  n bigint; t text; dr uuid; tr uuid;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated'), (b, b || '@rules.invalid', 'authenticated', 'authenticated'),
    (c, c || '@rules.invalid', 'authenticated', 'authenticated');
  update public.profiles set handle = 'fix_a', school = 'Lincoln High' where id = a;
  update public.profiles set handle = 'fix_b', school = 'Lincoln High' where id = b;
  update public.profiles set handle = 'fix_c', school = 'Roosevelt High' where id = c;
  insert into public.friendships (requester, addressee, status, accepted_at) values (a, b, 'accepted', now());
  insert into public.listening_now (user_id, title, artist) values (a, 'Saturn', 'SZA');
  insert into public.school_weeks values ('Roosevelt High', wk, 1), ('Lincoln High', wk, 2);
  insert into public.school_tracks values ('Roosevelt High', wk, 1, 'Snooze', 'SZA', 3, null, array[c]),
                                          ('Lincoln High', wk, 1, 'Saturn', 'SZA', 3, null, array[a, b]);
  insert into public.school_listeners values ('Roosevelt High', wk, 'SZA', 1, c, 1, 3, 600, '[]'),
                                             ('Lincoln High', wk, 'SZA', 1, b, 1, 3, 600, '[]');
  insert into public.drops (owner, title) values (c, 'C drop') returning id into dr;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded) values (dr, c, 'C', 'u/c/1', 'audio/mpeg', 1, true) returning id into tr;

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from (select id, handle, display_name, profile_song, favorites from public.profiles where id <> a) s;
  if n <> 2 then raise exception 'FAIL: the app''s profile card query broke (% rows)', n; end if;
  begin
    perform school from public.profiles where id = c;
    raise exception 'FAIL: another user''s school is still readable';
  exception when insufficient_privilege then null;
  end;
  begin
    perform created_at from public.profiles where id = c;
    raise exception 'FAIL: another user''s sign-up time is still readable';
  exception when insufficient_privilege then null;
  end;
  update public.profiles set profile_song = '{"title":"Saturn","artist":"SZA"}', favorites = '[{"title":"Saturn","artist":"SZA"}]' where id = a;
  get diagnostics n = row_count;
  if n <> 1 then raise exception 'FAIL: saving my profile song and favorites broke'; end if;
  begin
    update public.profiles set school = 'Roosevelt High' where id = a;
    raise exception 'FAIL: school can still be set directly';
  exception when insufficient_privilege then null;
  end;
  if public.my_school() is distinct from 'Lincoln High' then raise exception 'FAIL: my_school() does not read my own school'; end if;
  select count(*) into n from public.school_listeners;
  if n <> 1 then raise exception 'FAIL: a long-time member lost their school rankings (% rows)', n; end if;
  passed := array_append(passed, 'strangers see only the public card; my own profile song, favorites and school still work'::text);

  perform public.set_school('Roosevelt High');
  if public.my_school() <> 'Roosevelt High' then raise exception 'FAIL: set_school did not save'; end if;
  select count(*) into n from public.school_listeners where user_id = c;
  if n <> 0 then raise exception 'FAIL: switching school shows that school''s current listeners'; end if;
  select count(*) into n from public.school_chart();
  if n <> 0 then raise exception 'FAIL: switching school shows that school''s current chart'; end if;
  select count(*) into n from public.school_weeks;
  if n <> 0 then raise exception 'FAIL: switching school shows that school''s current week'; end if;
  begin
    perform public.set_school('Lincoln High');
    raise exception 'FAIL: school could be switched again right away';
  exception when check_violation then null;
  end;
  passed := array_append(passed, 'a new school member sees only weeks that start after they joined, and can switch once a month'::text);

  insert into public.plays (title, artist, seconds) values ('Saturn', 'SZA', 100);
  insert into public.messages (recipient, body) values (b, 'hi');
  insert into public.reports (track_id, reason) values (tr, 'spam');
  begin
    perform nextval('public.plays_id_seq');
    raise exception 'FAIL: signed-in users can still use the plays sequence';
  exception when insufficient_privilege then null;
  end;
  begin
    delete from public.plays where user_id = a;
    raise exception 'FAIL: plays delete is still granted';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'plays, messages and reports still save with identity columns after sequence rights are gone'::text);

  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
  execute 'set local role anon';
  begin
    perform public.song_json_ok('{}');
    raise exception 'FAIL: anon can still call song_json_ok';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  execute 'create function public.fresh_probe_fn() returns int language sql as ''select 1''';
  if has_function_privilege('anon', 'public.fresh_probe_fn()', 'EXECUTE') or has_function_privilege('authenticated', 'public.fresh_probe_fn()', 'EXECUTE') then
    raise exception 'FAIL: a new function is still callable by default';
  end if;
  passed := array_append(passed, 'new functions are callable by nobody until granted'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
