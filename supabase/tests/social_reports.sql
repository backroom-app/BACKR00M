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
  perform public.report_person('profile-c', c, 'harassment', null, null);
  perform public.report_person('note-b', b, 'spam', 'Saturn', 'SZA');
  execute 'reset role';
  select count(*) into n from public.reports
   where reporter = a and reported_user = c and listen_title is null and track_id is null and reason = 'harassment';
  if n <> 1 then raise exception 'FAIL: a profile report about someone who is not a friend was not kept (got %)', n; end if;
  select count(*) into n from public.reports
   where reporter = a and reported_user = b and listen_title = 'Saturn' and listen_artist = 'SZA' and reason = 'spam';
  if n <> 1 then raise exception 'FAIL: a report about a friend''s note was not kept with its song'; end if;
  passed := array_append(passed, 'a profile report needs no friendship; a note report keeps the song'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.report_person('profile-c', c, 'harassment', null, null);
  perform public.report_person('note-b', b, 'spam', 'Saturn', 'SZA');
  execute 'reset role';
  select count(*) into n from public.reports where reporter = a;
  if n <> 2 then raise exception 'FAIL: sending the same report again (a retry after a lost answer) kept a second row (got %)', n; end if;
  passed := array_append(passed, 'a report sent again is kept once'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    perform public.report_person('note-c', c, 'spam', 'Saturn', 'SZA');
    raise exception 'FAIL: someone reported a note of a person who is not their friend';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.report_person('self', a, 'spam', null, null);
    raise exception 'FAIL: someone reported themselves';
  exception when check_violation then null;
  end;
  begin
    perform public.report_person('made-up', c, 'because', null, null);
    raise exception 'FAIL: a report took a reason the app never offers';
  exception when check_violation then null;
  end;
  begin
    perform public.report_person('nobody', gen_random_uuid(), 'spam', null, null);
    raise exception 'FAIL: a report about an account that does not exist was kept';
  exception when foreign_key_violation then null;
  end;
  begin
    perform public.report_person(repeat('k', 201), c, 'other', null, null);
    raise exception 'FAIL: a report key longer than the app ever makes was kept';
  exception when check_violation then null;
  end;
  begin
    insert into public.reports (reporter, reported_user, reason) values (a, c, 'spam');
    raise exception 'FAIL: the app wrote a profile report around report_person';
  exception when insufficient_privilege or check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'no note reports of strangers, no self reports, only the app''s reasons, real accounts only'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    select count(*) into n from public.reports;
    raise exception 'FAIL: a signed-in user can read reports';
  exception when insufficient_privilege then null;
  end;
  perform public.report_person('profile-c-1', c, 'other', null, null);
  perform public.report_person('profile-c-2', c, 'other', null, null);
  perform public.report_person('profile-c-3', c, 'other', null, null);
  perform public.report_person('profile-c-4', c, 'other', null, null);
  perform public.report_person('profile-c-5', c, 'other', null, null);
  begin
    perform public.report_person('profile-c-6', c, 'other', null, null);
    raise exception 'FAIL: one person filed more than 5 reports in a day';
  exception when check_violation then null;
  end;
  perform public.report_person('profile-c-1', c, 'other', null, null);
  execute 'reset role';
  passed := array_append(passed, 'reports stay unreadable to users; 5 a day, and a retry of a kept one still answers'::text);

  execute 'set local role anon';
  begin
    perform public.report_person('anon', c, 'spam', null, null);
    raise exception 'FAIL: a signed-out visitor filed a report';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'signed-out visitors cannot report'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
