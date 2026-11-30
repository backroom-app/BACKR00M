-- Social piece 2: private messages between friends (chat texts, replies and reactions about a listen),
-- and notifications (one per reaction or recap) whose unseen count is the bell.

create table public.messages (
  id           bigint generated always as identity primary key,
  sender       uuid not null default auth.uid() references auth.users on delete cascade,
  recipient    uuid not null references auth.users on delete cascade,
  body         text check (length(body) between 1 and 2000),
  reaction     text check (length(reaction) between 1 and 16),
  song_title   text check (length(song_title) between 1 and 300),
  song_artist  text check (length(song_artist) between 1 and 300),
  created_at   timestamptz not null default now(),
  check (sender <> recipient),
  check (body is not null or reaction is not null),
  check ((song_title is null) = (song_artist is null)),
  check (reaction is null or song_title is not null)
);
create index messages_pair_time on public.messages
  (least(sender, recipient), greatest(sender, recipient), created_at);
create index messages_recipient on public.messages (recipient);

create table public.notifications (
  id          bigint generated always as identity primary key,
  user_id     uuid not null references auth.users on delete cascade,
  kind        text not null check (kind in ('reaction', 'recap')),
  message_id  bigint references public.messages on delete cascade,
  created_at  timestamptz not null default now(),
  seen_at     timestamptz,
  check ((kind = 'reaction') = (message_id is not null))
);
create index notifications_user_time on public.notifications (user_id, created_at desc);

alter table public.messages      enable row level security;
alter table public.notifications enable row level security;
revoke all on public.messages, public.notifications from anon;
revoke all on public.messages, public.notifications from authenticated;
grant select, insert on public.messages to authenticated;
grant select on public.notifications to authenticated;
grant update (seen_at) on public.notifications to authenticated;

create function social_private.takes_messages(u uuid) returns boolean
language sql security definer set search_path = '' stable as $$
  select coalesce((select who_can_message = 'friends' from public.social_settings where user_id = u), true)
$$;
revoke execute on function social_private.takes_messages(uuid) from public, anon;
grant execute on function social_private.takes_messages(uuid) to authenticated;

create policy messages_read on public.messages for select to authenticated
  using ((sender = auth.uid() or recipient = auth.uid())
         and not social_private.is_blocked(sender, recipient));
create policy messages_send on public.messages for insert to authenticated
  with check (sender = auth.uid()
              and social_private.are_friends(sender, recipient)
              and (body is null or social_private.takes_messages(recipient)));

create policy notifications_read on public.notifications for select to authenticated
  using (user_id = auth.uid()
         and (message_id is null or exists (select 1 from public.messages m where m.id = message_id)));
create policy notifications_seen on public.notifications for update to authenticated
  using (user_id = auth.uid()) with check (user_id = auth.uid());

create function public.notify_reaction() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.reaction is not null then
    insert into public.notifications (user_id, kind, message_id) values (new.recipient, 'reaction', new.id);
  end if;
  return new;
end $$;
create trigger messages_notify_reaction after insert on public.messages
  for each row execute function public.notify_reaction();

create function public.limit_messages_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.messages
      where sender = new.sender and created_at > now() - interval '24 hours') >= 2000 then
    raise exception 'too many messages in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;
create trigger messages_limit_per_day before insert on public.messages
  for each row execute function public.limit_messages_per_day();

revoke execute on function public.notify_reaction(), public.limit_messages_per_day()
  from public, anon, authenticated;
