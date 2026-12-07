create or replace function public.end_grant(p_user uuid, p_mode text)
returns table (tier_now text, until_now timestamptz, source_now text)
language plpgsql security definer set search_path = '' as $$
declare
  cur public.entitlements%rowtype;
  bought_until timestamptz;
  refunded_until timestamptz;
  bought_lapse timestamptz;
begin
  if p_user is null or p_mode is null or p_mode not in ('now', 'lapse') then
    raise exception 'end_grant takes a user and now (playing past 1 GB stops at once) or lapse (30 days, like any lapsed plan)'
      using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('lantern:' || p_user::text, 0));
  select * into cur from public.entitlements e where e.user_id = p_user for update;
  if not found or cur.source is distinct from 'grant' then
    raise exception 'this account has no grant' using errcode = 'P0002';
  end if;
  if cur.revoked_at is not null or cur.plan not in ('pro', 'lifetime') or (cur.plan = 'pro' and not cur.pro_until > now()) then
    raise exception 'this grant has already ended' using errcode = '55000';
  end if;
  select max(t.expires_at) filter (where t.revoked_at is null and t.tier = 'pro'),
         max(case when t.tier = 'lifetime' then t.revoked_at
                  when t.expires_at is not null then least(t.revoked_at, t.expires_at) end) filter (where t.revoked_at is not null)
    into bought_until, refunded_until
    from public.apple_transactions t
   where t.user_id = p_user and t.environment = 'Production';
  if bought_until <= now() and not coalesce(refunded_until > bought_until, false) then
    bought_lapse := bought_until;
  end if;
  update public.entitlements
     set plan          = 'free',
         pro_until     = null,
         storage_bytes = null,
         revoked_at    = null,
         lapsed_at     = case when p_mode = 'lapse'
                              then greatest(bought_lapse, least(cur.lapsed_at, now(), case when cur.plan = 'pro' then cur.pro_until end))
                              else bought_lapse end,
         updated_at    = now()
   where user_id = p_user;
  perform public.recompute_entitlement(p_user);
  return query
    select s.tier, s.until, e.source from public.lantern_state(p_user) s
      left join public.entitlements e on e.user_id = p_user;
end $$;

revoke execute on function public.end_grant(uuid, text) from public, anon, authenticated;
grant execute on function public.end_grant(uuid, text) to service_role;
