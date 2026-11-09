-- Only the sign-upload function (service role) may create tracks or set where
-- their audio lives. Before this, a signed-in user could insert or update a
-- track row through the API with another user's r2_key and then get a signed
-- play URL for that user's file from sign-play.
revoke insert, update on public.tracks from anon, authenticated;
-- The app may still edit the descriptive fields of its own tracks (RLS keeps it
-- to the owner) and mark its own upload finished.
grant update (title, artist_text, duration_s, uploaded) on public.tracks to authenticated;
