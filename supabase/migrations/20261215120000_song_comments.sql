create table public.songs (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 300),
  artist text not null check (char_length(artist) between 1 and 300),
  provisional boolean not null default true,
  created_by uuid references auth.users on delete set null,
  created_at timestamptz not null default now()
);
create index songs_created_by on public.songs (created_by) where created_by is not null;

create table public.song_aliases (
  song_id uuid not null references public.songs on delete cascade,
  title_key text not null check (char_length(title_key) between 1 and 700),
  primary key (song_id, title_key)
);
create index song_aliases_key on public.song_aliases (title_key);

create table public.recordings (
  id uuid primary key default gen_random_uuid(),
  song_id uuid not null references public.songs on delete cascade,
  label text not null default 'Original' check (char_length(label) between 1 and 60),
  length_ms integer check (length_ms is null or length_ms between 1000 and 21600000),
  offset_ms integer not null default 0 check (offset_ms between -600000 and 600000),
  created_at timestamptz not null default now()
);
create index recordings_song on public.recordings (song_id);

create table public.recording_sources (
  namespace text not null check (namespace ~ '^[a-z][a-z0-9._-]{0,40}(:[A-Za-z0-9._-]{1,80})?$'),
  source_id text not null check (char_length(source_id) between 1 and 200),
  recording_id uuid not null references public.recordings on delete cascade,
  primary key (namespace, source_id)
);
create index recording_sources_recording on public.recording_sources (recording_id);

create table public.song_redirects (
  from_song uuid primary key,
  to_song uuid not null references public.songs on delete cascade
);
create index song_redirects_to on public.song_redirects (to_song);

create table public.comments (
  id uuid primary key default gen_random_uuid(),
  song_id uuid not null references public.songs on delete cascade,
  recording_id uuid references public.recordings on delete set null,
  author_id uuid references auth.users on delete set null,
  parent_id uuid references public.comments on delete cascade,
  reply_to uuid references auth.users on delete set null,
  client_key uuid not null,
  body text not null check (char_length(body) <= 2000),
  start_ms integer check (start_ms is null or start_ms >= 0),
  end_ms integer,
  status text not null default 'published' check (status in ('pending', 'published', 'hidden', 'deleted')),
  like_count integer not null default 0,
  reply_count integer not null default 0,
  edited_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (end_ms is null or (start_ms is not null and end_ms >= start_ms)),
  check (start_ms is null or recording_id is not null or status = 'deleted'),
  check (status = 'deleted' or char_length(body) >= 1)
);
create unique index comments_one_per_key on public.comments (author_id, client_key) where author_id is not null;
create index comments_song_time on public.comments (song_id, created_at desc, id desc);
create index comments_parent on public.comments (parent_id, created_at) where parent_id is not null;
create index comments_recording on public.comments (recording_id, start_ms) where recording_id is not null;
create index comments_author on public.comments (author_id, created_at desc) where author_id is not null;
create index comments_reply_to on public.comments (reply_to) where reply_to is not null;

create table public.comment_reactions (
  comment_id uuid not null references public.comments on delete cascade,
  user_id uuid not null references auth.users on delete cascade,
  kind text not null default 'like' check (kind in ('like')),
  created_at timestamptz not null default now(),
  primary key (comment_id, user_id, kind)
);
create index comment_reactions_user on public.comment_reactions (user_id);

create table public.comment_reports (
  comment_id uuid not null references public.comments on delete cascade,
  reporter uuid not null references auth.users on delete cascade,
  reason text not null check (char_length(reason) between 1 and 500),
  created_at timestamptz not null default now(),
  primary key (comment_id, reporter)
);
create index comment_reports_reporter on public.comment_reports (reporter);

create table public.moderation_events (
  id bigint generated always as identity primary key,
  comment_id uuid not null references public.comments on delete cascade,
  event text not null check (event in ('created', 'edited', 'reported', 'decided')),
  decision text check (decision in ('publish', 'hold', 'reject')),
  reward boolean,
  note text check (note is null or char_length(note) <= 2000),
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);
create index moderation_events_comment on public.moderation_events (comment_id);
create index moderation_events_open on public.moderation_events (created_at) where reviewed_at is null;

