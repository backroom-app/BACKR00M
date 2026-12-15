alter table public.listening_now
  add column position_s  double precision not null default 0 check (position_s between 0 and 86400),
  add column duration_s  double precision check (duration_s is null or duration_s between 1 and 86400),
  add column playing     boolean not null default true,
  add column ended       boolean not null default false,
  add column updated_at  timestamptz not null default now(),
  add constraint listening_now_position_in_song check (duration_s is null or position_s <= duration_s + 5);
create function social_private.stamp_listening() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  new.updated_at := clock_timestamp();
  return new;
end $$;
revoke execute on function social_private.stamp_listening() from public, anon, authenticated;
create trigger listening_now_stamp before insert or update on public.listening_now
  for each row execute function social_private.stamp_listening();
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (select 1 from pg_publication_tables where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'listening_now') then
    alter publication supabase_realtime add table public.listening_now;
  end if;
end $$;
