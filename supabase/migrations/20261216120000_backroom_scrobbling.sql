create schema scrobble;
revoke all on schema scrobble from public, anon, authenticated;
grant usage on schema scrobble to service_role;

create table scrobble.api_keys (
  api_key    text primary key check (api_key ~ '^[0-9a-f]{32}$'),
  secret     text not null check (secret ~ '^[0-9a-f]{32}$'),
  owner      uuid not null references auth.users on delete cascade,
  name       text not null check (length(name) between 1 and 100),
  app_for    uuid unique references auth.users on delete cascade,
  suspended  boolean not null default false,
  created_at timestamptz not null default now()
);
create index api_keys_owner on scrobble.api_keys (owner);

create table scrobble.tokens (
  token      text primary key check (token ~ '^[0-9a-f]{32}$'),
  api_key    text not null references scrobble.api_keys on delete cascade,
  user_id    uuid references auth.users on delete cascade,
  created_at timestamptz not null default now()
);
create index tokens_api_key on scrobble.tokens (api_key);
create index tokens_user on scrobble.tokens (user_id);

create table scrobble.sessions (
  key_hash   bytea primary key,
  api_key    text not null references scrobble.api_keys on delete cascade,
  user_id    uuid not null references auth.users on delete cascade,
  created_at timestamptz not null default now()
);
create index sessions_api_key on scrobble.sessions (api_key);
create index sessions_user on scrobble.sessions (user_id);

create table scrobble.plays (
  id           bigint generated always as identity primary key,
  user_id      uuid not null references auth.users on delete cascade,
  api_key      text references scrobble.api_keys on delete set null,
  artist       text not null check (length(artist) between 1 and 1024),
  track        text not null check (length(track) between 1 and 1024),
  album        text not null default '' check (length(album) <= 1024),
  album_artist text not null default '' check (length(album_artist) <= 1024),
  played_at    timestamptz not null,
  duration     int check (duration between 0 and 86400),
  received_at  timestamptz not null default now()
);
create unique index plays_once on scrobble.plays (user_id, played_at, lower(artist), lower(track));
create index plays_by_time on scrobble.plays (user_id, played_at desc);
create index plays_received on scrobble.plays (user_id, received_at);
create index plays_api_key on scrobble.plays (api_key);

create table scrobble.now_playing (
  user_id      uuid primary key references auth.users on delete cascade,
  artist       text not null check (length(artist) between 1 and 1024),
  track        text not null check (length(track) between 1 and 1024),
  album        text not null default '' check (length(album) <= 1024),
  album_artist text not null default '' check (length(album_artist) <= 1024),
  duration     int check (duration between 0 and 86400),
  started_at   timestamptz not null default now()
);

create table scrobble.loves (
  user_id  uuid not null references auth.users on delete cascade,
  artist   text not null check (length(artist) between 1 and 1024),
  track    text not null check (length(track) between 1 and 1024),
  loved_at timestamptz not null default now()
);
create unique index loves_once on scrobble.loves (user_id, lower(artist), lower(track));

create table scrobble.settings (
  user_id uuid primary key references auth.users on delete cascade,
  public  boolean not null default false
);

revoke all on all tables in schema scrobble from public, anon, authenticated;
grant select, insert, update, delete on all tables in schema scrobble to service_role;
alter table scrobble.api_keys enable row level security;
alter table scrobble.tokens enable row level security;
alter table scrobble.sessions enable row level security;
alter table scrobble.plays enable row level security;
alter table scrobble.now_playing enable row level security;
alter table scrobble.loves enable row level security;
alter table scrobble.settings enable row level security;

create function scrobble.hex(p_bytes int) returns text
language sql volatile set search_path = '' as $$
  select encode(extensions.gen_random_bytes(p_bytes), 'hex')
$$;

create function scrobble.name_of(p_user uuid) returns text
language sql stable set search_path = '' as $$
  select coalesce((select p.handle from public.profiles p where p.id = p_user),
                  'u-' || left(replace(p_user::text, '-', ''), 12))
$$;

create function scrobble.user_named(p_name text) returns uuid
language sql stable set search_path = '' as $$
  select coalesce(
    (select p.id from public.profiles p where p.handle = lower(p_name)),
    (select u.id from auth.users u
      where lower(p_name) ~ '^u-[0-9a-f]{12}$'
        and left(replace(u.id::text, '-', ''), 12) = substr(lower(p_name), 3)
        and not exists (select 1 from public.profiles p where p.id = u.id and p.handle is not null)
      limit 1))
