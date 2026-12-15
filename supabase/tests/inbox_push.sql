do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  tok_a text := repeat('a1', 32);
  tok_b text := repeat('b2', 32);
  recap bigint;
  n bigint;
  r record;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated'),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated'),
    (c, c || '@rules.invalid', 'authenticated', 'authenticated');

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.friendships (addressee) values (b);
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.notifications where kind = 'friend_request' and actor_id = a;
  if n <> 1 then raise exception 'FAIL: a friend request left % notices for the person asked', n; end if;
  update public.friendships set status = 'accepted', accepted_at = now() where requester = a and addressee = b;
  select count(*) into n from public.notifications where kind = 'friend_request';
  if n <> 0 then raise exception 'FAIL: an accepted request still shows as a request'; end if;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.notifications where kind = 'friend_accept' and actor_id = b;
  if n <> 1 then raise exception 'FAIL: the asker was not told the request was accepted'; end if;
  begin
    insert into public.notifications (kind, actor_id) values ('friend_request', c);
    raise exception 'FAIL: a user made a friend notice';
  exception when insufficient_privilege or check_violation then null;
  end;
  insert into public.friendships (addressee) values (c);
  delete from public.friendships where requester = a and addressee = c;
  execute 'reset role';
  select count(*) into n from public.notifications where user_id = c;
  if n <> 0 then raise exception 'FAIL: a cancelled request still notifies'; end if;
  passed := array_append(passed, 'friend requests and accepts become Inbox rows made only by the server; a cancel takes the row back'::text);

  insert into public.friendships (requester, addressee) values (c, a);
  insert into public.blocks (blocker, blocked) values (a, c);
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.notifications where actor_id = c;
  if n <> 0 then raise exception 'FAIL: a blocked person''s notice still shows'; end if;
  execute 'reset role';
  passed := array_append(passed, 'notices from blocked people do not show'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.register_push_device(tok_a, true);
  perform public.register_push_device(tok_a, true);
  begin
    perform public.register_push_device('not a token', false);
    raise exception 'FAIL: a malformed device token was saved';
  exception when sqlstate '22023' then null;
  end;
  begin
    select count(*) into n from public.push_devices;
    raise exception 'FAIL: signed-in users can read device tokens';
  exception when insufficient_privilege then null;
  end;
  begin
    perform * from public.pushes_due(10);
    raise exception 'FAIL: signed-in users can list pushes';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.register_push_device(tok_b, false);
  perform public.remove_push_device(tok_a);
  execute 'reset role';
  select count(*) into n from public.push_devices where token = tok_a and user_id = a;
  if n <> 1 then raise exception 'FAIL: one user removed another user''s device'; end if;
  passed := array_append(passed, 'each user saves only their own device tokens, nobody reads them'::text);

  insert into public.recaps (user_id, week_start, plays, seconds, sign, top_tracks, top_artists)
    values (a, current_date - 7, 5, 500, '{}', '[]', '[]'), (b, current_date - 7, 5, 500, '{}', '[]', '[]'),
           (b, current_date - 14, 5, 500, '{}', '[]', '[]');
  insert into public.notifications (user_id, kind, recap_id)
    select a, 'recap', id from public.recaps where user_id = a returning id into recap;
  insert into public.notifications (user_id, kind, recap_id, seen_at)
    select b, 'recap', id, now() from public.recaps where user_id = b and week_start = current_date - 7;
  insert into public.notifications (user_id, kind, recap_id, created_at)
    select b, 'recap', id, now() - interval '3 days' from public.recaps where user_id = b and week_start = current_date - 14;
  execute 'set local role service_role';
  select count(*) into n from public.pushes_due(100);
  if n <> 1 then raise exception 'FAIL: % pushes due (only the fresh, unseen recap should be)', n; end if;
  select * into r from public.pushes_due(100);
  if r.token <> tok_a or not r.sandbox or r.notification_id <> recap then raise exception 'FAIL: the push goes to the wrong device'; end if;
  perform public.pushes_sent(array[recap], array[tok_b]);
  select count(*) into n from public.pushes_due(100);
  if n <> 0 then raise exception 'FAIL: a sent push is due again'; end if;
  execute 'reset role';
  select count(*) into n from public.push_devices where token = tok_b;
  if n <> 0 then raise exception 'FAIL: a token Apple refused is kept'; end if;
  passed := array_append(passed, 'a ready recap is pushed once to the user''s devices; seen, old or sent ones are not; dead tokens are dropped'::text);

  raise notice 'ALL PASSED (%): %', cardinality(passed), array_to_string(passed, '; ');
end $$;
