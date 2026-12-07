alter table public.entitlements
  add column source text check (source in ('apple', 'grant')),
  add column storage_bytes bigint check (storage_bytes is null or storage_bytes > 0),
  add column revoked_at timestamptz,
  add column lapsed_at timestamptz;
update public.entitlements set source = 'grant' where plan <> 'free' and source is null;

create table public.apple_transactions (
  original_transaction_id text primary key check (length(original_transaction_id) between 1 and 64),
  user_id             uuid not null references auth.users on delete cascade,
  product_id          text not null check (length(product_id) between 1 and 200),
  tier                text not null check (tier in ('pro', 'lifetime')),
  environment         text not null check (environment in ('Production', 'Sandbox')),
  last_transaction_id text check (last_transaction_id is null or length(last_transaction_id) between 1 and 64),
  purchased_at        timestamptz,
  expires_at          timestamptz,
  revoked_at          timestamptz,
  updated_at          timestamptz not null default now()
);
create index apple_transactions_user_idx on public.apple_transactions (user_id);
alter table public.apple_transactions enable row level security;
revoke all on public.apple_transactions from public, anon, authenticated;

create table public.apple_notices (
  notification_uuid text primary key check (length(notification_uuid) between 1 and 64),
  kind              text check (kind is null or length(kind) <= 100),
  received_at       timestamptz not null default now()
);
alter table public.apple_notices enable row level security;
revoke all on public.apple_notices from public, anon, authenticated;

create table public.lantern_devices (
  user_id    uuid not null references auth.users on delete cascade,
  device     text not null check (device ~ '^[0-9a-f]{64}$'),
  first_seen timestamptz not null default now(),
  last_seen  timestamptz not null default now(),
  primary key (user_id, device)
);
alter table public.lantern_devices enable row level security;
revoke all on public.lantern_devices from public, anon, authenticated;

create function public.lantern_state(p_user uuid) returns table (tier text, until timestamptz)
language sql security definer set search_path = '' stable as $$
  select case when e.revoked_at is not null then 'free'
              when e.plan = 'lifetime' then 'lifetime'
              when e.plan = 'pro' and e.pro_until > now() then 'pro'
              else 'free' end,
         case when e.revoked_at is null and e.plan = 'pro' and e.pro_until > now() then e.pro_until end
    from (select p_user as id) u
    left join public.entitlements e on e.user_id = u.id
$$;

create function public.recompute_entitlement(p_user uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  cur public.entitlements%rowtype;
  had_row boolean;
  live_life boolean;
  live_until timestamptz;
  any_life boolean;
  any_until timestamptz;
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

  select coalesce(bool_or(t.tier = 'lifetime' and t.environment = 'Production') filter (where t.revoked_at is null), false),
         max(v.ends) filter (where t.revoked_at is null),
         coalesce(bool_or(t.tier = 'lifetime' and t.environment = 'Production'), false),
         max(v.ends)
    into live_life, live_until, any_life, any_until
    from public.apple_transactions t
   cross join lateral (
     select case when t.environment = 'Sandbox' and t.tier = 'pro' and t.expires_at < t.purchased_at + interval '7 days' then t.expires_at
                 when t.environment = 'Sandbox' then t.purchased_at + interval '7 days'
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

  if v_plan = 'free' and (any_life or any_until > now() - interval '3 days') then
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
    set plan       = excluded.plan,
        pro_until  = excluded.pro_until,
        source     = excluded.source,
        revoked_at = excluded.revoked_at,
        lapsed_at  = excluded.lapsed_at,
        updated_at = excluded.updated_at;
end $$;

create function public.lantern_device(p_user uuid, p_device text) returns boolean
language plpgsql security definer set search_path = '' as $$
declare
  v_seen timestamptz;
  v_count int;
begin
  if p_user is null or p_device is null or p_device !~ '^[0-9a-f]{64}$' then
    raise exception 'bad device' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('lantern_device:' || p_user::text, 0));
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

create function public.apple_claim(p_user uuid, p_original text, p_transaction text, p_product text, p_tier text,
                                   p_environment text, p_purchased timestamptz, p_expires timestamptz, p_revoked timestamptz)
returns text
language plpgsql security definer set search_path = '' as $$
declare
  cur public.apple_transactions%rowtype;
  v_newer boolean;
begin
  if p_user is null or p_original is null then
    raise exception 'user and original transaction required' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('apple:' || p_original, 0));
  select * into cur from public.apple_transactions where original_transaction_id = p_original for update;
  if not found then
    insert into public.apple_transactions (original_transaction_id, user_id, product_id, tier, environment,
                                           last_transaction_id, purchased_at, expires_at, revoked_at)
    values (p_original, p_user, p_product, p_tier, p_environment, p_transaction, p_purchased, p_expires, p_revoked);
  elsif cur.user_id <> p_user then
    return 'other_account';
  elsif cur.environment = p_environment then
    v_newer := p_expires is not null and (cur.expires_at is null or p_expires > cur.expires_at);
    update public.apple_transactions
       set product_id          = case when v_newer then p_product else product_id end,
           tier                = case when v_newer then p_tier else tier end,
           last_transaction_id = case when v_newer then p_transaction else last_transaction_id end,
           purchased_at        = coalesce(purchased_at, p_purchased),
           expires_at          = case when v_newer then p_expires else expires_at end,
           revoked_at          = case when p_revoked is not null then coalesce(revoked_at, p_revoked)
                                      when v_newer then null
                                      else revoked_at end,
           updated_at          = now()
     where original_transaction_id = p_original;
  end if;
  perform public.recompute_entitlement(p_user);
  return 'ok';
