-- handle_new_user() only runs from the auth.users trigger; nobody should be able
-- to call it over the REST API (Supabase advisor lints 0028 / 0029).
revoke execute on function public.handle_new_user() from public, anon, authenticated;
