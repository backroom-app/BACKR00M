create table public.clean_maps (
  id uuid primary key default gen_random_uuid(),
  isrc text check (isrc is null or char_length(isrc) <= 20),
  title_key text not null check (char_length(title_key) between 1 and 500),
  length_ms integer not null check (length_ms between 1000 and 1800000),
  print text not null check (char_length(print) <= 200000),
  fades jsonb not null,
  word_count integer not null check (word_count between 0 and 2000),
  list_version integer not null check (list_version between 1 and 1000),
  confirmations integer not null default 1,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index clean_maps_isrc on public.clean_maps (isrc) where isrc is not null;
create index clean_maps_title_key on public.clean_maps (title_key, length_ms);

create table public.clean_map_votes (
  map_id uuid not null references public.clean_maps (id) on delete cascade,
  voter text not null,
  primary key (map_id, voter)
);

alter table public.clean_maps enable row level security;
alter table public.clean_map_votes enable row level security;
revoke all on public.clean_maps from public, anon, authenticated;
revoke all on public.clean_map_votes from public, anon, authenticated;

create or replace function public.clean_fades_valid(f jsonb, length_ms integer) returns boolean
language sql immutable set search_path = '' as $$
  select jsonb_typeof(f) = 'array'
    and jsonb_array_length(f) <= 2000
    and not exists (
      select 1 from jsonb_array_elements(f) e
      where jsonb_typeof(e->'start') <> 'number' or jsonb_typeof(e->'end') <> 'number'
        or (e->>'start')::float8 < 0 or (e->>'end')::float8 <= (e->>'start')::float8
        or (e->>'end')::float8 > length_ms / 1000.0 + 10
        or (e->>'end')::float8 - (e->>'start')::float8 > 10
    )
$$;

create or replace function public.clean_fades_cover(old jsonb, new jsonb) returns boolean
language sql immutable set search_path = '' as $$
  select not exists (
    select 1 from jsonb_array_elements(old) o
    where not exists (
      select 1 from jsonb_array_elements(new) n
      where (n->>'start')::float8 <= (o->>'end')::float8 + 0.02
        and (o->>'start')::float8 <= (n->>'end')::float8 + 0.02
    )
  )
$$;

revoke execute on function public.clean_fades_valid(jsonb, integer) from public, anon;
revoke execute on function public.clean_fades_cover(jsonb, jsonb) from public, anon;

create or replace function public.find_clean_maps(p_isrc text, p_title_key text, p_length_ms integer)
returns table (id uuid, length_ms integer, print text, fades jsonb, word_count integer,
               confirmations integer, list_version integer)
language sql security definer set search_path = '' stable as $$
  select m.id, m.length_ms, m.print, m.fades, m.word_count, m.confirmations, m.list_version
  from public.clean_maps m
  where auth.uid() is not null
    and ((p_isrc is not null and m.isrc = p_isrc) or m.title_key = p_title_key)
    and abs(m.length_ms - p_length_ms) <= 5100
  order by m.confirmations desc, m.updated_at desc
  limit 10
$$;

create or replace function public.submit_clean_map(
  p_map uuid, p_isrc text, p_title_key text, p_length_ms integer, p_print text,
  p_fades jsonb, p_word_count integer, p_list_version integer
) returns uuid
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
  existing public.clean_maps;
  vote text;
  made uuid;
  counted integer;
begin
  if me is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  if not public.clean_fades_valid(p_fades, p_length_ms) then
    raise exception 'fades are not valid' using errcode = '22023';
  end if;
  if p_map is null then
    insert into public.clean_maps (isrc, title_key, length_ms, print, fades, word_count, list_version)
    values (p_isrc, p_title_key, p_length_ms, p_print, p_fades, p_word_count, p_list_version)
    returning id into made;
    insert into public.clean_map_votes (map_id, voter) values (made, md5(made::text || me::text));
    return made;
  end if;
  select * into existing from public.clean_maps where id = p_map for update;
  if not found then
    raise exception 'no such clean map' using errcode = 'P0002';
  end if;
  if not public.clean_fades_cover(existing.fades, p_fades) then
    raise exception 'a clean map can only gain fades, never lose one' using errcode = '22023';
  end if;
  vote := md5(p_map::text || me::text);
  insert into public.clean_map_votes (map_id, voter) values (p_map, vote) on conflict do nothing;
  get diagnostics counted = row_count;
  update public.clean_maps
  set fades = p_fades,
      word_count = greatest(existing.word_count, p_word_count),
      list_version = greatest(existing.list_version, p_list_version),
      confirmations = existing.confirmations + counted,
      updated_at = now()
  where id = p_map;
  return p_map;
end
$$;

revoke execute on function public.find_clean_maps(text, text, integer) from public, anon;
revoke execute on function public.submit_clean_map(uuid, text, text, integer, text, jsonb, integer, integer) from public, anon;
grant execute on function public.find_clean_maps(text, text, integer) to authenticated;
grant execute on function public.submit_clean_map(uuid, text, text, integer, text, jsonb, integer, integer) to authenticated;
