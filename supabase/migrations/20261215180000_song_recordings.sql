create function public.song_recordings(p_song uuid)
returns table (recording_id uuid, label text, length_ms integer, timed_count bigint, created_at timestamptz)
language sql security definer set search_path = '' stable as $$
  select r.id, r.label, r.length_ms,
         (select count(*) from public.comments c
           where c.recording_id = r.id and c.status = 'published' and c.start_ms is not null
             and social_private.comment_visible(c.author_id, auth.uid())),
         r.created_at
    from public.recordings r
   where r.song_id = social_private.song_now(p_song)
   order by r.created_at, r.id
   limit 20
$$;

revoke execute on function public.song_recordings(uuid) from public, anon, authenticated;
grant execute on function public.song_recordings(uuid) to anon, authenticated;

create function public.comment_song(p_comment uuid)
returns table (song_id uuid, recording_id uuid, title text, artist text, label text, length_ms integer,
               comment_count bigint, sure boolean)
language sql security definer set search_path = '' stable as $$
  select g.id, r.id, g.title, g.artist, r.label, r.length_ms,
         (select count(*) from public.comments x where x.song_id = g.id and x.status = 'published'), true
    from public.comments c
    join public.songs g on g.id = social_private.song_now(c.song_id)
    left join public.recordings r on r.id = coalesce(c.recording_id,
      (select lone.id from public.recordings lone where lone.song_id = g.id
        and (select count(*) from public.recordings n where n.song_id = g.id) = 1))
   where c.id = p_comment and c.author_id = auth.uid()
$$;

revoke execute on function public.comment_song(uuid) from public, anon, authenticated;
grant execute on function public.comment_song(uuid) to authenticated;
