create table social_private.friend_request_log (
  requester   uuid not null references auth.users on delete cascade,
  created_at  timestamptz not null default now()
);
create index friend_request_log_requester_time on social_private.friend_request_log (requester, created_at);
alter table social_private.friend_request_log enable row level security;
revoke all on social_private.friend_request_log from public, anon, authenticated;

insert into social_private.friend_request_log (requester, created_at)
  select requester, created_at from public.friendships where created_at > now() - interval '24 hours';

create or replace function public.limit_friend_requests_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  if auth.uid() is not null and new.requester is distinct from auth.uid() then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('friend_requests:' || new.requester::text, 0));
  delete from social_private.friend_request_log
   where requester = new.requester and created_at <= now() - interval '24 hours';
  if (select count(*) from social_private.friend_request_log where requester = new.requester) >= 100 then
    raise exception 'too many friend requests in the last day' using errcode = 'check_violation';
  end if;
  insert into social_private.friend_request_log (requester) values (new.requester);
  return new;
end $$;