$$;

create function scrobble.open_session(p_api_key text, p_user uuid) returns text
language plpgsql volatile set search_path = '' as $$
declare
  sk text := scrobble.hex(16);
begin
  insert into scrobble.sessions (key_hash, api_key, user_id)
  values (extensions.digest(sk, 'sha256'), p_api_key, p_user);
  return sk;
end $$;

create function public.scrobble_new_key(p_owner uuid, p_name text)
returns table (api_key text, secret text)
language plpgsql security definer set search_path = '' as $$
declare
  k text := scrobble.hex(16);
  s text := scrobble.hex(16);
begin
  if p_owner is null or not exists (select 1 from auth.users u where u.id = p_owner) then
    raise exception 'no such account' using errcode = 'insufficient_privilege';
  end if;
  if p_name is null or length(btrim(p_name)) not between 1 and 100 then
    raise exception 'name the app' using errcode = 'check_violation';
  end if;
  if (select count(*) from scrobble.api_keys a where a.owner = p_owner and a.app_for is null) >= 20 then
    raise exception 'at most 20 api keys per account' using errcode = 'check_violation';
  end if;
  insert into scrobble.api_keys (api_key, secret, owner, name) values (k, s, p_owner, btrim(p_name));
  return query select k, s;
end $$;

create function public.scrobble_key(p_api_key text)
returns table (secret text, suspended boolean, name text)
language sql stable security definer set search_path = '' as $$
  select a.secret, a.suspended, a.name from scrobble.api_keys a where a.api_key = p_api_key
$$;

create function public.scrobble_new_token(p_api_key text) returns text
language plpgsql security definer set search_path = '' as $$
declare
  t text := scrobble.hex(16);
begin
  delete from scrobble.tokens where created_at < now() - interval '60 minutes';
  insert into scrobble.tokens (token, api_key) values (t, p_api_key);
  return t;
end $$;

create function public.scrobble_approve_token(p_token text, p_user uuid) returns text
language plpgsql security definer set search_path = '' as $$
declare
  app text;
begin
  update scrobble.tokens t set user_id = p_user
   where t.token = p_token and t.user_id is null and t.created_at >= now() - interval '60 minutes'
  returning (select a.name from scrobble.api_keys a where a.api_key = t.api_key) into app;
  return app;
end $$;

create function public.scrobble_session_from_token(p_api_key text, p_token text)
returns table (status text, name text, sk text)
language plpgsql security definer set search_path = '' as $$
declare
  t scrobble.tokens;
begin
  select * into t from scrobble.tokens where token = p_token and api_key = p_api_key for update;
  if not found then
    return query select 'invalid'::text, null::text, null::text;
  elsif t.created_at < now() - interval '60 minutes' then
    delete from scrobble.tokens where token = p_token;
    return query select 'expired'::text, null::text, null::text;
  elsif t.user_id is null then
    return query select 'unauthorized'::text, null::text, null::text;
  else
    delete from scrobble.tokens where token = p_token;
    return query select 'ok'::text, scrobble.name_of(t.user_id), scrobble.open_session(p_api_key, t.user_id);
  end if;
end $$;

create function public.scrobble_session_for_user(p_api_key text, p_user uuid)
returns table (name text, sk text)
language sql volatile security definer set search_path = '' as $$
  select scrobble.name_of(p_user), scrobble.open_session(p_api_key, p_user)
$$;

create function public.scrobble_app_session(p_user uuid)
returns table (api_key text, secret text, name text, sk text)
language plpgsql security definer set search_path = '' as $$
declare
  k scrobble.api_keys;
begin
  if p_user is null or not exists (select 1 from auth.users u where u.id = p_user) then
    raise exception 'no such account' using errcode = 'insufficient_privilege';
  end if;
  select * into k from scrobble.api_keys a where a.app_for = p_user;
  if not found then
    insert into scrobble.api_keys (api_key, secret, owner, name, app_for)
    values (scrobble.hex(16), scrobble.hex(16), p_user, 'Backroom', p_user)
    returning * into k;
  end if;
  delete from scrobble.sessions s where s.api_key = k.api_key;
  return query select k.api_key, k.secret, scrobble.name_of(p_user), scrobble.open_session(k.api_key, p_user);
end $$;

