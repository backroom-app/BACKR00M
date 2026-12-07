create or replace function public.lantern_device(p_user uuid, p_device text) returns boolean
language plpgsql security definer set search_path = '' as $$
declare
  v_seen timestamptz;
  v_count int;
begin
  if p_user is null or p_device is null or p_device !~ '^[0-9a-f]{64}$' then
    raise exception 'bad device' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('lantern_device:' || p_user::text, 0));
  delete from public.lantern_devices d where d.user_id = p_user and d.last_seen < now() - interval '60 days';
  select d.last_seen into v_seen from public.lantern_devices d where d.user_id = p_user and d.device = p_device;
  if found and v_seen > now() - interval '30 seconds' then
    raise exception 'too soon' using errcode = 'P0001';
  end if;
  if found and v_seen > now() - interval '30 days' then
    update public.lantern_devices set last_seen = now() where user_id = p_user and device = p_device;
    return true;
  end if;
  select count(*) into v_count from public.lantern_devices d
   where d.user_id = p_user and d.last_seen > now() - interval '30 days';
  if v_count >= 5 then
    return false;
  end if;
  insert into public.lantern_devices (user_id, device, first_seen, last_seen)
  values (p_user, p_device, now(), now())
  on conflict (user_id, device) do update set last_seen = excluded.last_seen;
  return true;
end $$;

revoke execute on function public.lantern_device(uuid, text) from public, anon, authenticated;
grant execute on function public.lantern_device(uuid, text) to service_role;
