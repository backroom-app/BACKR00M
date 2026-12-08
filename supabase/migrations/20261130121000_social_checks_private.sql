create schema if not exists social_private;
revoke all on schema social_private from public, anon;
grant usage on schema social_private to authenticated;

alter function public.is_blocked(uuid, uuid) set schema social_private;
alter function public.are_friends(uuid, uuid) set schema social_private;
alter function public.is_ghost(uuid) set schema social_private;
alter function public.takes_requests(uuid) set schema social_private;

create or replace function social_private.are_friends(a uuid, b uuid) returns boolean
language sql security definer set search_path = '' stable as $$
  select exists (select 1 from public.friendships
                 where status = 'accepted'
                   and ((requester = a and addressee = b) or (requester = b and addressee = a)))
         and not social_private.is_blocked(a, b)
$$;

revoke execute on function public.end_friendship_on_block(), public.limit_friend_requests_per_day()
  from public, anon, authenticated;
