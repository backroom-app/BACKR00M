do $$
declare
  problems text[] := '{}';
  passed text[] := '{}';
  r record;
  n bigint;
  v uuid := gen_random_uuid();
  w uuid := gen_random_uuid();
  x uuid := gen_random_uuid();
  v_drop uuid;
  v_track uuid;
  v_msg bigint;
  v_recap bigint;
  auth_oid oid := (select oid from pg_roles where rolname = 'authenticated');
  exposed text[] := array['public', 'social_private'];
  dangling_baseline text[] := '{}';
  sequence_baseline text[] := '{}';
  social_reads text[] := array['social_private.friend_ids(uuid)', 'public.friends_listening()', 'public.find_people(text)'];
  anon_functions text[] := array['public.resolve_song(jsonb,text,text,integer)', 'public.comments_page(uuid,text,uuid,text,integer)', 'public.comment_replies(uuid,timestampwithtimezone,integer)', 'public.comment_counts(uuid[])', 'public.comment_markers(uuid,integer,integer)', 'public.song_recordings(uuid)', 'public.submit_crash_report(jsonb)'];
  definer_for_users text[] := array['public.school_chart(date)', 'social_private.are_friends(uuid,uuid)', 'social_private.is_blocked(uuid,uuid)',
                                    'social_private.is_ghost(uuid)', 'social_private.my_school()', 'social_private.takes_messages(uuid)',
                                    'social_private.takes_requests(uuid)', 'public.my_school()', 'public.set_school(text)', 'social_private.my_school_since()', 'public.my_storage()',
                                    'public.find_clean_maps(text,text,integer)', 'public.submit_clean_map(uuid,text,text,integer,text,jsonb,integer,integer)',
                                    'public.resolve_song(jsonb,text,text,integer)', 'public.comments_page(uuid,text,uuid,text,integer)', 'public.comment_replies(uuid,timestampwithtimezone,integer)', 'public.comment_counts(uuid[])', 'public.comment_markers(uuid,integer,integer)', 'public.song_recordings(uuid)',
                                    'public.comment_notices(integer)', 'public.comment_notices_seen(bigint[])', 'public.comment_song(uuid)',
                                    'public.link_recording(uuid,jsonb)', 'public.post_comment(uuid,uuid,uuid,uuid,text,integer,integer,jsonb)', 'public.edit_comment(uuid,text,integer,integer)',
                                    'public.delete_comment(uuid)', 'public.react_comment(uuid,text,boolean)', 'public.report_comment(uuid,text)',
                                    'public.register_push_device(text,boolean)', 'public.remove_push_device(text)', 'public.report_person(text,uuid,text,text,text)', 'public.blocked_people()', 'public.compare_taste(uuid)',
                                    'public.community_lyrics_get(text,text,text,integer)', 'public.community_lyrics_put(text,text,text,integer,boolean,text)',
                                    'public.friends_on_repeat()', 'public.submit_crash_report(jsonb)',
                                    'public.my_friend_code()', 'public.reset_friend_code()', 'public.friend_code_lookup(text)',
                                    'public.autoplay_share_pairs(jsonb)', 'public.autoplay_played_after(text)', 'public.lantern_status()'];
  server_only text[] := array['public.entitlements', 'public.payments', 'public.expenses', 'public.account_closing', 'public.recaps',
                              'public.school_weeks', 'public.school_tracks', 'public.school_listeners', 'social_private.friend_request_log',
                              'public.apple_transactions', 'public.apple_notices', 'public.lantern_devices', 'public.clean_maps', 'public.clean_map_votes',
                              'public.songs', 'public.song_aliases', 'public.recordings', 'public.recording_sources', 'public.song_redirects', 'public.comments', 'public.comment_reactions', 'public.comment_reports', 'public.moderation_events', 'public.contribution_events', 'public.comment_suspensions', 'public.song_merges', 'public.push_devices', 'public.r2_purge', 'public.app_attest_keys', 'public.app_attest_challenges'];
  never_read text[] := array['public.payments', 'public.expenses', 'public.account_closing', 'social_private.friend_request_log',
                             'public.apple_transactions', 'public.apple_notices', 'public.lantern_devices', 'public.clean_maps', 'public.clean_map_votes',
                             'public.songs', 'public.song_aliases', 'public.recordings', 'public.recording_sources', 'public.song_redirects', 'public.comments', 'public.comment_reactions', 'public.comment_reports', 'public.moderation_events', 'public.contribution_events', 'public.comment_suspensions', 'public.song_merges', 'public.push_devices', 'public.r2_purge', 'public.app_attest_keys', 'public.app_attest_challenges'];
  profile_card text[] := array['id', 'handle', 'display_name', 'avatar_key', 'profile_song', 'favorites', 'avatar_path'];
  profile_card_baseline text[] := '{}';
  cross_user_readable text[] := array['public.profiles'];
  own_rows_only text[] := array['public.entitlements'];
  service_only_functions text[] := array['public.set_grant(uuid,text,timestamptz,bigint)', 'public.end_grant(uuid,text)',
                                          'public.recompute_entitlement(uuid)', 'public.lantern_state(uuid)', 'public.lantern_device(uuid,text)',
                                          'public.storage_limit(uuid)', 'public.track_playable(uuid)',
                                          'public.apple_claim(uuid,text,text,text,text,text,timestamptz,timestamptz,timestamptz)',
                                          'public.apple_notice(text,text,text,text,text,text,text,text,timestamptz,timestamptz,uuid,integer,text)'];
  server_columns text[] := array[
    'public.tracks.id', 'public.tracks.owner', 'public.tracks.drop_id', 'public.tracks.r2_key', 'public.tracks.bytes', 'public.tracks.mime',
    'public.tracks.uploaded', 'public.tracks.version', 'public.tracks.removed_at', 'public.tracks.removed_reason', 'public.tracks.created_at',
    'public.drops.id', 'public.drops.owner', 'public.drops.created_at',
    'public.share_links.id', 'public.share_links.token', 'public.share_links.drop_id', 'public.share_links.created_at',
    'public.reports.reporter', 'public.reports.track_id', 'public.reports.status', 'public.reports.created_at',
    'public.friendships.requester', 'public.friendships.addressee', 'public.friendships.created_at',
    'public.messages.sender', 'public.messages.recipient', 'public.messages.body', 'public.messages.created_at',
    'public.notifications.user_id', 'public.notifications.kind', 'public.notifications.message_id', 'public.notifications.recap_id',
    'public.plays.user_id', 'public.plays.seconds', 'public.plays.played_at', 'public.plays.created_at',
    'public.blocks.blocker', 'public.blocks.blocked'];
  untouched_tables text[];
