alter table public.notifications drop constraint notifications_kind_check;
alter table public.notifications add constraint notifications_kind_check
  check (kind in ('reaction', 'recap', 'past_recap', 'friend_request', 'friend_accept',
                  'comment_reply', 'comment_mention', 'comment_like'));
alter table public.notifications
  add column comment_id uuid references public.comments on delete cascade,
  add column since timestamptz,
  add constraint notifications_comment_shape
    check ((kind in ('comment_reply', 'comment_mention', 'comment_like')) = (comment_id is not null and since is not null));
create unique index notifications_one_comment_notice on public.notifications (user_id, kind, comment_id)
  where comment_id is not null;
create index notifications_comment on public.notifications (comment_id) where comment_id is not null;

create function social_private.comment_notice(p_user uuid, p_kind text, p_comment uuid, p_actor uuid, p_at timestamptz)
returns void
language plpgsql security definer set search_path = '' as $$
begin
  if p_user is null or p_actor is null or p_user = p_actor or social_private.is_blocked(p_user, p_actor) then
    return;
  end if;
  insert into public.notifications as n (user_id, kind, comment_id, since)
  values (p_user, p_kind, p_comment, p_at)
  on conflict (user_id, kind, comment_id) where comment_id is not null
  do update set created_at = now(),
                since = case when n.seen_at is null then least(n.since, excluded.since) else excluded.since end,
                pushed_at = case when n.seen_at is null then n.pushed_at end,
                seen_at = null;
end
$$;

create function social_private.comment_like_notice() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  owner uuid;
begin
  select c.author_id into owner from public.comments c where c.id = new.comment_id and c.status = 'published';
  perform social_private.comment_notice(owner, 'comment_like', new.comment_id, new.user_id, new.created_at);
  return null;
end
$$;

create function social_private.comment_reply_notice() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  owner uuid;
begin
  if new.parent_id is null or new.status <> 'published' or new.author_id is null then
    return null;
  end if;
  if tg_op = 'UPDATE' and old.status = 'published' then
    return null;
  end if;
  select c.author_id into owner from public.comments c where c.id = new.parent_id;
  perform social_private.comment_notice(owner, 'comment_reply', new.parent_id, new.author_id, new.created_at);
  if new.reply_to is distinct from owner then
    perform social_private.comment_notice(new.reply_to, 'comment_mention', new.parent_id, new.author_id, new.created_at);
  end if;
  return null;
end
$$;

revoke execute on function social_private.comment_notice(uuid, text, uuid, uuid, timestamptz),
  social_private.comment_like_notice(), social_private.comment_reply_notice() from public, anon, authenticated;
create trigger comment_reactions_notice after insert on public.comment_reactions
  for each row execute function social_private.comment_like_notice();
create trigger comments_reply_notice after insert or update of status on public.comments
  for each row execute function social_private.comment_reply_notice();

create function public.comment_notices(p_limit integer)
returns table (id bigint, kind text, comment_id uuid, song_id uuid, song_title text, song_artist text,
               body text, actor_handle text, actor_name text, others bigint, created_at timestamptz, seen boolean)
language plpgsql security definer set search_path = '' stable as $$
#variable_conflict use_column
declare
  me uuid := auth.uid();
begin
  if me is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  return query
  with mine as (
    select n.id, n.kind, n.comment_id, n.since, n.created_at, n.seen_at
      from public.notifications n
     where n.user_id = me and n.comment_id is not null
  ), acts as (
    select m.id, a.actor, a.at, a.said
      from mine m
      cross join lateral (
        select k.user_id as actor, k.created_at as at, null::text as said
          from public.comment_reactions k
         where m.kind = 'comment_like' and k.comment_id = m.comment_id and k.created_at >= m.since
        union all
        select c.author_id, c.created_at, c.body
          from public.comments c
         where m.kind = 'comment_reply' and c.parent_id = m.comment_id and c.created_at >= m.since
           and c.status = 'published'
        union all
        select c.author_id, c.created_at, c.body
          from public.comments c
         where m.kind = 'comment_mention' and c.parent_id = m.comment_id and c.reply_to = me
           and c.created_at >= m.since and c.status = 'published'
      ) a
     where a.actor is not null and a.actor <> me and not social_private.is_blocked(me, a.actor)
  ), grouped as (
    select x.id, count(distinct x.actor) as actors,
           (array_agg(x.actor order by x.at desc))[1] as latest,
           (array_agg(x.said order by x.at desc))[1] as said
      from acts x
     group by x.id
  )
  select m.id, m.kind, m.comment_id, g.id, g.title, g.artist,
         left(case when m.kind = 'comment_like' then c.body else gr.said end, 200),
         pr.handle, pr.display_name, gr.actors - 1, m.created_at, m.seen_at is not null
    from mine m
    join grouped gr on gr.id = m.id
    join public.comments c on c.id = m.comment_id
    join public.songs g on g.id = social_private.song_now(c.song_id)
    left join public.profiles pr on pr.id = gr.latest
   where c.status = 'published' or (m.kind <> 'comment_like' and c.status = 'deleted')
   order by m.created_at desc, m.id desc
   limit least(greatest(coalesce(p_limit, 50), 1), 100);
end
$$;

create function public.comment_notices_seen(p_ids bigint[]) returns void
language sql security definer set search_path = '' as $$
  update public.notifications set seen_at = now()
   where user_id = auth.uid() and id = any(coalesce(p_ids, '{}')) and comment_id is not null and seen_at is null
$$;

revoke execute on function public.comment_notices(integer), public.comment_notices_seen(bigint[])
  from public, anon, authenticated;
grant execute on function public.comment_notices(integer), public.comment_notices_seen(bigint[]) to authenticated;
