do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  d uuid := gen_random_uuid();
  song uuid;
  rec uuid;
  rec2 uuid;
  top uuid;
  reply uuid;
  n bigint;
  r record;
  ids bigint[];
  passed text[] := '{}';
  src jsonb := '[{"namespace": "apple", "id": "1440857782"}]';
begin
  insert into auth.users (id, email, aud, role, email_confirmed_at, is_anonymous) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated', now(), false),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated', now(), false),
    (c, c || '@rules.invalid', 'authenticated', 'authenticated', now(), false),
    (d, d || '@rules.invalid', 'authenticated', 'authenticated', now(), false);
  update public.profiles set handle = 'ann_' || left(a::text, 8) where id = a;
  update public.profiles set handle = 'bea_' || left(b::text, 8) where id = b;
  update public.profiles set handle = 'cal_' || left(c::text, 8) where id = c;
  update public.profiles set handle = 'dee_' || left(d::text, 8) where id = d;

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  top := public.post_comment(gen_random_uuid(), null, null, null, 'this should have made the album', null, null,
    jsonb_build_object('title', 'Song', 'artist', 'Artist', 'length_ms', 200000, 'sources', src));
  select r2.song_id, r2.recording_id into song, rec from public.resolve_song(src, null, null, null) r2;
  perform public.react_comment(top, 'like', true);
  select count(*) into n from public.comment_notices(null);
  if n <> 0 then raise exception 'FAIL: liking your own comment made a notice'; end if;
  execute 'reset role';
  passed := array_append(passed, 'your own like makes no notice'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.react_comment(top, 'like', true);
  execute 'reset role';
  update public.comment_reactions set created_at = created_at - interval '1 minute';
  update public.comments set created_at = created_at - interval '1 minute';
  update public.notifications set since = since - interval '1 minute' where since is not null;
  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.react_comment(top, 'like', true);
  execute 'reset role';
  update public.comment_reactions set created_at = created_at - interval '1 minute';
  update public.comments set created_at = created_at - interval '1 minute';
  update public.notifications set since = since - interval '1 minute' where since is not null;
  perform set_config('request.jwt.claims', json_build_object('sub', d, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.react_comment(top, 'like', true);
  execute 'reset role';
  update public.comment_reactions set created_at = created_at - interval '1 minute';
  update public.comments set created_at = created_at - interval '1 minute';
  update public.notifications set since = since - interval '1 minute' where since is not null;
  select count(*) into n from public.notifications where user_id = a and kind = 'comment_like';
  if n <> 1 then raise exception 'FAIL: three likes made % notice rows, not one', n; end if;
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select * into r from public.comment_notices(null) x where x.kind = 'comment_like';
  if r is null or r.others <> 2 or r.actor_handle <> 'dee_' || left(d::text, 8) or r.comment_id <> top
     or r.song_id <> song or r.song_title <> 'Song' or r.body <> 'this should have made the album' or r.seen then
    raise exception 'FAIL: three likes did not read as the latest liker and 2 others: %', r;
  end if;
  execute 'reset role';
  passed := array_append(passed, 'likes on one comment are one notice: the latest liker and how many others'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', d, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.react_comment(top, 'like', false);
  execute 'reset role';
  update public.comment_reactions set created_at = created_at - interval '1 minute';
  update public.comments set created_at = created_at - interval '1 minute';
  update public.notifications set since = since - interval '1 minute' where since is not null;
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select * into r from public.comment_notices(null) x where x.kind = 'comment_like';
  if r.others <> 1 or r.actor_handle <> 'cal_' || left(c::text, 8) then
    raise exception 'FAIL: an unlike still counted: %', r;
  end if;
  execute 'reset role';
  passed := array_append(passed, 'an unlike leaves the group'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select array_agg(x.id) into ids from public.comment_notices(null) x;
  perform public.comment_notices_seen(ids);
  select count(*) into n from public.comment_notices(null) x where not x.seen;
  if n <> 0 then raise exception 'FAIL: % notices still unseen after marking them', n; end if;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', d, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.react_comment(top, 'like', true);
  execute 'reset role';
  update public.comment_reactions set created_at = created_at - interval '1 minute';
  update public.comments set created_at = created_at - interval '1 minute';
  update public.notifications set since = since - interval '1 minute' where since is not null;
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select * into r from public.comment_notices(null) x where x.kind = 'comment_like';
  if r.seen or r.others <> 0 or r.actor_handle <> 'dee_' || left(d::text, 8) then
    raise exception 'FAIL: a like after the notice was seen did not start a new group: %', r;
  end if;
  select count(*) into n from public.notifications where user_id = a and kind = 'comment_like';
  if n <> 1 then raise exception 'FAIL: a new group made a second row'; end if;
  execute 'reset role';
  passed := array_append(passed, 'once seen, the next like starts a new group in the same row'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  reply := public.post_comment(gen_random_uuid(), song, null, top, 'it was on the first tracklist', null, null, null);
  perform public.post_comment(gen_random_uuid(), song, null, top, 'for months', null, null, null);
  execute 'reset role';
  update public.comment_reactions set created_at = created_at - interval '1 minute';
  update public.comments set created_at = created_at - interval '1 minute';
  update public.notifications set since = since - interval '1 minute' where since is not null;
  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.post_comment(gen_random_uuid(), song, null, reply, 'the alt take is better', null, null, null);
  execute 'reset role';
  update public.comment_reactions set created_at = created_at - interval '1 minute';
  update public.comments set created_at = created_at - interval '1 minute';
  update public.notifications set since = since - interval '1 minute' where since is not null;
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select * into r from public.comment_notices(null) x where x.kind = 'comment_reply';
  if r is null or r.others <> 1 or r.actor_handle <> 'cal_' || left(c::text, 8) or r.body <> 'the alt take is better'
     or r.comment_id <> top then
    raise exception 'FAIL: replies by two people did not read as the latest and 1 other: %', r;
  end if;
  select count(*) into n from public.comment_notices(null) x where x.kind = 'comment_mention';
  if n <> 0 then raise exception 'FAIL: the thread owner got a mention as well as a reply'; end if;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select * into r from public.comment_notices(null) x where x.kind = 'comment_mention';
  if r is null or r.others <> 0 or r.actor_handle <> 'cal_' || left(c::text, 8) or r.comment_id <> top then
    raise exception 'FAIL: a reply to your reply did not mention you: %', r;
  end if;
  select count(*) into n from public.comment_notices(null) x where x.kind = 'comment_reply';
  if n <> 0 then raise exception 'FAIL: replying in someone else''s thread notified you of your own reply'; end if;
  execute 'reset role';
  passed := array_append(passed, 'replies group on your comment; a reply to your reply in another thread is a mention'::text);

  insert into public.blocks (blocker, blocked) values (a, c);
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select * into r from public.comment_notices(null) x where x.kind = 'comment_reply';
  if r.others <> 0 or r.actor_handle <> 'bea_' || left(b::text, 8) then
    raise exception 'FAIL: a blocked person still counts in a notice: %', r;
  end if;
  execute 'reset role';
  delete from public.blocks where blocker = a and blocked = c;
  passed := array_append(passed, 'blocked people never show or count in a notice'::text);

  perform set_config('request.jwt.claims', '', true);
  execute 'set local role anon';
  begin
    perform public.comment_notices(null);
    raise exception 'FAIL: signed-out visitors can read notices';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.comment_notices_seen(ids);
  execute 'reset role';
  select count(*) into n from public.notifications where id = any(ids) and seen_at is null;
  if n <> 1 then raise exception 'FAIL: someone else marked another person''s notices seen'; end if;
  passed := array_append(passed, 'only you read and mark your notices'::text);

  insert into public.recordings (song_id, label, length_ms, created_at)
  values (song, 'Alternate', 212000, now() + interval '1 second') returning id into rec2;
  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.post_comment(gen_random_uuid(), song, rec2, null, 'drums come in early', 20000, null, null);
  perform public.post_comment(gen_random_uuid(), song, rec2, null, 'outro is longer', 200000, null, null);
  execute 'reset role';
  update public.comment_reactions set created_at = created_at - interval '1 minute';
  update public.comments set created_at = created_at - interval '1 minute';
  update public.notifications set since = since - interval '1 minute' where since is not null;
  perform set_config('request.jwt.claims', '', true);
  execute 'set local role anon';
  select count(*) into n from public.song_recordings(song);
  if n <> 2 then raise exception 'FAIL: the song lists % recordings, not 2', n; end if;
  select * into r from public.song_recordings(song) offset 1 limit 1;
  if r.recording_id <> rec2 or r.label <> 'Alternate' or r.length_ms <> 212000 or r.timed_count <> 2 then
    raise exception 'FAIL: the second recording reads wrong: %', r;
  end if;
  select * into r from public.song_recordings(song) limit 1;
  if r.recording_id <> rec or r.timed_count <> 0 then
    raise exception 'FAIL: recordings are not in the order they were made: %', r;
  end if;
  execute 'reset role';
  passed := array_append(passed, 'a song lists its recordings oldest first with their length and timed comments'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  top := public.post_comment(gen_random_uuid(), null, null, null, 'first words on this one', null, null,
    jsonb_build_object('title', 'Local Only', 'artist', 'Artist', 'length_ms', 150000));
  select * into r from public.comment_song(top);
  if r.song_id is null or r.recording_id is null or r.title <> 'Local Only' or not r.sure or r.length_ms <> 150000 then
    raise exception 'FAIL: the poster of a new song cannot find the song and recording their comment made: %', r;
  end if;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', d, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.comment_song(top);
  if n <> 0 then raise exception 'FAIL: someone else read which song another person''s comment made'; end if;
  execute 'reset role';
  passed := array_append(passed, 'a comment that starts a song tells its poster the song and recording it made'::text);

  raise notice 'ALL PASSED (%): %', cardinality(passed), array_to_string(passed, '; ');
end $$;
