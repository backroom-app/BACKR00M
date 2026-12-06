do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  d uuid := gen_random_uuid();
  week_end timestamptz := date_trunc('hour', now());
  n int;
  r public.recaps;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated'),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated'),
    (c, c || '@rules.invalid', 'authenticated', 'authenticated'),
    (d, d || '@rules.invalid', 'authenticated', 'authenticated');
  update public.profiles set school = 'Westview High' where id in (a, b, d);
  update public.profiles set school = 'Lincoln High' where id = c;
  insert into public.social_settings (user_id, school_rankings) values (b, false);

  insert into public.plays (user_id, title, artist, seconds, local_hour, played_at)
  select a, 'Saturn', 'SZA', 200, 1, week_end - interval '1 day' from generate_series(1, 6)
  union all select a, 'Espresso', 'Sabrina Carpenter', 170, 15, week_end - interval '2 days' from generate_series(1, 2)
  union all select a, 'Not Like Us', 'Kendrick Lamar', 270, 16, week_end - interval '3 days'
  union all select a, 'Birds of a Feather', 'Billie Eilish', 210, 17, week_end - interval '4 days'
  union all select a, 'Old Song', 'Old Artist', 200, 12, week_end - interval '20 days'
  union all select b, 'Pink Pony Club', 'Chappell Roan', 250, 14, week_end - interval '1 day' from generate_series(1, 6)
  union all select c, 'Too Sweet', 'Hozier', 250, 14, week_end - interval '1 day' from generate_series(1, 5)
  union all select d, 'Saturn', 'SZA', 200, 20, week_end - interval '1 day' from generate_series(1, 2);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    perform public.run_weekly_recap(week_end);
    raise exception 'FAIL: the app could run the weekly recap';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'only the server runs the weekly recap'::text);

  execute 'set local role service_role';
  n := public.run_weekly_recap(week_end);
  execute 'reset role';
  if n <> 3 then raise exception 'FAIL: expected 3 recaps (fewer than 5 plays gets none), got %', n; end if;
  execute 'set local role service_role';
  n := public.run_weekly_recap(week_end);
  execute 'reset role';
  if n <> 0 then raise exception 'FAIL: running twice made % more recaps', n; end if;
  select count(*) into n from public.plays where user_id = a and title = 'Old Song';
  if n <> 0 then raise exception 'FAIL: plays older than the recap week were kept'; end if;
  passed := array_append(passed, 'one recap per person per week, only with 5+ plays; older plays deleted'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.recaps;
  if n <> 1 then raise exception 'FAIL: a person reads % recaps instead of only their own', n; end if;
  select * into r from public.recaps;
  if r.sign->>'key' <> 'night_owl' then raise exception 'FAIL: late-night listener got sign %', r.sign; end if;
  if r.top_tracks->0->>'title' <> 'Saturn' or jsonb_array_length(r.top_tracks) <> 3 then
    raise exception 'FAIL: top 3 tracks wrong: %', r.top_tracks;
  end if;
  if r.top_artists->0->>'artist' <> 'SZA' or jsonb_array_length(r.top_artists) <> 4 then
    raise exception 'FAIL: top artists wrong: %', r.top_artists;
  end if;
  select count(*) into n from public.notifications where kind = 'recap' and recap_id = r.id and seen_at is null;
  if n <> 1 then raise exception 'FAIL: the recap did not land unseen in Inbox'; end if;
  begin
    insert into public.recaps (user_id, week_start, plays, seconds, sign, top_tracks, top_artists)
    values (a, current_date, 1, 1, '{}', '[]', '[]');
    raise exception 'FAIL: the app could write its own recap';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.school_tracks set plays = 999;
    raise exception 'FAIL: the app could change school rankings';
  exception when insufficient_privilege then null;
  end;
  passed := array_append(passed, 'recap has the sign, top 3 tracks and top artists; each person reads only their own; the app cannot write recaps or rankings'::text);

  select count(*) into n from public.school_chart() where title = 'Pink Pony Club';
  if n <> 0 then raise exception 'FAIL: an opted-out person''s plays reached the school chart'; end if;
  select count(*) into n from public.school_chart() where b = any(listeners);
  if n <> 0 then raise exception 'FAIL: an opted-out person is named on the school chart'; end if;
  select count(*) into n from public.school_listeners where user_id = b;
  if n <> 0 then raise exception 'FAIL: an opted-out person is in the artist listeners'; end if;
  select plays into n from public.school_chart() where title = 'Saturn';
  if n <> 8 then raise exception 'FAIL: Saturn should count 8 school plays, got %', n; end if;
  select count(*) into n from public.school_listeners where artist = 'SZA';
  if n <> 2 then raise exception 'FAIL: SZA should list 2 school listeners, got %', n; end if;
  select count(*) into n from public.school_chart() where title = 'Too Sweet';
  if n <> 0 then raise exception 'FAIL: another school''s chart shows'; end if;
  begin
    perform 1 from public.school_tracks;
    raise exception 'FAIL: the app reads the raw school chart, blocked people included';
  exception when insufficient_privilege then null;
  end;
  select students into n from public.school_weeks;
  if n <> 3 then raise exception 'FAIL: school size should be 3, got %', n; end if;
  execute 'reset role';
  passed := array_append(passed, 'school rankings leave out people who opted out and show only your own school'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', d, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.blocks (blocked) values (a);
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.school_listeners where user_id = d;
  if n <> 0 then raise exception 'FAIL: a blocker still shows in the blocked person''s artist listeners'; end if;
  select count(*) into n from public.school_chart() where d = any(listeners);
  if n <> 0 then raise exception 'FAIL: the school chart still names someone who blocked you'; end if;
  insert into public.social_settings (user_id, school_rankings) values (a, false);
  execute 'reset role';
  select count(*) into n from public.school_listeners where user_id = a;
  if n <> 0 then raise exception 'FAIL: turning rankings off left the person in the listeners'; end if;
  select count(*) into n from public.school_tracks where a = any(listeners);
  if n <> 0 then raise exception 'FAIL: turning rankings off left the person on the chart'; end if;
  passed := array_append(passed, 'a block hides listener rows; turning rankings off removes you at once'::text);

  delete from auth.users where id = d;
  select count(*) into n from public.school_tracks where d = any(listeners);
  if n <> 0 then raise exception 'FAIL: a deleted account is still named on the school chart'; end if;
  passed := array_append(passed, 'deleting an account takes it off the school chart'::text);

  execute 'set local role anon';
  begin
    select count(*) into n from public.recaps;
    raise exception 'FAIL: signed-out visitors can read recaps';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'signed-out visitors read nothing'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
