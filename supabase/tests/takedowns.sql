do $$
declare
  u uuid := gen_random_uuid();
  dr uuid;
  kept uuid;
  taken uuid;
  back uuid;
  due text[];
  n int;
  fn text;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role, email_confirmed_at)
    values (u, u || '@rules.invalid', 'authenticated', 'authenticated', now());
  insert into public.drops (owner, title) values (u, 'T') returning id into dr;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded)
    values (dr, u, 'Kept', 'u/' || u || '/kept', 'audio/mpeg', 1000, true) returning id into kept;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded)
    values (dr, u, 'Taken', 'u/' || u || '/taken', 'audio/mpeg', 1000, true) returning id into taken;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded)
    values (dr, u, 'Back', 'u/' || u || '/back', 'audio/mpeg', 1000, true) returning id into back;

  perform public.takedown_track(taken, 'dmca');
  perform public.takedown_track(back, 'mistake');
  perform public.takedown_track(taken, 'dmca again');
  if (select count(*) from public.r2_purge where key like 'u/' || u || '/%') <> 2 then
    raise exception 'FAIL: a takedown does not queue its audio file for deletion once: %',
      (select array_agg(key) from public.r2_purge where key like 'u/' || u || '/%');
  end if;
  passed := array_append(passed, 'a takedown queues the track''s audio file for deletion from R2, once'::text);

  update public.tracks set removed_at = null, removed_reason = null where id = back;
  execute 'set local role service_role';
  select array_agg(k) into due from public.r2_purge_due(100) k where k like 'u/' || u || '/%';
  if due is not null then
    raise exception 'FAIL: files are handed out for deletion the day they are taken down: %', due;
  end if;
  execute 'reset role';
  if exists (select 1 from public.r2_purge where key = 'u/' || u || '/back') then
    raise exception 'FAIL: a restored track''s file stays queued for deletion';
  end if;
  update public.r2_purge set queued_at = now() - interval '29 days 23 hours' where key like 'u/' || u || '/%';
  execute 'set local role service_role';
  select array_agg(k) into due from public.r2_purge_due(100) k where k like 'u/' || u || '/%';
  if due is not null then
    raise exception 'FAIL: files taken down less than 30 days ago are handed out for deletion: %', due;
  end if;
  execute 'reset role';
  passed := array_append(passed, 'a taken-down file waits 30 days before it is handed out for deletion'::text);
  update public.r2_purge set queued_at = now() - interval '30 days 1 minute' where key like 'u/' || u || '/%';
  execute 'set local role service_role';
  select array_agg(k) into due from public.r2_purge_due(100) k where k like 'u/' || u || '/%';
  if due is distinct from array['u/' || u || '/taken'] then
    raise exception 'FAIL: the files due for deletion are % (only the taken-down track''s, not a restored or kept one)', due;
  end if;
  n := public.r2_purge_done(array['u/' || u || '/taken']);
  if n <> 1 or exists (select 1 from public.r2_purge where key like 'u/' || u || '/%') then
    raise exception 'FAIL: a deleted file stays queued (% marked done)', n;
  end if;
  execute 'reset role';
  if (select removed_at from public.tracks where id = taken) is null then
    raise exception 'FAIL: deleting the audio brought the track back';
  end if;
  passed := array_append(passed, 'only files of tracks still taken down are handed out, a restored track''s file is never deleted, and a deleted file leaves the queue'::text);

  foreach fn in array array['public.r2_purge_due(integer)', 'public.r2_purge_done(text[])', 'public.takedown_track(uuid,text)'] loop
    if has_function_privilege('authenticated', fn, 'EXECUTE') or has_function_privilege('anon', fn, 'EXECUTE') then
      raise exception 'FAIL: signed-in users or anon can call %', fn;
    end if;
  end loop;
  if has_table_privilege('authenticated', 'public.r2_purge', 'SELECT') or has_table_privilege('anon', 'public.r2_purge', 'SELECT')
     or has_table_privilege('authenticated', 'public.r2_purge', 'INSERT') or has_table_privilege('authenticated', 'public.r2_purge', 'DELETE') then
    raise exception 'FAIL: signed-in users or anon can read or change the R2 deletion queue';
  end if;
  passed := array_append(passed, 'only the server reads or changes the R2 deletion queue'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
