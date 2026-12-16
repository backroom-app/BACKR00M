do $$
declare
  passed text[] := '{}';
  a uuid := gen_random_uuid();
  dl uuid;
  other uuid;
  closed uuid;
  t_listen uuid;
  t_other uuid;
  t_removed uuid;
  t_pending uuid;
  t_closed uuid;
  tok_stream text;
  tok_save text;
  tok_old text;
  tok_closed text;
  r record;
  n int;
begin
  insert into auth.users (id, email, aud, role, email_confirmed_at) values (a, a || '@rules.invalid', 'authenticated', 'authenticated', now());
  insert into public.drops (owner, title, visibility) values (a, 'WIP', 'link') returning id into dl;
  insert into public.drops (owner, title, visibility) values (a, 'Other', 'link') returning id into other;
  insert into public.drops (owner, title, visibility) values (a, 'Closed', 'link') returning id into closed;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, duration_s, uploaded)
    values (dl, a, 'Demo', 'u/' || a || '/demo', 'audio/mpeg', 10, 245, true) returning id into t_listen;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded)
    values (other, a, 'Elsewhere', 'u/' || a || '/elsewhere', 'audio/mpeg', 10, true) returning id into t_other;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded)
    values (dl, a, 'Gone', 'u/' || a || '/gone', 'audio/mpeg', 10, true) returning id into t_removed;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded)
    values (dl, a, 'Half', 'u/' || a || '/half', 'audio/mpeg', 10, false) returning id into t_pending;
  insert into public.tracks (drop_id, owner, title, r2_key, mime, bytes, uploaded)
    values (closed, a, 'Shut', 'u/' || a || '/shut', 'audio/mpeg', 10, true) returning id into t_closed;
  update public.tracks set removed_at = now(), removed_reason = 'test' where id = t_removed;
  insert into public.share_links (drop_id, allow_download) values (dl, false) returning token into tok_stream;
  insert into public.share_links (drop_id, allow_download) values (dl, true) returning token into tok_save;
  insert into public.share_links (drop_id, allow_download, expires_at) values (dl, true, now() - interval '1 minute') returning token into tok_old;
  insert into public.share_links (drop_id, allow_download) values (closed, true) returning token into tok_closed;
  update public.drops set visibility = 'private' where id = closed;

  select * into r from public.share_play(tok_stream, t_listen);
  if r.r2_key is distinct from 'u/' || a || '/demo' or r.allow_download is distinct from false or r.duration_s is distinct from 245 then
    raise exception 'FAIL: a stream-only link answered %', row_to_json(r);
  end if;
  passed := array_append(passed, 'a stream-only link gives the track with allow_download false and its length'::text);

  select * into r from public.share_play(tok_save, t_listen);
  if r.allow_download is distinct from true then raise exception 'FAIL: a download link answered %', row_to_json(r); end if;
  passed := array_append(passed, 'a link with downloads on says so'::text);

  update public.share_links set allow_download = false where token = tok_save;
  select * into r from public.share_play(tok_save, t_listen);
  if r.allow_download is distinct from false then raise exception 'FAIL: turning downloads off on a link was not read at once'; end if;
  passed := array_append(passed, 'turning downloads off on a link takes effect at the next request'::text);

  select count(*) into n from public.share_play(tok_stream, t_other);
  if n <> 0 then raise exception 'FAIL: a link opened a track of another drop'; end if;
  select count(*) into n from public.share_play(tok_stream, t_removed);
  if n <> 0 then raise exception 'FAIL: a link opened a taken-down track'; end if;
  select count(*) into n from public.share_play(tok_stream, t_pending);
  if n <> 0 then raise exception 'FAIL: a link opened a track still uploading'; end if;
  select count(*) into n from public.share_play(tok_old, t_listen);
  if n <> 0 then raise exception 'FAIL: an expired link still opened a track'; end if;
  select count(*) into n from public.share_play(tok_closed, t_closed);
  if n <> 0 then raise exception 'FAIL: a link to a drop made private still opened a track'; end if;
  select count(*) into n from public.share_play('nope', t_listen);
  if n <> 0 then raise exception 'FAIL: an unknown token opened a track'; end if;
  passed := array_append(passed, 'other drops, taken-down, unfinished, expired, private and unknown links give nothing'::text);

  if has_function_privilege('anon', 'public.share_play(text, uuid)', 'EXECUTE')
     or has_function_privilege('authenticated', 'public.share_play(text, uuid)', 'EXECUTE') then
    raise exception 'FAIL: share_play is callable from the app; it hands out storage keys';
  end if;
  if not has_function_privilege('service_role', 'public.share_play(text, uuid)', 'EXECUTE') then
    raise exception 'FAIL: sign-play (service role) cannot call share_play';
  end if;
  passed := array_append(passed, 'only the server (service role) can call share_play'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
