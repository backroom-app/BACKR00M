drop policy plays_own_add on public.plays;
create policy plays_own_add on public.plays for insert to authenticated
  with check (user_id = auth.uid() and not social_private.is_ghost(auth.uid())
              and played_at > now() - interval '2 days' and played_at <= now() + interval '5 minutes');

create function public.limit_plays() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  n    bigint;
  secs bigint;
begin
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
create trigger plays_limit before insert on public.plays
  for each row execute function public.limit_plays();
revoke execute on function public.limit_plays() from public, anon, authenticated;
