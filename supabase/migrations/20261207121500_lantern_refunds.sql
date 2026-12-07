alter table public.apple_transactions
  add column revoked_transaction_id text check (revoked_transaction_id is null or length(revoked_transaction_id) between 1 and 64),
  add column revoked_until timestamptz;
update public.apple_transactions
   set revoked_transaction_id = last_transaction_id, revoked_until = expires_at
 where revoked_at is not null and revoked_transaction_id is null;

create function public.apple_update_transaction(cur public.apple_transactions, p_transaction text, p_product text, p_tier text,
                                                p_purchased timestamptz, p_expires timestamptz, p_refund boolean,
                                                p_revoked timestamptz, p_whole boolean)
returns void
language plpgsql set search_path = '' as $$
declare
  v_newer boolean;
  v_hits boolean;
  v_lift boolean;
begin
  v_newer := p_expires is not null and (cur.expires_at is null or p_expires > cur.expires_at);
  v_hits := p_refund and (p_whole or p_expires is null or cur.expires_at is null or p_expires >= cur.expires_at
                          or p_transaction is not distinct from cur.last_transaction_id);
  v_lift := not p_refund and v_newer and cur.revoked_at is not null
            and p_transaction is distinct from cur.revoked_transaction_id
            and p_expires > coalesce(cur.revoked_until, '-infinity'::timestamptz);
  update public.apple_transactions
     set product_id             = case when v_newer then p_product else product_id end,
         tier                   = case when v_newer then p_tier else tier end,
         last_transaction_id    = case when v_newer then p_transaction else last_transaction_id end,
         purchased_at           = coalesce(purchased_at, p_purchased),
         expires_at             = case when v_newer then p_expires else expires_at end,
         revoked_at             = case when v_hits then coalesce(revoked_at, p_revoked, now()) when v_lift then null else revoked_at end,
         revoked_transaction_id = case when v_hits then p_transaction when v_lift then null else revoked_transaction_id end,
         revoked_until          = case when v_hits then p_expires when v_lift then null else revoked_until end,
         updated_at             = now()
   where original_transaction_id = cur.original_transaction_id;
end $$;

create or replace function public.recompute_entitlement(p_user uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare
  cur public.entitlements%rowtype;
  had_row boolean;
  live_life boolean;
  live_until timestamptz;
  refunded_until timestamptz;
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
         max(case when t.tier = 'lifetime' and t.environment = 'Production' then t.revoked_at
                  when v.ends is not null then least(t.revoked_at, v.ends) end) filter (where t.revoked_at is not null)
    into live_life, live_until, refunded_until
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

create or replace function public.apple_claim(p_user uuid, p_original text, p_transaction text, p_product text, p_tier text,
                                              p_environment text, p_purchased timestamptz, p_expires timestamptz, p_revoked timestamptz)
returns text
language plpgsql security definer set search_path = '' as $$
declare
  cur public.apple_transactions%rowtype;
begin
  if p_user is null or p_original is null then
    raise exception 'user and original transaction required' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('apple:' || p_original, 0));
  select * into cur from public.apple_transactions where original_transaction_id = p_original for update;
  if not found then
    insert into public.apple_transactions (original_transaction_id, user_id, product_id, tier, environment, last_transaction_id,
                                           purchased_at, expires_at, revoked_at, revoked_transaction_id, revoked_until)
    values (p_original, p_user, p_product, p_tier, p_environment, p_transaction, p_purchased, p_expires, p_revoked,
            case when p_revoked is not null then p_transaction end, case when p_revoked is not null then p_expires end);
  elsif cur.user_id <> p_user then
    return 'other_account';
  elsif cur.environment = p_environment then
    perform public.apple_update_transaction(cur, p_transaction, p_product, p_tier, p_purchased, p_expires,
                                            p_revoked is not null, p_revoked, false);
  end if;
  perform public.recompute_entitlement(p_user);
  return 'ok';
end $$;

create or replace function public.apple_notice(p_uuid text, p_kind text, p_subtype text, p_original text, p_transaction text,
                                               p_product text, p_tier text, p_environment text, p_expires timestamptz,
                                               p_revoked timestamptz, p_token uuid, p_price_cents integer, p_currency text)
returns text
language plpgsql security definer set search_path = '' as $$
declare
  cur public.apple_transactions%rowtype;
  v_owner uuid;
  v_first_revoked timestamptz;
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
        perform public.apple_update_transaction(cur, p_transaction, p_product, p_tier, null, p_expires,
                                                true, p_revoked, p_kind = 'REVOKE');
      elsif p_kind = 'REFUND_REVERSED' then
        update public.apple_transactions
           set revoked_at = null, revoked_transaction_id = null, revoked_until = null, updated_at = now()
         where original_transaction_id = p_original
           and revoked_at is not null
           and revoked_transaction_id is not distinct from p_transaction;
      elsif p_kind in ('EXPIRED', 'GRACE_PERIOD_EXPIRED') then
        update public.apple_transactions
           set expires_at = p_expires, updated_at = now()
         where original_transaction_id = p_original
           and (last_transaction_id is null or last_transaction_id = p_transaction);
      else
        perform public.apple_update_transaction(cur, p_transaction, p_product, p_tier, null, p_expires,
                                                p_revoked is not null, p_revoked, false);
      end if;
    end if;
  elsif p_token is not null and exists (select 1 from auth.users u where u.id = p_token) then
    v_owner := p_token;
    v_first_revoked := case when p_kind in ('REFUND', 'REVOKE') then coalesce(p_revoked, now())
                            when p_kind = 'REFUND_REVERSED' then null
                            else p_revoked end;
    insert into public.apple_transactions (original_transaction_id, user_id, product_id, tier, environment,
                                           last_transaction_id, expires_at, revoked_at, revoked_transaction_id, revoked_until)
    values (p_original, p_token, p_product, p_tier, p_environment, p_transaction, p_expires, v_first_revoked,
            case when v_first_revoked is not null then p_transaction end,
            case when v_first_revoked is not null then p_expires end);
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

revoke execute on function public.apple_update_transaction(public.apple_transactions, text, text, text, timestamptz, timestamptz,
                                                            boolean, timestamptz, boolean)
  from public, anon, authenticated;
