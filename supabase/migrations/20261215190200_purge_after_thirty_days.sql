create or replace function public.r2_purge_due(p_limit int) returns setof text
language plpgsql security definer set search_path = '' as $$
begin
  delete from public.r2_purge q
   where exists (select 1 from public.tracks t where t.r2_key = q.key and t.removed_at is null);
  return query
    select q.key from public.r2_purge q
     where q.queued_at <= now() - interval '30 days'
     order by q.queued_at, q.key
     limit greatest(1, least(coalesce(p_limit, 500), 1000));
end $$;

revoke execute on function public.r2_purge_due(int) from public, anon, authenticated;
grant execute on function public.r2_purge_due(int) to service_role;