create function public.scrobble_session(p_api_key text, p_sk text)
returns table (user_id uuid, name text)
language sql stable security definer set search_path = '' as $$
  select s.user_id, scrobble.name_of(s.user_id) from scrobble.sessions s
   where s.key_hash = extensions.digest(p_sk, 'sha256') and s.api_key = p_api_key
$$;

create function public.scrobble_user_email(p_name text) returns text
language sql stable security definer set search_path = '' as $$
  select u.email from auth.users u where u.id = scrobble.user_named(p_name)
$$;

create function public.scrobble_add(p_user uuid, p_api_key text, p_items jsonb) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  room int;
  answers jsonb := '[]'::jsonb;
  it jsonb;
  added int;
begin
  if jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) > 50 then
    raise exception 'at most 50 scrobbles at once' using errcode = 'check_violation';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('scrobble:' || p_user::text, 0));
  select 2800 - count(*) into room from scrobble.plays
   where user_id = p_user and received_at > now() - interval '24 hours';
  for it in select value from jsonb_array_elements(p_items) loop
    if room <= 0 then
      answers := answers || '"daily"'::jsonb;
      continue;
    end if;
    insert into scrobble.plays (user_id, api_key, artist, track, album, album_artist, played_at, duration)
    values (p_user, p_api_key, it->>'artist', it->>'track', coalesce(it->>'album', ''),
            coalesce(it->>'album_artist', ''), to_timestamp((it->>'ts')::bigint), (it->>'duration')::int)
    on conflict (user_id, played_at, lower(artist), lower(track)) do nothing;
    get diagnostics added = row_count;
    room := room - added;
    delete from scrobble.now_playing n
     where n.user_id = p_user and lower(n.artist) = lower(it->>'artist') and lower(n.track) = lower(it->>'track');
    answers := answers || '"ok"'::jsonb;
  end loop;
  return answers;
end $$;

create function public.scrobble_now(p_user uuid, p_item jsonb) returns void
language sql security definer set search_path = '' as $$
  insert into scrobble.now_playing (user_id, artist, track, album, album_artist, duration, started_at)
  values (p_user, p_item->>'artist', p_item->>'track', coalesce(p_item->>'album', ''),
          coalesce(p_item->>'album_artist', ''), (p_item->>'duration')::int, now())
  on conflict (user_id) do update set artist = excluded.artist, track = excluded.track, album = excluded.album,
    album_artist = excluded.album_artist, duration = excluded.duration, started_at = excluded.started_at
$$;

create function public.scrobble_love(p_user uuid, p_artist text, p_track text, p_loved boolean) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if p_loved then
    insert into scrobble.loves (user_id, artist, track) values (p_user, p_artist, p_track)
    on conflict (user_id, lower(artist), lower(track)) do nothing;
  else
    delete from scrobble.loves l
     where l.user_id = p_user and lower(l.artist) = lower(p_artist) and lower(l.track) = lower(p_track);
  end if;
end $$;

create function public.scrobble_set_public(p_user uuid, p_public boolean) returns void
language sql security definer set search_path = '' as $$
  insert into scrobble.settings (user_id, public) values (p_user, p_public)
  on conflict (user_id) do update set public = excluded.public
$$;

