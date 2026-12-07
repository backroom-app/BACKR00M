create or replace function public.lantern_state(p_user uuid) returns table (tier text, until timestamptz, sandbox boolean)
language sql security definer set search_path = '' stable as $$
  select case when x.life then 'lifetime' when x.paid_end is not null or x.sandbox_end is not null then 'pro' else 'free' end,
         case when x.life then null when x.on_sandbox then x.sandbox_end else x.paid_end end,
         x.on_sandbox
    from (select y.life, y.paid_end, y.sandbox_end,
                 not y.life and y.sandbox_end is not null
                   and (y.paid_end is null or y.sandbox_end >= y.paid_end + interval '3 days') as on_sandbox
            from (select coalesce(e.revoked_at is null and e.plan = 'lifetime', false) as life,
                         case when e.revoked_at is null and e.plan = 'pro' and e.pro_until > now() then e.pro_until end as paid_end,
                         case when e.sandbox_until > now() then e.sandbox_until end as sandbox_end
                    from (select p_user as id) u
                    left join public.entitlements e on e.user_id = u.id) y) x
$$;

revoke execute on function public.lantern_state(uuid) from public, anon, authenticated;
grant execute on function public.lantern_state(uuid) to service_role;
