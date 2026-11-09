-- Supabase's default grants give anon/authenticated TRUNCATE, which RLS does not
-- cover. The API can't issue it, but nothing here should hold it.
revoke truncate on public.profiles, public.drops, public.tracks, public.share_links,
  public.reports, public.blocks from anon, authenticated;
