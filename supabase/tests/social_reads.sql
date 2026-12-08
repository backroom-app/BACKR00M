do $$
declare
  me uuid := gen_random_uuid();
  pal uuid := gen_random_uuid();
  ghost uuid := gen_random_uuid();
  blocked_pal uuid := gen_random_uuid();
  blocks_me uuid := gen_random_uuid();
  pending uuid := gen_random_uuid();
  stranger uuid := gen_random_uuid();
  quiet_pal uuid := gen_random_uuid();
  everyone uuid[];
  viewer uuid;
  cnt bigint;
  got text;
  want text;
  plan text;
  passed text[] := '{}';
begin
  everyone := array[me, pal, ghost, blocked_pal, blocks_me, pending, stranger, quiet_pal];
  insert into auth.users (id, email, aud, role)
    select u, u || '@rules.invalid', 'authenticated', 'authenticated' from unnest(everyone) u;
  update public.profiles set handle = 'nora_me', display_name = 'Nora Me' where id = me;
  update public.profiles set handle = 'nora_lee', display_name = 'Nora Lee',
         profile_song = '{"title": "Saturn", "artist": "SZA"}', favorites = '[{"title": "Espresso", "artist": "Sabrina Carpenter"}]'
   where id = pal;
  update public.profiles set handle = 'ghostly', display_name = 'Nora Ghost' where id = ghost;
  update public.profiles set handle = 'nora_blocked', display_name = 'Blocked Pal' where id = blocked_pal;
  update public.profiles set handle = 'nora_blocker', display_name = 'Blocks Me' where id = blocks_me;
  update public.profiles set handle = 'pending1', display_name = 'Nora Pending' where id = pending;
  update public.profiles set handle = 'xyz_fan', display_name = 'Stranger Danger' where id = stranger;
  update public.profiles set handle = 'quiet1', display_name = 'Quiet Pal' where id = quiet_pal;

  insert into public.blocks (blocker, blocked) values (me, blocked_pal), (blocks_me, me);
  insert into public.friendships (requester, addressee, status, accepted_at) values
    (me, pal, 'accepted', now()), (ghost, me, 'accepted', now()), (me, blocked_pal, 'accepted', now()),
    (blocks_me, me, 'accepted', now()), (me, quiet_pal, 'accepted', now()), (ghost, pal, 'accepted', now());
  insert into public.friendships (requester, addressee) values (pending, me);
  insert into public.social_settings (user_id, ghost_until) values (ghost, now() + interval '1 hour');
  insert into public.listening_now (user_id, title, artist, started_at) values
    (me, 'Mine', 'Me', now()),
    (pal, 'Saturn', 'SZA', now() - interval '2 minutes'),
    (ghost, 'Hidden', 'Ghost', now() - interval '1 minute'),
    (blocked_pal, 'Gone', 'Blocked', now() - interval '3 minutes'),
    (blocks_me, 'Gone Too', 'Blocker', now() - interval '4 minutes'),
    (pending, 'Waiting', 'Pending', now() - interval '5 minutes'),
    (stranger, 'Nope', 'Stranger', now() - interval '6 minutes');

  foreach viewer in array everyone loop
    select string_agg(l.user_id::text, ',' order by l.user_id) into want from public.listening_now l
     where l.user_id = viewer or (social_private.are_friends(l.user_id, viewer) and not social_private.is_ghost(l.user_id));
    perform set_config('request.jwt.claims', json_build_object('sub', viewer, 'role', 'authenticated')::text, true);
    execute 'set local role authenticated';
    select string_agg(l.user_id::text, ',' order by l.user_id) into got from public.listening_now l;
    execute 'reset role';
    if got is distinct from want then
      raise exception 'FAIL: % reads listening rows % through the policy, the old per-row friends check gives %', viewer, got, want;
    end if;
  end loop;
  passed := array_append(passed, 'the listening policy shows each person the same rows as the old per-row friends check'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', me, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select string_agg(f.user_id::text, ',' order by f.started_at desc) into got from public.friends_listening() f;
  if got is distinct from pal::text then
    raise exception 'FAIL: friends_listening gave % instead of the one visible friend (ghost, blocked either way, pending, stranger and yourself left out)', got;
  end if;
  select count(*) into cnt from public.friends_listening() f
   where f.id = pal and f.user_id = pal and f.title = 'Saturn' and f.artist = 'SZA' and f.handle = 'nora_lee'
     and f.display_name = 'Nora Lee' and f.profile_song->>'title' = 'Saturn' and f.favorites->0->>'title' = 'Espresso';
  if cnt <> 1 then raise exception 'FAIL: friends_listening lost the song or the profile card fields the profile tap needs'; end if;
  select string_agg(l.user_id::text, ',' order by l.started_at desc) into want from public.listening_now l where l.user_id <> me;
  if got is distinct from want then
    raise exception 'FAIL: friends_listening (%) differs from the friends'' rows the app reads from the table (%)', got, want;
  end if;
  execute 'reset role';

  perform set_config('request.jwt.claims', json_build_object('sub', pal, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select string_agg(f.user_id::text, ',' order by f.started_at desc) into got from public.friends_listening() f;
  if got is distinct from me::text then raise exception 'FAIL: a friend sees % instead of only me (their ghost friend hidden)', got; end if;
  execute 'reset role';

  perform set_config('request.jwt.claims', json_build_object('sub', quiet_pal, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select string_agg(f.user_id::text, ',') into got from public.friends_listening() f;
  if got is distinct from me::text then raise exception 'FAIL: a friend who is not listening sees % instead of me', got; end if;
  execute 'reset role';

  foreach viewer in array array[stranger, blocked_pal, blocks_me, pending] loop
    perform set_config('request.jwt.claims', json_build_object('sub', viewer, 'role', 'authenticated')::text, true);
    execute 'set local role authenticated';
    select count(*) into cnt from public.friends_listening();
    execute 'reset role';
    if cnt <> 0 then raise exception 'FAIL: % sees % listening row(s) of people who are not their visible friends', viewer, cnt; end if;
  end loop;
  passed := array_append(passed, 'friends_listening returns only accepted, unblocked, non-ghost friends with their card, newest first, never yourself'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', me, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select string_agg(f.handle, ',' order by f.handle) into got from public.find_people('nora') f;
  if got is distinct from 'ghostly,nora_lee,pending1' then
    raise exception 'FAIL: find_people(nora) gave % (expected ghostly,nora_lee,pending1: never yourself or anyone blocked either way)', got;
  end if;
  select string_agg(p.handle, ',' order by p.handle) into want from public.profiles p
   where (p.handle ilike '%nora%' or p.display_name ilike '%nora%') and p.id <> me;
  if got is distinct from want then
    raise exception 'FAIL: find_people (%) differs from the old profiles search the app sends (%)', got, want;
  end if;
  select string_agg(f.handle, ',' order by f.handle) into got from public.find_people('  LEE ') f;
  if got is distinct from 'nora_lee' then raise exception 'FAIL: display names are not found ignoring case and spaces: %', got; end if;
  select count(*) into cnt from public.find_people('no');
  if cnt <> 0 then raise exception 'FAIL: a two-letter search ran (% found)', cnt; end if;
  select count(*) into cnt from public.find_people(null);
  if cnt <> 0 then raise exception 'FAIL: an empty search found % people', cnt; end if;
  select count(*) into cnt from public.find_people('%%%');
  if cnt <> 0 then raise exception 'FAIL: a percent sign matched everyone (% found)', cnt; end if;
  select count(*) into cnt from public.find_people('x_z');
  if cnt <> 0 then raise exception 'FAIL: an underscore matched any letter (% found)', cnt; end if;
  select count(*) into cnt from public.find_people('xyz_');
  if cnt <> 1 then raise exception 'FAIL: a handle with an underscore is not found by it'; end if;
  execute 'reset role';

  insert into auth.users (id, email, aud, role)
    select gen_random_uuid(), 'crowd' || g || '@rules.invalid', 'authenticated', 'authenticated' from generate_series(1, 30) g;
  update public.profiles p set handle = 'crowd' || substr(u.email, 6, strpos(u.email, '@') - 6)
    from auth.users u where u.id = p.id and u.email like 'crowd%';
  perform set_config('request.jwt.claims', json_build_object('sub', me, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  select count(*) into cnt from public.find_people('crowd');
  if cnt <> 25 then raise exception 'FAIL: find_people returned % people instead of at most 25', cnt; end if;
  execute 'reset role';
  passed := array_append(passed, 'find_people finds by handle or name from 3 letters, literally, at most 25, never yourself or anyone blocked either way'::text);

  set local enable_seqscan = off;
  got := '';
  for plan in execute 'explain (costs off) select id from public.profiles where handle ilike ''%nor%'' or display_name ilike ''%nor%''' loop
    got := coalesce(got, '') || plan;
  end loop;
  if got !~ 'profiles_handle_trgm' or got !~ 'profiles_display_name_trgm' then
    raise exception 'FAIL: a name search cannot use the trigram indexes: %', got;
  end if;
  reset enable_seqscan;
  passed := array_append(passed, 'name searches can use the handle and display name trigram indexes'::text);

  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
  execute 'set local role anon';
  begin
    perform * from public.friends_listening();
    raise exception 'FAIL: signed-out visitors can call friends_listening';
  exception when insufficient_privilege then null;
  end;
  begin
    perform * from public.find_people('nora');
    raise exception 'FAIL: signed-out visitors can call find_people';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'signed-out visitors call neither'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
