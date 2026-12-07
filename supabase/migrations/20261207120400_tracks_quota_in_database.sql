create or replace function public.limit_tracks_per_hour() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  perform pg_advisory_xact_lock(hashtextextended('tracks:' || new.owner::text, 0));
  if (select count(*) from public.tracks
      where owner = new.owner and created_at > now() - interval '1 hour') >= 10000 then
    raise exception 'too many tracks uploaded in the last hour' using errcode = 'check_violation';
  end if;
  if public.user_bytes(new.owner) + new.bytes > public.storage_limit(new.owner) then
    raise exception 'storage quota reached' using errcode = 'check_violation';
  end if;
  return new;
end $$;
revoke execute on function public.limit_tracks_per_hour() from public, anon, authenticated;
