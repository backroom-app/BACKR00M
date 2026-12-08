drop policy school_tracks_read on public.school_tracks;
revoke select on public.school_tracks from authenticated;

create function public.school_chart(p_week date default null)
returns table (week_start date, rank smallint, title text, artist text, plays integer, last_rank smallint, listeners uuid[])
language sql security definer set search_path = '' stable as $$
  select t.week_start, t.rank, t.title, t.artist, t.plays, t.last_rank,
         array(select x.l from unnest(t.listeners) with ordinality as x(l, o)
                where not social_private.is_blocked(x.l, auth.uid()) order by x.o)
    from public.school_tracks t
   where t.school = social_private.my_school()
     and t.week_start = coalesce(p_week, (select max(w.week_start) from public.school_tracks w where w.school = t.school))
   order by t.rank
$$;
revoke execute on function public.school_chart(date) from public, anon;
grant execute on function public.school_chart(date) to authenticated;
