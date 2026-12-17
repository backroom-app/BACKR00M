-- Server-checked Pro (Dec 16, claude/r6-attest-pro). Pro comes only from what the server
-- recorded (Apple transactions verified by lantern-claim and apple-notifications, or a grant),
-- read through lantern_state. The app reads it with lantern_status() (level none / dated / lasting, so the app never names the plan); Pro-only server features ask
-- has_pro(). Test: supabase/tests/server_plan.sql.

create function public.has_pro(p_user uuid) returns boolean
language sql security definer set search_path = '' stable as $$
  select p_user is not null
     and coalesce((select s.tier in ('pro', 'lifetime') from public.lantern_state(p_user) s), false)
$$;

create function public.lantern_status() returns table (level text, until timestamptz, sandbox boolean)
language plpgsql security definer set search_path = '' stable as $$
declare
  me uuid := (select auth.uid());
begin
  if me is null then
    raise exception 'sign in first' using errcode = '42501';
  end if;
  return query
    select case s.tier when 'lifetime' then 'lasting' when 'pro' then 'dated' else 'none' end, s.until, s.sandbox
      from public.lantern_state(me) s;
end
$$;

revoke execute on function public.has_pro(uuid), public.lantern_status() from public, anon, authenticated;
grant execute on function public.has_pro(uuid) to service_role;
grant execute on function public.lantern_status() to authenticated, service_role;

create or replace function public.find_clean_maps(p_isrc text, p_title_key text, p_length_ms integer)
returns table (id uuid, length_ms integer, print text, fades jsonb, word_count integer,
               confirmations integer, list_version integer)
language sql security definer set search_path = '' stable as $$
  select m.id, m.length_ms, m.print, m.fades, m.word_count, m.confirmations, m.list_version
  from public.clean_maps m
  where public.has_pro((select auth.uid()))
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
  if not public.has_pro(me) then
    raise exception 'pro required' using errcode = '42501';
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
