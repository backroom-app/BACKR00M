do $$
declare
  n bigint;
  passed text[] := '{}';
begin
  execute 'set local role service_role';
  perform public.record_charge_refund('ch_test', 500, now());
  perform public.record_charge_refund('ch_test', 1000, now());
  perform public.record_charge_refund('ch_test', 500, now());
  execute 'reset role';
  select sum(gross_cents) into n from public.payments where external_id = 'refund:ch_test';
  if n <> -1000 then raise exception 'FAIL: two partial refunds of 5.00 recorded as %', n; end if;
  passed := array_append(passed, 'partial refunds count once, in any order'::text);

  execute 'set local role authenticated';
  begin
    perform public.record_charge_refund('ch_x', 1, now());
    raise exception 'FAIL: the app could write the money ledger';
  exception when insufficient_privilege then null;
  end;
  execute 'reset role';
  passed := array_append(passed, 'only the server records refunds'::text);

  raise exception 'ALL PASSED (rolled back, nothing kept): %', array_to_string(passed, '; ');
end $$;