end $$;

create function public.apple_notice(p_uuid text, p_kind text, p_subtype text, p_original text, p_transaction text,
                                    p_product text, p_tier text, p_environment text, p_expires timestamptz,
                                    p_revoked timestamptz, p_token uuid, p_price_cents integer, p_currency text)
returns text
language plpgsql security definer set search_path = '' as $$
declare
  cur public.apple_transactions%rowtype;
  v_owner uuid;
  v_newer boolean;
  v_cents integer := case when p_currency = 'USD' then greatest(coalesce(p_price_cents, 0), 0) else 0 end;
begin
  if p_uuid is null then
    raise exception 'notification uuid required' using errcode = '22023';
  end if;
  insert into public.apple_notices (notification_uuid, kind)
  values (p_uuid, left(concat_ws('/', p_kind, p_subtype), 100))
  on conflict (notification_uuid) do nothing;
  if not found then
    return 'duplicate';
  end if;
  if p_original is null or p_tier is null or p_tier not in ('pro', 'lifetime')
     or p_environment is null or p_environment not in ('Production', 'Sandbox') then
    return 'ok';
  end if;

  perform pg_advisory_xact_lock(hashtextextended('apple:' || p_original, 0));
  select * into cur from public.apple_transactions where original_transaction_id = p_original for update;
  if found then
    v_owner := cur.user_id;
    if cur.environment = p_environment then
      if p_kind in ('REFUND', 'REVOKE') then
        update public.apple_transactions
           set revoked_at = coalesce(revoked_at, p_revoked, now()), updated_at = now()
         where original_transaction_id = p_original;
      elsif p_kind = 'REFUND_REVERSED' then
        update public.apple_transactions
           set revoked_at = null, updated_at = now()
         where original_transaction_id = p_original;
      elsif p_kind in ('EXPIRED', 'GRACE_PERIOD_EXPIRED') then
        update public.apple_transactions
           set expires_at = p_expires, updated_at = now()
         where original_transaction_id = p_original
           and (last_transaction_id is null or last_transaction_id = p_transaction);
      else
        v_newer := p_expires is not null and (cur.expires_at is null or p_expires > cur.expires_at);
        update public.apple_transactions
           set product_id          = case when v_newer then p_product else product_id end,
               tier                = case when v_newer then p_tier else tier end,
               last_transaction_id = case when v_newer then p_transaction else last_transaction_id end,
               expires_at          = case when v_newer then p_expires else expires_at end,
               revoked_at          = case when p_revoked is not null then coalesce(revoked_at, p_revoked)
                                          when v_newer then null
                                          else revoked_at end,
               updated_at          = now()
         where original_transaction_id = p_original;
      end if;
    end if;
  elsif p_token is not null and exists (select 1 from auth.users u where u.id = p_token) then
    v_owner := p_token;
    insert into public.apple_transactions (original_transaction_id, user_id, product_id, tier, environment,
                                           last_transaction_id, expires_at, revoked_at)
    values (p_original, p_token, p_product, p_tier, p_environment, p_transaction, p_expires,
            case when p_kind in ('REFUND', 'REVOKE') then coalesce(p_revoked, now())
                 when p_kind = 'REFUND_REVERSED' then null
                 else p_revoked end);
  end if;

  if v_owner is not null then
    perform public.recompute_entitlement(v_owner);
  end if;

  if p_environment = 'Production' and p_transaction is not null then
    if p_kind in ('SUBSCRIBED', 'DID_RENEW', 'ONE_TIME_CHARGE') then
      insert into public.payments (source, external_id, kind, gross_cents)
      values ('apple', p_transaction,
              case when p_tier = 'lifetime' then 'lifetime' when p_product like '%.year' then 'yearly' else 'monthly' end,
              v_cents)
      on conflict (external_id) do nothing;
    elsif p_kind = 'REFUND' then
      insert into public.payments (source, external_id, kind, gross_cents)
      values ('apple', 'refund:' || p_transaction, 'refund', -v_cents)
      on conflict (external_id) do nothing;
    end if;
  end if;

  if v_owner is null then
    return 'unknown_user';
  end if;
  return 'ok';
