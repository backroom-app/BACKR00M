do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  d uuid := gen_random_uuid();
  e uuid := gen_random_uuid();
  x uuid;
  ids uuid[];
  dr uuid;
  tr uuid;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated'),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated'),
    (c, c || '@rules.invalid', 'authenticated', 'authenticated'),
    (d, d || '@rules.invalid', 'authenticated', 'authenticated'),
    (e, e || '@rules.invalid', 'authenticated', 'authenticated');
  insert into auth.users (email, aud, role)
    select gen_random_uuid() || '@rules.invalid', 'authenticated', 'authenticated' from generate_series(1, 100);

  perform set_config('request.jwt.claims', '', true);
  insert into public.plays (user_id, title, artist, seconds) values (b, 'S', 'A', 86400), (b, 'S', 'A', 86400), (b, 'S', 'A', 3600);
  insert into public.drops (owner, title) values (b, 'B') returning id into dr;
  insert into public.drops (owner, title) select b, 'B' || g from generate_series(2, 100) g;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes) values (dr, b, 'T', 'u/' || b || '/' || dr || '/t', 'audio/mpeg', 1) returning id into tr;
  insert into public.reports (reporter, track_id, reason) select b, tr, 'r' from generate_series(1, 5);
  insert into public.share_links (drop_id) select dr from generate_series(1, 50);
  insert into public.friendships (requester, addressee)
    select b, id from auth.users where id not in (a, b, c) limit 100;
  insert into public.messages (sender, recipient, body) select b, a, 'm' from generate_series(1, 2000);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    insert into public.plays (user_id, title, artist, seconds) values (b, 'S', 'A', 1);
    raise exception 'FAIL: a play was saved for someone else';
  exception
    when insufficient_privilege then null;
    when check_violation then raise exception 'FAIL: a stranger learned how much someone else listened';
  end;
  begin
    insert into public.reports (reporter, track_id, reason) values (b, tr, 'r');
    raise exception 'FAIL: a report was filed in someone else''s name';
  exception
    when insufficient_privilege then null;
    when check_violation then raise exception 'FAIL: a stranger learned how many reports someone else filed';
  end;
  begin
    insert into public.drops (owner, title) values (b, 'X');
    raise exception 'FAIL: an album was made for someone else';
  exception
    when insufficient_privilege then null;
    when check_violation then raise exception 'FAIL: a stranger learned how many albums someone else made';
  end;
  begin
    insert into public.share_links (drop_id) values (dr);
    raise exception 'FAIL: a share link was added to someone else''s album';
  exception
    when insufficient_privilege then null;
    when check_violation then raise exception 'FAIL: a stranger learned how many share links someone else''s album has';
  end;
  begin
    insert into public.friendships (requester, addressee) values (b, c);
    raise exception 'FAIL: a friend request was sent in someone else''s name';
  exception
    when insufficient_privilege then null;
    when check_violation then raise exception 'FAIL: a stranger learned how many friend requests someone else sent';
  end;
  begin
    insert into public.messages (sender, recipient, body) values (b, a, 'm');
    raise exception 'FAIL: a message was sent in someone else''s name';
  exception
    when insufficient_privilege then null;
    when check_violation then raise exception 'FAIL: a stranger learned how many messages someone else sent';
  end;
  execute 'reset role';
  passed := array_append(passed, 'naming someone else fails the same way whatever their counts are'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    insert into public.plays (title, artist, seconds) values ('S', 'A', 1);
    raise exception 'FAIL: listening past the two-day bound was saved';
  exception when check_violation then null;
  end;
  begin
    insert into public.reports (track_id, reason) values (tr, 'r');
    raise exception 'FAIL: a sixth report in a day was saved';
  exception when check_violation then null;
  end;
  begin
    insert into public.drops (title) values ('X');
    raise exception 'FAIL: a 101st album in an hour was saved';
  exception when check_violation then null;
  end;
  begin
    insert into public.share_links (drop_id) values (dr);
    raise exception 'FAIL: a 51st share link was saved';
  exception when check_violation then null;
  end;
  begin
    insert into public.friendships (addressee) values (c);
    raise exception 'FAIL: a 101st friend request in a day was saved';
  exception when check_violation then null;
  end;
  begin
    insert into public.messages (recipient, body) values (a, 'm');
    raise exception 'FAIL: a 2001st message in a day was saved';
  exception when check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'each person''s own limits still hold'::text);

  perform set_config('request.jwt.claims', '', true);
  insert into public.plays (user_id, title, artist, seconds, played_at) values
    (d, 'S', 'A', 86400, now() - interval '2 days 1 minute'),
    (d, 'S', 'A', 86400, now() - interval '2 days 1 minute'),
    (d, 'S', 'A', 3600, now() - interval '2 days 1 minute');
  perform set_config('request.jwt.claims', json_build_object('sub', d, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    insert into public.plays (title, artist, seconds) values ('S', 'A', 1);
    raise exception 'FAIL: plays saved moments ago stopped counting once their stated time aged out';
  exception when check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'the plays limits count by when a play was saved, not the time the phone gives it'::text);

  select array_agg(id) into ids from (select id from auth.users where id not in (a, b, c, d, e) limit 100) t;
  perform set_config('request.jwt.claims', json_build_object('sub', e, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  foreach x in array ids loop
    insert into public.friendships (addressee) values (x);
  end loop;
  delete from public.friendships where requester = e;
  begin
    insert into public.friendships (addressee) values (a);
    raise exception 'FAIL: cancelling friend requests made room for more the same day';
  exception when check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'cancelled friend requests still count toward the day''s 100'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
