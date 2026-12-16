create table public.pro_pass_songs (
  user_id     uuid not null references auth.users on delete cascade,
  work_key    text not null,
  comment_id  uuid references public.song_comments on delete set null,
  counted_at  timestamptz not null default now(),
  primary key (user_id, work_key)
);
create table public.pro_passes (
  user_id     uuid primary key references auth.users on delete cascade,
  granted_at  timestamptz not null default now(),
  ends_at     timestamptz not null
);
alter table public.pro_pass_songs enable row level security;
alter table public.pro_passes enable row level security;
revoke all on public.pro_pass_songs, public.pro_passes from public, anon, authenticated;
grant select on public.pro_pass_songs, public.pro_passes to authenticated;
create policy pro_pass_songs_own on public.pro_pass_songs for select to authenticated using (user_id = auth.uid());
create policy pro_passes_own on public.pro_passes for select to authenticated using (user_id = auth.uid());

create function social_private.comment_words(body text) returns text
language sql immutable set search_path = '' as $$
  select lower(regexp_replace(body, '[^[:alnum:]]+', '', 'g'))
$$;
revoke execute on function social_private.comment_words(text) from public, anon, authenticated;

create function social_private.count_comment_for_pass() returns trigger
language plpgsql security definer set search_path = '' as $$
declare
  words text := social_private.comment_words(new.body);
  songs int;
begin
  if exists (select 1 from public.pro_passes where user_id = new.author) then return null; end if;
  if exists (select 1 from public.pro_pass_songs where user_id = new.author and work_key = new.work_key) then return null; end if;
  if length(words) < 3 or length(regexp_replace(words, '(.)\1+', '\1', 'g')) < 2 then return null; end if;
  if new.body ~* '(https?://|www\.|\.com\b)' then return null; end if;
  if exists (select 1 from public.song_comments c
             where c.id <> new.id and social_private.comment_words(c.body) = words
               and (c.author = new.author or c.work_key = new.work_key)) then return null; end if;
  if (select count(*) from public.pro_pass_songs
      where user_id = new.author and counted_at > now() - interval '24 hours') >= 5 then return null; end if;
  insert into public.pro_pass_songs (user_id, work_key, comment_id) values (new.author, new.work_key, new.id);
  select count(*) into songs from public.pro_pass_songs where user_id = new.author;
  if songs >= 20 then
    insert into public.pro_passes (user_id, ends_at) values (new.author, now() + interval '7 days');
    insert into public.entitlements (user_id, plan, pro_until, updated_at)
      values (new.author, 'pro', now() + interval '7 days', now())
      on conflict (user_id) do update set
        plan = case when public.entitlements.plan = 'lifetime' then 'lifetime' else 'pro' end,
        pro_until = case when public.entitlements.plan = 'lifetime' then public.entitlements.pro_until
                         else greatest(coalesce(public.entitlements.pro_until, now()), now()) + interval '7 days' end,
        updated_at = now();
  end if;
  return null;
end $$;
create trigger song_comments_count_for_pass after insert on public.song_comments
  for each row execute function social_private.count_comment_for_pass();
revoke execute on function social_private.count_comment_for_pass() from public, anon, authenticated;
