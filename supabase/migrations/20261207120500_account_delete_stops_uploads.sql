create table public.account_closing (
  user_id     uuid primary key references auth.users on delete cascade,
  started_at  timestamptz not null default now()
);
alter table public.account_closing enable row level security;
revoke all on public.account_closing from anon, authenticated;

create function public.begin_account_delete(p_user uuid) returns boolean
language plpgsql security definer set search_path = '' as $$
begin
  perform pg_advisory_xact_lock(hashtextextended('tracks:' || p_user::text, 0));
  if exists (select 1 from public.tracks
             where owner = p_user and created_at > now() - interval '15 minutes') then
    return false;
  end if;
  insert into public.account_closing (user_id) values (p_user) on conflict (user_id) do nothing;
  return true;
end $$;
revoke execute on function public.begin_account_delete(uuid) from public, anon, authenticated;
grant execute on function public.begin_account_delete(uuid) to service_role;

create or replace function public.limit_tracks_per_hour() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  perform pg_advisory_xact_lock(hashtextextended('tracks:' || new.owner::text, 0));
  if exists (select 1 from public.account_closing where user_id = new.owner) then
    raise exception 'account is being deleted' using errcode = 'check_violation';
  end if;
  if (select count(*) from public.tracks
      where owner = new.owner and created_at > now() - interval '1 hour') >= 10000 then
    raise exception 'too many tracks uploaded in the last hour' using errcode = 'check_violation';
  end if;
  if public.user_bytes(new.owner) + new.bytes > public.storage_limit(new.owner) then
    raise exception 'storage quota reached' using errcode = 'check_violation';
  end if;
  return new;
end $$;
