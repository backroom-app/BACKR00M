create or replace function public.my_storage() returns table (used_bytes bigint, limit_bytes bigint)
language sql security definer set search_path = '' stable as $$
  select public.user_bytes(auth.uid()), public.storage_limit(auth.uid())
  where auth.uid() is not null
$$;

revoke execute on function public.my_storage() from public, anon;
grant execute on function public.my_storage() to authenticated;
