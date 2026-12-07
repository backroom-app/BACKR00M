do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  f uuid := gen_random_uuid();
  y uuid := gen_random_uuid();
  n int;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated'),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated'),
    (c, c || '@rules.invalid', 'authenticated', 'authenticated'),
    (f, f || '@rules.invalid', 'authenticated', 'authenticated'),
    (y, y || '@rules.invalid', 'authenticated', 'authenticated');

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.listening_now (title, artist) values ('Saturn', 'SZA');
  insert into public.plays (title, artist, seconds) values ('Saturn', 'SZA', 186);
  begin
    insert into public.plays (title, artist, seconds, played_at) values ('Saturn', 'SZA', 186, now() + interval '1 day');
    raise exception 'FAIL: a play was dated in the future';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.plays (title, artist, seconds, played_at) values ('Saturn', 'SZA', 186, now() - interval '30 days');
    raise exception 'FAIL: a play was backdated past the recap week';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.plays (title, artist, seconds) select 'Saturn', 'SZA', 86400 from generate_series(1, 3);
    raise exception 'FAIL: more listening than two days hold was saved';
  exception when check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'plays must be from the last two days and can''t add up to more time than that'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.friendships (addressee) values (b);
  select count(*) into n from public.listening_now where user_id = b;
  if n <> 0 then raise exception 'FAIL: a pending request already shows listening'; end if;
  update public.friendships set status = 'accepted' where requester = a and addressee = b;
  execute 'reset role';
  select count(*) into n from public.friendships where requester = a and status = 'accepted';
  if n <> 0 then raise exception 'FAIL: the requester accepted their own request'; end if;
  passed := array_append(passed, 'a request needs the other person to accept'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  update public.friendships set status = 'accepted', accepted_at = now() where requester = a and addressee = b;
  execute 'reset role';

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.listening_now where user_id = b;
  if n <> 1 then raise exception 'FAIL: a friend cannot see listening'; end if;
  select count(*) into n from public.plays where user_id = b;
  if n <> 0 then raise exception 'FAIL: a friend can read the raw plays'; end if;
  execute 'reset role';
  passed := array_append(passed, 'friends see each other''s listening, never the raw plays'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.listening_now where user_id = b;
  if n <> 0 then raise exception 'FAIL: a stranger sees listening'; end if;
  select count(*) into n from public.friendships;
  if n <> 0 then raise exception 'FAIL: a stranger sees other people''s friendships'; end if;
  select count(*) into n from public.plays;
  if n <> 0 then raise exception 'FAIL: a stranger reads plays'; end if;
  begin
    insert into public.friendships (addressee, status) values (b, 'accepted');
    raise exception 'FAIL: a stranger made themselves a friend without asking';
  exception when insufficient_privilege or check_violation then null;
  end;
  begin
    insert into public.friendships (requester, addressee) values (a, c);
    raise exception 'FAIL: a stranger sent a request in someone else''s name';
  exception when insufficient_privilege or check_violation then null;
  end;
  begin
    insert into public.listening_now (user_id, title, artist) values (b, 'Fake', 'Fake');
    raise exception 'FAIL: a stranger wrote someone else''s listening';
  exception when insufficient_privilege or check_violation or unique_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'strangers see no listening, plays or friendships and can''t fake a friendship'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.social_settings (ghost_until) values (now() + interval '1 hour');
  begin
    insert into public.plays (title, artist, seconds) values ('Espresso', 'Sabrina Carpenter', 175);
    raise exception 'FAIL: plays were saved during ghost mode';
  exception when insufficient_privilege or check_violation then null;
  end;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.listening_now where user_id = b;
  if n <> 0 then raise exception 'FAIL: ghost mode still shows listening'; end if;
  execute 'reset role';
  update public.social_settings set ghost_until = null where user_id = b;
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.listening_now where user_id = b;
  if n <> 0 then raise exception 'FAIL: the song from before ghost mode showed again when it ended'; end if;
  execute 'reset role';
  passed := array_append(passed, 'ghost mode hides listening and saves no plays'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.blocks (blocked) values (b);
  select count(*) into n from public.listening_now where user_id = b;
  if n <> 0 then raise exception 'FAIL: listening shows after a block'; end if;
  select count(*) into n from public.profiles where id = b;
  if n <> 0 then raise exception 'FAIL: the blocker still sees the blocked profile'; end if;
  execute 'reset role';
  select count(*) into n from public.friendships where (requester = a and addressee = b) or (requester = b and addressee = a);
  if n <> 0 then raise exception 'FAIL: a block did not end the friendship'; end if;
  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.profiles where id = a;
  if n <> 0 then raise exception 'FAIL: the blocked person still sees the blocker''s profile'; end if;
  begin
    insert into public.friendships (addressee) values (a);
    raise exception 'FAIL: the blocked person could send a new request';
  exception when insufficient_privilege or check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'a block ends the friendship and hides both people from each other'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.social_settings (friend_requests) values (false);
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    insert into public.friendships (addressee) values (c);
    raise exception 'FAIL: a request reached someone who turned requests off';
  exception when insufficient_privilege or check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'friend requests off means no requests arrive'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  update public.profiles set display_name = 'Sam', profile_song = '{"title": "Saturn", "artist": "SZA"}',
    favorites = '[{"title": "A", "artist": "W"}, {"title": "B", "artist": "X"}, {"title": "C", "artist": "Y"}, {"title": "D", "artist": "Z"}]' where id = c;
  get diagnostics n = row_count;
  if n <> 1 then raise exception 'FAIL: someone could not fill in their own profile'; end if;
  begin
    update public.profiles set favorites = '[1, 2, 3, 4, 5]' where id = c;
    raise exception 'FAIL: a profile took more than four favorites';
  exception when check_violation then null;
  end;
  begin
    update public.profiles set profile_song = '{"title": 7}' where id = c;
    raise exception 'FAIL: a profile song without a title and artist was saved';
  exception when check_violation then null;
  end;
  begin
    update public.profiles set profile_song = jsonb_build_object('title', 'T', 'artist', 'A', 'x', repeat('x', 100000)) where id = c;
    raise exception 'FAIL: a 100 KB profile song was saved';
  exception when check_violation then null;
  end;
  begin
    update public.profiles set favorites = '[1, {}]' where id = c;
    raise exception 'FAIL: favorites that are not songs were saved';
  exception when check_violation then null;
  end;
  update public.profiles set display_name = 'Hacked' where id = a;
  execute 'reset role';
  select count(*) into n from public.profiles where id = a and display_name = 'Hacked';
  if n <> 0 then raise exception 'FAIL: someone changed another person''s profile'; end if;
  passed := array_append(passed, 'each person fills in only their own profile: one song and up to four favorites, each a title and artist'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    perform public.are_friends(a, b);
    raise exception 'FAIL: the friend check is still callable from the app';
  exception when undefined_function or insufficient_privilege then null;
  end;
  begin
    perform social_private.are_friends(a, b);
    raise exception 'FAIL: the friend check can be called by name from the app';
  exception when insufficient_privilege then null;
  end;
  begin
    perform social_private.is_blocked(a, b);
    raise exception 'FAIL: the block check can be called by name from the app';
  exception when insufficient_privilege then null;
  end;
  begin
    perform social_private.is_ghost(a);
    raise exception 'FAIL: the ghost check can be called by name from the app';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'helper checks are not callable from the app'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.friendships (addressee, created_at) values (b, '2000-01-01');
  execute 'reset role';
  select count(*) into n from public.friendships where requester = c and created_at < now() - interval '1 minute';
  if n <> 0 then raise exception 'FAIL: a friend request was backdated past the daily limit'; end if;
  passed := array_append(passed, 'friend requests carry the server''s time'::text);

  execute 'set local role anon';
  begin
    select count(*) into n from public.listening_now;
    raise exception 'FAIL: signed-out visitors can read listening';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'signed-out visitors read nothing'::text);

  insert into public.friendships (requester, addressee, status, accepted_at) values (c, f, 'accepted', now());
  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.blocks (blocked) values (y);
  begin
    update public.blocks set blocked = f where blocked = y;
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  select count(*) into n from public.friendships where (requester = c and addressee = f) or (requester = f and addressee = c);
  if n <> 0 and exists (select 1 from public.blocks where blocker = c and blocked = f) then
    raise exception 'FAIL: a block made by changing an old block kept the friendship';
  end if;
  passed := array_append(passed, 'changing a block cannot keep a friendship alive'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
