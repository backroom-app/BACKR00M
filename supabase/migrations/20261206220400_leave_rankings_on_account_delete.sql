create function public.profile_deleted() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  perform public.leave_school_rankings(old.id);
  return old;
end $$;
create trigger profiles_leave_rankings_on_delete after delete on public.profiles
  for each row execute function public.profile_deleted();
revoke execute on function public.profile_deleted() from public, anon, authenticated;