begin
  for r in
    select n.nspname || '.' || c.relname as rel, c.relkind, c.relrowsecurity, c.reloptions
      from pg_class c join pg_namespace n on n.oid = c.relnamespace
     where c.relkind in ('r', 'p', 'v', 'm', 'f') and n.nspname not in ('pg_catalog', 'information_schema', 'auth')
       and n.nspname not like 'pg_%'
  loop
    if r.relkind in ('r', 'p') and not r.relrowsecurity then
      problems := array_append(problems, r.rel || ': row level security is off');
    end if;
    if r.relkind = 'v' and not coalesce('security_invoker=true' = any(r.reloptions) or 'security_invoker=on' = any(r.reloptions), false)
       and (has_table_privilege('authenticated', r.rel, 'SELECT') or has_table_privilege('anon', r.rel, 'SELECT')) then
      problems := array_append(problems, r.rel || ': a view the API can read runs as its owner (needs security_invoker = on)');
    end if;
    if r.relkind in ('m', 'f') and (has_table_privilege('authenticated', r.rel, 'SELECT') or has_table_privilege('anon', r.rel, 'SELECT')) then
      problems := array_append(problems, r.rel || ': a materialized view or foreign table the API can read has no row level security');
    end if;
  end loop;
  passed := array_append(passed, 'every table has row level security, and no view or materialized view bypasses it'::text);

  for r in
    select n.nspname || '.' || c.relname as rel, c.oid, c.relkind
      from pg_class c join pg_namespace n on n.oid = c.relnamespace
     where c.relkind in ('r', 'p', 'v', 'm', 'f', 'S') and n.nspname not in ('pg_catalog', 'information_schema')
       and n.nspname not like 'pg_%'
  loop
    if r.relkind = 'S' then
      if (has_sequence_privilege('anon', r.oid, 'USAGE') or has_sequence_privilege('anon', r.oid, 'SELECT') or has_sequence_privilege('anon', r.oid, 'UPDATE')
          or has_sequence_privilege('authenticated', r.oid, 'UPDATE'))
         and not r.rel = any(sequence_baseline) then
        problems := array_append(problems, r.rel || ': anon can use this sequence, or a signed-in user can setval it');
      end if;
    elsif has_table_privilege('anon', r.oid, 'SELECT') or has_table_privilege('anon', r.oid, 'INSERT')
       or has_table_privilege('anon', r.oid, 'UPDATE') or has_table_privilege('anon', r.oid, 'DELETE')
       or has_table_privilege('anon', r.oid, 'TRUNCATE') or has_any_column_privilege('anon', r.oid, 'SELECT')
       or has_any_column_privilege('anon', r.oid, 'INSERT') or has_any_column_privilege('anon', r.oid, 'UPDATE') then
      problems := array_append(problems, r.rel || ': anon (not signed in) has a privilege on it');
    end if;
    if r.relkind <> 'S' and (has_table_privilege('authenticated', r.oid, 'TRUNCATE') or has_table_privilege('authenticated', r.oid, 'REFERENCES')
       or has_table_privilege('authenticated', r.oid, 'TRIGGER')) then
      problems := array_append(problems, r.rel || ': signed-in users hold TRUNCATE, REFERENCES or TRIGGER');
    end if;
  end loop;
  passed := array_append(passed, 'anon holds nothing on any table, view or sequence (old sequences listed)'::text);

  for r in
    with privs as (
      select c.oid, n.nspname || '.' || c.relname as rel, p.cmd
        from pg_class c join pg_namespace n on n.oid = c.relnamespace
        cross join (values ('SELECT'), ('INSERT'), ('UPDATE'), ('DELETE')) p(cmd)
       where c.relkind in ('r', 'p') and n.nspname not in ('pg_catalog', 'information_schema', 'auth') and n.nspname not like 'pg_%'
         and (has_table_privilege('authenticated', c.oid, p.cmd)
              or (p.cmd <> 'DELETE' and has_any_column_privilege('authenticated', c.oid, p.cmd)))
    )
    select p.rel || ' ' || p.cmd as what from privs p
     where not exists (select 1 from pg_policy po where po.polrelid = p.oid
                         and po.polcmd in ('*', case p.cmd when 'SELECT' then 'r' when 'INSERT' then 'a' when 'UPDATE' then 'w' else 'd' end)
                         and (0 = any(po.polroles) or auth_oid = any(po.polroles)))
  loop
    if not r.what = any(dangling_baseline) then
      problems := array_append(problems, r.what || ' is granted to signed-in users with no policy for it (grant only what a policy covers)');
    end if;
  end loop;
  passed := array_append(passed, 'every privilege a signed-in user holds has a policy (six old leftovers listed)'::text);

  for r in
    select po.polname, c.relname, po.polcmd, po.polroles, pg_get_expr(po.polqual, po.polrelid) as qual,
           pg_get_expr(po.polwithcheck, po.polrelid) as chk
      from pg_policy po join pg_class c on c.oid = po.polrelid
  loop
    if exists (select 1 from unnest(r.polroles) ro where ro = 0 or ro not in (auth_oid, (select oid from pg_roles where rolname = 'service_role'))) then
      problems := array_append(problems, r.relname || '.' || r.polname || ': policy is for a role other than authenticated');
    end if;
    if r.polcmd in ('r', 'w', 'd', '*') and (r.qual is null or (r.qual !~ 'auth\.uid\(\)' and r.qual !~ 'my_school\(\)')) then
      problems := array_append(problems, r.relname || '.' || r.polname || ': USING does not depend on who is asking: ' || coalesce(r.qual, 'none'));
    end if;
    if r.polcmd in ('a', 'w', '*') and coalesce(r.chk, r.qual, '') !~ 'auth\.uid\(\)' then
      problems := array_append(problems, r.relname || '.' || r.polname || ': WITH CHECK does not tie the row to the writer');
    end if;
  end loop;
  passed := array_append(passed, 'every policy is for signed-in users and depends on who is asking'::text);

  for r in
    select n.nspname || '.' || c.relname as rel, po.polname, pg_get_expr(po.polqual, po.polrelid) as qual
      from pg_policy po join pg_class c on c.oid = po.polrelid join pg_namespace n on n.oid = c.relnamespace
     where n.nspname || '.' || c.relname = any(own_rows_only) and po.polpermissive and po.polcmd in ('r', '*')
  loop
    if r.qual is distinct from '(user_id = auth.uid())' and r.qual is distinct from '(user_id = ( SELECT auth.uid() AS uid))' then
      problems := array_append(problems, r.rel || '.' || r.polname || ': lets a signed-in user read rows that are not their own (only user_id = auth.uid() may read it): '
                                          || coalesce(r.qual, 'none'));
    end if;
  end loop;
  passed := array_append(passed, 'plan rows are readable only by their own user, never by friends or schoolmates'::text);

  for r in
    select p.oid, n.nspname || '.' || p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')' as fn,
           replace(n.nspname || '.' || p.proname || '(' || coalesce((select string_agg(format_type(t, null), ',' order by o)
             from unnest(p.proargtypes) with ordinality u(t, o)), '') || ')', ' ', '') as sig,
           p.prosecdef, p.proconfig
      from pg_proc p join pg_namespace n on n.oid = p.pronamespace
     where n.nspname not in ('pg_catalog', 'information_schema', 'auth') and n.nspname not like 'pg_%'
       and not exists (select 1 from pg_depend d where d.objid = p.oid and d.deptype = 'e')
  loop
    if has_function_privilege('anon', r.oid, 'EXECUTE') and not r.sig = any(anon_functions) then
      problems := array_append(problems, r.fn || ': anon (or PUBLIC) can call it; revoke execute from public, anon');
    end if;
    if r.prosecdef then
      if r.proconfig is null or not exists (select 1 from unnest(r.proconfig) c where c like 'search_path=%') then
        problems := array_append(problems, r.fn || ': SECURITY DEFINER without a fixed search_path');
      elsif exists (select 1 from unnest(r.proconfig) c, unnest(string_to_array(substr(c, 13), ',')) s
                     where c like 'search_path=%' and btrim(s, ' "') not in ('', 'public', 'pg_catalog', 'pg_temp')
                       and (has_schema_privilege('authenticated', btrim(s, ' "'), 'CREATE') or has_schema_privilege('anon', btrim(s, ' "'), 'CREATE'))) then
        problems := array_append(problems, r.fn || ': SECURITY DEFINER search_path names a schema users can create objects in');
      end if;
      if has_function_privilege('authenticated', r.oid, 'EXECUTE') and not (r.sig = any(definer_for_users) or r.sig = any(social_reads)) then
        problems := array_append(problems, r.fn || ': a new SECURITY DEFINER function signed-in users can call (review it, then list it here)');
      end if;
    end if;
  end loop;
  passed := array_append(passed, 'SECURITY DEFINER functions have a fixed search_path, none is callable by anon, and the user-callable ones are listed'::text);

  for r in select unnest(service_only_functions) as fn loop
    if to_regprocedure(r.fn) is null then
      problems := array_append(problems, r.fn || ': listed service-only function is gone (update this test)');
    elsif has_function_privilege('authenticated', r.fn, 'EXECUTE') or has_function_privilege('anon', r.fn, 'EXECUTE') then
      problems := array_append(problems, r.fn || ': signed-in users or anon can call a function only the server may call (grants, plans, purchases)');
    elsif not has_function_privilege('service_role', r.fn, 'EXECUTE') then
      problems := array_append(problems, r.fn || ': the server (service_role) cannot call it');
    end if;
  end loop;
  passed := array_append(passed, 'grant, plan and purchase functions are callable by the server only'::text);

  for r in
    select n.nspname as nsp from pg_namespace n
     where n.nspname not in ('pg_catalog', 'information_schema') and n.nspname not like 'pg_%'
  loop
    if (has_schema_privilege('anon', r.nsp, 'CREATE') or has_schema_privilege('authenticated', r.nsp, 'CREATE'))
       and (r.nsp <> 'public' or current_setting('server_version_num')::int >= 150000) then
      problems := array_append(problems, r.nsp || ': API roles can create objects in this schema');
    end if;
  end loop;
  if has_schema_privilege('anon', 'social_private', 'USAGE') or has_schema_privilege('authenticated', 'social_private', 'USAGE') then
    problems := array_append(problems, 'social_private: API roles can use the schema, so its helpers are callable by name');
  end if;
  if has_table_privilege('anon', 'auth.users', 'SELECT') or has_table_privilege('authenticated', 'auth.users', 'SELECT')
     or has_any_column_privilege('authenticated', 'auth.users', 'SELECT') then
    problems := array_append(problems, 'auth.users: emails are readable through the API');
  end if;
  passed := array_append(passed, 'no API role creates objects anywhere, social_private stays closed, auth.users stays unreadable'::text);

  for r in select unnest(server_only) as rel loop
    if to_regclass(r.rel) is null then
      problems := array_append(problems, r.rel || ': server-only table is gone (update this test)');
      continue;
    end if;
    if has_table_privilege('authenticated', r.rel, 'INSERT') or has_table_privilege('authenticated', r.rel, 'UPDATE')
       or has_table_privilege('authenticated', r.rel, 'DELETE') or has_table_privilege('authenticated', r.rel, 'TRUNCATE')
       or has_any_column_privilege('authenticated', r.rel, 'INSERT') or has_any_column_privilege('authenticated', r.rel, 'UPDATE') then
      problems := array_append(problems, r.rel || ': signed-in users can write a table only the server writes (Pro status, money, rankings)');
    end if;
    if r.rel = any(never_read) and (has_table_privilege('authenticated', r.rel, 'SELECT') or has_any_column_privilege('authenticated', r.rel, 'SELECT')) then
      problems := array_append(problems, r.rel || ': signed-in users can read it');
    end if;
  end loop;
  passed := array_append(passed, 'entitlements, payments, recaps and rankings are written only by the server'::text);

  for r in select unnest(server_columns) as col loop
    if to_regclass(regexp_replace(r.col, '\.[^.]+$', '')) is null
       or not exists (select 1 from pg_attribute a where a.attrelid = to_regclass(regexp_replace(r.col, '\.[^.]+$', ''))
                        and a.attname = regexp_replace(r.col, '^.*\.', '') and not a.attisdropped) then
      problems := array_append(problems, r.col || ': listed server column is gone (update this test)');
    elsif has_column_privilege('authenticated', regexp_replace(r.col, '\.[^.]+$', ''), regexp_replace(r.col, '^.*\.', ''), 'UPDATE')
          and exists (select 1 from pg_policy po where po.polrelid = to_regclass(regexp_replace(r.col, '\.[^.]+$', ''))
                        and po.polcmd in ('w', '*') and (0 = any(po.polroles) or auth_oid = any(po.polroles))) then
      problems := array_append(problems, r.col || ': signed-in users can change a column the server relies on');
    end if;
  end loop;
  for r in select unnest(array['public.tracks.owner', 'public.tracks.r2_key', 'public.tracks.bytes', 'public.tracks.uploaded',
                               'public.share_links.token', 'public.share_links.created_at']) as col loop
    if has_column_privilege('authenticated', regexp_replace(r.col, '\.[^.]+$', ''), regexp_replace(r.col, '^.*\.', ''), 'INSERT') then
      problems := array_append(problems, r.col || ': signed-in users can choose this value on insert');
    end if;
  end loop;
  passed := array_append(passed, 'owner, uploaded, bytes, r2_key, tokens, senders and timestamps the server relies on are not user-writable'::text);

  for r in
    select a.attname from pg_attribute a
     where a.attrelid = 'public.profiles'::regclass and a.attnum > 0 and not a.attisdropped
       and has_column_privilege('authenticated', 'public.profiles', a.attnum, 'SELECT')
  loop
    if not (r.attname = any(profile_card) or r.attname = any(profile_card_baseline)) then
      problems := array_append(problems, 'public.profiles.' || r.attname || ': every signed-in user can read this column of every profile; add it to the public card only on purpose');
    end if;
  end loop;
  passed := array_append(passed, 'profiles show strangers only the public card columns (school and created_at still listed)'::text);

  insert into auth.users (id, email, aud, role) values
    (v, v || '@rules.invalid', 'authenticated', 'authenticated'),
    (w, w || '@rules.invalid', 'authenticated', 'authenticated'),
    (x, x || '@rules.invalid', 'authenticated', 'authenticated');
  update public.profiles set school = 'Guard High', avatar_key = 'a/' || id where id in (v, w);
  insert into public.social_settings (user_id) values (v);
  insert into public.friendships (requester, addressee, status, accepted_at) values (v, w, 'accepted', now());
  insert into public.listening_now (user_id, title, artist) values (v, 'Song', 'Artist');
  insert into public.plays (user_id, title, artist, seconds) values (v, 'Song', 'Artist', 100);
  insert into public.messages (sender, recipient, body) values (v, w, 'private');
  insert into public.messages (sender, recipient, reaction, song_title, song_artist) values (v, w, '🔥', 'Song', 'Artist') returning id into v_msg;
  insert into public.recaps (user_id, week_start, plays, seconds, sign, top_tracks, top_artists)
    values (v, current_date - 7, 5, 500, '{}', '[]', '[]') returning id into v_recap;
  insert into public.notifications (user_id, kind, recap_id) values (v, 'recap', v_recap);
  insert into public.school_weeks values ('Guard High', current_date - 7, 2);
  insert into public.school_tracks values ('Guard High', current_date - 7, 1, 'Song', 'Artist', 5, null, array[v]);
  insert into public.school_listeners values ('Guard High', current_date - 7, 'Artist', 1, v, 1, 5, 500, '[]');
  insert into public.drops (owner, title, visibility) values (v, 'Drop', 'link') returning id into v_drop;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded)
    values (v_drop, v, 'Track', 'u/' || v || '/guard.mp3', 'audio/mpeg', 10, true) returning id into v_track;
  insert into public.share_links (drop_id) values (v_drop);
  insert into public.reports (reporter, track_id, reason) values (v, v_track, 'guard');
  insert into public.blocks (blocker, blocked) values (w, x);
  insert into public.entitlements (user_id, plan, pro_until) values (v, 'pro', now() + interval '30 days');
  insert into public.apple_transactions (original_transaction_id, user_id, product_id, tier, environment, last_transaction_id, expires_at)
    values ('guard_' || v, v, 'backroom.lantern.month', 'pro', 'Production', 'guard_' || v, now() + interval '30 days');
  insert into public.apple_notices (notification_uuid, kind) values ('guard_' || v, 'DID_RENEW');
  insert into public.lantern_devices (user_id, device) values (v, repeat('a', 64));
  insert into public.clean_maps (title_key, length_ms, print, fades, word_count, list_version) values ('guard', 200000, 'p', '[]', 0, 1);
  insert into public.clean_map_votes (map_id, voter) select id, md5(id::text || v::text) from public.clean_maps where title_key = 'guard';
  insert into public.payments (source, external_id, kind, gross_cents) values ('stripe', 'guard_' || v, 'monthly', 499);
  insert into public.expenses (category, amount_cents) values ('other', 1);
  insert into public.account_closing (user_id) values (w);
  insert into public.push_devices (token, user_id) values (repeat('c3', 32), v);
  insert into public.r2_purge (key) values ('u/' || v || '/seeded');
  insert into public.app_attest_keys (key_id, public_key, app_id, environment, user_id) values (rpad('S', 43, 's') || '=', decode(repeat('04', 65), 'hex'), 'T.seeded', 'production', v);
  insert into public.app_attest_challenges (challenge_hash, user_id, purpose, expires_at) values (repeat('5', 64), v, 'assert', now() + interval '5 minutes');
  insert into public.songs (id, title, artist, created_by) values (v, 'Guard', 'Artist', v);
  insert into public.song_aliases (song_id, title_key) values (v, 'guard');
  insert into public.recordings (id, song_id) values (v, v);
  insert into public.recording_sources (namespace, source_id, recording_id) values ('apple', 'guard_' || v, v);
  insert into public.song_redirects (from_song, to_song) values (w, v);
  insert into public.comments (id, song_id, author_id, client_key, body) values (v, v, v, v, 'guard');
  insert into public.comment_reactions (comment_id, user_id) values (v, w);
  insert into public.comment_reports (comment_id, reporter, reason) values (v, w, 'guard');
  insert into public.moderation_events (comment_id, event) values (v, 'created');
  insert into public.contribution_events (comment_id, user_id) values (v, v);
  insert into public.comment_suspensions (user_id) values (x);
  insert into public.song_merges (from_song, into_song, from_title, from_artist, from_provisional, from_created_at) values (w, v, 'Guard', 'Artist', true, now());
  insert into social_private.friend_request_log (requester) values (v);
  insert into public.pro_passes (user_id, ends_at) values (v, now() + interval '7 days');
  insert into public.community_lyrics (title_norm, artist_norm, album_norm, duration_ms, synced, body, body_hash, contributor)
    values ('guard', 'artist', '', 200000, false, 'words', md5('words'), v);
  insert into public.community_lyrics_blocked (title_norm, artist_norm, reason) values ('blocked', 'artist', 'guard');
  insert into public.crash_reports (kind, app_version, app_build, os_version, device, frames) values ('crash', '1', '1', 'iOS 26', 'iPhone17', '[]');
  insert into public.crash_report_intake (hour, taken) values (date_trunc('hour', now()) - interval '2 hours', 1);
  insert into social_private.friend_codes (user_id, code) values (v, md5(v::text));
  insert into social_private.friend_code_uses (user_id, kind) values (v, 'lookup');
  insert into social_private.autoplay_pair_days (pair_from, pair_to, contributor) values ('guard a', 'guard b', md5(v::text));

  untouched_tables := '{}';
  for r in
    select n.nspname, c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
     where c.relkind in ('r', 'p') and n.nspname = any(exposed)
  loop
    execute format('select count(*) from %I.%I', r.nspname, r.relname) into n;
    if n = 0 then untouched_tables := array_append(untouched_tables, r.nspname || '.' || r.relname); end if;
  end loop;
  if cardinality(untouched_tables) > 0 then
    problems := array_append(problems, 'new tables with no seeded row in this test (add one so the stranger sweep covers them): '
                                        || array_to_string(untouched_tables, ', '));
  end if;

  perform set_config('request.jwt.claims', json_build_object('sub', x, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
  for r in
    select n.nspname, c.relname, n.nspname || '.' || c.relname as rel, c.oid
      from pg_class c join pg_namespace n on n.oid = c.relnamespace
     where c.relkind in ('r', 'p', 'v', 'm') and n.nspname = any(exposed)
  loop
    begin
      execute format('select count(*) from %I.%I', r.nspname, r.relname) into n;
      if r.rel = any(cross_user_readable) then
        execute format('select count(*) from %I.%I where id <> auth.uid()', r.nspname, r.relname) into n;
        if n = 0 then problems := array_append(problems, r.rel || ': the stranger sweep expected to see public cards'); end if;
      elsif n > 0 then
        problems := array_append(problems, r.rel || ': a stranger with no friends and no school sees ' || n || ' row(s) of other users');
      end if;
    exception when insufficient_privilege then null;
    end;
  end loop;
  passed := array_append(passed, 'a stranger sees no other user''s rows anywhere except public profile cards'::text);

  perform set_config('request.jwt.claims', json_build_object('sub', w, 'role', 'authenticated')::text, true);
  for r in select unnest(own_rows_only) as rel loop
    begin
      execute format('select count(*) from %s where user_id <> auth.uid()', r.rel) into n;
      if n > 0 then
        problems := array_append(problems, r.rel || ': a friend and schoolmate sees ' || n || ' row(s) of another user');
      end if;
    exception when insufficient_privilege then null;
    end;
  end loop;
  perform set_config('request.jwt.claims', json_build_object('sub', x, 'role', 'authenticated')::text, true);
  passed := array_append(passed, 'a friend and schoolmate sees no other user''s plan row'::text);

  for r in
    select n.nspname, c.relname, n.nspname || '.' || c.relname as rel,
           (select a.attname from pg_attribute a where a.attrelid = c.oid and a.attnum > 0 and not a.attisdropped
               and a.attidentity = '' and a.attgenerated = ''
               and has_column_privilege('authenticated', c.oid, a.attnum, 'UPDATE') order by a.attnum limit 1) as col
      from pg_class c join pg_namespace n on n.oid = c.relnamespace
     where c.relkind in ('r', 'p') and n.nspname = any(exposed)
  loop
    if r.col is not null then
      begin
        execute format('update %I.%I set %I = %I', r.nspname, r.relname, r.col, r.col);
        get diagnostics n = row_count;
        if n > (case when r.rel = 'public.profiles' then 1 else 0 end) then
          problems := array_append(problems, r.rel || ': a stranger could update ' || n || ' row(s) of other users');
        end if;
      exception when insufficient_privilege then null;
      end;
    end if;
    begin
      execute format('delete from %I.%I', r.nspname, r.relname);
      get diagnostics n = row_count;
      if n > 0 then problems := array_append(problems, r.rel || ': a stranger could delete ' || n || ' row(s) of other users'); end if;
    exception when insufficient_privilege then null;
    end;
  end loop;
  execute 'reset role';
  passed := array_append(passed, 'a stranger can update or delete no other user''s rows anywhere'::text);

  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
  execute 'set local role anon';
  for r in
    select n.nspname, c.relname, n.nspname || '.' || c.relname as rel
      from pg_class c join pg_namespace n on n.oid = c.relnamespace
     where c.relkind in ('r', 'p', 'v', 'm') and n.nspname = any(exposed)
  loop
    begin
      execute format('select count(*) from %I.%I', r.nspname, r.relname) into n;
      problems := array_append(problems, r.rel || ': anon could read it (' || n || ' rows)');
    exception when insufficient_privilege then null;
    end;
  end loop;
  begin
    perform * from public.school_chart();
    problems := array_append(problems, 'public.school_chart: anon could call it');
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'anon reads nothing and calls nothing'::text);

  if cardinality(problems) > 0 then
    raise exception 'FAIL: % problem(s): %', cardinality(problems), array_to_string(problems, ' || ');
  end if;
  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
