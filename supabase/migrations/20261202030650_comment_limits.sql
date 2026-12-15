create table social_private.comment_posts (
  author      uuid not null references auth.users on delete cascade,
  kind        text not null check (kind in ('comment', 'note')),
  created_at  timestamptz not null default now()
);
create index comment_posts_author_time on social_private.comment_posts (author, kind, created_at);
alter table social_private.comment_posts enable row level security;
revoke all on social_private.comment_posts from public, anon, authenticated;

insert into social_private.comment_posts (author, kind, created_at)
  select author, 'comment', created_at from public.song_comments where created_at > now() - interval '24 hours';
insert into social_private.comment_posts (author, kind, created_at)
  select author, 'note', created_at from public.recording_notes where created_at > now() - interval '24 hours';

create function social_private.count_post(who uuid, what text) returns void
language plpgsql security definer set search_path = '' as $$
begin
  delete from social_private.comment_posts
    where author = who and kind = what and created_at <= now() - interval '24 hours';
  if (select count(*) from social_private.comment_posts where author = who and kind = what) >= 100 then
    raise exception 'too many %s in the last day', what using errcode = 'check_violation';
  end if;
  insert into social_private.comment_posts (author, kind) values (who, what);
end $$;
revoke execute on function social_private.count_post(uuid, text) from public, anon, authenticated;

create or replace function social_private.song_comment_rules() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  top public.song_comments;
begin
  perform social_private.count_post(new.author, 'comment');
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

create or replace function social_private.recording_note_rules() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform social_private.count_post(new.author, 'note');
  new.label := btrim(new.label);
  return new;
end $$;

create or replace function social_private.count_comment_for_pass() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  words text := social_private.comment_words(new.body);
  songs int;
begin
  if exists (select 1 from public.pro_passes where user_id = new.author) then return null; end if;
  if exists (select 1 from public.pro_pass_songs where user_id = new.author and work_key = new.work_key) then return null; end if;
  if length(words) < 3 or length(regexp_replace(words, '(.)\1+', '\1', 'g')) < 2 then return null; end if;
  if new.body ~* '(https?://|www\.|\.com\b)' then return null; end if;
  if exists (select 1 from public.song_comments c
             where c.id <> new.id and social_private.comment_words(c.body) = words
               and (c.author = new.author or c.work_key = new.work_key)) then return null; end if;
  if (select count(*) from public.pro_pass_songs
      where user_id = new.author and counted_at > now() - interval '24 hours') >= 5 then return null; end if;
  insert into public.pro_pass_songs (user_id, work_key, comment_id) values (new.author, new.work_key, new.id)
    on conflict do nothing;
  if not found then return null; end if;
  select count(*) into songs from public.pro_pass_songs where user_id = new.author;
  if songs >= 20 then
    insert into public.pro_passes (user_id, ends_at) values (new.author, now() + interval '7 days')
      on conflict do nothing;
    if not found then return null; end if;
    insert into public.entitlements (user_id, plan, pro_until, updated_at)
      values (new.author, 'pro', now() + interval '7 days', now())
      on conflict (user_id) do update set
        plan = case when public.entitlements.plan = 'lifetime' then 'lifetime' else 'pro' end,
        pro_until = case when public.entitlements.plan = 'lifetime' then public.entitlements.pro_until
                         else greatest(coalesce(public.entitlements.pro_until, now()), now()) + interval '7 days' end,
        updated_at = now();
  end if;
  return null;
end $$;

drop function public.song_comment_scores(uuid[]);

create function public.song_comment_ranks(p_work_key text) returns table (comment_id uuid, rank integer)
language sql security definer set search_path = '' stable as $$
  select counted.id, (dense_rank() over (order by counted.reactions))::integer
  from (
    select c.id, count(r.user_id) as reactions
    from public.song_comments c
    left join public.song_comment_reactions r
      on r.comment_id = c.id and not social_private.is_blocked(r.user_id, auth.uid())
    where c.work_key = p_work_key
      and c.parent is null
      and not social_private.is_blocked(c.author, auth.uid())
    group by c.id
  ) counted
$$;
revoke execute on function public.song_comment_ranks(text) from public, anon;
grant execute on function public.song_comment_ranks(text) to authenticated;

grant update (comment_id, reaction) on public.song_comment_reactions to authenticated;
grant update (note_id, helpful) on public.recording_note_votes to authenticated;
