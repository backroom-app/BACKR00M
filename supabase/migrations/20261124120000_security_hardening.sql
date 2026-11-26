-- Security hardening: the API never uses the anon role on public tables, so it gets nothing.
revoke all on all tables in schema public from anon;
revoke all on all sequences in schema public from anon;
revoke all on all routines in schema public from anon;
alter default privileges in schema public revoke all on tables from anon;

-- Storage used by one owner. Service role only, so a user cannot read another user's total.
create function public.user_bytes(p_user uuid) returns bigint
language sql security definer set search_path = public stable as $$
  select coalesce(sum(bytes), 0)::bigint
  from public.tracks
  where owner = p_user and removed_at is null
$$;
revoke execute on function public.user_bytes(uuid) from public, anon, authenticated;
grant execute on function public.user_bytes(uuid) to service_role;

-- Abuse limits. Each trigger counts rows as the definer, so row-level security does not hide any rows from the count.
create function public.limit_drops_per_owner() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.drops where owner = new.owner) >= 500 then
    raise exception 'too many drops' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create trigger drops_limit_per_owner before insert on public.drops
  for each row execute function public.limit_drops_per_owner();

create function public.limit_share_links_per_drop() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.share_links where drop_id = new.drop_id) >= 50 then
    raise exception 'too many share links for this drop' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create trigger share_links_limit_per_drop before insert on public.share_links
  for each row execute function public.limit_share_links_per_drop();

create function public.limit_tracks_per_hour() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.tracks
      where owner = new.owner and created_at > now() - interval '1 hour') >= 200 then
    raise exception 'too many tracks uploaded in the last hour' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create trigger tracks_limit_per_hour before insert on public.tracks
  for each row execute function public.limit_tracks_per_hour();

create function public.limit_reports_per_day() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.reports
      where reporter = new.reporter and created_at > now() - interval '24 hours') >= 50 then
    raise exception 'too many reports in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create trigger reports_limit_per_day before insert on public.reports
  for each row execute function public.limit_reports_per_day();
