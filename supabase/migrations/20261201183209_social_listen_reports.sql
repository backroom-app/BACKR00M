alter table public.reports
  alter column track_id drop not null,
  add column reported_user uuid references auth.users on delete cascade,
  add column listen_title text check (length(listen_title) between 1 and 300),
  add column listen_artist text check (length(listen_artist) between 1 and 300),
  add constraint reports_one_subject check (
    (track_id is not null and num_nonnulls(reported_user, listen_title, listen_artist) = 0)
    or (track_id is null and num_nonnulls(reported_user, listen_title, listen_artist) = 3)
  ),
  add constraint reports_not_self check (reported_user <> reporter);

drop policy reports_insert on public.reports;
create policy reports_insert on public.reports for insert to authenticated
  with check (reporter = auth.uid()
              and (reported_user is null or social_private.are_friends(reporter, reported_user)));

revoke all on public.reports from anon, authenticated;
grant insert (reporter, track_id, reported_user, listen_title, listen_artist, reason)
  on public.reports to authenticated;
