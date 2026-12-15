alter table public.notifications drop constraint notifications_kind_check;
alter table public.notifications add constraint notifications_kind_check
  check (kind in ('reaction', 'recap', 'past_recap', 'friend_request', 'friend_accept'));
alter table public.notifications
  add column actor_id uuid references auth.users on delete cascade,
  add column pushed_at timestamptz,
  add constraint notifications_friend_shape check ((kind in ('friend_request', 'friend_accept')) = (actor_id is not null));
create index notifications_actor on public.notifications (actor_id) where actor_id is not null;
create index notifications_push_due on public.notifications (created_at) where pushed_at is null and kind = 'recap';
create unique index notifications_one_friend_notice on public.notifications (user_id, kind, actor_id) where actor_id is not null;

drop policy notifications_read on public.notifications;
create policy notifications_read on public.notifications for select to authenticated
  using (user_id = (select auth.uid())
         and (message_id is null or exists (select 1 from public.messages m where m.id = message_id))
         and (actor_id is null or not social_private.is_blocked(actor_id, user_id)));

create function social_private.friend_notices() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if tg_op = 'INSERT' and new.status = 'pending' then
    insert into public.notifications (user_id, kind, actor_id) values (new.addressee, 'friend_request', new.requester)
    on conflict (user_id, kind, actor_id) where actor_id is not null
    do update set created_at = now(), seen_at = null, pushed_at = null;
  elsif tg_op = 'UPDATE' and old.status = 'pending' and new.status = 'accepted' then
    delete from public.notifications where user_id = new.addressee and kind = 'friend_request' and actor_id = new.requester;
    insert into public.notifications (user_id, kind, actor_id) values (new.requester, 'friend_accept', new.addressee)
    on conflict (user_id, kind, actor_id) where actor_id is not null
    do update set created_at = now(), seen_at = null, pushed_at = null;
  elsif tg_op = 'DELETE' and old.status = 'pending' then
    delete from public.notifications where user_id = old.addressee and kind = 'friend_request' and actor_id = old.requester;
  end if;
  return null;
end
$$;
revoke execute on function social_private.friend_notices() from public, anon, authenticated;
create trigger friendships_notices after insert or update or delete on public.friendships
  for each row execute function social_private.friend_notices();

create table public.push_devices (
  token text primary key check (token ~ '^[0-9a-f]{64,200}$'),
  user_id uuid not null references auth.users on delete cascade,
  sandbox boolean not null default false,
  updated_at timestamptz not null default now()
);
create index push_devices_user on public.push_devices (user_id);
alter table public.push_devices enable row level security;
revoke all on public.push_devices from public, anon, authenticated;

create function public.register_push_device(p_token text, p_sandbox boolean) returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
begin
  if me is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  if p_token is null or p_token !~ '^[0-9a-f]{64,200}$' then
    raise exception 'not a device token' using errcode = '22023';
  end if;
  if (select count(*) from public.push_devices where user_id = me and token <> p_token) >= 10 then
    delete from public.push_devices where token = (select token from public.push_devices where user_id = me order by updated_at limit 1);
  end if;
  insert into public.push_devices (token, user_id, sandbox) values (p_token, me, coalesce(p_sandbox, false))
  on conflict (token) do update set user_id = excluded.user_id, sandbox = excluded.sandbox, updated_at = now();
end
$$;

create function public.remove_push_device(p_token text) returns void
language sql security definer set search_path = '' as $$
  delete from public.push_devices where token = p_token and user_id = auth.uid()
$$;

create function public.pushes_due(p_limit integer)
returns table (notification_id bigint, kind text, token text, sandbox boolean)
language sql security definer set search_path = '' stable as $$
  select n.id, n.kind, d.token, d.sandbox
    from public.notifications n
    join public.push_devices d on d.user_id = n.user_id
   where n.kind = 'recap' and n.pushed_at is null and n.seen_at is null
     and n.created_at > now() - interval '2 days'
   order by n.created_at, n.id
   limit least(greatest(coalesce(p_limit, 500), 1), 2000)
$$;

create function public.pushes_sent(p_notifications bigint[], p_dead_tokens text[]) returns void
language sql security definer set search_path = '' as $$
  update public.notifications set pushed_at = now() where id = any(coalesce(p_notifications, '{}'));
  delete from public.push_devices where token = any(coalesce(p_dead_tokens, '{}'));
$$;

revoke execute on function public.register_push_device(text, boolean), public.remove_push_device(text),
  public.pushes_due(integer), public.pushes_sent(bigint[], text[]) from public, anon, authenticated;
grant execute on function public.register_push_device(text, boolean), public.remove_push_device(text) to authenticated;
grant execute on function public.pushes_due(integer), public.pushes_sent(bigint[], text[]) to service_role;
