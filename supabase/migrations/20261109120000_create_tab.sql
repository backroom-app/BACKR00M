-- Create tab: a private audio locker (drops of tracks), share links, and the
-- moderation tables App Review needs (guideline 1.2). Row-level security on
-- every table: a signed-in user only ever sees and changes their own rows.
-- Audio lives in Cloudflare R2; the Edge Functions hand out short-lived URLs.

create table public.profiles (
  id         uuid primary key references auth.users on delete cascade,
  handle     text unique check (handle ~ '^[a-z0-9_.]{3,30}$'),
  avatar_key text,
  created_at timestamptz not null default now()
);

create table public.drops (
  id         uuid primary key default gen_random_uuid(),
  owner      uuid not null default auth.uid() references auth.users on delete cascade,
  title      text not null check (length(title) between 1 and 200),
  visibility text not null default 'private' check (visibility in ('private', 'link')),
  created_at timestamptz not null default now()
);

create table public.tracks (
  id          uuid primary key default gen_random_uuid(),
  drop_id     uuid not null references public.drops on delete cascade,
  owner       uuid not null default auth.uid() references auth.users on delete cascade,
  title       text not null check (length(title) between 1 and 300),
  artist_text text,
  duration_s  numeric,
  r2_key      text not null unique,
  mime        text not null,
  bytes       bigint not null check (bytes > 0),
  version     int not null default 1,
  uploaded    boolean not null default false,  -- set by the app once the PUT to R2 finished
  created_at  timestamptz not null default now()
);
create index tracks_drop_idx on public.tracks (drop_id);
create index tracks_owner_idx on public.tracks (owner);

create table public.share_links (
  id             uuid primary key default gen_random_uuid(),
  drop_id        uuid not null references public.drops on delete cascade,
  token          text not null unique default encode(gen_random_bytes(16), 'hex'),
  expires_at     timestamptz,
  allow_download boolean not null default false,
  created_at     timestamptz not null default now()
);

create table public.reports (
  id         uuid primary key default gen_random_uuid(),
  reporter   uuid not null default auth.uid() references auth.users on delete cascade,
  track_id   uuid not null references public.tracks on delete cascade,
  reason     text not null check (length(reason) between 1 and 1000),
  created_at timestamptz not null default now()
);

create table public.blocks (
  blocker    uuid not null default auth.uid() references auth.users on delete cascade,
  blocked    uuid not null references auth.users on delete cascade,
  created_at timestamptz not null default now(),
  primary key (blocker, blocked)
);

alter table public.profiles    enable row level security;
alter table public.drops       enable row level security;
alter table public.tracks      enable row level security;
alter table public.share_links enable row level security;
alter table public.reports     enable row level security;
alter table public.blocks      enable row level security;

-- Profiles: handles are visible to signed-in users; you edit only your own.
create policy profiles_read on public.profiles for select to authenticated using (true);
create policy profiles_own  on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());

-- Drops: owner only.
create policy drops_own on public.drops for all to authenticated
  using (owner = auth.uid()) with check (owner = auth.uid());

-- Tracks: owner only, and only into a drop the owner owns.
create policy tracks_own on public.tracks for all to authenticated
  using (owner = auth.uid())
  with check (owner = auth.uid()
              and exists (select 1 from public.drops d where d.id = drop_id and d.owner = auth.uid()));

-- Share links: managed by the drop's owner. Token lookups for listeners go
-- through the sign-play Edge Function (service role), never through the API.
create policy share_links_own on public.share_links for all to authenticated
  using (exists (select 1 from public.drops d where d.id = drop_id and d.owner = auth.uid()))
  with check (exists (select 1 from public.drops d where d.id = drop_id and d.owner = auth.uid()));

-- Reports: anyone signed in can file one; nobody reads them through the API.
create policy reports_insert on public.reports for insert to authenticated
  with check (reporter = auth.uid());

-- Blocks: your own list.
create policy blocks_own on public.blocks for all to authenticated
  using (blocker = auth.uid()) with check (blocker = auth.uid());

-- A profile row for every new account.
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id) values (new.id);
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