create table public.contribution_events (
  comment_id uuid primary key references public.comments on delete cascade,
  user_id uuid not null references auth.users on delete cascade,
  created_at timestamptz not null default now()
);
create index contribution_events_user on public.contribution_events (user_id);

create table public.comment_suspensions (
  user_id uuid primary key references auth.users on delete cascade,
  until timestamptz,
  reason text check (reason is null or char_length(reason) <= 500)
);

create table public.song_merges (
  id bigint generated always as identity primary key,
  from_song uuid not null,
  into_song uuid not null references public.songs on delete cascade,
  from_title text not null,
  from_artist text not null,
  from_provisional boolean not null,
  from_created_by uuid,
  from_created_at timestamptz not null,
  moved_comments uuid[] not null default '{}',
  moved_recordings uuid[] not null default '{}',
  moved_aliases text[] not null default '{}',
  merged_at timestamptz not null default now(),
  undone_at timestamptz
);
create index song_merges_into on public.song_merges (into_song);

alter table public.songs enable row level security;
alter table public.song_aliases enable row level security;
alter table public.recordings enable row level security;
alter table public.recording_sources enable row level security;
alter table public.song_redirects enable row level security;
alter table public.comments enable row level security;
alter table public.comment_reactions enable row level security;
alter table public.comment_reports enable row level security;
alter table public.moderation_events enable row level security;
alter table public.contribution_events enable row level security;
alter table public.comment_suspensions enable row level security;
alter table public.song_merges enable row level security;
revoke all on public.songs, public.song_aliases, public.recordings, public.recording_sources, public.song_redirects,
  public.comments, public.comment_reactions, public.comment_reports, public.moderation_events,
  public.contribution_events, public.comment_suspensions, public.song_merges from public, anon, authenticated;

create function social_private.comment_title_key(p_title text, p_artist text) returns text
language sql immutable set search_path = '' as $$
  select left(regexp_replace(lower(btrim(p_title)), '\s+', ' ', 'g'), 300) || chr(10)
      || left(regexp_replace(lower(btrim(p_artist)), '\s+', ' ', 'g'), 300)
$$;

create function social_private.song_now(p_song uuid) returns uuid
language sql stable set search_path = '' as $$
  select coalesce((select r.to_song from public.song_redirects r where r.from_song = p_song), p_song)
$$;

create function social_private.comment_visible(p_author uuid, p_me uuid) returns boolean
language sql stable set search_path = '' as $$
  select p_author is null or p_me is null or p_author = p_me
      or not exists (select 1 from public.blocks b
                      where (b.blocker = p_me and b.blocked = p_author) or (b.blocker = p_author and b.blocked = p_me))
$$;

create function social_private.comment_score(p_likes integer, p_replies integer, p_created timestamptz,
                                             p_friend boolean, p_as_of timestamptz) returns double precision
language sql immutable set search_path = '' as $$
  select p_likes::float8 + p_replies * 6 + case when p_friend then 30 else 0 end
       + 40 / (1 + greatest(extract(epoch from p_as_of - p_created), 0) / 86400.0)
$$;

revoke execute on function social_private.comment_title_key(text, text), social_private.song_now(uuid),
  social_private.comment_visible(uuid, uuid),
  social_private.comment_score(integer, integer, timestamptz, boolean, timestamptz) from public, anon, authenticated;

create function social_private.comment_counts_follow() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_table_name = 'comment_reactions' then
    if tg_op = 'INSERT' then
      update public.comments set like_count = like_count + 1 where id = new.comment_id;
    else
      update public.comments set like_count = greatest(like_count - 1, 0) where id = old.comment_id;
    end if;
  elsif tg_op = 'INSERT' then
    if new.parent_id is not null and new.status = 'published' then
      update public.comments set reply_count = reply_count + 1 where id = new.parent_id;
    end if;
  elsif tg_op = 'UPDATE' then
    if new.parent_id is not null and (old.status = 'published') <> (new.status = 'published') then
      update public.comments set reply_count = greatest(reply_count + case when new.status = 'published' then 1 else -1 end, 0)
       where id = new.parent_id;
    end if;
  elsif old.parent_id is not null and old.status = 'published' then
    update public.comments set reply_count = greatest(reply_count - 1, 0) where id = old.parent_id;
  end if;
  return null;
