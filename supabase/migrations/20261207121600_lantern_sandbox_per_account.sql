create or replace function public.recompute_entitlement(p_user uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  cur public.entitlements%rowtype;
  had_row boolean;
  live_life boolean;
  live_until timestamptz;
  refunded_until timestamptz;
  sandbox_start timestamptz;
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

  select coalesce(bool_or(t.tier = 'lifetime' and t.environment = 'Production') filter (where t.revoked_at is null), false),
         max(v.ends) filter (where t.revoked_at is null),
         max(case when t.tier = 'lifetime' and t.environment = 'Production' then t.revoked_at
                  when v.ends is not null then least(t.revoked_at, v.ends) end) filter (where t.revoked_at is not null)
    into live_life, live_until, refunded_until
    from public.apple_transactions t
   cross join lateral (
     select case when t.environment = 'Sandbox' and t.tier = 'pro' and t.expires_at < sandbox_start + interval '7 days' then t.expires_at
                 when t.environment = 'Sandbox' then sandbox_start + interval '7 days'
                 when t.tier = 'pro' then t.expires_at end as ends
   ) v
   where t.user_id = p_user;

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

  insert into public.entitlements (user_id, plan, pro_until, source, revoked_at, lapsed_at, updated_at)
  values (p_user, v_plan, v_until, 'apple', v_revoked, v_lapsed, now())
  on conflict (user_id) do update
    set plan          = excluded.plan,
        pro_until     = excluded.pro_until,
        source        = excluded.source,
        revoked_at    = excluded.revoked_at,
        lapsed_at     = excluded.lapsed_at,
        storage_bytes = case when public.entitlements.source = 'apple' then public.entitlements.storage_bytes end,
        updated_at    = excluded.updated_at;
end $$;
