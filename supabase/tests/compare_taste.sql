do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  g uuid := gen_random_uuid();
  f uuid := gen_random_uuid();
  got jsonb;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role)
    select u, u || '@rules.invalid', 'authenticated', 'authenticated' from unnest(array[a, b, c, g, f]) u;
  insert into public.friendships (requester, addressee, status, accepted_at) values
    (a, b, 'accepted', now()), (a, g, 'accepted', now()), (a, f, 'accepted', now());
  insert into public.plays (user_id, title, artist, seconds, played_at)
    select a, 'Saturn', 'SZA', 180, now() - interval '1 day' from generate_series(1, 15)
    union all select a, 'Espresso', 'Sabrina Carpenter', 180, now() - interval '2 days' from generate_series(1, 10)
    union all select a, 'Secret Song', 'Only Mine', 180, now() - interval '2 days' from generate_series(1, 5)
    union all select a, 'Old', 'Long Ago', 180, now() - interval '120 days' from generate_series(1, 50)
    union all select b, 'Saturn', 'sza', 180, now() - interval '3 days' from generate_series(1, 12)
    union all select b, 'Kill Bill', 'SZA', 180, now() - interval '3 days' from generate_series(1, 8)
    union all select b, 'Private Thing', 'Only Theirs', 180, now() - interval '3 days' from generate_series(1, 9)
    union all select g, 'Saturn', 'SZA', 180, now() - interval '1 day' from generate_series(1, 30)
    union all select f, 'Saturn', 'SZA', 180, now() - interval '1 day' from generate_series(1, 5);
  insert into public.social_settings (user_id, ghost_until) values (g, now() + interval '1 hour')
    on conflict (user_id) do update set ghost_until = excluded.ghost_until;

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  got := public.compare_taste(b);
  execute 'reset role';
  if got->>'status' <> 'ok' then raise exception 'FAIL: two friends with enough plays got %', got; end if;
  if (got->>'score')::int not between 1 and 99 then raise exception 'FAIL: a partial match scored %', got->>'score'; end if;
  if jsonb_array_length(got->'artists') <> 1 or got->'artists'->0->>'name' not in ('SZA', 'sza') then
    raise exception 'FAIL: shared artists should be only SZA (case ignored), got %', got->'artists';
  end if;
  if jsonb_array_length(got->'songs') <> 1 or lower(got->'songs'->0->>'title') <> 'saturn' then
    raise exception 'FAIL: shared songs should be only Saturn, got %', got->'songs';
  end if;
  if got::text ~* 'Only Theirs|Private Thing|Only Mine|Secret Song|Long Ago' then
    raise exception 'FAIL: the answer shows something only one of them played, or a play older than 90 days: %', got;
  end if;
  if got::text ~ '"(plays|count|mine|theirs)"' then raise exception 'FAIL: the answer shows play counts: %', got; end if;
  passed := array_append(passed, 'friends get a score and only what they share, from the last 90 days, no counts'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  if (public.compare_taste(a)->>'score') <> (got->>'score') then raise exception 'FAIL: the score differs by who asks'; end if;
  execute 'reset role';
  passed := array_append(passed, 'the score is the same from both sides'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  if public.compare_taste(g)->>'status' <> 'ghost' then raise exception 'FAIL: a friend in ghost mode was compared'; end if;
  if public.compare_taste(f)->>'status' <> 'few' then raise exception 'FAIL: a friend with 5 plays was compared'; end if;
  begin
    perform public.compare_taste(c);
    raise exception 'FAIL: someone compared taste with a stranger';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.compare_taste(a);
    raise exception 'FAIL: someone compared taste with themselves';
  exception when insufficient_privilege then null;
  end;
  insert into public.blocks (blocked) values (b);
  begin
    perform public.compare_taste(b);
    raise exception 'FAIL: someone compared taste with a person they blocked';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'ghost mode, too few plays, strangers, yourself and blocks give no comparison'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', g, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  if public.compare_taste(a)->>'status' <> 'ghost' then raise exception 'FAIL: someone in ghost mode compared their own taste'; end if;
  execute 'reset role';
  execute 'set local role anon';
  begin
    perform public.compare_taste(a);
    raise exception 'FAIL: a signed-out visitor compared taste';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'your own ghost mode and signed-out visitors get nothing'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