end
$$;
revoke execute on function social_private.comment_counts_follow() from public, anon, authenticated;
create trigger comment_reactions_count after insert or delete on public.comment_reactions
  for each row execute function social_private.comment_counts_follow();
create trigger comments_reply_count after insert or update or delete on public.comments
  for each row execute function social_private.comment_counts_follow();

create function social_private.comment_author_gone() returns trigger
language plpgsql set search_path = '' as $$
begin
  if old.author_id is not null and new.author_id is null then
    new.body := '';
    new.status := 'deleted';
    new.start_ms := null;
    new.end_ms := null;
  end if;
  return new;
end
$$;
revoke execute on function social_private.comment_author_gone() from public, anon, authenticated;
create trigger comments_author_gone before update of author_id on public.comments
  for each row execute function social_private.comment_author_gone();

create function public.resolve_song(p_sources jsonb, p_title text, p_artist text, p_length_ms integer)
returns table (song_id uuid, recording_id uuid, title text, artist text, label text, length_ms integer,
               comment_count bigint, sure boolean)
language plpgsql security definer set search_path = '' stable as $$
#variable_conflict use_column
declare
  hit uuid;
begin
  if p_sources is not null and (jsonb_typeof(p_sources) <> 'array' or jsonb_array_length(p_sources) > 10) then
    raise exception 'sources are not valid' using errcode = '22023';
  end if;
  select s.recording_id into hit
    from jsonb_array_elements(coalesce(p_sources, '[]'::jsonb)) e
    join public.recording_sources s on s.namespace = e->>'namespace' and s.source_id = e->>'id'
   limit 1;
  if hit is not null then
    return query
      select social_private.song_now(r.song_id), r.id, g.title, g.artist, r.label, r.length_ms,
             (select count(*) from public.comments c where c.song_id = g.id and c.status = 'published'), true
        from public.recordings r join public.songs g on g.id = social_private.song_now(r.song_id)
       where r.id = hit;
    return;
  end if;
  if p_title is null or p_artist is null or btrim(p_title) = '' or btrim(p_artist) = '' then
    return;
  end if;
  return query
    select g.id, r.id, g.title, g.artist, r.label, r.length_ms,
           (select count(*) from public.comments c where c.song_id = g.id and c.status = 'published'), false
      from public.song_aliases a
      join public.songs g on g.id = a.song_id
      left join public.recordings r on r.song_id = g.id
     where a.title_key = social_private.comment_title_key(p_title, p_artist)
     order by abs(coalesce(r.length_ms, 0) - coalesce(p_length_ms, 0)), r.created_at
     limit 10;
end
$$;

create function public.link_recording(p_recording uuid, p_sources jsonb) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
begin
  if me is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  if jsonb_typeof(p_sources) <> 'array' or jsonb_array_length(p_sources) > 10 then
    raise exception 'sources are not valid' using errcode = '22023';
  end if;
  if not exists (select 1 from public.recordings where id = p_recording) then
    raise exception 'no such recording' using errcode = 'P0002';
  end if;
  insert into public.recording_sources (namespace, source_id, recording_id)
  select e->>'namespace', e->>'id', p_recording from jsonb_array_elements(p_sources) e
  on conflict do nothing;
  return p_recording;
end
$$;

