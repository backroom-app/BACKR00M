create table social_private.friend_codes (
  user_id     uuid primary key references auth.users on delete cascade,
  code        text not null unique check (code ~ '^[0-9a-f]{32}$'),
  created_at  timestamptz not null default now()
);

create table social_private.friend_code_uses (
  user_id  uuid not null references auth.users on delete cascade,
  kind     text not null check (kind in ('lookup', 'reset')),
  at       timestamptz not null default now()
);
create index friend_code_uses_user_time on social_private.friend_code_uses (user_id, kind, at);

alter table social_private.friend_codes     enable row level security;
alter table social_private.friend_code_uses enable row level security;
revoke all on social_private.friend_codes, social_private.friend_code_uses from public, anon, authenticated;

create function social_private.new_friend_code() returns text
language sql volatile set search_path = '' as $$
  select replace(gen_random_uuid()::text, '-', '')
$$;

create function social_private.friend_code_limit(u uuid, k text, most int, window_length interval) returns void
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from social_private.friend_code_uses
      where user_id = u and kind = k and at > now() - window_length) >= most then
    raise exception 'too many friend code %s, try again later', k using errcode = 'check_violation';
  end if;
  delete from social_private.friend_code_uses where user_id = u and at < now() - interval '2 days';
  insert into social_private.friend_code_uses (user_id, kind) values (u, k);
end $$;

create function public.my_friend_code() returns text
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  found text;
begin
  if me is null then raise exception 'sign in first' using errcode = 'insufficient_privilege'; end if;
  select code into found from social_private.friend_codes where user_id = me;
  if found is null then
    insert into social_private.friend_codes (user_id, code)
      values (me, social_private.new_friend_code())
      on conflict (user_id) do nothing;
    select code into found from social_private.friend_codes where user_id = me;
  end if;
  return found;
end $$;

create function public.reset_friend_code() returns text
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  fresh text := social_private.new_friend_code();
begin
  if me is null then raise exception 'sign in first' using errcode = 'insufficient_privilege'; end if;
  perform social_private.friend_code_limit(me, 'reset', 10, interval '24 hours');
  insert into social_private.friend_codes (user_id, code) values (me, fresh)
    on conflict (user_id) do update set code = excluded.code, created_at = now();
  return fresh;
end $$;

create function public.friend_code_lookup(p_code text)
returns table (id uuid, handle text, display_name text, profile_song jsonb, favorites jsonb)
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  owner uuid;
begin
  if me is null then raise exception 'sign in first' using errcode = 'insufficient_privilege'; end if;
  perform social_private.friend_code_limit(me, 'lookup', 30, interval '1 hour');
  select c.user_id into owner from social_private.friend_codes c where c.code = lower(btrim(p_code));
  if owner is null or owner = me or social_private.is_blocked(owner, me) then return; end if;
  return query select p.id, p.handle, p.display_name, p.profile_song, p.favorites
               from public.profiles p where p.id = owner;
end $$;

revoke execute on function social_private.new_friend_code(),
  social_private.friend_code_limit(uuid, text, int, interval) from public, anon, authenticated;
revoke execute on function public.my_friend_code(), public.reset_friend_code(),
  public.friend_code_lookup(text) from public, anon;
grant execute on function public.my_friend_code(), public.reset_friend_code(),
  public.friend_code_lookup(text) to authenticated;
