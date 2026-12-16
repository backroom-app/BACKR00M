alter table public.reports
  add column client_key text check (length(client_key) between 1 and 200),
  drop constraint reports_one_subject,
  add constraint reports_one_subject check (
    (track_id is not null and num_nonnulls(reported_user, listen_title, listen_artist) = 0)
    or (track_id is null and reported_user is not null
        and num_nonnulls(listen_title, listen_artist) in (0, 2))
  );

create unique index reports_one_per_client_key on public.reports (reporter, client_key)
  where client_key is not null;

create function public.report_person(p_key text, p_user uuid, p_reason text,
                                     p_title text, p_artist text) returns void
language plpgsql security definer set search_path = '' as $$
declare
  me uuid := auth.uid();
begin
  if me is null then
    raise exception 'sign in first' using errcode = 'insufficient_privilege';
  end if;
  if p_key is null or length(p_key) not between 1 and 200 then
    raise exception 'bad report key' using errcode = 'check_violation';
  end if;
  if exists (select 1 from public.reports where reporter = me and client_key = p_key) then
    return;
  end if;
  if p_user is null or p_user = me then
    raise exception 'reports are about someone else' using errcode = 'check_violation';
  end if;
  if p_reason is null or p_reason not in ('spam', 'harassment', 'inappropriate', 'other') then
    raise exception 'unknown report reason' using errcode = 'check_violation';
  end if;
  if num_nonnulls(p_title, p_artist) = 1 then
    raise exception 'a note report names the song and its artist' using errcode = 'check_violation';
  end if;
  if p_title is not null and not social_private.are_friends(me, p_user) then
    raise exception 'notes are reported only by friends' using errcode = 'insufficient_privilege';
  end if;
  insert into public.reports (reporter, reported_user, listen_title, listen_artist, reason, client_key)
  values (me, p_user, p_title, p_artist, p_reason, p_key);
end $$;

revoke execute on function public.report_person(text, uuid, text, text, text) from public, anon;
grant execute on function public.report_person(text, uuid, text, text, text) to authenticated;
