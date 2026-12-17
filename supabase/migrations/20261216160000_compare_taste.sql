create function public.compare_taste(other uuid)
returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  me uuid := (select auth.uid());
  mine integer;
  theirs integer;
  score integer;
  artists jsonb;
  songs jsonb;
begin
  if me is null or other is null or other = me or not social_private.are_friends(me, other) then
    raise exception 'compare taste: friends only' using errcode = 'insufficient_privilege';
  end if;
  if social_private.is_ghost(me) or social_private.is_ghost(other) then
    return jsonb_build_object('status', 'ghost');
  end if;
  select count(*) filter (where p.user_id = me), count(*) filter (where p.user_id = other)
    into mine, theirs
    from public.plays p
   where p.user_id in (me, other) and p.played_at > now() - interval '90 days';
  if mine < 20 or theirs < 20 then
    return jsonb_build_object('status', 'few');
  end if;

  with weights as (
    select lower(btrim(p.artist)) as key, min(p.artist) as name,
           count(*) filter (where p.user_id = me)::numeric as m,
           count(*) filter (where p.user_id = other)::numeric as t
      from public.plays p
     where p.user_id in (me, other) and p.played_at > now() - interval '90 days'
     group by 1
  )
  select round(100 * sum(m * t) / nullif(sqrt(sum(m * m) * sum(t * t)), 0))::integer,
         coalesce((select jsonb_agg(jsonb_build_object('name', w.name) order by least(w.m / mine, w.t / theirs) desc, w.key)
                     from (select * from weights where m > 0 and t > 0
                            order by least(m / mine, t / theirs) desc, key limit 10) w), '[]'::jsonb)
    into score, artists
    from weights;

  with tracks as (
    select lower(btrim(p.title)) as tk, lower(btrim(p.artist)) as ak, min(p.title) as title, min(p.artist) as artist,
           count(*) filter (where p.user_id = me)::numeric as m,
           count(*) filter (where p.user_id = other)::numeric as t
      from public.plays p
     where p.user_id in (me, other) and p.played_at > now() - interval '90 days'
     group by 1, 2
  )
  select coalesce(jsonb_agg(jsonb_build_object('title', s.title, 'artist', s.artist)
                            order by least(s.m / mine, s.t / theirs) desc, s.tk), '[]'::jsonb)
    into songs
    from (select * from tracks where m > 0 and t > 0 order by least(m / mine, t / theirs) desc, tk limit 10) s;

  return jsonb_build_object('status', 'ok', 'score', coalesce(score, 0), 'artists', artists, 'songs', songs);
end
$$;

revoke execute on function public.compare_taste(uuid) from public, anon;
grant execute on function public.compare_taste(uuid) to authenticated;
