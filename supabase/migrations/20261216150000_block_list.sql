alter table public.blocks add constraint blocks_not_self check (blocker <> blocked);

create function public.blocked_people()
returns table (id uuid, handle text, display_name text, avatar_path text, blocked_at timestamptz)
language sql stable security definer set search_path = '' as $$
  select b.blocked, p.handle, p.display_name, p.avatar_path, b.created_at
    from public.blocks b
    left join public.profiles p on p.id = b.blocked
   where b.blocker = (select auth.uid())
   order by b.created_at desc
$$;

revoke execute on function public.blocked_people() from public, anon;
grant execute on function public.blocked_people() to authenticated;
