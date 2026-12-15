alter table public.entitlements add column grant_lapsed_at timestamptz;
update public.entitlements set grant_lapsed_at = lapsed_at where source = 'grant' and plan = 'free';
revoke update (grant_lapsed_at) on public.entitlements from public, anon, authenticated;

create or replace function public.recompute_entitlement(p_user uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  cur public.entitlements%rowtype;
  had_row boolean;
  live_life boolean;
  live_until timestamptz;
  refunded_until timestamptz;
  sandbox_start timestamptz;
  v_sandbox timestamptz;
  v_plan text;
  v_until timestamptz;
  v_active boolean;
  v_revoked timestamptz;
  v_lapsed timestamptz;
  g_level int;
  a_level int;
begin
  if p_user is null then
    raise exception 'user required' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('lantern:' || p_user::text, 0));

  select min(t.purchased_at) into sandbox_start
    from public.apple_transactions t
   where t.user_id = p_user and t.environment = 'Sandbox';

  select max(case when t.tier = 'pro' and t.expires_at < sandbox_start + interval '7 days' then t.expires_at
                  else sandbox_start + interval '7 days' end)
    into v_sandbox
    from public.apple_transactions t
   where t.user_id = p_user and t.environment = 'Sandbox' and t.revoked_at is null;

  select coalesce(bool_or(t.tier = 'lifetime') filter (where t.revoked_at is null), false),
         max(t.expires_at) filter (where t.revoked_at is null and t.tier = 'pro'),
         max(case when t.tier = 'lifetime' then t.revoked_at
                  when t.expires_at is not null then least(t.revoked_at, t.expires_at) end) filter (where t.revoked_at is not null)
    into live_life, live_until, refunded_until
    from public.apple_transactions t
   where t.user_id = p_user and t.environment = 'Production';

  if live_life then
    v_plan := 'lifetime';
    v_until := null;
  elsif live_until > now() - interval '3 days' then
    v_plan := 'pro';
    v_until := live_until;
  else
    v_plan := 'free';
    v_until := null;
  end if;

  select * into cur from public.entitlements where user_id = p_user for update;
  had_row := found;

  if had_row and cur.source = 'grant' then
    g_level := case when cur.revoked_at is not null then 0
                    when cur.plan = 'lifetime' then 2
                    when cur.plan = 'pro' then 1
                    else 0 end;
    a_level := case v_plan when 'lifetime' then 2 when 'pro' then 1 else 0 end;
    if not (a_level > g_level
            or (a_level = 1 and g_level = 1 and v_until > coalesce(cur.pro_until, '-infinity'::timestamptz))) then
      if cur.plan = 'free' and cur.revoked_at is null then
        v_lapsed := greatest(cur.grant_lapsed_at,
                             case when live_until <= now() and not coalesce(refunded_until > live_until, false)
                                  then live_until end);
      else
        v_lapsed := cur.lapsed_at;
      end if;
      update public.entitlements
         set sandbox_until = v_sandbox, lapsed_at = v_lapsed, updated_at = now()
       where user_id = p_user
         and (sandbox_until is distinct from v_sandbox or lapsed_at is distinct from v_lapsed);
      return;
    end if;
  end if;

  v_active := v_plan = 'lifetime' or (v_plan = 'pro' and v_until > now());

  if v_plan = 'free' and refunded_until > coalesce(live_until, '-infinity'::timestamptz) then
    v_revoked := coalesce(case when had_row then cur.revoked_at end, now());
  else
    v_revoked := null;
  end if;

  if v_active then
    v_lapsed := null;
  elsif v_plan = 'free' and had_row and cur.plan in ('pro', 'lifetime') then
    v_lapsed := least(cur.lapsed_at, now(), live_until, case when cur.plan = 'pro' then cur.pro_until end);
  elsif had_row then
    v_lapsed := cur.lapsed_at;
  else
    v_lapsed := null;
  end if;

  insert into public.entitlements (user_id, plan, pro_until, source, revoked_at, lapsed_at, sandbox_until, updated_at)
  values (p_user, v_plan, v_until, 'apple', v_revoked, v_lapsed, v_sandbox, now())
  on conflict (user_id) do update
    set plan          = excluded.plan,
        pro_until     = excluded.pro_until,
        source        = excluded.source,
        revoked_at    = excluded.revoked_at,
        lapsed_at     = excluded.lapsed_at,
        sandbox_until = excluded.sandbox_until,
        storage_bytes = case when public.entitlements.source = 'apple' then public.entitlements.storage_bytes end,
        updated_at    = excluded.updated_at;
end $$;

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
     set plan            = 'free',
         pro_until       = null,
         storage_bytes   = null,
         revoked_at      = null,
         grant_lapsed_at = case when p_mode = 'lapse'
                                then least(cur.lapsed_at, now(), case when cur.plan = 'pro' then cur.pro_until end) end,
         lapsed_at       = case when p_mode = 'lapse'
                                then greatest(bought_lapse, least(cur.lapsed_at, now(), case when cur.plan = 'pro' then cur.pro_until end))
                                else bought_lapse end,
         updated_at      = now()
   where user_id = p_user;
  perform public.recompute_entitlement(p_user);
  return query
    select s.tier, s.until, e.source from public.lantern_state(p_user) s
      left join public.entitlements e on e.user_id = p_user;
end $$;

revoke execute on function public.recompute_entitlement(uuid), public.end_grant(uuid, text) from public, anon, authenticated;
grant execute on function public.recompute_entitlement(uuid), public.end_grant(uuid, text) to service_role;
