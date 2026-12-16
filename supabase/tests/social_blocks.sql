do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  n int;
  who uuid;
  name text;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated'),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated'),
    (c, c || '@rules.invalid', 'authenticated', 'authenticated');
  insert into public.profiles (id, handle, display_name) values (b, 'bea_' || left(b::text, 8), 'Bea')
    on conflict (id) do update set handle = excluded.handle, display_name = excluded.display_name;
  insert into public.friendships (requester, addressee, status, accepted_at) values (a, b, 'accepted', now());
  insert into public.messages (sender, recipient, body) values (b, a, 'hi');

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  insert into public.blocks (blocked) values (b);
  execute 'reset role';
  select count(*) into n from public.friendships where (requester = a and addressee = b) or (requester = b and addressee = a);
  if n <> 0 then raise exception 'FAIL: blocking a friend kept the friendship'; end if;
  passed := array_append(passed, 'blocking ends the friendship'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.profiles where id = a;
  if n <> 0 then raise exception 'FAIL: the blocked person still sees the blocker''s profile'; end if;
  select count(*) into n from public.messages where sender = a or recipient = a;
  if n <> 0 then raise exception 'FAIL: the blocked person still reads the chat'; end if;
  begin
    insert into public.messages (recipient, body) values (a, 'still there?');
    raise exception 'FAIL: the blocked person sent a message';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.friendships (addressee) values (a);
    raise exception 'FAIL: the blocked person sent a friend request';
  exception when insufficient_privilege then null;
  end;
  select count(*) into n from public.blocked_people();
  if n <> 0 then raise exception 'FAIL: the blocked person can see who blocked them'; end if;
  delete from public.blocks where blocker = a;
  execute 'reset role';
  select count(*) into n from public.blocks where blocker = a and blocked = b;
  if n <> 1 then raise exception 'FAIL: the blocked person lifted the block'; end if;
  passed := array_append(passed, 'the blocked person cannot see, message, ask or unblock'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.profiles where id = b;
  if n <> 0 then raise exception 'FAIL: the blocker still sees the blocked profile'; end if;
  select count(*) into n from public.messages where sender = b or recipient = b;
  if n <> 0 then raise exception 'FAIL: the blocker still reads the blocked person''s messages'; end if;
  select p.id, p.display_name into who, name from public.blocked_people() p;
  if who is distinct from b or name is distinct from 'Bea' then
    raise exception 'FAIL: the Unblock list does not name the blocked person (got % %)', who, name;
  end if;
  begin
    insert into public.blocks (blocked) values (a);
    raise exception 'FAIL: someone blocked themselves';
  exception when check_violation then null;
  end;
  begin
    insert into public.blocks (blocker, blocked) values (c, b);
    raise exception 'FAIL: someone filed a block in another person''s name';
  exception when insufficient_privilege then null;
  end;
  delete from public.blocks where blocked = b;
  select count(*) into n from public.profiles where id = b;
  if n <> 1 then raise exception 'FAIL: unblocking did not bring the profile back'; end if;
  select count(*) into n from public.blocked_people();
  if n <> 0 then raise exception 'FAIL: the Unblock list kept an unblocked person'; end if;
  execute 'reset role';
  passed := array_append(passed, 'the blocker sees nothing of them, lists them to unblock, and unblocking undoes it'::text);

  execute 'set local role anon';
  begin
    perform public.blocked_people();
    raise exception 'FAIL: a signed-out visitor read a block list';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'signed-out visitors have no block list'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
