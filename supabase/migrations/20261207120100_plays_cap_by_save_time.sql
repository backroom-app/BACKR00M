alter table public.plays add column created_at timestamptz;
update public.plays set created_at = played_at;
alter table public.plays alter column created_at set default now(), alter column created_at set not null;
create index plays_user_created on public.plays (user_id, created_at);

create or replace function public.limit_plays() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  n    bigint;
  secs bigint;
begin
  new.created_at := now();
  if auth.uid() is not null and new.user_id is distinct from auth.uid() then
    return new;
  end if;
  perform pg_advisory_xact_lock(hashtextextended('plays:' || new.user_id::text, 0));
  select count(*), coalesce(sum(seconds), 0) into n, secs from public.plays
   where user_id = new.user_id
     and (created_at > now() - interval '2 days' or played_at > now() - interval '2 days');
  if n >= 5000 then
    raise exception 'too many plays in the last two days' using errcode = 'check_violation';
  end if;
  if secs + new.seconds > 2 * 86400 + 3600 then
    raise exception 'more listening than the last two days hold' using errcode = 'check_violation';
  end if;
  return new;
end $$;
