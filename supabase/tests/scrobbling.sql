do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  k text;
  s text;
  t text;
  sk text;
  r record;
  j jsonb;
  n bigint;
  now_s bigint := extract(epoch from now())::bigint;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role, created_at) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated', '2026-01-02 03:04:05+00'),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated', now());
  update public.profiles set handle = 'maya' where id = a;

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  foreach t in array array['anon', 'authenticated'] loop
    execute format('set local role %I', t);
    begin
      perform count(*) from scrobble.api_keys;
      raise exception 'FAIL: % read the api key secrets', t;
    exception when insufficient_privilege then null;
    end;
    begin
      perform public.scrobble_add(a, null, '[]'::jsonb);
      raise exception 'FAIL: % wrote scrobbles without the server', t;
    exception when insufficient_privilege then null;
    end;
    begin
      perform public.scrobble_key('0123456789abcdef0123456789abcdef');
      raise exception 'FAIL: % read a key secret through the server function', t;
    exception when insufficient_privilege then null;
    end;
    execute 'reset role';
  end loop;
  passed := array_append(passed, 'only the server reads keys, sessions and plays'::text);

  execute 'set local role service_role';
  select * into r from public.scrobble_new_key(a, '  My Scrobbler ');
  k := r.api_key; s := r.secret;
  if k !~ '^[0-9a-f]{32}$' or s !~ '^[0-9a-f]{32}$' or k = s then raise exception 'FAIL: a new key is not two 32-letter hex strings'; end if;
  select * into r from public.scrobble_key(k);
  if r.secret <> s or r.suspended or r.name <> 'My Scrobbler' then raise exception 'FAIL: the key does not read back its secret and name'; end if;
  passed := array_append(passed, 'a developer key reads back its secret for signing'::text);

  t := public.scrobble_new_token(k);
  select * into r from public.scrobble_session_from_token(k, t);
  if r.status <> 'unauthorized' then raise exception 'FAIL: a token no one approved gave %', r.status; end if;
  if public.scrobble_approve_token(t, a) <> 'My Scrobbler' then raise exception 'FAIL: approving a token did not name the app'; end if;
  if public.scrobble_approve_token(t, b) is not null then raise exception 'FAIL: a token was approved twice, by someone else'; end if;
  select * into r from public.scrobble_session_from_token('ffffffffffffffffffffffffffffffff', t);
  if r.status <> 'invalid' then raise exception 'FAIL: a token was used with another api key'; end if;
  select * into r from public.scrobble_session_from_token(k, t);
  if r.status <> 'ok' or r.name <> 'maya' or r.sk !~ '^[0-9a-f]{32}$' then raise exception 'FAIL: an approved token gave no session (%)', r.status; end if;
  sk := r.sk;
  select * into r from public.scrobble_session_from_token(k, t);
  if r.status <> 'invalid' then raise exception 'FAIL: a token gave a second session'; end if;
  passed := array_append(passed, 'a token gives one session, only once approved, only for its key'::text);

  t := public.scrobble_new_token(k);
  update scrobble.tokens set created_at = now() - interval '61 minutes', user_id = a where token = t;
  select * into r from public.scrobble_session_from_token(k, t);
  if r.status <> 'expired' then raise exception 'FAIL: a token older than an hour gave %', r.status; end if;
  passed := array_append(passed, 'a token expires after an hour'::text);

  select * into r from public.scrobble_session(k, sk);
  if r.user_id <> a or r.name <> 'maya' then raise exception 'FAIL: the session key does not find its user'; end if;
  select count(*) into n from public.scrobble_session('ffffffffffffffffffffffffffffffff', sk);
  if n <> 0 then raise exception 'FAIL: a session key worked with another api key'; end if;
  select count(*) into n from scrobble.sessions where key_hash = convert_to(sk, 'UTF8') or encode(key_hash, 'escape') = sk;
  if n <> 0 then raise exception 'FAIL: a session key is stored as it is'; end if;
  passed := array_append(passed, 'session keys are kept only as hashes and only for their api key'::text);

  j := public.scrobble_add(a, k, jsonb_build_array(
    jsonb_build_object('artist', 'SZA', 'track', 'Saturn', 'album', 'SOS', 'ts', now_s - 600, 'duration', 186),
    jsonb_build_object('artist', 'sza', 'track', 'SATURN', 'ts', now_s - 600),
    jsonb_build_object('artist', 'Drake', 'track', 'Hold On', 'album', '', 'ts', now_s - 300)));
  if j <> '["ok","ok","ok"]'::jsonb then raise exception 'FAIL: scrobbles were answered %', j; end if;
  select count(*) into n from scrobble.plays where user_id = a;
  if n <> 2 then raise exception 'FAIL: the same play sent twice was kept % times', n; end if;
  passed := array_append(passed, 'a play sent again is kept once'::text);

  insert into scrobble.plays (user_id, artist, track, played_at, received_at)
  select b, 'A', 'T' || i, now() - make_interval(secs => i), now() from generate_series(1, 2799) i;
  j := public.scrobble_add(b, k, jsonb_build_array(
    jsonb_build_object('artist', 'A', 'track', 'Last', 'ts', now_s - 1),
    jsonb_build_object('artist', 'A', 'track', 'Over', 'ts', now_s - 2)));
  if j <> '["ok","daily"]'::jsonb then raise exception 'FAIL: the daily cap of 2800 answered %', j; end if;
  passed := array_append(passed, 'at most 2800 scrobbles a day are kept'::text);

  perform public.scrobble_now(a, jsonb_build_object('artist', 'Frank Ocean', 'track', 'Nights', 'album', 'Blonde', 'duration', 307));
  perform public.scrobble_love(a, 'sza', 'saturn', true);
  perform public.scrobble_love(a, 'SZA', 'Saturn', true);
  select count(*) into n from scrobble.loves where user_id = a;
  if n <> 1 then raise exception 'FAIL: a song loved twice is kept % times', n; end if;
  j := public.scrobble_recent(a, null, null, 50, 1);
  if (j->>'total')::int <> 2 or j->'tracks'->0->>'track' <> 'Hold On' or j->'tracks'->1->>'loved' <> 'true'
     or j->'now'->>'track' <> 'Nights' then
    raise exception 'FAIL: recent tracks read %', j;
  end if;
  j := public.scrobble_recent(a, null, null, 1, 2);
  if jsonb_array_length(j->'tracks') <> 1 or j->'tracks'->0->>'track' <> 'Saturn' or jsonb_typeof(j->'now') <> 'null' then
    raise exception 'FAIL: page 2 of recent tracks read %', j;
  end if;
  perform public.scrobble_love(a, 'SZA', 'Saturn', false);
  select count(*) into n from scrobble.loves where user_id = a;
  if n <> 0 then raise exception 'FAIL: unlove kept the love'; end if;
  passed := array_append(passed, 'recent tracks come newest first, with now playing on page 1 and loves'::text);

  j := public.scrobble_add(a, k, jsonb_build_array(
    jsonb_build_object('artist', 'Drake', 'track', 'Hold On', 'album', 'Nothing Was the Same', 'ts', now_s - 200),
    jsonb_build_object('artist', 'Drake', 'track', 'Started', 'album', 'Nothing Was the Same', 'ts', now_s - 100),
    jsonb_build_object('artist', 'SZA', 'track', 'Old', 'album', 'Ctrl', 'ts', now_s - 40 * 86400)));
  j := public.scrobble_top(a, 'artist', null, 50, 1);
  if (j->>'total')::int <> 2 or j->'rows'->0->>'artist' <> 'Drake' or (j->'rows'->0->>'playcount')::int <> 3
     or (j->'rows'->0->>'rank')::int <> 1 then
    raise exception 'FAIL: top artists read %', j;
  end if;
  j := public.scrobble_top(a, 'track', now_s - 30 * 86400, 1, 1);
  if (j->>'total')::int <> 3 or j->'rows'->0->>'name' <> 'Hold On' or (j->'rows'->0->>'playcount')::int <> 2 then
    raise exception 'FAIL: top tracks of the last month read %', j;
  end if;
  j := public.scrobble_top(a, 'album', null, 50, 1);
  if (j->>'total')::int <> 3 or j->'rows'->0->>'name' <> 'Nothing Was the Same' then
    raise exception 'FAIL: top albums read %', j;
  end if;
  passed := array_append(passed, 'top artists, tracks and albums count plays in the period'::text);

  j := public.scrobble_user('maya', a);
  if (j->>'playcount')::int <> 5 or (j->>'artist_count')::int <> 2 or (j->>'track_count')::int <> 4
     or (j->>'album_count')::int <> 3 or (j->>'registered')::bigint <> 1767323045 or j->>'name' <> 'maya' then
    raise exception 'FAIL: user info read %', j;
  end if;
  if public.scrobble_user('maya', b) <> '{"readable": false}'::jsonb then raise exception 'FAIL: someone else read a private scrobble profile'; end if;
  perform public.scrobble_set_public(a, true);
  if (public.scrobble_user('MAYA', null)->>'playcount')::int <> 5 then raise exception 'FAIL: a public profile was not readable'; end if;
  if public.scrobble_user('nobody-here', a) is not null then raise exception 'FAIL: an unknown user was found'; end if;
  if public.scrobble_user('u-' || left(replace(b::text, '-', ''), 12), b)->>'name' <> 'u-' || left(replace(b::text, '-', ''), 12) then
    raise exception 'FAIL: an account with no handle has no name';
  end if;
  if public.scrobble_user_email('maya') <> a || '@rules.invalid' then raise exception 'FAIL: the sign-in email of a handle was not found'; end if;
  passed := array_append(passed, 'scrobble profiles are private until made public; names are handles'::text);

  select * into r from public.scrobble_app_session(b);
  k := r.api_key;
  select * into r from public.scrobble_app_session(b);
  if r.api_key <> k then raise exception 'FAIL: the app made a second key for one account'; end if;
  select count(*) into n from scrobble.sessions where api_key = k;
  if n <> 1 then raise exception 'FAIL: the app kept % sessions for one account', n; end if;
  select count(*) into n from public.scrobble_session(r.api_key, r.sk);
  if n <> 1 then raise exception 'FAIL: the app session does not work'; end if;
  passed := array_append(passed, 'the Backroom app gets one key and one live session per account'::text);
  execute 'reset role';

  delete from auth.users where id = a;
  select count(*) into n from scrobble.plays where user_id = a;
  if n <> 0 then raise exception 'FAIL: a deleted account kept its scrobbles'; end if;
  passed := array_append(passed, 'deleting an account deletes its scrobbles'::text);

  raise notice 'ALL PASSED: %', array_to_string(passed, '; ');
end $$;
