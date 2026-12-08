do $$
declare
  p uuid := gen_random_uuid();
  o uuid := gen_random_uuid();
  n int;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role)
    select x, x || '@rules.invalid', 'authenticated', 'authenticated' from unnest(array[p, o]) x;
  insert into public.lantern_devices (user_id, device, first_seen, last_seen)
    select p, lpad(i::text, 64, '0'), now() - interval '100 days', now() - interval '1 day' from generate_series(1, 5) i;
  insert into public.lantern_devices (user_id, device, first_seen, last_seen) values
    (p, lpad('45', 64, '0'), now() - interval '100 days', now() - interval '45 days'),
    (p, lpad('61', 64, '0'), now() - interval '100 days', now() - interval '61 days'),
    (o, lpad('90', 64, '0'), now() - interval '100 days', now() - interval '90 days');

  execute 'set local role service_role';
  if not public.lantern_device(p, lpad('1', 64, '0')) then raise exception 'FAIL: a known device was refused'; end if;
  execute 'reset role';
  if exists (select 1 from public.lantern_devices where user_id = p and device = lpad('61', 64, '0')) then
    raise exception 'FAIL: a device not seen for 61 days was kept';
  end if;
  if not exists (select 1 from public.lantern_devices where user_id = p and device = lpad('45', 64, '0')) then
    raise exception 'FAIL: a device seen 45 days ago was removed';
  end if;
  if not exists (select 1 from public.lantern_devices where user_id = o) then
    raise exception 'FAIL: one user''s ask removed another user''s devices';
  end if;
  passed := array_append(passed, 'an ask removes the asker''s devices not seen for 60 days, and only those'::text);

  execute 'set local role service_role';
  if public.lantern_device(p, lpad('6', 64, '0')) then raise exception 'FAIL: a sixth device was let in after the cleanup'; end if;
  if public.lantern_device(p, lpad('45', 64, '0')) then raise exception 'FAIL: a device quiet for 45 days came back past the cap of 5'; end if;
  begin
    perform public.lantern_device(p, lpad('1', 64, '0'));
    raise exception 'FAIL: one device asked twice within 30 seconds after the cleanup';
  exception when sqlstate 'P0001' then
    if sqlerrm <> 'too soon' then raise; end if;
  end;
  execute 'reset role';
  select count(*) into n from public.lantern_devices where user_id = p;
  if n <> 6 then raise exception 'FAIL: % devices kept for one user, expected the 5 seen lately and the one seen 45 days ago', n; end if;
  passed := array_append(passed, 'the cap of 5 and the 30-second rule hold after the cleanup'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
