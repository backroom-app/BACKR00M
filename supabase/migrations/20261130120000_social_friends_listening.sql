-- Social piece 1: public profile fields, private Social settings, friends (requests need accepting),
-- live listening, the week's plays for the recap, ghost mode, and blocks that hide both people.
-- No location is stored anywhere.

alter table public.profiles
  add column display_name text check (length(display_name) between 1 and 60),
  add column profile_song jsonb check (profile_song is null or jsonb_typeof(profile_song) = 'object'),
  add column favorites jsonb check (favorites is null or (jsonb_typeof(favorites) = 'array' and jsonb_array_length(favorites) <= 4));

create table public.social_settings (
  user_id          uuid primary key default auth.uid() references auth.users on delete cascade,
  ghost_until      timestamptz,
  friend_requests  boolean not null default true,
  who_can_message  text not null default 'friends' check (who_can_message in ('friends', 'nobody')),
  school_rankings  boolean not null default true
);

create table public.friendships (
  requester    uuid not null default auth.uid() references auth.users on delete cascade,
  addressee    uuid not null references auth.users on delete cascade,
  status       text not null default 'pending' check (status in ('pending', 'accepted')),
  created_at   timestamptz not null default now(),
  accepted_at  timestamptz,
  primary key (requester, addressee),
  check (requester <> addressee)
);
create unique index friendships_one_per_pair on public.friendships
  (least(requester, addressee), greatest(requester, addressee));

create table public.listening_now (
  user_id     uuid primary key default auth.uid() references auth.users on delete cascade,
  title       text not null check (length(title) between 1 and 300),
  artist      text not null check (length(artist) between 1 and 300),
  started_at  timestamptz not null default now()
);

create table public.plays (
  id         bigint generated always as identity primary key,
  user_id    uuid not null default auth.uid() references auth.users on delete cascade,
  title      text not null check (length(title) between 1 and 300),
  artist     text not null check (length(artist) between 1 and 300),
  seconds    integer not null check (seconds between 1 and 86400),
  played_at  timestamptz not null default now()
);
create index plays_user_time on public.plays (user_id, played_at);

alter table public.social_settings enable row level security;
alter table public.friendships     enable row level security;
alter table public.listening_now   enable row level security;
alter table public.plays           enable row level security;
revoke all on public.social_settings, public.friendships, public.listening_now, public.plays from anon;

create function public.is_blocked(a uuid, b uuid) returns boolean
language sql security definer set search_path = '' stable as $$
  select exists (select 1 from public.blocks
                 where (blocker = a and blocked = b) or (blocker = b and blocked = a))
$$;

create function public.are_friends(a uuid, b uuid) returns boolean
language sql security definer set search_path = '' stable as $$
  select exists (select 1 from public.friendships
                 where status = 'accepted'
                   and ((requester = a and addressee = b) or (requester = b and addressee = a)))
         and not public.is_blocked(a, b)
$$;

create function public.is_ghost(u uuid) returns boolean
language sql security definer set search_path = '' stable as $$
  select coalesce((select ghost_until > now() from public.social_settings where user_id = u), false)
$$;

create function public.takes_requests(u uuid) returns boolean
language sql security definer set search_path = '' stable as $$
  select coalesce((select friend_requests from public.social_settings where user_id = u), true)
$$;

revoke execute on function public.is_blocked(uuid, uuid), public.are_friends(uuid, uuid),
  public.is_ghost(uuid), public.takes_requests(uuid) from public, anon;
grant execute on function public.is_blocked(uuid, uuid), public.are_friends(uuid, uuid),
  public.is_ghost(uuid), public.takes_requests(uuid) to authenticated;

drop policy profiles_read on public.profiles;
create policy profiles_read on public.profiles for select to authenticated
  using (id = auth.uid() or not public.is_blocked(id, auth.uid()));

create policy social_settings_own on public.social_settings for all to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy friendships_read on public.friendships for select to authenticated
  using ((requester = auth.uid() or addressee = auth.uid()) and not public.is_blocked(requester, addressee));
create policy friendships_request on public.friendships for insert to authenticated
  with check (requester = auth.uid() and status = 'pending' and accepted_at is null
              and not public.is_blocked(requester, addressee) and public.takes_requests(addressee));
create policy friendships_accept on public.friendships for update to authenticated
  using (addressee = auth.uid() and status = 'pending')
  with check (addressee = auth.uid() and status = 'accepted');
create policy friendships_end on public.friendships for delete to authenticated
  using (requester = auth.uid() or addressee = auth.uid());
revoke update on public.friendships from authenticated;
grant update (status, accepted_at) on public.friendships to authenticated;

create policy listening_own on public.listening_now for all to authenticated
  using (user_id = auth.uid())
  with check (user_id = auth.uid() and not public.is_ghost(auth.uid()));
create policy listening_friends on public.listening_now for select to authenticated
  using (public.are_friends(user_id, auth.uid()) and not public.is_ghost(user_id));

create policy plays_own_read on public.plays for select to authenticated using (user_id = auth.uid());
create policy plays_own_add on public.plays for insert to authenticated
  with check (user_id = auth.uid() and not public.is_ghost(auth.uid()));
revoke update on public.plays from authenticated;

create function public.end_friendship_on_block() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  delete from public.friendships
   where (requester = new.blocker and addressee = new.blocked)
      or (requester = new.blocked and addressee = new.blocker);
  return new;
end $$;
create trigger blocks_end_friendship after insert on public.blocks
  for each row execute function public.end_friendship_on_block();

create function public.limit_friend_requests_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.friendships
      where requester = new.requester and created_at > now() - interval '24 hours') >= 100 then
    raise exception 'too many friend requests in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;
create trigger friendships_limit_per_day before insert on public.friendships
  for each row execute function public.limit_friend_requests_per_day();
