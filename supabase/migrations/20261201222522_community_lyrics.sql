create schema if not exists lyrics_private;
revoke all on schema lyrics_private from public, anon, authenticated;
create function lyrics_private.norm(t text) returns text
language plpgsql immutable set search_path = '' as $$
declare
  s text := lower(btrim(coalesce(t, '')));
  r text;
begin
  for i in 1..3 loop
    r := btrim(regexp_replace(
      s, '\s*(?:[\(\[]\s*(?:feat\.?|ft\.?|featuring)\s+[^)\]]+[\)\]]|\s(?:feat\.?|ft\.?|featuring)\s+.+)\s*$', ''));
    exit when r = '' or r = s;
    s := r;
  end loop;
  return btrim(regexp_replace(s, '\s+', ' ', 'g'));
end
$$;
revoke execute on function lyrics_private.norm(text) from public, anon;
grant usage on schema lyrics_private to service_role;
grant execute on function lyrics_private.norm(text) to service_role;
create table public.community_lyrics (
  id bigint generated always as identity primary key,
  title_norm text not null check (length(title_norm) between 1 and 300),
  artist_norm text not null check (length(artist_norm) between 1 and 300),
  album_norm text not null check (length(album_norm) <= 300),
  duration_ms integer not null check (duration_ms between 1000 and 7200000),
  synced boolean not null,
  body text not null check (length(body) between 1 and 100000),
  body_hash text not null,
  contributor uuid references auth.users on delete set null,
  created_at timestamptz not null default now(),
  check (not synced or body ~ '\[\d{1,3}:\d{2}')
);
create unique index community_lyrics_one_body on public.community_lyrics (title_norm, artist_norm, album_norm, body_hash);
create index community_lyrics_song on public.community_lyrics (title_norm, artist_norm, album_norm, duration_ms);
create index community_lyrics_contributor_time on public.community_lyrics (contributor, created_at);
create table public.community_lyrics_blocked (
  title_norm text not null check (length(title_norm) between 1 and 300),
  artist_norm text not null check (length(artist_norm) between 1 and 300),
  reason text not null check (length(reason) between 1 and 1000),
  created_at timestamptz not null default now(),
  primary key (title_norm, artist_norm)
);
alter table public.community_lyrics enable row level security;
alter table public.community_lyrics_blocked enable row level security;
revoke all on public.community_lyrics, public.community_lyrics_blocked from anon, authenticated;
grant all on public.community_lyrics, public.community_lyrics_blocked to service_role;
create function lyrics_private.refuse_blocked() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if exists (select 1 from public.community_lyrics_blocked b where b.title_norm = new.title_norm and b.artist_norm = new.artist_norm) then
    raise exception 'this song is blocked' using errcode = '23514';
  end if;
  return new;
end
$$;
revoke execute on function lyrics_private.refuse_blocked() from public, anon, authenticated;
create trigger community_lyrics_refuse_blocked before insert on public.community_lyrics for each row execute function lyrics_private.refuse_blocked();
create function public.community_lyrics_get(p_title text, p_artist text, p_album text, p_duration_ms integer)
returns table (synced boolean, body text)
language plpgsql security definer set search_path = '' stable as $$
declare
  t text := lyrics_private.norm(p_title);
  a text := lyrics_private.norm(p_artist);
  al text := lyrics_private.norm(p_album);
begin
  if auth.uid() is null then raise exception 'sign in first' using errcode = '42501'; end if;
  if t = '' or a = '' or p_duration_ms is null then return; end if;
  if exists (select 1 from public.community_lyrics_blocked b where b.title_norm = t and b.artist_norm = a) then return; end if;
  return query
    select c.synced, c.body from public.community_lyrics c
    where c.title_norm = t and c.artist_norm = a and c.album_norm = al
      and c.duration_ms between p_duration_ms - 2000 and p_duration_ms + 2000
    order by c.synced desc, c.created_at desc, c.id desc limit 1;
end
$$;
revoke execute on function public.community_lyrics_get(text, text, text, integer) from public, anon;
grant execute on function public.community_lyrics_get(text, text, text, integer) to authenticated;
create function public.community_lyrics_put(p_title text, p_artist text, p_album text, p_duration_ms integer, p_synced boolean, p_body text)
returns text
language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  t text := lyrics_private.norm(p_title);
  a text := lyrics_private.norm(p_artist);
  al text := lyrics_private.norm(p_album);
  hash text;
  added int;
begin
  if uid is null then raise exception 'sign in first' using errcode = '42501'; end if;
  if t = '' or length(t) > 300 or a = '' or length(a) > 300 or length(al) > 300 then raise exception 'bad song details' using errcode = '23514'; end if;
  if p_duration_ms is null or p_duration_ms not between 1000 and 7200000 then raise exception 'bad length' using errcode = '23514'; end if;
  if p_body is null or btrim(p_body, E' \t\r\n') = '' or length(p_body) > 100000 then raise exception 'bad lyrics text' using errcode = '23514'; end if;
  if p_synced is null or (p_synced and p_body !~ '\[\d{1,3}:\d{2}') then raise exception 'timed lyrics need time tags' using errcode = '23514'; end if;
  if exists (select 1 from public.community_lyrics_blocked b where b.title_norm = t and b.artist_norm = a) then return 'blocked'; end if;
  hash := md5(btrim(p_body, E' \t\r\n'));
  if exists (select 1 from public.community_lyrics c where c.title_norm = t and c.artist_norm = a and c.album_norm = al and c.body_hash = hash) then return 'duplicate'; end if;
  if (select count(*) from public.community_lyrics c where c.contributor = uid and c.created_at > now() - interval '1 day') >= 500 then return 'limit'; end if;
  insert into public.community_lyrics (title_norm, artist_norm, album_norm, duration_ms, synced, body, body_hash, contributor)
    values (t, a, al, p_duration_ms, p_synced, btrim(p_body, E' \t\r\n'), hash, uid) on conflict do nothing;
  get diagnostics added = row_count;
  return case when added = 1 then 'added' else 'duplicate' end;
end
$$;
revoke execute on function public.community_lyrics_put(text, text, text, integer, boolean, text) from public, anon;
grant execute on function public.community_lyrics_put(text, text, text, integer, boolean, text) to authenticated;
