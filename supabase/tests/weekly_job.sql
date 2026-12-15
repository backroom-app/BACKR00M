do $$
declare
  j record;
  first_secret text;
  secret text;
  req record;
  fn text;
  passed text[] := '{}';
begin
  select * into j from cron.job where jobname = 'weekly-recap';
  if j is null or j.schedule <> '0 20 * * 0' or j.command <> 'select public.run_weekly_job()' then
    raise exception 'FAIL: the weekly job is not scheduled for Sundays 20:00 UTC running run_weekly_job: %', j;
  end if;
  if (select count(*) from cron.job where command like '%run_weekly%') <> 1 then
    raise exception 'FAIL: the weekly job is scheduled more than once';
  end if;
  passed := array_append(passed, 'the weekly job is scheduled once, Sundays 20:00 UTC, like the Worker''s cron'::text);

  select decrypted_secret into first_secret from vault.decrypted_secrets where name = 'purge_secret';
  if first_secret is null or first_secret !~ '^[0-9a-f]{64}$' then
    raise exception 'FAIL: the purge secret is not 32 random bytes in hex: %', length(first_secret);
  end if;
  perform public.ensure_purge_secret();
  perform public.ensure_purge_secret();
  select decrypted_secret into secret from vault.decrypted_secrets where name = 'purge_secret';
  if (select count(*) from vault.secrets where name = 'purge_secret') <> 1 or secret <> first_secret then
    raise exception 'FAIL: making the purge secret again adds or changes one';
  end if;
  passed := array_append(passed, 'the purge secret is made in the database once and never replaced'::text);

  if not public.purge_secret_ok(secret) then raise exception 'FAIL: the vault''s own secret is refused'; end if;
  if public.purge_secret_ok(secret || 'x') or public.purge_secret_ok(upper(secret)) or public.purge_secret_ok('')
     or public.purge_secret_ok(null) or public.purge_secret_ok(left(secret, 63)) then
    raise exception 'FAIL: a wrong, empty or missing bearer passes purge_secret_ok';
  end if;
  passed := array_append(passed, 'purge_secret_ok accepts only the vault''s secret'::text);

  foreach fn in array array['public.purge_secret_ok(text)', 'public.run_weekly_job()', 'public.ensure_purge_secret()'] loop
    if has_function_privilege('anon', fn, 'EXECUTE') or has_function_privilege('authenticated', fn, 'EXECUTE') then
      raise exception 'FAIL: anon or signed-in users can call %', fn;
    end if;
  end loop;
  if not has_function_privilege('service_role', 'public.purge_secret_ok(text)', 'EXECUTE') then
    raise exception 'FAIL: the Edge Function (service role) cannot ask purge_secret_ok';
  end if;
  if has_function_privilege('service_role', 'public.run_weekly_job()', 'EXECUTE')
     or has_function_privilege('service_role', 'public.ensure_purge_secret()', 'EXECUTE') then
    raise exception 'FAIL: the service role can run the weekly job or remake the secret';
  end if;
  passed := array_append(passed, 'only the service role may ask purge_secret_ok; nobody outside the database runs the job'::text);

  delete from net.http_request_queue;
  if public.run_weekly_job() is null then raise exception 'FAIL: the weekly job reports no recap count'; end if;
  select * into req from net.http_request_queue;
  if (select count(*) from net.http_request_queue) <> 1 or req.method <> 'POST'
     or req.url <> 'https://vijczwrpucywnpjxfoex.supabase.co/functions/v1/purge-removed'
     or req.headers->>'Authorization' <> 'Bearer ' || secret then
    raise exception 'FAIL: the weekly job does not POST purge-removed once with the vault''s bearer: %', req;
  end if;
  if exists (select 1 from net.http_request_queue where url like '%send-push%') then
    raise exception 'FAIL: the weekly job calls send-push (no Apple account yet)';
  end if;
  passed := array_append(passed, 'the weekly job makes the recaps, then POSTs purge-removed with the vault''s bearer'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
