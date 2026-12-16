do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  d uuid := gen_random_uuid();
  e uuid := gen_random_uuid();
  n int;
  m bigint;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated'),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated'),
    (c, c || '@rules.invalid', 'authenticated', 'authenticated'),
    (d, d || '@rules.invalid', 'authenticated', 'authenticated'),
    (e, e || '@rules.invalid', 'authenticated', 'authenticated');
  insert into public.friendships (requester, addressee, status, accepted_at) values (a, b, 'accepted', now());

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.messages (recipient, body, song_title, song_artist) values (b, 'the bridge is SO good', 'Saturn', 'SZA');
  insert into public.messages (recipient, reaction, song_title, song_artist) values (b, '🔥', 'Saturn', 'SZA');
  insert into public.messages (recipient, body) values (b, 'are you going to the show?');
  insert into public.messages (recipient, body, created_at) values (b, 'backdated', '2000-01-01');
  select count(*) into n from public.messages where sender = a and created_at < now() - interval '1 minute';
  if n <> 0 then raise exception 'FAIL: a message was backdated past the daily limit'; end if;
  select count(*) into n from public.messages where sender = a;
  if n <> 4 then raise exception 'FAIL: the sender cannot read their own messages'; end if;
  execute 'reset role';
  passed := array_append(passed, 'friends send replies, reactions about a listen and chat messages'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.messages where recipient = b;
  if n <> 4 then raise exception 'FAIL: the friend cannot read messages sent to them'; end if;
  select count(*) into n from public.notifications where kind = 'reaction';
  if n <> 1 then raise exception 'FAIL: a reaction did not land in the friend''s Inbox (got %)', n; end if;
  select count(*) into n from public.notifications;
  if n <> 1 then raise exception 'FAIL: replies or chat messages landed in the Inbox'; end if;
  select id into m from public.notifications limit 1;
  update public.notifications set seen_at = now() where id = m;
  get diagnostics n = row_count;
  if n <> 1 then raise exception 'FAIL: the friend cannot mark a notification seen'; end if;
  begin
    update public.notifications set message_id = null where id = m;
    raise exception 'FAIL: a notification''s content could be changed from the app';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.notifications (user_id, kind) values (b, 'recap');
    raise exception 'FAIL: the app could write its own notification';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.messages set body = 'edited' where sender = a;
    raise exception 'FAIL: the recipient changed the sender''s message';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'only reactions reach the Inbox, the bell count is the unseen ones, only seen can change'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.messages;
  if n <> 0 then raise exception 'FAIL: a stranger reads other people''s messages'; end if;
  select count(*) into n from public.notifications;
  if n <> 0 then raise exception 'FAIL: a stranger reads other people''s notifications'; end if;
  begin
    insert into public.messages (recipient, body) values (b, 'hi');
    raise exception 'FAIL: a stranger messaged someone';
  exception when insufficient_privilege or check_violation then null;
  end;
  begin
    insert into public.messages (recipient, reaction, song_title, song_artist) values (b, '🔥', 'Saturn', 'SZA');
    raise exception 'FAIL: a stranger reacted to someone''s listen';
  exception when insufficient_privilege or check_violation then null;
  end;
  begin
    insert into public.messages (sender, recipient, body) values (a, b, 'fake');
    raise exception 'FAIL: a stranger sent a message in someone else''s name';
  exception when insufficient_privilege or check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'strangers can''t read, message or react'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    insert into public.messages (recipient) values (b);
    raise exception 'FAIL: an empty message was saved';
  exception when check_violation then null;
  end;
  begin
    insert into public.messages (recipient, reaction) values (b, '🔥');
    raise exception 'FAIL: a reaction without its song was saved';
  exception when check_violation then null;
  end;
  begin
    insert into public.messages (recipient, body) values (b, repeat('x', 2001));
    raise exception 'FAIL: a message over 2000 letters was saved';
  exception when check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'empty, songless reactions and overlong messages are refused'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.social_settings (who_can_message) values ('nobody');
  insert into public.listening_now (title, artist) values ('Good Luck, Babe!', 'Chappell Roan');
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    insert into public.messages (recipient, body) values (b, 'hello?');
    raise exception 'FAIL: a message reached someone who allows messages from nobody';
  exception when insufficient_privilege or check_violation then null;
  end;
  begin
    insert into public.messages (recipient, reaction, song_title, song_artist) values (b, '😭', 'not a song: call me back', 'tonight');
    raise exception 'FAIL: free text in a reaction''s song reached someone who allows messages from nobody';
  exception when insufficient_privilege or check_violation then null;
  end;
  begin
    insert into public.messages (recipient, reaction, song_title, song_artist) values (b, 'call me', 'Good Luck, Babe!', 'Chappell Roan');
    raise exception 'FAIL: a made-up reaction reached someone who allows messages from nobody';
  exception when insufficient_privilege or check_violation then null;
  end;
  insert into public.messages (recipient, reaction, song_title, song_artist) values (b, '😭', 'Good Luck, Babe!', 'Chappell Roan');
  insert into public.messages (recipient, reaction, song_title, song_artist) values (b, '🚫', 'Good Luck, Babe!', 'Chappell Roan');
  insert into public.messages (recipient, reaction, song_title, song_artist) values (b, '🤯', 'Good Luck, Babe!', 'Chappell Roan');
  execute 'reset role';
  update public.social_settings set who_can_message = 'friends' where user_id = b;
  passed := array_append(passed, 'the app''s no stamp (🚫) and mind-blown stamp (🤯) are on the server''s reaction list'::text);
  passed := array_append(passed, 'Messages from nobody stops texts and free text in reactions, friends can still react to the song playing'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.blocks (blocked) values (b);
  select count(*) into n from public.messages;
  if n <> 0 then raise exception 'FAIL: messages still show after a block'; end if;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.messages;
  if n <> 0 then raise exception 'FAIL: the blocked person still reads the chat'; end if;
  select count(*) into n from public.notifications;
  if n <> 0 then raise exception 'FAIL: the blocked person still sees the blocker''s reactions'; end if;
  begin
    insert into public.messages (recipient, body) values (a, 'why');
    raise exception 'FAIL: the blocked person could still message';
  exception when insufficient_privilege or check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'a block hides the chat and reactions both ways and stops new messages'::text);

  execute 'set local role anon';
  begin
    select count(*) into n from public.messages;
    raise exception 'FAIL: signed-out visitors can read messages';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'signed-out visitors read nothing'::text);

  insert into public.friendships (requester, addressee, status, accepted_at) values (d, e, 'accepted', now());
  perform set_config('request.jwt.claims', json_build_object('sub', d, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.messages (recipient, reaction, song_title, song_artist)
    select e, '🔥', 'Saturn ' || g, 'SZA' from generate_series(1, 100) g;
  begin
    insert into public.messages (recipient, reaction, song_title, song_artist) values (e, '🔥', 'Saturn 101', 'SZA');
    raise exception 'FAIL: one friend put more than 100 reactions a day in someone''s Inbox';
  exception when check_violation then null;
  end;
  insert into public.messages (recipient, body) values (e, 'still talking');
  execute 'reset role';
  passed := array_append(passed, 'one friend sends at most 100 reactions a day to the same person; chat goes on'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
