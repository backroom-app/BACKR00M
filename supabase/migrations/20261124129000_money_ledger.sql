create table public.payments (
  id uuid primary key default gen_random_uuid(),
  paid_at timestamptz not null default now(),
  source text not null check (source in ('stripe','apple')),
  external_id text unique,
  kind text not null check (kind in ('monthly','yearly','lifetime','refund')),
  gross_cents integer not null,
  fee_cents integer not null default 0
);
create table public.expenses (
  id uuid primary key default gen_random_uuid(),
  spent_on date not null default current_date,
  category text not null check (category in ('ads','storage','email','database','domain','other')),
  amount_cents integer not null,
  note text
);
alter table public.payments enable row level security;
alter table public.expenses enable row level security;
revoke all on public.payments, public.expenses from anon, authenticated;