create function public.post_comment(
  p_client_key uuid, p_song uuid, p_recording uuid, p_parent uuid, p_body text,
  p_start_ms integer, p_end_ms integer, p_new_song jsonb
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  song uuid := social_private.song_now(p_song);
  rec uuid := p_recording;
  rec_length integer;
  parent public.comments;
  mention uuid;
  made uuid;
  text_in text := btrim(coalesce(p_body, ''));
  src jsonb;
begin
  if me is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  if exists (select 1 from auth.users u where u.id = me and u.is_anonymous) then
    raise exception 'make an account to comment' using errcode = '42501';
  end if;
  if exists (select 1 from public.comment_suspensions s where s.user_id = me and (s.until is null or s.until > now())) then
    raise exception 'commenting is off for this account' using errcode = '42501';
  end if;
  if p_client_key is null then
    raise exception 'a client key is needed' using errcode = '22023';
  end if;
  select c.id into made from public.comments c where c.author_id = me and c.client_key = p_client_key;
  if made is not null then
    return made;
  end if;
  if char_length(text_in) not between 1 and 2000 then
    raise exception 'a comment is 1 to 2000 characters' using errcode = '22023';
  end if;
  if (select count(*) from public.comments c where c.author_id = me and c.created_at > now() - interval '10 minutes') >= 30 then
    raise exception 'too many comments, wait a few minutes' using errcode = '54000';
  end if;
  if (select count(distinct c.song_id) from public.comments c
       where c.author_id = me and c.body = text_in and c.created_at > now() - interval '1 day') >= 3 then
    raise exception 'the same comment on many songs' using errcode = '23505';
  end if;

  if song is null then
    if p_new_song is null or jsonb_typeof(p_new_song) <> 'object'
       or coalesce(btrim(p_new_song->>'title'), '') = '' or coalesce(btrim(p_new_song->>'artist'), '') = '' then
      raise exception 'a song is needed' using errcode = '22023';
    end if;
    if p_new_song->'sources' is not null and (jsonb_typeof(p_new_song->'sources') <> 'array'
       or jsonb_array_length(p_new_song->'sources') > 10) then
      raise exception 'sources are not valid' using errcode = '22023';
    end if;
    for src in select * from jsonb_array_elements(coalesce(p_new_song->'sources', '[]'::jsonb)) loop
      perform pg_advisory_xact_lock(hashtextextended((src->>'namespace') || chr(10) || (src->>'id'), 0));
    end loop;
    select s.recording_id into rec
      from jsonb_array_elements(coalesce(p_new_song->'sources', '[]'::jsonb)) e
      join public.recording_sources s on s.namespace = e->>'namespace' and s.source_id = e->>'id'
     limit 1;
    if rec is not null then
      select social_private.song_now(r.song_id) into song from public.recordings r where r.id = rec;
    else
      insert into public.songs (title, artist, created_by)
      values (left(btrim(p_new_song->>'title'), 300), left(btrim(p_new_song->>'artist'), 300), me)
      returning id into song;
      insert into public.song_aliases (song_id, title_key)
      values (song, social_private.comment_title_key(p_new_song->>'title', p_new_song->>'artist'));
      insert into public.recordings (song_id, length_ms)
      values (song, case when (p_new_song->>'length_ms') ~ '^[0-9]{4,8}$'
                         and (p_new_song->>'length_ms')::integer between 1000 and 21600000
                         then (p_new_song->>'length_ms')::integer end)
      returning id into rec;
      insert into public.recording_sources (namespace, source_id, recording_id)
      select e->>'namespace', e->>'id', rec from jsonb_array_elements(coalesce(p_new_song->'sources', '[]'::jsonb)) e;
    end if;
    if p_start_ms is null then
      rec := null;
    end if;
  elsif not exists (select 1 from public.songs g where g.id = song) then
    raise exception 'no such song' using errcode = 'P0002';
  end if;

  if rec is not null then
    select r.length_ms into rec_length from public.recordings r
     where r.id = rec and social_private.song_now(r.song_id) = song;
    if not found then
      raise exception 'that recording is not this song' using errcode = '22023';
    end if;
  end if;
  if p_start_ms is not null and rec is null then
    raise exception 'a time needs a recording' using errcode = '22023';
  end if;
  if p_end_ms is not null and (p_start_ms is null or p_end_ms < p_start_ms) then
    raise exception 'the end is before the start' using errcode = '22023';
  end if;
  if p_start_ms is not null and (p_start_ms < 0 or (rec_length is not null and coalesce(p_end_ms, p_start_ms) > rec_length)) then
    raise exception 'the time is past the end of the recording' using errcode = '22023';
  end if;

  if p_parent is not null then
    select * into parent from public.comments c where c.id = p_parent;
    if not found or social_private.song_now(parent.song_id) <> song then
      raise exception 'a reply belongs to the same song as its comment' using errcode = '22023';
    end if;
    if parent.status not in ('published', 'deleted') or not social_private.comment_visible(parent.author_id, me) then
      raise exception 'no such comment' using errcode = 'P0002';
    end if;
    if parent.parent_id is not null then
      mention := parent.author_id;
      select * into parent from public.comments c where c.id = parent.parent_id;
    end if;
  end if;

  insert into public.comments (song_id, recording_id, author_id, parent_id, reply_to, client_key, body, start_ms, end_ms)
  values (song, rec, me, parent.id, nullif(mention, me), p_client_key, text_in, p_start_ms, p_end_ms)
  on conflict (author_id, client_key) where author_id is not null do nothing
  returning id into made;
  if made is null then
    select c.id into made from public.comments c where c.author_id = me and c.client_key = p_client_key;
    return made;
  end if;
  insert into public.moderation_events (comment_id, event) values (made, 'created');
  return made;
end
$$;

create function public.edit_comment(p_comment uuid, p_body text, p_start_ms integer, p_end_ms integer) returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  c public.comments;
  rec_length integer;
  text_in text := btrim(coalesce(p_body, ''));
begin
  if me is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  select * into c from public.comments where id = p_comment for update;
  if not found or c.author_id is distinct from me or c.status = 'deleted' then
    raise exception 'no such comment of yours' using errcode = 'P0002';
  end if;
  if exists (select 1 from public.comment_suspensions s where s.user_id = me and (s.until is null or s.until > now())) then
    raise exception 'commenting is off for this account' using errcode = '42501';
  end if;
  if char_length(text_in) not between 1 and 2000 then
    raise exception 'a comment is 1 to 2000 characters' using errcode = '22023';
  end if;
  if p_start_ms is not null and c.recording_id is null then
    raise exception 'a time needs a recording' using errcode = '22023';
  end if;
  if p_end_ms is not null and (p_start_ms is null or p_end_ms < p_start_ms) then
    raise exception 'the end is before the start' using errcode = '22023';
  end if;
  select r.length_ms into rec_length from public.recordings r where r.id = c.recording_id;
  if p_start_ms is not null and (p_start_ms < 0 or (rec_length is not null and coalesce(p_end_ms, p_start_ms) > rec_length)) then
    raise exception 'the time is past the end of the recording' using errcode = '22023';
  end if;
  if c.body = text_in and c.start_ms is not distinct from p_start_ms and c.end_ms is not distinct from p_end_ms then
    return;
  end if;
  update public.comments
     set body = text_in, start_ms = p_start_ms, end_ms = p_end_ms, edited_at = now(), updated_at = now()
   where id = p_comment;
  if c.body <> text_in then
    insert into public.moderation_events (comment_id, event) values (p_comment, 'edited');
  end if;
end
$$;

create function public.delete_comment(p_comment uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  c public.comments;
begin
  if me is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  select * into c from public.comments where id = p_comment for update;
  if not found or c.author_id is distinct from me then
    raise exception 'no such comment of yours' using errcode = 'P0002';
  end if;
  if c.parent_id is null and exists (select 1 from public.comments r where r.parent_id = p_comment and r.status = 'published') then
    update public.comments set body = '', status = 'deleted', start_ms = null, end_ms = null, updated_at = now()
     where id = p_comment;
  else
    delete from public.comments where id = p_comment;
  end if;
end
$$;

create function public.react_comment(p_comment uuid, p_kind text, p_on boolean) returns integer
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  c public.comments;
begin
  if me is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  select * into c from public.comments where id = p_comment;
  if not found or c.status <> 'published' or not social_private.comment_visible(c.author_id, me) then
    raise exception 'no such comment' using errcode = 'P0002';
  end if;
  if p_on then
    insert into public.comment_reactions (comment_id, user_id, kind) values (p_comment, me, coalesce(p_kind, 'like'))
    on conflict do nothing;
  else
    delete from public.comment_reactions where comment_id = p_comment and user_id = me and kind = coalesce(p_kind, 'like');
  end if;
  return (select like_count from public.comments where id = p_comment);
end
$$;

create function public.report_comment(p_comment uuid, p_reason text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  counted integer;
begin
  if me is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  if not exists (select 1 from public.comments where id = p_comment and status in ('published', 'pending')) then
    raise exception 'no such comment' using errcode = 'P0002';
  end if;
  insert into public.comment_reports (comment_id, reporter, reason)
  values (p_comment, me, left(coalesce(nullif(btrim(p_reason), ''), 'reported'), 500))
  on conflict do nothing;
  get diagnostics counted = row_count;
  if counted > 0 then
    insert into public.moderation_events (comment_id, event) values (p_comment, 'reported');
  end if;
end
$$;

create function public.comments_page(p_song uuid, p_sort text, p_recording uuid, p_cursor text, p_limit integer)
returns table (id uuid, author_id uuid, handle text, display_name text, body text, recording_id uuid,
               start_ms integer, end_ms integer, status text, like_count integer, reply_count integer,
               liked boolean, is_friend boolean, is_mine boolean, edited boolean, created_at timestamptz,
               next_cursor text)
language plpgsql security definer set search_path = '' stable as $$
#variable_conflict use_column
declare
  me uuid := auth.uid();
  song uuid := social_private.song_now(p_song);
  sort text := coalesce(p_sort, 'top');
  as_of timestamptz := now();
  after_score float8;
  after_id uuid;
  parts text[];
  wanted integer := least(greatest(coalesce(p_limit, 25), 1), 30);
begin
  if sort not in ('top', 'newest', 'friends', 'timeline') then
    raise exception 'unknown sort' using errcode = '22023';
  end if;
  if p_cursor is not null then
    parts := string_to_array(p_cursor, '|');
    if cardinality(parts) <> 3 then
      raise exception 'cursor is not valid' using errcode = '22023';
    end if;
    begin
      as_of := to_timestamp(parts[1]::float8);
      after_score := parts[2]::float8;
      after_id := parts[3]::uuid;
    exception when others then
      raise exception 'cursor is not valid' using errcode = '22023';
    end;
  end if;
  return query
  with rows as (
    select c.*, (me is not null and social_private.are_friends(me, c.author_id)) as friend
      from public.comments c
     where c.song_id = song and c.parent_id is null and c.created_at <= as_of
       and (c.status = 'published' or (c.status = 'deleted' and c.reply_count > 0)
            or (c.status = 'pending' and c.author_id = me))
       and (p_recording is null or c.recording_id is null or c.recording_id = p_recording)
       and social_private.comment_visible(c.author_id, me)
       and (me is null or not exists (select 1 from public.comment_reports r where r.comment_id = c.id and r.reporter = me))
  ), scored as (
    select r.*, case sort
        when 'newest' then extract(epoch from r.created_at)
        when 'friends' then (case when r.friend then 1e9 else 0 end)
                            + social_private.comment_score(r.like_count, r.reply_count, r.created_at, false, as_of)
        when 'timeline' then -coalesce(r.start_ms::float8, 1e12)
        else social_private.comment_score(r.like_count, r.reply_count, r.created_at, r.friend, as_of)
      end as score
      from rows r
  ), page as (
    select s.* from scored s
     where after_id is null or s.score < after_score or (s.score = after_score and s.id < after_id)
     order by s.score desc, s.id desc
     limit wanted + 1
  ), numbered as (
    select p.*, row_number() over (order by p.score desc, p.id desc) as n from page p
  )
  select x.id, x.author_id, pr.handle, pr.display_name,
         case when x.status = 'deleted' then '' else x.body end, x.recording_id, x.start_ms, x.end_ms, x.status,
         x.like_count, x.reply_count,
         me is not null and exists (select 1 from public.comment_reactions k where k.comment_id = x.id and k.user_id = me),
         x.friend, x.author_id = me, x.edited_at is not null, x.created_at,
         case when x.n = wanted and (select count(*) from numbered) > wanted
              then extract(epoch from as_of)::text || '|' || x.score::text || '|' || x.id::text end
    from numbered x left join public.profiles pr on pr.id = x.author_id
   where x.n <= wanted
   order by x.n;
end
$$;

create function public.comment_replies(p_comment uuid, p_cursor timestamptz, p_limit integer)
returns table (id uuid, author_id uuid, handle text, display_name text, reply_to_handle text, body text,
               like_count integer, liked boolean, is_mine boolean, edited boolean, created_at timestamptz)
language sql security definer set search_path = '' stable as $$
  select c.id, c.author_id, pr.handle, pr.display_name, rt.handle, c.body, c.like_count,
         auth.uid() is not null and exists (select 1 from public.comment_reactions k where k.comment_id = c.id and k.user_id = auth.uid()),
         c.author_id = auth.uid(), c.edited_at is not null, c.created_at
    from public.comments c
    left join public.profiles pr on pr.id = c.author_id
    left join public.profiles rt on rt.id = c.reply_to and social_private.comment_visible(c.reply_to, auth.uid())
   where c.parent_id = p_comment and c.status = 'published'
     and (p_cursor is null or c.created_at > p_cursor)
     and social_private.comment_visible(c.author_id, auth.uid())
     and (auth.uid() is null or not exists (select 1 from public.comment_reports r where r.comment_id = c.id and r.reporter = auth.uid()))
   order by c.created_at, c.id
   limit least(greatest(coalesce(p_limit, 20), 1), 50)
$$;

create function public.comment_counts(p_songs uuid[]) returns table (song_id uuid, count bigint)
language plpgsql security definer set search_path = '' stable as $$
#variable_conflict use_column
begin
  if cardinality(p_songs) > 200 then
    raise exception 'at most 200 songs at a time' using errcode = '22023';
  end if;
  return query
    select s.asked, (select count(*) from public.comments c
                      where c.song_id = social_private.song_now(s.asked) and c.status = 'published')
      from unnest(p_songs) as s(asked);
end
$$;

create function public.comment_markers(p_recording uuid, p_from_ms integer, p_to_ms integer)
returns table (start_ms integer, comment_id uuid, body text, like_count integer, in_cluster bigint)
language sql security definer set search_path = '' stable as $$
  with timed as (
    select c.id, c.start_ms, c.body, c.like_count, c.start_ms / 5000 as bucket
      from public.comments c
     where c.recording_id = p_recording and c.status = 'published' and c.start_ms is not null
       and c.start_ms between coalesce(p_from_ms, 0) and coalesce(p_to_ms, 2147483647)
       and social_private.comment_visible(c.author_id, auth.uid())
  ), ranked as (
    select t.*, row_number() over (partition by t.bucket order by t.like_count desc, t.id) as place,
           count(*) over (partition by t.bucket) as size, min(t.start_ms) over (partition by t.bucket) as first
      from timed t
  )
  select r.first, r.id, r.body, r.like_count, r.size
    from ranked r where r.place = 1
   order by 1
   limit 60
$$;

create function public.merge_songs(p_from uuid, p_into uuid) returns bigint
language plpgsql security definer set search_path = '' as $$
declare
  f public.songs;
  made bigint;
  comment_ids uuid[];
  recording_ids uuid[];
  alias_keys text[];
begin
  if p_from = p_into then
    raise exception 'a song cannot merge into itself' using errcode = '22023';
  end if;
  select * into f from public.songs where id = p_from for update;
  if not found or not exists (select 1 from public.songs where id = p_into) then
    raise exception 'no such song' using errcode = 'P0002';
  end if;
  select coalesce(array_agg(id), '{}') into comment_ids from public.comments where song_id = p_from;
  select coalesce(array_agg(id), '{}') into recording_ids from public.recordings where song_id = p_from;
  select coalesce(array_agg(title_key), '{}') into alias_keys from public.song_aliases a
   where a.song_id = p_from and not exists (select 1 from public.song_aliases b where b.song_id = p_into and b.title_key = a.title_key);
  insert into public.song_merges (from_song, into_song, from_title, from_artist, from_provisional, from_created_by,
                                  from_created_at, moved_comments, moved_recordings, moved_aliases)
  values (p_from, p_into, f.title, f.artist, f.provisional, f.created_by, f.created_at,
          comment_ids, recording_ids, alias_keys)
  returning id into made;
  update public.comments set song_id = p_into where id = any(comment_ids);
  update public.recordings set song_id = p_into where id = any(recording_ids);
  update public.song_aliases set song_id = p_into where song_id = p_from and title_key = any(alias_keys);
  update public.song_redirects set to_song = p_into where to_song = p_from;
  delete from public.songs where id = p_from;
  insert into public.song_redirects (from_song, to_song) values (p_from, p_into)
  on conflict (from_song) do update set to_song = excluded.to_song;
  return made;
end
$$;

create function public.undo_song_merge(p_merge bigint) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  m public.song_merges;
begin
  select * into m from public.song_merges where id = p_merge for update;
  if not found or m.undone_at is not null then
    raise exception 'no such merge to undo' using errcode = 'P0002';
  end if;
  if exists (select 1 from public.song_merges later where later.from_song = m.into_song and later.undone_at is null
                and later.id > m.id) then
    raise exception 'undo the later merge first' using errcode = '55000';
  end if;
  delete from public.song_redirects where from_song = m.from_song;
  insert into public.songs (id, title, artist, provisional, created_by, created_at)
  values (m.from_song, m.from_title, m.from_artist, m.from_provisional,
          (select u.id from auth.users u where u.id = m.from_created_by), m.from_created_at);
  update public.recordings set song_id = m.from_song where id = any(m.moved_recordings) and song_id = m.into_song;
  update public.song_aliases set song_id = m.from_song where song_id = m.into_song and title_key = any(m.moved_aliases);
  update public.comments set song_id = m.from_song where id = any(m.moved_comments) and song_id = m.into_song;
  update public.comments r set song_id = m.from_song
   where r.song_id = m.into_song and r.parent_id = any(m.moved_comments);
  update public.song_merges set undone_at = now() where id = p_merge;
  return m.from_song;
end
$$;

create function public.decide_comment(p_comment uuid, p_decision text, p_reward boolean, p_note text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  c public.comments;
begin
  select * into c from public.comments where id = p_comment for update;
  if not found then
    raise exception 'no such comment' using errcode = 'P0002';
  end if;
  if p_decision not in ('publish', 'hold', 'reject') then
    raise exception 'unknown decision' using errcode = '22023';
  end if;
  update public.moderation_events set reviewed_at = now() where comment_id = p_comment and reviewed_at is null;
  insert into public.moderation_events (comment_id, event, decision, reward, note, reviewed_at)
  values (p_comment, 'decided', p_decision, coalesce(p_reward, false), left(p_note, 2000), now());
  if c.status <> 'deleted' then
    update public.comments set status = case p_decision when 'publish' then 'published' when 'hold' then 'pending' else 'hidden' end
     where id = p_comment;
  end if;
  if p_decision = 'publish' and coalesce(p_reward, false) and c.author_id is not null then
    insert into public.contribution_events (comment_id, user_id) values (p_comment, c.author_id) on conflict do nothing;
  end if;
end
$$;

revoke execute on function public.resolve_song(jsonb, text, text, integer),
  public.link_recording(uuid, jsonb),
  public.post_comment(uuid, uuid, uuid, uuid, text, integer, integer, jsonb),
  public.edit_comment(uuid, text, integer, integer), public.delete_comment(uuid),
  public.react_comment(uuid, text, boolean), public.report_comment(uuid, text),
  public.comments_page(uuid, text, uuid, text, integer), public.comment_replies(uuid, timestamptz, integer),
  public.comment_counts(uuid[]), public.comment_markers(uuid, integer, integer),
  public.merge_songs(uuid, uuid), public.undo_song_merge(bigint),
  public.decide_comment(uuid, text, boolean, text) from public, anon, authenticated;
grant execute on function public.resolve_song(jsonb, text, text, integer),
  public.comments_page(uuid, text, uuid, text, integer), public.comment_replies(uuid, timestamptz, integer),
  public.comment_counts(uuid[]), public.comment_markers(uuid, integer, integer) to anon, authenticated;
grant execute on function public.link_recording(uuid, jsonb),
  public.post_comment(uuid, uuid, uuid, uuid, text, integer, integer, jsonb),
  public.edit_comment(uuid, text, integer, integer), public.delete_comment(uuid),
  public.react_comment(uuid, text, boolean), public.report_comment(uuid, text) to authenticated;
grant execute on function public.merge_songs(uuid, uuid), public.undo_song_merge(bigint),
  public.decide_comment(uuid, text, boolean, text) to service_role;
