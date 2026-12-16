-- Share links: one server-only lookup for a listener's play (Dec 16, claude/r6-backend-security).
-- sign-play reads the track, the link's allow_download and the track's length here in one call
-- (it made three service-role reads before and never read allow_download). A link with downloads
-- off gets a short, inline, uncached stream address; a save through it is refused (sign-play).
-- Test: supabase/tests/share_play.sql.
create function public.share_play(p_token text, p_track uuid)
returns table (r2_key text, allow_download boolean, duration_s numeric)
language sql stable security definer set search_path = '' as $$
  select t.r2_key, l.allow_download, t.duration_s
  from public.share_links l
  join public.drops d on d.id = l.drop_id and d.visibility = 'link'
  join public.tracks t on t.drop_id = l.drop_id
  where l.token = p_token
    and (l.expires_at is null or l.expires_at > now())
    and t.id = p_track
    and t.uploaded
    and t.removed_at is null
$$;
revoke execute on function public.share_play(text, uuid) from public, anon, authenticated;
grant execute on function public.share_play(text, uuid) to service_role;
