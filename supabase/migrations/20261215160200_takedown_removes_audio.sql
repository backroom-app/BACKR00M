create table public.r2_purge (
  key       text primary key check (length(key) between 1 and 512),
  queued_at timestamptz not null default now()
);
alter table public.r2_purge enable row level security;
revoke all on public.r2_purge from public, anon, authenticated;

create or replace function public.takedown_track(p_track uuid, p_reason text) returns void
language sql security definer set search_path = '' as $$
  update public.tracks set removed_at = now(), removed_reason = p_reason where id = p_track;
  update public.reports set status = 'removed' where track_id = p_track and status = 'open';
  insert into public.r2_purge (key) select t.r2_key from public.tracks t where t.id = p_track and t.removed_at is not null
    on conflict (key) do nothing;
$$;
revoke execute on function public.takedown_track(uuid, text) from public, anon, authenticated;

insert into public.r2_purge (key) select t.r2_key from public.tracks t where t.removed_at is not null
  on conflict (key) do nothing;

create function public.r2_purge_due(p_limit int) returns setof text
language plpgsql security definer set search_path = '' as $$
begin
  delete from public.r2_purge q
   where exists (select 1 from public.tracks t where t.r2_key = q.key and t.removed_at is null);
  return query
    select q.key from public.r2_purge q
     order by q.queued_at, q.key
     limit greatest(1, least(coalesce(p_limit, 500), 1000));
end $$;

create function public.r2_purge_done(p_keys text[]) returns int
language sql security definer set search_path = '' as $$
  with gone as (delete from public.r2_purge where key = any(coalesce(p_keys, '{}')) returning 1)
  select count(*)::int from gone;
$$;

revoke execute on function public.r2_purge_due(int), public.r2_purge_done(text[]) from public, anon, authenticated;
grant execute on function public.r2_purge_due(int), public.r2_purge_done(text[]) to service_role;
