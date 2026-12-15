create table public.song_comments (
  id          uuid primary key default gen_random_uuid(),
  author      uuid not null default auth.uid() references auth.users on delete cascade,
  work_key    text not null check (length(work_key) between 1 and 400),
  title       text not null check (length(title) between 1 and 300),
  artist      text not null check (length(artist) between 1 and 300),
  length_s    integer check (length_s between 1 and 86400),
  at_s        integer check (at_s >= 0),
  parent      uuid references public.song_comments on delete cascade,
  body        text not null check (length(btrim(body)) between 1 and 500),
  created_at  timestamptz not null default now(),
  check (at_s is null or (length_s is not null and at_s <= length_s)),
  check (parent is null or at_s is null)
);
create index song_comments_work on public.song_comments (work_key, created_at desc);
create index song_comments_author_time on public.song_comments (author, created_at);
create index song_comments_parent on public.song_comments (parent);

alter table public.song_comments enable row level security;
revoke all on public.song_comments from public, anon, authenticated;
grant select, delete on public.song_comments to authenticated;
grant insert (work_key, title, artist, length_s, at_s, parent, body) on public.song_comments to authenticated;

create policy song_comments_read on public.song_comments for select to authenticated
  using (author = auth.uid() or not social_private.is_blocked(author, auth.uid()));
create policy song_comments_add on public.song_comments for insert to authenticated
  with check (author = auth.uid());
create policy song_comments_remove on public.song_comments for delete to authenticated
  using (author = auth.uid());

create function social_private.song_comment_rules() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  top public.song_comments;
begin
  if (select count(*) from public.song_comments
      where author = new.author and created_at > now() - interval '24 hours') >= 100 then
    raise exception 'too many comments in the last day' using errcode = 'check_violation';
  end if;
  if new.parent is not null then
    select * into top from public.song_comments where id = new.parent;
    if not found or top.parent is not null then
      raise exception 'replies go under a comment' using errcode = 'check_violation';
    end if;
    if social_private.is_blocked(top.author, new.author) then
      raise exception 'blocked' using errcode = 'insufficient_privilege';
    end if;
    new.work_key := top.work_key;
    new.title := top.title;
    new.artist := top.artist;
    new.length_s := top.length_s;
  end if;
  new.body := btrim(new.body);
  return new;
end $$;
create trigger song_comments_rules before insert on public.song_comments
  for each row execute function social_private.song_comment_rules();
revoke execute on function social_private.song_comment_rules() from public, anon, authenticated;

alter table public.reports
  add column comment_id uuid references public.song_comments on delete set null,
  add column reported_words text,
  drop constraint reports_one_subject,
  add constraint reports_one_subject check (
    (track_id is not null and num_nonnulls(reported_user, listen_title, listen_artist, comment_id, reported_words) = 0)
    or (track_id is null and reported_words is null and comment_id is null
        and num_nonnulls(reported_user, listen_title, listen_artist) = 3)
    or (track_id is null and reported_words is not null and reported_user is not null
        and num_nonnulls(listen_title, listen_artist) = 0)
  );

create function social_private.report_comment_details() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  found_comment public.song_comments;
begin
  new.reported_words := null;
  if new.comment_id is not null then
    select * into found_comment from public.song_comments where id = new.comment_id;
    if not found or social_private.is_blocked(found_comment.author, new.reporter) then
      raise exception 'no such comment' using errcode = 'insufficient_privilege';
    end if;
    new.reported_user := found_comment.author;
    new.reported_words := found_comment.body;
  end if;
  return new;
end $$;
create trigger reports_comment_details before insert on public.reports
  for each row execute function social_private.report_comment_details();
revoke execute on function social_private.report_comment_details() from public, anon, authenticated;

drop policy reports_insert on public.reports;
create policy reports_insert on public.reports for insert to authenticated
  with check (reporter = auth.uid()
              and (reported_user is null or comment_id is not null
                   or social_private.are_friends(reporter, reported_user)));

revoke all on public.reports from anon, authenticated;
grant insert (reporter, track_id, reported_user, listen_title, listen_artist, reason, comment_id)
  on public.reports to authenticated;

create table public.song_comment_reactions (
  comment_id  uuid not null references public.song_comments on delete cascade,
  user_id     uuid not null default auth.uid() references auth.users on delete cascade,
  reaction    text not null check (length(reaction) between 1 and 16),
  created_at  timestamptz not null default now(),
  primary key (comment_id, user_id)
);
alter table public.song_comment_reactions enable row level security;
revoke all on public.song_comment_reactions from public, anon, authenticated;
grant select, delete on public.song_comment_reactions to authenticated;
grant insert (comment_id, reaction), update (reaction) on public.song_comment_reactions to authenticated;

create policy song_comment_reactions_own on public.song_comment_reactions for all to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid()
              and exists (select 1 from public.song_comments c where c.id = comment_id
                          and not social_private.is_blocked(c.author, auth.uid())));

create function public.song_comment_scores(p_ids uuid[]) returns table (comment_id uuid, score integer)
language sql security definer set search_path = '' stable as $$
  select c.id, count(r.user_id)::integer
  from public.song_comments c
  left join public.song_comment_reactions r
    on r.comment_id = c.id and not social_private.is_blocked(r.user_id, auth.uid())
  where c.id = any(p_ids[1:200])
    and not social_private.is_blocked(c.author, auth.uid())
  group by c.id
$$;
revoke execute on function public.song_comment_scores(uuid[]) from public, anon;
grant execute on function public.song_comment_scores(uuid[]) to authenticated;
