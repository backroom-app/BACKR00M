create table public.entitlements (
  user_id uuid primary key references auth.users(id) on delete cascade,
  plan text not null default 'free' check (plan in ('free','pro','lifetime')),
  pro_until timestamptz,
  updated_at timestamptz not null default now()
);
alter table public.entitlements enable row level security;
create policy entitlements_read_own on public.entitlements for select to authenticated using (user_id = auth.uid());
revoke all on public.entitlements from anon, authenticated;
grant select on public.entitlements to authenticated;

create function public.storage_limit(p_user uuid) returns bigint
language sql security definer set search_path = public stable as $$
  select coalesce(
    (select case
        when plan = 'lifetime' then 75::bigint * 1073741824
        when plan = 'pro' and pro_until > now() then 50::bigint * 1073741824
        else 1073741824::bigint
      end
     from public.entitlements where user_id = p_user),
    1073741824::bigint)
$$;
revoke execute on function public.storage_limit(uuid) from public, anon, authenticated;
grant execute on function public.storage_limit(uuid) to service_role;
