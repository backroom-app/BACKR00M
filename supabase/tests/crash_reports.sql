do $$
declare
  passed text[] := '{}';
  good jsonb := '{"kind":"crash","appVersion":"1.4","appBuild":"212","osVersion":"iOS 26.1 (23B85)","device":"iPhone17","arch":"arm64e","exceptionType":1,"exceptionCode":0,"signal":11,"termination":"Namespace SIGNAL, Code 11 Segmentation fault: <n>","frames":[{"image":"Backroom","offset":81234},{"image":"libswiftCore.dylib"},{"image":"UIKitCore"}]}';
  bad jsonb;
  col text;
  n int;
  r record;
begin
  for col in select a.attname from pg_attribute a
              where a.attrelid = 'public.crash_reports'::regclass and a.attnum > 0 and not a.attisdropped loop
    if col ~* '(user|account|owner|device_id|ip|email|handle|token|vendor|install)' and col <> 'device' then
      raise exception 'FAIL: crash_reports has a column that could name a person: %', col;
    end if;
  end loop;
  if exists (select 1 from pg_attribute where attrelid = 'public.crash_reports'::regclass and attname = 'received_on'
              and atttypid <> 'date'::regtype) then
    raise exception 'FAIL: crash reports keep a time finer than the day';
  end if;
  passed := array_append(passed, 'crash_reports has no column for a person, device id or address, and keeps only the day'::text);

  perform set_config('request.jwt.claims', '{"role":"anon"}', true);
  execute 'set local role anon';
  if not public.submit_crash_report(good) then raise exception 'FAIL: a clean report from a signed-out phone is refused'; end if;
  if not public.submit_crash_report(good || '{"kind":"hang","hangMs":2400,"signal":null,"exceptionType":null}') then
    raise exception 'FAIL: a hang report is refused';
  end if;
  begin
    perform count(*) from public.crash_reports;
    raise exception 'FAIL: anon can read crash reports';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.crash_reports (kind, app_version, app_build, os_version, device, frames)
      values ('crash', '1', '1', 'iOS 26', 'iPhone17', '[]');
    raise exception 'FAIL: anon can insert into crash_reports directly';
  exception when insufficient_privilege then null;
  end;
  begin
    perform public.expire_crash_reports();
    raise exception 'FAIL: anon can run the expiry';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  perform set_config('request.jwt.claims', '{"role":"authenticated","sub":"' || gen_random_uuid() || '"}', true);
  execute 'set local role authenticated';
  begin
    perform count(*) from public.crash_reports;
    raise exception 'FAIL: a signed-in user can read crash reports';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  if (select count(*) from public.crash_reports) <> 2 then raise exception 'FAIL: the two reports were not kept'; end if;
  passed := array_append(passed, 'anyone may send a report through submit_crash_report; nobody but the server reads one'::text);

  foreach bad in array array[
    good || '{"userId":"abc"}',
    good || '{"termination":"crashed reading /var/mobile/Containers/Data/Application/x/Documents/song.mp3"}',
    good || '{"termination":"user 1B4E28BA-2FA1-11D2-883F-0016D3CCA427 crashed"}',
    good || '{"termination":"mail someone@example.com"}',
    good || '{"termination":"GET https://joinbackroom.app/s/1?token=x"}',
    good || '{"termination":"peer 192.168.1.20 dropped"}',
    good || '{"termination":"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9abcdef"}',
    good || '{"frames":[{"image":"Backroom","offset":1,"address":4294967296}]}',
    good || '{"frames":[{"image":"/private/var/containers/Bundle/Backroom"}]}',
    good || '{"frames":[{"image":"Backroom","offset":-4}]}',
    good || jsonb_build_object('frames', (select jsonb_agg('{"image":"UIKitCore"}'::jsonb) from generate_series(1, 65))),
    good || jsonb_build_object('termination', repeat('a ', 200)),
    good || '{"device":"iPhone17,2"}',
    good || '{"kind":"other"}',
    good || '{"appVersion":"1.4 for Maya"}',
    good || jsonb_build_object('exceptionName', repeat('x', 20000))
  ] loop
    begin
      perform public.submit_crash_report(bad);
      raise exception 'FAIL: a report the server should refuse was taken: %', left(bad::text, 160);
    exception when invalid_parameter_value then null;
    end;
  end loop;
  if (select count(*) from public.crash_reports) <> 2 then raise exception 'FAIL: a refused report left a row'; end if;
  passed := array_append(passed, 'a report with an unknown field, a path, a UUID, an email, an address, a token, a full model id or too much size is refused'::text);

  delete from public.crash_report_intake;
  insert into public.crash_report_intake (hour, taken) values (date_trunc('hour', now()), 500);
  if public.submit_crash_report(good) then raise exception 'FAIL: the hourly cap of 500 reports is not kept'; end if;
  if (select count(*) from public.crash_reports) <> 2 then raise exception 'FAIL: a report past the cap was kept'; end if;
  insert into public.crash_report_intake (hour, taken) values (date_trunc('hour', now()) - interval '3 days', 9);
  delete from public.crash_report_intake where hour = date_trunc('hour', now());
  if not public.submit_crash_report(good) then raise exception 'FAIL: a new hour does not take reports again'; end if;
  if exists (select 1 from public.crash_report_intake where hour < now() - interval '1 day') then
    raise exception 'FAIL: old intake counts are kept';
  end if;
  passed := array_append(passed, 'at most 500 reports an hour are kept, counted without any caller id'::text);

  update public.crash_reports set received_on = (now() at time zone 'utc')::date - 91 where id = (select min(id) from public.crash_reports);
  update public.crash_reports set received_on = (now() at time zone 'utc')::date - 90
   where id = (select min(id) from public.crash_reports where received_on > (now() at time zone 'utc')::date - 90);
  n := public.expire_crash_reports();
  if n <> 1 or (select count(*) from public.crash_reports) <> 2 then
    raise exception 'FAIL: expiry did not delete exactly the report older than 90 days (deleted %)', n;
  end if;
  select * into r from cron.job where jobname = 'crash-reports-expire';
  if r is null or r.command <> 'select public.expire_crash_reports()' or r.schedule <> '17 3 * * *' then
    raise exception 'FAIL: crash report expiry is not scheduled daily: %', r;
  end if;
  passed := array_append(passed, 'reports are deleted after 90 days by a daily job'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
