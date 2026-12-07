revoke truncate, references, trigger on all tables in schema public from anon, authenticated;
alter default privileges in schema public revoke truncate, references, trigger on tables from anon, authenticated;
alter default privileges in schema public revoke execute on functions from public, anon;

revoke insert, update on public.share_links from authenticated;
grant insert (drop_id, expires_at, allow_download) on public.share_links to authenticated;
grant update (expires_at, allow_download) on public.share_links to authenticated;