create function public.scrobble_user(p_name text, p_viewer uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  who uuid := case when p_name is null or p_name = '' then p_viewer else scrobble.user_named(p_name) end;
  answer jsonb;
begin
  if who is null then
    return null;
  end if;
  if who is distinct from p_viewer
     and not coalesce((select s.public from scrobble.settings s where s.user_id = who), false) then
    return jsonb_build_object('readable', false);
  end if;
  select jsonb_build_object(
    'readable', true,
    'id', who,
    'name', scrobble.name_of(who),
    'registered', extract(epoch from (select u.created_at from auth.users u where u.id = who))::bigint,
    'playcount', count(*),
    'artist_count', count(distinct lower(p.artist)),
    'track_count', count(distinct lower(p.artist) || chr(1) || lower(p.track)),
    'album_count', count(distinct lower(case when p.album_artist = '' then p.artist else p.album_artist end) || chr(1) || lower(p.album))
                   filter (where p.album <> ''))
    into answer
    from scrobble.plays p where p.user_id = who;
  return answer;
end $$;

create function public.scrobble_recent(p_user uuid, p_from bigint, p_to bigint, p_limit int, p_page int) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  lim int := least(greatest(coalesce(p_limit, 50), 1), 200);
  pg int := greatest(coalesce(p_page, 1), 1);
  total bigint;
  rows jsonb;
  now_row jsonb;
begin
  select count(*) into total from scrobble.plays p
   where p.user_id = p_user
     and (p_from is null or p.played_at >= to_timestamp(p_from))
     and (p_to is null or p.played_at <= to_timestamp(p_to));
  select coalesce(jsonb_agg(r order by r.ts desc), '[]'::jsonb) into rows from (
    select p.artist, p.track, p.album, extract(epoch from p.played_at)::bigint as ts,
           exists (select 1 from scrobble.loves l where l.user_id = p.user_id
                    and lower(l.artist) = lower(p.artist) and lower(l.track) = lower(p.track)) as loved
      from scrobble.plays p
     where p.user_id = p_user
       and (p_from is null or p.played_at >= to_timestamp(p_from))
       and (p_to is null or p.played_at <= to_timestamp(p_to))
     order by p.played_at desc, p.id desc
     limit lim offset (pg - 1) * lim) r;
  if pg = 1 and p_to is null then
    select jsonb_build_object('artist', n.artist, 'track', n.track, 'album', n.album,
             'loved', exists (select 1 from scrobble.loves l where l.user_id = n.user_id
                               and lower(l.artist) = lower(n.artist) and lower(l.track) = lower(n.track)))
      into now_row from scrobble.now_playing n
     where n.user_id = p_user and n.started_at + make_interval(secs => coalesce(n.duration, 600)) > now();
  end if;
  return jsonb_build_object('total', total, 'tracks', rows, 'now', now_row);
end $$;

create function public.scrobble_top(p_user uuid, p_kind text, p_since bigint, p_limit int, p_page int) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  lim int := least(greatest(coalesce(p_limit, 50), 1), 1000);
  pg int := greatest(coalesce(p_page, 1), 1);
  answer jsonb;
begin
  if p_kind not in ('artist', 'track', 'album') then
    raise exception 'unknown chart' using errcode = 'check_violation';
  end if;
  with plays as (
    select p.*, case when p.album_artist = '' then p.artist else p.album_artist end as credit
      from scrobble.plays p
     where p.user_id = p_user and (p_since is null or p.played_at >= to_timestamp(p_since))
       and (p_kind <> 'album' or p.album <> '')
  ), groups as (
    select (array_agg(case p_kind when 'album' then credit else artist end order by played_at desc))[1] as artist,
           (array_agg(case p_kind when 'track' then track when 'album' then album end order by played_at desc))[1] as name,
           count(*) as plays
      from plays
     group by lower(case p_kind when 'album' then credit else artist end),
              lower(case p_kind when 'track' then track when 'album' then album else '' end)
  ), ranked as (
    select g.*, row_number() over (order by g.plays desc, lower(coalesce(g.name, g.artist)), lower(g.artist)) as rank
      from groups g
  )
  select jsonb_build_object(
           'total', (select count(*) from groups),
           'rows', coalesce((select jsonb_agg(jsonb_build_object('artist', r.artist, 'name', r.name,
                                                                 'playcount', r.plays, 'rank', r.rank) order by r.rank)
                               from ranked r where r.rank > (pg - 1) * lim and r.rank <= pg * lim), '[]'::jsonb))
    into answer;
  return answer;
end $$;

do $$
declare
  f text;
begin
  foreach f in array array[
    'public.scrobble_new_key(uuid,text)', 'public.scrobble_key(text)', 'public.scrobble_new_token(text)',
    'public.scrobble_approve_token(text,uuid)', 'public.scrobble_session_from_token(text,text)',
    'public.scrobble_session_for_user(text,uuid)', 'public.scrobble_app_session(uuid)', 'public.scrobble_session(text,text)',
    'public.scrobble_user_email(text)', 'public.scrobble_add(uuid,text,jsonb)', 'public.scrobble_now(uuid,jsonb)',
    'public.scrobble_love(uuid,text,text,boolean)', 'public.scrobble_set_public(uuid,boolean)',
    'public.scrobble_user(text,uuid)', 'public.scrobble_recent(uuid,bigint,bigint,integer,integer)',
    'public.scrobble_top(uuid,text,bigint,integer,integer)'] loop
    execute format('revoke execute on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
  foreach f in array array['scrobble.hex(integer)', 'scrobble.name_of(uuid)', 'scrobble.user_named(text)',
                           'scrobble.open_session(text,uuid)'] loop
    execute format('revoke execute on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;
