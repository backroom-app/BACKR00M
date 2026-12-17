do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  n int;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated'),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated'),
    (c, c || '@rules.invalid', 'authenticated', 'authenticated');
  insert into public.friendships (requester, addressee, status, accepted_at) values (a, b, 'accepted', now());

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.messages (recipient, song_title, song_artist, song_id, client_key)
    values (b, 'Saturn', 'SZA', '1694344477', 'send-1');
  insert into public.messages (recipient, body, song_title, song_artist, song_id, client_key)
    values (b, 'the bridge', 'Saturn', 'SZA', '1694344477', 'send-2');
  insert into public.messages (recipient, body, client_key) values (b, 'are you going?', 'send-3');
  insert into public.messages (recipient, song_title, song_artist, song_id, client_key)
    values (b, 'Saturn', 'SZA', '1694344477', 'send-1')
    on conflict (sender, client_key) do nothing;
  select count(*) into n from public.messages where sender = a;
  if n <> 3 then raise exception 'FAIL: a song sent without words, or a retried send, did not land exactly once (got %)', n; end if;
  execute 'reset role';
  select count(*) into n from public.notifications where user_id = b;
  if n <> 0 then raise exception 'FAIL: a sent song or chat message made an Inbox reaction row'; end if;
  passed := array_append(passed, 'a friend sends a song with or without words, and a retry with the same key is kept once'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    insert into public.messages (recipient, client_key) values (b, 'empty');
    raise exception 'FAIL: an empty message (no words, reaction or song) was kept';
  exception when check_violation then null;
  end;
  begin
    insert into public.messages (recipient, song_id, body) values (b, '1694344477', 'id alone');
    raise exception 'FAIL: a song id without its title and artist was kept';
  exception when check_violation then null;
  end;
  begin
    insert into public.messages (recipient, song_title, song_artist, song_id) values (b, 'Saturn', 'SZA', 'not-a-number');
    raise exception 'FAIL: a song id that is not an Apple catalog number was kept';
  exception when check_violation then null;
  end;
  begin
    insert into public.messages (recipient, song_title, song_artist, song_id) values (c, 'Saturn', 'SZA', '1694344477');
    raise exception 'FAIL: a song was sent to someone who is not a friend';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.messages (recipient, body, client_key) values (b, 'x', repeat('k', 101));
    raise exception 'FAIL: a send key longer than the app makes was kept';
  exception when check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'no empty messages, no song id without its song, catalog numbers only, friends only'::text);

  insert into public.social_settings (user_id, who_can_message) values (b, 'nobody')
    on conflict (user_id) do update set who_can_message = 'nobody';
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    insert into public.messages (recipient, song_title, song_artist, song_id) values (b, 'Good Luck, Babe!', 'Chappell Roan', '1738363766');
    raise exception 'FAIL: a song reached someone who takes messages from nobody';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'a song send follows Messages from (nobody stops it)'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.messages where recipient = b and song_id = '1694344477';
  if n <> 2 then raise exception 'FAIL: the friend cannot read the songs sent to them (got %)', n; end if;
  execute 'reset role';
  passed := array_append(passed, 'the friend reads the songs sent to them'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
