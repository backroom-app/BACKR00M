create or replace function public.storage_limit(p_user uuid) returns bigint
language sql security definer set search_path = '' stable as $$
  select greatest(
      case
        when e.revoked_at is null and e.plan = 'lifetime' then coalesce(e.storage_bytes, 75::bigint * 1073741824)
        when e.revoked_at is null and e.plan = 'pro' and e.pro_until > now() then coalesce(e.storage_bytes, 50::bigint * 1073741824)
        when u.email_confirmed_at is not null and not coalesce(u.is_anonymous, false) then 1073741824::bigint
        else 0::bigint
      end,
      case when e.revoked_at is null then
        (select case when bool_or(t.tier = 'lifetime') then 75::bigint * 1073741824
                     when max(t.expires_at) > now() then 50::bigint * 1073741824
                     else 0::bigint end
           from public.apple_transactions t
          where t.user_id = p.id and t.environment = 'Production' and t.revoked_at is null)
      end)
    from (select p_user as id) p
    left join public.entitlements e on e.user_id = p.id
    left join auth.users u on u.id = p.id
$$;

revoke execute on function public.storage_limit(uuid) from public, anon, authenticated;
grant execute on function public.storage_limit(uuid) to service_role;
