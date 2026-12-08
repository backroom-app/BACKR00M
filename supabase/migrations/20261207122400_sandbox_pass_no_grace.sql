drop function public.lantern_state(uuid);

create function public.lantern_state(p_user uuid) returns table (tier text, until timestamptz, sandbox boolean)
language sql security definer set search_path = '' stable as $$
  select case when x.life then 'lifetime' when x.paid_end is not null or x.sandbox_end is not null then 'pro' else 'free' end,
         case when x.life then null else greatest(x.paid_end, x.sandbox_end) end,
         not x.life and x.sandbox_end is not null and (x.paid_end is null or x.sandbox_end > x.paid_end)
    from (select coalesce(e.revoked_at is null and e.plan = 'lifetime', false) as life,
                 case when e.revoked_at is null and e.plan = 'pro' and e.pro_until > now() then e.pro_until end as paid_end,
                 case when e.sandbox_until > now() then e.sandbox_until end as sandbox_end
            from (select p_user as id) u
            left join public.entitlements e on e.user_id = u.id) x
$$;

revoke execute on function public.lantern_state(uuid) from public, anon, authenticated;
grant execute on function public.lantern_state(uuid) to service_role;
