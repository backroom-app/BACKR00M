create or replace function public.set_grant(p_user uuid, p_tier text, p_until timestamptz, p_storage_bytes bigint)
returns table (tier_now text, until_now timestamptz, source_now text)
language plpgsql security definer set search_path = '' as $$
begin
  if p_user is null or p_tier is null or p_tier not in ('pro', 'lifetime') then
    raise exception 'set_grant takes a user and pro or lifetime; end a grant with end_grant' using errcode = '22023';
  end if;
  if p_tier = 'pro' and (p_until is null or not isfinite(p_until) or p_until <= now() or p_until > now() + interval '10 years') then
    raise exception 'a pro grant needs an end in the next 10 years; use lifetime for no end' using errcode = '22023';
  end if;
  if p_tier = 'lifetime' and p_until is not null then
    raise exception 'a lifetime grant has no end' using errcode = '22023';
  end if;
  if p_storage_bytes is not null and p_storage_bytes <= 0 then
    raise exception 'storage must be more than 0 bytes, or null for the plan''s own size' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('lantern:' || p_user::text, 0));
  insert into public.entitlements (user_id, plan, pro_until, source, storage_bytes, revoked_at, lapsed_at, updated_at)
  values (p_user, p_tier, p_until, 'grant', p_storage_bytes, null, null, now())
  on conflict (user_id) do update
    set plan          = excluded.plan,
        pro_until     = excluded.pro_until,
        source        = excluded.source,
        storage_bytes = excluded.storage_bytes,
        revoked_at    = null,
        lapsed_at     = null,
        updated_at    = excluded.updated_at;
  perform public.recompute_entitlement(p_user);
  return query
    select s.tier, s.until, e.source from public.lantern_state(p_user) s
      left join public.entitlements e on e.user_id = p_user;
end $$;

revoke execute on function public.set_grant(uuid, text, timestamptz, bigint) from public, anon, authenticated;
grant execute on function public.set_grant(uuid, text, timestamptz, bigint) to service_role;
