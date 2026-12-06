create or replace function public.limit_friend_requests_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  perform pg_advisory_xact_lock(hashtextextended('friend_requests:' || new.requester::text, 0));
  if (select count(*) from public.friendships
      where requester = new.requester and created_at > now() - interval '24 hours') >= 100 then
    raise exception 'too many friend requests in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_messages_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  perform pg_advisory_xact_lock(hashtextextended('messages:' || new.sender::text, 0));
  if (select count(*) from public.messages
      where sender = new.sender and created_at > now() - interval '24 hours') >= 2000 then
    raise exception 'too many messages in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_reports_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  new.status := 'open';
  perform pg_advisory_xact_lock(hashtextextended('reports:' || new.reporter::text, 0));
  if (select count(*) from public.reports
      where reporter = new.reporter and created_at > now() - interval '24 hours') >= 5 then
    raise exception 'too many reports in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_drops_per_owner() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  perform pg_advisory_xact_lock(hashtextextended('drops:' || new.owner::text, 0));
  if (select count(*) from public.drops
      where owner = new.owner and created_at > now() - interval '1 hour') >= 100 then
    raise exception 'too many albums created in the last hour' using errcode = 'check_violation';
  end if;
  if (select count(*) from public.drops where owner = new.owner) >= 1000 then
    raise exception 'too many albums' using errcode = 'check_violation';
  end if;
  return new;
end $$;

revoke update on public.drops from authenticated;
grant update (title, visibility) on public.drops to authenticated;
