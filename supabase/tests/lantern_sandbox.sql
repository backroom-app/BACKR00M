do $$
declare
  sa uuid := gen_random_uuid();
  sb uuid := gen_random_uuid();
  res text;
  st record;
  passed text[] := '{}';
begin
  insert into auth.users (id, email, aud, role)
    select x, x || '@rules.invalid', 'authenticated', 'authenticated' from unnest(array[sa, sb]) x;

  execute 'set local role service_role';
  res := public.apple_claim(sa, 'o-sa1', 't-sa1', 'backroom.lantern.month', 'pro', 'Sandbox', now() - interval '6 days', now() + interval '1 day', null);
  select * into st from public.lantern_state(sa);
  if st.tier <> 'pro' or st.until <> now() + interval '1 day' then raise exception 'FAIL: a sandbox monthly reads %', row_to_json(st); end if;
  res := public.apple_claim(sa, 'o-sa2', 't-sa2', 'backroom.lantern.keep', 'lifetime', 'Sandbox', now(), null, null);
  res := public.apple_claim(sa, 'o-sa3', 't-sa3', 'backroom.lantern.year', 'pro', 'Sandbox', now(), now() + interval '1 day', null);
  select * into st from public.lantern_state(sa);
  if st.tier <> 'pro' or st.until <> now() + interval '1 day' then
    raise exception 'FAIL: more sandbox purchases (new Apple ids) stretched the 7 days: %', row_to_json(st);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'one account gets at most 7 days of sandbox time in total, however many sandbox purchases it claims'::text);

  execute 'set local role service_role';
  res := public.apple_claim(sb, 'o-sb1', 't-sb1', 'backroom.lantern.keep', 'lifetime', 'Sandbox', now(), null, null);
  res := public.apple_claim(sb, 'o-sb0', 't-sb0', 'backroom.lantern.month', 'pro', 'Sandbox', now() - interval '8 days', now() + interval '1 day', null);
  select * into st from public.lantern_state(sb);
  if st.tier <> 'free' then raise exception 'FAIL: the 7 sandbox days did not start at the earliest sandbox purchase: %', row_to_json(st); end if;
  res := public.apple_claim(sb, 'o-sb2', 't-sb2', 'backroom.lantern.month', 'pro', 'Production', now(), now() + interval '30 days', null);
  select * into st from public.lantern_state(sb);
  if st.tier <> 'pro' or st.until <> now() + interval '30 days' then
    raise exception 'FAIL: a real purchase was cut by earlier sandbox use: %', row_to_json(st);
  end if;
  execute 'reset role';
  passed := array_append(passed, 'the 7 days start at the earliest sandbox purchase, and a real purchase is never cut by them'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
