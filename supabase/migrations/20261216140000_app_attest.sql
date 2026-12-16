-- App Attest (Dec 16, claude/r6-attest-pro). Edge Functions check that a request comes from
-- the real app on a real iPhone. Only the service role (Edge Functions) reads or writes these.
-- Test: supabase/tests/app_attest.sql.

create table public.app_attest_keys (
  key_id       text primary key check (key_id ~ '^[A-Za-z0-9+/]{43}=$'),
  public_key   bytea not null check (length(public_key) = 65),
  app_id       text not null check (length(app_id) between 3 and 200),
  environment  text not null check (environment in ('production', 'development')),
  counter      bigint not null default 0 check (counter >= 0),
  user_id      uuid references auth.users on delete set null,
  receipt      bytea check (receipt is null or length(receipt) <= 16384),
  created_at   timestamptz not null default now(),
  last_used_at timestamptz
);
create index app_attest_keys_user_idx on public.app_attest_keys (user_id);
alter table public.app_attest_keys enable row level security;
revoke all on public.app_attest_keys from public, anon, authenticated;

create table public.app_attest_challenges (
  challenge_hash text primary key check (challenge_hash ~ '^[0-9a-f]{64}$'),
  user_id        uuid not null references auth.users on delete cascade,
  purpose        text not null check (purpose in ('attest', 'assert')),
  expires_at     timestamptz not null
);
create index app_attest_challenges_user_idx on public.app_attest_challenges (user_id, expires_at);
alter table public.app_attest_challenges enable row level security;
revoke all on public.app_attest_challenges from public, anon, authenticated;

create function public.app_attest_challenges_new(p_user uuid, p_purpose text, p_hashes text[]) returns integer
language plpgsql security definer set search_path = '' as $$
declare
  live integer;
  wanted integer := coalesce(cardinality(p_hashes), 0);
begin
  if p_user is null or p_purpose not in ('attest', 'assert') or wanted not between 1 and 8 then
    raise exception 'bad challenge request' using errcode = '22023';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('app_attest:' || p_user::text, 0));
  delete from public.app_attest_challenges where user_id = p_user and expires_at <= now();
  select count(*) into live from public.app_attest_challenges where user_id = p_user;
  if live + wanted > 40 then
    raise exception 'too many challenges' using errcode = 'P0001';
  end if;
  insert into public.app_attest_challenges (challenge_hash, user_id, purpose, expires_at)
    select h, p_user, p_purpose, now() + interval '10 minutes' from unnest(p_hashes) h;
  return wanted;
end
$$;

create function public.app_attest_take_challenge(p_hash text, p_purpose text) returns boolean
language sql security definer set search_path = '' as $$
  with taken as (
    delete from public.app_attest_challenges
     where challenge_hash = p_hash and purpose = p_purpose
     returning expires_at
  )
  select coalesce((select expires_at > now() from taken), false)
$$;

create function public.app_attest_register(p_key_id text, p_public_key bytea, p_app_id text, p_environment text,
                                           p_receipt bytea, p_user uuid, p_challenge_hash text) returns text
language plpgsql security definer set search_path = '' as $$
declare
  have public.app_attest_keys;
begin
  if not public.app_attest_take_challenge(p_challenge_hash, 'attest') then
    return 'no_challenge';
  end if;
  select * into have from public.app_attest_keys where key_id = p_key_id;
  if found then
    if have.public_key <> p_public_key or have.app_id <> p_app_id then
      return 'mismatch';
    end if;
    update public.app_attest_keys set user_id = coalesce(p_user, user_id) where key_id = p_key_id;
    return 'ok';
  end if;
  insert into public.app_attest_keys (key_id, public_key, app_id, environment, receipt, user_id)
  values (p_key_id, p_public_key, p_app_id, p_environment, p_receipt, p_user);
  return 'ok';
end
$$;

create function public.app_attest_key(p_key_id text)
returns table (public_key bytea, app_id text, environment text, counter bigint)
language sql security definer set search_path = '' stable as $$
  select k.public_key, k.app_id, k.environment, k.counter from public.app_attest_keys k where k.key_id = p_key_id
$$;

create function public.app_attest_use(p_key_id text, p_counter bigint, p_challenge_hash text) returns text
language plpgsql security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.app_attest_keys where key_id = p_key_id) then
    return 'unknown_key';
  end if;
  if not public.app_attest_take_challenge(p_challenge_hash, 'assert') then
    return 'no_challenge';
  end if;
  update public.app_attest_keys set counter = p_counter, last_used_at = now()
   where key_id = p_key_id and counter < p_counter;
  if not found then
    return 'replayed';
  end if;
  return 'ok';
end
$$;

revoke execute on function public.app_attest_challenges_new(uuid, text, text[]), public.app_attest_take_challenge(text, text),
  public.app_attest_register(text, bytea, text, text, bytea, uuid, text), public.app_attest_key(text),
  public.app_attest_use(text, bigint, text) from public, anon, authenticated;
grant execute on function public.app_attest_challenges_new(uuid, text, text[]), public.app_attest_take_challenge(text, text),
  public.app_attest_register(text, bytea, text, text, bytea, uuid, text), public.app_attest_key(text),
  public.app_attest_use(text, bigint, text) to service_role;
grant select, insert, update, delete on public.app_attest_keys, public.app_attest_challenges to service_role;
