-- The app has no delete for tracks or drops. A row deleted through the API
-- would leave its R2 audio behind (a drop's delete also cascades to its tracks),
-- so the API loses DELETE on both until a delete Edge Function removes the
-- objects first. The owner policies are FOR ALL, so revoking the grant is the
-- one-line way to take DELETE away.
revoke delete on public.tracks, public.drops from public, anon, authenticated;
