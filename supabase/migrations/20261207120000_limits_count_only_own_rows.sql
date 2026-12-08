create or replace function public.limit_plays() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  n    bigint;
  secs bigint;
begin
  if auth.uid() is not null and new.user_id is distinct from auth.uid() then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('plays:' || new.user_id::text, 0));
  select count(*), coalesce(sum(seconds), 0) into n, secs from public.plays
   where user_id = new.user_id and played_at > now() - interval '2 days';
  if n >= 5000 then
    raise exception 'too many plays in the last two days' using errcode = 'check_violation';
  end if;
  if secs + new.seconds > 2 * 86400 + 3600 then
    raise exception 'more listening than the last two days hold' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_reports_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  new.status := 'open';
  if auth.uid() is not null and new.reporter is distinct from auth.uid() then
    return new;
  end if;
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
  if auth.uid() is not null and new.owner is distinct from auth.uid() then
    return new;
  end if;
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

create or replace function public.limit_friend_requests_per_day() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  if auth.uid() is not null and new.requester is distinct from auth.uid() then
    return new;
  end if;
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
  if auth.uid() is not null and new.sender is distinct from auth.uid() then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('messages:' || new.sender::text, 0));
  if (select count(*) from public.messages
      where sender = new.sender and created_at > now() - interval '24 hours') >= 2000 then
    raise exception 'too many messages in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_share_links_per_drop() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if auth.uid() is not null
     and not exists (select 1 from public.drops d where d.id = new.drop_id and d.owner = auth.uid()) then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('share_links:' || new.drop_id::text, 0));
  if (select count(*) from public.share_links where drop_id = new.drop_id) >= 50 then
    raise exception 'too many share links for this drop' using errcode = 'check_violation';
  end if;
  return new;
end $$;
