do $$ begin
  if not exists (select 1 from pg_namespace where nspname = 'cron')
     and exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    create extension if not exists pg_cron;
  end if;
  if not exists (select 1 from pg_namespace where nspname = 'net')
     and exists (select 1 from pg_available_extensions where name = 'pg_net') then
    create extension if not exists pg_net with schema extensions;
  end if;
end $$;

create or replace function public.ensure_purge_secret() returns void
language plpgsql security definer set search_path = '' as $$
begin
  if not exists (select 1 from vault.secrets where name = 'purge_secret') then
    perform vault.create_secret(encode(extensions.gen_random_bytes(32), 'hex'), 'purge_secret',
      'Bearer the weekly job sends to the purge-removed Edge Function; made in the database, never seen by anyone');
  end if;
end $$;
revoke execute on function public.ensure_purge_secret() from public, anon, authenticated, service_role;
select public.ensure_purge_secret();

create or replace function public.purge_secret_ok(p text) returns boolean
language sql stable security definer set search_path = '' as $$
  select coalesce(length(p) between 1 and 512, false)
     and exists (select 1 from vault.decrypted_secrets s where s.name = 'purge_secret' and s.decrypted_secret = p)
$$;
revoke execute on function public.purge_secret_ok(text) from public, anon, authenticated;
grant execute on function public.purge_secret_ok(text) to service_role;

create or replace function public.run_weekly_job() returns integer
language plpgsql security definer set search_path = '' as $$
declare
  made integer;
  secret text;
begin
  made := public.run_weekly_recap(date_trunc('hour', now()));
  select s.decrypted_secret into secret from vault.decrypted_secrets s where s.name = 'purge_secret';
  if secret is null then
    raise exception 'weekly job: purge_secret missing from the vault';
  end if;
  perform net.http_post(
    url := 'https://vijczwrpucywnpjxfoex.supabase.co/functions/v1/purge-removed',
    body := '{}'::jsonb,
    headers := jsonb_build_object('Authorization', 'Bearer ' || secret, 'Content-Type', 'application/json'),
    timeout_milliseconds := 60000
  );
  return made;
end $$;
revoke execute on function public.run_weekly_job() from public, anon, authenticated, service_role;

select cron.schedule('weekly-recap', '0 20 * * 0', 'select public.run_weekly_job()');
