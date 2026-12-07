create function public.ghost_clears_listening() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.ghost_until is not null and new.ghost_until > now() then
    delete from public.listening_now where user_id = new.user_id;
  end if;
  return new;
end $$;
revoke execute on function public.ghost_clears_listening() from public, anon, authenticated;
create trigger social_settings_ghost_clears_listening after insert or update of ghost_until on public.social_settings
  for each row execute function public.ghost_clears_listening();
