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
