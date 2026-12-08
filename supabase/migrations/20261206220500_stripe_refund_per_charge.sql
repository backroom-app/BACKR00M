create function public.record_charge_refund(p_charge text, p_refunded_cents integer, p_at timestamptz) returns void
language sql security definer set search_path = '' as $$
  insert into public.payments (source, external_id, kind, gross_cents, fee_cents, paid_at)
  values ('stripe', 'refund:' || p_charge, 'refund', -p_refunded_cents, 0, p_at)
  on conflict (external_id) do update
    set gross_cents = least(public.payments.gross_cents, excluded.gross_cents),
        paid_at     = greatest(public.payments.paid_at, excluded.paid_at)
$$;
revoke execute on function public.record_charge_refund(text, integer, timestamptz) from public, anon, authenticated;
grant execute on function public.record_charge_refund(text, integer, timestamptz) to service_role;
