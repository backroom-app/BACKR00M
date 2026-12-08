create or replace function public.limit_drops_per_owner() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.drops where owner = new.owner) >= 2000 then
    raise exception 'too many drops' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_tracks_per_hour() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.tracks
      where owner = new.owner and created_at > now() - interval '1 hour') >= 2000 then
    raise exception 'too many tracks uploaded in the last hour' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.limit_reports_per_day() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from public.reports
      where reporter = new.reporter and created_at > now() - interval '24 hours') >= 5 then
    raise exception 'too many reports in the last day' using errcode = 'check_violation';
  end if;
  return new;
end $$;
