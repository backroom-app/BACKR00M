alter table public.entitlements add column sandbox_until timestamptz;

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
      update public.entitlements
         set sandbox_until = v_sandbox, updated_at = now()
       where user_id = p_user and sandbox_until is distinct from v_sandbox;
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

create or replace function public.lantern_state(p_user uuid) returns table (tier text, until timestamptz)
language sql security definer set search_path = '' stable as $$
  select case when e.revoked_at is null and e.plan = 'lifetime' then 'lifetime'
              when (e.revoked_at is null and e.plan = 'pro' and e.pro_until > now()) or e.sandbox_until > now() then 'pro'
              else 'free' end,
         case when e.revoked_at is null and e.plan = 'lifetime' then null
              else greatest(case when e.revoked_at is null and e.plan = 'pro' and e.pro_until > now() then e.pro_until end,
                            case when e.sandbox_until > now() then e.sandbox_until end) end
    from (select p_user as id) u
    left join public.entitlements e on e.user_id = u.id
$$;

create or replace function public.limit_tracks_per_hour() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.created_at := now();
  perform pg_advisory_xact_lock(hashtextextended('tracks:' || new.owner::text, 0));
  if exists (select 1 from public.account_closing where user_id = new.owner) then
    raise exception 'account is being deleted' using errcode = 'check_violation';
  end if;
  if (select count(*) from public.tracks
      where owner = new.owner and created_at > now() - interval '1 hour') >= 600 then
    raise exception 'too many tracks uploaded in the last hour' using errcode = 'check_violation';
  end if;
  if (select count(*) from public.tracks where owner = new.owner)
     >= (case when exists (select 1 from public.entitlements e
                            where e.user_id = new.owner and e.revoked_at is null
                              and (e.plan = 'lifetime' or (e.plan = 'pro' and e.pro_until > now())))
              then 50000 else 2000 end) then
    raise exception 'too many tracks' using errcode = 'check_violation';
  end if;
  if public.user_bytes(new.owner) + new.bytes > public.storage_limit(new.owner) then
    raise exception 'storage quota reached' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create or replace function public.track_playable(p_track uuid) returns boolean
language plpgsql security definer set search_path = '' stable as $$
declare
  t record;
  e record;
  had_row boolean;
  v_lapse timestamptz;
begin
  select tr.id, tr.owner, tr.created_at, tr.uploaded, tr.removed_at into t from public.tracks tr where tr.id = p_track;
  if not found or not t.uploaded or t.removed_at is not null then
    return false;
  end if;
  select en.plan, en.pro_until, en.source, en.revoked_at, en.lapsed_at into e from public.entitlements en where en.user_id = t.owner;
  had_row := found;
  if had_row and e.revoked_at is null and (e.plan = 'lifetime' or (e.plan = 'pro' and e.pro_until > now())) then
    return true;
  end if;
  if (not had_row
      or (e.plan = 'free' and e.source is distinct from 'grant' and e.pro_until is null and e.revoked_at is null and e.lapsed_at is null))
     and not exists (select 1 from public.apple_transactions a where a.user_id = t.owner and a.environment = 'Production') then
    return true;
  end if;
  if had_row and e.revoked_at is null then
    v_lapse := least(e.lapsed_at, case when e.plan = 'pro' then e.pro_until end);
    if v_lapse > now() - interval '30 days' then
      return true;
    end if;
  end if;
  return (select coalesce(sum(x.bytes), 0) from public.tracks x
           where x.owner = t.owner and x.uploaded and x.removed_at is null
             and (x.created_at, x.id) <= (t.created_at, t.id)) <= 1073741824;
end $$;

revoke execute on function public.recompute_entitlement(uuid), public.lantern_state(uuid), public.track_playable(uuid),
  public.limit_tracks_per_hour()
  from public, anon, authenticated;
grant execute on function public.recompute_entitlement(uuid), public.lantern_state(uuid), public.track_playable(uuid)
  to service_role;