end $$;

create or replace function public.storage_limit(p_user uuid) returns bigint
language sql security definer set search_path = '' stable as $$
  select coalesce(
    (select case
        when e.revoked_at is not null then 1073741824::bigint
        when e.plan = 'lifetime' then coalesce(e.storage_bytes, 75::bigint * 1073741824)
        when e.plan = 'pro' and e.pro_until > now() then coalesce(e.storage_bytes, 50::bigint * 1073741824)
        else 1073741824::bigint
      end
     from public.entitlements e where e.user_id = p_user),
    1073741824::bigint)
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
     >= (case when (select s.tier from public.lantern_state(new.owner) s) = 'free' then 2000 else 50000 end) then
    raise exception 'too many tracks' using errcode = 'check_violation';
  end if;
  if public.user_bytes(new.owner) + new.bytes > public.storage_limit(new.owner) then
    raise exception 'storage quota reached' using errcode = 'check_violation';
  end if;
  return new;
end $$;

create function public.track_playable(p_track uuid) returns boolean
language plpgsql security definer set search_path = '' stable as $$
declare
  t record;
  e record;
  v_tier text;
  v_lapse timestamptz;
begin
  select tr.id, tr.owner, tr.created_at, tr.uploaded, tr.removed_at into t from public.tracks tr where tr.id = p_track;
  if not found or not t.uploaded or t.removed_at is not null then
    return false;
  end if;
  select s.tier into v_tier from public.lantern_state(t.owner) s;
  if v_tier <> 'free' then
    return true;
  end if;
  select en.plan, en.pro_until, en.revoked_at, en.lapsed_at into e from public.entitlements en where en.user_id = t.owner;
  if found and e.revoked_at is null then
    v_lapse := least(e.lapsed_at, case when e.plan = 'pro' then e.pro_until end);
    if v_lapse > now() - interval '30 days' then
      return true;
    end if;
  end if;
  return (select coalesce(sum(x.bytes), 0) from public.tracks x
           where x.owner = t.owner and x.uploaded and x.removed_at is null
             and (x.created_at, x.id) <= (t.created_at, t.id)) <= 1073741824;
end $$;

revoke execute on function public.lantern_state(uuid), public.recompute_entitlement(uuid), public.lantern_device(uuid, text),
  public.apple_claim(uuid, text, text, text, text, text, timestamptz, timestamptz, timestamptz),
  public.apple_notice(text, text, text, text, text, text, text, text, timestamptz, timestamptz, uuid, integer, text),
  public.storage_limit(uuid), public.track_playable(uuid), public.limit_tracks_per_hour()
  from public, anon, authenticated;
grant execute on function public.lantern_state(uuid), public.recompute_entitlement(uuid), public.lantern_device(uuid, text),
  public.apple_claim(uuid, text, text, text, text, text, timestamptz, timestamptz, timestamptz),
  public.apple_notice(text, text, text, text, text, text, text, text, timestamptz, timestamptz, uuid, integer, text),
  public.storage_limit(uuid), public.track_playable(uuid)
  to service_role;
