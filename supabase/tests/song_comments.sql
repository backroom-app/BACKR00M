do $$
declare
  a uuid := gen_random_uuid();
  b uuid := gen_random_uuid();
  c uuid := gen_random_uuid();
  g uuid := gen_random_uuid();
  song uuid;
  song2 uuid;
  rec uuid;
  top uuid;
  top2 uuid;
  reply uuid;
  deeper uuid;
  again uuid;
  key uuid := gen_random_uuid();
  merge_id bigint;
  n bigint;
  i integer;
  likes integer;
  cur text;
  seen uuid[] := '{}';
  r record;
  passed text[] := '{}';
  src jsonb := '[{"namespace": "apple", "id": "1440857781"}]';
begin
  insert into auth.users (id, email, aud, role, email_confirmed_at, is_anonymous) values
    (a, a || '@rules.invalid', 'authenticated', 'authenticated', now(), false),
    (b, b || '@rules.invalid', 'authenticated', 'authenticated', now(), false),
    (c, c || '@rules.invalid', 'authenticated', 'authenticated', now(), false),
    (g, null, 'authenticated', 'authenticated', null, true);
  update public.profiles set handle = 'ann_' || left(a::text, 8) where id = a;
  update public.profiles set handle = 'bea_' || left(b::text, 8) where id = b;
  update public.profiles set handle = 'cal_' || left(c::text, 8) where id = c;

  perform set_config('request.jwt.claims', '', true);
  execute 'set local role anon';
  begin
    perform public.post_comment(gen_random_uuid(), null, null, null, 'hi', null, null,
      jsonb_build_object('title', 'Song', 'artist', 'Artist', 'sources', src));
    raise exception 'FAIL: signed-out visitors can post comments';
  exception when insufficient_privilege then null;
  end;
  select count(*) into n from public.resolve_song(src, 'Song', 'Artist', 200000);
  if n <> 0 then raise exception 'FAIL: an unknown song resolved to something'; end if;
  execute 'reset role';
  passed := array_append(passed, 'signed-out visitors can look up songs but not post'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', g, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    perform public.post_comment(gen_random_uuid(), null, null, null, 'hi', null, null,
      jsonb_build_object('title', 'Song', 'artist', 'Artist', 'sources', src));
    raise exception 'FAIL: anonymous accounts can post comments';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'anonymous accounts cannot post'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  top := public.post_comment(key, null, null, null, '  this should have made the album  ', null, null,
    jsonb_build_object('title', 'Song', 'artist', 'Artist', 'length_ms', 200000, 'sources', src));
  again := public.post_comment(key, null, null, null, 'this should have made the album', null, null,
    jsonb_build_object('title', 'Song', 'artist', 'Artist', 'length_ms', 200000, 'sources', src));
  if again <> top then raise exception 'FAIL: the same client key made a second comment'; end if;
  select r2.song_id, r2.recording_id into song, rec from public.resolve_song(src, null, null, null) r2;
  if song is null or rec is null then raise exception 'FAIL: the first comment did not make the song and its recording'; end if;
  begin
    select count(*) into n from public.comments;
    raise exception 'FAIL: signed-in users can read the comments table directly';
  exception when insufficient_privilege then null;
  end;
  begin
    update public.comments set status = 'published', like_count = 999;
    raise exception 'FAIL: signed-in users can change comment status or counts directly';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.recording_sources (namespace, source_id, recording_id) values ('apple', '1', rec);
    raise exception 'FAIL: signed-in users can write source mappings directly';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'the first comment makes the song in one step; a repeated client key makes no second comment; tables are closed'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  top2 := public.post_comment(gen_random_uuid(), null, null, null, 'the beat switch is insane', 84000, null,
    jsonb_build_object('title', 'Song (alt take)', 'artist', 'Artist', 'sources', src));
  select count(*) into n from public.resolve_song(src, null, null, null) r2 where r2.song_id = song;
  if n <> 1 then raise exception 'FAIL: a second post with the same source made another song'; end if;
  select r2.sure into r from public.resolve_song('[]'::jsonb, 'song', ' ARTIST', 200000) r2 limit 1;
  if r is null or r.sure then raise exception 'FAIL: a title match was not offered as a suggestion'; end if;
  begin
    perform public.post_comment(gen_random_uuid(), song, null, null, 'at a time', 1000, null, null);
    raise exception 'FAIL: a time without a recording was taken';
  exception when sqlstate '22023' then null;
  end;
  begin
    perform public.post_comment(gen_random_uuid(), song, rec, null, 'backwards', 5000, 4000, null);
    raise exception 'FAIL: an end before the start was taken';
  exception when sqlstate '22023' then null;
  end;
  begin
    perform public.post_comment(gen_random_uuid(), song, rec, null, 'too late', 250000, null, null);
    raise exception 'FAIL: a time past the end of the recording was taken';
  exception when sqlstate '22023' then null;
  end;
  begin
    perform public.post_comment(gen_random_uuid(), song, null, null, repeat('x', 2001), null, null, null);
    raise exception 'FAIL: a comment over 2000 characters was taken';
  exception when sqlstate '22023' then null;
  end;
  perform public.post_comment(gen_random_uuid(), song, rec, null, 'intro chatter', 0, 30000, null);
  execute 'reset role';
  passed := array_append(passed, 'one source is one song; times need a recording, stay inside it and end after they start'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  song2 := (select r2.song_id from public.resolve_song('[]'::jsonb, 'x', 'y', null) r2 limit 1);
  perform public.post_comment(gen_random_uuid(), null, null, null, 'other song', null, null,
    jsonb_build_object('title', 'Other', 'artist', 'Band', 'sources', '[{"namespace": "tracker:yt", "id": "abc"}]'::jsonb));
  song2 := (select r2.song_id from public.resolve_song('[{"namespace": "tracker:yt", "id": "abc"}]'::jsonb, null, null, null) r2);
  begin
    perform public.post_comment(gen_random_uuid(), song2, rec, null, 'wrong recording', 1000, null, null);
    raise exception 'FAIL: a recording of another song was taken';
  exception when sqlstate '22023' then null;
  end;
  begin
    perform public.post_comment(gen_random_uuid(), song2, null, top, 'reply on the wrong song', null, null, null);
    raise exception 'FAIL: a reply to a comment on another song was taken';
  exception when sqlstate '22023' then null;
  end;
  reply := public.post_comment(gen_random_uuid(), song, null, top, 'agreed', null, null, null);
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  deeper := public.post_comment(gen_random_uuid(), song, null, reply, 'no way', null, null, null);
  select count(*) into n from public.comment_replies(top, null, null) x where x.id = deeper and x.reply_to_handle like 'cal_%';
  if n <> 1 then raise exception 'FAIL: a reply to a reply did not go under the top comment naming who it answers'; end if;
  select x.reply_count into i from public.comments_page(song, 'top', null, null, 30) x where x.id = top;
  if i <> 2 then raise exception 'FAIL: the reply count is % not 2', i; end if;
  execute 'reset role';
  passed := array_append(passed, 'replies stay on their song, nest one level and name who they answer'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  likes := public.react_comment(top, 'like', true);
  likes := public.react_comment(top, 'like', true);
  if likes <> 1 then raise exception 'FAIL: one person liked a comment % times', likes; end if;
  select x.liked into r from public.comments_page(song, 'top', null, null, 30) x where x.id = top;
  if not r.liked then raise exception 'FAIL: the page does not say I liked it'; end if;
  likes := public.react_comment(top, 'like', false);
  if likes <> 0 then raise exception 'FAIL: unliking left % likes', likes; end if;
  begin
    perform public.react_comment(top, 'fire', true);
    raise exception 'FAIL: an unknown reaction was taken';
  exception when check_violation then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'one reaction per type per person, counted on the server'::text);

  insert into public.blocks (blocker, blocked) values (a, c);
  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.comments_page(song, 'newest', null, null, 30) x where x.author_id = a;
  if n <> 0 then raise exception 'FAIL: a blocked person still sees the blocker''s comments'; end if;
  begin
    perform public.react_comment(top, 'like', true);
    raise exception 'FAIL: a blocked person can like the blocker''s comment';
  exception when no_data_found then null;
  end;
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.comment_replies(top, null, null) x where x.author_id = c;
  if n <> 0 then raise exception 'FAIL: the blocker still sees the blocked person''s replies'; end if;
  execute 'reset role';
  delete from public.blocks where blocker = a and blocked = c;
  passed := array_append(passed, 'a block hides comments both ways'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.report_comment(top2, 'spam');
  perform public.report_comment(top2, 'spam');
  select count(*) into n from public.comments_page(song, 'top', null, null, 30) x where x.id = top2;
  if n <> 0 then raise exception 'FAIL: a reported comment still shows to the reporter'; end if;
  execute 'reset role';
  select count(*) into n from public.moderation_events where comment_id = top2 and event = 'reported';
  if n <> 1 then raise exception 'FAIL: reporting twice queued % moderation rows', n; end if;
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into n from public.comments_page(song, 'top', null, null, 30) x where x.id = top2;
  if n <> 1 then raise exception 'FAIL: one report hid the comment from everyone'; end if;
  execute 'reset role';
  passed := array_append(passed, 'a report goes to the queue once and hides the comment only for the reporter'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    perform public.edit_comment(top2, 'not mine', null, null);
    raise exception 'FAIL: someone edited another person''s comment';
  exception when no_data_found then null;
  end;
  begin
    perform public.delete_comment(top2);
    raise exception 'FAIL: someone deleted another person''s comment';
  exception when no_data_found then null;
  end;
  perform public.edit_comment(top, 'this should have been the single', null, null);
  select x.edited into r from public.comments_page(song, 'top', null, null, 30) x where x.id = top;
  if not r.edited then raise exception 'FAIL: an edited comment is not marked edited'; end if;
  perform public.delete_comment(top);
  select x.body, x.status into r from public.comments_page(song, 'top', null, null, 30) x where x.id = top;
  if r is null or r.status <> 'deleted' or r.body <> '' then raise exception 'FAIL: a deleted comment with replies is not a placeholder'; end if;
  execute 'reset role';
  select count(*) into n from public.moderation_events where comment_id = top and event = 'edited';
  if n <> 1 then raise exception 'FAIL: an edit was not sent back to moderation'; end if;
  passed := array_append(passed, 'only the author edits or deletes; edits are marked and reviewed again; a deleted comment with replies stays as a placeholder'::text);

  insert into public.comment_suspensions (user_id) values (c);
  perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    perform public.post_comment(gen_random_uuid(), song, null, null, 'still here', null, null, null);
    raise exception 'FAIL: a suspended account can post';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  delete from public.comment_suspensions where user_id = c;
  passed := array_append(passed, 'a suspended account cannot post'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  for i in 1..20 loop
    perform public.post_comment(gen_random_uuid(), song, null, null, 'note ' || i, null, null, null);
  end loop;
  begin
    for i in 1..20 loop
      perform public.post_comment(gen_random_uuid(), song, null, null, 'more ' || i, null, null, null);
    end loop;
    raise exception 'FAIL: one account posted 40 comments in a minute';
  exception when sqlstate '54000' then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'posting is rate limited'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  cur := null;
  i := 0;
  loop
    for r in select * from public.comments_page(song, 'top', null, cur, 7) loop
      if r.id = any(seen) then raise exception 'FAIL: a comment showed on two pages'; end if;
      seen := array_append(seen, r.id);
      cur := r.next_cursor;
    end loop;
    i := i + 1;
    exit when cur is null or i > 20;
  end loop;
  if cardinality(seen) < 20 then raise exception 'FAIL: paging stopped after % comments', cardinality(seen); end if;
  select count(*) into n from public.comments_page(song, 'top', null, null, 500);
  if n > 30 then raise exception 'FAIL: one page held % comments', n; end if;
  select x.count into n from public.comment_counts(array[song, song2]) x where x.song_id = song2;
  if n <> 1 then raise exception 'FAIL: the batch count for the other song is %', n; end if;
  begin
    perform public.comment_counts(array(select gen_random_uuid() from generate_series(1, 201)));
    raise exception 'FAIL: 201 songs were counted in one call';
  exception when sqlstate '22023' then null;
  end;
  select count(*) into n from public.comment_markers(rec, 0, 60000);
  if n <> 1 then raise exception 'FAIL: % markers between 0:00 and 1:00', n; end if;
  select count(*) into n from public.comment_markers(rec, 60000, 200000);
  if n <> 1 then raise exception 'FAIL: % markers past 1:00', n; end if;
  execute 'reset role';
  passed := array_append(passed, 'pages are at most 30, follow a cursor without repeats; counts come in batches; markers load by time range'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  begin
    perform public.merge_songs(song2, song);
    raise exception 'FAIL: a signed-in user can merge songs';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.decide_comment(top2, 'publish', true, null);
    raise exception 'FAIL: a signed-in user can decide moderation or rewards';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  execute 'set local role service_role';
  merge_id := public.merge_songs(song2, song);
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select x.count into n from public.comment_counts(array[song2]) x;
  if n < 2 then raise exception 'FAIL: the old song id does not lead to the merged discussion'; end if;
  select count(*) into n from public.resolve_song('[{"namespace": "tracker:yt", "id": "abc"}]'::jsonb, null, null, null) x where x.song_id = song;
  if n <> 1 then raise exception 'FAIL: the merged song''s source does not resolve to the surviving song'; end if;
  execute 'reset role';
  execute 'set local role service_role';
  perform public.undo_song_merge(merge_id);
  begin
    perform public.undo_song_merge(merge_id);
    raise exception 'FAIL: a merge was undone twice';
  exception when no_data_found then null;
  end;
  execute 'reset role';
  select count(*) into n from public.comments where song_id = song2;
  if n <> 1 then raise exception 'FAIL: undoing the merge left % comments on the old song', n; end if;
  select count(*) into n from public.song_redirects where from_song = song2;
  if n <> 0 then raise exception 'FAIL: undoing the merge kept the redirect'; end if;
  passed := array_append(passed, 'only the server merges songs, the old id follows, and a merge can be undone from its audit row'::text);

  execute 'set local role service_role';
  perform public.decide_comment(top2, 'publish', true, null);
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  perform public.edit_comment(top2, 'the beat switch at 1:24 is insane', null, null);
  execute 'reset role';
  execute 'set local role service_role';
  perform public.decide_comment(top2, 'publish', true, null);
  execute 'reset role';
  select count(*) into n from public.contribution_events where comment_id = top2;
  if n <> 1 then raise exception 'FAIL: one comment earned % rewards', n; end if;
  passed := array_append(passed, 'a comment earns a reward at most once'::text);

  delete from auth.users where id = b;
  select count(*) into n from public.comments where author_id is null and status = 'deleted' and body = '';
  if n < 21 then raise exception 'FAIL: a deleted account left % of its comments readable', 21 - n; end if;
  select count(*) into n from public.comment_replies(top, null, null) x where x.id = deeper;
  if n <> 0 then raise exception 'FAIL: a deleted account''s reply still shows'; end if;
  passed := array_append(passed, 'deleting an account blanks its comments'::text);

  raise notice 'ALL PASSED (%): %', cardinality(passed), array_to_string(passed, '; ');
end $$;
